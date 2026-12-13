# Remediation plan for the 7 December 2026 audit

This plan orders the work on the findings of
[`2026-12-07-report.md`](2026-12-07-report.md), the uniformity audit of
`main` at `f71a0dc`. Each step below is one pull request, opened against
`main` by its own session. A step starts only after the previous step's pull
request has merged, so every step builds on the code the previous step left.

## Status

The remediation is complete. All 17 steps merged between 7 and 13 December
2026. Step 15 was too large for one review, so it landed as two sequential
pull requests, one for the front end and one for the back end. Every other
step landed as one pull request. F20 and F26 remain open, because the
maintainer deferred them (decision 1 below).

| Step | Pull request |
|---|---|
| 1 | [#461](https://github.com/zane-lang/compiler/pull/461) |
| 2 | [#462](https://github.com/zane-lang/compiler/pull/462) |
| 3 | [#463](https://github.com/zane-lang/compiler/pull/463) |
| 4 | [#466](https://github.com/zane-lang/compiler/pull/466) |
| 5 | [#467](https://github.com/zane-lang/compiler/pull/467) |
| 6 | [#468](https://github.com/zane-lang/compiler/pull/468) |
| 7 | [#469](https://github.com/zane-lang/compiler/pull/469) |
| 8 | [#470](https://github.com/zane-lang/compiler/pull/470) |
| 9 | [#471](https://github.com/zane-lang/compiler/pull/471) |
| 10 | [#472](https://github.com/zane-lang/compiler/pull/472) |
| 11 | [#473](https://github.com/zane-lang/compiler/pull/473) |
| 12 | [#474](https://github.com/zane-lang/compiler/pull/474) |
| 13 | [#475](https://github.com/zane-lang/compiler/pull/475) |
| 14 | [#476](https://github.com/zane-lang/compiler/pull/476) |
| 15 | [#478](https://github.com/zane-lang/compiler/pull/478) and [#479](https://github.com/zane-lang/compiler/pull/479) |
| 16 | [#480](https://github.com/zane-lang/compiler/pull/480) |
| 17 | [#481](https://github.com/zane-lang/compiler/pull/481) |

Issue [#477](https://github.com/zane-lang/compiler/issues/477) tracks a
follow-up to step 14's fix for float rounding on Windows: printing floats
with Ryū instead of the printf and strtod candidate loop. That work is
outside this plan.

## Decisions

1. **Out of scope for now: F20 and F26.** The maintainer deferred the
   checker↔lowering contract (F20) and generating the four trees and their
   renderers from one schema (F26). No step below addresses them.
2. **In full: F06, F22 and F23.** The flow analyses get a binding table and
   one shared walk with per-analysis hooks (F06). Compile-time evaluation is
   derived from one machine model and gated by differential tests against the
   C runtime (F22). Loops, scopes and lists become first-class CGT nodes, and
   every back-end pass reads those nodes instead of recognizing tree shapes
   (F23).
3. **No spec change from Part 5, probe 10.** The audit's authors asked whether a
   function-typed member should count for the growing-argument rule
   (generics.md §2.4). It need not. A follow-up probe on the `v0.59` release
   built and ran a program with
   `type Bad<T Type> = struct { tag T; next Unit[Bad<@primitives$Array<T, 2>>]; }`:
   a function-typed field holds only a function pointer, so `Bad<I64>` has one
   finite layout and never requires `Bad<Array<I64, 2>>`. A generic verb that
   recurses through the field one level deeper each time is stopped by the
   instance limit in `lib/tst/check/instances.ml` ("instantiated more than 64
   times along one chain of instantiations"), as any verb recursing at a
   growing argument is. The compiler and the spec agree.
4. **Process (F27).** A structural change lands as its own pull request with
   no change in behaviour where it can, and the golden files verify it. A
   mechanical fixture migration lands apart from the logic it follows, so that
   automated reviewers can review the logic.

## Order of work

| Step | Findings | Change | Size |
|---|---|---|---|
| 1 | F10 | `Env.quietly`: one speculative fork of the environment, with the per-check fields grouped in one sub-record, and a test that every per-check field is reset | small |
| 2 | F03, F14, F01 | The three confirmed defects: `Ty.equal` split into `Ty.same` and `Ty.agrees`; the storage check returns the type later checks see; `check_function_types` recurses into abort types and literal concepts | small |
| 3 | F24 | The headers of `Tst.Entries`, `Tst.Intrinsics` and `Tst.Traverse` made true, by migrating the passes that go around each module or listing them as exceptions with reasons, and a `just` check per claim | medium |
| 4 | F01, F04 | `Ty.children` with `exists`, `fold`, `map` and `iter`; every walk over `Ty.t` ported to it with its omissions stated; no wildcard arms on matches over `Ty.t` and `Ty.concept`; one predicate module over the CGT's layout type, with `holds_address` decided | large |
| 5 | F02, F05 | One `Types` module: the members a value of a type holds, with one bounded traversal, and the classification of a type, computed once and read by both semantics and lowering | large |
| 6 | F08, F09 | One call view: each argument with its parameter and instantiated parameter type, recorded by the checker; `Decl.Checked` keeps the signature's parameters; one call-site value and one resolution for every call form | large |
| 7 | F07 | A `Bodies` module that alone decides which declarations have a body, with a tag test over `Decl.node` | medium |
| 8 | F16, F17, F18 | Intrinsic behaviour kept on each intrinsic's row, accessors over `Intrinsics.types`, one exhaustive runtime-facts table that generates `Runtime.fn`'s lists, and one effect vocabulary | large |
| 9 | F13, F14, F15 | One scope value and one `declare` for every declaration kind; one storage routine at all seven sites; `Introductions` answers every question asked of its result; parity tests for both rules | large |
| 10 | F19 | One capture plan for a concept-typed argument's literal, used by `lower_calls` and `lower_spawn`, and one classification of a concept argument | medium |
| 11 | F06, F11, F12, and the subscript representation | A binding table built once per program, then one shared walk for the flow analyses with per-analysis hooks; the deferred block as a typed variant; pass 5's recursion passed as a value; one representation of a subscript's body, the place it names, for a declared subscript and a generic one's instance | large |
| 12 | F10 (long run) | Each checker pass receives a record of exactly the environment fields it reads, so a pass's read set, stated today in prose in `docs/design/semantics.md` §3, is a type | large |
| 13 | F23 | Loops, scopes and lists as first-class CGT nodes, read by every back-end pass | large |
| 14 | F22 | Compile-time evaluation derived from one machine model, `Cgt.Machine`, and one effect vocabulary in `Cgt.Runtime.facts`, with differential tests of each foldable runtime function's C body against its OCaml body and of each CGT node's compile-time value against the native build's | large |
| 15 | F21 | No wildcard arm on a match over `Tst.Expr.t`, `Tst.Stat.t`, `Tst.Ty.t`, `Cgt.Expr.t`, `Cgt.Stat.t` or `Cgt.Ty.t` that decides behaviour, unless a comment states why its default is conservative; the `traversals.ml` tags extended to the back-end matches; a checked-in manifest, generated from the code map, of every item that matches on these constructors | large |
| 16 | F25 | One message module for repeated diagnostic templates, provenance as a value, and one helper for spec citations | medium |
| 17 | F28, F29, F30 | Decision labels qualified by document with a generated index; one `Switches` module for the `ZANE_*` variables; `.mli` files for the shared model modules and a `Fresh` counter in the pass state | medium |

Step 2 comes early because it fixes confirmed defects. Steps 4 and 5 settle
the type facts that steps 6 to 11 read. Step 11 comes after step 6, because
the shared walk pairs arguments through the call view. Step 12 follows step
11, so that it types the read sets of the passes as the shared walk leaves
them. Steps 13 and 14 change the back end only, and step 14 follows step 13
so that the machine model covers the new CGT nodes. Step 15 follows both, so
that it removes the wildcards from the back end as those steps left it.

## How each step works

A small or medium step is a focused pull request: a related-sites sweep
first, then the change, with tests and docs in the same commit. A large step
starts the same way: the sweep and a full reading of every site it finds
come before any plan is written. Only then does the session write its plan,
and it implements the step layer by layer from that plan.
