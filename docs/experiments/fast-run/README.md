# A faster `zane run`

**Question.** `zane run` of a program that links a large C library took about
5 seconds before the program started, although tier 0 is built without
optimization. How much of that time can `zane` and `zanec` save without
changing the code they generate?

**Status.** Finished, and now how `zane run` and `zane test` build. The switch
`ZANE_FAST_RUN=1` that turned the prototype on no longer exists. This record and
its scripts describe the prototype at commit `a13542f402` of `zane-lang/compiler` and
`5cbf3c9` of `zane-lang/zane`, measured against v0.69 and `zane` v0.27. The
design is in [`tiers.md`](../../design/tiers.md) tier-T13 to tier-T16, in
[`ffi.md`](../../design/ffi.md) ffi-F3 and in [`lowering.md`](../../design/lowering.md)
§7.

What changed when the prototype became the default:

- A header added where it would be read instead of one a build read is noticed,
  and so is an edit that keeps a file's size and modification time.
- A kept value holds a hash of its bytes, and the cache removes old values.
- `zane` asks the compiler whether a package is a program and keeps the answer,
  where the prototype looked for `main` in the text.
- `zane test` also starts an unchanged program at once, and an unchanged program
  shows its build's warnings again.
- A path dependency's manifest is among the files `zane` compares.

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
| Nothing changed | 4752, 4887, 4807 | 17, 18, 17 |
| The program's source edited | 4978, 6035, 5828 | 829, 900, 865 |
| A source of the largest library, `gui`, edited | 4821, 7076, 4736 | 1072, 900, 854 |
| One C source edited | 5981, 5047, 6260 | 980, 1166, 1079 |

After steps 1 to 5 alone, a run with one Zane source edited took 1819–2194 ms,
and one with a C source edited 2829–3236 ms.

The `--cgt` and `--ll` output of `tasks` is byte-identical between the baseline
compiler and the prototype.

Where the tier-0 build of `tasks` spends its time, in milliseconds, from
breakpoints on each phase's entry:

| Phase | Before | After steps 1–5 | After step 10 |
|---|---|---|---|
| Read and parse the packages | 120 | 123 | 45 |
| Read the C code | 830 | 72 | 58 |
| Check | 710 | 412 | 165 |
| Lower | 630 | 110 | 140 |
| C glue | 130 | 112 | 30 |
| Memoization plan and LLVM emission | 110 | 95 | 110 |
| Runtime and LLVM passes | 160 | 167 | 130 |
| LLVM code generation | 380 | 377 | 52 |
| Link | 170 | 139 | 115 |

The breakpoints slow some phases down, so the phases add up to more than a run
without them, about 825 ms.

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

## Step 6: generate code in parts

**Design.** `zane_emit_parts` deals the functions and globals of tier 0's module
into 32 parts by a hash of their symbols, and names each part's object by a hash
of the part's bitcode, the compiler and the target. A part whose object is in the
cache is not compiled. The others are compiled at the same time, each on a thread
of its own. An object's name depends on everything the object was made from, so no
record of dependencies is needed, and a stale object cannot be used. The cache
keeps 2048 parts.

**Result.** The tier-0 build went from a median of 1543 ms to 1155 ms, and to
1403 ms with no part in the cache.

## Step 7: keep parsed files and the C glue

**Design.** `Cache.Values.slot` keeps the parsed tree of each source file with a
hash of its text. `Kept` keeps a package's compiled glue under the text of the
glue, with the files the package's C was read from.

**Result.** Parsing went from 123 ms to 45 ms, and the glue from 112 ms to 30 ms.

## Step 8: run the compiler once before the program starts

**Design.** `zane` ran `--root-kind`, `--reached` and `--url-archives` before the
build, one after another. It now recognizes a program by its `main`, keeps each
package's list of downloaded archives by the text of its `c.coda`, and reads the
packages the build reaches from `FILE.reached`, which `--link-after FILE` writes.
If it does not know a package's archives, it runs the commands as before. `zane`
starts tier 1 once tier 0 is done, so the two do not compete for the processor.

**Result.** The build starts about 20 ms after `zane` does, where it took 247 ms.
Tier 1 is ready later than it would be if it had started beside tier 0.

## Step 9: check beside lowering

**Design.** Seven analyses at the end of the check, and the check of each generic
body where it is declared, only report problems. A tier-0 build runs them in three
forked processes while it lowers the program, and waits for them before it
writes the program or evaluates a `comptime` call. If one of them finds a problem,
the compiler runs them again itself and reports the problems as it does without
the switch.

**Result.** Checking went from about 380 ms to 165 ms of the build's own time.

## Step 10: link without merging strings

**Design.** `ld.lld -O0` does not merge equal strings of different objects.

**Result.** LLD alone went from 86 ms to 65 ms, for an executable 1 % larger.

## Keeping results per package

Steps 6 and 7 keep results by content, for parts of the module and for files. The
next step would be to skip checking and lowering the packages that did not change.
Reading back the checked trees of all 7 packages takes about 10 ms, so storing them
is cheap. What it could save is small, in milliseconds after step 9:

| Work on `tasks` | All packages | Of these, `gui` |
|---|---|---|
| Check the bodies | 55 | 32 |
| Check the instances of generic verbs | 19 | 11 |

An edit to `tasks` itself would save at most these 74 ms, and an edit to `gui` at
most 31 ms, before the cost of replaying what a check does besides building its
tree: it requests instances, records which overload a generic body chose, and
numbers locals with counters that the whole program shares. A mistake in the replay
would build a program from stale code. Lowering, at about 100 ms, has the same
difficulty. The prototype therefore does not skip packages.

## A fault found on the way

Step 2 kept a compiled C source under its text and its path inside the package. Two
packages with the same source text beside different headers shared one module, so
the second program ran with the first one's header. The key now holds the package's
directory. [`check-directories`](check-directories) builds such a pair, and
[`check-refusals`](check-refusals), which found the fault, compares what the
compiler reports for the packages of 241 test rules with the switch off and on.
[`check-parts`](check-parts) compares the output of 140 test programs.

## Limits

- A header added to a directory that is searched before the directory of a
  header already read goes unnoticed by step 2. So does an edit that keeps a
  file's size, modification time and inode.
- Step 5 does not record the system's shared libraries, or the toolchain's
  files other than `zanec`.
- Everything here was measured and checked on Linux only.
- Steps 6 and 9 need Linux: step 6 an ELF target, and step 9 `fork`.
- Step 6 emits the module whole when it holds aliases or C names a plugin offers.
- The first build with empty caches was not compared with the baseline.

## What remains

- Lowering, LLVM emission, the runtime's bitcode with LLVM's passes, and the link
  take about 100 ms each. No phase stands out any more.
- A compiler process that stays alive between runs could keep the checked packages
  in memory, which avoids storing them but not replaying them.
