# Runtime tests

`dune runtest tests/runtime` builds each C fixture against all runtime parts
and compares its output with `golden/`. The build uses Clang, `-O2`, and
warnings as errors.

The compiler emits the walks over a type's blocks for each type
(docs/design/lowering.md §9); `walks.h` writes the same walks by hand for
the types the fixtures hold, in the shape `lib/codegen/walks.ml` emits, so
the fixtures test the runtime's regions, its work and the copies, ends,
moves and overwrites it runs with walks like a program's. The emitted walks
themselves are tested by the programs in `tests/codegen/`, which run with
checked drains.

`abi/probe.c` prints what the runtime's structs measure, each offset and
size by the name `runtime/zane_abi.h` gives it. The unit tests compare its
output with the compiler's `Abi`, which is read from that header, and
`dev/bin/cross-programs` builds it for Windows and macOS, held to the header.

`scopes.h` defines the sizes of each context's range of frames, which a
program's own module defines, and places slots by growing the innermost
scope's frame, since a test has no layout from codegen. `arenas.c` holds the
range to what lowering relies on: it starts at a 1 MiB boundary and is
listed in the chunk map, a scope's frame starts with its record where the
frame around it ended, several MiB of slots become usable as they are
touched, and an address is found in the scope whose frame holds it at any
depth, 100,000 scopes deep among them.

It also makes the system refuse to commit memory in child processes, for
both a main context and a spawned context: through an `mprotect` of the
test's own on Linux and macOS, and on Windows through a job whose commit
limit leaves no room for a step. Each must exit with status 1 and the
commit-failure diagnostic, rather than passing its fault on as a raw
segmentation fault or access violation. This check needs no particular
memory budget or overcommit setting.

`faults.c` stores into a step of the main context's range that is not
usable yet, so the store faults and the runtime's handler makes it usable;
the store must land where it was meant to and nowhere else.
`valgrind_test.py` runs it under `valgrind --tool=none` as well, skipped
where Valgrind is not installed. Valgrind hands a fault handler only the
registers its translated code last wrote back, so on x86-64 the store is
written in assembly in the shape that loses its address there; the runtime
makes the whole range usable up front under Valgrind, so the store never
faults (runtime/region.c, `zane_reserve`). Before it did, LangArena's Maze
tests crashed under Valgrind and its Graph::BFS summed wrong.

`scalar_lists.c` covers issue [#191](https://github.com/zane-lang/compiler/issues/191):
a list whose elements own no blocks, and a box whose payload owns none,
have walks for their own block alone. List backing blocks and scalar box
payloads must still be copied, promoted, and returned, and an overwrite
must preserve a box's address while updating its payload. It also holds
removal to keeping the order or moving the last element in, and the list to
keeping its block once emptied. The `blocks.c`
fixture covers values that own more, including lists of owned strings and
recursively boxed values, and a box's payload past 1 MiB: whole chunks of
its own, listed as its scope's, with no reservation, reused by the next
box of its size and never by a string's block of that size.

`unaligned.c` calls the runtime's functions with strings' and lists' handles
one byte past a word, where a packed struct can hold them
(docs/design/lowering.md low-L5). The fixture and the runtime are built with
traps on accesses less aligned than their C type requires, so a handle read
as if it were aligned ends the test.

`long_lists.c` holds a list to the most elements its handle counts, 2^32 - 1
(memory.md §3.6), built with frame references as programs are by default: a
push grows a list of 2^31 elements to room for 2^32 - 1, and a push or a
request for room past that stops the program. Nothing writes the elements,
so the test takes a few megabytes. Before the last growth was cut to
2^32 - 1, the push onto 2^31 elements stopped.

`growth.c` holds a list's oversized block to growing in place
(docs/design/lowering.md §9): pushed from empty to 32 MiB, the list keeps
the address it took at 1 MiB, every chunk it grew into is listed as its
scope's, and none is once the scope drains. A copy's oversized block has
no reservation, so its first doubling moves it and the next does not. A
list that outgrows its reservation moves into a new one, and every page of
the block it left but the header's is given back at once, as the system
reports it: `/proc/self/pagemap` on Linux, `mincore` on macOS, and
`VirtualQuery` on Windows. On Linux, the system also refuses to fill a part
of that block up to a whole huge page (`MADV_COLLAPSE`), as `khugepaged`
could otherwise do in the background and bring the pages back. On Linux,
the one system that caps a process's addresses (`RLIMIT_AS`), a child process capped below what a reservation needs checks that
the list still grows, by moving, and returns every block; AddressSanitizer
builds skip that child, as they skip `scalar_lists.c`'s budget. A list's
block past 1 MiB that is ended while its scope is open, as an overwrite
ends the list it replaces, is where the next list there grows past 1 MiB:
of a 2 MiB and a 4 MiB block returned, a list growing to 2 MiB takes the
2 MiB block, and a block whose reservation holds fewer addresses than a new
one would is passed over. A scope that drains three such lists leaves its context
keeping all three, the next three grow into them, and of three lists of
32 MiB the context keeps only the list it was given back last, under
`ZANE_WARM_SPAN_BYTES`. Of three unbounded pools drained, the context
keeps `ZANE_WARM_POOLS`, counted outside that budget, and a list growing
past 1 MiB leaves a kept pool's reservation to the next pool. A second capped child holds a drained list's
reservation and only 2 MiB more addresses, and still makes a 5 MiB copy,
since the kept reservation goes back to the system first.

`numbers.c` holds `zane_parse_i64` and `zane_parse_f64` to the cases
`tests/unit/` holds the compile-time evaluator's reads to, so a number reads
the same whether the program or the compiler reads it. It holds
`zane_parse_f64`'s quick path to `strtod` on 200,000 generated decimals on
both sides of its limits, checks `zane_parse_f64_at` on ranges of a text,
and checks that
`zane_arguments` copies each argument into a string of its own and that the
list returns every block when its scope drains.

`cycles.c` holds package constants that wait for each other across
contexts to stopping with "package constants read each other while they
are made" and status 1 instead of hanging: two contexts that each make
their own constant and then read the other's, and a constant's maker
joining a call that reads it, both when it runs the call itself and when
it joins the moment a pool thread has taken the call, before the call has
its context. Each case runs in a child, stopped if it has not ended after
ten seconds, and the last one fifty times. Before the runtime kept its graph of
waits, every case hung.

`spares.c` holds the spare chunks drained regions leave
(docs/design/lowering.md §9) to the counts in `zane_internal.h`, and to
resident memory as the system reports it (`system.h`). A spawned call
fills 128 chunks and drains them: its context keeps them warm while it
runs, and once it goes idle the pool keeps `ZANE_POOL_WARM` warm and the
rest are cold, so resident memory falls back to within the warm chunks and
4 MiB of where it began. Filled again, the cold chunks are reused, counted,
and read as zero past their first page. A context that keeps running keeps
`ZANE_WARM_KEPT` for good and the rest until `ZANE_COOLING` of its drains
pass; eight contexts going idle leave the pool `ZANE_POOL_WARM`; and past
`ZANE_COLD_KEPT` cold chunks a drained one goes back whole. Before chunks
turned cold, resident memory stayed at the 128 chunks' peak.

`output.c` holds the program's output buffer (docs/design/lowering.md §9)
to flushing at every print on a terminal and only when full or at the
end on a pipe, and to a fault handler that neither deadlocks nor blocks, each case in a child stopped if it has not ended
after ten seconds. The machine stack overflows twenty times while a
spawned call prints in a loop and the overflowing thread prints at every
call, once while stdout is a pipe that is full and that nothing reads, and,
on Linux and macOS, once in a child the test forks: each stops with
"recursion too deep" and status 1, the second dropping the buffered output,
where the old `fflush` in the handler blocked forever. A print to a closed
stdout ends the program with status 1. A child on a terminal -- a
pseudo-terminal, or a pseudo-console on Windows -- prints a line, or a
text without a line break, and waits on its stdin: what it printed arrives
first. On a pipe, a short line does not arrive while the child waits, and output of exactly the buffer's size (the
pipe's `st_blksize`, or stdio's `BUFSIZ` on Windows) does.

`system.h` is what the tests ask of the system, the same on Linux, macOS and
Windows: a case run in a child, which is the test's own program run again
with `--child NAME ARG`, pipes to it, and the memory the process holds.

`writeback.c` holds a write-back to the atomicity a snapshot load relies on:
a second thread reads each naturally aligned word of a subject at an address
aligned to 4 and not 8 while the main thread writes back all-zero and
all-one copies that sit at odd addresses, and no word it reads may mix the
two. A write-back that stored such a subject a byte at a time failed it on
every run. It then writes back every size from 1 to 19 bytes at each offset
from 0 to 7 and checks the bytes arrived.

`workers.c` holds worker pools (concurrency.md §6) to their rules, over
hand-written step and funnel thunks: fifty counters each count to a
thousand with no two steps of one element at once; twenty publishers' events
reach the funnel in each publisher's order; the state can be read while the
workers run; elements that own a string grow it in their own regions and are
read whole; a worker on a 5 ms timer takes at least 45 ms for ten calls; a
worker started with no source wakes when the funnel changes the state; and
with one thread an ending pool runs its own work. Drains are checked
throughout.

Its last checks hold reads to never waiting for a writer (§4.4, §6.6). The
main thread reads, over and over while the writers run, a flat state whose
sum must match its count, a state that is a list the funnel pushes onto in
place, which must hold 1 up to its count, and eight elements' strings,
grown a byte at a time to 1 KiB, which must be all `x`s. Then a funnel and
a step each stop part-way through a write until the main thread has read
a hundred times: each read must give the value from before the write, and
a read that waited would hold the writer to its two-second timeout. With
the funnel writing the published state in place instead of a copy, both
state races and the read during the funnel fail.

`accesses.c` runs many spawned accesses to a few states of plain memory
(docs/design/ffi.md ffi-F23), each to one or two states in either order: no
write overlaps another access, also when accesses are made inside others or
by calls spawned there. Then they nest in any order, so that they wait on
each other in circles. All end, and none touches its state, before its
callback or after it, while a conflicting one does. With conflicts ignored,
every count fails.

`turns.c` makes one such circle step by step, beside a plain call that reads
each of its states. A write of the circle starts only once that call has
ended, and the call the write overlaps does not go on before the write ends,
even when a second circle lets that call's callback finish. Its last case has
a handle's free function call back in while a finished call's scope ends: a
call spawned there writes the state the free function holds, and does not
wait for it.

`filesystem.c` holds the filesystem's calls to taking turns
(concurrency.md §4.5, docs/design/ffi.md ffi-F23). A read of a named pipe
stays in its call until the test closes the other end. Meanwhile another
read returns, and a write and a rename do not; and beside a write of the
pipe neither a read nor another write returns. Without the turns, each of
the four returned early in every run. Windows has no named pipe among its
files, so there these checks print `yes` without running.

`waits.c` checks that a waiting call holds back only its caller
(concurrency.md §3.4). A `register`'s timer (`zane_tick`) waits until its
deadline and merges missed ticks. With a pool of one thread, a call spawned
while a spawned `register` waits still runs, on the stand-in thread that
the pool starts for the waiting thread. A spawned call that waits for a
constant the program's thread is making has a stand-in until the constant
is made, and so has a spawned call that ends a worker pool whose step runs
again at once: its stand-in runs the call that lets the step return false,
which the ending thread, busy with the step, would never run. `waits.c`
runs in a process of its own, so the pool has one thread from its start.

`work.c` covers the copies, moves, overwrites and ends whose walks hand
on more jobs than a work keeps in itself (`ZANE_LOCAL_JOBS` in
`zane_internal.h`), so the work moves to a heap buffer: a list of twenty
strings copied, ended and promoted, an overwrite whose arrivals outgrow
the inline jobs, and a countdown a hundred thousand boxes deep copied,
overwritten, promoted and ended, its walks handed on past their depth.
Dropping the inline jobs when the work moves to the heap leaves blocks
unreturned, which this fixture alone catches.

On Linux the scalar-list fixture caps its address space at 128 MiB. Its
two-million-element lists and copies fit, while a work queue per element,
which the walks once built, grew to 192 MiB and failed. Other platforms
run the same ownership checks without that platform-specific budget. AddressSanitizer builds are
detected through GCC's or Clang's sanitizer macros and skip only the
address-space budget, since ASan reserves a large shadow address space.
They still run every ownership check against the same golden output.
Ordinary and UndefinedBehaviorSanitizer builds retain the budget on Linux.

## Performance experiment

At `960f8d8fef10a791ed71a1607a931ff67938910b`, a separate C harness pushed
two million `I64` values, summed them through indexed runtime reads, and
timed scope cleanup. Five fresh-process runs of the same harness before
and after the empty-layout traversal fix, on Ubuntu x86_64 with GCC 13.3.0
and `-O2`, gave median cleanup times of **71.4 ms → 0.77 ms**.
Both sums remained `2000001000000`. This measures the actual runtime,
not a compiled Zane program; the results are specific to that environment.
The runnable harness is included in issue #191. The fix removes the empty
element jobs from cleanup, copying, and promotion. Indexed-read overhead
is a separate problem and was unchanged in this experiment.

## Inline work jobs

Issue [#203](https://github.com/zane-lang/compiler/issues/203) found that
binarytrees and ntree spend much of their time in `zane_move`, and that
each move allocated a heap buffer for its work before doing anything. A
walk now keeps its first four jobs in itself. Built with
`zanec --optimize` from the langbench programs at spec
`c34dc70`, core `97beb743`, on a 4-core x86_64 container, one warmup and
seven alternating fresh-process runs per build gave these medians (ranges
in brackets):

| Program | Before, s | After, s | Change |
| --- | ---: | ---: | ---: |
| binarytrees 16 | 5.305 [5.069–5.937] | 3.733 [3.503–4.740] | −29.6% |
| ntree 10 | 8.325 [7.215–9.207] | 6.292 [5.523–6.777] | −24.4% |
| treecopy 18 | 2.518 [2.386–3.045] | 2.654 [2.352–3.331] | — |
| listgrowth 2000000 | 1.686 [1.619–1.976] | 1.661 [1.558–1.851] | — |
| entities 3000000 | 2.440 [2.297–2.801] | 2.396 [2.207–2.602] | — |
| fannkuch 10 | 1.981 [1.729–2.228] | 1.770 [1.750–2.010] | — |

Only binarytrees and ntree have separated ranges; a dash marks a change
whose ranges overlap. Every program printed
its expected output at its check and benchmark sizes with both builds.
The container's absolute times do not compare with the pinned langbench
run.

## Bulk drains

Issue [#211](https://github.com/zane-lang/compiler/issues/211) found that a
drain spent much of binarytrees and treecopy walking its values to return
their blocks one at a time, just before it released their chunks anyway. A
drain now releases its region in bulk and walks nothing; a program run with
`ZANE_CHECK` set still walks and checks every drain. `texts.c` checks
both ways for a block moved into a deeper owner: an unchecked drain leaves
it, dead, in the outer region it is in, and a checked one returns it. The
other fixtures run unchecked; `zane_blocks()` counts the blocks out in the
open regions, so a check after a drain still sees the region's go. The same
change looks up the innermost scope first when it finds a slot's region,
keeps a context's spare chunks with the context, taking the global lock
only when it has none or goes idle and gives them back, and drops the
global atomic block count.

Built with `zanec --optimize` from the langbench programs at spec `c34dc70`,
core `97beb743`, on a 4-core x86_64 container, one warmup and five
alternating fresh-process runs per build gave these medians (ranges in
brackets):

| Program | Before, s | After, s | Change |
| --- | ---: | ---: | ---: |
| binarytrees 16 | 2.769 [2.654–2.838] | 1.515 [1.439–1.976] | −45.3% |
| ntree 10 | 4.660 [4.374–5.028] | 3.667 [3.290–3.891] | −21.3% |
| treecopy 18 | 1.943 [1.867–2.002] | 0.876 [0.676–0.932] | −54.9% |
| listgrowth 2000000 | 1.473 [1.353–1.549] | 1.377 [1.369–1.444] | — |
| entities 3000000 | 0.600 [0.531–0.612] | 0.591 [0.576–0.598] | — |
| fannkuch 10 | 0.261 [0.253–0.299] | 0.254 [0.244–0.298] | — |

A dash marks a change whose ranges overlap. Peak memory was the same in
both builds: 15 MB for binarytrees, 88 MB for ntree, 45 MB for treecopy and
126 MB for listgrowth. Every program printed the same output with both
builds.

## Emitted walks

Issue [#212](https://github.com/zane-lang/compiler/issues/212) found that
copying, ending and moving a value cost about 90 instructions per block to
decode the type's layout table at run time, and allocating one about 75
more, none of which LLVM could see into. The compiler now emits each type's
walks, which read each block where it is, and a copy takes a boxed
payload's block inline from its region's size class or frontier
(docs/design/lowering.md §9). Built with `zanec --optimize` from the
langbench programs at spec `a92d7cf`, core `97beb74`, against `514c486`, on
a 4-core x86_64 container, one warmup and seven alternating fresh-process
runs per build gave these medians (ranges in brackets):

| Program | Before, s | After, s | Change |
| --- | ---: | ---: | ---: |
| treecopy 18 | 0.450 [0.373–0.580] | 0.176 [0.151–0.192] | −61.0% |
| binarytrees 16 | 0.237 [0.192–0.321] | 0.215 [0.180–0.238] | — |
| ntree 10 | 0.445 [0.378–0.501] | 0.388 [0.339–0.447] | — |
| listgrowth 2000000 | 1.415 [1.163–1.609] | 1.411 [1.251–1.528] | — |
| entities 3000000 | 0.614 [0.536–0.709] | 0.604 [0.483–0.885] | — |
| fannkuch 10 | 0.257 [0.192–0.303] | 0.247 [0.192–0.256] | — |

A dash marks a change whose ranges overlap. The C treecopy built with
`clang -O2` took 0.339 s in the same container. Peak memory was the same in
both builds: 30 MB for treecopy, 13 MB for binarytrees, 44 MB for ntree,
126 MB for listgrowth, 220 MB for entities and 9 MB for fannkuch. Every
program printed the same output with both builds.

## Inline boxes

The profile of binarytrees in
[#203](https://github.com/zane-lang/compiler/issues/203) showed that it
spent 78% of its instructions in `zane_box`: finding the innermost region
through the thread's context, checking whether to lock it, and taking a
block in `zane_alloc_held`. The runtime now keeps `zane_open`, the region
emitted code takes a box's block in itself, while no other thread can reach
it (docs/design/lowering.md §9). Built with `zanec --optimize` from the
langbench programs at spec `a92d7cf`, core `97beb74`, against `d49dc26`, on
a 4-core x86_64 container, one warmup and seven alternating fresh-process
runs per build gave these medians (ranges in brackets):

| Program | Before, s | After, s | Change |
| --- | ---: | ---: | ---: |
| binarytrees 16 | 0.230 [0.170–0.271] | 0.139 [0.124–0.154] | −39.4% |
| treecopy 18 | 0.192 [0.152–0.207] | 0.162 [0.156–0.183] | — |
| ntree 10 | 0.355 [0.317–0.375] | 0.368 [0.339–0.407] | — |
| listgrowth 2000000 | 1.435 [1.388–1.557] | 1.406 [1.295–1.509] | — |
| entities 3000000 | 0.573 [0.490–0.589] | 0.570 [0.546–0.595] | — |
| fannkuch 10 | 0.240 [0.188–0.250] | 0.250 [0.206–0.271] | — |

A dash marks a change whose ranges overlap. Under callgrind, binarytrees 16
ran 3.09 billion instructions before and 0.99 billion after, and treecopy
16 ran 211 million before and 193 million after. Peak memory and every
program's output were the same with both builds.

## Inline pushes

Issue [#209](https://github.com/zane-lang/compiler/issues/209) found that
clang 19 stopped inlining `zane_work_push` once its growth path grew, so
each job a walk handed on cost a second call that copied the job by value.
The push and pop are now inline in `zane_internal.h`, with growth in a cold
function of their own. Emitted walks hand jobs on only past their depth, so
the langbench programs run the same instructions with both builds; the
`work` fixture, whose countdown is a hundred thousand boxes deep, does
reach them. Built with `-O2` as its rule builds it, under callgrind:

| Clang | Calls to the push, before → after | `zane_defer`, before → after |
| --- | ---: | ---: |
| 18.1.3 | 10 → 0 | 3.26 M → 2.35 M instructions |
| 21.1.8 | 10 → 0 | 3.88 M → 3.67 M instructions |

The fixture printed the same output with every build.
