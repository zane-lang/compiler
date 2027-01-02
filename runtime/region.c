/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

/* ---------------------------------------------------------------------- */
/* Each context's range of frames (memory.md §3.1, docs/design/lowering.md §9) */
/* ---------------------------------------------------------------------- */

/* A context reserves its range once, with no access: reserving costs
   addresses, not memory. The range becomes usable `ZANE_STEP` bytes at a
   time, when the program first touches a part of it that is not yet: the
   access faults, the fault handler makes everything up to that step usable,
   and the access runs again. Usable memory takes RAM only where it is
   touched. So scope entry checks nothing, and neither a system that counts
   every writable mapping against a fixed budget (Linux's strict
   overcommit) nor one that wants pages committed before use (Windows)
   charges the program for what it reserved. Under Valgrind the whole range
   is usable from the start instead (zane_reserve gives the reason).

   After the range comes a guard of `ZANE_GUARD` unmapped addresses. A
   frame no larger than the guard always starts below the range's end, so
   one that runs past it faults in the guard, and the handler stops the
   program with an error that names the manifest field that sets the
   range's size.

   The program's calls nest on the machine stack as well, and for most
   programs that stack, a few MiB that the system sizes, fills long before
   the range does. The handler stops a program that overflows it with an
   error too, rather than letting it crash. Any other fault is passed on as
   if the handler were not there. */

#ifdef _WIN32
#include <windows.h>
#elif !defined(__wasm__)
#include <signal.h>
#include <sys/mman.h>
#endif

/* `bytes` of addresses with no access, or null. */
__attribute__((unused)) static char *zane_reserve_addresses(size_t bytes) {
#ifdef _WIN32
	return VirtualAlloc(NULL, bytes, MEM_RESERVE, PAGE_NOACCESS);
#elif defined(__wasm__)
	(void)bytes;
	return NULL;
#else
	void *at = mmap(NULL, bytes, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);
	return at == MAP_FAILED ? NULL : at;
#endif
}

/* `bytes` of a reservation from `at` made usable, or 0 when the system
   cannot back them. */
int zane_commit_range(char *at, size_t bytes) {
#ifdef _WIN32
	return VirtualAlloc(at, bytes, MEM_COMMIT, PAGE_READWRITE) != NULL;
#elif defined(__wasm__)
	(void)at;
	(void)bytes;
	return 1;
#else
	return mprotect(at, bytes, PROT_READ | PROT_WRITE) == 0;
#endif
}

/* `bytes` of addresses with no access at a 1 MiB boundary, so each MiB of
   them can be listed alone in the chunk map, or null. The reservation is
   1 MiB larger to find one. A POSIX system gives back what is left over at
   either end; Windows releases a reservation only whole, so there it stays
   reserved and unused, and `*raw` is where the whole reservation starts.
   WebAssembly's linear memory has no addresses without memory behind them
   (docs/design/lowering.md §7), so there a reservation is a zeroed block of the
   C heap, usable from the start. */
char *zane_reserve_aligned(size_t bytes, char **raw) {
#ifdef __wasm__
	size_t whole = (bytes + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK;
	char *block = aligned_alloc(ZANE_CHUNK, whole);
	if (block) memset(block, 0, whole);
	*raw = block;
	return block;
#else
	char *at = zane_reserve_addresses(bytes + ZANE_CHUNK);
	if (!at) return NULL;
	char *base = (char *)(((uintptr_t)at + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK);
#ifndef _WIN32
	if (base > at) munmap(at, (size_t)(base - at));
	char *end = at + bytes + ZANE_CHUNK;
	if (end > base + bytes) munmap(base + bytes, (size_t)(end - (base + bytes)));
	at = base;
#endif
	*raw = at;
	return base;
#endif
}

/* A reservation `zane_reserve_aligned` made, `bytes` from `base`, given
   back whole. */
void zane_release_addresses(char *raw, char *base, size_t bytes) {
#ifdef _WIN32
	(void)base;
	(void)bytes;
	VirtualFree(raw, 0, MEM_RELEASE);
#elif defined(__wasm__)
	/* `raw` may be null, and the block starts at `base`. */
	(void)raw;
	(void)bytes;
	free(base);
#else
	(void)raw;
	munmap(base, bytes);
#endif
}

/* `bytes` of usable memory from `at` given back to the system, its
   addresses kept: touched again, they read as zero, after a commit on
   Windows. Linux drops the pages with `madvise`. Other POSIX systems, macOS
   among them, may keep a page's contents and its memory through
   `MADV_DONTNEED`, so there a fresh anonymous mapping replaces the range.
   0 when the system refuses. */
int zane_decommit_range(char *at, size_t bytes) {
#ifdef _WIN32
	return VirtualFree(at, bytes, MEM_DECOMMIT) != 0;
#elif defined(__wasm__)
	memset(at, 0, bytes);
	return 1;
#elif defined(__linux__)
	return madvise(at, bytes, MADV_DONTNEED) == 0;
#else
	return mmap(at, bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0) != MAP_FAILED;
#endif
}

/* For a list's reservation of `reserved` bytes from `base`, whose usable
   block grows from `from` bytes to `to`, the runtime asks Linux for huge
   pages once the block reaches 32 MiB, when it is made or as it grows in
   place, unless `ZANE_HUGE=0` is in the program's environment. Below 32 MiB a
   huge page gains a loop little and can cost a list up to half again its
   memory, in the part of its last 2 MiB page it has not touched; from 32 MiB
   it gains x1.2 to x2.1 and costs at most 2 MiB a list
   (docs/experiments/prefetch-reorder, round 10). A list's block never
   shrinks, so a kept reservation a list takes again needs nothing undone; one
   an unbounded pool takes, touched only here and there, is told to leave huge
   pages out (`to` 0). `ZANE_HUGE_MIN=N` moves the threshold to N bytes, for
   measuring. */
#if defined(__linux__) && defined(MADV_HUGEPAGE)
/* Whether to ask, and from what block size, read from the environment once
   by whichever thread first makes a list's large block. */
static int zane_huge_asked;
static size_t zane_huge_least = (size_t)32 << 20;
static pthread_once_t zane_huge_once = PTHREAD_ONCE_INIT;

static void zane_huge_init(void) {
	const char *off = getenv("ZANE_HUGE"), *least = getenv("ZANE_HUGE_MIN");
	size_t n = least ? (size_t)strtoull(least, NULL, 10) : 0;
	if (n) zane_huge_least = n;
	zane_huge_asked = !(off && off[0] == '0');
}
#endif

void zane_huge(char *base, size_t reserved, size_t from, size_t to) {
#if defined(__linux__) && defined(MADV_HUGEPAGE)
	if (pthread_once(&zane_huge_once, zane_huge_init)) zane_broken("reading the huge-page settings");
	if (!zane_huge_asked) return;
	if (from < zane_huge_least && to >= zane_huge_least) madvise(base, reserved, MADV_HUGEPAGE);
	else if (!to) madvise(base, reserved, MADV_NOHUGEPAGE);
#else
	(void)base;
	(void)reserved;
	(void)from;
	(void)to;
#endif
}

/* `bytes` of usable memory from `base`, about to be given back a part at a
   time, kept out of huge pages from here on. Linux's khugepaged may
   otherwise replace a 2 MiB block that still has one page resident by a
   whole huge page, zeros where pages were given back (`max_ptes_none`), so
   what one call gives back returns before the next. It leaves the huge pages
   already there as they are. Asked whatever `ZANE_HUGE` says, since a system
   set to use huge pages everywhere refills ranges the runtime never marked.
   A kernel without huge pages refuses, and has nothing to refill. */
void zane_unhuge(char *base, size_t bytes) {
#if defined(__linux__) && defined(MADV_NOHUGEPAGE)
	madvise(base, bytes, MADV_NOHUGEPAGE);
#else
	(void)base;
	(void)bytes;
#endif
}

/* The system's page size, the unit memory is given back in. Any thread
   may be the first to ask, and each finds the same size. */
size_t zane_system_page;

size_t zane_page_bytes(void) {
	size_t page = __atomic_load_n(&zane_system_page, __ATOMIC_RELAXED);
	if (!page) {
#ifdef _WIN32
		SYSTEM_INFO info;
		GetSystemInfo(&info);
		page = info.dwPageSize;
#else
		page = (size_t)sysconf(_SC_PAGESIZE);
#endif
		__atomic_store_n(&zane_system_page, page, __ATOMIC_RELAXED);
	}
	return page;
}

#if defined(ZANE_FRAME_REFS)
/* Experimental (docs/experiments/goose-comparison): every context's frames
   are in one area, the whole MiBs in the 2 GiB right below the program's
   image, reserved once and taken in order, since a context keeps its
   range. A reference names a frame's slot or one of the program's globals,
   so each is a signed 32-bit distance from the image's start
   (List_handle). The image's start is a symbol its linker defines: the ELF
   header's on Linux, the Mach-O header's on macOS, the PE image's base on
   Windows. */
#include <pthread.h>

#ifdef _WIN32
extern const char __ImageBase;
#define ZANE_IMAGE_START __ImageBase
#elif defined(__APPLE__)
extern const char _mh_execute_header;
#define ZANE_IMAGE_START _mh_execute_header
#else
extern const char __ehdr_start;
#define ZANE_IMAGE_START __ehdr_start
#endif

/* Where the image starts, opaque, so the compiler folds no offset past
   2 GiB into the symbol's relocation. */
static uintptr_t zane_image(void) {
	uintptr_t image = (uintptr_t)&ZANE_IMAGE_START;
	__asm__("" : "+r"(image));
	return image;
}

/* `bytes` of addresses with no access reserved from `at` exactly, or 0
   when any of them are taken. Linux refuses a taken range outright; macOS
   takes the address as a hint, and one that does not hold is given back;
   Windows reserves only at the address given. */
static int zane_reserve_at(uintptr_t at, size_t bytes) {
#ifdef _WIN32
	return VirtualAlloc((void *)at, bytes, MEM_RESERVE, PAGE_NOACCESS) == (void *)at;
#else
	int flags = MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE;
#ifdef MAP_FIXED_NOREPLACE
	flags |= MAP_FIXED_NOREPLACE;
#endif
	void *got = mmap((void *)at, bytes, PROT_NONE, flags, -1, 0);
	if (got == (void *)at) return 1;
	if (got != MAP_FAILED) munmap(got, bytes);
	return 0;
#endif
}

static pthread_mutex_t zane_frames_lock = PTHREAD_MUTEX_INITIALIZER;
static char *zane_frames_next, *zane_frames_end;

static char *zane_frames_take(size_t bytes) {
	bytes = (bytes + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK;
	pthread_mutex_lock(&zane_frames_lock);
	if (!zane_frames_end) {
		uintptr_t image = zane_image(), reach = (uintptr_t)1 << 31;
		/* The whole MiBs in the 2 GiB below the image; or, where a program
		   is loaded too low for that (Valgrind loads one at 1 MiB, and
		   macOS keeps the low 4 GiB unmapped), the first free 512 MiB above
		   it within reach, looked for from the top down, which leaves the
		   addresses right after it to the C heap. */
		uintptr_t low = image > reach ? (image - reach + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK : 0;
		uintptr_t end = image / ZANE_CHUNK * ZANE_CHUNK;
		size_t step = (size_t)64 << 20, part = (size_t)512 << 20;
		uintptr_t top = (image + reach) / ZANE_CHUNK * ZANE_CHUNK - part;
		for (int i = -1; !zane_frames_end && top - (uintptr_t)i * step > image + step; i++) {
			if (i >= 0) {
				low = top - (uintptr_t)i * step;
				end = low + part;
			} else if (!low) {
				continue;
			}
			if (zane_reserve_at(low, (size_t)(end - low))) {
				zane_frames_next = (char *)low;
				zane_frames_end = (char *)end;
			}
		}
		if (!zane_frames_end) zane_broken("the addresses next to the program are taken");
	}
	char *base = NULL;
	if ((size_t)(zane_frames_end - zane_frames_next) >= bytes) {
		base = zane_frames_next;
		zane_frames_next += bytes;
	}
	pthread_mutex_unlock(&zane_frames_lock);
	return base;
}
#endif

#ifdef ZANE_WINDOW
/* Experimental (docs/experiments/goose-comparison): every dynamic chunk is
   carved from the window, one range of addresses within 16 GiB of the
   program's image reserved once, so that a boxed member's block, in a
   chunk or in a context's frames, is its signed distance from the image in
   8-byte units and fits 32 bits (List_handle.encode_box). The window is the
   whole MiBs from 16 GiB to 2 GiB below the image, under the frames; or,
   where a program is loaded too low for that, the largest of 12, 8, 4 or 2
   GiB found free from 4 GiB above it on, at each GiB up to the reach. It
   is reserved as the program's first context reserves its frames
   (zane_reserve), before the program's code runs: macOS places a mapping
   made without an address right above the image, so a list's reservation
   (arena.c) would otherwise take the addresses the window needs. A range
   given back is listed and carved again, first fit; the rest of the window
   is taken in order. */
typedef struct zane_window_range {
	char *base;
	size_t bytes;
	struct zane_window_range *next;
} zane_window_range;

static pthread_mutex_t zane_window_lock = PTHREAD_MUTEX_INITIALIZER;
static char *zane_window_next, *zane_window_end;
static zane_window_range *zane_window_free;

static int zane_window_try(uintptr_t low, uintptr_t end) {
	if (!zane_reserve_at(low, (size_t)(end - low))) return 0;
	zane_window_next = (char *)low;
	zane_window_end = (char *)end;
	return 1;
}

/* The window reserved, once. */
static void zane_window_open(void) {
	pthread_mutex_lock(&zane_window_lock);
	if (!zane_window_end) {
		uintptr_t image = zane_image(), gib = (uintptr_t)1 << 30;
		uintptr_t reach = 16 * gib;
		if (image > reach + ZANE_CHUNK)
			zane_window_try((image - reach + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK,
			                (image - 2 * gib) / ZANE_CHUNK * ZANE_CHUNK);
		uintptr_t above = (image + 4 * gib + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK;
		for (uintptr_t size = 12 * gib; !zane_window_end && size >= 2 * gib; size -= 2 * gib)
			for (uintptr_t low = above; !zane_window_end && low + size <= image + reach; low += gib)
				zane_window_try(low, low + size);
		if (!zane_window_end) zane_broken("the addresses near the program are taken");
	}
	pthread_mutex_unlock(&zane_window_lock);
}

char *zane_window_take(size_t bytes) {
	bytes = (bytes + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK;
	pthread_mutex_lock(&zane_window_lock);
	char *base = NULL;
	for (zane_window_range **at = &zane_window_free; *at; at = &(*at)->next) {
		zane_window_range *r = *at;
		if (r->bytes < bytes) continue;
		base = r->base;
		r->base += bytes;
		r->bytes -= bytes;
		if (!r->bytes) {
			*at = r->next;
			free(r);
		}
		break;
	}
	if (!base && (size_t)(zane_window_end - zane_window_next) >= bytes) {
		base = zane_window_next;
		zane_window_next += bytes;
	}
	pthread_mutex_unlock(&zane_window_lock);
	return base;
}

/* A range's memory goes back to the system and its addresses stay the
   window's, with no access: replaced by a fresh reservation on POSIX,
   decommitted on Windows. */
void zane_window_give(char *base, size_t bytes) {
	bytes = (bytes + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK;
#ifdef _WIN32
	VirtualFree(base, bytes, MEM_DECOMMIT);
#else
	mmap(base, bytes, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE | MAP_FIXED, -1, 0);
#endif
	zane_window_range *r = malloc(sizeof *r);
	if (!r) return;
	pthread_mutex_lock(&zane_window_lock);
	*r = (zane_window_range){ base, bytes, zane_window_free };
	zane_window_free = r;
	pthread_mutex_unlock(&zane_window_lock);
}
#endif

_Noreturn static void zane_commit_failed(void);

/* Whether the program runs under Valgrind, asked with Valgrind's client
   request RUNNING_ON_VALGRIND (valgrind.h, request 0x1001): a sequence of
   rotations that leaves its register as it was, then a no-op that Valgrind
   recognizes and answers in place of the default, 0. Run natively, it is
   those no-ops and answers 0. Only the processors Valgrind runs Zane's
   targets on ask; elsewhere the answer is 0. */
static int zane_under_valgrind(void) {
	volatile unsigned long request[6] = { 0x1001, 0, 0, 0, 0, 0 };
	unsigned long answer = 0;
#if defined(__linux__) && defined(__x86_64__)
	__asm__ volatile("rolq $3, %%rdi; rolq $13, %%rdi\n\t"
	                 "rolq $61, %%rdi; rolq $51, %%rdi\n\t"
	                 "xchgq %%rbx, %%rbx"
	                 : "=d"(answer)
	                 : "a"(&request[0]), "0"(answer)
	                 : "cc", "memory");
#elif defined(__linux__) && defined(__aarch64__)
	__asm__ volatile("mov x3, %1\n\t"
	                 "mov x4, %2\n\t"
	                 "ror x12, x12, #3; ror x12, x12, #13\n\t"
	                 "ror x12, x12, #51; ror x12, x12, #61\n\t"
	                 "orr x10, x10, x10\n\t"
	                 "mov %0, x3"
	                 : "=r"(answer)
	                 : "r"(answer), "r"(&request[0])
	                 : "cc", "memory", "x3", "x4");
#else
	(void)request;
#endif
	return answer != 0;
}

/* `size` bytes of the range, and its guard, so each MiB of it is the
   context's alone in the chunk map. With the window, the first context
   reserves that too.

   Under Valgrind the whole range is usable from the start, and no access
   to it faults. A fault the handler makes good runs its access again with
   the registers the handler was given, and Valgrind gives a handler only
   the registers its translated code last wrote back: an address computed
   just before the access may be an older value, and the access runs again
   at that address instead. So the program would write to a wrong address
   (LangArena's Maze tests crashed, and its Graph::BFS summed
   wrong). The guard still faults, to stop the program, which never runs
   an access again. The pages still take memory only where touched; only
   a system with strict overcommit charges the run for the whole range. */
void zane_reserve(zane_context *c, int64_t size) {
	size_t total = (size_t)size + ZANE_GUARD;
#if defined(ZANE_FRAME_REFS)
	char *base = zane_frames_take(total);
#ifdef ZANE_WINDOW
	zane_window_open();
#endif
#else
	char *raw;
	char *base = zane_reserve_aligned(total, &raw);
#endif
	if (!base) zane_broken("out of addresses for a context's frames");
	c->base = c->frontier = c->committed = base;
	if (zane_under_valgrind()) {
		if (!zane_commit_range(base, (size_t)size)) zane_commit_failed();
		c->committed = base + size;
	}
#ifdef __wasm__
	c->committed = base + size;
#endif
	c->limit = base + size;
	c->size = size;
	c->top = NULL;
}

/* Every page from the usable end up to the step that holds `at` is made
   usable. Two threads may do this at once for one context -- a spawned
   call writing to a slot of the context that spawned it -- and making a
   page usable twice is harmless, so the larger end is kept. An access below
   the usable end faulted while another thread was moving that end, and
   can run again. */
static int zane_commit(zane_context *c, char *at) {
	char *from = __atomic_load_n(&c->committed, __ATOMIC_ACQUIRE);
	if (at < from) return 1;
	size_t steps = (size_t)(at - c->base) / ZANE_STEP + 1;
	char *to = c->base + steps * ZANE_STEP;
	if (to > c->limit) to = c->limit;
	if (!zane_commit_range(from, (size_t)(to - from))) return 0;
	char *seen = from;
	while (seen < to &&
	       !__atomic_compare_exchange_n(&c->committed, &seen, to, 0, __ATOMIC_RELEASE, __ATOMIC_ACQUIRE))
		;
	return 1;
}

/* The program stops with an error, and status 1, as it does for an index
   out of range: the error is the program's, not the compiler's. It may run
   in the fault handler, so the error is formatted by hand and written with
   one call, after what the program printed is flushed the way the handler
   may (main.c). The process ends at once, without running any library's
   destructor, as `_exit` ends it elsewhere: on Windows `ExitProcess` would
   run a library's destructor (main.c), whose flush waits forever for the
   output buffer the stop already holds, so the stop calls `TerminateProcess`
   instead. On Windows the error goes to the stderr handle with `WriteFile`,
   so stderr receives the bytes the runtime formatted: a library's
   descriptor 2 stays in text mode, since only a program's `main` sets it to
   binary (main.c), and `_write` would write each `\n` as `\r\n`. */
static char *zane_append(char *at, const char *text) {
	while (*text) *at++ = *text++;
	return at;
}

_Noreturn static void zane_stop(const char *text, char *end) {
	zane_flush_output_in_fault();
#ifdef _WIN32
	DWORD written;
	WriteFile(GetStdHandle(STD_ERROR_HANDLE), text, (DWORD)(end - text), &written, NULL);
	TerminateProcess(GetCurrentProcess(), 1);
	/* TerminateProcess on the calling process does not return. */
	for (;;) Sleep(INFINITE);
#else
	ssize_t written = write(2, text, (size_t)(end - text));
	(void)written;
	_exit(1);
#endif
}

/* The address is in a reserved range, but the system cannot back the
   touched step. Raising the range's bound would not make memory available. */
_Noreturn static void zane_commit_failed(void) {
	char text[96], *at = zane_append(text, "out of memory: cannot commit a context's fixed-size region\n");
	zane_stop(text, at);
}

/* The program's calls nest deeper than its thread's machine stack holds. */
_Noreturn static void zane_stack_full(void) {
	char text[64], *at = zane_append(text, "recursion too deep: the machine stack is full\n");
	zane_stop(text, at);
}

/* The program's scopes nest deeper than its range holds: the error names
   the range that is full and the manifest field that sets its size. */
_Noreturn void zane_too_deep_in(zane_context *c) {
	char text[256], digits[24], *at = text;
	/* A host's call of an exported lambda is bounded by `fixed-region`, as
	   the main context is (memory.md §3.7). */
	int main_context = c->id == 0 || c->host;
	at = zane_append(at, "scopes nested too deep: ");
	at = zane_append(at, c->host ? "a host call's" : main_context ? "the main context's" : "a spawned call's");
	at = zane_append(at, " fixed-size region of ");
	int64_t mib = c->size / ZANE_CHUNK;
	int n = 0;
	do digits[n++] = (char)('0' + mib % 10); while ((mib /= 10) > 0);
	while (n > 0) *at++ = digits[--n];
	at = zane_append(at, " MiB is full; raise `");
	at = zane_append(at, main_context ? "fixed-region" : "spawned-fixed-region");
	at = zane_append(at, "` in zane.coda\n");
	zane_stop(text, at);
}

/* A frame larger than the guard, which emitted code checks before it
   places it, does not fit. */
void zane_too_deep(void) { zane_too_deep_in(zane_self); }

/* How the runtime handles a fault at `at`: 1 when the access can run again,
   since the step it touched is usable now. One in a guard stops the
   program. Any other is not the runtime's: 0. */
static int zane_fault_at(char *at) {
	uintptr_t entry = zane_page_entry(at);
	if (!(entry & 1)) return 0;
	zane_context *c = (zane_context *)(entry & ~(uintptr_t)1);
	if (at < c->base || at >= c->limit + ZANE_GUARD) return 0;
	if (at >= c->limit) zane_too_deep_in(c);
	if (!zane_commit(c, at)) zane_commit_failed();
	return 1;
}

#ifdef _WIN32

/* Windows raises its own exception for a full machine stack, and leaves the
   handler the room each thread asks for here to run in. */
void zane_thread_start(void) {
	ULONG room = 64 * 1024;
	SetThreadStackGuarantee(&room);
}

static LONG CALLBACK zane_fault(EXCEPTION_POINTERS *e) {
	if (e->ExceptionRecord->ExceptionCode == EXCEPTION_STACK_OVERFLOW) zane_stack_full();
	if (e->ExceptionRecord->ExceptionCode != EXCEPTION_ACCESS_VIOLATION ||
	    e->ExceptionRecord->NumberParameters < 2)
		return EXCEPTION_CONTINUE_SEARCH;
	char *at = (char *)e->ExceptionRecord->ExceptionInformation[1];
	return zane_fault_at(at) ? EXCEPTION_CONTINUE_EXECUTION : EXCEPTION_CONTINUE_SEARCH;
}

void zane_thread_stop(void) {}

void zane_regions_start(void) {
	if (!AddVectoredExceptionHandler(1, zane_fault)) zane_broken("no handler for faults");
}

#elif defined(__wasm__)

/* WebAssembly has no handler for faults: an access outside the linear memory
   and a full machine stack each end the program in its host. So nothing
   stops a frame that runs past its context's range by less than the guard
   after it (docs/design/lowering.md §7). */
void zane_thread_start(void) {}
void zane_thread_stop(void) {}
void zane_regions_start(void) {
	(void)zane_stack_full;
	(void)zane_fault_at;
}

#else

enum { ZANE_SIGNAL_STACK = 64 * 1024 };

/* What the fault handler needs of a thread that runs the program's code: the
   lowest address of its machine stack, and the stack the handler runs on,
   since a fault from a full machine stack leaves none to run on. Each thread
   takes a record before it runs the code, keeping the alternate stack it had,
   which C may have set. No record is freed: another thread takes one that a
   thread gave back.

   A thread finds its record in the list by its own identity, not through a
   thread-local variable. The first read of one of a dynamic library's may
   allocate (docs/design/ffi.md ffi-F21), and the handler also runs for faults
   of a host's threads that never ran the library's code: one inside `malloc`
   would then wait forever for the lock its own thread holds. */
typedef struct zane_signal_record {
	struct zane_signal_record *next;
	int state; /* free, claimed by a thread that fills it in, or that thread's */
	pthread_t thread;
	char *low;
	stack_t prior;
	char stack[ZANE_SIGNAL_STACK];
} zane_signal_record;

enum { ZANE_RECORD_FREE, ZANE_RECORD_CLAIMED, ZANE_RECORD_HELD };

static zane_signal_record *zane_signal_records;

/* This thread's record, or NULL while it runs none of the program's code. A
   record held by this thread cannot change here, and one that another thread
   claims meanwhile never names this one. */
static zane_signal_record *zane_own_record(void) {
	pthread_t self = pthread_self();
	zane_signal_record *r = __atomic_load_n(&zane_signal_records, __ATOMIC_ACQUIRE);
	for (; r; r = r->next)
		if (__atomic_load_n(&r->state, __ATOMIC_ACQUIRE) == ZANE_RECORD_HELD &&
		    pthread_equal(__atomic_load_n(&r->thread, __ATOMIC_RELAXED), self))
			return r;
	return NULL;
}

static zane_signal_record *zane_claim_record(void) {
	zane_signal_record *r = __atomic_load_n(&zane_signal_records, __ATOMIC_ACQUIRE);
	for (; r; r = r->next) {
		int state = ZANE_RECORD_FREE;
		if (__atomic_compare_exchange_n(&r->state, &state, ZANE_RECORD_CLAIMED, 0, __ATOMIC_ACQUIRE, __ATOMIC_RELAXED))
			return r;
	}
	r = malloc(sizeof *r);
	if (!r) zane_broken("no stack for the fault handler");
	r->state = ZANE_RECORD_CLAIMED;
	r->next = __atomic_load_n(&zane_signal_records, __ATOMIC_RELAXED);
	while (!__atomic_compare_exchange_n(&zane_signal_records, &r->next, r, 0, __ATOMIC_RELEASE, __ATOMIC_RELAXED)) {}
	return r;
}

void zane_thread_start(void) {
	zane_signal_record *r = zane_claim_record();
	r->low = NULL;
#ifdef __APPLE__
	pthread_t self = pthread_self();
	r->low = (char *)pthread_get_stackaddr_np(self) - pthread_get_stacksize_np(self);
#else
	pthread_attr_t attributes;
	void *low;
	size_t size;
	if (pthread_getattr_np(pthread_self(), &attributes) == 0) {
		if (pthread_attr_getstack(&attributes, &low, &size) == 0) r->low = low;
		pthread_attr_destroy(&attributes);
	}
#endif
	stack_t alternate = { .ss_sp = r->stack, .ss_size = ZANE_SIGNAL_STACK, .ss_flags = 0 };
	if (sigaltstack(&alternate, &r->prior) != 0) zane_broken("no stack for the fault handler");
	__atomic_store_n(&r->thread, pthread_self(), __ATOMIC_RELAXED);
	__atomic_store_n(&r->state, ZANE_RECORD_HELD, __ATOMIC_RELEASE);
}

/* A thread that stops running the program's code, a pool worker past the
   pool's target or a thread C made returning from a function value, gives
   back its record and gets its earlier signal stack back. */
void zane_thread_stop(void) {
	zane_signal_record *r = zane_own_record();
	if (!r) zane_broken("a thread stopped that did not start");
	stack_t prior = r->prior;
	prior.ss_flags &= SS_DISABLE;
	sigaltstack(&prior, NULL);
	__atomic_store_n(&r->state, ZANE_RECORD_FREE, __ATOMIC_RELEASE);
}

/* Whether a fault at `at` is past the end of this thread's machine stack:
   in the guard below it, or the last few pages above. */
static int zane_stack_fault(char *at) {
	zane_signal_record *r = zane_own_record();
	return r && r->low && at < r->low + 64 * 1024 && at + ZANE_CHUNK >= r->low;
}

/* The handlers that were there before, for the faults that are not the
   runtime's. A protection fault is SIGSEGV on Linux, and SIGBUS on some
   systems, macOS among them. */
static struct sigaction zane_before[2];

static void zane_fault(int signal, siginfo_t *info, void *context) {
	if (zane_fault_at(info->si_addr)) return;
	if (zane_stack_fault(info->si_addr)) zane_stack_full();
	struct sigaction *before = &zane_before[signal == SIGBUS];
	if ((before->sa_flags & SA_SIGINFO) && before->sa_sigaction) {
		before->sa_sigaction(signal, info, context);
	} else if (before->sa_handler != SIG_DFL && before->sa_handler != SIG_IGN) {
		before->sa_handler(signal);
	} else {
		/* The access runs again and faults with the default action. */
		struct sigaction plain = { 0 };
		plain.sa_handler = SIG_DFL;
		sigemptyset(&plain.sa_mask);
		sigaction(signal, &plain, NULL);
	}
}

/* A child that C forks has the thread that forked, but macOS gives it no
   alternate stack: the handler for a full machine stack would have nowhere
   to run, and the system would stop the child with SIGILL. The child takes
   the forking thread's again, which fork copied with the rest of memory. */
static void zane_after_fork(void) {
	zane_signal_record *r = zane_own_record();
	if (!r) return;
	stack_t alternate = { .ss_sp = r->stack, .ss_size = ZANE_SIGNAL_STACK, .ss_flags = 0 };
	sigaltstack(&alternate, NULL);
}

void zane_regions_start(void) {
	if (pthread_atfork(NULL, NULL, zane_after_fork) != 0) zane_broken("no handler for a forked child");
	struct sigaction handler = { 0 };
	handler.sa_sigaction = zane_fault;
	handler.sa_flags = SA_SIGINFO | SA_ONSTACK;
	sigemptyset(&handler.sa_mask);
	if (sigaction(SIGSEGV, &handler, &zane_before[0]) != 0 || sigaction(SIGBUS, &handler, &zane_before[1]) != 0)
		zane_broken("no handler for faults");
}

#endif
