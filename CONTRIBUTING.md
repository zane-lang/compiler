# Contributing

How changes to the compiler are written, and which tests and documents change with them.
[`docs/README.md`](docs/README.md) lists the design document for each part of the compiler;
the [`justfile`](justfile) has the recipes that build and test it.

## Writing code

### Prefer modules with narrow edges

Split code into modules that each own one job and expose only what their
callers need. A change then stays inside the module it concerns: its blast
radius is that module and the few places that call it, not every file that
happened to reach into its internals. Modules that are not intertwined can
also be replaced, reordered or reused without untangling them first.

In practice:

- Give each module one responsibility, name the module after that
  responsibility, and keep its interface (`.mli`, or the functions it
  exports) small.
- Pass what a function needs as arguments rather than reaching into another
  module's state. `lib/cgt/`'s `lower_*.ml` modules take the walk they need
  as a parameter for this reason, so they stay outside its recursion.
- When two concerns start to share code, give the shared part a module of
  its own instead of letting one depend on the other's details.
- Keep data and the passes over it apart: a tree is defined once, and each
  pass that reads or rewrites it is its own module.

### Keep abstractions light

Abstractions are welcome when they make code easier to read or change: a
function that names a step, a helper that names a repeated pattern, a type
that keeps two kinds of value from being mixed up, a function that hides a
fiddly detail behind a clear name. A well-named step pays for itself even
when a program calls it once: its caller reads as a sequence of named steps,
and the step can be read, tested and changed on its own.

Indirection costs the reader; names do not. A reader following one
piece of behaviour should find it by reading down through named steps, not
by jumping through layers that each forward to the next.

- Name a step whenever it makes its caller easier to read, even if nothing
  else calls it.
- Generalise a step, by parameterising it over what varies, once the
  pattern is actually repeated, not in anticipation.
- Prefer one plain function over a hierarchy of wrappers, functors or
  configuration that each forward to the next.
- An abstraction should be understandable from its name and signature. If
  using it correctly requires reading its implementation, it hides a detail
  its callers need.
- If removing a layer would make the code shorter and just as clear, remove
  it.

### Keep nesting shallow

Aim for three levels of nesting. Four is fine where the code needs it, five
is for the outlier that reads worse split, and six fails CI. A level is an
enclosing `match`, `function`/`fun`, `try`, `if`, `while` or `for`, counted
on the parsed tree rather than on indentation, so reformatting neither hides
depth nor adds it. An anonymous `fun x -> match x with` is one level, and an
`else if` chain is one however long it is. CI warns at every place that
reaches five and fails at every place past it; `just check-nesting` runs the
same check locally, and [`tools/nesting/`](tools/nesting/) has the full
count.

C and Python are held to the same limit, counted per function by
[lizard](https://github.com/terryyin/lizard): `if`, `for`, `while`, `do`,
`switch`, `try`, `with` and `match` are each a level, an `elif` chain is one,
and a function defined inside another is measured on its own. lizard charges
each C `else if` as its own level, so write a long chain in C as a `switch` or
as early returns. It names the function rather than the line where the depth
is reached. Test fixtures and `docs/experiments/` are not checked.

The fix for deep code is to name its inner steps as functions. A function
bound by `let`, at top level or locally, costs no level of its own, by design:
its body counts from where it is bound, so pulling an inline closure out into
a named `let` flattens the code without moving it far from where it is used.
For a chain of steps that each fail or continue, `let*` over `Result` or
`Option` keeps the chain flat. A warning at five is worth answering the same
way unless the code is a straight line that a named helper would only interrupt.

### Keep files short

CI holds hand-written source files to 2,000 lines, and warns about one past
1,500; [`.github/scripts/file-sizes`](.github/scripts/file-sizes) lists the
file types it checks and what it skips. The warning is a prompt to split a file along a natural seam, not
a rule to meet: a file that holds one cohesive unit and has no such seam stays past
1,500 on purpose. `just check-file-sizes` runs the same check.

### List the constructors in a match over a tree type

A `match` over one of the tree types lists the constructors its arms handle, so
that the OCaml compiler stops at every such `match` when a contributor adds a
constructor, and the contributor writes the new constructor's arm there. The tree types are the typed tree's
`Tst.Nodes.Expr.node`, `Tst.Nodes.Stat.node` and `Tst.Ty.t`, and the code tree's
`Cgt.Nodes.Expr.node`, `Cgt.Nodes.Stat.t` and `Cgt.Nodes.Ty.t`.

A default arm stays only where its answer is safe for any constructor, a new
one included, and then a comment at the arm explains why. The comment starts
with `Default:` and sits on the arm's line or ends on the line above it:

```ocaml
let is_reference = function
  | Ty.Reference _ -> true
  (* Default: only an `&` type is a reference; every other type, a new one
     included, is not. *)
  | _ -> false
```

A default arm is any arm whose pattern has a catch-all (`_`, a variable, an
alias of one, or a record field the pattern leaves out) where another arm of the same `match` tests a constructor of
a tree type: a final `| _ ->`, a named `| other ->`, the `_` column of a pair
match, or `Some _` after `Some (Ty.Error)`. A guarded arm is not a default
arm. Listing the constructors does not always remove a default arm: `Ty.Reference _`
after `Ty.Reference Ty.Error` still covers every other target type, and needs
its comment. Where an analysis would list every expression constructor, a
`Tst.Traverse` helper such as `Traverse.projected` gives the same answer
without the list, which `just check-central-modules` requires of the analyses
in `lib/tst/analyses/`.

[`docs/match-sites.md`](docs/match-sites.md) lists every item that matches on
a tree type, with and without a default arm. `just match-sites` rewrites it
from the code map's typed reading of the source, and `just check-match-sites`,
which CI runs, fails when the file is out of date or when a default arm has no
`Default:` comment. The check reads types, not
text: it sees the type of each pattern, so it finds a default arm however the
match is written, and it ignores matches over other types, which the OCaml
compiler's own warning 4 would also report.

### Match the code around it

Follow the naming, comment density and idiom of the module you are editing.
Comments describe the behaviour of a piece of code and why it is written that way,
in present tense; the history of how it got there belongs in the commit message.

### Word a diagnostic once

A message that more than one module reports has one template, in
`lib/tst/model/messages.ml` (`Tst.Messages`) for a diagnostic of the checker
or lowering, or beside its owner when one module owns the concept, as
`Type_decls.storage` and `Scope.report_duplicate` do; `just
check-central-modules` fails when a module writes out a template that
`Tst.Messages` holds. A diagnostic that cites the spec or a design note does
it through `Diagnostic.Cite`, as in `Cite.spec "types.md" [ "2.3" ] @@
message`, and `just check-citations` fails when a cited section does not
exist. `tests/citations/sections.txt` lists the spec's sections at one
revision, and `just spec-sections REVISION` writes it again when the spec
moves on.

### Cite a design decision by its qualified label

A design note under `docs/design/` numbers its decisions with labels that
carry the note's key, so one label names one decision anywhere in the
repository: `sem-D12` is decision D12 of `semantics.md`, and `lsp-D12` is
decision D12 of `language-server.md`. Cite a decision by that label, in code,
docs and fixtures alike, as in `(docs/design/lowering.md low-L16)` or
`(low-L16)`. A new decision opens with its qualified label, in bold or as a
heading, as `**low-L17.` does in `lowering.md`, and `just decisions` writes
it into `docs/decisions.md`, the index of every decision. `just
check-decisions` fails when a label names no decision, when two decisions
open with one label, when a note is cited
with a label that lacks its key, when a label without its key stands alone in
parentheses, or when the index is out of date. The dated
records under `docs/audit/` and the experiments' directories keep the labels
as they were written.

## What changes with the code

A change carries its tests and its documentation in the same commit or pull
request.

- **Tests.** Behaviour a change adds or fixes has a test that would fail
  without it. `just test` runs the suites.
- **Design documents.** A change to how a stage works updates its document
  in [`docs/design/`](docs/design/), and a new departure from the spec is
  recorded in [`docs/spec-divergences.md`](docs/spec-divergences.md).
- **Optimizations.** Every optimization of the programs the compiler builds
  has an entry in [`docs/optimizations.md`](docs/optimizations.md). A change
  that adds one adds its entry, a change that alters one updates the entry
  (its transformation, the builds that get it, where it lives, its measured
  effect), and a change that removes one deletes the entry. That file's
  opening section has the entry format and a blank entry to copy.
