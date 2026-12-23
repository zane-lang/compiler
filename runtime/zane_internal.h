/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

/* What the parts of the runtime share with each other, and with the C
   tests that reach past its ABI: the types behind it, and every function
   and variable that one part defines and another uses. Every part
   includes this first. */

#ifndef ZANE_INTERNAL_H
#define ZANE_INTERNAL_H

#define _POSIX_C_SOURCE 200809L
/* `mmap`'s anonymous, unreserved mappings and a thread's stack bounds
   (region.c) are not POSIX. */
#define _GNU_SOURCE
#define _DARWIN_C_SOURCE
/* The C library's checked forms of its print and string functions, which a
   hardened toolchain turns on with a definition no flag can take back,
   cost the runtime's text conversions more than the rest of them; the
   runtime sizes every buffer it writes where it writes it. */
#undef _FORTIFY_SOURCE

#include <pthread.h>
#include <sched.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include "zane.h"
#include "zane_abi.h"

/* The Windows differences (docs/design/platforms.md). Its POSIX
   threads are MinGW's winpthreads, which also counts the processors. */
#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#endif

/* A scope's memory is in two regions (memory.md §3.1). Its fixed-size
   region is its frame: the scope's record, then every slot it places, each
   at an offset lowering fixed (docs/design/lowering.md §9). Every context
   reserves one range of addresses for its frames, the main context's
   `zane_fixed_region` bytes and a spawned call's
   `zane_spawned_fixed_region`, which the program defines from the root
   manifest. Scopes nest last-in-first-out, so a scope's frame starts where
   the scope around it ended, and draining it returns everything after that
   point at once. The range is reserved with no access and becomes usable a
   step at a time, when the program first touches it (all at once under
   Valgrind, region.c, zane_reserve), and a guard of
   unmapped addresses follows it, so a frame running past its end faults
   instead of being checked (region.c). Its dynamic region is where the
   blocks its values own are, with a bump frontier and a stack of returned
   blocks for each size and alignment (§3.2): first its own frame,
   stretched past its slots while the scope is the innermost scope, then
   1 MiB chunks of its own, each made at a 1 MiB boundary, all given back
   at the drain with no walk of what its values own. A scope whose blocks
   all fit in its frame maps no chunk, so its drain stays inline, unless
   it spawned a call, keeps a local's subject region, holds a foreign
   handle, or drains are checked; emitted code tests for a spawned call
   only in a scope that spawns one. A value
   may own blocks in an outer region, which a move into a deeper owner
   leaves where they are (§3.5); when the value dies with this scope they
   are dead space there, given back when that region drains in turn.

   A program run with `ZANE_CHECK` set checks every drain instead: the
   scope's values return their blocks one by one, as they die, and a block
   still out in the region after that is one that should have moved out
   with a value that left, which stops the program.

   The program's `main` runs in one context, and each spawned call in one of
   its own (concurrency.md §3): its own nest of scopes, and its own range,
   so a thread places frames only in its own (docs/design/lowering.md §9). */
enum { ZANE_CONTEXTS = (1 << 16) - 1 };

/* A list whose block grows past this many bytes takes a growable span
   (arena.c, zane_alloc_growable) at once, its room doubled past
   ZANE_CHUNK - ZANE_LINE, so that it grows in place from there rather than
   being copied at each doubling to a megabyte, as glibc's realloc moves a
   large block's pages rather than its bytes. Only its touched pages use
   memory; a list from 16 KiB to a megabyte takes more address space. */
enum { ZANE_LIST_SPAN_FROM = 16384 };

/* The guard after a context's range (ZANE_GUARD, zane_abi.h), and the step
   the range becomes usable in: a frame no larger than the guard, placed
   below the range's end, ends inside the guard at worst, so lowering checks
   only a larger one. */
_Static_assert(ZANE_GUARD == ZANE_CHUNK, "the guard is one chunk");
enum { ZANE_STEP = ZANE_CHUNK };

/* A stretch that starts at a frame's end holds a list's first block,
   aligned to ZANE_LIST_ALIGN from there, so a first stretch always moves
   the frontier by exactly ZANE_STRETCH (zane_abi.h), as emitted code takes
   it to. */
_Static_assert(ZANE_STRETCH % 16 == 0 && ZANE_STRETCH >= ZANE_LIST_FIRST + ZANE_LIST_ALIGN, "a first stretch holds a first block");
_Static_assert(ZANE_LIST_FIRST <= 8 * ZANE_CLASSES, "a first block comes from a size class");

enum { ZANE_PAGES = 1 << 14 };

/* Whether drains are checked, `ZANE_CHECK` set and not to 0, is
   `zane_checking` (zane.h): emitted code reads it too. */

/* A slot held in a scope because what it holds owns blocks, with the
   type whose walks reach them, so a checked drain can return them. It
   lives in the scope's own arena. */
typedef struct zane_held {
	struct zane_held *next;
	char *slot;
	const zane_type *type;
} zane_held;

/* The returned blocks of one size and alignment, each naming the next, for
   the blocks no size class holds. */
typedef struct zane_stack {
	struct zane_stack *next;
	int64_t size, align;
	char *top;
} zane_stack;


/* Experimental (docs/experiments/goose-comparison): with frame references
   and 32-bit boxes, every dynamic chunk is carved from one window of
   addresses near the program's image (region.c). */
#if defined(ZANE_IMAGE_BOXES) && defined(ZANE_FRAME_REFS)
#define ZANE_WINDOW 1
#endif

/* Otherwise Windows carves chunks from slabs (arena.c). */
#if defined(_WIN32) && !defined(ZANE_WINDOW)
#define ZANE_SLABS 1
#endif
/* A dynamic chunk, or the chunks of one oversized block, begins with this,
   and its blocks start a cache line in. `size` bytes of it are usable. A
   list's oversized block lies at the start of `reserved` bytes of addresses
   that `raw` begins, so it can grow in place (list.c), and an unbounded
   pool's block (experimental, `zane_alloc_unbounded`) at the start of its
   own; any other mapping reserves none. A box's payload past 1 MiB
   (`zane_box_held`) is the one block of a `boxed` mapping. */
typedef struct zane_mapping {
	struct zane_mapping *next;
	size_t size, reserved;
	char *raw;
	struct zane_slab *slab; /* with slabs, the reservation it was carved from */
	int boxed;
	/* While a context keeps it warm: the mapping given back after it, and the
	   context's drain it was given back at (arena.c). */
	struct zane_mapping *prev;
	int64_t stamp;
} zane_mapping;

_Static_assert(sizeof(zane_mapping) <= ZANE_LINE, "a mapping's header fits before its blocks");

/* An unbounded pool's bytes (arena.c, `zane_alloc_unbounded`): as many as a
   pool's 32-bit links reach. */
#define ZANE_UNBOUNDED ((int64_t)1 << 31)
char *zane_alloc_unbounded(zane_mark *region);

/* How many spare chunks stay warm, their pages resident: on each context
   for good, and in the pool idle contexts give theirs to. A context keeps
   any others warm until they sit unused through ZANE_COOLING of its later
   drains. How many more stay cold, their pages after the first given back.
   Every other drained chunk goes back to the system (arena.c). */
enum { ZANE_WARM_KEPT = 4, ZANE_POOL_WARM = 16, ZANE_COOLING = 8, ZANE_COLD_KEPT = 256 };

/* How many drained lists' reservations a context keeps mapped, their pages
   resident, for its next lists to grow into, and how many of their usable
   bytes at most: 64 MiB, the most glibc's `malloc` keeps of what a program
   frees before it trims its heap. Past either, the reservation kept
   longest goes back first. One it has not reused through ZANE_COOLING of
   its later drains goes back, and so do all of them when it goes idle, or
   when the system will not reserve addresses for a new one (arena.c). */
enum { ZANE_WARM_SPANS = 16 };
/* Of those, how many unbounded pools' reservations (experimental), whose
   touched pages the budget cannot count (arena.c, zane_span_charge). */
enum { ZANE_WARM_POOLS = 2 };
#define ZANE_WARM_SPAN_BYTES ((size_t)64 << 20)

typedef struct zane_task zane_task;
typedef struct zane_context zane_context;

/* An access to outside state (access.c): each of its states is named by an
   address and read or written. */
typedef struct {
	const void *at;
	int64_t write;
} zane_reach;

/* What a context's accesses run within: the innermost access whose C code
   called back into it, the worker pool whose work it runs, a step's or a
   funnel's call or a call spawned from one, so that a publish reaches that
   pool too (workers.c), and whether a thread C made called it, for
   which the runtime does not know the call. */
typedef struct {
	struct zane_access *access;
	struct zane_workers *workers;
	int adrift;
} zane_origin;

typedef struct zane_access {
	const zane_reach *states;
	int64_t count;
	zane_origin in;
	zane_context *context;
	pthread_cond_t *turn;
	struct zane_access *next, *before;
	/* A search for circles of waits (access.c). */
	struct zane_access *open;
	int32_t visit, low, part;
	/* Whether it passes C a function value, whether it is a host's call on
	   C-held objects (held.c), whether it waits, and whether its C is over. */
	int8_t calls_back, object, waits, ended;
} zane_access;

_Static_assert(sizeof(zane_access) == 8 * ZANE_ACCESS_WORDS, "a frame leaves room for an access's record");

/* What waits for a worker pool to finish runs within, which the pool's work
   runs within meanwhile. */
typedef struct {
	zane_origin in;
	int up;
} zane_umbrella;

/* The flags of zane_access_begin, of which the glue writes the first as the
   number it is (lib/foreign/glue.ml). */
enum { ZANE_ACCESS_CALLS_BACK = 1, ZANE_ACCESS_OBJECT = 2 };
extern int zane_concurrent;
void zane_access_always(void);
void zane_access_begin(zane_access *a, const zane_reach *states, int64_t count, int flags);
void zane_access_end(zane_access *a);
void zane_umbrella_open(zane_umbrella *u);
void zane_umbrella_close(zane_umbrella *u);
zane_umbrella *zane_workers_umbrella(struct zane_workers *p);
int zane_files_begin(zane_access *a, int write);
/* block.c, called by the glue as the four above it are. */
const void *zane_access_text(const void *bytes, size_t size);

/* What a value owned before a spawned call wrote it back (§4.4), kept as it
   was for a checked drain to return. */
typedef struct zane_retired {
	struct zane_retired *next;
	const zane_type *type;
	int64_t size;
} zane_retired;

/* Where a region hands out its blocks, kept at the start of its mark so
   emitted code finds every field at a fixed offset (docs/design/lowering.md
   §9). A block of up to ZANE_CLASSES words aligned to a word comes from its
   size class's stack of returned blocks, each naming the next, or else from
   `bump`, the region's frontier in its current chunk, which ends at `end`.
   The frontier stays aligned to a word, since every block is a whole number
   of words and a wider alignment only rounds it up, so a block of a size
   class takes its bytes from there as they are. `live` counts the blocks
   handed out and not returned. A region with no chunk yet has both ends
   null. */
typedef struct {
	char *classes[ZANE_CLASSES];
	char *bump, *end;
	int64_t live;
} zane_heap;

/* An open scope's record, at the start of its frame: its dynamic region's
   heap, its context, how deep it is, the scope around it, an ancestor to
   skip to when searching, the calls it spawned, and the rest of its
   dynamic region; when drains are checked, also what it holds and what
   write-backs retired there. The first of the program's is the program's
   own, open until it ends.

   `skip` is Myers' skew-binary jump pointer: the scope around it, or that
   scope's own skip's skip when both spans below it are the same length.
   Following it whenever it still lies above an address, and `outer`
   otherwise, finds the scope whose frame holds the address in steps
   logarithmic in the depth. The first scope skips to itself. */
struct zane_mark {
	zane_heap heap;
	zane_context *context;
	int64_t depth;
	zane_mark *outer, *skip;
	zane_task *tasks;
	zane_mapping *mappings;
	zane_held *held;
	zane_stack *stacks;
	zane_retired *retired;
};

/* The offsets emitted code reads a record at, as zane_abi.h has them. A
   frame starts with its record, and frames are aligned to 16. */
_Static_assert(offsetof(zane_mark, heap) == ZANE_MARK_HEAP, "a mark starts with its heap");
_Static_assert(offsetof(zane_heap, bump) == ZANE_HEAP_BUMP, "the frontier follows the classes");
_Static_assert(offsetof(zane_heap, end) == ZANE_HEAP_END, "its end follows it");
_Static_assert(offsetof(zane_heap, live) == ZANE_HEAP_LIVE, "the count follows that");
_Static_assert(offsetof(zane_mark, context) == ZANE_MARK_CONTEXT, "the context follows the heap");
_Static_assert(offsetof(zane_mark, depth) == ZANE_MARK_DEPTH, "then the depth");
_Static_assert(offsetof(zane_mark, outer) == ZANE_MARK_OUTER, "then the scope around it");
_Static_assert(offsetof(zane_mark, skip) == ZANE_MARK_SKIP, "then its skip");
_Static_assert(offsetof(zane_mark, tasks) == ZANE_MARK_TASKS, "then its calls");
_Static_assert(offsetof(zane_mark, mappings) == ZANE_MARK_MAPPINGS, "then its chunks");
_Static_assert(offsetof(zane_mark, held) == ZANE_MARK_HELD, "then what it holds");
_Static_assert(offsetof(zane_mark, stacks) == ZANE_MARK_STACKS, "and its returned blocks' stacks");
_Static_assert(sizeof(zane_mark) == ZANE_MARK_SIZE, "a frame's record is its own size");

/* A context's range: `frontier` is where the next frame starts, `top` the
   innermost scope's record, and `limit` the range's end, where the guard
   begins; emitted code reads the three at fixed offsets. `committed` is
   how much of the range is usable. `shared` counts the calls it spawned
   that are still out. Only its own thread changes its scopes and regions:
   a call it spawned reads what it was lent, and writes its subject in a
   region of its own (`zane_island`, docs/design/lowering.md §9). */
struct zane_context {
	char *frontier;
	zane_mark *top;
	char *limit;
	char *base;
	char *committed;
	int64_t size;
	int32_t id;
	int64_t shared;
	/* The warm chunks its drained regions gave back, the latest first, how
	   many, and how many times its regions gave chunks back. */
	zane_mapping *spare, *spare_last;
	int64_t warm, drains;
	/* The reservations of lists' oversized spans its drained regions gave
	   back, kept mapped for the next list that grows past 1 MiB, how many,
	   and their usable bytes (arena.c). An unbounded pool's reservation
	   (experimental) is kept here too, under the same caps. */
	zane_mapping *spans;
	int64_t span_count;
	size_t span_bytes;
	zane_context *next;
	/* What it waits for, as an edge of the graph of waits (value.c): the
	   state of a package constant another context is making, or a call it
	   joins. Each is set and cleared under `zane_waits`. */
	int64_t *awaits;
	zane_task *joins;
	/* The subject regions of the calls it spawned that are still out, and
	   those its scopes keep for their locals (spawn.c). */
	struct zane_island *islands;
	/* What it runs within (access.c). */
	zane_origin in;
	/* Whether it runs a host's calls of exported lambdas, with a range of
	   the main context's size (arena.c). */
	int host;
};

_Static_assert(offsetof(zane_context, frontier) == ZANE_CONTEXT_FRONTIER, "a context starts with its frontier");
_Static_assert(offsetof(zane_context, top) == ZANE_CONTEXT_TOP, "then its innermost scope");
_Static_assert(offsetof(zane_context, limit) == ZANE_CONTEXT_LIMIT, "then its range's end");

/* A spawned call. Its frame -- room for its result, then its arguments --
   follows this header in the frame of the scope that spawned it,
   which waits for it before it drains (§4.1). The call runs in a context of
   its own, which it keeps until its result comes home: copied to `dest`,
   `size` bytes of `type`, whose blocks move into the destination's
   region. */
struct zane_task {
	zane_task *next;           /* the next the same scope spawned */
	zane_task *before, *after; /* in its deque, while queued */
	void (*run)(char *frame);
	char *frame, *dest;
	const zane_type *type;
	int64_t size;
	zane_context *owner, *context;
	/* The access it was spawned within (access.c), or null. */
	zane_access *within;
	int32_t deque;
	int state;
};

_Static_assert(sizeof(zane_task) == ZANE_TASK_SIZE, "lowering places a header of this size before a spawn's frame");

/* A string's and a list's handle (zane.h), as emitted code reads and writes
   them. */
_Static_assert(offsetof(zane_text, length) == ZANE_HANDLE_LENGTH, "a string's length follows its bytes");
_Static_assert(offsetof(zane_text, room) == ZANE_HANDLE_ROOM, "then its room");
_Static_assert(sizeof(zane_text) == ZANE_HANDLE_SIZE, "a string is a handle");
#if defined(ZANE_FRAME_REFS)
_Static_assert(sizeof(zane_list) == 16, "a list is a 16-byte handle (List_handle)");
#else
_Static_assert(offsetof(zane_list, count) == ZANE_HANDLE_LENGTH, "a list's count follows its elements");
_Static_assert(offsetof(zane_list, room) == ZANE_HANDLE_ROOM, "then its room");
_Static_assert(sizeof(zane_list) == ZANE_HANDLE_SIZE, "a list is a handle");
#endif

enum { ZANE_QUEUED, ZANE_RUNNING, ZANE_DONE, ZANE_JOINED };

/* A spawned `mut` call's subject that owns blocks lives in a region of its
   own while the call is out, its **subject region**, which only that call
   writes (docs/design/lowering.md §9). No other thread then allocates or
   returns a block in a region of this context, so a context has no lock.
   A subject region is no scope: its depth is
   ZANE_ISLAND_DEPTH, so it outlives no scope, and a value arriving in it
   moves its blocks in. Its record is the start of a `zane_island`. At the
   join the subject goes home. A local's region stays with it for the next
   call spawned on it, its chunks listed on the local's scope, which gives
   them back when it drains; any other subject's chunks become those of the
   region that holds its home. A subject copied from a place reached
   through an owner is written back there instead, and the region's chunks
   are given back. */
#define ZANE_ISLAND_DEPTH INT64_MAX
static inline int zane_is_island(const zane_mark *m) { return m->depth == ZANE_ISLAND_DEPTH; }

typedef struct zane_island {
	zane_mark mark;
	zane_task *task;
	/* Where the subject lived, where it lives while the call is out, and
	   where a write-back goes, once the call requests one. */
	char *home, *value, *target;
	int64_t size;
	const zane_type *type;
	/* The scope whose frame holds a local subject, which keeps the region
	   for the next call spawned on it until it drains; null for any other
	   subject. Whether the subject moved in, rather than was copied. */
	zane_mark *scope;
	int moved;
	struct zane_island *next;
} zane_island;

/* A region the runtime is about to change. When drains are checked, another
   thread's is a defect, and the cold check out of line stops the program on
   it (arena.c), so the common path is one test of `zane_checking`. */
void zane_region_checked(zane_mark *r) __attribute__((cold, noinline));
#define zane_check_region(r) (__builtin_expect(zane_checking, 0) ? zane_region_checked(r) : (void)0)
/* The context of the call this thread joins, done, while its result comes
   home: its regions are reached from here then, and from nowhere else. */
extern _Thread_local zane_context *zane_joining;

/* The context whose work this thread does: a finished call's while its
   result comes home and its scope ends, and otherwise its own. A thread
   may have neither. */
zane_context *zane_working(void);
/* The region a package constant's blocks move into: never drained, and
   changed only under `zane_constants` (value.c). */
extern zane_mark *zane_constants_region;
void zane_constants_start(void);
/* A plugin's call of the start-up functions of the foreign capabilities
   its exported lambdas receive, which its own code defines
   (lib/cgt/program.ml), once as the library is loaded (spec ffi.md §5.1). */
void zane_capabilities_start(void);
extern pthread_mutex_t zane_constants;
void zane_islands_home(zane_task *t);
/* A context whose call is over, back in the pool (snapshot.c). */
void zane_context_release(zane_context *c);
/* workers.c: the pools' jobs, which the thread pool runs after spawned
   calls; and spawn.c's wake of a thread for them. */
extern int64_t zane_jobs, zane_sleepers;
/* spawn.c: a stand-in thread for a pool thread while it waits for work
   other pool work must produce (§3.4): in a join, a `register`, for a
   constant another thread is making, or for a worker pool to finish. */
int zane_block_begin(void);
void zane_pool_stop(void);
void zane_block_end(int began);
/* spawn.c: the calling thread suspended, which zane_tick waits with. */
void zane_sleep(int64_t nanoseconds);
struct zane_workers;
int zane_workers_run_one(struct zane_workers *only);
int64_t zane_workers_next_deadline(void);
void zane_workers_thread_stop(void);
void zane_wait_until(pthread_cond_t *cond, pthread_mutex_t *lock, int64_t deadline);
void zane_pool_wake(void);
void zane_islands_drained(zane_context *c, zane_mark *m);

/* The pool steals work (§2.4). Each of its threads keeps a deque of the
   calls it spawned, and takes its own newest first; a thread with none
   left steals the oldest of another's. Calls spawned where no pool thread
   runs -- the program's own thread -- go to a deque of their own, the
   first, which every pool thread steals from. A deque outlives a thread
   that leaves it, and the next thread to start takes it over, calls and
   all. The deques are kept in blocks of ZANE_DEQUE_BLOCK, each made when
   the pool first needs one of its deques and never moved or freed, so a
   thread reads a deque without a lock once it has read how many there
   are. */
typedef struct {
	pthread_mutex_t lock;
	zane_task *first, *last;
	int kept;
	/* The pool thread that keeps it, while one does, and after it leaves
	   until a thread joins it: `departed` marks a thread that left and
	   that nothing has joined yet (spawn.c). */
	pthread_t thread;
	int departed;
} zane_deque;

enum { ZANE_DEQUE_BLOCK = 1 << 12, ZANE_DEQUE_BLOCKS = 1 << 12 };

/* main.c */
void zane_broken(const char *what);
_Noreturn void zane_stops(const char *message);
char *zane_pool_frontier(zane_mark *m, int64_t size);
void zane_output(const char *bytes, size_t n);
int zane_flush_output(void);
void zane_flush_output_in_fault(void);

/* arena.c */
extern pthread_mutex_t zane_memory;
extern uintptr_t *zane_pages[];
extern zane_context *zane_contexts[];
extern int32_t zane_context_count;
extern zane_context *zane_idle, *zane_idle_hosts;
extern _Thread_local zane_context *zane_self;
extern zane_mark *zane_program;
void zane_reopen(void);
zane_context *zane_context_at(int32_t id);
zane_context *zane_context_new(void);
zane_context *zane_host_context_new(void);
uintptr_t *zane_page(const void *at, int make);
uintptr_t zane_page_entry(const void *at);
void zane_set_page(const void *at, uintptr_t entry);

/* The program's arguments after its own name, kept by `main`. */
extern int zane_argc;
extern char **zane_argv;
void zane_unmap(zane_mark *region);
char *zane_alloc_growable(zane_mark *region, int64_t size);
int zane_extend(zane_mark *region, char *block, int64_t size);
int zane_stretch(zane_mark *m, char *end, int64_t most);
void zane_give_spares(zane_context *c);
extern int64_t zane_warm_spares, zane_cold_spares, zane_cold_reuses;
zane_stack *zane_find_stack(zane_mark *m, int64_t size, int64_t align);
zane_stack *zane_stack_of(zane_mark *m, int64_t size, int64_t align);
int64_t zane_blocks(void);

/* ryu.c */

/* The number digits * 10^exponent. */
typedef struct {
	uint64_t digits;
	int32_t exponent;
} zane_decimal;

zane_decimal zane_shortest_f64(double value);
zane_decimal zane_shortest_f32(float value);

/* block.c */

/* The work still left on a value's blocks, kept off the machine stack
   (memory.md §2.3 sets no depth limit). A job is a walk to run at depth 0,
   with its place and what it works with, or, with no walk, a block of
   `extra` bytes aligned to `align` to return. */
typedef struct {
	zane_walk walk;
	char *at, *with;
	int64_t extra, align;
} zane_job;

/* Most walks never hand on more than a few jobs at once, so the first few
   live in the work itself and only a longer walk takes a heap buffer. A
   work points into itself from its start, so it stays where it was declared.
   `zane_work_start` sets only its header, since zeroing the jobs would cost
   what they save; a work zeroed whole starts at its first push instead. */
#define ZANE_LOCAL_JOBS 4

struct zane_work {
	zane_job *jobs;
	int64_t count, room;
	zane_job local[ZANE_LOCAL_JOBS];
};

void zane_work_start(zane_work *w);
void zane_work_grow(zane_work *w) __attribute__((cold, noinline));

static inline void zane_work_push(zane_work *w, zane_job job) {
	if (__builtin_expect(w->count == w->room, 0)) zane_work_grow(w);
	w->jobs[w->count++] = job;
}

static inline int zane_work_pop(zane_work *w, zane_job *job) {
	if (w->count == 0) return 0;
	*job = w->jobs[--w->count];
	return 1;
}

void zane_work_end(zane_work *w);
void zane_work_run(zane_work *w);
void zane_end(char *base, const zane_type *type);

/* handle.c: a foreign handle's release, a free or set thunk's call with
   the stamp of the place it was ended or set in, and the releases a drain
   or an overwrite collects, to run by descending stamp once it is done. */
typedef struct {
	int64_t stamp;
	zane_thunk thunk;
	void *object, *replacement;
} zane_handle_job;

typedef struct zane_handle_jobs {
	zane_handle_job *jobs;
	int64_t count, room;
	struct zane_handle_jobs *outer;
} zane_handle_jobs;

void zane_handle_jobs_begin(zane_handle_jobs *rs);
void zane_handle_jobs_end(zane_handle_jobs *rs);
void zane_handle_jobs_drop(zane_handle_jobs *rs);

/* snapshot.c */
void zane_publish(char *at, const char *copy, int64_t size);

/* A value a writer replaced while readers may still follow its blocks,
   its bytes after the record (zane_epoch_replace). */
typedef struct zane_replaced {
	struct zane_replaced *next;
	const zane_type *type;
	char value[];
} zane_replaced;

/* The readers of one place a writer replaces whole, and the values it
   replaced, by epoch: a reader counts itself in on the side of the epoch
   it began in, and a replaced value's blocks go back once no reader is
   left on its side. Only the writer touches `replaced`. */
typedef struct zane_epochs {
	uint64_t epoch;
	int64_t readers[2];
	zane_replaced *replaced[2];
} zane_epochs;

int64_t zane_epoch_enter(zane_epochs *g);
void zane_epoch_leave(zane_epochs *g, int64_t side);
void zane_epoch_replace(zane_epochs *g, char *at, const char *copy, int64_t size, const zane_type *type);
void zane_epoch_end(zane_epochs *g);

/* region.c */
extern size_t zane_system_page;
void zane_regions_start(void);
void zane_thread_start(void);
void zane_thread_stop(void);
char *zane_reserve_aligned(size_t bytes, char **raw);
int zane_commit_range(char *at, size_t bytes);
void zane_huge(char *base, size_t reserved, size_t from, size_t to);
void zane_unhuge(char *base, size_t bytes);
void zane_release_addresses(char *raw, char *base, size_t bytes);
#ifdef ZANE_WINDOW
/* Experimental: chunks within reach of the image (region.c). */
char *zane_window_take(size_t bytes);
void zane_window_give(char *base, size_t bytes);
#endif
int zane_decommit_range(char *at, size_t bytes);
size_t zane_page_bytes(void);
void zane_reserve(zane_context *c, int64_t size);
_Noreturn void zane_too_deep_in(zane_context *c);

/* value.c */
void zane_move(char *value, const zane_type *type, zane_mark *region, int64_t from);
/* `zane_arrive` for a slot outside the innermost scope's dynamic chunks. */
void zane_arrive_at(char *slot, const zane_type *type) __attribute__((noinline));
void zane_wait_for(int64_t *constant, zane_task *call);
void zane_waited(void);

/* spawn.c */
int zane_state(zane_task *t);
void zane_set_state(zane_task *t, int s);
extern zane_deque *zane_deque_blocks[ZANE_DEQUE_BLOCKS];
static inline zane_deque *zane_deque_at(int64_t i) {
	return &zane_deque_blocks[i / ZANE_DEQUE_BLOCK][i % ZANE_DEQUE_BLOCK];
}
extern pthread_mutex_t zane_pool;
extern pthread_cond_t zane_finished;
extern int64_t zane_threads, zane_wanted, zane_queued;
void zane_unlink(zane_deque *d, zane_task *t);
void zane_run(zane_task *t);
int64_t zane_processors(void);

#endif
