# A faster `zane run`

**Question.** `zane run` of a program that links a large C library took about
5 seconds before the program started, although tier 0 is built without
optimization. How much of that time can `zane` and `zanec` save without
changing the code they generate?

**Status.** A prototype on the branch `claude/brave-dirac-sgk07a` of
`zane-lang/compiler` and of `zane-lang/zane`, measured against v0.69 and
`zane` v0.27. `ZANE_FAST_RUN=1` turns it on in both programs. The kept type
answers of step 3 are always on, because they change no output.

## Setup

- The program is `tasks` from `zane-lang/tessera`: 5 packages of its own, `std`
  v0.24, 10 C sources, and a 52 MB static library (wgpu). It ends at once on a
  machine with no display, so a run measures the build alone.
- The machine is a virtual machine with 4 cores of an Intel Xeon at 2.3 GHz.
  Runs vary by up to 20 %.
- [`compare-run`](compare-run) alternates runs of a baseline and of the
  prototype. [`check-changes`](check-changes) checks that `zane run` builds
  again after each kind of change.

## Result

Milliseconds of a whole `zane run` of `tasks`, with warm caches:

| Since the last run | Baseline | Prototype |
|---|---|---|
| Nothing changed | 5143, 5757, 4828 | 20, 23, 19 |
| One Zane source edited | 4940, 4855, 5748, 6117 | 1820, 1819, 2194, 2035 |
| One C source edited | 5257, 5561 | 2829, 3236 |

A "hello world" that uses `std`, with its source edited, went from 352–408 ms to
242–290 ms.

The `--cgt` and `--ll` output of `tasks` is byte-identical between the baseline
compiler and the prototype.

Where the tier-0 build of `tasks` spends its time, in milliseconds, from
breakpoints on each phase's entry:

| Phase | Before | After |
|---|---|---|
| Read and parse the packages | 120 | 123 |
| Read the C code | 830 | 72 |
| Check | 710 | 412 |
| Lower | 630 | 110 |
| C glue | 130 | 112 |
| Memoization plan | 110 | 95 |
| Runtime and LLVM passes | 160 | 167 |
| LLVM code generation | 380 | 377 |
| Link | 170 | 139 |

The baseline also ran the front end a second time, for 1550 ms, before this
build started.

## Step 1: check the program once

**Design.** `zane` picks a dependency's cached object by the places the program
writes back into, and ran `zanec --write-backs` to learn them. That run parses
and checks the whole program, and the build then did so again. With
`--link-after FILE`, a tiered `--build` writes the write-backs to `FILE` once it
has checked the program and goes on lowering. `zane` picks the objects while
the build runs and writes their paths to the compiler's standard input, which
the compiler reads when it links.

**Result.** 4628 ms with the switch off, 3164–4431 ms with it on.

## Step 2: keep what was read of the C

**Design.** `Foreign.Kept` keeps the result of reading a package's C with the
size, modification time and inode of each file it was made from. A later build
that finds every file unchanged takes the result. Before, each build
preprocessed every C source, hashed the 52 MB archive and split it into its
members. The archive's members are now read only when a link needs them.

**Result.** Reading the C went from 830 ms to 72 ms, and a whole run to
2599–3598 ms.

## Step 3: keep the answers to questions about types

**Design.** A profile showed the checker walking the members of the same types
again for each expression, and lowering working out the same layouts again for
each use. `Tst.Types.asked` keeps the answers of four such walks, and `Cgt.State`
keeps each type's layout and whether it owns a block. The table of declared
types no longer changes at that point, so an answer stays right.

**Result.** Checking went from 670 ms to 380 ms and lowering from 615 ms to
100 ms. A whole run took 1738–1791 ms.

## Step 4: link with the machine's own libraries

**Design.** The link command that a toolchain bundles names no directory of this
machine's libraries. For a program with a `system` library, the built-in LLD
failed, `zig cc` linked instead, and each run printed a warning. The prototype
asks `zig cc` for its command for such a program, and keeps that command.

**Result.** The warning is gone. The first build with a new set of objects asks
once, which took about 700 ms.

## Step 5: start an unchanged program at once

**Design.** With `--inputs FILE`, `zanec` lists the files a build read. `zane`
records their sizes and modification times beside the program, with the
entries of each source directory, the project's manifest and lock file, the
compiler's path, the build arguments and the `ZANE_*` variables. The next
`zane run` compares these, and starts the program without running the compiler
when all are the same. It loads the tier-1 library the earlier run left, or
builds it in the background when that run ended too early. `zanec` lists no
files when a `comptime` evaluation called C or read the clock, so such a
program is built on each run.

**Result.** 19–23 ms.

## Limits

- A header added to a directory that is searched before the directory of a
  header already read goes unnoticed by step 2. So does an edit that keeps a
  file's size, modification time and inode.
- Step 5 does not record the system's shared libraries, or the toolchain's
  files other than `zanec`.
- Everything here was measured and checked on Linux only.
- The first build with empty caches was not measured again.

## What remains

- The checker is the largest phase left, at 412 ms. Skipping packages that did
  not change would need results kept per package.
- LLVM generates one module on one core in 377 ms. Splitting the module, or
  keeping the objects of unchanged packages, would shorten that.
- `zane` runs `--root-kind`, `--reached` and `--url-archives` one after another,
  with `git` for each dependency, for about 200 ms. One compiler run could
  answer all three.
- Tier 1 reads and checks the program again beside tier 0.
