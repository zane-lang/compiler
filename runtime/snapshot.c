/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

/* ---------------------------------------------------------------------- */
/* Snapshots (concurrency.md §4.4, docs/design/lowering.md §9)                   */
/* ---------------------------------------------------------------------- */

/* A spawned `mut` call whose subject is reached through an owner works on a
   copy of its own, and writes it back when it returns. A write-back counts
   itself begun, replaces the bytes, and counts itself done. A value reached
   through an owner that is 8 bytes aligned to 8 is read in one access,
   which the write-back never tears. Any other is read here: its bytes are taken when every write-back begun is done, and
   kept when none began while they were read. */
static uint64_t zane_begun, zane_done;

/* A read of `size` bytes that tolerates a write-back mid-way: a word at a
   time where both ends allow it, as atomics, so the copy is torn only where
   the version check retries it. */
static void zane_racy_load(char *to, const char *from, int64_t size) {
	int64_t i = 0;
	if (((uintptr_t)to | (uintptr_t)from) % 8 == 0)
		for (; i + 8 <= size; i += 8)
			*(uint64_t *)(to + i) = __atomic_load_n((const uint64_t *)(from + i), __ATOMIC_RELAXED);
	for (; i < size; i++) to[i] = __atomic_load_n(from + i, __ATOMIC_RELAXED);
}

/* A write-back's bytes, each piece stored in one atomic access of the
   widest width, up to 8, that its address is aligned to and the rest of the
   value holds; the source is the spawned call's own copy, read plainly. Two
   aligned pieces of power-of-two widths either nest or do not meet, so every
   naturally aligned 1, 2, 4 or 8 bytes of the value is written by a single
   store, and a reader that loads it in one access is never torn. Emitted
   code reads an 8-byte value aligned to 8 that way, without the version
   check: it is exactly one piece, whatever value around it is written back. */
static void zane_racy_store(char *to, const char *from, int64_t size) {
	for (int64_t i = 0; i < size;) {
		uintptr_t at = (uintptr_t)(to + i);
		int64_t left = size - i;
		if (at % 8 == 0 && left >= 8) {
			uint64_t w;
			memcpy(&w, from + i, 8);
			__atomic_store_n((uint64_t *)(to + i), w, __ATOMIC_RELAXED);
			i += 8;
		} else if (at % 4 == 0 && left >= 4) {
			uint32_t w;
			memcpy(&w, from + i, 4);
			__atomic_store_n((uint32_t *)(to + i), w, __ATOMIC_RELAXED);
			i += 4;
		} else if (at % 2 == 0 && left >= 2) {
			uint16_t w;
			memcpy(&w, from + i, 2);
			__atomic_store_n((uint16_t *)(to + i), w, __ATOMIC_RELAXED);
			i += 2;
		} else {
			__atomic_store_n(to + i, from[i], __ATOMIC_RELAXED);
			i += 1;
		}
	}
}

/* A coherent copy of the `size` bytes at `from` into `out`. The blocks
   they name stay as they are while it is read: a write-back retires the
   blocks it replaces rather than returning them. */
void zane_snapshot(char *out, const char *from, int64_t size) {
	for (;;) {
		uint64_t done = __atomic_load_n(&zane_done, __ATOMIC_ACQUIRE);
		uint64_t begun = __atomic_load_n(&zane_begun, __ATOMIC_ACQUIRE);
		if (begun != done) {
			sched_yield();
			continue;
		}
		zane_racy_load(out, from, size);
		__atomic_thread_fence(__ATOMIC_ACQUIRE);
		if (__atomic_load_n(&zane_begun, __ATOMIC_RELAXED) == begun) return;
	}
}

/* The copy a spawned call worked on replaces its subject at `at`. What the
   copy owns moves into the subject's region first. What the subject owned
   is never returned, since a reader may still be following it: it stays
   where it is until its region drains, and is retired there when drains
   are checked. */
void zane_writeback(char *at, char *copy, int64_t size, const zane_type *type) {
	/* A spawned call's copy in a subject region is written back when the
	   call is joined, on the joining thread (zane_islands_home). */
	uintptr_t entry = zane_page_entry(copy);
	zane_mark *own = entry && !(entry & 1) ? (zane_mark *)entry : NULL;
	if (own && zane_is_island(own) && own->context != zane_self) {
		((zane_island *)own)->target = at;
		return;
	}
	if (type) {
		zane_mark *region = zane_region_at(at);
		zane_move(copy, type, region, 0);
		if (zane_checking) {
			zane_retired *r = (zane_retired *)zane_alloc(region, (int64_t)sizeof *r + size, 8);
			memcpy(r + 1, at, (size_t)size);
			r->type = type;
			r->size = size;
			zane_check_region(region);
			r->next = region->retired;
			region->retired = r;
		}
	}
	zane_publish(at, copy, size);
}

/* The `size` bytes at `copy` replace those at `at` under the write-back
   count, so a snapshot taken meanwhile is retried. */
void zane_publish(char *at, const char *copy, int64_t size) {
	__atomic_fetch_add(&zane_begun, 1, __ATOMIC_RELAXED);
	__atomic_thread_fence(__ATOMIC_RELEASE);
	zane_racy_store(at, copy, size);
	__atomic_fetch_add(&zane_done, 1, __ATOMIC_RELEASE);
}

/* ---- Replacing a value under its readers ------------------------------- */

/* A place whose writer works on a copy and replaces the place whole, while
   readers copy it: a C-held object (held.c) and a worker pool's state and
   elements (workers.c). A reader counts itself in `readers[epoch % 2]`
   while it follows the value's blocks. A replacement puts the value it
   replaces on `replaced[epoch % 2]`; when no reader is counted in the
   epoch before, which no new reader enters, it first returns what that
   epoch replaced and then advances the epoch, so the list and the counter
   it reuses are empty. Otherwise it leaves the epoch as it is, and a later
   replacement returns the older list. Neither side waits for the other: a
   reader counts itself again only when the writer advanced the epoch
   between its read of the epoch and its count. */
int64_t zane_epoch_enter(zane_epochs *g) {
	for (;;) {
		uint64_t e = __atomic_load_n(&g->epoch, __ATOMIC_SEQ_CST);
		__atomic_fetch_add(&g->readers[e % 2], 1, __ATOMIC_SEQ_CST);
		if (__atomic_load_n(&g->epoch, __ATOMIC_SEQ_CST) == e) return (int64_t)(e % 2);
		__atomic_fetch_sub(&g->readers[e % 2], 1, __ATOMIC_SEQ_CST);
	}
}

/* The reader is done, and follows no block of the value any more. */
void zane_epoch_leave(zane_epochs *g, int64_t side) { __atomic_fetch_sub(&g->readers[side], 1, __ATOMIC_RELEASE); }

/* The values on `list` end, in the writer's region. Each foreign handle
   they hold is also held by their replacements, since a copy shares a
   handle's C object, so no handle is released. */
static void zane_replaced_free(zane_replaced **list) {
	zane_handle_jobs replaced;
	zane_handle_jobs_begin(&replaced);
	while (*list) {
		zane_replaced *r = *list;
		*list = r->next;
		zane_end(r->value, r->type);
		free(r);
	}
	zane_handle_jobs_drop(&replaced);
}

/* The copy at `copy`, `size` bytes of `type`, replaces the value at `at`
   in one publishing store, which a snapshot taken meanwhile retries. The
   copy's blocks are already in the writer's region, and the value it
   replaces is kept until no reader can follow its blocks. A value of a
   type that owns no block is simply written over. */
void zane_epoch_replace(zane_epochs *g, char *at, const char *copy, int64_t size, const zane_type *type) {
	uint64_t e = __atomic_load_n(&g->epoch, __ATOMIC_SEQ_CST);
	int quiet = __atomic_load_n(&g->readers[(e + 1) % 2], __ATOMIC_SEQ_CST) == 0;
	if (quiet) zane_replaced_free(&g->replaced[(e + 1) % 2]);
	if (type) {
		zane_replaced *r = malloc(sizeof *r + (size_t)size);
		if (!r) zane_broken("out of memory for a value a reader may follow");
		r->type = type;
		memcpy(r->value, at, (size_t)size);
		r->next = g->replaced[e % 2];
		g->replaced[e % 2] = r;
	}
	zane_publish(at, copy, size);
	if (quiet) __atomic_store_n(&g->epoch, e + 1, __ATOMIC_SEQ_CST);
}

/* Every value kept ends, once no reader is left. */
void zane_epoch_end(zane_epochs *g) {
	zane_replaced_free(&g->replaced[0]);
	zane_replaced_free(&g->replaced[1]);
}

/* A checked drain: what the region's values and retired values own is
   returned, block by block, and by then no block is out in the region,
   since every one has an owner in the scope or has moved out with it. A
   retired value's foreign handles are the value's that replaced it, so
   they are not released. */
static void zane_end_held(zane_mark *m) {
	zane_handle_jobs handles;
	zane_handle_jobs_begin(&handles);
	while (m->held) {
		zane_held *h = m->held;
		m->held = h->next;
		zane_end(h->slot, h->type);
		free(h);
	}
	zane_handle_jobs_end(&handles);
}

static void zane_check(zane_mark *m) {
	zane_end_held(m);
	zane_handle_jobs replaced;
	zane_handle_jobs_begin(&replaced);
	while (m->retired) {
		zane_retired *r = m->retired;
		m->retired = r->next;
		zane_end((char *)(r + 1), r->type);
		zane_free((char *)r, (int64_t)sizeof *r + r->size, 8);
	}
	zane_handle_jobs_drop(&replaced);
#ifndef ZANE_BUMP_REGIONS
	if (m->heap.live != 0) zane_broken("a dynamic block outlived its owner");
#endif
}

/* What a drain ends: everything a checked drain returns, and otherwise
   each foreign handle its scope holds, whose free functions run after the
   scope's other ends, by descending stamp (spec ffi.md §4.2). */
static void zane_drain_values(zane_mark *m) {
	if (zane_checking) zane_check(m);
	else if (m->held) zane_end_held(m);
}

/* A context whose call is over, back in the pool: the result took its
   blocks home, and its first scope's region goes as any scope's does. */
void zane_context_release(zane_context *c) {
	zane_mark *m = c->top;
	if (!m || m->outer) zane_broken("a spawned call ended with a scope open");
	zane_drain_values(m);
	zane_islands_drained(c, m);
	zane_unmap(m);
	c->top = NULL;
	c->frontier = c->base;
	zane_give_spares(c);
	pthread_mutex_lock(&zane_memory);
	zane_context **idle = c->host ? &zane_idle_hosts : &zane_idle;
	c->next = *idle;
	*idle = c;
	pthread_mutex_unlock(&zane_memory);
}

/* A thread the program did not start, one C made, that calls a function
   value (docs/design/ffi.md ffi-F11), or a host's thread that calls an export
   of a dynamic library (packages.md §8.1), runs it in a context of its own, made
   when the call comes in and back in the pool once it returns: the result
   C takes holds no block. The adapter calls these only when the thread
   has no context, so they stay out of it, cold. */
/* Set by an exported lambda's C function while it calls the lambda's
   adapter (docs/design/ffi.md ffi-F20): a host's call gets a context whose
   range is `fixed-region`, which bounds each host call (memory.md §3.7). */
_Thread_local int zane_host_call;

__attribute__((cold, noinline)) void zane_callback_attach(void) {
	zane_thread_start();
	zane_self = zane_host_call ? zane_host_context_new() : zane_context_new();
	zane_self->in = (zane_origin){ NULL, NULL, !zane_host_call };
	zane_scope_enter(0);
}

__attribute__((cold, noinline)) void zane_callback_detach(void) {
#ifdef ZANE_LIBRARY
	/* A dynamic library's host call (packages.md §8.1) writes what it
	   printed before it returns, so the library's output and the host's
	   own reach the terminal in the order they were made. */
	zane_flush_output();
#endif
	zane_context_release(zane_self);
	zane_self = NULL;
	zane_workers_thread_stop();
	zane_thread_stop();
}

/* Waiting for a call (§3.2): one no thread has taken yet runs here, and one
   running elsewhere is waited for. Its result then comes home, once. */
static void zane_join_task(zane_task *t) {
	if (t->owner != zane_self) zane_broken("a spawned call joined outside its context");
	if (zane_state(t) == ZANE_JOINED) return;
	zane_deque *d = zane_deque_at(t->deque);
	pthread_mutex_lock(&d->lock);
	int mine = zane_state(t) == ZANE_QUEUED;
	if (mine) zane_unlink(d, t);
	pthread_mutex_unlock(&d->lock);
	/* A call run here is waited for as one run elsewhere is, so that a
	   cycle of waits through it is found (value.c). A finished call is
	   on no cycle, and its join does not wait. */
	int waits = mine || zane_state(t) != ZANE_DONE;
	if (waits) zane_wait_for(NULL, t);
	if (mine) zane_run(t);
	/* A pool thread that waits for a call running elsewhere has a
	   stand-in meanwhile (§3.4). */
	int began = !mine && zane_state(t) != ZANE_DONE ? zane_block_begin() : 0;
	pthread_mutex_lock(&zane_pool);
	while (zane_state(t) != ZANE_DONE) pthread_cond_wait(&zane_finished, &zane_pool);
	zane_set_state(t, ZANE_JOINED);
	pthread_mutex_unlock(&zane_pool);
	zane_block_end(began);
	if (waits) zane_waited();
	/* The call's context is this thread's until it is back in the pool. The
	   result comes home first: what it owns may be in the call's subject
	   region, such as an element it took from its subject, and moves out
	   before that region's chunks can be given back. */
	zane_context *joining = zane_joining;
	zane_joining = t->context;
	if (t->size) {
		memcpy(t->dest, t->frame, (size_t)t->size);
		zane_move(t->dest, t->type, zane_region_at(t->dest), 0);
	}
	zane_islands_home(t);
	zane_context_release(t->context);
	zane_joining = joining;
	t->owner->shared--;
	zane_reopen();
}

/* A read of what a spawned call returns. */
void zane_join(char *frame) { zane_join_task((zane_task *)frame - 1); }

/* A scope ends: as the water tower has it (§4.1), it waits for every call
   it spawned, and each result comes home. Then both its regions are
   released together, in bulk (memory.md §3.2). Nothing that outlives the
   scope owns a block in them, since an escape moves its blocks out first
   (§3.5), so every block still there dies with the scope, and none is
   walked or returned on its own, unless drains are checked; only a value
   holding a foreign handle is ended, since C frees its object. Its frame
   goes with it: the next frame starts at its record. Emitted code does all
   of this inline for a scope that spawned nothing, has no dynamic chunk
   holds no foreign handle and keeps no local's subject region, while
   drains are not checked. */
void zane_scope_drain(zane_mark *m) {
	zane_context *c = zane_self;
	if (m != c->top || !m->outer) zane_broken("a scope drained out of order");
	for (zane_task *t = m->tasks; t; t = t->next) zane_join_task(t);
	zane_drain_values(m);
	zane_islands_drained(c, m);
	zane_unmap(m);
	c->top = m->outer;
	c->frontier = (char *)m;
	zane_reopen();
}
