# Decisions

Every numbered decision of the design notes, by note. A label's key names
its note, so `sem-D9` is decision D9 of `semantics.md`. This file is
written by `just decisions`; `just check-decisions` fails when it is out of
date, or when a file cites a label no note defines.

## [`comptime.md`](design/comptime.md)

- **ct-K1** The checker decides what the tree shows.
- **ct-K2** A local is computed again from the statements before the call.
- **ct-K3** A marked call is lifted into a lambda of no parameters.
- **ct-K4** Every build evaluates marked calls, between lowering and stage 5.
- **ct-K5** A marked call's run takes no budget.
- **ct-K6** What a run may read.
- **ct-K7** A write is found from the code, before the run.
- **ct-K8** A remembered call is remembered only when it read nothing.
- **ct-K9** A run that cannot finish names its call.

## [`ffi.md`](design/ffi.md)

- **ffi-F1** The C front end is a clang linked into `zanec`, of the compiler's own LLVM.
- **ffi-F2** Every C source is compiled with fixed flags first, then the package's settings.
- **ffi-F3** One package's C is one module, cached by what it was made from.
- **ffi-F4** Archives and system libraries go to the link.
- **ffi-F5** `zanec` reads a package's `package.coda` itself.
- **ffi-F6** Interface declarations are read from clang's AST, not parsed by the compiler.
- **ffi-F7** The TST knows foreign verbs, handles and foreign capabilities.
- **ffi-F8** Generated C does every call, so the compiler implements no C ABI.
- **ffi-F9** A package's C globals are renamed before its module is linked.
- **ffi-F10** A foreign call is one CGT node, with its arguments laid out for C.
- **ffi-F11** A function value of a C-compatible type is the address of a C function.
- **ffi-F12** A handle is a pointer whose end calls its free thunk.
- **ffi-F23** Calls that reach the same outside state take turns.
- **ffi-F13** An optimized build links the C into the Zane module.
- **ffi-F14** An unoptimized build compiles the C apart.
- **ffi-F15** A release archive holds a package build's object, C included, and the objects of its sources holding assembly.
- **ffi-F16** Stage 5 evaluates C by interpreting its LLVM IR.
- **ffi-F17** A foreign call is classed by its signature.
- **ffi-F18** Values cross between the evaluators in the target's C layout.
- **ffi-F19** C evaluation spends the fold's budget.
- **ffi-F20** An exported lambda is a C entry under its C name.
- **ffi-F21** A plugin package builds into a dynamic library.
- **ffi-F22** C holds an object in a top-level scope of its own.

## [`interleaving.md`](design/interleaving.md)

- **il-I1** The loops that qualify
- **il-I2** The loop body as a state machine
- **il-I3** How a walk ends, and how the loop stops
- **il-I4** Results in iteration order
- **il-I5** The size gate
- **il-I6** Where it goes
- **il-I7** How it is tested and measured
- **il-I8** Open questions for review
- **il-I9** What the first version builds

## [`language-server.md`](design/language-server.md)

- **lsp-D1** The server is part of `zanec`.
- **lsp-D2** Editors start `zane lsp`.
- **lsp-D3** A project's builds come from `zane builds`.
- **lsp-D4** A file is checked in the first build that holds it.
- **lsp-D5** Semantics records each name it resolves.
- **lsp-D6** A generic body that nothing instantiates is still answered.
- **lsp-D7** A document that does not parse keeps its last parse.
- **lsp-D8** Completion writes a placeholder at the cursor.
- **lsp-D9** Positions count UTF-8 bytes when the editor allows.
- **lsp-D10** One thread reads, and the main thread answers in order.
- **lsp-D11** The protocol is handled in the server itself.
- **lsp-D12** C code compiles once per build.
- **lsp-D13** Semantic tokens mark identifiers only.
- **lsp-D14** Rename edits identifiers the project declares.
- **lsp-D15** A problem without a span goes where an editor shows it.
- **lsp-D16** The Neovim client is `zane-nvim`.
- **lsp-D17** Intrinsics are answered from a table, as declarations are from source.
- **lsp-D18** An editor shows package names without stamps.
- **lsp-D19** An edit costs only what it changes.
- **lsp-D20** An import is completed from the build's flags.
- **lsp-D21** A method of any subject sorts last.
- **lsp-D22** `Type.` offers every member written after a type.
- **lsp-D23** The overloads of an identifier share one completion item.

## [`lowering.md`](design/lowering.md)

- **low-L1** Codegen emits LLVM IR, and the CGT is shaped for it.
- **low-L2** Codegen builds the module through LLVM's OCaml bindings.
- **low-L3** The CGT is a tree, not a control-flow graph.
- **low-L4** Only instances.
- **low-L5** Concepts become primitives, and every type has a layout.
- **low-L6** Calls name one function and pass places.
- **low-L7** A result is written into a destination the caller names.
- **low-L8** Each scope is an arena, entered and drained by name.
- **low-L9** Storage operations are CGT nodes, each a call into the runtime or a few instructions.
- **low-L10** A place is an address inside a call, and a reference is one when stored.
- **low-L11** A block-taking verb is expanded at its call site.
- **low-L12** A verb has up to three outcomes, and a call checks for them.
- **low-L13** `match` is a switch on a tag.
- **low-L14** A lambda is a top-level function.
- **low-L15** One LLVM module per program.
- **low-L16** Constants live in the program's scope.
- **low-L17** The runtime is written in C and linked with every program.

## [`memoization.md`](design/memoization.md)

- **memo-M1** Which functions get a table
- **memo-M2** A function becomes four
- **memo-M3** A function stops looking when looking does not pay
- **memo-M4** A loop picks its version once
- **memo-M5** What a remembered call changes

## [`optimization.md`](design/optimization.md)

- **opt-O1** Stage 5 is a library of its own, over the CGT.
- **opt-O2** Only an optimized build runs it.
- **opt-O12** Each kind of build puts one speed first.
- **opt-O10** Package boundaries do not block optimization.
- **opt-O11** Stage 5 does what LLVM cannot, and LLVM does the rest.
- **opt-O3** A value is known unless it depends on an input.
- **opt-O4** An output is replayed where it was made.
- **opt-O5** The evaluator models a program's meaning, not where its bytes are.
- **opt-O6** Each function is folded from the leaves up, within a budget.
- **opt-O7** A folded value is written as the code that builds it.
- **opt-O8** A spawned call runs where it is spawned.
- **opt-O9** Package constants fold first.

## [`semantics.md`](design/semantics.md)

- **sem-D1** The TST is the output of name resolution and type checking. Every other semantic check is an analysis *over* the finished TST.
- **sem-D2** Semantics takes a set of packages: the root plus its dependencies, each given as a directory.
- **sem-D3** The compiler never names `core`.
- **sem-D4** Diagnostics accumulate.
- **sem-D5** An `alias` is expanded when it is resolved, and a `type` gets an identity of its own.
- **sem-D6** Every expression's type is computed from its parts alone; no expected type flows down.
- **sem-D7** Names become references.
- **sem-D8** Calls name their callee, and `Call_form` goes.
- **sem-D9** Every inserted implicit constructor is a node.
- **sem-D10** Constructor calls resolve to their real construct.
- **sem-D11** Facts for later analyses live beside the tree, not in it.
- **sem-D12** A generic verb's body is checked once where it is declared and once per instantiation.
- **sem-D13** A member read takes an abort handler.
- **sem-D14** No declaration reuses an identifier visible where it appears.
- **sem-D15** A parameterized package is checked once where it is declared, and each of its instances is a package of its own, made in pass 2.

## [`separate-compilation.md`](design/separate-compilation.md)

- **sep-C1** A compilation generates code for its first package and every package that shares its stamp.
- **sep-C2** A dependency is read from source.
- **sep-C3** `--object OUT` writes an object file for each of the project's packages.
- **sep-C10** A package is known by its identity, and imports through its own keys.
- **sep-C13** A build holds only the packages it reaches.
- **sep-C4** A generic instance is emitted where it is needed, and named by its home package.
- **sep-C5** Every symbol a library defines carries the `!` placeholder.
- **sep-C6** A reference to a dependency's symbol is written already stamped.
- **sep-C7** A program links its root object, its dependencies' objects, and the runtime.
- **sep-C8** Walk tables stay private to each object.
- **sep-C9** `zanec --rewrite STAMP INPUT OUTPUT` turns a library's placeholder into its stamp.
- **sep-C11** `zanec --remap FROM TO INPUT OUTPUT` moves an object's references from one version of a package to another.
- **sep-C12** A caller can see a dependency's body without defining it.

## [`tiers.md`](design/tiers.md)

- **tier-T1** `--build OUT --tiered` makes tier 0, and `--tier-up OUT` makes tier 1.
- **tier-T2** Tier 1 is a lighter optimized build than `--optimize`.
- **tier-T3** Both tiers emit the same module, and each carries its fingerprint.
- **tier-T4** Tier 0 calls its own functions through slots.
- **tier-T5** Tier 1 imports everything it does not define.
- **tier-T6** Tier 0 lists what tier 1 may import.
- **tier-T7** The start function hands the runtime the slots.
- **tier-T8** `ZANE_TIER_WAIT=1` loads tier 1 before `main` runs.
- **tier-T9** Tier 1 arrives whole.
- **tier-T10** The cache keeps the newest 32 tier-1 libraries.
- **tier-T11** A shared library is linked as a program is.
- **tier-T12** Tier 1 replays the clock readings of tier 0.
- **tier-T13** Tier 0's object code is kept in parts.
- **tier-T14** The compiler reads the objects to link after it has checked the program.
- **tier-T15** A build lists the files its program was made from.
- **tier-T16** Tier 0 checks a program beside lowering it.
