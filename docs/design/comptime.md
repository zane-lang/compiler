# `comptime`: calls evaluated at compile time on request

> **Status: built.** This page describes how the compiler implements a call
> marked `comptime`
> ([`effects.md`](https://github.com/zane-lang/spec/blob/7f5d48f/spec/effects.md)
> §5.6, [`syntax.md`](https://github.com/zane-lang/spec/blob/88cc67f/spec/syntax.md)
> §4.10). Each decision is numbered (**ct-K1**…). Where the compiler accepts less
> than the spec, [`spec-divergences.md`](../spec-divergences.md) §16 and §17
> record the difference.

Stage 5 ([`optimization.md`](optimization.md)) evaluates every expression
it can at compile time, within budgets, and only in an optimized build: an implicit
fold is optional, so it may give up. A call marked `comptime` is not
optional. Every build evaluates it, unoptimized and tiered builds included,
runs it to completion, and fails the build when it cannot. The marked call
may also read capability-backed state through capabilities that stand for
the build machine's, which no implicit fold may do.

```zane
notes String = comptime readNotes(files, "notes.txt");
```

---

## 1. What is checked

**ct-K1. The checker decides what the tree shows.** `Calls.comptime` types the
marked call as an ordinary call and `Comptime_check`
(`lib/tst/check/comptime_check.ml`) holds it to these rules, except the
rule on locals, which the analysis `Comptime_locals` checks once the whole
body is typed (ct-K2):

| Rule | Spec |
|---|---|
| The marked call is a function call, a `:` method call, a constructor call, or a call through a function value; never a `!` call, and never a call to a verb that declares a `@concepts$Block[T]` parameter | §5.6, syntax.md §4.10 |
| Its result type is a value type (`Type_decls.is_value`), so no reference, capability or handle crosses into the program | §5.6 |
| Each local it names has a value that the statements before it fix from literals, constants, capability parameters and other marked calls (ct-K2) | §5.3, §5.6 |
| No call in its arguments, other than another marked call, is given a value that reaches a capability, through fields or elements at any depth, since such a call could read capability-backed state outside a marked call; a lambda in the arguments is held to the same rule unless it is given to the marked call itself, in which it runs | §5.6, conservatively |
| Nothing in it, handlers included, leaves the verb it is in: no `abort`, and no `return` but a match arm's | §5.6: "the whole expression is one constant" |

A marked call is an expression (`Tst.Nodes.Expr.Comptime`). Written as a
statement, it is the same expression with its value dropped: it is still
evaluated, so a call that cannot be is still an error. The grammar takes
`comptime` before a whole call, as it takes `spawn`, so a trailing block
argument, and with it a verb that takes a block, cannot follow it; a block
written inside the parentheses is refused by the checker.

**ct-K2. A local is computed again from the statements before the call.**
The spec lets an argument depend on a literal, a constant, the result of
another marked call, or a computation §5.3 permits to be evaluated at
compile time, a local of the verb bound to one of those among them. Every
build evaluates the marked call, and an unoptimized build runs no fold
to track a local's value, so the compiler computes each local the call
names itself, from the verb's own code.
`Comptime_locals` (`lib/tst/analyses/comptime_locals.ml`) finds, for
each marked call, the statements before it that compute those locals. It
follows the path from the body to the call, and walks backward from the call
through the statements before it in each block on the path, taking every
statement that writes a local the call depends on: its declaration, an
assignment, a `!` call on it. A statement is taken whole, so each local it
names joins those the call depends on. A declaration, or an assignment to the
whole local (`x = e;`), sets the local whatever it held before, so the
analysis takes no statement for the local before that one, unless `e` or
another statement taken before the assignment names the local. An
assignment does not do so for a local whose type is not a value type, which stays
refused. When the
local's declaration is not taken, the assignment declares the local in the
lifted function. Lowering runs the
statements taken in the function the call is lifted into (ct-K3), and the
run computes each local's value as the program would. C that keeps state
of its own behind a foreign verb that declares no capability is the
exception: the run starts that state from its first value, the hazard
spec `ffi.md` §5.5 names and the `hazard` fixture holds for a fold
([`optimization.md`](optimization.md)).

```zane
total Int(0);
loop(Int(4)) {
    (i);
    total = total + i;
}
twice Int = comptime double(total);   // the loop runs at compile time too: 20
```

A block around the call that can run more than once may assign the whole
local before the call, since the call then sees that value on every run:

```zane
x Int(0);
loop(Int(3)) {
    x = Int(5);
    y Int = comptime double(x);   // 10 on every run
    x = x + y;
}
```

A local is refused when the statements taken do not fix its value at the
call:

| Local | Why it is refused |
|---|---|
| A parameter, or a local computed from one | The verb's caller passes its value |
| A binder of a `match` arm, a handler or a block around the call | Its value is known only when the verb runs |
| A local whose type is not a value type | Other storage can change it through a reference |
| A local that a block around the call writes, when the block can run more than once (`Repeats`) and does not set the whole local before the call | Each run of the call could see another value; a write that fixes the value in parts or in branches is refused too (divergence §17) |
| A local written by the statement that holds the call, outside the blocks on the path, other than by the statement's own assignment or `!` call | The callee decides where that write falls relative to the call |

A local declared in a block on the path is declared again on each run of
that block, so a loop's body may hold a marked call that names a local the
body declares. A block that runs at most once, such as `if`'s, may write
a local declared outside it before the call; the write is taken with the
other statements. A write after the call changes nothing the call sees.

A statement taken is held to the rules the marked call's arguments are: no
call in it, other than a marked call, is given a value that reaches a
capability, and nothing in it returns from or aborts the verb. Nor may it,
outside a block of its own, call an exiting verb or a constructor that
omits an entry whose default exits, since the exit would end no block in
the lifted function. Whether a statement taken writes
capability-backed state is judged with the marked call's own writes (ct-K7).

A capability parameter of an entry point is fixed, since it names the
capability's one instance: the lifted function names that instance
itself, and a `!` call on it, which writes state outside the program, is
not taken. A local bound inside the
marked expression is its own: a lambda's parameter, a handler's binder, a
match arm's binder, and a local a block in it declares. A lambda's body is
a body of its own, since a lambda names no local of the code around it.

---

## 2. Lowering

**ct-K3. A marked call is lifted into a lambda of no parameters.**
`Lower_comptime` (`lib/cgt/lower_comptime.ml`) makes, for each marked
expression, a TST lambda whose body returns it, handler included, and
lowers the marked expression as a call of that lambda. Lowering lifts the
lambda as it lifts any (low-L14): a function of its own, named among the
lambdas of the verb it is written in (`Program.name_lambdas`), so each
instance of a generic verb lifts its own. A marked call in a field's
default is named after its constructor's instance and the field's slot
(`…$defaultN$lambdaM`), and lowered where a call leaves the field out. The
lifted body first runs the statements `Comptime_locals` took for the call
(ct-K2), the program's `comptime` table (`Tst.Nodes.Program`) holding them by
marked expression, so it needs nothing from the verb: a local it names is
declared again there, a capability parameter as the same instance. The verb
still runs those statements itself, for its own use of the locals. The lambda is never given a C entry, since C never calls
it, and a verb holding a marked call is not written out where it is called
(low-L11), so each marked expression is lifted once.

Each lifted function is listed in the program's `comptime`
(`Cgt.Nodes.Program`), with the span of the marked call. At its site the
call is an ordinary call through a function value, `Call_value` of
`Function` with no arguments, so every rule lowering applies to a call's
result, where it arrives and which arena holds it, applies to it unchanged.

---

## 3. Evaluation

**ct-K4. Every build evaluates marked calls, between lowering and stage 5.**
`Optimize.comptime` (`lib/optimize/comptime.ml`) runs in the driver right
after lowering, in an unoptimized build, an optimized build, a library's
object and both tiers of a tiered build. It runs each lifted function with
stage 5's evaluator (`Eval`), in the order lowering reached them, then
writes the value each gave, as code (opt-O7), in place of every call of it, and
drops the lifted functions. Codegen never sees one: a `comptime` list that
reaches it is a compiler bug. A build that holds a marked call makes the
program's C before evaluating it, as an optimized build does for stage 5,
so a marked call can run C whose body is in the build (ffi-F16).

**ct-K5. A marked call's run takes no budget.** A run marked explicit
(`Eval.explicit`) runs to completion: it takes nothing from the step
budget of one fold or the total of all folds, no call depth ends it, in
Zane or in C (`C_eval.hooks.bounded`), no cap bounds what it outputs or
the size of the value it gives, and stage 5,
which runs afterwards with budgets of its own, starts with them full.
A marked call that does not terminate is a build that does not terminate,
as §5.6 says. The one limit left is the compiler's own stack: calls nested
deeper than it holds are a compile-time error.

**ct-K6. What a run may read.** Inside a marked call, a capability stands for
its counterpart where the build runs. The runtime functions a run reads
this way are those whose row of `Cgt.Runtime.facts` has a `reads` field
(`Reads_arguments`, `Reads_clock`, `Reads_files`); every other function
whose class is input stops the run:

| Read | At compile time |
|---|---|
| `arguments` | The arguments the build was started with: each `--build-argument ARGUMENT` given to `zanec`, in order, which `zane` passes on (zane's [`docs/design/cli.md`](https://github.com/zane-lang/zane/blob/main/docs/design/cli.md)). When a marked call reads them, `--object OUT` writes an empty `STEM.arguments` beside the object (below) |
| The runtime's `monotonicNanoseconds` | The build machine's monotonic clock, which `lib/optimize/clock_stubs.c` reads as `zane_monotonic_ns` reads the program's; tier 1 of a tiered build replays tier 0's readings instead ([`tiers.md`](tiers.md) tier-T12) |
| A method without `mut` on a foreign capability, on an outside handle, or on a context that holds either in a field | Its C, run by the C evaluator against the build's own C memory, where the capability's C global holds its first value, as each run's C memory starts (ffi-F16) |
| An approximate `@math$` function | The build machine's C math library, through OCaml's, in double precision and rounded once for an `F32` |
| The program's filesystem: `readFile`, `fileKind`, `listDirectory` | The build machine's files, from the directory `zanec` was started in, through OCaml's `Unix` library (`Eval.file_read`, `file_kind`, `dir_list`), which makes the system calls `runtime/files.c` makes and maps each failure to the same code; `listDirectory` sorts bytewise, as the program does |

Like a clock reading, what a run read from a file is what the build read:
no marker records the read, so `zane` reuses a cached object even after a
file its build read has changed. Unlike a clock reading, a file read is not
replayed by tier 1 of a tiered build ([`tiers.md`](tiers.md) tier-T12): tier 1
reads the file again, so a file that changes between the two tiers' builds
makes them fold different values, and the runtime refuses the tier-1
library, which leaves the program on tier 0. Writing a file stays refused
(ct-K7).

An object built from code whose marked calls read the arguments depends on
them, while any other object is the same whatever arguments the build was
given. So `--object OUT` marks a dependent object: when any marked call of the
build read `arguments`, `zanec` writes an empty file
`STEM.arguments` beside the object, `STEM` being the object's path without
its extension, and when none did, it removes such a file an earlier build left
there ([`separate-compilation.md`](separate-compilation.md) sep-C3). The marker
records the read, not the values: `zane` keys its cache of a marked object
on the arguments it passed, and of an unmarked object on nothing else.
Only an entry point receives the runtime (spec `effects.md` §6.6), so a
library's build, given `--no-root`, writes the marker only when a marked
call in one of its exported lambdas reads them.
`Eval.explicit`'s `read_arguments` records the read, and `Comptime.run`
returns it beside the program.

A package constant the run reads is made in the run, as the program makes
one the first time it is read (low-L16), whether or not stage 5 could fold it.
A worker pool and a worker's timer (opt-O3) are not run: a marked call that
reaches one is a compile-time error (divergence §16), and running them is
not planned.

**ct-K7. A write is found from the code, before the run.** A marked
expression, its arguments and handler included, writes no
capability-backed state, judged from the bodies of the verbs it can reach
(§5.6). `Comptime_writes` (`lib/optimize/comptime_writes.ml`) searches the
functions the lifted function can reach (ct-K3), before `Comptime.run`
evaluates it, for a print, a change to the runtime's threads, a write of
the program's files (each the `writes` field of the runtime function's row
of `Cgt.Runtime.facts`), or a call of a `mut` method that writes a foreign capability's or an outside
handle's state (`Cgt.Nodes.Foreign.writes`). A
function is reached when reachable code calls it, spawns it, or takes its
value, since a call through a function value calls a function whose value
reachable code took. A package constant's maker is reached by the call that
reads the constant. Lowering keeps the body of every function the build
reaches, a dependency's included (`import_bodies`), so the search sees every
Zane function; a call into C is judged by its glue's flags, as the spec
judges a foreign verb by its signature (§5.5). A write found is a compile-time error at the marked call, naming the
function that holds it, and the call is not run. So a write on a branch the
run never takes is refused, and whether a write is refused never depends on
the build's arguments.

Ending or overwriting an outside handle also writes (spec `ffi.md` §5.2),
through its free or set thunk, which no call in the tree shows. Only a `mut`
method on a foreign capability or on an outside handle makes one (§5.3), so a marked
expression that can end one already reaches such a call.

`Comptime_writes` reads the lowered tree, where each generic verb's
instances are their own functions, so it judges the instance the marked
call reaches. The run still raises `Eval.Writes` at a write it makes, though
`Comptime_writes` has already refused every such call: that check guards
against a gap in the search, and adds no rule. The run finds the write the
way the search does, from the `writes` field of the runtime function's row,
and describes it with `Comptime_writes.describe`, so both checks read one
list of what writes.

**ct-K8. A remembered call is remembered only when it read nothing.** A run
reuses calls stage 5's memo table holds (opt-O6), and records a call in it
only when the call made no read of capability-backed state and made no
package constant: another call with the same arguments gives the same
value only then. A remembered call that output anything is a write, and an
error, inside a marked call.

**ct-K9. A run that cannot finish names its call.** An index out of range, a
call into C whose body is not in the build, a function value with no body:
each is reported at the marked call, with what the run
reached, and every marked call of the build is tried, so one build reports
them all. A value that holds an address is refused too, which a value type
(ct-K1) never does.

---

## 4. How it is tested

- `tests/codegen/fixtures/comptimeCalls` holds a result of each kind (a
  scalar, a struct, a variant's case, a string, a list), package constants
  made by marked calls, one reading another, a marked call in another's
  arguments, a method call on a constant, calls through function values,
  both handler forms, the build's arguments, and a loop of several times
  the steps one implicit fold may take, a handled `match` in the
  arguments, a field's default, and a lambda that reads given to the
  marked call, and locals the marked calls name: bound to a literal,
  assigned again before and after the call, computed by a loop, filled by
  `!` calls, bound or assigned inside a branch, bound inside a loop's body,
  and bound to another marked call's value. Its `.cgt` golden is the
  unoptimized tree, which shows every value built in and no lifted function
  left, and its `.out` golden holds every build of it to one output.
- `tests/codegen/fixtures/reject/comptimeRefused` holds calls the compiler
  refuses, each reported: a print, an index out of range, a handler that
  prints, a print on a branch the run never takes, an argument that
  prints, a function value that prints, and a local that a call that
  prints computes.
  `tests/ffi/fixtures/reject/comptimeWrites` holds a call that can call a
  `mut` method on a foreign capability, on a branch the run never takes.
- `tests/ffi/fixtures/comptimeC` runs a pure C function, C whose calls nest
  deeper than an implicit fold's limit, and a read through a foreign
  capability at compile time in an unoptimized build.
- `tests/semantics/fixtures/typing/reject/bad/comptime.zn` holds each rule of
  ct-K1, and each local ct-K2 refuses.

---

## 5. Open questions

- **Callees left behind.** A function only a lifted function called stays
  in the program after the lifted function is dropped. An optimized build
  leaves it to LLVM; an unoptimized build emits it.
