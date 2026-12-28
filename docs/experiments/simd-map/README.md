# SIMD map

How much faster an O(n²) gravity loop gets when `map` runs a pure lambda on
several array elements at once with SIMD, and whether the compiler can
practically do it. Run from `main` at aafe4f1, in a cloud container with four
cores of an Intel Xeon that has AVX-512 (`lscpu`: model 167), with the pixi
environment's LLVM 21.1.8.

The program is gravity over 2000 stars: each star is pulled by the origin
and by all 2000 stars, one `sqrt` and one division per pull, and the pulls
are added in array order. Every variant prints a checksum over the bits of
the final positions, and all checksums must match.

**Outcome.** The experiment has ended, and its code stays on the branch
`experiment/simd-map`, behind switches.

- Gravity runs about 2x as fast, on arrays and lists, with `map` or with the
  unchanged loop. `swing` gains 1.65x on the default target and 3.2x on AVX2.
- Few existing programs have such loops: spectral norm is the only LangArena
  workload widened (1.07x), and bounds checks are not the cause (step 8).
- SIMD belongs in ordinary verbs: one `map` and one `each`, no lane count and
  no separate SIMD form. The compiler decides, and a report shows what it did
  (step 9).
- Before any of it moves to `main`, "What remains" lists the open points. The
  largest is the reliance on LLVM's experimental outer-loop vectorizer.

## Step 1: the ceiling, without the compiler

**Design.** `ceiling/gravity.c` holds the step once, and `-DW=n` sets the lane
count. Three forms place the lanes:

- *elements*: `n` stars at once, the inner loop scalar in shape. This is what
  a SIMD `map` would emit.
- *inner loop, ordered adds, by hand*: `n` pulls on one star at once, whose
  results are then added one by one in order.
- *inner loop, ordered adds, by LLVM*: the scalar source, with LLVM started
  with `-force-ordered-reductions=true`. LLVM's loop vectorizer then makes
  the second form itself.

No variant uses a fast-math flag or a fused multiply-add
(`-ffp-contract=off`).

**Default target.** `zanec` builds for the processor `x86-64`
(`Build.cpu`), which has SSE2 and so two doubles per register. No flag
selects another processor.

**Results.** `python3 ceiling/measure.py CLANG`, 15 rounds in random order,
median (`results/ceiling.txt` has the quartiles, which are within 1% of the
medians, and the AVX-512 rows):

| target | scalar | elements, 2 lanes | elements, 4 lanes | elements, 8 lanes | inner loop, by LLVM |
| --- | ---: | ---: | ---: | ---: | ---: |
| x86-64 (default) | 10.85 ms | 5.51 ms, 1.97x | 5.45 ms, 1.99x | | 5.66 ms, **1.92x** |
| x86-64-v3 (AVX2) | 10.82 ms | 5.50 ms, 1.97x | 5.24 ms, 2.07x | 5.25 ms, 2.07x | 5.42 ms, **2.00x** |
| x86-64-v4 (AVX-512) | 10.81 ms | 5.46 ms, 1.99x | 5.25 ms, 2.07x | 5.43 ms, 2.00x | 8.31 ms, 1.31x |

All checksums match.

**Reading.**

1. The ceiling is 2x, and the default SSE2 target already reaches it.
   Wider registers add at most 5% on this processor. The likely cause is
   its divider, which takes about twice as long for four doubles as for
   two. A processor with a full-width divider should gain more from AVX2;
   no such machine was measured.
2. **LLVM gets 1.92x from the unchanged scalar loop, with bit-identical
   results, once it is allowed ordered reductions.** That is within 3% of
   the hand-written element lanes. For this benchmark the gain needs no
   `map` and no change to the language. LLVM computes the pulls two at a
   time and keeps the additions in order.

The ceiling is above the 1.3x limit set for stopping, so the experiment goes
on, with the LLVM option as the variant `map` has to beat.

## Switches

All are read by `zanec` at build time and off by default.

| switch | effect |
| --- | --- |
| `ZANE_SIMD_MAP=1` | runs several elements of a `map` or `each` at once |
| `ZANE_SIMD_LOOPS=1` | does the same for any other loop the compiler proves independent (step 6) |
| `ZANE_ORDERED_REDUCTIONS=1` | passes LLVM `-force-ordered-reductions=true` |
| `ZANE_LEND_HELD=1` | removes a copy `each` made of its state (step 2) |
| `ZANE_TARGET_CPU=x86-64-v3` | builds for another processor |
| `ZANE_SIMD_REPORT=1` | lists the loops of the program and whether each runs several passes at once (step 9) |

`programs/` holds the Zane programs. `STD=... programs/build.sh NAME OUT`
builds one against a checkout of `zane-lang/std` v0.29, whose `core` gets
`core/lanes.zn` added. With `ZANE_VERBOSE=1` a build reports each independent
loop it widened, and why it left the others scalar.

## Step 2: plain `map` and `each`

**Design.** `core/lanes.zn` declares both verbs with the agreed signatures,
which type-check as sketched.

- **`each` can be ordinary `core` code**: a loop that calls the lambda on
  each element.
- **`map` needs an intrinsic.** A `core` verb cannot make an `Array[R, n]`
  whose values it only has once it runs: `Array.fill` calls a lambda that
  receives the position alone and captures nothing. The prototype adds
  `@primitives$Array.blank(n, R)`, an array whose elements hold nothing yet.
  A real version should not expose such an array, and would be one `map`
  intrinsic built as `fill` is.
- Both verbs loop with a second new intrinsic,
  `@controlflow$independent(count, block)`. It is `@controlflow$repeat` with a
  mark that the passes are independent, which only widening reads.

Independence follows from rules the checker already enforces: a lambda
captures nothing, the state is read-only, and a call whose `mut` subject
overlaps another argument is an error. `stars!each(stars, ...)` is rejected
under memory.md §2.9.1.

**Results.** Gravity, ms per step: hand-written loop 10.83, `map` and `each`
10.85. They cost nothing, after one fix. At first the program took 12.2 ms,
because `each` copied its whole 32 KB state once per element: lowering a `!`
call on an indexed element copies every argument into a slot first.
`ZANE_LEND_HELD=1` leaves a large argument in place when no argument of the
call writes anything. This copy is not specific to `each`.

`stars = stars:map(...)` also zeroes and copies whole arrays. That is nothing
next to gravity, but in the `pull` kernel below it decides the result.

## Step 3: widening

**LLVM's outer-loop vectorizer does it, with help.** LLVM 21 has an
experimental one (`-enable-vplan-native-path`). On the `map` loop as Zane
emits it, it answers "loop control flow is not understood by vectorizer". The
cause is that Zane's counters start at 1 and LLVM accepts only 0:
`ceiling/map-loop.ll` is refused and `ceiling/map-loop-from-0.ll` is
vectorized. Hints on the loop alone are not enough.

**Design.** The widening works on LLVM IR (`lib/codegen/widen.ml`
and `widen_stubs.cpp`). The pass pipeline is cut just before LLVM's
loop vectorizer, when `Star`, `Vec` and `Float` are already plain numbers in
registers, so no code has to widen a struct. At the cut, for each marked loop
that holds another loop, the pass:

1. inlines what the lambda calls, when all of it can be inlined;
2. leaves the loop scalar if it holds a call, a loop that is not counted or
   can end early, or a store to a place that all elements share;
3. shifts the counters to start at 0 and asks LLVM to vectorize the loop;
4. runs the vectorizer, then turns each gather that reads one address for all
   lanes back into one load.

LLVM picks the lane count and makes the scalar loop for leftover elements.

**What did not work at first.**

- LLVM widened the calls that declare alias scopes, producing invalid IR and a
  crash. The pass removes them and the alias facts that depend on them.
- Without point 4, gravity took 6.06 ms instead of 5.50.
- LLVM did not inline a helper with several callers, and fully unrolled short
  arrays before the cut. Either silently prevented widening.

**Checks.** `check_edges.sh` builds `programs/edges` plain and widened for
SSE2, AVX2 and AVX-512, with 13 elements so that every width has leftovers.
All outputs are identical. Four of its loops are widened (three with SSE2
since the cost rule of step 6), two of them with a
cheap `if` inside, which LLVM had made a select. Left scalar are an inner loop
whose length differs per element, one that can end early, and a lambda that
makes strings.

## Step 4: measurements

`measure.py run` and `measure.py build`, medians of 11 and 5 rounds; the full
tables are `results/run.txt` and `results/build.txt`. Microseconds per step
over 2000 stars. Within a kernel every variant printed the same checksum.

| kernel | target | plain loop | loop, ordered reductions | plain `map`/`each` | SIMD `map`/`each` |
| --- | --- | ---: | ---: | ---: | ---: |
| gravity | x86-64 | 10830 | 5934, 1.83x | 10850 | 5502, **1.97x** |
| gravity | AVX2 | 10880 | 5438, 1.99x | 10900 | 5271, **2.06x** |
| swing: 100 dependent steps per star | x86-64 | 475 | 475, 1.00x | 474 | 289, **1.64x** |
| swing | AVX2 | 475 | 475, 1.00x | 474 | 149, **3.19x** |
| pull: one pull per star, `each` | x86-64 | 5.42 | 5.41 | 5.43 | 5.42, 1.00x |
| pull | AVX2 | 2.65 | 2.64 | 2.65 | 2.65, 2.05x |
| drift: `pos += vel * step`, `each` | x86-64 | 1.12 | 1.12 | 1.12 | 1.12, 1.00x |
| drift | AVX2 | 1.84 | 1.84 | 1.84 | 1.84, 0.61x |

The factors compare with the plain loop at x86-64. AVX-512 is within 2% of
AVX2 everywhere.

**Build time.** Gravity as a loop 1.49 s, with ordered reductions 1.51 s, as a
plain `map` 1.53 s, as a SIMD `map` 1.50 s: no difference beyond the noise.

**Reading.**

1. SIMD `map` reaches the ceiling of step 1 on gravity.
2. On gravity it is only 8% faster than the unchanged loop with ordered
   reductions (4% with AVX2), which is one LLVM option.
3. Its own case is `swing`, where each element runs a chain of dependent
   steps. Nothing in the inner loop can run side by side, so only lanes
   across elements help, and AVX2 nearly doubles the gain.
4. A lambda without an inner loop gains nothing from `map`: LLVM already
   treats the plain loop the same way. The pass leaves these loops to LLVM.
5. LLVM's choice can lose: with AVX2 it makes `drift` 1.6 times *slower* than
   the default build, with or without `map`.

Not verified: other processors, ARM and tiered builds. With the switches
off, the `tests/codegen`, `tests/semantics` and `tests/unit` suites pass.

## The direction agreed on

SIMD belongs in ordinary verbs, as an optimization behind them. `map` and
`each` are normal verbs of `Array` and `List` that run their callback on one
element after the other. No verb takes a lane count, and no `Lanes` type
exists. The compiler may run several passes at once of any loop whose passes
are independent. For `map` and `each` that follows from the signature. For a
plain `loop` or `in` the compiler has to prove it. Steps 5 to 7 build on this.

## Step 5: ordered reductions as a default

**Design.** `defaults/build.py` built all 47 `tests/perf` programs
(optimized, and their tier-1 library) and all 18 langbench programs, each
without and with `ZANE_ORDERED_REDUCTIONS=1`, and compared the machine code.
`defaults/time.py` timed the programs whose code changed, alternating the two
builds. Both scripts hold the paths of the session that ran them. Compiler:
`main` at aafe4f1 with the switch added, `std` v0.29, target x86-64 (SSE2).

**Results.** The code of 3 of the 112 builds changed. Medians, one Intel Xeon:

| program | off | on | off / on |
| --- | --- | --- | --- |
| galaxy (300 frames, not in either suite) | 3503 ms | 2093 ms | 1.67x |
| langbench nbody 5000000 | 201.6 ms | 207.2 ms | 0.97x |
| langbench spectralnorm 1000 | 45.3 ms | 71.8 ms | 0.63x |
| tests/perf stress | 171.4 ms | 174.3 ms | 0.98x |

All outputs are the same. The fastest runs of nbody and stress differ by less
than 1%, so their medians may be noise. The spectralnorm loss repeated in two
sets of runs.

**Why spectralnorm loses.** Its loop multiplies 64-bit integers and converts
them to floats. SSE2 has an instruction for neither on two values at once, so
LLVM builds the multiplications from `pmuludq`, shifts and additions (48
`pmuludq` in the program, against 0 without the option) and converts one value
at a time. LLVM's cost estimate still picks the vector loop. This reading
comes from the machine code; no experiment isolated it.

**LangArena.** A later session built the Zane port, which has 50 workloads,
with `langarena.sh`. Three of them compile to different code. Medians, in seconds:

| workload | runs | default | ordered reductions | |
| --- | ---: | ---: | ---: | ---: |
| CLBG::Spectralnorm | 9 | 0.929 | 0.910 | 1.02x |
| CLBG::Nbody | 9 | 0.813 | 0.811 | 1.00x |
| Matmul::Single | 4 | 3.897 | 3.981 | 0.98x |

Its spectral norm does not show the loss that langbench's does. Why the two
differ was not looked into.

**Conclusion.** The option should not be a default for every loop. A version
that leaves out loops with 64-bit integer multiplications or conversions
to floats would keep gravity's gain and leave spectralnorm's code as it is. It
has not been built.

## Step 6: plain loops

**Design.** With `ZANE_SIMD_LOOPS=1` the widening pass also looks at each loop
that holds another loop and has no mark. It widens the loop when both hold:

- *Independent* (`independent`): no pass reaches a byte that another pass
  writes. The pass compares every write with every other access. The two are
  apart when they are in different objects, when each pass keeps to its own
  stretch of the object, as `a[2 * i]` and `a[2 * i - 1]` do, or when they
  reach different members, as a write of `stars[i].vel` and a read of
  `stars[j].pos` do.
- *Worthwhile* (`worthwhile`): an inner loop carries a float from turn to turn,
  which keeps LLVM from vectorizing that loop itself, and reads the same
  elements on every outer pass.

**Results.** The unchanged loops reach what `map` reaches:

| kernel | target | plain loop | proved loop | SIMD `map` |
| --- | --- | ---: | ---: | ---: |
| gravity | x86-64 | 10820 | 5454, 1.98x | 5485, 1.97x |
| gravity | AVX2 | 10860 | 5237, 2.07x | 5255, 2.06x |
| swing | x86-64 | 473 | 286, 1.65x | 288, 1.65x |
| swing | AVX2 | 474 | 150, 3.15x | 149, 3.19x |

The switch costs no measurable build time (1.45 s with and without it).

**Checks.** `check_edges.sh` also builds `programs/passes`, which holds loops
that are independent and loops that are not, on arrays and lists. The output
is the same with the switch on and off for SSE2, AVX2 and AVX-512. With the
comparison of accesses switched off by hand, an early version with arrays of
24 elements printed three wrong lines, so the program does catch a wrong proof.

**A cost rule.** At first the switch made langbench's `spectralnorm` slower on
the default target: the parent session measured 43.66 ms against 65.98 ms, and
a separate build here 43.34 ms against 53.36 ms. Its inner loop multiplies
64-bit integers that differ between lanes. SSE2 has no such instruction for
two values, so LLVM builds each multiplication from several. The pass now
leaves a loop scalar, a `map` included, when LLVM's cost table gives one
multiplication of a full register a higher cost than its lanes one by one
(`multiplies`): 7 against 4 with SSE2, 6 against 8 with AVX2. Medians of 41 runs
of `spectralnorm 1000`, with the rule:

| target | default | `ZANE_SIMD_LOOPS=1` | |
| --- | ---: | ---: | ---: |
| x86-64 | 43.32 ms | 43.37 ms | 1.00x |
| AVX2 | 72.12 ms | 56.28 ms | 1.28x |
| AVX-512 | 42.16 ms | 32.52 ms | 1.30x |

Conversions of integers to floats do not stop a loop. LangArena's spectral
norm (step 7) converts such an integer but multiplies floats, and it gains.
In the 14 other langbench programs whose code the switch changed before the
rule, the parent session measured 0.99x to 1.013x, which is no difference.

**What stops a loop.**

- *Memoized calls.* The compiler stores the results of pure functions of a
  few numbers ([`memoization.md`](../../design/memoization.md)). A table lookup in the loop
  body keeps the loop scalar. `check_edges.sh` builds `programs/passes` with
  `--no-memoize` for this reason.
- *Bounds checks.* A list whose length is not known to cover the loop's count
  keeps its check in the loop, which can then end early.

## Step 7: lists

**Design.** `core/lanes.zn` now has `map` and `each` on `List`. They need no
new intrinsic: `map` pushes each result, and codegen already makes the room
before a loop that pushes once per pass. With either SIMD switch on:

- the list's length is written once after such a loop, not at each push;
- a call in an independent loop is known to change neither the lists the loop
  reads nor the one it pushes to;
- two lists are known to have separate elements, since each owns its block
  (memory.md §3.6). `shifted` in `programs/passes` tests this rule only
  without bounds checks (step 8): there the pass refuses the loop, and with
  the rule broken by hand the program prints a wrong line;
- a widened loop takes one of the two copies codegen makes of an inner loop.

**Results.** Gravity on a `List`, microseconds per step:

| target | plain loop | ordered reductions | proved loop | plain `map` | SIMD `map` |
| --- | ---: | ---: | ---: | ---: | ---: |
| x86-64 | 10830 | 5640, 1.92x | 5500, 1.97x | 10870 | 5486, 1.97x |
| AVX2 | 10980 | 5380, 2.01x | 5249, 2.06x | 10820 | 5250, 2.06x |

**LangArena**, with `ZANE_SIMD_LOOPS=1`: all 50 checksums hold. Two loops are
widened, both in `CLBG::Spectralnorm`, which goes from 0.929 s to 0.866 s
(1.07x, 9 runs, each within 0.3% of its median). Of the other loops that hold
a loop, outside the runtime, 108 hold one without a fixed count and 72 one
that can end early. Bounds checks cause some of the latter, `matmul` probably
among them; how many was not counted.

## Step 8: bounds checks

**Question.** Many loops are left scalar because a bounds check can end them.
A check that holds for every pass can be made once before the loop. Before
building that, this step measures the most it could give.

**Design.** `ceiling/unchecked.patch` is a throwaway change, not part of the
branch's compiler: with `ZANE_ORACLE=1` it deletes every bounds check just
before the widening pass. A program built this way is unsafe. In LangArena it
leaves 3 of 92 calls that report an index out of range. It lets `shifted` get
past its check, so it does what it should. All 18 langbench programs,
46 of the 47 `tests/perf` programs (`automaton` needs its library built apart
and was left out) and LangArena were built with it, for x86-64.

**Results.** Without any bounds checks, **no further loop is widened** in any
of these programs. Of the loops that hold a loop, the
runtime's own left out, 354 stay scalar:

| loops | why they stay scalar |
| ---: | --- |
| 252 | a loop of the nest has several exits, so it can still end early |
| 26 | a loop of the nest has no count known before it starts |
| 47 | LLVM knows every count, but `counter_of` does not accept the loop |
| 29 | another reason, such as a value carried from pass to pass |

A more tolerant `counter_of` would not help either. Of the 47, only two are
independent and carry a float, both the sum over pairs in `nbody`, which adds
to one total on every outer pass.

Deleting the checks makes LangArena 4% faster over its 50 workloads (38.7 s
against 37.2 s, one run each). Single workloads range from 1.56x
(`Brainfuck::Array`) to 0.79x (`Maze::AStar`), but one run each does not
separate them from noise. This gain has nothing to do with SIMD, and safe
code could reach only a part of it.

**Conclusion.** Moving bounds checks out of loops for the sake of SIMD is not
worth building. What these programs lack is the shape itself: independent
passes, each with a chain of float steps over the same elements. Programs like
gravity have it.

## Step 9: a report of the loops

A loop that stays scalar gives the same output, so a program's author cannot
notice that a small change lost the gain. With `ZANE_SIMD_REPORT=1` an
optimized build lists the program's loops on standard error:

```
main.zn:13: `loop`: inside the SIMD loop at line 27
main.zn:27: `map`: SIMD
main.zn:56: `loop`: SIMD, 2 passes at once
main.zn:87: `map`: scalar: it, or a loop in it, can end early, as a bounds check or a `return` makes it
```

**What it covers.**

- Every call of a `core` verb that takes a block or a function and loops over
  it: `loop`, `in`, `map`, `each`, `Array.fill`. Loops inside `core` that run no
  code of the program, such as the one in `join`, are left out.
- Loops widened by this experiment, and loops LLVM's own vectorizer takes,
  which happens without any switch. "Passes at once" is given for the second
  kind only.
- "Within a pass, some operations run together" where LLVM's SLP vectorizer
  joins operations of one pass. The loop itself is still scalar.
- One reason for each scalar loop. LLVM often gives several, and the report
  picks one by a fixed order, so removing that obstacle may uncover another.
  A few of LLVM's rarer messages appear in its own words.
- A line is given once for a loop that the compiler copied. It reads `SIMD` when
  any of the copies is.

**How it works.** Lowering records the position of the call that entered `core`
(`lib/cgt/sites.ml`), and codegen writes it into the loop's `llvm.loop` node.
`map` and `each` are functions that several calls share, so each call into
`core` also gets a debug location, which LLVM's inliner extends in every copy
it makes. The report follows it back to the call, and the locations are removed
before code is generated. A listener collects the verdicts
LLVM's vectorizers give as optimization remarks
(`lib/codegen/simd_sites_stubs.cpp`), and `lib/codegen/simd_report.ml` prints
them.

**Checks.** `check_report.sh` compares the reports of `programs/edges` and
`programs/passes` with `results/report-*.txt`. It also checks that a program
built with the report holds the same machine code as one built without, which
holds for LangArena too. In LangArena, with `ZANE_SIMD_LOOPS=1`, the report has
one loop widened by this experiment, in spectral norm, as step 6 found.

## State of the prototype

With the switches off, all 47 `tests/perf` programs compile to the same
machine code as before steps 6 and 7, and 46 of them (`automaton` was left out)
to the same code as before step 9, and the `tests/codegen`,
`tests/semantics` and `tests/unit` suites pass.

## What remains

- Ordered reductions for chosen loops only (step 5).
- A fuller cost estimate for step 6: the rule covers integer multiplications
  alone.
- The default build on AVX2 for langbench's `spectralnorm`, which is slower
  than on SSE2 (72 ms against 43 ms) without any switch.
- Widening an inner loop that reads elements next to each other on
  neighbouring passes, as a matrix product does. `worthwhile` leaves it.
- The cost of memoizing a function that a widened loop would run faster.
- The state copy that `ZANE_LEND_HELD` removes, as an ordinary fix.
- The report for a tiered build, which was not tried.
- Relying on an experimental LLVM path. It crashed once here, and every LLVM
  upgrade would need `check_edges.sh` run again.
- LLVM 21's own choice on AVX2 for `drift`, which is slower than SSE2.

SIMD itself should need no spec change: a loop that can stop partway stays
scalar, so a program cannot observe that passes ran together. What is left to
settle:

1. `map` with a state and `each` as library verbs of `Array` and `List`, and
   the intrinsic an `Array` `map` needs.
2. May the state hold references or capabilities, and does read-only then
   exclude every effect through them?
3. Does the report of step 9 become an option of `zanec`, or a hint in the
   editor?
4. Can a build choose its processor? The default loses half the gain on
   `swing`.
