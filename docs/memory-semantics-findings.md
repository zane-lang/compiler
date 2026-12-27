# Memory semantics: the compiler's behaviour, probed

An exploratory test of the compiler's memory semantics against the spec's
[`memory.md`](https://github.com/zane-lang/spec/blob/d0334a3/spec/memory.md)
and [`lifetimes.md`](https://github.com/zane-lang/spec/blob/d0334a3/spec/lifetimes.md)
(spec commit `d0334a3`), compiler commit `5bc7684`.

Each probe is a small Zane program in
[`tests/memory-probes/`](../tests/memory-probes/), one package per
directory. Every line the spec rejects is marked `ILLEGAL` in a comment,
every case the spec leaves unsettled `QUESTION`, and everything else should
be accepted; programs that check are also built and run, and print `yes` for
each runtime check that holds. `tests/memory-probes/run` reruns them all and
writes what the compiler and the program printed to `NAME.out`, which is
committed, so a behaviour change shows as a diff. `just test-compiler`, and
so CI, gates on them with `tests/memory-probes/run --check`, which leaves
the committed files alone and fails when a probe's output differs from its
`NAME.out`. It also fails on a probe whose build failed or whose optimized
build differs, unless the probe's directory holds an `EXPECTED` file whose
first line names that outcome and whose remaining lines give the reason; the file
only permits the outcome, and the output must still match. The same recipe
runs `tests/memory-probes/reclaim.py --check`, which fails when an allocating
loop's peak RSS grows by more than 1 MiB from 10,000 to 1,000,000 iterations
(or between a case's own two counts),
or when the leaking control grows by less than 16 MiB. It compares each case's
two runs with each other, because peak RSS differs between machines;
`reclaim.out` records one machine's numbers.

To rerun them: `dune build bin/zanec/zanec.exe`, then
`tests/memory-probes/run [NAME...]` for the programs and
`python3 tests/memory-probes/reclaim.py` for the memory measurements, and
`git diff tests/memory-probes` to see what changed.

All seventeen findings are now closed; the **Outcome** section after the
summary describes each fix. The rest of this document records the state at
`5bc7684`.

The headline at `5bc7684`: the compile-time rules the spec stated were
implemented thoroughly — every rejection the probes expected was reported,
if late in finding 11, and no legal program was refused except by findings
6, 10 and 12 — and the runtime behaved as those rules require. But four routes let
an accepted program read or write freed storage (findings 1–4), each a rule
the checker did not have, and in three of them the spec did not state the
rule either. A fifth bug crashed the runtime on deep recursive values (5),
and the compiler itself crashed building any read of a reference stored as
an element (7) and any fixed array of 512 KiB or more (8).

Findings are numbered by severity and classified:

- **Bug** — the compiler's behaviour breaks a spec rule.
- **Gap** — the compiler accepts or rejects a program where the spec is
  silent, ambiguous or self-contradictory; a spec question as much as a
  compiler one.
- **Nit** — behaviour is right, but a diagnostic is misleading.

## Summary

| # | Kind | Probe | Finding |
|---|---|---|---|
| 1 | Bug | `lambdas` | A call through a function value records no resting place, so a reference dangles and a write through it corrupts a live object |
| 2 | Bug | `aliasing`, `blockalias`, `argorder` | A borrowed list element or payload is freed by the same call's `mut` subject, block argument or later argument, and then read |
| 3 | Bug | `binders` | A match binder dangles once its arm overwrites the scrutinee |
| 4 | Bug | `storeorder`, `subjectorder` | `list[i] = <grows list>` and `list[i]!m(<grows list>)` write into the list's freed block |
| 5 | Bug | `deepvalue` | Overwriting a recursive value deeper than about 22,700 levels overflows the C stack and segfaults |
| 6 | Bug | `reflist` | Nothing can be pushed into a `List[&T]` |
| 7 | Bug | `refelems` | Building a read of an `&T` element of an `ArrayRef` or `List` overflows the compiler's stack |
| 8 | Bug | `bigarray` | Building a fixed array of 512 KiB or more segfaults the compiler |
| 9 | Bug | `aliasing` | A value parameter is passed by copy, which `v!setFrom(v)` observes; memory.md §2.9 makes it a borrow |
| 10 | Bug | `blockstore` | A `!` call that stores a read-only reference is refused in a block argument that runs at most once, and reported more than once |
| 11 | Bug | `aliaskind` | Value-downstream is not checked where a value-type generic is written through an alias |
| 12 | Gap | `genref` | `Box(r)` with `r &Port` infers `Box[Port]`; no way to make a `Box[&Port]` |
| 13 | Gap | `modes` | Returning `&T` minted from a package constant is accepted; `lifetimes.md` §1.7 says only an `&T` parameter is a root |
| 14 | Gap | `throughparam` | `lifetimes.md` §1.11's resting place "reachable from another `&T` parameter" cannot be written |
| 15 | Nit | `genref` | An error inside a generic instance names neither the instance nor the call that made it |
| 16 | Nit | `downstream` | The transitive value-downstream error calls `&Engine` "a reference type" |
| 17 | Nit | `elemfield` | A field of a list element is refused as "part of a temporary value" |

## Outcome

Every finding is closed. Where the spec needed a new rule first, it now
has one, at spec commit
[`2a02e33`](https://github.com/zane-lang/spec/tree/2a02e33); the compiler
follows it. The probe outputs in `tests/memory-probes/*.out` are rerun
against the fixed compiler, so the sections below describe what the probes
found at `5bc7684`, and the `.out` files show what they print now.

| # | How it closed |
|---|---|
| 1 | A call through a `mut` function value is taken to keep every argument in its subject (`lifetimes.md` §1.11), so all three `lambdas` cases are rejected |
| 2, 9 | Nothing else in a call writes what the call borrows (`memory.md` §2.9.1): the `mut` subject, a block argument and a later argument are all checked, for value-type borrows too, so `v!setFrom(v)` no longer compiles and the copy question cannot be asked. `if(dirty) { dirty = false; }` is rejected by the same rule; the condition is copied into a local first |
| 3 | While a binder names its payload, the arm writes the scrutinee only through it (`adt.md` §5.1) |
| 4 | A destination, and a `!` call's subject, are located after the value and the arguments (`memory.md` §2.12) |
| 5 | The runtime's copy, overwrite, move and end walk a heap stack instead of the C stack |
| 6 | A `^T` is never filled with an `&` type, so `List[&T]` is ill-formed (`generics.md` §3.6, §8.3); an `ArrayRef` of references stays legal |
| 7 | The `&` element read is built from the element's storage, not its address |
| 8 | An aggregate of 4 KiB or more is copied, read and stored as memory, not as one LLVM value (`design/lowering.md` §9) |
| 10 | A block run at most once is walked once by the read-only analysis, and one run more than once is settled silently before the walk that reports |
| 11 | A type written through a generic alias is kind-checked like one written directly |
| 12 | Inference from `&Port` binds `T` to `Port`, and the mode stays on the parameter; the spec needed no change, and the remaining confusion was the diagnostic, which is 15 |
| 13 | `lifetimes.md` §1.7 names a package constant as a root for a returned `&T`, matching the compiler |
| 14 | `lifetimes.md` §1.1 and §1.11 drop the `&T` parameter as a store root, so parameters stay read-only; the compiler already behaved this way |
| 15 | An error from any analysis inside a generic instance names the instance and the call that required it |
| 16 | An `&` type is called "a reference" in kind errors |
| 17 | A field of a list element or payload is described by that element or payload |

## What holds

Everything below behaved as the spec requires at `5bc7684`, in the unoptimized
and the optimized build alike, and still does.

- **Settled and roaming** (`settled`, `modes`; memory.md §2.1, §2.8,
  §2.9). A settled owner is never a move-source; a roaming one is never a
  reference source; `&` and `^` over a value type are rejected; the subject
  and borrows are neither moved, stored, returned nor minted from; every
  parameter is read-only, so a `^T` parameter is never refilled or `!`-called;
  a spent symbol and a spent field are reported until refilled, and only in
  the declaring block; `&T` returns and aborts are rooted only in `&T`
  parameters (but see 13).
- **Value-downstream** (`downstream`; §2.10). Every reference type, `&`, `List`,
  `ArrayRef` and `Array` of either inside a value type is reported, through
  nested value fields and through a generic value type's instance; a
  recursive value variant is accepted.
- **Settled overwrite in place** (`overwrite`; §2.2, §3.6). A reference to an
  owner, to its field, or to a field of an owner that also holds a boxed
  recursive member observes a field
  overwrite, a whole-owner overwrite, and a moved-in replacement, and still
  does after 100,000 overwrites in a loop.
- **Deep value copies and overlapping overwrites** (`copies`; §2.3). Copies of
  strings, structs of strings and recursive value variants are independent of
  their source; `s = s`, `s = s + s`, `c = c`, `c = c.more`,
  `t = t.node.right`, `f.left = f.right` and `f.right = Tree.node(f)` all read
  the pre-overwrite value.
- **Values in lists** (`valuelists`; §2.3). An element copied out, an
  element copied over another, an element and its field overwritten from
  their own contents, and a list of recursive values grown 2,000 times by
  pushing copies of its own elements.
- **Moves** (`moves`; lifetimes.md §1.2–§1.9). Chains of moves, relays through
  `^T` parameters, a field moved out of a roaming root and refilled, ignored
  `^T` results, owners pushed into a growing list and overwritten there.
- **Escapes** (`escapes`; memory.md §3.5). Values and roaming owners whose
  blocks were made in a draining scope — stored outward from nested blocks,
  overwriting an outer settled owner, returned through 30 recursive scopes,
  aborted with, yielded from a match arm — arrive with their data intact,
  and the runtime finds no block left out at any drain.
- **Reclamation** (`reclaim.py`, `reclaim.out`; memory.md §3.2, lifetimes.md
  §2.1). Twelve allocating loop bodies — settled and element overwrites, string
  copies and concatenation, ignored `^T` results, block-local owners, refilled
  roaming owners, deep copies, rebuilt and copied lists, owners resolved out of a
  handler — keep the same peak RSS (about
  13 MB) at 10,000 and at 1,000,000 iterations, and a struct field's list
  past 1 MiB replaced each time round keeps it at 4 and at 40 iterations. The control, which keeps one
  owner per iteration in a list, grows to 42 MB, so the measurement can see
  growth.
- **The store rule** (`launder`; lifetimes.md §1.1, §1.10, §1.11). Twenty
  routes for storing a reference to an inner-block owner into an outer place
  are all reported: through a local, a call result, a method result, a function value's result, either
  side of `??`, a field, a nested field, a resting place, a resting place
  reached through mutual recursion, `push` of a value carrying one, an
  element overwrite, an element's field, an `ArrayRef` element, a generic
  field and a generic resting place, a moved roaming value, and a nested
  construction. The same stores of an outer owner are accepted.

- **Self-overlapping stores of owners** (`selfstore`; memory.md §2.2, §3.5,
  §2.8.1). `r = r` and `r = relay(r)` on a roaming owner, `r.engine =
  r.engine`, a settled owner overwritten with a value a call built from its
  own contents, a field rebuilt from itself, and an object wired to its own
  part after it settles, which then observes that part's overwrite and the
  whole object's.
- **Reference variants and `ArrayRef`** (`variants`, `payloads`; memory.md
  §2.2, §2.8, §2.8.1). A reference to a `#variant` observes each case change;
  100,000 case changes in a loop; a binder writes its payload in place;
  `ArrayRef` element references observe element and whole-array overwrites,
  including ones made from an inner block whose blocks then drain.
  A payload is never a reference or move source, through a binder or an
  `&T` parameter; an `ArrayRef` element is never moved out, under a settled
  or a roaming root.
- **Spent symbols** (`spent`; lifetimes.md §1.3, §1.6, §1.8). The order of a
  statement's own arguments is respected (read-then-move passes,
  move-then-read is reported); `risky(cup) ?? see(cup)` is reported, since
  passing to `^T` spends whatever happens; moves inside a handler, an arm
  and a `return` written in a block argument are reported as moves from a
  nested block; a field two steps into a roaming root is moved out, read
  spent, refilled, and its roots are partly spent until then.
- **Stores through a reference** (`throughref`; lifetimes.md §1.1). `r.engine
  = …`, `r.engine.power = …` with `r` an `&` local, and `car.peer.power =
  …` are all reported, and the same changes made by a `!` call through the
  reference are accepted.
- **Spawned calls** (`spawnstore`, `watertower`; lifetimes.md §2.2,
  concurrency.md §4.1). A spawned call's result, its resting places and a
  value it returns carrying a reference are checked as a plain call's are.
  A block whose spawned calls still read its owners drains only after
  them: ten spawned readers, each 200,000 reads long, see their own owner
  even though the next pass reuses its slot.
- **One object reached twice by a call** (`aliasing`; memory.md §2.9).
  `keepAndRead(cup, cup)`, a borrow and a take of one owner, is reported. A
  reference-type `mut` subject and a borrow of the same object stay consistent: the
  borrow sees the subject's write. (At `5bc7684`, but see 2 and 9.)
- **Resting places across packages** (`across`; lifetimes.md §1.11). A
  dependency's `wire`, its transitive `relay`, a result naming an argument,
  a result read through an `&` field of an `&T` parameter, and a field
  constructor's result are all checked at the importing package's calls.
- **Package constants and direct initialization** (`constants`; memory.md
  §2.8, §2.11). A reference to a constant is minted and stored; a constant is
  never moved, overwritten or `!`-called, and `^` is refused on one. A
  declaration without a value is rejected, as a parse error.
- **Owners through aborts** (`aborts`; lifetimes.md §1.7). An aborted owner
  resolved out of its handler and moved on, a result moved through `??`,
  ignored abortable results, 100,000 aborted owners in a loop, and an owning
  symbol overwritten from a handler.
- **Oversized blocks** (`oversized`; memory.md §3.1, §3.6). A 3.2 MB list
  returned out of its scope, a 2 MiB string copied out of an inner block, a
  list of 100,000 strings, and a big list overwritten 20 times.
- **Boxes past 1 MiB** (`bigbox`; memory.md §3.6). Added after the findings
  were closed. A 1.06 MiB struct as a recursive variant's payload, five
  floors deep: built, copied, moved out of an inner block, overwritten in
  place ten times, and built again beside a list grown past 1 MiB. Each
  payload takes whole chunks of its own, within reach of a 32-bit box;
  in a list's span, which may lie anywhere, the box could not name it and
  the program crashed.
- **References to growing lists** (`listref`; memory.md §3.6, §4.2). Added
  after the findings were closed. A reference to a settled list, and one to
  a list in a field of a settled owner, read and push through 300,000
  elements of growth past 1 MiB, and the second still names the field after
  the whole owner is overwritten.

Consequences of the spec worth knowing, all correctly implemented:

- A roaming recursive structure cannot be grown in a loop: a loop body is a
  nested block, and a roaming owner moves only in its own (lifetimes.md
  §1.3). It is built by recursion instead (`escapes`, `grow`).
- After a `mut` method stores an `&T` parameter into `this`, `this` reaches a
  read-only reference, so no further `!` call on `this` is allowed in that
  body (effects.md §4.4). (At `5bc7684` the check over-reached in a block
  argument; see 10.)
- A `#struct` whose `&` field names its own type can never get a first
  instance: there is no null reference and every symbol is directly
  initialized (memory.md §2.11, lifetimes.md §2.4) (`throughref`, `Loop`).
- A value copied from a place it then overwrites, `acc = Count.more(acc)`,
  is a deep copy each time (memory.md §2.3), so growing a recursive value in
  a loop costs time quadratic in its depth.
- The runtime caps no number of scopes nested at once. A recursion that
  fills the machine stack stops with "recursion too deep", and one whose
  frames fill the context's range with "scopes nested too deep", which
  names the manifest field that sets the range's size (memory.md §3.1,
  docs/design/lowering.md §9). Either ends cleanly, with status 1.

## Cross-check: two other suites

An independent audit on branch
[`test/memory-semantics-audit`](https://github.com/zane-lang/compiler/tree/test/memory-semantics-audit)
(commit `ffac90b`, same compiler and spec baselines) tests the same model by
another method: 56 standalone programs under `tests/memory/examples/`, run by
`python3 -m unittest tests.memory.memory_test`. Each of the 31 rejected programs
isolates one illegal line and must fail checking with a semantic error, not
a parse error; each of the 25 accepted programs must check, then build and print
`ok` in both builds. Their ground covers this doc's — string, struct and
recursive-value copies and self-overlapping assignments, variant case
changes, settled overwrites and repointed references, moves, partial moves,
refills and relays, escapes through returns, aborts, matches and spawns,
spawn writeback — and every rejection the audit expected is reported.

Rerun at this doc's compiler commit, 23 of the 25 accepted programs pass.
The other two are findings here: `arrayref_stored_references` is 7, which the
audit found first, and `list_stored_references` is 6. The audit's open
question whether `refs!push(&a)` behaves differently from `refs!push(a)` is
settled: it is refused the same way (6).

The audit also drives the C runtime directly (`tests/memory/runtime.c`,
`unittest tests.memory.memory_test.Runtime`), built with `-O2` and again
with address and undefined-behaviour sanitizers. All nine cases pass in both:
68 allocation size and alignment combinations; recursive copies 0 to 64
levels deep; nested list escapes; boxed overwrites keeping their address; 16
seeds of 2,000 random operations against a model; and four that must stop
the program — a scope drained out of order, a dynamic block outliving its
owner, and a list and an array indexed out of range.

A later revision of the same audit, at the same compiler commit and not yet
pushed, grows it to 100 programs (40 refused, 60 run unoptimized, optimized
and with the runtime under address and undefined-behaviour sanitizers) and
75 direct runtime checks. It adds bounds checks at `-1`, `0`, `2` and
`INT64_MAX` on all three subscriptable types, a list past the 1 MiB chunk,
and 1,000-element `ArrayRef.fill` drops, all of which hold. Its three
findings are 8, which it found first, 6 and 1; for 1 it reads the dangling
reference after a new owner reuses the slot, the same way `lambdas` does.
Its runtime probe adds two notes no program reaches: an alignment past 64
is given 64, which no emitted code requests, and `zane_text_join` and
`zane_text_equal` (`runtime/block.c`) hand `memcpy` and `memcmp` a null
pointer with a zero length, which C leaves undefined, when a handle is
zero-initialized — `String("")` borrows a literal instead, so only the C
probe builds one.

A third, separate probe of the analyses one rule at a time, with the spec
sentence beside each case, found 10, 11, 14, 15 and 17 here, and agrees
with everything under *What holds*. Its finding that a move in a `match`
arm or a handler counts as a move from a nested block is not one: adt.md
§5.1 makes `=> expr` shorthand for `{ return expr }`, and error-handling.md
§3.1 calls a handler a block, so lifetimes.md §1.3's "exact lexical block"
already settles it.

## Findings

### 1. A function value launders a reference into a dangling one (bug)

Probe `lambdas`. `design/semantics.md` §10 lists "resting places for a
function value" as not done, and §9 says "a call through a function value
keeps nothing". The consequence is a hole in the store rule that a running
program falls through. A lambda that stores its `&T` parameter into its
subject,

```zane
wire Unit(this Plug, port &Port) mut {
	this.port = port;
	return Unit();
}
inner({
	near Port(Int(2));
	plug!wire(near);          // accepted; lifetimes.md §1.11 makes it ILLEGAL
});
```

leaves `plug.port` naming `near`'s slot after `near`'s block has drained.
The probe then declares `victim Port(Int(100))` in a fresh block, which lands
in the same slot, writes `plug.port!set(Int(999))`, and reads `victim.n`: it
is no longer 100. The same happens when the lambda is passed as a
`[Unit|this Plug, &Port] mut` parameter and called there, and when a lambda
`push`es a `^Plug` carrying a reference to an inner owner into an outer
`List[Plug]`. All three print `NO`, in both builds. The *result* of a call
through a function value is checked (`r = passer(near)` is reported, in
`launder`); only stores into the subject or another parameter escape.

Until function types carry a resting-place summary, a sound stopgap is the
assumption §9's read-only analysis already makes for the very same call:
that a call through a function value which writes its subject stores every
argument there, wherever the parameter's type can hold a reference. The
scope analysis makes the opposite assumption today.

### 2. Another argument of the same call frees what a borrow names (bug)

Probe `aliasing`. A borrow argument may name storage *inside* the call's
own `mut` subject, and the callee can then destroy that storage while the
borrow still lends it. Every read of the borrow afterwards goes to a freed
block, which in the probe has already been reused:

```zane
Int clearThenRead(this Slot, e Engine) mut {
	this = Slot.empty(Unit());    // destroys the payload e names
	churn();                      // reuses its blocks
	return e.power;               // not 42
}
a Int = slot!clearThenRead(slot.full ?? Engine(Int(0), String("none")));
```

Four routes, all accepted and all reading garbage in both builds: a
`#variant` subject changing case while its payload is borrowed; a `List`
subject replaced wholesale while an element is borrowed; a `#struct` subject
replacing its list field while an element of it is borrowed; and a `List`
subject merely growing — its block relocates — while an element is borrowed
(that one needs the list's block not to be last at the frontier, or it
grows in place and the bug hides).

A block argument of the same call does it with no `mut` subject at all
(probe `blockalias`): `readAfter(slot.full ?? …, { slot = Slot.empty(Unit());
})` and `readAfter(list[Int(1)], { list = @primitives$List(Engine); })`,
where `readAfter` runs its block and then reads its borrow, both read freed
blocks. A block captures the caller's frame (control-flow.md §2), so it can
overwrite whatever the borrow points into. The subject is lent the same
way: in `other[Int(1)]!setAfter({ other = @primitives$List(Engine);
victims!push(…); })`, the block frees the element `this` names, a new list
element takes its block, and `setAfter`'s `this.power = Int(7)` then writes
into that unrelated live element.

A later argument of the same call does it too (probe `argorder`):
`readLater(slot.full ?? …, slot!clearAndGive())` and `readLater(list[Int(1)],
list!growAndGive(Int(1000)))` lend the payload or element, then free or move
it before the call begins.

The compiler already rejects the closest relative, a borrow and a take of
one owner in the same call ("a borrow lasts for the whole call"). The
missing rule is the same rule for a `mut` subject, a block argument and a
later argument: a call may not lend, as an argument, a place inside its
`mut` subject, inside storage its block argument writes, or inside storage
another argument's evaluation writes, that could be destroyed or moved — a
list element or a variant payload, or anything reached through one. memory.md §2.9 says a borrow is "non-owning,
non-escaping access to the caller's owner for the duration of the call" but
states no such rule either, so the spec needs it too. (A borrow of a
settled field is safe: a field is overwritten in place, and the borrow
observes the replacement, as the reference-type case in finding 9 shows.)

The rule exists already for spawned calls: lend `list[Int(1)]` to a
`spawn` and then `list!push(…)` in the same block, and the compiler reports
"this writes `list`, which may be part of an owner lent through `list[]` to
a spawned call" (`spec-divergences.md` §8). A synchronous call lends for a
shorter time but to a callee that can write through its subject, so the
same reasoning applies within the call.

### 3. A match binder dangles after its arm overwrites the scrutinee (bug)

Probe `binders`. The compiler makes a binder the payload's place, not a copy
(`design/semantics.md` §9: "A `match` binder is its case's payload"), and
adt.md §5 agrees that it "behaves as that case's payload" and that the
scrutinee "stays in scope". Nothing stops the arm from overwriting the
scrutinee, which destroys the payload under the binder:

```zane
n Int = match (slot) {
	e full {
		slot = Slot.empty(Unit());   // destroys e's payload
		churn();                     // reuses its blocks
		return e.power;              // not 42
	}
	u empty => Int(0);
}
```

For a `#variant` the read returns garbage. For a value `variant` with a
`String` payload, returning the binder copies a string through a freed
handle. The committed probe prints `NO` for it in both builds; an earlier
version of the same probe, differing only in code after it, had the
unoptimized build stop with `zane runtime: out of memory for a dynamic
chunk` (status 134) while the optimized build printed `NO` — the two builds
disagreeing, as undefined behaviour may. A `mut` call on the
scrutinee in the arm, `slot!clear()`, which changes its case, has the same effect.

The fix is the binder's counterpart of 2: while a binder is live, its
scrutinee may not be overwritten, nor be a `mut` subject (a `mut` method
could change its case), in the arm. The spec should state it; adt.md is
silent.

### 4. An element store resolves its destination before its value (bug)

Probe `storeorder`. When the right-hand side of an element store grows the
same list, the store writes to where the element *was*:

```zane
ints[Int(1)] = ints!growAndGive(Int(1000));   // pushes 1,000, returns 4242
// ints[Int(1)] is still 1: 4242 went into the block the list gave back
```

The destination's address is computed first, the right-hand side then
relocates the backing store and returns the old block to its size stack, and
the store lands in that freed block. For `List[Int]` the element keeps its
old value; for `List[Engine]` the same; and with both cases in one program
the first write corrupts the allocator's free stack and the second
segfaults inside `zane_alloc`. (A block allocated after each list keeps
the growth from happening in place, which would hide the bug.)

A `!` call has the same order problem (probe `subjectorder`):
`engines[Int(1)]!setTo(engines!growAndGive(Int(1000)))` takes the subject's
address, then evaluates the argument, which relocates the list, and
`setTo`'s write goes into the freed block; the element keeps its old value.

memory.md §2.3 fixes that the right-hand side is evaluated against the
destination's pre-overwrite state, but not when a place destination is
resolved relative to its value. Either the compiler resolves a subscript
destination or subject after evaluating the right-hand side and the
arguments, or it rejects a `!` call on the list (or on anything owning it)
inside a store into, or a call on, one of its elements; the spec should pick
one.

### 5. A deep recursive value crashes the runtime (bug)

Probe `deepvalue`. A value variant `Count = variant { done Int; more Count; }`
built 30,000 levels deep by recursion, then overwritten, kills the program
with SIGSEGV in both builds. `zane_overwrite` (`runtime/value.c`) writes the
replacement into each boxed member's existing block by calling itself once
per level, and on an 8 MB stack it overflows at about 22,700 levels (the
backtrace is 22,765 `zane_overwrite` frames deep). Built in a loop with
`acc = Count.more(acc)`, it crashes the same way at some point between 20,000
and 50,000 iterations. `zane_copy` (`runtime/block.c`) is recursive in the
same way. memory.md sets no depth limit, and the spec's own recursive
examples (`adt.md` §4) are this shape; the recursion along the last boxed
member can be a loop, which removes the limit for list-like values.

The program's output before the crash is lost too, because stdout is
buffered and the segfault never flushes it.

### 6. Nothing can be pushed into a `List[&T]` (bug)

Probe `reflist`. `memory.md` §2.2 speaks of "an `&T` stored *as an element
value*" and §2.8 reads `current &Weapon = weapons[1]` out of a
`List[&Weapon]`. The compiler accepts the type and its constructor
(`@primitives$List(PortRef)` through `alias PortRef = &Port`; the probe names
the type through an alias, although a call also takes a whole type such as
`&Port` as a positional argument, as the closed entry "A type was passed only
to a constructor" in `spec-divergences.md` records), but rejects every push:

```text
refs!push(r);   // r &Port
Error: no method `push` accepts (@primitives$List[&reflist$Port], &reflist$Port);
the candidate is `@primitives$Unit push(this @primitives$List[T], ^T) mut`
```

Minting at the call (`refs!push(p)` with `p` settled) fails the same way. With
`T = &Port`, `^T` should take an `&Port` — `memory.md` §2.9 defines `^T`
for a reference type and a value type, but not for `T` filled with an `&`, so
the spec needs a sentence too. An explicit `refs!push(&p)` is rejected with the same
error. The `ArrayRef[&Port, 2]` built from `[r, r]` is accepted, so only the
list's `push` is refused; reading an element of either crashes the compiler
(7). As it stands a list of references can be declared but never filled.

### 7. Reading an `&T` element crashes the compiler (bug)

Probe `refelems`. A program that reads an element of an
`ArrayRef[&Port, 2]` checks, and building it, plain or optimized, stops with
`internal compiler error: the stack overflowed` (exit 3):

```zane
row @primitives$ArrayRef[&Port, 2] = @primitives$ArrayRef.refs([p, q]);
x &Port = row[Int(1)];          // legal; the build overflows here
```

Constructing the array and storing into an element (`row[Int(1)] = q`) build
and run; any read, `row[Int(1)]` or `row[Int(1)].n`, crashes. Reading
`refs[Int(1)]` from a `List[&Port]` crashes the same way, which 6 otherwise
hides. The loop is in lowering (`lib/cgt/lower.ml`): `expr` lowers a
subscript through `addr` (line 140), and `addr` lowers any expression whose
type is an `&` back through `expr` (line 407), so for an element whose type
is itself `&T` the two call each other on the same node until the stack runs
out. Nothing is miscompiled, but no program can use a stored reference.

### 8. A fixed array of 512 KiB or more crashes the compiler (bug)

Probe `bigarray`. An `ArrayRef[Int, 65536]` built with `ArrayRef.fill`
checks, and building it, plain or optimized, kills `zanec` with SIGSEGV
(exit 139) and an empty stderr. The boundary is the value's size, not its
length: `ArrayRef[Int, 65535]` (524,280 bytes) builds and runs, and an
array of 32,767 two-`Int` structs builds, while 32,768 of them (524,288
bytes) crash the same way. `--check` and `--ll` succeed; the emitted LLVM moves
the whole array as one aggregate (`load [65536 x i64]`, then `store [65536 x
i64]`), and LLVM's code generator dies on it. Just under the limit it still
costs: the 65,535-element program takes 9 s to build, and 109 s with
`--optimize`, where a probe here takes well under a second. Nothing in the
spec makes the array a single SSA value: moving it by elements or with
`memcpy` removes the limit, and until then the compiler should report a
limit rather than crash.

### 9. A value parameter is a copy, and a call can observe the copy (bug)

Probe `aliasing`. memory.md §2.9: a value-type parameter "has one mode, the
borrow", and "passing a value by borrow is the semantic model rather than an
optimization; where a read-only borrow is indistinguishable from a copy, the
compiler may still pass a small value by copy". A `mut` subject aliasing the
same value makes the two distinguishable:

```zane
Unit setFrom(this V, other V) mut {
	this.x = Int(100);
	this.y = other.x;     // a borrow of v reads 100
	return Unit();
}
v V(Int(1), Int(2));
v!setFrom(v);             // v.y is 1: other was a copy
```

`design/lowering.md` §9 (then "Values by value, for now", now "How a value
crosses a call") passed value types as
LLVM aggregates and argued "a value parameter cannot be written, so nothing
observes the difference"; the subject is the one way it can. The
reference-type form, `car!swapFrom(car)`, passes its borrow by address and
does see the write, so the two kinds of type disagree. Either the compiler
passes a value that a `mut` subject of the same call may reach by address,
or the spec forbids a call to lend one place as both its `mut` subject and
another argument; the compiler already rejects the borrow-and-take form of
the same alias.

### 10. A store of a read-only reference is refused in a block that runs once (bug)

Probe `blockstore`. effects.md §4.4 refuses a `!` call "when its subject
reaches a read-only reference"; the call that makes the subject reach one
is not itself refused, and as a statement the compiler agrees:
`this!storeOnly(port)`, which stores the `&Port` parameter `port` into
`this`, is accepted in a `mut` method. The same call inside
`@controlflow$branch(true, { … })`, or inside a user-written `if(verbose, {
… })` built on it, is refused: "a `!` call writes its subject, and it
reaches a reference taken from `port`". `branch` runs its block at most
once, so that one run sees a subject that reaches nothing read-only. A
`mut` method that wires a capability into its subject only under a
condition is exactly this shape.

The cause is `lib/tst/analyses/read_only.ml`, the `T.Arg.Block` case of
`arg`: a block argument "may run any number of times", so it is walked
until the taints stop growing, and the second walk sees what the first walk
stored. That assumption is stated in `design/semantics.md` §9, but the
compiler handles it correctly elsewhere: `lib/tst/analyses/spawns.ml` computes
which block arguments run more than once (`@controlflow$repeat`'s body, or
a block a verb runs more than once, to a fixed point), and it accepts a
`spawn p!m()` with `p` from outside in a `branch` block while refusing the
same spawn in a `repeat` body. `read_only.ml` does not consult it.

Diagnostics are also emitted on every walk, so a block that needs three
walks reports more than it should. In

```zane
@controlflow$branch(true, {
	this!nudge();
	this!setA(p);
	this!setB(q);     // the one call that is ILLEGAL: `this` reaches `p`
});
```

all three calls are reported, and `setB` twice, with two different
messages. Walking to the fixed point silently and then once more to
report — as the same file already does for whole-program summaries —
removes the duplicates; consulting the runs-more-than-once fact removes the
false positives.

### 11. Value-downstream is not checked through a generic alias (bug)

Probe `aliaskind`. memory.md §2.10 bars a reference type from a value type
transitively, and generics.md §3.6 reports a rejected type "where the type
enters". Written directly, `type ArrOfRef = struct { arr
@primitives$Array[Engine, 2]; }` and a `#struct` field `Gen[Engine]` are
reported at the declaration (`downstream`). Written through an alias —
`alias Array[T Type, n @concepts$Int] = @primitives$Array[T, n]`, or
`alias G[T Type] = Gen[T]` — the same field type, and a parameter of that
type, are accepted. A type using the bad struct as a field is then
reported instead, with a full path, and nothing unsafe follows, since no
value of the type can be made. But the declaration that holds the mistake
is silent, and a library can export a verb no caller can satisfy.

The cause is `apply` in `lib/tst/passes/type_decls.ml`: an intrinsic or
declared type is passed through `check_kinds` once its arguments are
applied, and the alias case instantiates the alias's target without it.

### 12. `Box(r)` infers `Box[Port]` from an `&Port` argument (gap)

Probe `genref`. With `Box[T](item T Type)` and `r &Port`, `Box(r)` infers
`T = Port`, so `a Box[&Port] = Box(r)` is a type mismatch. A constructor call
takes no `[ ]` and a type argument is passed only as a bare name, so there is
no other way to ask for `Box[&Port]`. The instance it does make, `Box[Port]`,
then fails because a bare `T` over a reference type is a borrow. The spec's
idiom for a generic that stores a reference is a dedicated `Pin[T](at &T
Type)` over a `&T` field (generics.md §3.2), and that works; but
generics.md never says whether inference from an `&X` argument binds `T` to
`X` or to `&X`, and `List[&T]` shows the compiler does allow `T` to be an `&`.

### 13. A reference to a package constant may be returned (gap)

Probe `modes`. `&Engine constRef() => garage`, with `garage` a package
constant, is accepted. `lifetimes.md` §1.7 says a returned `&T` must be
rooted in an `&T` parameter and "Nothing else is a root", listing locals,
`^T` parameters and borrows as excluded; a package constant is not mentioned.
The store rule (§1.1) it names as the rule's source would allow it, since a
package constant outlives every caller, and memory.md §2.8 lists a package
constant as a reference source. The compiler follows §1.1; §1.7 should say
so or exclude it.

### 14. A resting place "reachable from another `&T` parameter" cannot be written (gap)

Probe `throughparam`. `lifetimes.md` §1.11 records a resting place "when a
verb stores an `&T` parameter, or a reference a `^T` parameter carries,
into a place reachable from `this`, from another `&T` parameter, or from
the result". effects.md §4.1 makes "every parameter other than `this`"
read-only, along with "everything reached through" it, so both routes to
the middle root are refused before resting places come into it:
`other.leaf = leaf` with `other &Clip` ("`other` is a parameter, and a
parameter is read-only"), and `other!setLeaf(leaf)`. lifetimes.md never
says so: §1.1 lists an `&T` parameter beside `this` as a root whose stores
are "settled at the call site (§1.11)". The compiler follows effects.md,
and its summary (`Rests` in `lib/tst/analyses/scopes.ml`, pairs of
parameter indices) could record the case if it arose; but the clause is
dead, and a reader of lifetimes.md alone would expect such a store to be
legal. Either lifetimes.md drops the `&T` parameter as a store root, or
effects.md §4.1 makes an exception for it; the spec should pick one.

### 15. An error inside a generic instance names nothing that made it (nit)

Probe `genref`. The `Box[Port]` instance from 12 reports

```text
File "genref/main.zn", line 18 ...
18 | Box[T](item T Type) => init{ item; }
Error: `item` is a borrow: ...
```

against the generic's own text, with no mention of `Box[Port]` or of line 26,
whose call made the instance; delete line 26 and the error goes away.
`design/semantics.md` §9 says such an error "is reported inside the
instance, which names the call that required it".

### 16. "`&Engine` is a reference type" (nit)

Probe `downstream`. The transitive form of the value-downstream error reads
"`&downstream$Engine` is a reference type, and it reaches
`downstream$Inner`'s field `e`…". `&Engine` is a reference, not a reference
type (memory.md §2.4); the direct form of the same error words it correctly
("cannot be an `&`").

### 17. "Part of a temporary value" for a field of a list element (nit)

Probe `elemfield`. A list element is roaming, since elements come and go
while the list lives (memory.md §2.8.1), and the checker rejects `a &Bolt =
bolts[Int(0)]` with exactly that reason. One field further, it rejects `b
&Bolt = plates[Int(0)].bolt` as "part of a temporary value", which it is
not: it is storage inside a list that outlives the statement. In
`lib/tst/analyses/states.ml` a list subscript is `Contingent`, and the
field step maps both it and `Fresh` to `Contingent`, so the message can no
longer separate a list element from a temporary.
