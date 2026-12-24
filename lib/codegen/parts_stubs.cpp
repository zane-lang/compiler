/* Experimental (docs/experiments/fast-run): a module emitted as many small
   objects, each kept under a hash of what it is made from, so a build emits
   again only the parts an edit changed, several at once.

   The module's definitions are dealt into parts by a hash of their names. A
   function's blocks are moved, not copied, into its part, and what it uses is
   declared there. A symbol only this module saw becomes a hidden one, with a
   suffix no other object's symbols have. A constant whose address means
   nothing, such as a string's bytes, is copied into each part that uses it
   and numbered there, so its number in the whole module, which an edit
   anywhere shifts, changes no other part. */

#include "llvm/ADT/StringExtras.h"
#include "llvm/Bitcode/BitcodeReader.h"
#include "llvm/Bitcode/BitcodeWriter.h"
#include "llvm/IR/Constants.h"
#include "llvm/IR/GlobalVariable.h"
#include "llvm/IR/LegacyPassManager.h"
#include "llvm/IR/Module.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/FileSystem.h"
#include "llvm/Support/MD5.h"
#include "llvm/Support/MemoryBuffer.h"
#include "llvm/Support/SHA256.h"
#include "llvm/Support/raw_ostream.h"
#include "llvm/Target/TargetMachine.h"
#include "llvm/Transforms/Utils/ValueMapper.h"

#include <atomic>
#include <memory>
#include <string>
#include <thread>
#include <vector>

extern "C" {
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
}

using namespace llvm;

namespace {

/* Whether each part that uses [g] may hold its own copy. */
bool copied(const GlobalValue *g) {
  auto *v = dyn_cast<GlobalVariable>(g);
  return v && v->hasPrivateLinkage() && v->isConstant() && v->hasGlobalUnnamedAddr() && v->hasInitializer() &&
         !v->isThreadLocal() && !v->hasSection() && !v->hasComdat();
}

struct Part;

/* Gives a part its own declaration, or copy, of each global it uses. */
struct Declarer : ValueMaterializer {
  Part &part;
  explicit Declarer(Part &p) : part(p) {}
  Value *materialize(Value *v) override;
};

struct Part {
  std::unique_ptr<Module> module;
  ValueToValueMapTy map;
  Declarer declarer;
  unsigned copies = 0;

  Part(Module &from, const std::string &name) : module(new Module(name, from.getContext())), declarer(*this) {
    module->setTargetTriple(from.getTargetTriple());
    module->setDataLayout(from.getDataLayout());
    module->setPICLevel(from.getPICLevel());
    module->setPIELevel(from.getPIELevel());
    if (auto *flags = from.getModuleFlagsMetadata()) {
      auto *own = module->getOrInsertModuleFlagsMetadata();
      own->clearOperands();
      for (auto *f : flags->operands()) own->addOperand(f);
    }
  }
  Constant *mapped(Constant *c) { return MapValue(c, map, RF_None, nullptr, &declarer); }
  GlobalValue *declare(GlobalValue *g) {
    if (auto known = map.find(g); known != map.end()) return cast<GlobalValue>(known->second);
    GlobalValue *made;
    if (auto *f = dyn_cast<Function>(g)) {
      auto *d = Function::Create(f->getFunctionType(), GlobalValue::ExternalLinkage, f->getAddressSpace(), f->getName(),
                                 module.get());
      made = d;
      map[g] = made;
      d->copyAttributesFrom(f);
      d->setPersonalityFn(nullptr);
      d->setPrefixData(nullptr);
      d->setPrologueData(nullptr);
    } else {
      auto *v = cast<GlobalVariable>(g);
      bool copy = copied(v);
      auto *d = new GlobalVariable(*module, v->getValueType(), v->isConstant(),
                                   copy ? v->getLinkage() : GlobalValue::ExternalLinkage, nullptr,
                                   copy ? "copied." + Twine(copies++) : Twine(v->getName()), nullptr,
                                   v->getThreadLocalMode(), v->getAddressSpace());
      made = d;
      map[g] = made;
      d->copyAttributesFrom(v);
      if (copy) d->setInitializer(mapped(v->getInitializer()));
    }
    if (made->isDeclaration() && g->hasExternalWeakLinkage()) made->setLinkage(GlobalValue::ExternalWeakLinkage);
    return made;
  }
  void own_comdat(GlobalObject *to, const GlobalObject *from) {
    if (auto *c = from->getComdat()) {
      auto *own = module->getOrInsertComdat(c->getName());
      own->setSelectionKind(c->getSelectionKind());
      to->setComdat(own);
    }
  }
  /* A definition the program does not reach in its own part stays: another
     part may use it. */
  static GlobalValue::LinkageTypes kept(GlobalValue::LinkageTypes l) {
    if (l == GlobalValue::LinkOnceODRLinkage) return GlobalValue::WeakODRLinkage;
    if (l == GlobalValue::LinkOnceAnyLinkage) return GlobalValue::WeakAnyLinkage;
    return l;
  }
  void take(Function *f) {
    auto *own = cast<Function>(declare(f));
    if (f->hasPersonalityFn()) own->setPersonalityFn(mapped(f->getPersonalityFn()));
    if (f->hasPrefixData()) own->setPrefixData(mapped(f->getPrefixData()));
    if (f->hasPrologueData()) own->setPrologueData(mapped(f->getPrologueData()));
    SmallVector<std::pair<unsigned, MDNode *>, 4> metadata;
    f->getAllMetadata(metadata);
    for (auto &[kind, node] : metadata) own->addMetadata(kind, *node);
    own->splice(own->begin(), f);
    for (auto [mine, theirs] : zip(own->args(), f->args())) {
      mine.takeName(&theirs);
      theirs.replaceAllUsesWith(&mine);
    }
    RemapFunction(*own, map, RF_IgnoreMissingLocals | RF_NoModuleLevelChanges, nullptr, &declarer);
    own->setLinkage(kept(f->getLinkage()));
    own_comdat(own, f);
  }
  void take(GlobalVariable *v) {
    auto *own = cast<GlobalVariable>(declare(v));
    own->setInitializer(mapped(v->getInitializer()));
    own->setLinkage(kept(v->getLinkage()));
    own_comdat(own, v);
  }
};

Value *Declarer::materialize(Value *v) {
  auto *g = dyn_cast<GlobalValue>(v);
  return g && g->getParent() != part.module.get() ? part.declare(g) : nullptr;
}

/* The object of the module in [bitcode], written to [path] whole. */
std::string emit(const TargetMachine &like, StringRef bitcode, const std::string &path) {
  LLVMContext context;
  auto module = parseBitcodeFile(MemoryBufferRef(bitcode, "part"), context);
  if (!module) return toString(module.takeError());
  std::unique_ptr<TargetMachine> tm(like.getTarget().createTargetMachine(
      like.getTargetTriple(), like.getTargetCPU(), like.getTargetFeatureString(), like.Options,
      like.getRelocationModel(), like.getCodeModel(), like.getOptLevel()));
  SmallVector<char, 0> object;
  raw_svector_ostream out(object);
  legacy::PassManager passes;
  if (tm->addPassesToEmitFile(passes, out, nullptr, CodeGenFileType::ObjectFile)) return "the target emits no objects";
  passes.run(**module);
  if (auto error = writeToOutput(path, [&](raw_ostream &to) {
        to.write(object.data(), object.size());
        return Error::success();
      }))
    return toString(std::move(error));
  return "";
}

template <class T> T *from_val(value v) { return reinterpret_cast<T *>(v & ~(value)1); }

} // namespace

/* A hash of what [m] holds, for tier 0 and tier 1 to be told from another
   program's (Tiers.fingerprint). */
extern "C" value zane_module_hash(value m) {
  CAMLparam1(m);
  SmallVector<char, 0> bitcode;
  raw_svector_ostream out(bitcode);
  WriteBitcodeToFile(*from_val<Module>(m), out);
  auto hash = MD5::hash(ArrayRef<uint8_t>(reinterpret_cast<uint8_t *>(bitcode.data()), bitcode.size()));
  CAMLreturn(caml_copy_string(toHex(hash, true).c_str()));
}

/* The objects of [m]'s definitions, which leave it, in at most [count]
   parts: [Ok] with each object's path in [dir], or [Error] with why. The
   answer is [Ok []] and [m] is unchanged when it holds something no part can
   take. [identity] tells one compiler's objects from another's. */
extern "C" value zane_emit_parts(value m, value machine, value dir, value identity, value count) {
  CAMLparam5(m, machine, dir, identity, count);
  CAMLlocal4(result, list, cell, text);
  Module *from = from_val<Module>(m);
  /* The bindings keep a target machine in a custom block. */
  auto *tm = *reinterpret_cast<TargetMachine **>(Data_custom_val(machine));
  auto answer = [&](int tag, value v) {
    text = v;
    result = caml_alloc(1, tag);
    Store_field(result, 0, text);
    return result;
  };
  if (!from->alias_empty() || !from->ifunc_empty() || !from->getModuleInlineAsm().empty())
    CAMLreturn(answer(0, Val_emptylist));

  std::vector<GlobalObject *> definitions;
  for (auto &v : from->globals())
    if (!v.isDeclaration() && !v.hasAvailableExternallyLinkage() && !copied(&v)) definitions.push_back(&v);
  for (auto &f : *from)
    if (!f.isDeclaration() && !f.hasAvailableExternallyLinkage()) definitions.push_back(&f);
  unsigned unnamed = 0;
  for (auto *g : definitions)
    if (g->hasLocalLinkage()) {
      g->setName((g->hasName() ? g->getName() : "unnamed." + Twine(unnamed++)) + ".part");
      g->setLinkage(GlobalValue::ExternalLinkage);
      g->setVisibility(GlobalValue::HiddenVisibility);
    }

  size_t n = Long_val(count);
  std::vector<std::unique_ptr<Part>> parts(n);
  for (auto *g : definitions) {
    /* A comdat's members stay together, as do the arrays LLVM names. */
    StringRef name = g->getComdat() ? g->getComdat()->getName() : g->getName();
    size_t i = name.starts_with("llvm.") ? 0 : MD5Hash(name) % n;
    if (!parts[i]) parts[i] = std::make_unique<Part>(*from, "part");
    if (auto *f = dyn_cast<Function>(g)) parts[i]->take(f);
    else parts[i]->take(cast<GlobalVariable>(g));
  }

  std::string key = String_val(identity);
  for (StringRef s : {StringRef(tm->getTargetTriple().str()), tm->getTargetCPU(), tm->getTargetFeatureString()})
    key += "\n" + s.str();
  struct Job {
    SmallVector<char, 0> bitcode;
    std::string path, error;
  };
  std::vector<std::string> paths;
  std::vector<Job> jobs;
  for (auto &p : parts) {
    if (!p) continue;
    Job job;
    raw_svector_ostream out(job.bitcode);
    WriteBitcodeToFile(*p->module, out);
    SHA256 hash;
    hash.update(key);
    hash.update(ArrayRef<uint8_t>(reinterpret_cast<uint8_t *>(job.bitcode.data()), job.bitcode.size()));
    job.path = std::string(String_val(dir)) + "/" + toHex(hash.final(), true) + ".o";
    paths.push_back(job.path);
    if (sys::fs::exists(job.path)) {
      /* The oldest objects are removed first (Build.trim). */
      int fd;
      if (!sys::fs::openFileForWrite(job.path, fd, sys::fs::CD_OpenExisting, sys::fs::OF_Append)) {
        (void)sys::fs::setLastAccessAndModificationTime(fd, std::chrono::system_clock::now());
        sys::fs::file_t file = sys::fs::convertFDToNativeFile(fd);
        (void)sys::fs::closeFile(file);
      }
    } else
      jobs.push_back(std::move(job));
  }
  parts.clear();

  std::sort(jobs.begin(), jobs.end(), [](const Job &a, const Job &b) { return a.bitcode.size() > b.bitcode.size(); });
  std::atomic<size_t> next{0};
  auto work = [&] {
    for (size_t i; (i = next++) < jobs.size();)
      jobs[i].error = emit(*tm, StringRef(jobs[i].bitcode.data(), jobs[i].bitcode.size()), jobs[i].path);
  };
  std::vector<std::thread> workers;
  size_t threads = std::min<size_t>(jobs.size(), std::max(1u, std::thread::hardware_concurrency()));
  for (size_t i = 1; i < threads; i++) workers.emplace_back(work);
  work();
  for (auto &w : workers) w.join();
  for (auto &job : jobs)
    if (!job.error.empty()) CAMLreturn(answer(1, caml_copy_string(job.error.c_str())));

  list = Val_emptylist;
  for (size_t i = paths.size(); i-- > 0;) {
    text = caml_copy_string(paths[i].c_str());
    cell = caml_alloc(2, 0);
    Store_field(cell, 0, text);
    Store_field(cell, 1, list);
    list = cell;
  }
  CAMLreturn(answer(0, list));
}
