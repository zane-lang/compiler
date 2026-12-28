/* The verdicts of the report of `ZANE_SIMD_REPORT=1` (simd_sites.h): the ones
   widen_stubs.cpp records, and the ones LLVM's loop and SLP vectorizers give
   as optimization remarks, which name a block of the loop they are about. */

#include "simd_sites.h"

#include "llvm/IR/DIBuilder.h"
#include "llvm/IR/DebugInfo.h"
#include "llvm/IR/DiagnosticHandler.h"
#include "llvm/IR/DiagnosticInfo.h"
#include "llvm/IR/Dominators.h"
#include "llvm/IR/IntrinsicInst.h"
#include "llvm/IR/Module.h"
#include "llvm-c/Core.h"

#include <set>
#include <tuple>

extern "C" {
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
}

using namespace llvm;

static std::set<std::tuple<std::string, std::string, std::string>> verdicts;

/* The sites of the module's calls into `core`. The debug location that [watch]
   gives such a call has the call's place here, counted from 1, as its line. */
static std::vector<std::string> calls;

static MDNode *note_of(MDNode *id) {
  if (!id) return nullptr;
  for (unsigned i = 1; i < id->getNumOperands(); i++)
    if (auto *n = dyn_cast_or_null<MDNode>(id->getOperand(i)))
      if (n->getNumOperands() == 2)
        if (auto *s = dyn_cast_or_null<MDString>(n->getOperand(0)))
          if (s->getString() == "zane.at") return n;
  return nullptr;
}

static DILocation *location_of(MDNode *id) {
  if (!id) return nullptr;
  for (unsigned i = 1; i < id->getNumOperands(); i++)
    if (auto *at = dyn_cast_or_null<DILocation>(id->getOperand(i))) return at;
  return nullptr;
}

/* LLVM's inliner adds the location of the call it writes out to the locations
   of the code it copies, so a loop's location leads through the calls it came
   from, the innermost first. A site that is a function's symbol, `@...`, is
   replaced by the site of the call of it. */
std::string zane_site(MDNode *id) {
  auto *note = note_of(id);
  if (!note) return "";
  std::string site = cast<MDString>(note->getOperand(1))->getString().str();
  auto *at = location_of(id);
  while (site[0] == '@' && at && (at = at->getInlinedAt())) {
    if (at->getLine() == 0 || at->getLine() > calls.size()) break;
    site = calls[at->getLine() - 1];
  }
  return site;
}

void zane_set_loop(Loop *l, std::initializer_list<Metadata *> options) {
  auto *end = l->getLoopLatch()->getTerminator();
  SmallVector<Metadata *, 4> ops{nullptr};
  ops.append(options.begin(), options.end());
  auto *old = end->getMetadata(LLVMContext::MD_loop);
  if (auto *note = note_of(old)) ops.push_back(note);
  if (auto *at = location_of(old)) ops.push_back(at);
  if (ops.size() == 1) {
    end->setMetadata(LLVMContext::MD_loop, nullptr);
    return;
  }
  MDNode *id = MDNode::getDistinct(end->getContext(), ops);
  id->replaceOperandWith(0, id);
  end->setMetadata(LLVMContext::MD_loop, id);
}

void zane_verdict(const std::string &site, const char *kind, const std::string &detail) {
  if (!site.empty()) verdicts.insert({site, kind, detail});
}

/* The site of the innermost loop around [b] that has one. */
static std::string around(const BasicBlock *b) {
  if (!b || !b->getParent()) return "";
  DominatorTree dt(*const_cast<Function *>(b->getParent()));
  LoopInfo li(dt);
  for (Loop *l = li.getLoopFor(b); l; l = l->getParentLoop())
    if (note_of(l->getLoopID())) return zane_site(l->getLoopID());
  return "";
}

/* The site of the loop [b] heads. */
static std::string headed(const BasicBlock *b) {
  if (!b) return "";
  for (auto *p : predecessors(b))
    if (auto *id = p->getTerminator()->getMetadata(LLVMContext::MD_loop))
      if (note_of(id)) return zane_site(id);
  return "";
}

namespace {
struct Listener : DiagnosticHandler {
  std::unique_ptr<DiagnosticHandler> before;
  static bool ours(StringRef pass) { return pass == "loop-vectorize" || pass == "slp-vectorizer"; }
  bool isAnalysisRemarkEnabled(StringRef pass) const override { return ours(pass); }
  bool isMissedOptRemarkEnabled(StringRef pass) const override { return pass == "loop-vectorize"; }
  bool isPassedOptRemarkEnabled(StringRef pass) const override { return ours(pass); }
  bool isAnyRemarkEnabled() const override { return true; }
  bool handleDiagnostics(const DiagnosticInfo &d) override {
    if (d.getKind() < DK_FirstRemark || d.getKind() > DK_LastRemark) return before && before->handleDiagnostics(d);
    auto *r = dyn_cast<DiagnosticInfoIROptimization>(&d);
    if (!r) return true;
    auto *b = r->getCodeRegion();
    if (r->getPassName() == "slp-vectorizer") {
      if (r->isPassed()) zane_verdict(around(b), "part", "");
    } else {
      /* A loop LLVM only interleaves runs scalar operations. */
      bool simd = r->isPassed() && StringRef(r->getMsg()).starts_with("vectorized loop");
      if (simd || !r->isPassed()) zane_verdict(headed(b), simd ? "simd" : "scalar", r->getMsg());
    }
    return true;
  }
};
} // namespace

static Module *module_from(value m) { return unwrap((LLVMModuleRef)((m) & ~(value)1)); }

/* Gives each function of [module] a debug scope, and each call and each loop
   with a site a location, which [zane_site] reads after LLVM's inliner has
   extended them. [zane_simd_verdicts] removes them all, so the program holds no
   debug information. */
static void locate(Module *module) {
  auto &x = module->getContext();
  DIBuilder builder(*module);
  auto *file = builder.createFile("report", ".");
  builder.createCompileUnit(dwarf::DW_LANG_C, file, "zanec", true, "", 0);
  auto *type = builder.createSubroutineType(builder.getOrCreateTypeArray({}));
  auto kind = x.getMDKindID("zane.from");
  calls.clear();
  for (auto &f : *module) {
    if (f.isDeclaration() || f.getSubprogram()) continue;
    auto *scope = builder.createFunction(file, f.getName(), f.getName(), file, 1, type, 1, DINode::FlagZero,
                                         DISubprogram::SPFlagDefinition);
    f.setSubprogram(scope);
    for (auto &b : f)
      for (auto &i : b) {
        if (isa<CallBase>(i) && !isa<IntrinsicInst>(i)) {
          unsigned line = 0;
          if (auto *from = i.getMetadata(kind)) {
            calls.push_back(cast<MDString>(from->getOperand(0))->getString().str());
            line = calls.size();
          }
          i.setDebugLoc(DILocation::get(x, line, 0, scope));
        }
        auto *id = i.getMetadata(LLVMContext::MD_loop);
        if (!note_of(id)) continue;
        SmallVector<Metadata *, 4> ops(id->op_begin(), id->op_end());
        ops.push_back(DILocation::get(x, 1, 0, scope));
        auto *located = MDNode::getDistinct(x, ops);
        located->replaceOperandWith(0, located);
        i.setMetadata(LLVMContext::MD_loop, located);
      }
  }
  builder.finalize();
}

/* Starts to listen to what LLVM's vectorizers report about [m]'s loops, and
   records every loop that has a site. */
extern "C" value zane_simd_watch(value m) {
  Module *module = module_from(m);
  verdicts.clear();
  locate(module);
  for (auto &f : *module)
    for (auto &b : f)
      if (auto *end = b.getTerminator())
        zane_verdict(zane_site(end->getMetadata(LLVMContext::MD_loop)), "seen", "");
  auto listener = std::make_unique<Listener>();
  listener->before = module->getContext().getDiagnosticHandler();
  module->getContext().setDiagnosticHandler(std::move(listener), true);
  return Val_unit;
}

/* Stops listening, records which loops are left in [m] and whether each holds
   another, and returns every verdict as (site, kind, detail). */
extern "C" value zane_simd_verdicts(value m) {
  CAMLparam0();
  CAMLlocal3(list, cell, row);
  Module *module = module_from(m);
  auto handler = module->getContext().getDiagnosticHandler();
  module->getContext().setDiagnosticHandler(std::move(static_cast<Listener *>(handler.get())->before), true);
  for (auto &f : *module) {
    if (f.isDeclaration()) continue;
    DominatorTree dt(f);
    LoopInfo li(dt);
    for (Loop *l : li.getLoopsInPreorder())
      zane_verdict(zane_site(l->getLoopID()), l->isInnermost() ? "left" : "nest", "");
  }
  StripDebugInfo(*module);
  list = Val_emptylist;
  for (auto &[site, kind, detail] : verdicts) {
    row = caml_alloc_tuple(3);
    Store_field(row, 0, caml_copy_string(site.c_str()));
    Store_field(row, 1, caml_copy_string(kind.c_str()));
    Store_field(row, 2, caml_copy_string(detail.c_str()));
    cell = caml_alloc_small(2, Tag_cons);
    Field(cell, 0) = row;
    Field(cell, 1) = list;
    list = cell;
  }
  verdicts.clear();
  CAMLreturn(list);
}
