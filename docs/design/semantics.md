# Semantics: designing the TST

> **Status: built.** Stage 3 — the passes that turn the SST into the typed
> syntax tree — follows this design. Each decision is numbered (**sem-D1**…). The
> questions the first draft left open are answered in §8. Where the spec is
> silent and the compiler had to pick a rule, §9 records the rule it follows.

The **TST** is the SST with every name resolved and every expression typed
([`stages.md`](stages.md)). Where the SST answers "what was written, said one
way", the TST answers "what that means": which declaration each name is, which
overload each call picked, which implicit constructor each coercion site
inserted, and what type every expression has. No later stage should ever need
to repeat a lookup.

`lib/tst/` mirrors `lib/sst/` where it can: `model/nodes.ml` is the tree,
`render/to_tree_graph.ml` renders it, `render/to_span_text.ml` reads its spans
back out of the source, and `tst.ml` is the entry module. Unlike
`lib/sst/lower.ml`, the code that builds it is several passes (§3), because
each pass needs the tables the previous pass built. The subdirectories group the
modules by role; module names stay flat, so `passes/collect.ml` is `Collect`.
`Ty`, `Signature`, `Entries`, `Intrinsics`, `Traverse`, `Env` and `States`
each have an `.mli` listing the values other modules use:

| Module | Holds |
|---|---|
| `passes/assembly.ml` | The packages, read from their directories (§2) |
| `model/env.ml` | The declaration tables, each file's import map, and what a check produces: one `Env.t` per check, passed to every pass, its tables grouped by the pass that fills them (`names`, `types`, `verbs`, `instances`) and the `counters`, the read-only views of the groups, the `per_check` group (the diagnostics and `uses`, the record of resolved names, among them), and `Env.quietly`, the one way to run a check speculatively. `Env.t`'s type parameter lists the capabilities of the pass that holds it, so each pass's read set is a type (§3) |
| `passes/collect.ml` | Passes 1 and 2 |
| `passes/type_decls.ml` | Type-expression resolution, and pass 3 |
| `passes/type_kinds.ml` | The kind of a type, which `type_decls.ml` includes: whether a type is a value or a reference, where a `^` or `&` type or a concept type may stand, and whether a type satisfies a kind and its requirements |
| `passes/introductions.ml` | The introductions a verb's signature writes, as a list that passes 2, 4 and 5 query: which parameter introduces each type parameter, which type parameters a parameter marks, and whether a method's subject is a type parameter |
| `model/messages.ml` | The diagnostic messages that more than one module reports, such as the list of implicit constructors that make a conversion ambiguous, each worded once |
| `model/scope.ml` | The identifiers visible at a declaration, each with the span of its declaration, and `Scope.declare`, which reports a declaration that declares an identifier twice in one list or reuses one in scope (sem-D14) |
| `passes/verb_signatures.ml` | Pass 4 |
| `check/` | Pass 5: the recursive walk, one module per kind of construct (`expressions.ml`, `statements.ml`, `function_calls.ml` and the others `check.ml` lists), which `check.ml` assembles by handing its two recursive entry points to each body's first context as a record (`Context.walk`, read through `walk.ml`), and beside it the one resolution every form of call goes through (`call_sites.ml`), its scopes (`context.ml`), instantiation (`instances.ml`), the rule a local and a package constant are declared by (`declarations.ml`), each constant's type and value (`constants.ml`), overload resolution (`overloads.ml`), the arguments the checker supplies to a call (`supplied.ml`), `termination.ml`, `coverage.ml`, and `program.ml`, which runs the walk over every body |
| `model/ty.ml`, `model/signature.ml` | Types (§4), and the facts a call site needs about a verb |
| `model/fresh.ml` | `Fresh.t`, a counter of fresh ids that the pass numbering with it holds: `Env.counters` holds one each for declarations, type parameters, locals and deferred blocks, and a private counter in `Intrinsics` numbers the intrinsics' own type parameters, which end at `Intrinsics.last_param` |
| `model/call.ml` | The view of one resolved call that every analysis and lowering reads: each argument with the parameter it fills, that parameter's type at the call's instance, and its role (sem-D8) |
| `model/types.ml` | The type table pass 3 fills, the members a value of each type holds and the walk over those members, and each type's classification, which the checker and lowering both read (§4) |
| `model/intrinsic.ml` | The closed variants of the intrinsics: the primitive types, each intrinsic's lowering, and the row of its behaviour (§2) |
| `model/intrinsics.ml` | The intrinsic namespaces (sem-D3): each primitive type, each intrinsic's signature with its row, and the catalogue of the names a program writes in them, which the language server offers |
| `model/intrinsic_docs.ml` | A description of each intrinsic, which the language server shows (`language-server.md` lsp-D17) |
| `model/traverse.ml` | The children of each expression and statement, which the collecting analyses walk the tree by, and `Traverse.iter`, which visits every statement and expression of a body; its header names each collecting walk and the context it carries |
| `model/entries.ml` | The entries of an array or map literal by the part each falls in (elements, keys or values), and the entry types of its concept type, which a pass that steps into a literal reads (sem-D9); the module's header names the passes that still bind a literal's payload themselves, and why |
| `analyses/` | The analyses over the finished tree (sem-D1) |
| `model/uses.ml` | Each name a check resolved and its target, recorded when the language server asks (`language-server.md` lsp-D5) |
| `index.ml` | What the language server reads of a check: the recorded uses, and a description of each declaration, from the names, types and signatures of passes 1 to 4 |
| `semantics.ml` | The passes, run in order |

`just check-central-modules` holds the claims of `model/entries.ml`,
`model/intrinsics.ml`, `model/traverse.ml`, `model/env.ml` and
`model/messages.ml`: it fails when
a pass binds a literal's payload outside `model/entries.ml`, when a checker
module, pass, analysis or lowering module writes an intrinsic's spelling,
when an analysis names every expression constructor, or when a module
assigns a mutable field of a record that a view of `Env` hands out (a
package, a type's or an alias's entry) outside the pass that fills it, or
when a module writes out a message that `model/messages.ml` words, except
in the files `.github/scripts/central-modules` lists, each with its
reason.

Rules are cited against spec commit
[`e0b4249`](https://github.com/zane-lang/spec/tree/e0b4249), the current
`main`, which already carries the operand-order rule of spec#199. That is newer
than the `034f11a` pin in [`desugaring.md`](desugaring.md); nothing cited here
changed between the two. A diagnostic cites a section through
`Diagnostic.Cite`, and `just check-citations` fails when a cited section is
missing from the spec revision that `tests/citations/sections.txt` lists.

---

## 1. What the TST holds, and what runs over it later

Stage 3 is "semantics" — name resolution, type checking, and every other check
the spec states. Those are not all the same kind of work, and not all of them
belong in the pass that builds the tree.

**sem-D1. The TST is the output of name resolution and type checking. Every other
semantic check is an analysis *over* the finished TST.** An analysis reads the
tree and reports diagnostics; it adds no nodes. Where it produces a fact a
caller needs — a parameter's resting place — the fact goes in a
side table keyed by declaration, not into the tree.

That splits the work like this:

| Built with the tree (milestone 1) | Analyses over the tree (later) |
|---|---|
| Package assembly and imports ([`packages.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/packages.md) §2–§3) | Moves, stores and lifetimes ([`lifetimes.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/lifetimes.md) §1) |
| Type declarations, aliases, value-downstream ([`memory.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/memory.md) §2.10) | Resting places published with a signature ([`lifetimes.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/lifetimes.md) §1.11) |
| Signatures, inline generic parameters ([`generics.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/generics.md) §3–§4) | Read-only references: a reference derived from a parameter stays read-only ([`effects.md`](https://github.com/zane-lang/spec/blob/b0675d6/spec/effects.md) §4.4) |
| Overload identity and resolution ([`functions.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/functions.md) §4–§6) | `spawn` safety ([`concurrency.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/concurrency.md) §3–§4) |
| Implicit constructors at coercion sites ([`types.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/types.md) §4) | |
| `:`/`!` against `mut` ([`functions.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/functions.md) §2.5) | |
| No write to a read-only binding: an assignment or a `!` call ([`effects.md`](https://github.com/zane-lang/spec/blob/b0675d6/spec/effects.md) §4.1) | |
| Abort handlers: required, and every path ends ([`error-handling.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/error-handling.md) §3) | |
| `match` exhaustiveness and one result type ([`adt.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/adt.md) §5) | |
| Every path of a block-bodied verb returns ([`functions.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/functions.md) §3.5) | |
| A block never escapes: not returned, not stored, not a type argument of what a call builds ([`control-flow.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/control-flow.md) §2.2) | |

The left column is what the tree cannot be built without: a call cannot have a
callee until overloads are resolved, and cannot have a type until it has a
callee. The right column needs a resolved, typed tree and changes nothing in
it.

Block-taking verbs expanded at the call site (`control-flow.md` §2.3) are
neither. That is a lowering, and it belongs to the lowering stage, which builds the CGT.

Whether a call reads or writes capability-backed state
([`effects.md`](https://github.com/zane-lang/spec/blob/54b3566/spec/effects.md) §5.2) is not a semantic check either. No program is
rejected for it: it settles only what may be evaluated at compile time or
run in parallel, which is stage 5's to decide
([`optimization.md`](optimization.md) opt-O3).

---

## 2. The input is a set of packages, not a file

Today `Cst.parse` takes one file and the binary prints one tree. That is enough
for stages 1 and 2, which never look past the file. It is not enough for stage
3:

- A package is "one order-independent compilation unit" made of every file in
  its directory (`packages.md` §2.3). A name in one file resolves to a
  declaration in another.
- Imports are per file (§3.1), so resolution needs the file a
  declaration came from, not only its package.
- `Int` is not built in. [`types.md`](https://github.com/zane-lang/spec/blob/b0675d6/spec/types.md) §2.6 makes it a declaration in `core`, "an
  ordinary package", and a file that writes it imports `core` like any other
  dependency. Without one, a program writes the storage primitives
  (`@primitives$I64`) directly or declares its own types over them.

**sem-D2. Semantics takes a set of packages: the root plus its dependencies, each
given as a directory.** Fetching, versioning and the manifest
([`dependencies.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/dependencies.md))
stay out of scope: they are `zane`'s, which reads the manifest and hands the
compiler each package as `--package PATH=DIR`, repeatable, the first being the
root in a program's build (`packages.md` §6.1). Each file parses and lowers exactly as today; stage
3 is the first stage that groups them. `lib/tst/passes/assembly.ml` does the
grouping: a package is the `.zn` files directly in its directory (§2.5), named
by the last part of the `PATH` the driver gives it (§2.2), or for the
directory when a bare `--package DIR` gives none, which is how the test
fixtures name theirs. Each file must begin with a `package` line naming it
(§2.4). A package given a
stamp is known by its stamped name, and no two packages may share that
identity; a package's imports name packages by their import paths
([`packages.md`](https://github.com/zane-lang/spec/blob/87f2a62/spec/packages.md) §3.1),
`pkg` for a package of its own project and `key.pkg` for a dependency's
shelf, through the keys the driver gives it, or by name when the build is
given no keys at all, where a path with a library key is an error
([`separate-compilation.md`](separate-compilation.md) sep-C10). `--check` runs semantics and prints only diagnostics, the C compiler's
warnings of the packages being worked on among them ([`ffi.md`](ffi.md) ffi-F3), and
`--root` makes a root without `main` an error (§6.2), unless it is a
plugin package's, which carries an export line or declares an exported
lambda (`packages.md` §8.1, `Driver.root_kind`).

**sem-D3. The compiler never names `core`.** `core` is an ordinary package
([`types.md`](https://github.com/zane-lang/spec/blob/b0675d6/spec/types.md) §2.6), so the compiler reads it as source and checks it by the
same rules as every other package, and names none of its members. Whether
`Int` is a distinct type over `@primitives$I64` or a struct wrapping one is
`core`'s own choice, and the compiler accepts either, just as it
accepts every other package's type definitions.

The repository has no `core` yet. Each test fixture writes the storage
primitives directly, usually under aliases of its own
(`alias Int = @primitives$I64`), and declares what its test is about: a type
with implicit constructors from the literal concepts, or the control-flow
verbs of [`control-flow.md`](https://github.com/zane-lang/spec/blob/b0675d6/spec/control-flow.md) §3 over `@controlflow$`. A primitive
has no operators (`operators.md` §2.2), so a fixture computes on one with the
`@operators$` functions, or declares a type of its own whose operators are
written over them.

The intrinsic namespaces (`@primitives$`, `@concepts$`, `@operators$`,
`@controlflow$`, `@capabilities$`, `@kinds$`) are not
packages. They are an OCaml table in `lib/tst/model/intrinsics.ml`, and the
two kinds of `@kinds$` live beside `Type` and `#Type` in `lib/tst/model/ty.ml`. Most intrinsic operations have one
signature, and the overloads `syntax.md` §2.7 states are sets in the table,
resolved like any other overload set (`functions.md` §5): an `@operators$`
function has one per operand type, a scalar's constructors take its concept
and each scalar that converts into it exactly (`types.md` §2.7), and the
checker separates methods that share a verb name by the subject, found by its
home, which for an intrinsic type is the namespace that holds it
(`functions.md` §6.1). No intrinsic is an operator. §9 lists the entries the
table holds beyond the spec's names.

Each intrinsic's signature carries its row, a `Tst.Intrinsic.t`, as its
owner, so every call the checker resolves to an intrinsic carries the row
too. The row records the intrinsic's behaviour: which parameters are blocks
and what each block's binder receives, which parameters may run more than
once, which trailing parameters the checker supplies, whether a call exits
its verb, which arguments rest in another for Scopes, and the lowering
variant. The checker, the analyses and lowering read the row, and none
compares a spelling: lowering dispatches over the variant with an
exhaustive match, so a new intrinsic does not compile until lowering
handles it. A primitive type is found by its variant (`Ty.prim`), not by
its namespace and name. The unit test `intrinsic_rows`
(`tests/unit/unit.ml`) checks each row against its signature.

---

## 3. The passes

Each pass reads the SST and the parts of the check's environment, `Env.t`,
that it needs, and nothing else. The type of the environment states those
parts. `Env.t` takes one type parameter, a list of capability tags, and every
function that reads or writes a part of the environment requires that part's
tag: `Env.names` requires `` `Names``, `Env.error` requires
`` `Diagnostics``. Each pass declares a `reads` type at its entry point, a
closed list of tags, and `Semantics.check` coerces the environment to that
list before it runs the pass. A pass that reads a part its list leaves out
does not compile. The parameter is contravariant, so a coercion can drop
tags and never add one.

The tags name the parts of the environment:

- `` `Names``, `` `Types``, `` `Verbs``, `` `Instances``: the group of
  tables that passes 1 and 2, pass 3, pass 4 and pass 5 fill, read through
  its view (`Env.Names`, `Env.Type_table`, `Env.Verbs`), which has no way to
  write. Pass 5 reads and writes its own group, `instances`, through the
  environment. Passes 1 to 4 write their own group through the tables
  `Semantics.check` passes them as an argument.
- `` `Diagnostics``: report an error, and read or rewrite what the check has
  reported. Reporting renders the error through the environment's provenance
  (`Provenance.report`), which determines the span the error is reported at
  and the note added to its message.
- `` `Uses``: record what each name resolves to, for the language server.
- `` `Pending_blocks``: the block arguments of the calls being checked.
- `` `Provenance``: read the provenance, and make an environment with
  another, as a check does when it enters a generic body or instance
  (`Env.within`).
- `` `Decl_ids``, `` `Param_ids``, `` `Local_ids``, `` `Block_ids``: number a
  new declaration, type or number parameter, local or deferred block.
- `` `Interfaces``: read each package's C interface (`ffi.md`).
- `` `Constant_values``: read and write each package constant's typed value.
- `` `Set_constant_types``: record a constant's type in pass 4's table,
  which the `Env.Verbs` view only reads. `with_verbs` adds this tag together
  with `` `Verbs``, since the table exists only from then on.

A table that one pass writes and another reads has a second tag for the
write, so the reader's list shows it cannot write. Each pass holds these
tags:

| Pass | `reads` type | Tags |
|---|---|---|
| 1 and 2, Collect | `Collect.reads` | `Decl_ids`, `Diagnostics`, `Names`, `Param_ids`, `Uses` |
| 3, Types | `Type_decls.reads` | `Diagnostics`, `Names`, `Param_ids`, `Types`, `Uses` |
| 4, Signatures | `Verb_signatures.reads` | `Diagnostics`, `Interfaces`, `Names`, `Param_ids`, `Types`, `Uses`, `Verbs` |
| 4, the C interface's declarations | `Foreign_decls.reads` | `Diagnostics`, `Interfaces`, `Names`, `Types`, `Verbs` |
| After 4, the arguments of package instances | `Package_args.reads` | `Diagnostics`, `Names`, `Types`, `Uses` |
| 5, Bodies | `Context.reads` | `Block_ids`, `Constant_values`, `Diagnostics`, `Instances`, `Interfaces`, `Local_ids`, `Names`, `Param_ids`, `Pending_blocks`, `Provenance`, `Set_constant_types`, `Types`, `Uses`, `Verbs` |
| The analyses that follow places through types | `Read_only.reads`, `References.reads`, `Moves.reads`, `Scopes.reads`, `Spawns.reads`, `Pool_elements.reads`, `Borrows.reads` | `Diagnostics`, `Provenance`, `Types` |
| Literal ranges | `Literal_ranges.reads` | `Diagnostics`, `Provenance` |
| Exits and expansions | `Exits.reads`, `Expansions.reads` | `Diagnostics` |
| Compile-time locals | `Comptime_locals.reads` | `Diagnostics`, `Types` |
| The index, after the check | `Index.reads` | `Names`, `Types`, `Verbs` |

Pass 4 and pass 5 read the packages' C interfaces: pass 4 checks each
foreign verb against its C function and each `#extern` type's global and
start-up function. The analyses read pass 3's types, to follow a place through its
type, and nothing of passes 1, 2 and 4. An analysis that checks an instance's
body walks it in an environment at the instance's provenance (`Bodies.env`),
so its errors name the instance. `tests/read_sets` holds this table to the types: it requires a
row for every module of `lib/tst` that declares a `reads` type, compiles one
type-equality witness per row, and compiles a set of probes that must not
compile (a read outside a pass's list, a field read around its accessor, a
coercion that adds a tag, a pass installing a group, a write into pass 4's
table before `with_verbs`, a fork that reads more than its caller). No test catches a tag a list names and its pass no longer uses: the
type checker accepts an unused capability, so a change that drops a pass's
last read of a part removes the tag by hand.

Only `Env.start` and the functions that install a group (`Env.with_names`,
`with_types`, `with_verbs`, `with_instances`) make an environment, and each
takes the exact environment of the stage before it and adds the group's tag.
So no pass can run before the passes it reads. `Semantics.check` installs a
pass's own group before it runs the pass, so a pass never adds a tag to its
own environment. Pass 3 holds back the checks that depend on whether each
type is a reference type until every type is defined; while it runs they
wait, as the type and span each check needs, in queues its view carries
(`Env.Type_table.defining`). Once every type is defined, it drains them
through a view that holds none (`Env.types_defined`), which is the view the
passes after it read.
Pass 5 asks for generic instances through a queue that it closes
(`Env.without_requests`) before it checks the generic verbs nothing
instantiates, which need none.

Some checks run speculatively: the caller reads only the check's result, and
no diagnostic, use or deferred block the check produces may reach the caller. Pass 4 looks
identifiers up ahead of pass 5 to find which parameters to promote to number
parameters, pass 5 resolves a declaration's type name before the declaration
resolves it for real, and pass 5 checks an instantiated generic body where it
is declared. Each runs through `Env.quietly`, which gives the check a fork of
`Env.t` with a fresh `per_check` group and the capabilities of its caller, no
more. That group holds everything a check
produces: its diagnostics, each with the place in a body it is about when
it is reported at an instance's origin and marked when it is a use of a
veiled value, the block arguments waiting for their call, and the uses it
recorded. A fork records no uses, except where its caller passes the record
that the fork writes to: pass 3 resolves the copies of a package's header so,
for their uses without their diagnostics (language-server.md lsp-D6). A field added to the group
is reset by every speculative check. The fork shares the rest of `Env.t`, each
part for its own reason:

- the provenance describes where the check runs, not what it produces; it
  is immutable, and `Env.within` makes a new environment with another;
- the counters keep every declaration, parameter, local and deferred block a
  fork numbers distinct from those numbered outside it;
- the tables and the pass groups hold facts about the program, the same
  whichever check computes them, so a fork requests instances unless the
  caller has closed the request queue.

The fork never writes the caller's `per_check`, so the caller's state is the
same afterwards even when the check raises, and a fork inside a fork leaves
the outer fork's `per_check` as it was. Two forks of one check on two domains
at once each keep their own `per_check` and run at their own provenance. The check of an instantiated body at its declaration passes its uses of
veiled values on to the caller, since only those are its own to report
(§8). An analysis that walks a body repeatedly until its places stop growing
silences the rounds before its last with `Fixpoint.without_reports`, a flag of
its own walk, rather than with a fork.

1. **Collect.** Walk every declaration of every package. Give each one a
   `Decl_id` and file it under its package:
   - functions, types and constants under their name;
   - constructors under their type;
   - methods under their name, in a table that plain-name lookup never reads —
     methods are reached only by method lookup (`packages.md` §3.6). A
     method whose subject is a type parameter (`generics.md` §3.7) is also
     noted by name, since an import may bring it: no subject type reaches
     it, so it is reached by its name. The subject is one when it
     introduces the parameter, `this S Type`, or names bare a parameter that
     another parameter or the return type introduces, as `(this T, x T Type)`
     and `(this T, T Type)` do. `Introductions` finds those introductions
     here, by the same walk of the signature that pass 4 builds its
     signature with;
   - operators under their token.

   Check here: the `package` line matches the directory (§2.2); a non-verb name
   is not declared twice; `_` privacy (§4.1).
2. **Imports.** For each file, build the map from the names the file may write
   to their targets (§3.3), each import's path resolved through the package's
   keys (§3.1) and its members spelled after the path's package name. Check
   here: two spellings of one entity, and one spelling of two packages
   (§3.4); a `hide` list naming only members `pkg$` would bring, each of
   which it leaves out whole (§3.3); alias casing (§3.7); collisions reported
   at the import (§3.8); no method or operator import (§3.6).
3. **Types.** Resolve every `type` and `alias` right-hand side to a `Ty.t`
   (§4). Check here: alias cycles; moulds only on a right-hand side
   (`types.md` §5.3); value-downstream (`memory.md` §2.10); `&` and `^` only
   on a reference type, and `^` only on a local, a parameter or a return type
   ([`memory.md`](https://github.com/zane-lang/spec/blob/911d749/spec/memory.md) §2.1, §2.4, [`syntax.md`](https://github.com/zane-lang/spec/blob/911d749/spec/syntax.md)
   §2.3); a misplaced type argument, reported where it is written
   ([`generics.md`](https://github.com/zane-lang/spec/blob/911d749/spec/generics.md) §3.6),
   including a `^` or a `ListRef` element filled with an `&` type, a worker
   pool's state or events filled with a reference type
   ([`concurrency.md`](https://github.com/zane-lang/spec/blob/bdb1070/spec/concurrency.md)
   §6.1; what an element's `&`s name is checked per element, under **Pool
   elements** in sem-D1), and through
   a generic alias as through the type it names; a type that holds itself at
   a growing argument
   ([`generics.md`](https://github.com/zane-lang/spec/blob/8298a3a/spec/generics.md)
   §2.4; see §4 below).
4. **Signatures.** Resolve every verb's parameter and return types, introducing
   inline generic parameters at their first marked occurrence (`generics.md`
   §3.2, §4.4). Each parameter also keeps its type as inference reads it
   (`Signature.param.pattern`). A parameter marks the type parameters its
   own type introduces, as `x T Type`, `Array[T Type, n]` and
   `this S Type` do, and `Signature.marking` turns every other type
   parameter in its type into a wildcard (`Ty.wildcard`), so the pattern
   records which occurrences are `x T Type` and which are `y T`
   ([`generics.md`](https://github.com/zane-lang/spec/blob/25a5ef8/spec/generics.md) §5.2). An intrinsic writes no
   introductions, so `Intrinsics.mark_params` picks what each of its
   parameters marks, and passes that to `Signature.marking` too: a type
   parameter is marked at its explicit `T Type` parameter, or else at the
   first parameter that writes it. `Intrinsics` sits in `model/`, below the
   pass that holds `Introductions`, and an intrinsic has no syntax for
   `Introductions` to scan, so the two choose the marked parameters apart
   and meet at `Signature.marking`. Check here:
   - overload identity, including no overloads that differ only by passing mode
     (`T`, `^T` or `&T`, on a parameter or on its `@concepts$Array`
     element) or by the `mut` of a function-type parameter
     (`functions.md` §4.1);
   - a reference-typed result or abort type written `^T` or `&T`, never bare,
     and no marker on `this` ([`memory.md`](https://github.com/zane-lang/spec/blob/911d749/spec/memory.md) §2.9);
     the same rule holds for every function type written in a signature, at
     any depth: in a parameter, a result or an abort type, in another
     function type's subject, parameters, result or abort type, in a type
     argument, and in the entry types of an array, map or block concept type
     (`Type_decls.check_function_types`);
   - the kind of a type parameter under a mark, wherever the mark is written:
     within `#Type` under an `&`, and never within `Type` under a `^`
     (`generics.md` §3.6; §9, "A mark over a type parameter");
   - a marked introduction (`^T Either`, `&T #Type`) as the element of a
     parameter's own `@concepts$Array`, where it is the mode each literal
     element is passed in (`generics.md` §8.4), or in another type argument,
     where it marks the objects a type holds and introduces a parameter
     of a kind within `#Type`
     (`generics.md` §3.10);
   - no concept type inside a storage type in a parameter's type, and none
     as a result or an abort type: a parameter's own type may be a concept
     type, and so may an entry type of a concept type, such as
     `@concepts$Array[@concepts$Array[@concepts$Int, 2], n]`
     ([`syntax.md`](https://github.com/zane-lang/spec/blob/25a5ef8/spec/syntax.md) §2.8).
     `Type_decls.storage` checks a parameter, a result and an abort type,
     as it checks a field, a type's definition, a local, a constant, an enum
     map's type and a lambda's parameter, with one message, and the
     signature keeps the type it hands back;
   - the operator home-package rule ([`operators.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/operators.md) §2.2);
   - where a constructor or an associated function of `T` may be declared:
     in the home package of `T` or of one of its parameters' types
     ([`types.md`](https://github.com/zane-lang/spec/blob/6062dcd/spec/types.md) §3.11,
     `Verb_signatures.check_constructor_home`). A type parameter, a concept
     or function type and an explicit type parameter have no home, and a
     type argument counts for nothing, so `List[Json]` is at home where
     `List` is. A constant or an alias of `T` stays with `T`;
   - an associated function declared outside the home of `T` and named like a
     constant, a case or a member of `T`, reported at the function; a
     `_` constant, which another package cannot name, clashes with nothing;
   - implicit-constructor source and destination kinds (`types.md` §4.4);
   - enum-map exhaustiveness (`adt.md` §6);
   - the C interface's declarations, last, once every signature is known
     (`lib/tst/passes/foreign_decls.ml`, [`ffi.md`](ffi.md) ffi-F7): each
     foreign handle's C type and C functions, each handle type's `handle_kind`, read
     from the foreign verbs that make it, and each foreign verb against its
     C function's declaration in its package's interface headers, with what
     it reads and writes outside the program.
5. **Bodies.** Type every verb body, declared subscript's value,
   field-constructor default, constant, and enum-map entry against the
   signatures. Every signature is known before this pass starts, so bodies
   check in any order, which is what "order-independent" asks for (§2.3).
   A local and a package constant follow one rule for a declaration
   (`check/declarations.ml`): the same type resolution, the same storage and
   function-type checks, and the same refusal to coerce the value. A
   constant declared with a bare generic type name, `numbers Array([...])`,
   takes the type's arguments from its value, as a local does
   ([`desugaring.md`](desugaring.md) §2.7), so this pass settles every
   constant's type, not pass 4. `check/constants.ml` settles each constant
   before any body names it: a constant with a full written type gets that
   type without its value, and a constant with a bare generic type name gets
   its type when its value is typed, so a value that names its own constant,
   directly or through other such constants, is an error.

Then the analyses of sem-D1's right-hand column run over the finished tree.
`lib/tst/model/bodies.ml` lists the code they walk: each verb's body, each
declared subscript's value, each constant's value, each enum map's entries,
each field constructor's default, and each instance of a generic verb or
subscript. `Bodies.of_decl` holds the one match over a declaration's form,
and that match determines which declarations hold code. `Bodies.all` lists
a program's bodies. An analysis that walks fewer bodies filters that list by name, for
example `Bodies.verbs` for the verbs alone, and a comment at the filter
states why the analysis skips the rest.
Several summarise each verb for its callers, and verbs may call each other in a
cycle, so their summaries are computed to a fixed point
(`lib/tst/analyses/fixpoint.ml`) before any body reports. Every body is walked
once; a walk reads another verb's summary through `Fixpoint.read`, which notes
the body as its reader; and when a summary grows, only its readers are walked
again. Then every body is walked once more to report.

**Read-only references** (`lib/tst/analyses/read_only.ml`,
[`effects.md`](https://github.com/zane-lang/spec/blob/b0675d6/spec/effects.md) §4.4): a `!` call whose subject reaches a reference taken from
a read-only binding is an error. It follows each
reference through locals, fields, arguments and returns, and summarises every verb
by which parameters reach its result and which come to rest in its `this`, the
resting places of `lifetimes.md` §1.11 without their owners. A call substitutes
its arguments into the callee's summary; summaries are computed to a fixed
point first, because verbs may call each other in a cycle. A block argument
that returns in its own statements, where the `return` gives the verb's or
lambda's result and not a match arm's value, and that nothing it runs up to
that `return` can leave the block without returning, ends that verb or lambda whenever it
runs. An exit, a call to a verb that can exit, a constructor call that omits
an entry whose default exits, an `abort`, and a call that can abort with no handler of its own each leave the block without
returning (`Read_only.bypasses`), since the code after the call, or after a handler
in the same body, then runs with the block's stores. The analysis drops what the block stored once it is done,
since the code after it runs only where the block did not, but keeps what
it stored in `this` for the summary the callers read.

**Bindings** (`lib/tst/analyses/bindings.ml`). The binding table: one walk
over every body records, for each local, the construct that binds it (a
verb's or a subscript's parameter, the subject first; a lambda's parameter; a
block argument's binder; a handler's binder; a pattern's binder; or a `let`)
and the declaration of the body it belongs to. The module's helpers
(`block`, `handler`, `arm`, `lambda_params`, `bound_by`) hold the only rules
for which locals a construct binds, and every analysis that binds a local
reads them.

**Shared walk** (`lib/tst/analyses/flow.ml`). The four flow analyses
(`moves`, `references`, `read_only`, `scopes`) run on one walk over a body.
The walk fixes the order a construct's parts run in (a call's callee, then
its arguments, then its handler; a match's scrutinees before its arms; a
subscripted assignment target's indices before the value and the rest of
the target after it, as lowering runs them), which locals each construct binds
(read from `Bindings`), which parameter each argument fills (read from
`Call.of_expr`), and where each value goes: a `let`'s local, an
assignment's target, a call's parameter, a literal's entry, a field of
`init{ }`, a `return`, an `abort` or a `resolve`. A frame holds where a
`return`, an `abort` and a `resolve` send their value, and the walk passes
a new frame into a match's arms, a handler, a block argument and a lambda.
An analysis supplies hooks, which the walk calls at each event (a read, a
store, a call, a block entered and left, a `let`, a match arm, a handler,
a block argument and a lambda), and a value type, which the walk computes
for every expression from its parts' values. The analysis keeps its own
fixed point and walks a body as often as the fixed point needs. Each flow
analysis lists the constructors whose events its hooks act on, and gives a
reason for each constructor whose events do not concern it
(`Flow.coverage`); a unit test checks every list against the
constructors, so a new constructor fails that test until every flow
analysis states how it treats the new constructor's events.

**States** (`lib/tst/analyses/states.ml`, [`memory.md`](https://github.com/zane-lang/spec/blob/911d749/spec/memory.md) §2.1,
§2.8.1). The single function the three analyses below call for the state of
the place an expression denotes. The semantics pass builds the states once
per program from the binding table, and lowering builds them by the same
function (`States.of_program`):
- **settled**: a bare reference-type local or a package constant, what a
  reference names, and a struct field or `ArrayRef` element of a settled root;
- **roaming**: a local or parameter declared `^T`, and a field or `ArrayRef`
  element of one;
- **borrowed**: a bare reference-type parameter, `this`, and what is reached
  from either;
- **contingent**: a list's element, a variant's payload, a case read, a
  `match` binder, and a member of a temporary — storage that is neither an
  owner a store may move from nor a place a reference may name;
- **fresh**: a verb's result, a case form, or any other value nothing owns.

A declared subscript is followed through its body to the projection it ends
at ([`functions.md`](https://github.com/zane-lang/spec/blob/911d749/spec/functions.md) §2.9), so it is settled exactly
when that projection is an `ArrayRef` element of a settled root. Every answer
comes from declared types along the path, so it is the same at every point of
the body.

**References** (`lib/tst/analyses/references.ml`) are the store rules that
need nothing but the store in hand:
- a new reference is minted only from a settled place ([`memory.md`](https://github.com/zane-lang/spec/blob/911d749/spec/memory.md)
  §2.8); a value that is already a reference is copied, from anywhere;
- a store never goes through a reference, unless that reference is a
  parameter the path starts at ([`lifetimes.md`](https://github.com/zane-lang/spec/blob/911d749/spec/lifetimes.md) §1.1).

The same walk holds a foreign handle to its setter ([`ffi.md`](https://github.com/zane-lang/spec/blob/8ee0f38/spec/ffi.md) §4.3): an
assignment to a settled place, or to a borrow, whose caller's owner may be
settled, is an error when what it overwrites holds a handle without one,
directly or through owning fields.

A borrow needs no rule of its own: it is no place to mint from and no owner
to move from, so it is never stored or returned
([`memory.md`](https://github.com/zane-lang/spec/blob/911d749/spec/memory.md) §2.9).

**Moves** (`lib/tst/analyses/moves.ml`, [`lifetimes.md`](https://github.com/zane-lang/spec/blob/911d749/spec/lifetimes.md) §1.2–§1.3, §1.6, §1.8). A
reference-type value stored where an owner goes — an owning local or field, a
`^T` parameter, a return, an element, a case payload — is moved:
- only a roaming symbol, a field of one, a verb's result or a case form is
  moved; a settled owner, a borrow, `this`, an element, a case payload, a
  package constant and a reference are not;
- a bare reference-type parameter is a borrow, so passing to one moves
  nothing;
- a roaming symbol is moved only in the block that declares it, and a
  parameter is declared at the top of the body;
- a moved symbol is spent: using it is an error until a store refills it, in
  that same block. A field moved out of a roaming symbol leaves that field
  spent and the symbol spent as a whole, until a store in the symbol's block
  refills the field ([`memory.md`](https://github.com/zane-lang/spec/blob/911d749/spec/memory.md) §2.8.1);
- a call borrows its subject and each argument passed to a borrow until the
  call returns, so nothing in a later argument moves an owner that overlaps
  one of them, at any depth: `f(row, grid[row])` is an error when the
  subscript takes a `^T` index. A subscript's target and indices are borrowed
  the same way. A borrowed element or case payload stands for the field that
  holds it.

A symbol is spent or refilled only in its own block, and a nested block can do
neither, so one walk in source order sees every use against the right state.

**Scopes** (`lib/tst/analyses/scopes.ml`, [`lifetimes.md`](https://github.com/zane-lang/spec/blob/911d749/spec/lifetimes.md) §1.1, §1.4, §1.7, §1.10, §1.11). A
local's scope is its declaring block, a field's or element's is its root's,
and a `^T` parameter's is the body's top block; any other parameter and
`init{ }` stand for the call site, which outlives the body. A value names the
scopes of the owners it reaches through a reference, its own and those it
carries. A `let`, an assignment, a field of `init{ }` and a return are legal
only when every scope the value names outlives the destination's. A move
needs no check of its own (§1.4): a symbol moves only in its declaring block,
so the owner it moves into is declared there or above.

A handler's binder names what the handled call's arguments name, since the
value the call aborts with may carry a reference to any of them. A call in an
arm that aborts without a handler hands its value to the innermost enclosing
`match` with a handler ([`adt.md`](https://github.com/zane-lang/spec/blob/911d749/spec/adt.md)
§5.4), and that handler's binder names what the call's arguments name in the
same way.

A block argument's binder names what the arguments of the call the block is
written in name, by the same rule: the callee passes the binder a value it
reads from its arguments, so a binder of a reference type carries a
reference into any of them. A block that iterates over a local list of
references therefore cannot `return` its binder, while a block that iterates
over a list the caller lent can. The rule holds because a verb hands its block
parameter on only with values whose names outlive the body: a call that
passes a block parameter is checked as a return is, so a verb cannot run the
caller's block with a reference to its own local.

A store from one parameter into a place reached from another is where the first
comes to rest (§1.11), whether it is a reference or a `^T` parameter carrying
one. It goes in the verb's summary, as a pair of parameter
indices, and each call makes that store with its own arguments and compares
there. A call in a body can store one parameter into another in turn, so the
summaries are computed to a fixed point over every body before any reports.

**Exits** (`lib/tst/analyses/exits.ml`, [`control-flow.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/control-flow.md#23-a-block-is-transparent-to-return-and-abort-and-an-exit-ends-its-run)
§2.3). A verb exits when `@controlflow$exitFromCall` is in its own frame: its
body, or a block written there. A call to one ends the run of the block it is
written in, so it is an error in no block. A field constructor's default
runs in a call that omits its entry, so a default that exits, or that calls
a verb that exits, makes only such a call exit: a call that writes the entry
may stand in no block. A lambda's own frame holds no
`@controlflow$exitFromCall` at all
([`control-flow.md`](https://github.com/zane-lang/spec/blob/b1fcaba/spec/control-flow.md)
§4.2): it is called through a function value, whose type does not show that it
exits.
The root's `main` cannot exit either: the runtime calls it from no block
([`packages.md`](https://github.com/zane-lang/spec/blob/b1fcaba/spec/packages.md) §6.2).

**Expansions** (`lib/tst/analyses/expansions.ml`). A verb that takes a block
or a literal has no function of its own: each call to it is written out in
place of the call ([`lowering.md`](lowering.md) low-L11). So such a verb is an
error when its body reaches a call to itself, directly or through other such
verbs. A call in the default of an entry that a field-constructor call
omits counts as written at that call, since lowering writes the default out
there. A call written in a lambda does not count, since a lambda is a
function of its own. The graph's nodes are a declaration at one instance,
since an instance of a generic verb may take a concept where another takes
none: `spin(x T Type)` called as `spin(3)` takes a literal and expands, and
called with an `Int` it does not. `Call.expands` determines whether a node
expands, and lowering reads the same function, so a `T Type` parameter,
which binds a type and passes nothing, makes no verb expand.

**Literal ranges** (`lib/tst/analyses/literal_ranges.ml`,
[`types.md`](https://github.com/zane-lang/spec/blob/b1fcaba/spec/types.md) §2.7).
A storage primitive's constructor embeds its literal, which must fit it:
`@primitives$I64` a 64-bit integer, `I32` a 32-bit one, `F64` a finite
double and `F32` a finite single. An `F32` literal is the single nearest its
decimal, rounded once (`Tst.Decimal`): going through the double nearest it
would break a tie wrongly when that double is the midpoint of two singles,
so that one case is settled by comparing the decimal against the midpoint
exactly. A literal handed to a verb's literal parameter reaches its
constructor only where the verb is written out, so lowering checks that one.

**Spawns** (`lib/tst/analyses/spawns.ml`, [`concurrency.md`](https://github.com/zane-lang/spec/blob/7fa876f/spec/concurrency.md) §4.2–§4.3). A
spawned `mut` call writes its subject, so a subject of a reference type, or a
reference to one, is an error. A spawn written as a statement or bound by a `let`
borrows its subject's place until the block it is written in drains, since
the drain waits for it; one read where it is written is waited for at once and
borrows nothing past itself. While a borrow lasts, a second spawn borrowing
an overlapping place is an error, and so is any read or write of one in that
block or a block inside it. Two places overlap when one's path of fields and
cases is a prefix of the other's, and any two elements of one list overlap.
A place reached through a reference is every place the reference may name,
found as below for a lent owner. A spawned subject's index,
or its case read's handler, is read at the spawn like any other read.
In a block that runs more than once, a spawn takes its subject from a local
declared in that block or in a block inside it. A block runs more than once
when it is `@controlflow$repeat`'s body, a block argument to a function
value, or a block argument at a position its verb runs more than once: one
it passes on to such a position or to a function value, passes anywhere
from inside a block that runs more than once, or passes at two calls, as a
verb that runs its block once with each of two values does, computed to a fixed
point over every body (`lib/tst/analyses/repeats.ml`). `Semantics.check`
computes it once and hands it to this analysis and the read-only analysis.

The same spawn is lent every owner passed to it, directly or through a reference,
until the same drain, and the block may not write one meanwhile
([`concurrency.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/concurrency.md#43-single-writer-per-storage-location) §4.3): not by assignment, not as
a `!` call's subject, not by moving it out. A spawned `mut` call on part of it
is allowed, since it writes back (docs/design/lowering.md §9). A spawn passed
an owner that holds `&` fields is lent, too, every owner those fields may
name, and so is a spawn passed a temporary that holds them: `spawn
feel(Grip(knob))` lends `knob`.

A write through a reference is a write of every place the reference may name.
The checker follows each `&` local along the body. A binding points the local
where its value points. After a block that may not run, the local may point
where it pointed before the block or where the block left it, so in
`@controlflow$branch(flag, { other = third; })` the local `other` names its
old owner or `third`. A block that runs more than once is walked until the
places stop growing; a followed path keeps at most eight steps, so the places
are finitely many and the walks end. Each arm of a `match` starts where the
scrutinees left the walk, and after the `match` a local names every place an
arm may leave it naming. A lasting spawn's handler runs where the spawn
settles: at the first read of its local, or where its block ends when
nothing has read the local by then ([`concurrency.md`](https://github.com/zane-lang/spec/blob/1ecd0479580f6d588bcd6a70f9118a215c455586/spec/concurrency.md#33-abortable-spawned-calls-are-handled-at-the-spawn-site) §3.3). The checker
walks the handler at each read that may be the first, and at the block's end
when the local may still be unread, against every loan live there other than
the spawn's own. Inside the handler, an `&` local names every place it is
bound to anywhere in the body, and so does, everywhere in the body, a local
that the handler binds again. A `match` binder is its scrutinee's payload, so
a write through the binder writes the scrutinee. A block's binder names the
places its call's arguments name: what an `&` argument names, and the place
an argument is, and a binder of an `&` type also anything a reference inside
such a place names. An `&T` parameter
names a root of its own outside the body. A `!` call writes its subject and
every place the subject reaches through `&` fields.

Some places the checker cannot locate: an `&` field's target, a call's
result, a payload that is a reference. A local that may name a located place
or an unlocated one keeps both, so after `@controlflow$branch(flag, { other =
clip.dial; })` the local `other` still names the owner it named before. An
unlocated place may be any place of a
matching type among the places a reference may reach: a place reached from a parameter, or a place
the body owns once a reference to it has escaped into storage the checker
does not follow. A reference escapes when the body passes it to a call whose result
or `mut` subject can hold one, stores it in a field or an element, or resolves
a block with it; a first walk over the body gathers those places, and a later
walk reports. Two known places overlap when their paths do. A place the body
owns is apart from every other root. Two places reached from two different
parameters are one object only if the caller passes one owner for both, as
in a `mut` method that lends an `&T` parameter and then writes `this`. Where
their types may overlap, the body records the pair of parameter positions in
the verb's summary instead of reporting, and every call checks the arguments
it passes for the pair against each other, as each argument stood where the
call evaluated it: a handler in one argument may bind a local again before a
later argument reads it. A caller whose two arguments come
from two of its own parameters records that pair in turn, so the summaries
are computed to a fixed point over every body (`Fixpoint`), as the borrow
checker's are. A lambda's parameters reach no summary, so for them the checker
still compares types.

**Pool elements** (`lib/tst/analyses/pool_elements.ml`, [`concurrency.md`](https://github.com/zane-lang/spec/blob/bdb1070/spec/concurrency.md) §6.4).
An `&` that a worker pool's element holds, at any depth through the fields
and elements it owns, names a package constant or a capability. An `&` whose
target type is a capability, a handle with no free function or the
program's console or runtime, passes wherever it was taken. Every other `&`
must have been taken of a package constant, or of a place reached through a
reference that itself passes. Each local carries a provenance covering every
`&` its value holds: constant, constant provided the arguments of some of the
enclosing verb's parameters are, or not constant, with the `&` that made it
so. A local's provenance is the meet of every value bound or assigned to it
in its body, so a body is walked until none changes. A call's result holds
only references its arguments hold and references to package constants, so
it meets its arguments'; a `!` call meets its other arguments into its
subject's local, and so does a call passed an `&` taken of a local's place.
`start` requires its element to be constant; a requirement on parameters
becomes the verb's summary, which each call checks against its arguments or
passes on, computed to a fixed point as for scopes. A block's binder holds
what its call's arguments hold, as the call's result does. A lambda's
parameters and a handler's binder have no arguments to check and are not constant, except
the `this` of a lambda written as a pool's step, which is an element of a
pool and so already passes.

**sem-D4. Diagnostics accumulate.** A pass that stops at the first error fails the
author once per mistake. The parser reports the first syntax error in each
declaration that does not parse and restarts at the next declaration after
it, though a file with any syntax error goes no further than the parse. A `{`
that is never closed ends recovery: everything after it is read as its body. Each later pass collects diagnostics and keeps going. An expression that
failed to type gets the type `Ty.Error`, which every check accepts silently.
A check that rejects a written type hands back `Ty.Error` in its place:
`Type_decls.storage` does for a field, a type's definition, a local, a
constant, an enum map's type, a verb's parameter, result and abort type, a
lambda's parameter and a generic instance's result, so a value
is never compared with the rejected type a second time. One mistake then
gives one error, not a cascade. The driver prints them all and
exits non-zero if there is any.

---

## 4. Types

```ocaml
(* lib/tst/model/ty.ml *)
type t =
  | Named of type_id * arg list                   (* a declared type, applied *)
  | Intrinsic of { namespace : string; name : string; args : arg list }
                                                  (* @primitives$I64, @primitives$List[T], ... *)
  | Reference of t                                (* &T *)
  | Roaming of t                                  (* ^T *)
  | Concept of concept                            (* literals, blocks, Type *)
  | Verb of verb                                  (* a function type *)
  | Param of param                                (* inside a generic declaration *)
  | Veiled of param                               (* a veiled value's type, see sem-D4 *)
  | Error                                         (* see sem-D4 *)

and arg = Type of t | Number of number
and number = Known of int | Number_param of param

and concept =
  | Integer_lit | Decimal_lit | Text_lit           (* @concepts$Int, Float, String *)
  | Array_lit of t * number                        (* @concepts$Array[T, n] *)
  | Mixed_lit of t * number                        (* owners of T and &T, undecided *)
  | Map_lit of t * t                               (* @concepts$Map[K, V] *)
  | Block of t                                     (* @concepts$Block[T] *)
  | Block_arg                                      (* a written block *)
  | Type_value                                     (* a type written as a value *)

and verb = { this_ : t option; params : t list; ret : t; abort : t option; is_mut : bool }
```

`Ty` lists what a type holds in one function, so a walk over types names
only the constructors where it acts differently. `Ty.components` returns the
direct parts of a type in component order: a `Named` or `Intrinsic` type's
arguments, the type under `&` or `^`, a function type's subject,
parameters, result and abort, a block's type, and a literal concept type's
entry types and length. Component order is written order for every
constructor but a function type, which a program writes result first:
`[Int?Error|Bool]` has the components `Bool`, `Int`, `Error`.
`Ty.children` keeps the types among those parts, and `Ty.numbers` the
numbers. `Ty.map`, `Ty.exists`, `Ty.iter` and `Ty.fold` walk a type through
`Ty.children`, and `Ty.zip` pairs the children of two types that have the
same head, the constructor and everything else that is not a part, and
returns `None` for two different heads. `Ty.literal` holds the shape of an
array or map concept type, which `Ty.components` and `Tst.Entries` both
read. A walk that follows a declared type's members goes through
`Types` instead (below). A walk that leaves a child out names
that child's constructor in its own match and states why in a comment: `Ty.wildcard` keeps a block's type,
because a block is never converted (`generics.md` §5.5), and the growing
check does not look inside a function type. `Ty.to_string` and
`Ty.canonical` keep their own recursion, because each constructor has its
own spelling. `tests/unit/type_children.ml` checks each constructor's
parts, and that `Ty.map_parts` and `Ty.zip` keep each part in its place.

**sem-D5. An `alias` is expanded when it is resolved, and a `type` gets an identity
of its own.** An alias is "an interchangeable alternate name"
(`types.md` §5.2), so after pass 3 it has no identity left to carry. A `type`
is "structurally equal to its right-hand side but not interchangeable with it"
(§5.1). So it gets a fresh `Type_id`, and its right-hand side is stored in the
type table as its definition. Type equality is then structural equality on
`Ty.t`, with no alias-chasing. `Ty` asks it two ways. `Ty.same` is identity:
`Ty.Error` and a veiled type equal only themselves, so a search, a
deduplication or a lookup never matches a type that failed to resolve.
`Ty.agrees` checks an actual type against an expected one, and accepts
`Ty.Error` at any depth (sem-D4), and a veiled type only where the expected
type is that veiled type itself; `Ty.unify` binds an open parameter to it but matches it against no
other type (`generics.md` §3.8).

`Type_id` is the defining package's identity
([`separate-compilation.md`](separate-compilation.md) sep-C10) plus the name. That is also how a symbol will
be named in the binary, because "the package name a compiled symbol carries is
always the defining package's own name" (`packages.md` §3.3). The type table
keeps, for each `Type_id`:

- its header parameters;
- value or reference (`types.md` §2.1);
- its definition: struct fields, variant cases, enum members, or a distinct
  type's right-hand side.

The table is `Types`' (`model/types.ml`), which owns two questions about a
type, so that the checker and lowering ask each in one place. Pass 3 calls
`Types.freeze` once every type is defined; from then on no answer changes,
and `Types` keeps the answers it computes. The typed program carries the
table (`Program.types`), and lowering reads that same value, so a type
lowering lays out is classified by the code, and with the answers, the
checker used (`tests/unit/type_members.ml` checks that the two are one
value).

- **What a value holds.** `Types.members` lists the types a value of a type
  holds directly, each tagged with how it holds it: a struct's field, a
  variant case's payload, the type a distinct type wraps, a container's
  elements, a worker pool's element, state and event types, the owner an
  `&` names, the type a `^` holds, a named type's arguments, and a concept's
  entries or a block's value. A function value holds nothing. Boxing is no
  tag: it is computed from these members. `Types.find_map`, `exists` and
  `reached` walk the members with one stopping rule: each type is expanded
  once. That rule ends every walk over a checked table, because pass 3
  leaves each type finitely many instances among its members (below), so a
  walk never answers that it found nothing when it stopped early. Each walk passes a filter of the
  tags it follows and states its reason where it is called:
  `Read_only.carries`, `References.unsettable_handle`,
  `Type_decls.stray_reference` and `wrong_kind`, `Exports.reaches`,
  `Comptime_check.reaches_capability`, `Spawns.contains` and
  `behind_references`, and lowering's `holds`, `held_types` and boxing. A
  reference member is listed like any other, so the filter of a walk that
  must not count it leaves it out: `Types.owning` (the members a value owns,
  inline or in a block) and `Types.inline` (those laid out in its own
  bytes) leave it out, and `behind_references` follows it.
- **A type's classification.** A declared type's definition with its arguments in
  place (`Types.definition`) and the type a distinct type stands for
  (`underlying`); a reference type or a value (`is_reference`, `is_value`,
  `holds_reference`); a capability; which storage primitive it is
  (`is_text`, `element`, `array_of`, `is_pool` and the others); and whether
  a member is boxed in its holder, a variant pooled, or a struct laid out as
  its one member (`boxed`, `pooled`, `collapsed`). Lowering's `Type_layout`
  turns these answers into sizes, offsets and owned-block positions.

Once every definition is resolved, pass 3 holds them to the growing-argument
rule ([`generics.md`](https://github.com/zane-lang/spec/blob/8298a3a/spec/generics.md)
§2.4): where a type leads back to itself through its members, each argument
it passes back is one of its own parameters as written or names none of them.
`type Grow[T Type] = variant { done Unit; more Grow[Array[T, 2]]; }` breaks
it. `Grow[Int]` holds a `Grow[Array[Int, 2]]`, and so on without end, and
lowering, which writes out every instance with its own layout, could never
finish one. The check runs over a graph whose nodes are the generic types'
parameters. Each occurrence of `B[args]` in a member of `A`, inside `&`,
`^` and the element types of `Array`, `ArrayRef`, `List` and `ListRef` too, gives an
edge from each parameter of `A` an argument names to the parameter of `B`
it fills: plain when the argument is that parameter itself, growing
otherwise. A path from one of `A`'s parameters to another of them is a cycle
from `A` back to itself, so a growing edge breaks the rule when some
declaration has a parameter that reaches the edge and a parameter the edge
reaches. The error names the member that holds the edge, and is reported
whether or not anything uses the type. Its graph is the one Go's
"instantiation cycle" check builds over type parameters, which reports a
cycle through a growing edge. The rule is wider than a cycle: `A[T, U]`
holding `A[Array[U, 2], U]` passes back a larger argument and is rejected,
though its instances are finite. The member's type becomes the type of an
expression that failed to type (sem-D4), so no later walk follows it.

`&` members are followed like any other. A reference is an address, so an
expanding one would not stop a layout, but the borrow checker follows
references to every type behind them (`Spawns.behind_references`, which
the spawn and borrow checkers share), and
such a member usually cannot be filled: an `&` is never empty, so a
`Node[Int]` would need a `Node[Array[Int, 2]]` to exist first, which would
need a larger instance in turn, without end.

Whether a member is boxed is decided per instance (`Types.boxed`,
[`adt.md`](https://github.com/zane-lang/spec/blob/8298a3a/spec/adt.md)
§4), which lowering reads; the rule only guarantees that the instances it
meets are finitely many. Every walk over a type's members, `Types`' own and
lowering's `positions`, counts along its path how often each declaration
reappears at a larger argument than it had where it last appeared on that
path (`Ty.Growth`). Under the rule a declaration grows only through an
argument that names no parameter, which it can do a bounded number of
times, and a chain of distinct declarations never grows however long it is.
Each such argument comes from one member of the table, so no declaration
grows along a path more often than the table has members
(`Types.growth_limit`, at least 32). A walk on which a declaration grows
more often stops with an internal error, so a type the rule ever missed is
a reported bug rather than a hang or a wrong answer. A walk that expands
more than 1,000,000 types, which a legal but very wide graph of instances
can also do, stops with an internal error too, never with an answer. Each walk marks the types it has expanded,
and `boxed` keeps each answer, so a long chain costs time in proportion to
its length for each member.

---

## 5. Typing is bottom-up

**sem-D6. Every expression's type is computed from its parts alone; no expected type
flows down.** The spec supports this directly:

- A literal's type is a concept type. `20` is `@concepts$Int` and `2.5`
  is `@concepts$Float`, not `Int` or `Float` (`syntax.md` §2.8,
  `lexical.md` §7).
- A concept type becomes a storage type only through an implicit constructor at
  a coercion site (`types.md` §2.6, §4.2).
- The coercion sites are the positional arguments of calls and
  constructors, field-constructor entries, enum-map entries, and string
  interpolation sites, whose destination is `@primitives$String`
  (`types.md` §2.8), and the elements of an array literal and the keys
  and values of a map literal given to a parameter that fixes their type
  (below). An argument at a marked occurrence of a type parameter is never
  a coercion site. Declarations,
  assignments, `return` and the operands of an operator are not coercion
  sites. `x Int = 20` is therefore a
  type error, not a coercion (§4.2).
- An array literal's elements become coercion sites when the literal is an
  argument whose parameter is `@concepts$Array[T, n]` with `T` concrete or
  a bare occurrence, fixed by the signature, the subject's type or another
  argument of the same call, such as a `T Type` (`types.md` §4.2). A map
  literal's keys and values are coercion sites on the same terms, against a
  parameter `@concepts$Map[K, V]`. `Overloads.convert_elements` converts
  each element, key or value through the one implicit constructor from the
  literal's type for it, and an entry that is itself an array or map
  literal entry by entry in turn, so `[[1, 2]]` reaches
  `@concepts$Array[@concepts$Array[Num, 2], n]`. It converts in the
  implicit phase only, so an operator's operand is still passed as
  written. The length still matches exactly, and
  `Overloads.literal_length` binds a parameter `n` from it before the
  elements convert: `Array([1, 2, 3, 10], Int)` binds `n = 4` and converts
  each element to `Int`.
- Generic parameters are inferred from argument types, in two steps
  (`Overloads.try_candidate`, [`generics.md`](https://github.com/zane-lang/spec/blob/25a5ef8/spec/generics.md) §5.2). First every argument at a
  marked occurrence fixes the parameter it marks: `Ty.unify` matches the
  argument against the parameter's pattern, where each bare occurrence is a
  wildcard. A literal there fixes the parameter to its concept type: a
  bare literal such as `1` to `@concepts$Int`, and an array literal of
  bare literals to its own concept type, so `T echo(value T Type)` called
  as `echo([1, 2])` fixes `T` to `@concepts$Array[@concepts$Int, 2]`
  (§5.4). Only an array literal of
  owners and references, which only `&T` elements take, fixes nothing
  (`Ty.fixes_no_type`). An argument at a marked occurrence is never
  converted, so a mismatch there, such as two marked occurrences fixing
  different types, drops the candidate. Then every argument is held
  against its parameter's type with the fixed parameters applied: one that
  matches is passed as written, and one that does not converts in the
  implicit phase, unless its parameter marks a type parameter. So with
  `print(x T Type)` and `print(x Int)` both declared, `print(1)` selects the
  generic `print` in the generic phase, before the implicit phase could convert
  the `1` to `Int` (`functions.md` §5). When no candidate accepts a call
  because two marked occurrences fixed different types, the error names the
  parameter and both types, and, when one is a bare integer, float or
  string literal's, adds a hint to wrap the literal in the other type or
  to make the occurrence the literal is passed at bare, so the literal
  converts. Every form of call that finds no
  candidate reports such a conflict the same way, since
  `Overloads.report_resolution` tests the arguments as the call placed
  them.
- A concept type that fills a type parameter is never storage
  ([`generics.md`](https://github.com/zane-lang/spec/blob/25a5ef8/spec/generics.md) §3.6). `Instances.check_result` reports an instance whose
  result or abort type holds one, or whose parameter stores one, as a
  function value that returns `T` does, `Vector(2, 3)` building a
  `Vector[@concepts$Int]` included, and the instance's body reports a local
  that holds one. Each is reported at the argument the concept type was
  read from, a value or a block written at the call, the literal `2` here (for a result that holds two concept
  types, the argument that supplied the concept type the message names),
  with the chain of instances from there (`Instances.concept_origin`, which
  asks `Type_decls.supplier`).
  `Type_decls.storage` writes the message, so the instance draws the
  message a declaration of the same type draws, and the call is then typed as an error, so a declaration it initializes
  reports nothing more.

So the only place a destination type matters is a coercion site, and there the
destination comes from the candidate being tried, not from context; an
interpolation site has no candidates, and its destination is always
`@primitives$String`. A call
types its arguments first and then runs overload resolution. That is the three
phases of `functions.md` §5 (direct, generic, implicit), each tried only if the
phase before found nothing.

Every form of call resolves through `Call_sites.resolve`. A call site holds
its form, the callee's name, its typed arguments in the order they are
passed, its abort handler and its span. `Call_sites.resolve` stops at an
argument that failed to type, tries the candidates stage by stage, reports
why none or several fit, and still types the handler of a call that does not
resolve. The call's form determines whether the implicit phase runs (an
operator's operands and a flip's value skip it) and how an error names the
callee. Each entry point then builds its own node from the outcome.

Where the typing rules need care:

| Construct | Rule |
|---|---|
| Name | Looked up in local scopes, then the file's import map and own package (§2–§3 of `packages.md`). A lambda body sees no enclosing locals: "Lambdas do not capture" (`functions.md` §7.4). A block argument does (`control-flow.md` §2.2). |
| Method call | Candidates from the subject type's home package, then the current package, then, when neither has one that applies, the methods for a subject of any type that the file writes bare: the current package's and those an import brings (`functions.md` §6.1, `generics.md` §3.7). A method for any type is in no type's home, so only that third stage and a qualified callee reach it; a qualified callee names its package. The subject is never coerced (`types.md` §4.6): `Overloads.try_candidate` converts no argument at a method's first parameter (`Call.is_subject`). `:` must call a non-`mut` method and `!` a `mut` one (§2.5). |
| Worker | `subject!@controlflow$work(step)` and `subject!@controlflow$register(source, step)` are `mut` methods over a generic subject `S` in the intrinsic table, named with their namespace (`functions.md` §6.2). `Method_calls.method_call` sends them to `Function_calls.worker_call`, and the function form is rejected. Every check and analysis that follows a `!` call's write follows theirs: the subject is never coerced and must be writable. The step is `[R|this S] mut`; the checker reads `R` off it and appends a last argument, `test`, a lambda `@primitives$Bool(result R)` returning `result` through the implicit constructor to `@primitives$Bool`, so the conversion a condition gets at `branch` is made of the step's result (`control-flow.md` §4.1). |
| Worker pool | `@primitives$WorkerPool[T, S, E]` is a reference primitive and `@primitives$EventSource` a value primitive, a timer's interval as an `I64` (`concurrency.md` §6). The constructor's funnel is `[F|this S, E] mut`, so `E` is read off its parameter, and `F` is any type, so that `core` passes a funnel returning its own `Unit`. `start` has four overloads, with state or without and with sources or without, each spelled apart (`@primitives$start`, `startOn`, `startAlone`, `startAloneOn`). A call resolves against the overload without its last parameters, and `Supplied.pool_method` then appends what the checker supplies: `test`, as for a worker, and for a pool with state `publish`, a lambda `P(event E) { return @primitives$publish(event); }` whose return converts the `@primitives$Unit` to the `P` the step's publish function returns, through the implicit constructor. No program names `@primitives$publish`. The stateless overloads take a pool of any `S` and `E`, which `core` narrows. `elements` is rejected on a pool of reference-typed elements, since a copy of an owner would be a second owner, and `state` on a pool of reference-typed state for the same reason. `@primitives$finish` is a function whose parameter is a take, `^@primitives$WorkerPool[T, S, E]`, and which returns `^S` of either kind (§6.8), so the caller's symbol is spent and a settled pool is rejected as for any take. |
| Operator | Candidates from the operand types' home packages only; imports add none (`operators.md` §2.2), apart from `==` over two literals of one concept type, the compiler's own (`operators.md` §2.7). A type operand has no home package, so the other operand's home supplies the candidate, and two type operands find none (`operators.md` §2.8). An operand is passed as written, so resolution stops after the generic phase and a literal operand needs an overload declaring its concept type (§2.7). `~` on a numeric literal calls nothing: it is typed as the literal of the opposite sign, and on a literal parameter as an internal `@concepts$negate` call that lowering folds once the literal is known. A swapped `Op` is resolved as the primitive with operands in passed order (see sem-D8). |
| Abort handler | Required on every abortable call and on every member read of a variant, rejected on a total member read (sem-D13); the handler's `resolve` values must have the handled operation's success type; every path ends in `resolve`, `return` or `abort` (`error-handling.md` §3.1–§3.2). |
| `comptime` | The marked call is typed as an ordinary call and becomes `Expr.Comptime` around it; `Comptime_check` then holds its form, its result's type, what its arguments pass, and that nothing in it leaves the verb, and the analysis `Comptime_locals` later checks the locals it names ([`comptime.md`](comptime.md) ct-K1, ct-K2, `effects.md` §5.6). A statement that is a marked call is the expression with its value dropped. A marked call, like a spawned one, takes no block: `Calls.takes_no_block` reads the checked call's view (`Call.takes_block`), so the rule sees the parameter types at the instance the call names, and holds for a constructor as for a verb. |
| `match` | Every case covered by exactly one arm; every arm yields the same type — no arm is a coercion site, so "the same" is exact (`adt.md` §5). |
| Block argument | A block argument yields nothing (`control-flow.md` §2.4) and is typed `Block_arg`, which matches any `@concepts$Block[T]` parameter, so a block fixes no type parameter and the checker selects the callee from the other arguments alone (`generics.md` §5.5). Until its call resolves, the checker holds the argument as `Overloads.Pending.Deferred_block`, an id, so no untyped block can reach the tree; `Overloads.with_call_blocks` brackets each call, and types a block no resolution reached with its binder at the error type, so its mistakes are still reported. After resolution, `Overloads.finish_blocks` types the block's body, giving its binder `(name);` the parameter's `T` after substitution (`control-flow.md` §2.5). The binder is read-only (`Places.check_writable`), and the analyses treat it as a parameter of type `T`: it borrows the value, or holds the reference when `T` is an `&` type. `Block[&T]` and `Block[T]` are therefore different types, and a block parameter is handed on only where its type argument matches. A type parameter that a block parameter's type argument names is fixed by an `&` argument to that `&` type, the argument's own type (`generics.md` §5.2), so `run` given an `&T` value runs its block with `&T` (`Overloads.held`); a `^` argument fixes it without the `^`, so `run` borrows a roaming owner. A block is no value: it fixes no type parameter, no function type takes one, and no `return` or `abort` hands one on. A `@concepts$Block[T]` parameter type is canonical without `T`, so two overloads that differ only by it conflict (`functions.md` §4.1). No introduction appears anywhere inside `Block[...]`, because the type argument introduces no parameter (`generics.md` §4.4, §5.5), and an instance's type argument is checked as a parameter's type is (`Type_decls.wrong_kind`). A block parameter that a body passes at two calls counts as running more than once (`Repeats`). |
| Collection literal | `@concepts$Array[T, n]` when every element has the same type `T`; with bare literal elements `T` is their concept type, which fixes a parameter at a marked occurrence like any other type (`generics.md` §5.4), and its elements convert one by one where a parameter fixes the element type as a concrete type or a bare occurrence (`types.md` §4.2). A map literal's `@concepts$Map[K, V]` is read the same way, its keys and values each converting. Elements of both `T` and `&T` make a literal that only `&T` elements take, `ArrayRef.refs([p, r])` (`generics.md` §8.4). |

---

## 6. The tree

`lib/tst/model/nodes.ml` follows the SST rule: it is the SST's tree with the
differences commented where they occur. Every `Expr.t` gains `ty : Ty.t`. The
differences that matter:

**sem-D7. Names become references.** `NameExpr` becomes `Var of Name_ref.t`:

```ocaml
type Name_ref.t =
  | Local of Local_id.t        (* a symbol or parameter of this verb *)
  | Global of Decl_id.t        (* a package constant or lambda-variable *)
  | Number_param of Param_id.t (* a number parameter read as a value, generics.md §3.5 *)
  | Intrinsic of Intrinsic.t   (* @program$console, ... *)
```

**sem-D8. Calls name their callee, and `Call_form` goes.**

- `Call` holds `callee : Verb_ref.t`, the resolved declaration, the
  signature it resolved to, and the generic arguments it was instantiated
  at. The checker records the signature it resolved, an intrinsic
  constructor's included, so no later stage looks a callee up again.
- A call's arguments fill its signature's parameters one to one, in order;
  the arguments the checker supplies (`Supplied`) are in that list too. An
  argument at a `T Type` or `n @concepts$Int` parameter picks the instance
  and passes no value. `Tst.Call` reads this view off a call node: each
  argument with its parameter's position, the parameter, its type at the
  call's instance, and its role (`Subject`, `Value` or `Picks`). A call
  whose counts differ is a bug in the compiler.
- A checked body keeps its parameters as `Parameter.t` rows: the
  signature's parameter, its position in the signature, the body's local,
  and whether it is the subject. A parameter that picks the instance has no
  row. A body's row and a call's argument at the same position belong
  together: a row's `index` and a call pass's `Call.pass.index` count the
  signature's parameters alike, so an analysis's summary of a verb is keyed
  by signature position, which a call reads without renumbering.
- Calling a lambda-variable is a separate `Call_value` node, since there is no
  declaration to name.
- The SST kept `Call_form` because a method and a function resolve differently
  ([`desugaring.md`](desugaring.md) §2.11). After resolution, the callee's
  declaration shows whether it is a method and whether it is `mut`, so the form
  carries no further information. The `:`/`!` check runs while resolving, against that
  declaration.

`Op` and `Flip` stay separate nodes. Each gains `impl : Verb_ref.t`, and `Op`
keeps `swapped`, whose meaning is unchanged: operands in written order,
evaluated in written order, passed the other way round
([`operators.md`](https://github.com/zane-lang/spec/blob/e0b4249/spec/operators.md) §2.3).
Folding `Op` into `Call` would force `Call` to carry `swapped` too, on a node
where it is otherwise always false.

**sem-D9. Every inserted implicit constructor is a node.**
`Coerce { ctor : Verb_ref.t; value : Expr.t }` wraps the argument it converted
and takes that argument's span. A literal passed to an `Int` parameter is
therefore a `Coerce` of that type's implicit constructor from `@concepts$Int`
around an `Integer_lit`. No later stage re-derives a coercion, and a diagnostic about one
can point at the argument that caused it. An array literal whose elements
convert has each element wrapped in a `Coerce`, and a map literal each key
and value that converts. A concept parameter that passes a literal on has
no entries to wrap, so the argument becomes `Coerce_elements { ctor; path;
value; regroup }`, whose type is `value`'s with the entries that `path` reaches
converted. `path` steps into the literal from the outside, through
elements, keys or values, so `[Elements; Elements]` converts each element
of each element of `[[1, 2], [3, 4]]`; a map literal whose keys and values
both convert is two of them. An entry that is itself a literal converts
entry by entry, at every level of a nested literal. A map literal given to a parameter
whose key type `K` satisfies `@kinds$Equal` also carries the comparison it is
grouped by (`T.Expr.grouping`, `Overloads.grouping`, `generics.md` §8.7): a
lambda over two `K`s that calls the `==` an ordinary comparison of two
`K`s selects, a direct one before a generic one, and gives `@primitives$Bool`,
which lowering runs once where the literal is written. A
`Coerce_elements` whose path ends at a map literal's keys carries such a
lambda too, as `regroup`, over the type the keys convert to: lowering groups
the kept entries again by it where the converted keys are held
(`T.Expr.Again`). Lowering wraps each entry of the
literal the parameter names (`Literals.literal_of`). `Tst.Entries` pairs
each step with the entries and the entry type it reaches: the checker
builds paths and their types through it, and
lowering follows them, and runs each entry of a literal once, through it
too.

**sem-D10. Constructor calls resolve to their real construct.** The SST's `Constructor`
covers three different constructs, which the checker separates by types alone:

- `Construct { ctor; args }`: a positional, named or field constructor.
  Field-constructor entries **keep their written order**, each tagged with the
  field slot it fills. Reordering them into declared order would reorder their
  evaluation.
- `Case { variant; case; payload }`: a variant case form. This is "not a
  constructor verb" (`adt.md` §3.2), so it has no `ctor`.
- `Enum_member { enum; member }`: a payloadless member (`adt.md` §2).

The SST's `TypeMember`, `TypeValue` and `DotAccess` resolve the same way:

| SST node | Becomes one of |
|---|---|
| `DotAccess` | field read (a slot index); variant member read (abortable, sem-D13); enum-map read |
| `TypeMember` | enum member; variant case; named constructor; associated function |
| `TypeValue` | a type used as a value, an argument or operand that fills an explicit `Type` parameter (`generics.md` §5.3, `operators.md` §2.8): any type, typed `Type`, resolved like a written type over the enclosing verb's parameters, so its arguments and a verb type's result are checked where it is written; a roaming owner is rejected by the rule a `[ ]` argument follows (`Type_decls.type_argument`), with the same message |

An expression that failed to type is an `Invalid` node of type `Ty.Error`
(sem-D4). A declaration carries what passes 3 and 4 resolved about it, and a verb
its typed body — or, for a generic verb, none: its bodies are the instances
(sem-D12), which the tree lists after the packages. A field constructor's
defaults (`types.md` §3.3) are typed where it is declared, and the tree lists
them last, per entry slot: a declaration's, and each instance's of a generic
one, so a call that leaves an entry out passes the default its instance
typed.

**sem-D11. Facts for later analyses live beside the tree, not in it.** Resting
places per parameter and the list of generic instances are side tables keyed
by `Decl_id`. The tree stays one shape for every consumer.

---

## 7. How it was built, and how to look at it

Each step of the plan ended with `dune runtest` green and a golden file for
what it added, the way the SST landed:

1. `--package DIR` in the driver, and assembly: files grouped by package, a
   package-line mismatch reported.
2. The intrinsic table.
3. Passes 1–2: declaration table and import maps.
4. Pass 3 and `Ty`: type declarations.
5. Pass 4: signatures and overload-set checks.
6. Pass 5: expressions, calls and overload resolution, coercion, abort
   handlers, `match`.
7. Generic instantiation (sem-D12).

The driver prints three views of a package build:

| Flag | Prints |
|---|---|
| none | The packages assembled from the directories |
| `--decls` | Every declaration with what passes 1–4 resolved: definitions, alias targets, signatures |
| `--tst` | The whole typed tree: every body, with a type on every expression, and every generic instance |

Either of the last two prints every diagnostic and no tree when there is one.
The goldens in `tests/semantics/golden/` are those views: `typing.accept.decls` and
`typing.accept.tst` for a build of `app` and `shapes` that checks, and
`typing.reject.err` for a build that fails every way the passes can report, one
fixture file per area.

`typing.accept.tst.spans` checks the spans of the same build, the way
`tests/parser/golden/` checks the CST's and SST's: `span_dump --tst` takes the
same `--package` flags and prints every node of the typed tree, generic
instances included, with the source text its span covers. The TST is built
from many files, so each line reads its text out of the file its own span
names. A node the checker built -- a `Coerce`, a parameter's local -- shows
there what it points at.

## 8. Answered questions

The first draft left four questions open. These are the answers.

**sem-D12. A generic verb's body is checked once where it is declared and once
per instantiation.** A parameter's only bound is `Type` or `@concepts$Int`
(`generics.md` §3.3). So a body that writes `a + b` on a `T` has nothing to
resolve `+` against until `T` is known. The signature is checked once. The body
is checked once per distinct set of arguments, memoized by `(Decl_id, args)`,
and the TST holds one body per instance. The declaration-site check, below,
reports the errors that hold for every `T`. An error that only an instance exposes
is reported at the origin of the instance's type arguments, with the chain of
calls from there. The instance's provenance (`Provenance.t`) holds that chain
and origin: pass 5 makes it once, when it requests the instance, each check of
the instance runs in an environment that carries it (`Env.within`), and
`Provenance.report` renders every diagnostic through it. The note names each
instance along the chain with its type arguments and each call that reached
the next; a chain of more than four instances shows its first three and its
last.

An instance asked for while another is checked extends that one's chain of
instantiations: `main` calling `f[Int]`, whose body calls `g[Pair[Int]]`, is
the chain `f`, `g`. A generic subscript's instance joins the chain too. A declaration that occurs more than 64 times along one
chain is reported where the call that would extend it is written, with the
first links of the chain: `f[T]` calling `f[Pair[T]]` asks for a new instance
at every step and never reaches a fixed set. Since instances are memoized, a
chain that only revisits a fixed set of instances stops growing, so only such
a chain gets that deep. The limit is on one chain's depth; uses on separate
chains are not counted together, so one generic verb can be used at any number
of distinct arguments. The latest instance requested is checked first, so a
chain is followed to its end before the instances beside it: `f[T]` calling both
`f[Jar[T]]` and `f[Crate[T]]` is reported after about 64 instances, not after
the `2^64` its branches would need. Once reported, a declaration is given
no more instances.

Every generic verb is also checked once where it is declared, with each
type parameter standing for a **veiled** type (`Ty.Veiled`). A veiled value is
one whose type is a type parameter (`generics.md` §3.8). A veiled type is a
type of its own, equal to no other, so a veiled value fills a parameter of
its type `T` or of a type parameter of a kind the kind of `T` satisfies, and a
declaration, a return or a parameter of a concrete type takes none. The
uses §3.8 forbids besides are reported by name: reading or writing a field,
reading an enum map, naming an enum member through the parameter
(`T.red`), a `match`, a subscript of the value, which no kind requires
(`Veiled.subscript`), and calling the value as a function value. Each of those is reported where the body writes it, whether
or not anything instantiates the body. `T(...)` and `T.name(...)` resolve
there against the constructors the kind of `T` requires, and build a veiled
value; one the kind of `T` does not require is reported where the body writes it
(`Veiled.unrequired_constructor`), and each instance resolves the call again
against the type that fills `T`. A method on a veiled
subject, a function called by name with a veiled argument, and an operator
or `~` on a veiled operand, resolves here against
the requirements of the kind of its type (`Requirements.through`) and the
verbs generic over a parameter; one the kind of the parameter does not require is reported
where the body writes it (`Veiled.unrequired`), even when every instance
would find a verb of the type that fills it. In each instance a method or a
function resolves again, against the type that fills the parameter, which
declares a match for each such requirement in its home package. A
constructor, an associated function or an operator does not: an instance
runs the verb resolved in the body (`Chosen`). The body is read ahead, quietly and
veiled, before its first instance (`Program.read_ahead`), which files for
each such call the declared verb or the requirement it resolved to, and an
instance runs that verb, or the match of that requirement for its type
arguments. Resolving again could reach another verb, since the home package
of the type that fills `T` is then searched too (`types.md` §3.11), or miss
the match, when the body converted the argument whose type leads to it. A
match may name its entries otherwise than the requirement, and an entry the
body leaves out takes the match's default; a match that declares none is
reported at the instance. A call
with a veiled argument, whether of a method, a function, a constructor of
either form, a case form, an operator, a subscript or a worker intrinsic,
resolves here as any call does, and one that no overload takes, or that
several take, is reported where the body writes it, whether or not
anything instantiates the body, even when every instance would resolve it
(`veiled_error`); a no-match names the parameter of the veiled argument. The
call's result keeps the overload's result type. In `echoed(x).level`, with
`T echoed(x T Type)`, the field read is therefore of a veiled value and is
reported, and so is `(k + k).held.level` when `+` is declared on
`Keeper[T Type]`. A subscript typed at a veiled argument is the check's own, and the program
holds only the subscript's instances at real type arguments.

What this check reports besides depends on whether anything instantiates the
body:

- A body nothing instantiates gets all of its errors here, so an unused body
  is not an unchecked one. A mistake that does not depend on a parameter, such
  as a name that resolves nowhere or `Int(1) + String("a")`, is wrong in every
  instance.
- An instantiated body keeps only its veiled-value errors from this check,
  since its instances report the rest. An instance's error about the same
  place is that use failing for one type argument, so pass 5 drops it. An
  instance of a parameterized package (sem-D15) reports its error at the use
  itself, and pass 5 drops any other report there.

Number parameters stay symbolic. Pass 5 requests no instances during this
check, records no uses for an instantiated body, and puts nothing into the tree. An error that
only an instance exposes, such as a type argument with no constructor of the
name `T.name(...)` calls, is reported at the origin of its type arguments
(below). When a body is checked is a property of this compiler, not of the
language, so it stays out of the spec. This fits the home-package
instantiation plan in [`generics.md`](generics.md).

**sem-D13. A member read takes an abort handler.** `adt.md` §3 makes a variant
member read "an **abortable** access (`?` / `??`)". Whether a read is of a
variant is a question about the target's type, so the grammar accepts a handler
on any member read: `DotAccess` carries an optional abort handle in the CST and
the SST, attached by `attach_abort_handle` in `lib/cst/parser_actions.ml` as a
call's is. Typing then requires one on a variant read and rejects one on a
total read, the same rule it applies to calls.

**sem-D14. No declaration reuses an identifier visible where it appears.**
`lexical.md` §4.5 forbids shadowing for every declaration a file reaches by a
bare identifier, and the checker reports a collision at the declaration that
reuses the identifier. One value, `Scope.t`, holds every identifier
visible at a declaration: frames of locals and parameters, innermost first, the verb's
type and number parameters, and the file, whose package members and
imported names `Env.bare_values` and `Env.lookup_types` list. Each entry
keeps the span of its declaration, and `Scope.declare` checks a new
declaration against all of them and adds it. A frame is a `List`, such as
a parameter list, or a `Block`; an identifier declared twice in the
innermost `List` frame draws "the parameter `x` is already declared at
...", and any other collision draws "`x` names the declaration at ...,
and a local may not reuse an identifier in scope", where a parameter's
message reads "a parameter" in place of "a local" and a binder's reads
"a binder". `Collect` reports two package members and an
import that collides through the same two functions,
`Scope.report_duplicate` and `Scope.report_reuse`.

- `Context.declare` declares a local, a `match` arm's or a `?` handler's
  binder, and a block's binder.
- `Verb_signatures` declares a verb's parameters, a field constructor's
  entries and the `~` operand included, and the type and number parameters
  its signature introduces (`Scope.declare_generic`), and
  `Type_decls.header_params` declares a type's `[ ]` header the same way.
- `Lambdas.lambda` declares a lambda's parameters in a scope that
  `Scope.lambda` cut down to the file and the verb's generic parameters,
  since a lambda captures nothing (`functions.md` §7.4) and so no enclosing
  local is visible in it.

A method keeps its exemption: a method is reached only through its
subject, so `Env.bare_values` leaves methods out and no declaration reuses
a method's identifier. `tests/parity/rules` holds each kind of
declaration to the same message.

`Env.bare_values` counts verbs and package constants that a program calls or
reads bare. A method is reached through `:` or `!`, which §4.5 exempts, so a
local may share a method's identifier. Two declarations whose visible regions
do not overlap may share an identifier: two verbs' parameters, two `match`
arms' binders, or the binders of two blocks written one after the other.

The fourth question, what `core` declares, turned out not to be one. `core` is
an ordinary package, so the compiler has no more need to know its declarations
than any other package's, as sem-D3 states.

**sem-D15. A parameterized package is checked once where it is declared, and
each of its instances is a package of its own, made in pass 2.** `packages.md`
§2.6 makes every distinct argument list on a parameterized package name a
package instance, and §3.10 has every import of one write the arguments in
full. An import or export line whose arguments the compiler can read creates
the instance: `Package_instances.arguments` resolves each argument in the
importing file's scope, syntactically, so `synth$Synth`, a `@primitives$`
type, a number, a parameter of the importing package or an associated alias
reached through one becomes a `Ty.arg`. The instance's id is the home's key
followed by its arguments' spelling, `clap[synth$Synth]`, and two imports
that spell the same arguments reach one instance. `Collect.instantiate`
then makes a new `Env.file` for each of the home's files, sharing its SST,
with `bound` mapping each header parameter to its argument, and `header`
to the parameter itself, which the language server names (lsp-D6);
`Type_decls.scope` and every body context add `bound` to the parameters in
scope, so the instance's declarations are filed and checked with the
arguments in place of the parameters. Its imports are read afresh in the
instance, which is how `import plugingui[App];` inside `clap[synth$Synth]`
reaches `plugingui[synth$Synth]`. A chain of instances that returns to a
home it passed through is a cycle, reported once among the parameterized
packages by the ordinary import-cycle check.

The parameterized package's own files go through every pass too, under the
home's key, with `bound` mapping each parameter to itself: a type parameter to
`Ty.Veiled`, and a number parameter to `Ty.Number_param`
(`Collect.own_params`). `Type_decls.resolve_headers` resolves `AppKind` and
every other kind that a header writes for a parameter. So sem-D12's rules for
a veiled value hold for a value of type `App` in every declaration of the
package, as they do for a value of a generic verb's parameter. An import in
the package that passes its parameter on, `import plugingui[App];`, makes the
instance `plugingui[App]`, whose argument is veiled; `App.Params` as an
argument is a parameter of its own, held to the `ParamsKind` that `AppKind`'s
requirement `alias AppKind.Params = ParamsKind;` names
(`Package_instances.reached`). `Env.is_template` holds for the package itself
and for every instance with a veiled argument. No declaration of either enters
the program, which lists the package itself without declarations, so that a
library may be built from a parameterized package alone. The passes after the
check read `Env.program_packages`, which leaves both out.

`Program.check_templates` checks the bodies and constants of each
parameterized package before pass 5 checks any instance. For a package with
an instance in the build whose arguments fit, it reports only the uses of veiled values, and the
instances report the rest, as sem-D12 has it for a generic verb; for any
other package it reports every error. Passes 1 to 4 report the first error
at each place in a parameterized package's files, which is the package's
own, and leave out what the instances report there. Whether a struct that
holds a parameter crosses into C depends on the argument, so the check of a
foreign verb or an exported lambda leaves such a type to the instances
(`Foreign_decls.left_to_instances`).

Pass 5 records in the `Chosen` table which verb each constructor,
associated-function and operator call in the package's bodies resolves to,
when the package has a type parameter, and an instance's call runs that verb,
as sem-D12 has it for a generic body. A number parameter is not veiled
(`generics.md` §3.8), so a package with number parameters alone files none.

A kind that the package declares, such as `AppKind`, is filed once with its
requirements, in the home, and every instance's names hold that one
declaration (`Collect.share_kinds`). So `clap[synth$Synth]$AppKind` and
`clap[drum$Drum]$AppKind` are one kind, and a value whose type parameter is
held to `AppKind` passes to a verb of either instance. A requirement that
names a parameter of the package, or a type the package declares, would differ
between instances, and is an error
(`Verb_signatures.check_same_in_every_instance`).

The lines that write arguments wait in a queue until the other imports of
every file are read. An argument may name a package another queued line
brings, `import c[p$Thing];` before `import p[Int] as p;`, so a line whose
arguments cannot be read yet waits for the next round, and is reported
only once a round settles no line.

A plain import of an instance, `import clap[synth$Synth];`, files the
qualifier `clap[synth$Synth]`: the package's name, with the arguments
spelled as the instance's id spells them. A use site writes the instance's
full name, `clap[Synth]$describe()`, which the parser reads into
`Name_type.Qualified` or `Name_expr.Qualified` with its arguments, and
`Package_instances.qualified` reads the arguments in the file's scope and
looks up the same qualifier, so any spelling of the arguments reaches the
instance.

`Package_args`, after pass 4, checks each use's arguments against the
home's header: their number, a type for a kind and an integer for an
`@concepts$Int`, and whether each type satisfies its parameter, with
`Type_decls.satisfies`, reporting at the argument. An instance with a misfit
argument keeps no declarations, and passes 3 and 4 run again, on fresh
tables, without it: a report does not record which instance made it, and
the misfit's reports in the files it shares with its home restate the
misfit, while another instance's stand. In pass 5 and the analyses, a report
in those files is made once per instance that reaches it, so the checker
keeps one per location and message: two instances' identical reports are
one, and two different reports at one place both stand.

An instance belongs to its home: `Tst.Assembly.home_of` strips the
arguments, so the stamp, the library and the C are the home's (`Env.interface`
reads the home's interface, and the driver gives the home's C the glue of
every instance's foreign verbs), and its symbols read
`clap[synth$Synth]$describe(...)`, with a stamp before each package's name
([`symbols.md`](symbols.md)). A compilation emits the code of every
instance whose arguments are concrete that it reaches, a stamped dependency's
included, since the dependency's
object was built before the arguments were known, and the linker merges the
copies (`separate-compilation.md` sep-C4).
For the same reason the dependency's object may lack the glue for an
instance's foreign verbs: the driver writes that glue in the consuming
build, against the C names the object defines under the home's prefix,
and keeps no retained module of the home's C while it does. Every build
making the instance writes the same thunks, so they are shared, each in a
COMDAT of its own where the target has COMDATs, as a generic instance is
(`separate-compilation.md` sep-C4), and the linker keeps one copy. A header
whose glue would hold a copy of private state the object's sources hold
is refused instead, as for a source assembled apart (`ffi.md` ffi-F9).

---

## 9. Where the spec is silent

These are this compiler's choices, not the language's, so like sem-D12 they stay
out of the spec.

**Literals.** `true` and `false` have the type `@primitives$Bool`; the spec
names concept types only for numeric and text literals (`syntax.md` §2.8).
A package's implicit constructor from `@primitives$Bool` converts them to
its own boolean type at a coercion site.

**The intrinsic table.** Each intrinsic a program can name also needs a
description in `intrinsic_docs.ml`, which the language server shows; the
unit test `intrinsic_descriptions` (`tests/unit/unit.ml`) fails on an
intrinsic without one. The spec names the scalar primitives, the
`@operators$` functions over them and the conversions between them
(`syntax.md` §2.7, `types.md` §2.7). Beyond those, `intrinsics.ml` holds what
a `core` needs to be written at all: the constructors, none of them implicit,
that build an `@primitives$String` from an `@concepts$String` and a container
primitive from its literal, element access on `@primitives$Array`,
`@primitives$List` and `@primitives$ListRef`, and `push`, `size`, `remove`
and `swapRemove` on both lists, one overload per list. The worker pool's
signatures are widened the same way (§5, "Worker pool"): its step, funnel
and publish function return any type that converts, so that `core` can pass
lambdas written with its own `Bool` and `Unit`. An index, a size and a count are each an
`@primitives$I64`. `remove` and `swapRemove` move the element at an index
out, given as `T` from a list of values and as `^T` from a list of owners, and
the list closes over its place: `remove` moves
the later elements down, keeping their order, and `swapRemove` moves the
last element in. An index outside the list stops the program, as reading there
does. Where nothing takes the element, it dies there, which is the
disappearing place of `lifetimes.md` §2.1.

**A `match` arm is where its `return` goes.** `=> expr` is `{ return expr }`
(`adt.md` §5.1), so a `return` in an arm gives the arm's value, not the verb's.
An `abort` in an arm, and an unhandled abortable call in an arm's `return`, are
the arm aborting: an aborting arm makes the `match` abortable (§5.4), and the
`match` then needs a handler like any abortable expression. Aborting arms must
share one abort type.

**A failed case read aborts with `@primitives$Unit`.** `adt.md` §3 makes a
variant's member read abortable without giving it an abort type, and a handler
may bind one.

**Subscript arguments are coercion sites.** They are positional arguments to
a declaration with parameters, and `types.md` §3.9 indexes a `List` with a
literal, `weapons[1]`, which only a coercion site allows.

**An `@concepts$Int` value parameter is a number parameter only when the
verb uses it as one.** The spec spells an explicit number parameter,
`Array[T, n](T Type, n @concepts$Int)`, the same way as a parameter that
takes an integer literal, `implicit Int(value @concepts$Int)`
(`generics.md` §5.3, §5.4). This compiler infers genericity from the uses
rather than
the concept: a parameter is generic when the verb puts its name where a number
goes. That is either a type the verb writes -- in its signature, or in its
body's local declarations and lambdas -- or an argument to another verb's
number parameter. `Array[T, n]` writes `n` in the type it returns, so `n` is
generic; `relayed(values Array[Int, 3], n @concepts$Int) =>
measured(values, n)` hands `n` to `measured`'s number parameter, so it is
generic too; nothing in `Int`'s constructor depends on `value`, so `value` is
an ordinary parameter. A generic and an ordinary `@concepts$Int` parameter
are compile-time integers either way (`syntax.md` §2.8). The distinction is
what keeps sem-D12 affordable: were every such parameter generic, each distinct
literal a program writes would be a new instance of `Int`'s constructor, a
body to check and a function to write out.

Whether a callee's parameter is a number parameter can itself turn on the
callee's body, so pass 4 settles this for the whole build before it builds a
signature: it starts from the parameters' types and promotes a parameter
whenever a call hands it, by name, to a number parameter of some candidate
with the right arity, until nothing changes. Chains resolve, and a cycle of
calls that never reaches a number parameter stays ordinary. The candidates are
matched by name, ahead of overload resolution, so a call that resolves to an
overload the promotion did not anticipate leaves a parameter generic that did
not need to be; that costs instances, never correctness.

An explicit number and one inferred from another argument must be equal, so
`measured(values Array[Int, n], n @concepts$Int)` called with a
three-element array and `4` matches nothing.

**Borrows** (`lib/tst/analyses/borrows.ml`, [`memory.md`](https://github.com/zane-lang/spec/blob/2a02e33/spec/memory.md) §2.9.1,
[`adt.md`](https://github.com/zane-lang/spec/blob/2a02e33/spec/adt.md) §5.1). A call's borrows are its subject and each argument
passed to a bare parameter, or to a `^T` filled with a value type. An `&`
argument to a bare parameter borrows the object the reference names, and an
argument to an `&T` parameter is not a borrow. A call is an error when a borrow overlaps a place
written by its `mut` subject (for a borrow argument), by a block argument, or
by an argument written after it. A subscript borrows its target and its
indices the same way, so `grid[row, row!next()]` is an error. A part writes a place it assigns or makes the
subject of a `!` call; a lambda in it writes nothing. The first read of a
spawn's result runs the spawn's handler, so a part that holds that read also
writes what the handler writes. The spawns analysis records those reads
(`Spawns.settles`), since it follows which read is the first. A move of a borrowed owner
is an error of the moves analysis. A `!` call also writes what its subject reaches through a
reference it holds, in a field or an element, and passing on a block
parameter writes whatever the caller's block does. Places overlap as for spawns. A reference local stands for every place
any of its bindings names, its declaration and every repointing anywhere in
the body, since a loop body or block argument may repoint it before the
next run of earlier statements. An `&T` parameter is a root of its own,
apart from the subject and the block parameters; where the body relies on
that, the verb's summary records the pair, and each call checks it against
the arguments it passes, or records it in turn when it passes its own `&T`
parameter along. Summaries are computed to a fixed point, as for scopes. A
call through a function value, which carries no summary, keeps every `&T`
argument apart from its `mut` subject and its block arguments. Any other
path through a reference, an `&` field or a call's result, is unknown and
judged by type; a place the body owns, the subject and a borrowed parameter
are never inside one, since the caller keeps them apart. Constant, enum-map
and subscript bodies are walked like verb bodies. This holds for value-type arguments too: a value
parameter is a borrow, so `if(dirty) { dirty = false; }` is an error. While a
`match` binder names its scrutinee's payload, the arm writes the scrutinee
only through the binder.

**Locals of a `comptime` call** (`lib/tst/analyses/comptime_locals.ml`,
[`effects.md`](https://github.com/zane-lang/spec/blob/7f5d48f/spec/effects.md) §5.3, §5.6). A call marked `comptime` may name a
local of its body when the statements before the call fix the local's
value from literals, constants, capability parameters and other marked calls. For each marked call, the
analysis walks the path from the body to the call and, in each block on it,
takes every statement before the call that writes a local the call depends
on, whole, except a `!` call on a capability, which writes state
outside the program; each local a statement taken names joins those the
call depends on, to a fixed point, except a local only a marked call in it
names, which that call computes itself. It reports a local that is a parameter or a binder
around the call, one whose type is not a value type, one written again in a
block around the call that can run more than once (`Repeats`), and one
written by the statement that holds the call outside the blocks the call is
in. A statement taken may not give a value that reaches a capability to a
call that is not marked, though a marked call in it may read; nor may it
return from or abort the verb, or call an exiting verb outside a block of
its own. The statements taken run in the function the call is lifted into,
so `Comptime_writes` refuses a write of capability-backed state that they
can make, on any path, as `Comptime_writes` refuses a write the call can make
([`comptime.md`](comptime.md) ct-K7). The
statements taken for each call go in the program's `comptime` table, keyed by the marked expression, which lowering reads
([`comptime.md`](comptime.md) ct-K2, ct-K3). A lambda's body is a body of its own,
since a lambda names no local of the code around it.

**Constructor and enum-map lookup.** A type's constructors are the
constructors and associated functions declared in its home package, and those
declared in the home package of a parameter's type. A call `T(...)`,
`T{ ... }` or `T.name(...)` collects its candidates from the home package of
`T` and from those of its arguments' types
([`types.md`](https://github.com/zane-lang/spec/blob/6062dcd/spec/types.md) §3.11,
`Constructor_calls.constructors_reached`), so it types its arguments first.
It needs no import of any of them, the current package adds nothing for
being current, and an entry left to its default adds no package. What
`implicit` marks changes only whether a coercion site may insert the
constructor: `@primitives$String(text)` reaches `core`'s conversion from its
`String` as it would without the mark. A coercion site calls the implicit
constructor it selected and resolves nothing again, so another constructor
of the same types' packages never takes its place (`types.md` §4.2). An enum
map is found in the home package of its enum and in the current package, the
order `functions.md` §6.1 gives methods.

`init{ }` is legal only in a constructor of the type's home package
(`types.md` §3.7, `Members`): one declared elsewhere returns what another
constructor of the type builds, even when every field is public.

**Every mould declares constructors.** An enum's or a variant's constructor is
a verb named after the type, like a struct's (`types.md` §3.1, `adt.md` §2.2,
§3.3). Its body returns a member or a case, so `init{ }` there is an error
that names the form the body returns instead. An enum or a variant has no
fields, so every constructor it declares is positional. Pass 4 reports an
error for a field list on an enum's or a variant's constructor, and for a
named constructor whose name is a member or a case of its type (`types.md`
§3.4). `Type.name` therefore names one member, one case or one set of named
constructors, and a call resolves it in a fixed order: a variant case, then an enum member,
then the named constructors. `Countdown()` with no name always reaches the
constructors. When a variant declares none, the error suggests naming a case
instead.

**An associated function is a named constructor that writes a return
type.** `Int Synth.maxVoices() => Int(16);` is declared after its type and
called as `Synth.maxVoices()`, and it returns what it declares, which need not
be `Synth` (`types.md` §3.4). The grammar's associated-function form, a
return type before `Type.name(...)`, lowers to a constructor declaration whose
`returns` is set, and pass 4 builds it as a `Signature.Constructor` whose
`associated` holds the type it is written after: its result is the declared return type, checked as any
verb's result is, and it is filed among the constructors of the type it is
written after, so a call to `Type.name` reaches it the way it reaches a named
constructor. One written after an applied type, as `Int Box[Int].tag()`,
is reached only through a type that fits that one, so an alias of
`Box[Float]` has no `tag` (`Constructor_calls`); a requirement written
after a kind, as `Int Capped.cap();`, pairs the owners as it pairs
parameters. It builds nothing, so its body has no `init{ }`, and the result
is not compared with the type the name builds. It may abort, so its call owes a
handler as a function's does, while a constructor proper takes none
(`Constructor_calls.constructor_handler`). No member written after a type
is a place: pass 5 reports an assignment to `Type.name` (`types.md` §3.4).
Associated constants and aliases are read through a type as below ("A kind's
requirements").

**A name that fixes every type argument builds that type.** An alias such as
`alias IntPick = Pick[Int]` and a type parameter bound in an instance each
name a type with no argument left to infer. A generic constructor
`Pick[T](x T Type)` could still infer `T` from the call, so `IntPick(String("x"))`
would build a `Pick[String]`. Pass 5 compares the result with the type the
name builds and reports an error when the two differ, for a struct, an enum
and a variant alike.

**A field constructor and a positional one are separate overload sets.** They
are called with different brackets, so no call could confuse the two, and
`types.md` §3.3 gives a type both. Pass 5 resolves both forms with one
routine, which lists only the form's own constructors in an error, and
reports a type that declares no constructor of the form, as in
"`Larder` has no positional constructor". A field-constructor call and an
`init{ }` check their field entries with one rule, so a repeated field is
reported as "the field `shelf` is given twice" in both.

**A generic type named bare in a local declaration** takes its arguments from
the value: `p Pair(Int(1), Int(2))` declares `p` as `Pair`, since the shorthand
writes the constructor's name and a call carries no `[ ]` (`generics.md`
§5.1).

**The read-only analysis's defaults where it cannot see.** Each choice can
only reject more, never let a write through.
- An intrinsic, or a call through a function value, has no body to summarise.
  It is taken to hand every argument back in its result and, when it writes its
  subject, to store every argument there — each only where the parameter's type
  can hold a reference.
- A path into a value is cut at four steps, since a recursive type would let
  one grow without end. A cut path names the place that contains the real path.
- A block argument that runs more than once (as for spawns, above) leaves a
  local holding what any run stored. It is walked again, each run joined into
  the last, until a run adds nothing, and then once more to report, so every
  run is checked against what the runs before it stored. A block that runs at
  most once is walked once.
- A generic verb's summary is the union over its instances.

**The scope analysis's defaults.** Each choice can only reject more.
- A local names everything ever stored in it, at any path: the body is walked
  until that stops growing, then once more to report.
- A call's result names what each argument names as its parameter takes it,
  a reference parameter adding the scope of the place it is minted from: a
  verb may return a reference rooted in any `&T` parameter (`lifetimes.md`
  §1.7).
- A resting place (§1.11) is kept as the pair of parameters, not the path
  between them. Every step of a path takes its root's scope, so the call
  compares the scope of the argument's place, or, for an argument that is a
  reference, the scopes it names.
- A value read through a reference parameter, `other.port`, names that
  parameter's owner. A reference the owner carries outlives the owner (§1.1),
  so the owner is the shorter of the two.
- `push` keeps its value in `this`; no other intrinsic keeps anything. A
  function type carries no summary, so a call through a function value that
  writes its subject is taken to keep every argument there
  ([`lifetimes.md`](https://github.com/zane-lang/spec/blob/2a02e33/spec/lifetimes.md) §1.11).

**What moves, where the spec leaves it to the table.**
- A subscript's body is a place (`functions.md` §2.9), so it moves nothing
  out; reading `list[i]` into an owner is what the move rule then rejects.
- A case read and the value its handler resolves are a place too: the store the
  whole expression feeds determines whether it moves.
- An `@operators$` function or an intrinsic constructor reads its arguments,
  and `push`, `remove` and `swapRemove` take or give an element as the list's
  type argument writes it: a bare `T` over a list of values, which copies the
  value in, and a `^T` over a `ListRef[^T]`, which moves the owner. An element
  is roaming (`memory.md` §2.8.1), so `remove` and `swapRemove` move it out.
- `^T` describes a place, not a value, so no expression's type carries it: a
  `^T` local read, and a call returning `^T`, are values of type `T`. What a
  place holds is read from the local's or the signature's declared type.

**Where a reference source is decided.**
- A `match` binder is its case's payload, so no reference is minted from it.
- A method's subject is a borrow the call lends, not storage, so a call never
  mints one for it: `list[i]:inspect()` is a read.

**Where a wrong-kind type argument is reported** (`generics.md` §3.6). An
explicit argument, in a type written anywhere, is reported where it is
written. An inferred one is reported at the value argument it was read from,
when the instance's own signature puts it in a value mould's field, or holds
it deeper inside the type of that argument; that
instance is then not made, so nothing inside a forwarding verb reports it
again. A mistake that only a generic body's own code makes, and that its
signature does not show, is found in the instance. Pass 5 reports it at the
origin of the instance's type arguments, the call outside every instance
that began its chain, and the message names the path from there: each
instance along the chain, where the previous instance calls it, and the place in
the body (`generics.md` §3.8). A generic subscript's instance, which pass 5
types where a call first reaches it instead of from the queue, extends the
chain and reports at its origin the same way. The analyses after pass 5 and
lowering report such a mistake inside the instance, with a note that names
the chain and the call that began it; lowering renders its refusals through
the provenance the instance carries (`Nodes.Instance.provenance`), with the
same `Provenance.report` ([`lowering.md`](lowering.md) §7). One rule finds the argument that
supplied a type, for a wrong-kind type and a concept type alike
(`Type_decls.supplier`): the first argument that fills a type parameter with
a type that holds it.

**Kinds** (`generics.md` §3.3, §3.6, §3.12). A type parameter carries a
kind, as introduced (`Ty.param.of_kind`): `Type`, `#Type`, `@kinds$Either`,
`@kinds$Equal` or a declared kind. The two members of `@kinds$` are the
compiler's (`Ty.intrinsic_kinds`), declared kinds of no package, reached
with no import as every intrinsic namespace is (`syntax.md` §2.7):
`@kinds$Either`'s expression is `Type or #Type`, and `@kinds$Equal` is a
value kind that carries one requirement, `@primitives$Bool ==(left
@kinds$Equal, right @kinds$Equal)`, which pass 4 files with no declaration
behind it (`Verb_signatures.equal_requirement`). A bare `Either` or
`Equal` is no compiler-provided name: `core` declares `kind Either =
@kinds$Either;` and `kind Equal = @kinds$Equal;`, which add no requirement,
so a type satisfies each exactly when it satisfies the intrinsic it names
(`Type_kinds.satisfies_kind` checks the own requirements of `core`'s
`Equal`, none, and then those of `@kinds$Equal`), and a package that does not import `core`
may declare its own. A bare `Either` or `Equal` that nothing in scope
declares is reported with the intrinsic's spelling (`Type_decls.kind_sized`).
A type satisfies `@kinds$Equal` when the `==` an ordinary comparison of two of
its values selects among those its home package declares, a direct one
before a generic one (`Requirements.equal_operator`, which map grouping
uses too), returns `@primitives$Bool` or a type with exactly one
implicit constructor to it, a generic constructor binding its parameters
from that type as any conversion does, and a generic `==` giving its
result at the operand types (`Requirements.converts_to_bool`,
`Requirements.result_at`). A generic `==` that would answer does not
stand in for a selected direct one that does not, and a type with two
`==` in one phase is ambiguous and satisfies nothing; a compiler-provided
type has no home and never does. The concept types of integer, decimal and
string literals satisfy it, and so any declared kind over it alone such as
`core`'s `Equal` (`generics.md` §3.12), by the compiler's own `==` (`operators.md`
§2.7, `Intrinsics.equal_signatures`), which `Operator_calls.operator` offers
for two operands of one of those concept types and records as a call to
`@concepts$equal`: lowering compares numbers by value and strings by their
text as written, folded when both are known. In an instance, an `==` the requirement
gave whose result is not `@primitives$Bool` is coerced through that
constructor (`Operator_calls.operator`). The compiler provides `~` over
`@primitives$Bool` (`operators.md` §2.2, `Intrinsics.flip_bool`), a
candidate of every `~` on one and recorded as a call to `@operators$not`
(`Operator_calls.flip_call`). A `~` the author writes and the `~` that
`a ~= b`, `a <= b` and `a >= b` apply (§2.3) both find it, so `~(a == b)`
over an `@kinds$Equal` parameter is legal as `a ~= b` is. No other operator over a
storage primitive is provided: `==` over two `@primitives$Bool` finds
none. The quiet veiled check of a generic body before its first instance
(`Program.read_ahead`, sem-D12) files which `==`
calls the requirement gave; it reads each body with a type parameter of a
declared kind, and each that calls a constructor or an associated function
with an argument; a subscript's
instance is typed where its call is, and the check runs there first
(`Subscripts.subscript_result`). That check keeps none of the subscript
results it types (`Subscripts.preread`): typed without requests,
they hold no instance, so the call site that types one for the program
types it again and records its body. `Type` is a reserved word
(`lexical.md` §4.4), a keyword token, so a declaration named `Type` is a
parse error, and so is one whose name carries `#`, which marks only a form
on a right-hand side and the kind `#Type` (`types.md` §2.1, `generics.md`
§3.3): the parse driver names the rule each breaks (`Parse.failure_message`).
A kind is not a concept type (`syntax.md` §2.8, §2.11): the type of a type
written where a value goes (`Ty.Type_value`) satisfies no kind
(`Type_kinds.satisfies`), so it is an argument only to an explicit kind
parameter, which takes it as its type, and at an inferred parameter it is a
wrong-kind argument (`Overloads.report_resolution`). Only a `kind`
declaration's right-hand side combines kinds with `and` and `or`: the
grammar reads an expression after a parameter's name only to reject it
(`Parser_nodes.kind_concept`), with a message naming `kind` and
`@kinds$Either`. A `kind` declaration is filed among the
types of its package and expanded where it is written, as an alias is
(`Type_decls.kind_expr`), keeping its name for messages; pass 3 reports a
kind defined in terms of itself and one no type satisfies once, at its
declaration (`Type_decls.check_kind_decls`). Satisfaction compares sides of
the value/reference axis (`Ty.kind_sides`, `Type_decls.satisfies`): a
concrete type by whether it is a reference type, a type parameter by
entailment of the kind of the parameter, and an `&X` or `^X` by `X`. An explicit type
argument is checked with the deferred kind checks, once every type is
defined (`Type_decls.report_kinds`); an alias's argument is checked first
against the kind of the alias's own parameter, then its expansion against
the target's (`Type_decls.check_alias_kinds`), so `alias Holster[T Armed] =
Int` holds `T` to `Armed` though `Int` takes no parameter. An inferred one
where the instance
is requested (`Instances.unsatisfied`), at the argument it was read from; a
generic body that passes its own parameter on to a parameter of a kind it does
not satisfy is reported where it does so, through `veiled_error`. A value
mould's field whose type is a bare parameter, and an `&` over a parameter,
are checked at the declaration (`Type_decls.define`, `check_marker`).

**A kind's requirements** (`generics.md` §3.11, §3.12). A package-scope
verb written without a body (`Body.Required` in the grammar, `required` on
`Sst.Nodes.Verb_decl`) is a requirement. Pass 4 builds its signature with
each kind of its package bound to a type parameter of its own
(`Verb_signatures.requirement`), so each kind name it writes stands for one
type at every occurrence; one that writes no kind, two kinds, or is a
subscript is reported at the declaration. A requirement may introduce type
and number parameters as any verb does, and another kind enters it only as
the kind of one of them. A requirement
is filed under its kind (`Env.verbs.requirements`), never among the
signatures that lookup on a concrete type reads. A package constant
written without a value, `K.name T;`, is an associated constant
requirement (`Env.Constant_requirement`, `Verb_signatures.constant_requirement`):
a signature of no parameters whose result is `T`. An associated constant,
`Synth.name String("Synth");`, is a package constant named `Synth.name`,
which no bare name reaches, and is filed under its type and name as a
signature of the same form (`Env.verbs.associated_constants`), so
`Requirements.missing` matches it as it matches a verb. Its type is
declared in the same package, and its name differs from each case, enum
member, named constructor and associated function of that type
(`Verb_signatures.check_constant_names`). `Synth.name` reads it, and
`T.name` reads the constant of the kind of `T` in a generic body, as a
value of the type the requirement writes; each instance reads the
constant of its own type (`Members.type_member`). An associated alias, `alias Synth.Dsp = SynthDsp;`,
is a package alias named `Synth.Dsp` (`Env.Type_decl` with an `owner`),
resolved, and checked for cycles, as any alias is; `Synth.Dsp` names its
target, and its owner is a type, not an alias, of the same package
(`Type_decls.check_alias_owners`). Written after a kind, `alias
Shooter.Rifle = Weapon;` is an alias requirement, built in pass 3 before
any type is defined so a type definition may write `T.Rifle` as a body
does (`Type_decls.build_alias_requirements`): a right-hand side that names a
kind, `Type`, `#Type` and `@kinds$Either` included, requires a type that satisfies
it, and any other is exactly the type it names. Through a parameter `T`
of kind `Shooter`, `T.Rifle` is a type parameter of kind `Weapon`, one
per parameter and member, and `T.Ammo` is the exact
type (`Type_decls.associated_member`); `Ty.subst` replaces such a derived
parameter once `T` is filled, and unification leaves it until then, so
an argument fixes `T` before a parameter written `T.Rifle` is compared.
Under `or`, an alias requirement is carried when both branches carry it
with equal right-hand sides (`Type_decls.carried_aliases`); `T.Item` for
an alias `A or B` does not carry is reported, and a requirement of a
branch that writes it is not carried
(`Requirements.carried_requirements`). A type matches an alias
requirement when its home package declares the alias and the target
satisfies `Weapon` for `Rifle` or is `Int` for `Ammo`. A concrete type satisfies a
declared kind when it satisfies a kind expression that names it and, for each
requirement, a package the match may live in declares a verb of the same form, name and signature, with the type
where the requirement writes a kind name, apart from parameter names, so an explicit `T Type` or
`n @concepts$Int` slot pairs with the candidate's slot of the same concept
whatever it is named; a
generic verb matches with its own parameters inferred, each satisfying a
kind as introduced
(`Requirements.missing`). For a method or a function that package is the
type's home. For a constructor, an associated function or an operator it is
any home package a call to it would search, read off the requirement's own
types ([`generics.md`](https://github.com/zane-lang/spec/blob/6062dcd/spec/generics.md) §3.12, `Requirements.homes`): for
`String(value Printable);`, read with the type in place of `Printable`, that
of `String` and that of the type. When
several match, overload resolution for those types picks one, a direct one
before a generic one (`Requirements.select`), and two matches of one phase
are an error at the type argument, which names both and their
packages. Where the requirement introduces a parameter, the
match must introduce one in its place, of the same concept, so a concrete
type or a wider kind there is no match (`Requirements.introduces_alike`).
A declared kind with no requirements of its own is compared as its kind
expression (`Requirements.resolved`), so `kind A = Target;` is `Target`
there, while a kind with requirements of its own stays distinct, and kinds
joined by `and`, or by `or`, compare as the sets of what they join
(`Requirements.same_kind`). A body
that passes its own type parameter on to a parameter of a kind it lacks is
reported at that call, naming the first requirement of the kind of the callee's parameter that the kind of the passed parameter does not
carry (`Requirements.uncarried`). A type parameter carries the requirements of each
kind that the kind of the parameter names through `and`
(`Type_decls.carries`), and a kind declared with `A or B` carries what
both branches carry (§3.11). A generic body reaches them through
`Requirements.carried_requirements`, which keeps a requirement of `A` under
`or` when `B` carries one alike: of the same form and name, each matching
the other with the parameter in place of both kinds, apart from parameter
names, `mut` included (`Requirements.same_requirement`). Only the place
where `A` or `B` stands for the satisfying type is replaced; in
`f(this A, x T A)` the `A` of `T` stays. Requirements alike in this way
are kept once, whether `K` declares them or carries them. A parameter
of kind `A` passed on to one of kind `B` carries `B` when `A` names `B`,
or when every requirement of `B` is alike in this way to one `A` carries,
whichever kind declares it, so `A` fills a parameter of `B` when it
restates the requirements of `B` under its own name (`Env.kind_requirements.carried`, which
`Requirements.install` provides). Two requirements of
one kind with one name are one overload set, checked as any verbs' are
(`Verb_signatures.run`). Requirements exist only
once pass 4 has run, so pass 3's kind checks, and pass 4's own, wait until
`Requirements.install` hands `Type_decls` the check; a wrong-kind argument
then names the first requirement the type has no match for. The check and
the checks waiting for it live in the compilation's own type tables
(`Env.kind_requirements`), so no state outlives a compilation, and the
waiting checks report from inside pass 4 at the positions they check, which
`Semantics` sorts with every other diagnostic. A declared kind is expanded
where it is named, once per compilation (`Type_decls.kind_decl`), and one
that would expand to more than `Type_decls.kind_limit` kinds is reported at
its declaration and is `Ty.Error_kind`, so a chain of declarations that
each name the declaration before them twice stays linear. `Ty.Error_kind`
is the kind of anything that failed to resolve: an unknown name, a type
named as a kind, a cycle, or an expansion past the limit. Each is reported
once where it fails; afterwards, as `Ty.Error` does for a type, every type
satisfies it and it entails, and is entailed by, every kind
(`Type_decls.entails`), a parameter of it may be stored as a value or a
reference (`Ty.within_value`), a veiled value of it reports no missing
requirement (`Veiled.unrequired`), and the checker requests no instance of
a verb with a parameter of it (`Instances.request`), so nothing else it
caused is reported. A
compiler-provided type has no home package, so it satisfies no kind with
requirements.

**A verb's `T` is an object type** (`generics.md` §3.10, `functions.md`
§4.1). Overload resolution holds every value argument without its mode
(`Overloads.held`), so a settled owner, a roaming owner and an `&` value fill
a bare `T` with the same object type, and the mode of the parameter
determines acceptance (`modes_agree`). Nested in a type, an open parameter never binds an
`&` or `^` type (`Ty.unify`): `ListRef[T]` does not match `ListRef[&Enemy]`,
and a verb writes `ListRef[&T #Type]`, a marked introduction that a verb's
signature may write in any type argument (`Type_decls.generic_arg`), with the
kind of the parameter within `#Type`. An explicit parameter written `^T Kind` or
`&T Kind` keeps its mark on the parameter's type (`Ty.Roaming` or
`Ty.Reference` over `Type_value`), so `T`, `^T` and `&T` overloads differ, and
it takes only a type argument written with the same mark, filling `T` with the
object type (`Overloads.bind_explicit`). Two generic overloads that differ only
by kinds on opposite sides of the axis are distinct
(`Verb_signatures.opposite_sides`). A candidate with an inferred type that does
not satisfy the kind of its parameter is not viable (`Overloads.kind_misses`).
When no candidate of a phase is viable, the call is a no-match type error
(functions.md §5) whose hint names the kind of the parameter missed (`Overloads.kind_missed`),
unless every miss is a bare literal or a type parameter of the calling body:
those are reported at their origin, the literal with the advice to wrap it
(generics.md §3.12), since a type with no home package satisfies no kind
that carries a requirement (`Type_decls.unsatisfied_because`).
`@controlflow$run` has a bare-`T` and an `&T` overload, and the argument's
type alone selects one (`Overloads.try_candidate`). The container primitives
add an `&T` overload of each verb over references: `ArrayRef[&T, n]`'s and
`ListRef[&T]`'s subscripts, `ListRef[&T]`'s `push`, `size`, `remove` and
`swapRemove`, and the constructor `@primitives$ListRef(&T #Type)`. A
`ListRef` also has an overload of each over owners, `ListRef[^T #Type]`,
beside the overload over values, `ListRef[T Type]`, and the constructor
`@primitives$ListRef(^T #Type)`; `List`'s and `ListRef`'s value overloads
take `T Type`.

**A mark over a type parameter** (`generics.md` §3.6). A `^` marks an owner,
and no reference type satisfies a kind within `Type`, so the checker rejects a
`^T` whose `T` has such a kind. `Type_kinds.roaming_owner` checks every `^`
that a signature, a type declaration or a body writes over a type parameter,
and reports it where it is written. The result depends on which sides of the
axis can satisfy the parameter (`Ty.kind_sides`), never on which type fills it, so
`T @kinds$Equal` and a `T` of a declared kind over `Type` are rejected as
`T Type` is. A kind that failed to resolve was reported already and passes.
The rejected type becomes the bare `T`, so no later check reports the mark
again. The checker reports a `^T` in a body as it reports a forbidden use of a
veiled value, whether or not a call instantiates the body.

A kind may also require an exact type of an alias, as `alias Source.Item =
Int;` does, and a `^T.Item` in a declaration is then checked as `^Int` is.

In an instance, a concrete type stands where the body writes `T` or an
associated alias `T.Item`. When that type is a value type, the `^` over it
marks nothing and the type is the plain value (`Type_decls.roaming`); when it
is a reference type, the `^` marks its owner. An instance of an accepted
declaration therefore never fails the check. `Type_kinds.check_marker` holds
each `&` written at the same places to a parameter of a kind within `#Type`.

**A header's `^` or `&` argument** (`generics.md` §3.10, §8.5). A type
argument may write `^` or `&` on a reference type. A closed `^X` argument is
kept as the owner form, bare `X`, inside the type (`Ty.owner_args`, applied
by `Type_decls.apply` and `Ty.subst`), so `ListRef[^Enemy]` and the
`ListRef[Enemy]` the checker builds are one type, printed with its `^`
(`Ty.to_string`, through `Ty.reference_type`, which pass 3 installs from its
table once every type is defined), and `ArrayRef[^X, n]` is
`ArrayRef[X, n]`; a `^` over a parameter stays until an instance fills it.
So the type a later phase reads holds no trace of a written `^X`: every check of a
mark runs where the type is written, on the arguments as written
(`Type_decls.check_marks`, whose messages spell the type that way), and
once. The mark is checked once every type is defined, against the storage the
argument reaches (`Type_decls.reaches`, `report_marks`): a `ListRef`'s
element takes no bare reference type, a field takes no `^` type, and a
parameter its type writes `&` on takes no `&` type. The walk follows the
fields of every header the argument is passed on through, and an alias's
target, and the report names that path from the type written down to the
storage. In a verb, a type parameter that may be a reference type is a bare
owner at a `ListRef` element. A list of owners is written `ListRef[^X]`
throughout the fixtures, and `ListRef(^X)` builds an empty one.

**Where `^` is written, beyond what the spec shows.**
- A function type's `^T` result over a type parameter is filled by a value
  type's result written bare: `ArrayRef.fill`'s lambda is `[^T|I]`, and an
  `Int(n Int)` lambda fills it with `T` = `Int`.

**The position in `fill` and `map`.** The lambda of `ArrayRef.fill`, and of a
`map` that takes positions, takes the position as `I`, read
off the lambda: `@primitives$I64` or a type with an implicit constructor
from it (spec generics.md §8.4, §8.8). The checker resolves the call without the
intrinsic's last parameter, `index`, and supplies it as a lambda that
returns its `@primitives$I64` parameter converted to `I` (`Supplied.position_index`),
as it supplies a worker's `test` (`Supplied.worker_test`); both are built by
`Supplied.conversion_lambda`.

**Introductions in a function type.** A function type's return or parameter
slot may introduce a type parameter, `[^T Either|Int]` (spec generics.md §3.2).
The grammar takes one only in a parameter's or field's own type
(`field_type`) and in a function type's parameter slots (`verb_type_param`);
the return slot's introduction is `Ret_type.Introduced`. Both are found with
the signature's other introductions (`Introductions.ret`,
`Introductions.param_type`), and belong to the verb, so a lambda that writes one is
refused as any lambda introduction is.

**`main`** is not required, since a library built on its own is also a root,
and a plugin package declares none (`packages.md` §8.1). When the root
declares one, it takes no parameters, and it may return any
type, whose value is discarded (`packages.md` §6.2).

**Exports** (`packages.md` §8, `Tst.Check.Exports`). Pass 1 files an
exported lambda as a constant that records its C symbol, and pass 2
resolves each export line's package by its key, as it resolves an
import's, refusing a line outside the root, one naming the file's own
package, and a package named twice. A line naming an instance of a
parameterized package, `export clap[synth$Synth];`, creates the instance
as an import does (sem-D15) and exports its lambdas. Pass 5 checks an exported lambda's signature (no abort
type, no subject, parameters and a result C passes and takes, a C
identifier for a lambda name), checks its body with root-package rights, and
refuses a name resolving to one in any package but the root. A root that
declares `main` carries no export lines unless it is a test package, named
`test`. The program lists the exports the build gives C symbols, each C
name once ([`ffi.md`](ffi.md) ffi-F20).
