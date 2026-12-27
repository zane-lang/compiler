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

   The outer-loop vectorizer makes a vector of every value, also of one that
   is the same in all lanes, so an element the inner loop reads for every lane
   becomes a gather from one address. [shared] makes each a load again. */

#include "llvm/Analysis/LoopInfo.h"
#include "llvm/Analysis/VectorUtils.h"
#include "llvm/IR/Dominators.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/IntrinsicInst.h"
#include "llvm/IR/Module.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Target/TargetMachine.h"
#include "llvm/Transforms/Utils/Cloning.h"
#include "llvm/Transforms/Vectorize/LoopVectorize.h"

#include <map>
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

/* Makes [c] start at 0: its uses read the new counter plus the old start. */
static void from_zero(Loop *l, Counter &c) {
  auto *before = l->getLoopPreheader();
  Value *start = c.phi->getIncomingValueForBlock(before);
  if (auto *k = dyn_cast<ConstantInt>(start))
    if (k->isZero() && !c.early) return;
  Type *t = c.phi->getType();
  auto *phi = PHINode::Create(t, 2, "from0", c.phi->getIterator());
  IRBuilder<> in(&*l->getHeader()->getFirstInsertionPt());
  Value *was = in.CreateAdd(phi, start, "", /*NUW=*/c.next->hasNoUnsignedWrap(), /*NSW=*/c.next->hasNoSignedWrap());
  IRBuilder<> at(c.test);
  Value *next = at.CreateAdd(phi, ConstantInt::get(t, 1), "", true, true);
  IRBuilder<> ahead(before->getTerminator());
  Value *bound = ahead.CreateSub(c.test->getOperand(c.bound), start);
  c.test->setOperand(c.bound, c.early ? ahead.CreateAdd(bound, ConstantInt::get(t, 1)) : bound);
  c.test->setOperand(1 - c.bound, next);
  phi->addIncoming(ConstantInt::get(t, 0), before);
  phi->addIncoming(next, l->getLoopLatch());
  c.phi->replaceAllUsesWith(was);
  c.phi->eraseFromParent();
  if (c.next->use_empty()) c.next->eraseFromParent();
}

/* Whether [v] may differ between passes of [l], whose counter is [counter]:
   whether it is computed in [l] from the counter. */
static bool varies(Value *v, Loop *l, PHINode *counter, unsigned depth = 0) {
  if (v == counter) return true;
  auto *i = dyn_cast<Instruction>(v);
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
    if (&p != counters[0].second.phi) return "a value carried from pass to pass";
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

static bool widen(Function &f, bool verbose, std::vector<WeakTrackingVH> &asked) {
  DominatorTree dt(f);
  LoopInfo li(dt);
  bool any = false;
  for (Loop *l : li.getLoopsInPreorder()) {
    if (!marked(l)) continue;
    if (l->isInnermost()) {
      l->getLoopLatch()->getTerminator()->setMetadata(LLVMContext::MD_loop, nullptr);
      if (verbose) errs() << "independent loop with no loop in it left to LLVM in " << f.getName() << "\n";
      continue;
    }
    std::vector<std::pair<Loop *, Counter>> counters;
    std::string why = refused(l, counters);
    if (verbose && !why.empty()) errs() << "independent loop left scalar in " << f.getName() << ": it holds " << why << "\n";
    l->getLoopLatch()->getTerminator()->setMetadata(LLVMContext::MD_loop, nullptr);
    if (!why.empty()) continue;
    for (auto &[inner, c] : counters) from_zero(inner, c);
    unscoped(l);
    auto &x = f.getContext();
    Metadata *enable[] = {MDString::get(x, "llvm.loop.vectorize.enable"),
                          ConstantAsMetadata::get(ConstantInt::getTrue(x))};
    Metadata *ops[] = {nullptr, MDNode::get(x, enable)};
    MDNode *id = MDNode::getDistinct(x, ops);
    id->replaceOperandWith(0, id);
    l->setLoopID(id);
    asked.push_back(l->getLoopLatch()->getTerminator());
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

extern "C" value zane_widen(value m, value machine, value verbose) {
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
    if (inlined(f)) {
      builder.buildFunctionSimplificationPipeline(OptimizationLevel::O2, ThinOrFullLTOPhase::None).run(f, functions);
      functions.invalidate(f, PreservedAnalyses::none());
    }
    std::vector<WeakTrackingVH> asked;
    if (widen(f, Bool_val(verbose), asked)) {
      LoopVectorizePass().run(f, functions);
      functions.invalidate(f, PreservedAnalyses::none());
      shared(f);
      /* LLVM marks the scalar loop that it leaves for the last passes. */
      for (auto &back : asked) {
        auto *id = back ? cast<Instruction>(back)->getMetadata(LLVMContext::MD_loop) : nullptr;
        bool done = !back || (id && findOptionMDForLoopID(id, "llvm.loop.isvectorized"));
        if (!done) cast<Instruction>(back)->setMetadata(LLVMContext::MD_loop, nullptr);
        if (Bool_val(verbose))
          errs() << (done ? "independent loop widened in " : "independent loop refused by LLVM in ") << f.getName() << "\n";
      }
      n++;
    }
  }
  return Val_int(n);
}
