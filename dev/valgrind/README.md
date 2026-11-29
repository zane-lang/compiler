# The patched Valgrind

`tests/perf/run` measures the perf programs under a Valgrind that
`dev/bin/patched-valgrind` builds from a release with one patch, to its
branch predictor. This directory holds what that build follows from:

- `release`: the Valgrind release, and the sha256 of its tarball on
  sourceware.org.
- `branch-predictor.patch`: the patch, to `cachegrind/cg_branchpred.c`,
  which both Cachegrind and Callgrind compile.
- `check.c` and `check.py`: the check every build passes before it is used.
- `signing-keys.asc`: the public keys Valgrind's releases are signed with,
  which the weekly tool update checks a new release against.

## Why the predictor is patched

Callgrind's branch simulator counts mispredicted branches, which
`tests/perf/run` weighs at 20 cycles each. Stock Callgrind predicts a
conditional branch from a table of 16,384 two-bit counters, and picks the
counter from the last 7 outcomes and 7 bits of the branch's address, with no
tag. Two branches whose addresses hold the same 7 low bits share counters,
and the set of branches that share changes whenever code before them grows
or shrinks. A
change to code that a program never runs can therefore move its count of
mispredicted branches. In zane-lang/compiler#429, `phrases`'s plain build
counted 28% more mispredicted branches with the same instructions, and the
merge queue stopped it at 1.24% more estimated cycles. The indirect-branch
predictor has the same flaw, with 512 entries picked by 9 address bits.

The patch keys the predictor's state by each branch's full address, in a
hash table:

- a conditional branch has its own 128 two-bit counters, one for each
  pattern of the last 7 outcomes, which predict it as stock Callgrind's
  counters do;
- an indirect branch has its own last target, which predicts its next one.

No two branches share state, so the counts follow only from which branches a
program takes and in which order. Moving code leaves them as they were. The
predictor still misses what no history of 7 outcomes predicts, which is what
the compiler's code can change: a data-dependent branch that becomes a
select stops being mispredicted, and a loop whose exit follows no pattern
keeps its misses.

Apart from the shared counters, the predictor is stock Callgrind's, so a
difference between the two counts comes from sharing alone. A predictor
that also gives each branch a counter without history, and uses a history's
counter only once that one mispredicts, warms up faster, but it mispredicts
twice for every pass of a loop longer than 7: its history counter then
flips between the loop's passes and its exit. `lent`'s plain build doubled
its mispredicted branches under that predictor, so the patch keeps the
predictor with a counter per branch and history.

A real core also shares predictor state between branches, but its tables
are tagged and far larger, so a program the size of a perf program rarely
meets that sharing. The patched predictor leaves it out.

## The build

```sh
dev/bin/patched-valgrind    # prints the path of the patched valgrind
```

The script downloads the tarball, checks its sha256, applies the patch,
builds it with the release's own flags, and installs it under a cache
directory: `$ZANE_VALGRIND_CACHE` when that is set, otherwise
`$XDG_CACHE_HOME/zane-valgrind` when `XDG_CACHE_HOME` is an absolute path,
and otherwise `~/.cache/zane-valgrind`. Each build's
directory is named by its version and a hash of `release`,
`branch-predictor.patch`, `check.c`, `check.py` and the script, so a change
to any of them makes a new build beside the earlier build. A build takes about two
minutes. `tests/perf/run` calls the script, which prints the path at once
when its build is there. A build made inside the pixi environment and one
made outside it count the same in a program's own code. Their totals for the
whole process differ by the few hundred instructions the C library spends
on their different install paths, which each perf row's key names.

CI builds in `.github/actions/patched-valgrind`, which keeps the build in
GitHub's Actions cache under a key that hashes the same files.

## The check

Before the script marks a build done, `check.py` builds `check.c` and runs
it under the build's Callgrind. It holds each function's own counts to the
bounds the patched predictor must meet:

- a branch whose outcome follows from the 7 outcomes before it is
  mispredicted only while its counters warm up: `always`, `alternating`, and
  the two functions `rival_taken` and `rival_skipped`. The rivals have the
  same code on 128-byte boundaries and reach their last branch with the same
  history, so stock Callgrind gives that branch in both one counter, and
  mispredicts it on every call of one of them;
- a branch on a pseudo-random bit is mispredicted about half the time;
- an indirect call to one target is mispredicted once, and one that
  alternates between two targets on every call;
- `check.c` built with 1, 7, 64, 100 and 4093 bytes of padding between its
  functions `low` and `high` counts exactly what it counts with none.

`just check-valgrind` runs the check again on the current build. Stock
Callgrind fails the rivals and the padding, which `check.py` shows when it
is given that Valgrind:

```sh
pixi run just check-valgrind                # the patched build
pixi run dev/valgrind/check.py valgrind     # the pixi environment's stock Valgrind
```

A change to the patch must keep the check passing, or extend it to cover
what it changes.

## A new release

The weekly tool update (`.github/workflows/update-tools.yml`) downloads the
newest release and its detached signature, checks the signature with `gpgv`
against `signing-keys.asc`, writes the release and its sha256 into
`release`, and proposes it in its pull request. A release it cannot fetch or
verify leaves `release` as it was, and the workflow reports it as a warning.
A release signed with a key that is not in `signing-keys.asc` fails the
check, and a maintainer adds that key by hand once its owner is confirmed.
The update's pull request then has its merge group build the release with
the patch and check it: a release whose `cg_branchpred.c` the patch no longer
applies to stops at `patch`, and the patch is updated by hand in that pull
request. A new build changes every perf row's key, so the merge group
compares its counts with the old build's, and the pull request takes the
`perf-accepted` label when they moved.
