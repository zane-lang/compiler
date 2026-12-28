/* Loops whose passes are independent, run several passes at once by LLVM's
   outer-loop vectorizer (docs/experiments/simd-map, step 3).

   Codegen marks the loop of a `map` or an `each` with `zane.independent`
   (widen.ml). This pass runs once every call is inlined and each function is
   simplified, just before LLVM's loop vectorizer. A marked loop that holds
   other loops is asked to be vectorized (`llvm.loop.vectorize.enable`) when
   every instruction in it can be widened, and its counters, which Zane
   starts at 1, are first rewritten to start at 0, the only form the
   outer-loop vectorizer takes. LLVM refuses a branch or an inner loop that
   differs between passes itself, and the loop then stays scalar. A marked
   loop with no loop inside it is left to LLVM's ordinary vectorizer.

   With `ZANE_SIMD_LOOPS=1` the pass also takes a loop that codegen did not
   mark, when [independent] proves that no pass touches what another pass
   writes and [worthwhile] expects a gain.

   The outer-loop vectorizer makes a vector of every value, also of one that
   is the same in all lanes, so an element the inner loop reads for every lane
   becomes a gather from one address. [shared] makes each a load again. */

#include "simd_sites.h"

#include "llvm/Analysis/AliasAnalysis.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/Analysis/ScalarEvolution.h"
#include "llvm/Analysis/ScalarEvolutionExpressions.h"
#include "llvm/Analysis/TargetTransformInfo.h"
#include "llvm/Analysis/ValueTracking.h"
#include "llvm/Analysis/VectorUtils.h"
#include "llvm/IR/Dominators.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/IntrinsicInst.h"
#include "llvm/IR/Module.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Target/TargetMachine.h"
#include "llvm/Transforms/Utils/Cloning.h"
#include "llvm/Transforms/Utils/LoopSimplify.h"
#include "llvm/Transforms/Vectorize/LoopVectorize.h"

#include <map>
#include <numeric>
#include <optional>
#include <set>
#include <string>
#include <vector>

extern "C" {
#include <caml/custom.h>
#include <caml/mlvalues.h>
}

using namespace llvm;

/* The bindings carry an LLVM pointer with its low bit set (llvm_stubs.c). */
static Module *module_from(value v) { return reinterpret_cast<Module *>(v & ~(value)1); }

static bool marked(const Loop *l) {
  MDNode *id = l->getLoopID();
  if (!id || !l->getLoopLatch()) return false;
  for (unsigned i = 1; i < id->getNumOperands(); i++)
    if (auto *n = dyn_cast<MDNode>(id->getOperand(i)))
      if (n->getNumOperands() > 0)
        if (auto *s = dyn_cast<MDString>(n->getOperand(0)))
          if (s->getString() == "zane.independent") return true;
  return false;
}

/* The counter of [l]: a phi of an integer that starts at a value known before
   the loop and steps by one. The latch compares its step, or the phi itself
   ([early]), with a bound known before the loop. */
struct Counter {
  PHINode *phi;
  Instruction *next;
  ICmpInst *test;
  unsigned bound; /* the operand of [test] that is the bound */
  bool early;
};

static bool counter_of(Loop *l, Counter &c) {
  auto *latch = l->getLoopLatch();
  if (!latch || !l->getLoopPreheader()) return false;
  auto *br = dyn_cast<BranchInst>(latch->getTerminator());
  if (!br || !br->isConditional()) return false;
  c.test = dyn_cast<ICmpInst>(br->getCondition());
  if (!c.test || !c.test->isEquality() || !c.test->hasOneUse()) return false;
  for (auto &p : l->getHeader()->phis()) {
    auto *next = dyn_cast<BinaryOperator>(p.getIncomingValueForBlock(latch));
    if (!next || next->getOpcode() != Instruction::Add || next->getOperand(0) != &p) continue;
    auto *one = dyn_cast<ConstantInt>(next->getOperand(1));
    if (!one || !one->isOne()) continue;
    for (unsigned i = 0; i < 2; i++)
      if ((c.test->getOperand(i) == next || c.test->getOperand(i) == &p) && l->isLoopInvariant(c.test->getOperand(1 - i))) {
        c.phi = &p;
        c.next = next;
        c.bound = 1 - i;
        c.early = c.test->getOperand(i) == &p;
        return true;
      }
  }
  return false;
}

/* Makes [c], the counter of [l], start at 0: its uses read the new counter
   plus the old start. The new bound is computed before [outer], the loop that
   holds [l], when it can be: the outer-loop vectorizer needs it there. */
static PHINode *from_zero(Loop *l, Counter &c, Loop *outer) {
  auto *before = l->getLoopPreheader();
  Value *start = c.phi->getIncomingValueForBlock(before);
  if (auto *k = dyn_cast<ConstantInt>(start))
    if (k->isZero() && !c.early) return c.phi;
  Type *t = c.phi->getType();
  auto *phi = PHINode::Create(t, 2, "from0", c.phi->getIterator());
  IRBuilder<> in(&*l->getHeader()->getFirstInsertionPt());
  Value *was = in.CreateAdd(phi, start, "", /*NUW=*/c.next->hasNoUnsignedWrap(), /*NSW=*/c.next->hasNoSignedWrap());
  IRBuilder<> at(c.test);
  Value *next = at.CreateAdd(phi, ConstantInt::get(t, 1), "", true, true);
  bool early = outer->isLoopInvariant(start) && outer->isLoopInvariant(c.test->getOperand(c.bound));
  IRBuilder<> ahead((early ? outer->getLoopPreheader() : before)->getTerminator());
  Value *bound = ahead.CreateSub(c.test->getOperand(c.bound), start);
  c.test->setOperand(c.bound, c.early ? ahead.CreateAdd(bound, ConstantInt::get(t, 1)) : bound);
  c.test->setOperand(1 - c.bound, next);
  phi->addIncoming(ConstantInt::get(t, 0), before);
  phi->addIncoming(next, l->getLoopLatch());
  c.phi->replaceAllUsesWith(was);
  c.phi->eraseFromParent();
  if (c.next->use_empty()) c.next->eraseFromParent();
  return phi;
}

/* How far [p], an integer the header of [l] carries, moves on each turn, when
   it is another counter: a push's position beside the turn's number. */
static ConstantInt *also_counts(Loop *l, PHINode &p) {
  auto *next = dyn_cast<BinaryOperator>(p.getIncomingValueForBlock(l->getLoopLatch()));
  if (!p.getType()->isIntegerTy() || !next || next->getOpcode() != Instruction::Add || next->getOperand(0) != &p) return nullptr;
  return dyn_cast<ConstantInt>(next->getOperand(1));
}

/* Computes every other counter of [l] from [c], which starts at 0. */
static void one_counter(Loop *l, PHINode *c) {
  for (auto &p : make_early_inc_range(l->getHeader()->phis())) {
    if (&p == c) continue;
    auto *by = also_counts(l, p);
    if (!by) continue;
    auto *next = cast<Instruction>(p.getIncomingValueForBlock(l->getLoopLatch()));
    IRBuilder<> in(&*l->getHeader()->getFirstInsertionPt());
    Value *turn = in.CreateZExtOrTrunc(c, p.getType());
    if (!by->isOne()) turn = in.CreateMul(turn, by);
    Value *now = in.CreateAdd(turn, p.getIncomingValueForBlock(l->getLoopPreheader()));
    p.replaceAllUsesWith(now);
    p.eraseFromParent();
    if (next->use_empty()) next->eraseFromParent();
  }
}

/* Whether [v] may differ between passes of [l], whose counter is [counter]:
   whether it is computed in [l] from the counter. */
static bool varies(Value *v, Loop *l, PHINode *counter, unsigned depth = 0) {
  if (v == counter) return true;
  auto *i = dyn_cast<Instruction>(v);
  if (auto *p = dyn_cast<PHINode>(v)) return p->getParent() == l->getHeader() && also_counts(l, *p);
  if (!i || !l->contains(i) || depth > 32 || isa<PHINode>(i)) return false;
  for (Value *o : i->operands())
    if (varies(o, l, counter, depth + 1)) return true;
  return false;
}

/* Why [l], a marked loop, cannot run several passes at once, or empty. */
static std::string refused(Loop *l, std::vector<std::pair<Loop *, Counter>> &counters) {
  if (!l->isLoopSimplifyForm()) return "an exit of its own";
  for (Loop *inner : l->getLoopsInPreorder()) {
    Counter c;
    if (!counter_of(inner, c)) return "a loop that is not counted";
    if (inner->getExitingBlock() != inner->getLoopLatch()) return "a loop that can end early";
    counters.push_back({inner, c});
  }
  for (auto &p : l->getHeader()->phis())
    if (&p != counters[0].second.phi && !also_counts(l, p)) return "a value carried from pass to pass";
  for (auto *b : l->blocks())
    for (auto &i : *b) {
      if (!l->isLoopInvariant(&i))
        for (User *u : i.users())
          if (!l->contains(cast<Instruction>(u))) return "a value read after the loop";
      if (i.getType()->isAggregateType() || i.getType()->isVectorTy()) return "a value of several words";
      if (auto *load = dyn_cast<LoadInst>(&i)) {
        if (!load->isSimple()) return "an atomic load";
      } else if (auto *store = dyn_cast<StoreInst>(&i)) {
        if (!store->isSimple() || store->getValueOperand()->getType()->isAggregateType()) return "a store of several words";
        /* A slot every pass shares: a copy LLVM did not take apart. */
        if (!varies(store->getPointerOperand(), l, counters[0].second.phi)) return "a store to a place every pass shares";
      } else if (auto *call = dyn_cast<CallBase>(&i)) {
        auto *f = dyn_cast<IntrinsicInst>(call);
        if (!f) return "a call";
        if (f->isAssumeLikeIntrinsic() && f->use_empty()) continue;
        if (!isTriviallyVectorizable(f->getIntrinsicID())) return "a call of " + f->getCalledFunction()->getName().str();
      } else if (i.mayReadOrWriteMemory() || i.mayThrow() || isa<AllocaInst>(i) || isa<SwitchInst>(i))
        return std::string("an instruction, ") + i.getOpcodeName();
    }
  return "";
}

/* Computes each counter of [l] that is read after the loop from the bound
   that ends the loop. */
static void read_after(Loop *l) {
  Counter c;
  if (!counter_of(l, c) || l->getExitingBlock() != l->getLoopLatch()) return;
  auto *before = l->getLoopPreheader();
  IRBuilder<> b(before->getTerminator());
  Value *start = c.phi->getIncomingValueForBlock(before), *turns = nullptr;
  for (auto &p : l->getHeader()->phis()) {
    auto *by = &p == c.phi ? ConstantInt::get(cast<IntegerType>(p.getType()), 1) : also_counts(l, p);
    if (!by) continue;
    auto *next = cast<Instruction>(p.getIncomingValueForBlock(l->getLoopLatch()));
    bool after = false;
    for (User *u : next->users()) after |= !l->contains(cast<Instruction>(u));
    if (!after) continue;
    if (!turns) {
      turns = b.CreateSub(c.test->getOperand(c.bound), start);
      if (c.early) turns = b.CreateAdd(turns, ConstantInt::get(turns->getType(), 1));
    }
    Value *last = b.CreateAdd(p.getIncomingValueForBlock(before), b.CreateMul(b.CreateZExtOrTrunc(turns, p.getType()), by));
    next->replaceUsesWithIf(last, [&](Use &u) { return !l->contains(cast<Instruction>(u.getUser())); });
  }
}

/* The bytes one load or store of a loop reaches: on pass i, [size] bytes at
   [base] + i * [step] + d, where d is a sum of multiples of [steps], the
   steps of the inner loops, and lies from [low] to [high]. [bounded] is
   false when an inner loop's count is unknown, and so d's range is too. */
struct Access {
  Instruction *at;
  const Value *object;
  const SCEV *base;
  int64_t step, size, low = 0, high = 0;
  std::vector<int64_t> steps;
  bool bounded = true, writes;
};

/* No step or range past this is described, so that sums of them fit. */
static const int64_t far = int64_t(1) << 40;

static std::optional<int64_t> small(const SCEV *s) {
  auto *k = dyn_cast<SCEVConstant>(s);
  if (!k || k->getAPInt().getSignificantBits() > 40) return std::nullopt;
  return k->getAPInt().getSExtValue();
}

/* The access [i] makes in [l], when its address has that form. */
static std::optional<Access> access(Instruction *i, Loop *l, ScalarEvolution &se) {
  Access a;
  Value *pointer = getLoadStorePointerOperand(i);
  auto size = i->getDataLayout().getTypeStoreSize(getLoadStoreType(i));
  if (size.isScalable()) return std::nullopt;
  a.at = i;
  a.writes = isa<StoreInst>(i);
  a.size = size.getFixedValue();
  a.object = getUnderlyingObject(pointer, 0);
  a.step = 0;
  if (!l->isLoopInvariant(a.object)) return std::nullopt;
  const SCEV *s = se.getSCEV(pointer);
  while (!se.isLoopInvariant(s, l)) {
    auto *r = dyn_cast<SCEVAddRecExpr>(s);
    if (!r || !r->isAffine() || !l->contains(r->getLoop())) return std::nullopt;
    auto step = small(r->getStepRecurrence(se));
    if (!step) return std::nullopt;
    if (r->getLoop() == l) a.step = *step;
    else {
      a.steps.push_back(*step);
      int64_t turns = se.getSmallConstantMaxTripCount(r->getLoop()), reach;
      if (!turns || MulOverflow(*step, turns - 1, reach) || std::abs(reach) > far) a.bounded = false;
      else (reach < 0 ? a.low : a.high) += reach;
      if (a.high - a.low > far) a.bounded = false;
    }
    s = r->getStart();
  }
  a.base = s;
  return a;
}

/* The load that gave [object] when it is the start of a list's block, which
   codegen loads with the tag of a handle's field (Emit_runtime.handle_field). */
static const LoadInst *block_of(const Value *object) {
  auto *load = dyn_cast<LoadInst>(object);
  auto *tag = load && load->getType()->isPointerTy() ? load->getMetadata(LLVMContext::MD_tbaa) : nullptr;
  auto *type = tag ? dyn_cast<MDNode>(tag->getOperand(0)) : nullptr;
  auto *name = type && type->getNumOperands() ? dyn_cast<MDString>(type->getOperand(0)) : nullptr;
  return name && name->getString() == "zane handle" ? load : nullptr;
}

/* Whether [a] and [b] are never in one object: two lists each own their
   block (memory.md §3.6), and a block is never a slot on the stack. */
static bool separate(const Value *a, const Value *b, AAResults &aa) {
  if (aa.isNoAlias(MemoryLocation::getBeforeOrAfter(a), MemoryLocation::getBeforeOrAfter(b))) return true;
  auto *x = block_of(a), *y = block_of(b);
  if (x && y) return aa.isNoAlias(MemoryLocation::get(x), MemoryLocation::get(y));
  return (x && isa<AllocaInst>(b)) || (y && isa<AllocaInst>(a));
}

/* Whether [w] on one pass and [x] on another never reach the same byte. */
static bool apart(const Access &w, const Access &x, ScalarEvolution &se, AAResults &aa) {
  if (w.object != x.object)
    return separate(w.object, x.object, aa);
  auto between = small(se.getMinusSCEV(x.base, w.base));
  if (!between) return false;
  /* Each pass has a stretch of the object to itself. */
  if (w.bounded && x.bounded && w.step == x.step && w.step != 0) {
    int64_t low = std::min(w.low, *between + x.low), high = std::max(w.high + w.size, *between + x.high + x.size);
    if (high - low <= std::abs(w.step)) return true;
  }
  /* The two reach different members of the same elements: every step is a
     multiple of [unit], and the members do not overlap within a unit. */
  int64_t unit = std::gcd(w.step, x.step);
  for (auto *a : {&w, &x})
    for (int64_t step : a->steps) unit = std::gcd(unit, step);
  if (unit == 0) return false;
  int64_t from = ((*between % unit) + unit) % unit;
  return from >= w.size && unit - from >= x.size;
}

/* Every access in [l], or none when one's address is not described. */
static std::optional<std::vector<Access>> accesses(Loop *l, ScalarEvolution &se) {
  std::vector<Access> all;
  for (auto *b : l->blocks())
    for (auto &i : *b)
      if (isa<LoadInst>(i) || isa<StoreInst>(i)) {
        auto a = access(&i, l, se);
        if (!a) return std::nullopt;
        all.push_back(*a);
      }
  return all;
}

/* Whether no pass of [l] reaches a byte that another pass writes. */
static bool independent(const std::vector<Access> &all, ScalarEvolution &se, AAResults &aa) {
  for (auto &w : all)
    if (w.writes)
      for (auto &x : all)
        if (!apart(w, x, se, aa)) return false;
  return true;
}

/* Whether running several passes of [l] at once should pay: an innermost
   loop carries a float from turn to turn, which keeps LLVM from vectorizing
   that loop itself, and each element an innermost loop reaches is the same on
   every pass, so one load serves all lanes. */
static bool worthwhile(Loop *l, const std::vector<Access> &all, LoopInfo &li) {
  bool carries = false;
  for (Loop *inner : l->getLoopsInPreorder())
    if (inner != l && inner->isInnermost())
      for (auto &p : inner->getHeader()->phis()) carries |= p.getType()->isFloatingPointTy();
  for (auto &a : all)
    if (a.step != 0 && li.getLoopFor(a.at->getParent()) != l && li.getLoopFor(a.at->getParent())->isInnermost()) return false;
  return carries;
}

/* Marks each outermost loop of [f] that codegen did not mark and that is
   counted, independent and worthwhile. */
static void prove(Function &f, FunctionAnalysisManager &functions, bool verbose) {
  auto &li = functions.getResult<LoopAnalysis>(f);
  auto &se = functions.getResult<ScalarEvolutionAnalysis>(f);
  auto &aa = functions.getResult<AAManager>(f);
  std::set<Loop *> taken;
  for (Loop *l : li.getLoopsInPreorder()) {
    if (marked(l) || (l->getParentLoop() && taken.count(l->getParentLoop()))) {
      taken.insert(l);
      continue;
    }
    if (l->isInnermost()) continue;
    read_after(l);
    se.forgetLoop(l);
    std::vector<std::pair<Loop *, Counter>> counters;
    std::string why = refused(l, counters);
    if (why.empty()) {
      auto all = accesses(l, se);
      if (!all) why = "an address that is not a sum of steps";
      else if (!independent(*all, se, aa)) why = "a write that another pass may reach";
      else if (!worthwhile(l, *all, li)) why = "nothing expected to gain";
    }
    if (verbose) errs() << "plain loop " << (why.empty() ? "proved independent" : "left as it is") << " in " << f.getName()
                        << (why.empty() ? "" : ": it holds " + why) << "\n";
    if (!why.empty()) {
      zane_verdict(zane_site(l->getLoopID()), "scalar", why);
      continue;
    }
    auto &x = f.getContext();
    zane_set_loop(l, {MDNode::get(x, {MDString::get(x, "zane.independent")})});
    taken.insert(l);
  }
}

/* Removes the calls in [l] that only state facts, which LLVM 21's outer-loop
   vectorizer widens into calls that do not verify, and the alias scopes that
   those calls declare anew on each pass. */
static void unscoped(Loop *l) {
  for (auto *b : l->blocks())
    for (auto &i : make_early_inc_range(*b)) {
      i.setMetadata(LLVMContext::MD_alias_scope, nullptr);
      i.setMetadata(LLVMContext::MD_noalias, nullptr);
      if (auto *f = dyn_cast<IntrinsicInst>(&i))
        if (f->isAssumeLikeIntrinsic() && f->use_empty()) f->eraseFromParent();
    }
}

/* Whether a loop of [f] that may be widened, a marked one or with [any] each
   one, held two copies of an inner loop (Widen.copies), now one. */
static bool one_copy(Function &f, bool any) {
  DominatorTree dt(f);
  LoopInfo li(dt);
  bool found = false;
  for (auto &b : f) {
    auto *br = dyn_cast<BranchInst>(b.getTerminator());
    if (!br || !br->isConditional() || !br->getMetadata("zane.copies")) continue;
    bool held = false;
    for (Loop *l = li.getLoopFor(&b); l; l = l->getParentLoop()) held |= any || marked(l);
    if (!held) continue;
    br->setCondition(ConstantInt::getFalse(f.getContext()));
    found = true;
  }
  return found;
}

/* Moves what is the same on every pass of [l] before it: arithmetic, and each
   load from an address that is the same on every pass, when every pass makes
   the load. No other pass writes there, since the passes are independent, and
   its own pass does not, since every pass would write there. */
static void raised(Loop *l, DominatorTree &dt) {
  auto *before = l->getLoopPreheader(), *latch = l->getLoopLatch();
  if (!before || !latch) return;
  for (auto *b : l->blocks())
    for (auto &i : *b)
      if (auto *call = dyn_cast<CallBase>(&i))
        if (!isa<IntrinsicInst>(call)) return;
  for (bool moved = true; moved;) {
    moved = false;
    for (auto *b : l->blocks())
      for (auto &i : make_early_inc_range(*b)) {
        auto *load = dyn_cast<LoadInst>(&i);
        bool fits = load ? load->isSimple() && dt.dominates(b, latch)
                         : !isa<PHINode>(i) && !i.isTerminator() && !i.mayReadOrWriteMemory() && isSafeToSpeculativelyExecute(&i);
        if (!fits || !l->hasLoopInvariantOperands(&i)) continue;
        i.moveBefore(before->getTerminator()->getIterator());
        if (!load) i.dropPoisonGeneratingFlags();
        moved = true;
      }
  }
}

/* Whether [f] and what it calls can be written out in a marked loop: every
   call in it is of an intrinsic or of such a function, [depth] calls deep, and
   the instructions fit in [room]. */
static bool written_out(Function *f, int &room, int depth) {
  if (!f || f->isDeclaration() || depth == 0 || f->hasFnAttribute(Attribute::NoInline)) return false;
  for (auto &b : *f)
    for (auto &i : b) {
      if (--room < 0) return false;
      if (isa<IntrinsicInst>(i)) continue;
      if (auto *call = dyn_cast<CallBase>(&i))
        if (!written_out(call->getCalledFunction(), room, depth - 1)) return false;
    }
  return true;
}

/* Inlines every call in the marked loops of [f] whose calls can all be
   written out, whatever LLVM's inliner made of their size: a loop that calls a
   function stays scalar. */
static bool inlined(Function &f) {
  bool any = false;
  for (int round = 0; round < 8; round++) {
    DominatorTree dt(f);
    LoopInfo li(dt);
    std::vector<CallBase *> calls;
    for (Loop *l : li.getLoopsInPreorder()) {
      if (!marked(l)) continue;
      std::vector<CallBase *> here;
      int room = 2000;
      bool all = true;
      for (auto *b : l->blocks())
        for (auto &i : *b)
          if (auto *call = dyn_cast<CallBase>(&i)) {
            if (isa<IntrinsicInst>(call)) continue;
            here.push_back(call);
            all = all && call->getCalledFunction() != &f && written_out(call->getCalledFunction(), room, 8);
          }
      if (all) calls.insert(calls.end(), here.begin(), here.end());
    }
    if (calls.empty()) break;
    for (auto *call : calls) {
      InlineFunctionInfo info;
      any |= InlineFunction(*call, info).isSuccess();
    }
  }
  return any;
}

/* Whether [v] may differ between the lanes of [l], a loop [refused] accepts
   with [counters]. The counter of an inner loop does not: it starts at a
   value every lane shares. What else an inner loop carries may. */
static bool differs(Value *v, Loop *l, const std::vector<std::pair<Loop *, Counter>> &counters, std::map<Value *, bool> &known) {
  auto *i = dyn_cast<Instruction>(v);
  if (!i || !l->contains(i)) return false;
  auto found = known.find(v);
  if (found != known.end()) return found->second;
  if (isa<PHINode>(i)) {
    for (auto &[inner, c] : counters)
      if (c.phi == v && inner != l && l->isLoopInvariant(c.phi->getIncomingValueForBlock(inner->getLoopPreheader()))) return known[v] = false;
    return known[v] = true;
  }
  bool any = false;
  for (Value *o : i->operands()) any = any || differs(o, l, counters, known);
  return known[v] = any;
}

/* Whether an innermost loop of [l] multiplies integers that differ between
   lanes on a processor where one multiplication of a full register costs more
   than its lanes do one by one, as of 64-bit integers with SSE2: LLVM makes
   it from several instructions, and the loop gets slower
   (docs/experiments/simd-map, step 6). */
static bool multiplies(Loop *l, const std::vector<std::pair<Loop *, Counter>> &counters, LoopInfo &li, const TargetTransformInfo &tti) {
  std::map<Value *, bool> known;
  for (auto *b : l->blocks()) {
    if (!li.getLoopFor(b)->isInnermost()) continue;
    for (auto &i : *b) {
      if (i.getOpcode() != Instruction::Mul || !differs(&i, l, counters, known)) continue;
      auto kind = TargetTransformInfo::TCK_RecipThroughput;
      auto one = tti.getArithmeticInstrCost(Instruction::Mul, i.getType(), kind);
      unsigned lanes = tti.getRegisterBitWidth(TargetTransformInfo::RGK_FixedWidthVector).getFixedValue() / i.getType()->getScalarSizeInBits();
      if (lanes < 2) return true;
      auto all = tti.getArithmeticInstrCost(Instruction::Mul, FixedVectorType::get(i.getType(), lanes), kind);
      if (!all.isValid() || all > one * lanes) return true;
    }
  }
  return false;
}

/* A loop LLVM is asked to widen: the branch that ends its pass, its site and
   the sites of the loops in it. */
struct Asked {
  WeakTrackingVH back;
  std::string site;
  std::vector<std::string> inside;
};

static bool widen(Function &f, bool verbose, std::vector<Asked> &asked, const TargetTransformInfo &tti) {
  DominatorTree dt(f);
  LoopInfo li(dt);
  bool any = false;
  for (Loop *l : li.getLoopsInPreorder()) {
    if (!marked(l)) continue;
    if (l->isInnermost()) {
      zane_set_loop(l, {});
      if (verbose) errs() << "independent loop with no loop in it left to LLVM in " << f.getName() << "\n";
      continue;
    }
    raised(l, dt);
    read_after(l);
    std::vector<std::pair<Loop *, Counter>> counters;
    std::string why = refused(l, counters);
    if (why.empty() && multiplies(l, counters, li, tti)) why = "an integer multiplication that costs more in lanes";
    if (verbose && !why.empty()) errs() << "independent loop left scalar in " << f.getName() << ": it holds " << why << "\n";
    zane_set_loop(l, {});
    std::string site = zane_site(l->getLoopID());
    if (!why.empty()) {
      zane_verdict(site, "scalar", why);
      continue;
    }
    Asked it;
    it.site = site;
    for (Loop *inner : l->getLoopsInPreorder())
      if (inner != l) it.inside.push_back(zane_site(inner->getLoopID()));
    for (auto &[inner, c] : counters) one_counter(inner, from_zero(inner, c, l));
    unscoped(l);
    auto &x = f.getContext();
    Metadata *enable[] = {MDString::get(x, "llvm.loop.vectorize.enable"),
                          ConstantAsMetadata::get(ConstantInt::getTrue(x))};
    zane_set_loop(l, {MDNode::get(x, enable)});
    it.back = l->getLoopLatch()->getTerminator();
    asked.push_back(it);
    any = true;
  }
  return any;
}

/* The scalar that every lane of [v] holds, computed beside it, or null. */
static Value *lane(Value *v, std::map<Value *, Value *> &known) {
  if (!v->getType()->isVectorTy()) return v;
  if (auto *k = known.count(v) ? known[v] : nullptr) return k;
  if (auto *s = getSplatValue(v)) return s;
  auto *i = dyn_cast<Instruction>(v);
  if (!i) return nullptr;
  Value *made = nullptr;
  IRBuilder<> b(i);
  if (auto *phi = dyn_cast<PHINode>(i)) {
    /* A counter: it starts the same in every lane and steps by a constant. */
    if (!phi->getType()->getScalarType()->isIntegerTy() || phi->getNumIncomingValues() != 2) return nullptr;
    for (unsigned k = 0; k < 2; k++) {
      auto *next = dyn_cast<BinaryOperator>(phi->getIncomingValue(k));
      Value *start = getSplatValue(phi->getIncomingValue(1 - k));
      if (!next || !start || next->getOpcode() != Instruction::Add || next->getOperand(0) != phi) continue;
      auto *by = dyn_cast<Constant>(next->getOperand(1));
      if (!by || !by->getSplatValue()) continue;
      auto *counter = b.CreatePHI(start->getType(), 2);
      IRBuilder<> at(next);
      counter->addIncoming(at.CreateAdd(counter, by->getSplatValue()), phi->getIncomingBlock(k));
      counter->addIncoming(start, phi->getIncomingBlock(1 - k));
      made = counter;
      break;
    }
  } else if (isa<BinaryOperator>(i) || isa<GetElementPtrInst>(i) || isa<CastInst>(i) || isa<ICmpInst>(i)) {
    std::vector<Value *> of;
    for (Value *o : i->operands()) {
      of.push_back(lane(o, known));
      if (!of.back()) return nullptr;
    }
    if (auto *o = dyn_cast<BinaryOperator>(i)) made = b.CreateBinOp(o->getOpcode(), of[0], of[1]);
    else if (auto *g = dyn_cast<GetElementPtrInst>(i))
      made = b.CreateGEP(g->getSourceElementType(), of[0], ArrayRef(of).drop_front());
    else if (auto *c = dyn_cast<CastInst>(i)) made = b.CreateCast(c->getOpcode(), of[0], c->getDestTy()->getScalarType());
    else made = b.CreateICmp(cast<ICmpInst>(i)->getPredicate(), of[0], of[1]);
    if (auto *n = dyn_cast<Instruction>(made)) n->copyIRFlags(i);
  }
  if (made) known[v] = made;
  return made;
}

/* Each gather in [f] whose lanes all read one address made one load, and
   each lane taken from a value that every lane shares made that value. */
static void shared(Function &f) {
  std::map<Value *, Value *> known;
  std::vector<Instruction *> found;
  for (auto &b : f)
    for (auto &i : b) {
      auto *call = dyn_cast<IntrinsicInst>(&i);
      if ((call && call->getIntrinsicID() == Intrinsic::masked_gather) || isa<ExtractElementInst>(i)) found.push_back(&i);
    }
  for (auto *i : found) {
    Value *all = nullptr;
    if (auto *take = dyn_cast<ExtractElementInst>(i)) all = lane(take->getVectorOperand(), known);
    else {
      auto *mask = dyn_cast<Constant>(i->getOperand(2));
      if (!mask || !mask->isAllOnesValue()) continue;
      Value *address = lane(i->getOperand(0), known);
      if (!address) continue;
      IRBuilder<> b(i);
      auto *type = cast<VectorType>(i->getType());
      auto align = cast<ConstantInt>(i->getOperand(1))->getMaybeAlignValue();
      auto *load = b.CreateAlignedLoad(type->getElementType(), address, align);
      all = b.CreateVectorSplat(type->getElementCount(), load);
    }
    if (!all) continue;
    i->replaceAllUsesWith(all);
    i->eraseFromParent();
  }
}

extern "C" value zane_widen(value m, value machine, value verbose, value loops_too) {
  TargetMachine *tm = *reinterpret_cast<TargetMachine **>(Data_custom_val(machine));
  LoopAnalysisManager loops;
  FunctionAnalysisManager functions;
  CGSCCAnalysisManager components;
  ModuleAnalysisManager modules;
  PassBuilder builder(tm);
  builder.registerModuleAnalyses(modules);
  builder.registerCGSCCAnalyses(components);
  builder.registerFunctionAnalyses(functions);
  builder.registerLoopAnalyses(loops);
  builder.crossRegisterProxies(loops, functions, components, modules);
  int n = 0;
  for (auto &f : *module_from(m)) {
    if (f.isDeclaration()) continue;
    bool written = inlined(f);
    if (one_copy(f, Bool_val(loops_too)) || written) {
      builder.buildFunctionSimplificationPipeline(OptimizationLevel::O2, ThinOrFullLTOPhase::None).run(f, functions);
      functions.invalidate(f, PreservedAnalyses::none());
    }
    /* Gives each loop an entry and exits that no other code shares. */
    functions.invalidate(f, LoopSimplifyPass().run(f, functions));
    if (Bool_val(loops_too)) prove(f, functions, Bool_val(verbose));
    std::vector<Asked> asked;
    if (widen(f, Bool_val(verbose), asked, functions.getResult<TargetIRAnalysis>(f))) {
      LoopVectorizePass().run(f, functions);
      functions.invalidate(f, PreservedAnalyses::none());
      shared(f);
      /* LLVM marks the scalar loop that it leaves for the last passes. */
      for (auto &[back, site, inside] : asked) {
        auto *id = back ? cast<Instruction>(back)->getMetadata(LLVMContext::MD_loop) : nullptr;
        bool done = !back || (id && findOptionMDForLoopID(id, "llvm.loop.isvectorized"));
        if (!done) cast<Instruction>(back)->setMetadata(LLVMContext::MD_loop, nullptr);
        zane_verdict(site, done ? "simd" : "scalar", done ? "" : "LLVM refused it");
        if (done)
          for (auto &s : inside) zane_verdict(s, "inside", site);
        if (Bool_val(verbose))
          errs() << (done ? "independent loop widened in " : "independent loop refused by LLVM in ") << f.getName() << "\n";
      }
      n++;
    }
  }
  return Val_int(n);
}
