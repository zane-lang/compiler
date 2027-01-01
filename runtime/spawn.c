/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

#include <errno.h>
#include <time.h>
#ifdef _WIN32
#include <windows.h>
#endif

/* ---------------------------------------------------------------------- */
/* Spawned calls (concurrency.md §3–4, docs/design/lowering.md §9)               */
/* ---------------------------------------------------------------------- */

int zane_state(zane_task *t) { return __atomic_load_n(&t->state, __ATOMIC_ACQUIRE); }
void zane_set_state(zane_task *t, int s) {
	__atomic_store_n(&t->state, s, __ATOMIC_RELEASE);
}

/* The first block of deques, which holds the program thread's: the pool
   makes the others as it grows past it. */
static zane_deque zane_first_deques[ZANE_DEQUE_BLOCK];
zane_deque *zane_deque_blocks[ZANE_DEQUE_BLOCKS] = { zane_first_deques };
static int64_t zane_slots = 1;              /* deques made, the first included */
static _Thread_local int64_t zane_mine;     /* this thread's deque, or the first */

/* The pool's threads, started with the first spawn or the first job of a
   worker pool (zane_pool_wake). It keeps `wanted` of them, one per
   processor until the program sets a number, and a thread over that number
   leaves when it next finds no work. `queued` counts the calls in every
   deque, and a thread sleeps only while there are none and no worker
   pool's job is queued (`zane_jobs`, workers.c); while a pool's worker
   waits on a timer, it sleeps no longer than the next deadline. */
pthread_mutex_t zane_pool = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t zane_waiting = PTHREAD_COND_INITIALIZER;
pthread_cond_t zane_finished = PTHREAD_COND_INITIALIZER;
static int zane_started;
int64_t zane_threads, zane_wanted, zane_queued;
/* The pool's threads that wait: in a join of a call running elsewhere, in
   a `register`'s wait for its event source, for a constant another thread
   is making, for an access's turn, or for a worker pool to finish. The pool keeps a thread more
   for each, however many there are, so a wait holds back only the caller
   of the waiting call (concurrency.md §3.4). */
static int64_t zane_blocked;

/* Whether the pool is stopping, as a process that loaded a dynamic
   library ends: it then keeps no thread (zane_pool_stop). */
static int zane_stopping;

/* How many threads the pool keeps now. A WebAssembly program has one thread,
   so there the pool keeps none, and a spawned call runs when it is joined. */
#ifdef __wasm__
static int64_t zane_target(void) { return 0; }
#else
static int64_t zane_target(void) { return zane_stopping ? 0 : zane_wanted + zane_blocked; }
#endif

/* A queued call taken out of its deque to run; the deque's lock is held.
   It leaves the count as it leaves the deque, so a thread that reads a
   count above zero finds a call to take. */
void zane_unlink(zane_deque *d, zane_task *t) {
	if (t->before) t->before->after = t->after;
	else d->first = t->after;
	if (t->after) t->after->before = t->before;
	else d->last = t->before;
	t->before = t->after = NULL;
	__atomic_sub_fetch(&zane_queued, 1, __ATOMIC_RELAXED);
	zane_set_state(t, ZANE_RUNNING);
}

/* The newest call in a deque, or its oldest. */
static zane_task *zane_pop(zane_deque *d, int newest) {
	pthread_mutex_lock(&d->lock);
	zane_task *t = newest ? d->last : d->first;
	if (t) zane_unlink(d, t);
	pthread_mutex_unlock(&d->lock);
	return t;
}

/* Work for this thread: its own newest call, or another deque's oldest. */
static zane_task *zane_find(void) {
	zane_task *t = zane_mine ? zane_pop(zane_deque_at(zane_mine), 1) : NULL;
	int64_t slots = __atomic_load_n(&zane_slots, __ATOMIC_ACQUIRE);
	for (int64_t k = 1; !t && k <= slots; k++) {
		int64_t i = (zane_mine + k) % slots;
		if (i != zane_mine || !zane_mine) t = zane_pop(zane_deque_at(i), 0);
	}
	return t;
}

/* A call run on this thread, in a context of its own whose first scope
   holds its result's blocks until the result comes home. */
void zane_run(zane_task *t) {
	zane_context *outer = zane_self;
	zane_context *c = zane_context_new();
	/* A call spawned from a pool's work publishes to that pool. */
	c->in = (zane_origin){ t->within, t->owner->in.workers, t->owner->in.adrift };
	/* A joiner following its wait reads the context from here (value.c). */
	__atomic_store_n(&t->context, c, __ATOMIC_RELEASE);
	zane_context *joining = zane_joining;
	zane_joining = NULL;
	zane_self = c;
	zane_scope_enter(0);
	t->run(t->frame);
	zane_self = outer;
	zane_joining = joining;
	zane_reopen();
	pthread_mutex_lock(&zane_pool);
	zane_set_state(t, ZANE_DONE);
	pthread_cond_broadcast(&zane_finished);
	pthread_mutex_unlock(&zane_pool);
}

/* A pool thread takes over a deque no thread keeps, or a new one, in a
   new block when the last is full; the pool's lock is held. A new block
   is in place before the count that reaches it is published. */
static int64_t zane_keep(void) {
	for (int64_t i = 1; i < zane_slots; i++) {
		zane_deque *d = zane_deque_at(i);
		if (!d->kept) {
			/* The thread that kept it last has left, and no longer takes the
			   pool's lock, so the join ends without waiting on this one. */
			if (d->departed) pthread_join(d->thread, NULL);
			d->departed = 0;
			d->kept = 1;
			return i;
		}
	}
	int64_t block = zane_slots / ZANE_DEQUE_BLOCK;
	if (block == ZANE_DEQUE_BLOCKS) zane_broken("more threads than the pool keeps");
	if (!zane_deque_blocks[block] && !(zane_deque_blocks[block] = calloc(ZANE_DEQUE_BLOCK, sizeof(zane_deque))))
		zane_broken("out of memory for the pool's deques");
	zane_deque *d = zane_deque_at(zane_slots);
	pthread_mutex_init(&d->lock, NULL);
	d->kept = 1;
	__atomic_store_n(&zane_slots, zane_slots + 1, __ATOMIC_RELEASE);
	return zane_slots - 1;
}

static void *zane_worker(void *deque) {
	zane_mine = (int64_t)(intptr_t)deque;
	zane_thread_start();
	for (;;) {
		zane_task *t = zane_find();
		if (t) {
			zane_run(t);
			continue;
		}
		/* A worker pool's job, once no spawned call waits (workers.c). */
		if (zane_workers_run_one(NULL)) continue;
		pthread_mutex_lock(&zane_pool);
		while (__atomic_load_n(&zane_queued, __ATOMIC_RELAXED) <= 0 &&
		       __atomic_load_n(&zane_jobs, __ATOMIC_ACQUIRE) <= 0 && zane_threads <= zane_target()) {
			/* A pool's worker waiting on a timer is woken when it is due by
			   whichever thread is waiting then. */
			int64_t due = zane_workers_next_deadline();
			if (due < 0) {
				pthread_cond_wait(&zane_waiting, &zane_pool);
				continue;
			}
			zane_wait_until(&zane_waiting, &zane_pool, due);
			break;
		}
		if (zane_threads > zane_target()) {
			zane_threads--;
			zane_deque_at(zane_mine)->kept = 0;
			/* No thread is detached: the next thread that takes over this
			   deque joins this one, or zane_pool_stop does, so a stopped
			   pool has waited for every thread it ran. A stopping pool
			   joins the threads it sends away itself. */
			if (!zane_stopping) zane_deque_at(zane_mine)->departed = 1;
			pthread_mutex_unlock(&zane_pool);
			zane_workers_thread_stop();
			zane_thread_stop();
			return NULL;
		}
		pthread_mutex_unlock(&zane_pool);
	}
}

/* One thread for each processor. */
int64_t zane_processors(void) {
#ifdef _WIN32
	long n = pthread_num_processors_np();
#else
	long n = sysconf(_SC_NPROCESSORS_ONLN);
#endif
	return n < 1 ? 1 : n;
}

/* Threads started until the pool reaches its target, and those over
   it woken to leave; the pool's lock is held. Each has 8 MiB of machine
   stack, as much as the program's own thread has, where systems give a thread
   they start anything from 512 KiB to 8 MiB (docs/design/platforms.md). */
static void zane_fill(void) {
	pthread_attr_t attributes;
	pthread_attr_init(&attributes);
	pthread_attr_setstacksize(&attributes, (size_t)8 << 20);
	for (; zane_threads < zane_target(); zane_threads++) {
		int64_t deque = zane_keep();
		if (pthread_create(&zane_deque_at(deque)->thread, &attributes, zane_worker, (void *)(intptr_t)deque) != 0)
			zane_broken("no thread for the pool");
	}
	pthread_attr_destroy(&attributes);
	pthread_cond_broadcast(&zane_waiting);
}

static void zane_start(void) {
	__atomic_add_fetch(&zane_concurrent, 1, __ATOMIC_RELAXED);
	pthread_mutex_init(&zane_deque_at(0)->lock, NULL);
	if (!zane_wanted) zane_wanted = zane_processors();
	zane_started = 1;
	zane_fill();
}

/* The pool's threads sent away and joined, as a process that loaded a
   dynamic library ends (main.c), so that what they print as they stop is
   written. A thread runs the call it is running to its end first. */
void zane_pool_stop(void) {
	pthread_mutex_lock(&zane_pool);
	if (!zane_started) {
		pthread_mutex_unlock(&zane_pool);
		return;
	}
	pthread_t *leaving = malloc((size_t)zane_slots * sizeof *leaving);
	if (!leaving) zane_broken("out of memory to stop the pool");
	int64_t n = 0;
	for (int64_t i = 1; i < zane_slots; i++) {
		zane_deque *d = zane_deque_at(i);
		if (d->kept || d->departed) {
			leaving[n++] = d->thread;
			d->departed = 0;
		}
	}
	zane_stopping = 1;
	pthread_cond_broadcast(&zane_waiting);
	pthread_mutex_unlock(&zane_pool);
	for (int64_t i = 0; i < n; i++) pthread_join(leaving[i], NULL);
	free(leaving);
}

/* A worker pool's job queued, or a worker set waiting on a timer that may
   be due before any thread's wait ends: the pool is started if it is not,
   and a waiting thread woken to look (workers.c). */
void zane_pool_wake(void) {
	pthread_mutex_lock(&zane_pool);
	if (!zane_started) zane_start();
	pthread_cond_signal(&zane_waiting);
	pthread_mutex_unlock(&zane_pool);
}

/* `@capabilities$Threads`'s `setThreads` and `setThreadsAuto` (§2.4): the pool
   resized, now or when it starts. A count below one resizes nothing and
   returns 0, and the lowered call then aborts. A count past the deques the pool can
   make, 2^24 less the program thread's, becomes that many; a system stops
   the program for want of threads well before. */
int64_t zane_set_threads(int64_t count) {
	if (count < 1) return 0;
	enum { most = ZANE_DEQUE_BLOCK * ZANE_DEQUE_BLOCKS - 1 };
	pthread_mutex_lock(&zane_pool);
	zane_wanted = count < most ? count : most;
	if (zane_started) zane_fill();
	pthread_mutex_unlock(&zane_pool);
	return 1;
}

void zane_set_threads_auto(void) { zane_set_threads(zane_processors()); }

/* A pool thread about to wait for work other pool work must produce gets
   a thread to stand in for it, and the stand-in leaves once the pool next
   finds it idle after the wait. Every such wait gets one, however many
   there are at once, up to the 2^24 deques the pool can make, which a
   system's limit on threads stops well before: a join of a call running elsewhere (snapshot.c), a
   `register`'s wait (zane_tick), a wait for a constant another thread is
   making (value.c), an access's wait for its turn (access.c), and a
   worker pool's end (workers.c). A thread outside
   the pool needs none, since no queued work waits for it, and neither
   does a blocking call into C, which the runtime does not see. Returns 1
   when this thread is one of the pool's, and zane_block_end takes that
   result. */
int zane_block_begin(void) {
	if (!zane_mine) return 0;
	pthread_mutex_lock(&zane_pool);
	zane_blocked++;
	zane_fill();
	pthread_mutex_unlock(&zane_pool);
	return 1;
}

void zane_block_end(int began) {
	if (!began) return;
	pthread_mutex_lock(&zane_pool);
	zane_blocked--;
	/* An idle stand-in sleeps on zane_waiting, so it rechecks the target
	   and leaves only once a broadcast wakes it. */
	if (zane_threads > zane_target()) pthread_cond_broadcast(&zane_waiting);
	pthread_mutex_unlock(&zane_pool);
}

/* The calling thread suspended for `nanoseconds`, and not at all below
   one, which is how a `register` waits for its timer (zane_tick). On POSIX a signal that
   wakes the thread early sends it back for what is left. Windows waits on
   a high-resolution timer, in its steps of 100 nanoseconds rounded up, one
   per thread; where it has none, before Windows 10 version 1803, it sleeps
   whole milliseconds, rounded up. */
#ifdef _WIN32
#ifndef CREATE_WAITABLE_TIMER_HIGH_RESOLUTION
#define CREATE_WAITABLE_TIMER_HIGH_RESOLUTION 0x00000002
#endif
static _Thread_local HANDLE zane_sleep_timer;

void zane_sleep(int64_t nanoseconds) {
	if (nanoseconds < 1) return;
	/* A Windows older than 10 1803 has no high-resolution timer: a plain
	   waitable timer is made once instead, so no later sleep retries. */
	if (!zane_sleep_timer)
		zane_sleep_timer = CreateWaitableTimerExW(NULL, NULL, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION,
		                                          TIMER_ALL_ACCESS);
	if (!zane_sleep_timer) zane_sleep_timer = CreateWaitableTimerExW(NULL, NULL, 0, TIMER_ALL_ACCESS);
	LARGE_INTEGER due;
	due.QuadPart = -(nanoseconds / 100 + (nanoseconds % 100 != 0));
	if (zane_sleep_timer && SetWaitableTimer(zane_sleep_timer, &due, 0, NULL, NULL, FALSE)) {
		WaitForSingleObject(zane_sleep_timer, INFINITE);
		return;
	}
	int64_t ms = nanoseconds / 1000000 + (nanoseconds % 1000000 != 0);
	for (; ms > 0; ms -= 0x7fffffff) Sleep((DWORD)(ms < 0x7fffffff ? ms : 0x7fffffff));
}
#else
void zane_sleep(int64_t nanoseconds) {
	if (nanoseconds < 1) return;
	struct timespec left = {(time_t)(nanoseconds / 1000000000), (long)(nanoseconds % 1000000000)};
	while (nanosleep(&left, &left) == -1 && errno == EINTR) {
	}
}
#endif

/* The subject region made for the call about to be spawned on this
   thread, which zane_spawn hands it (zane_island). */
static _Thread_local zane_island *zane_pending_island;

/* The subject at `*field`, `size` bytes of `type`, goes into a region of
   its own for the call about to be spawned, and `*field` names it there. A
   local takes the region it had for the last call spawned on it, if its
   scope still holds one, so the blocks already in that region stay. While
   no other call this context spawned is out, nothing else can be reading the
   subject, so it moves in; otherwise it is copied there whole, since a
   call spawned before may still read it where it is, so its blocks stay
   as they are until the join. A copy made for this call alone (`copied`)
   always moves. */
void zane_island_make(char **field, int64_t size, const zane_type *type, int64_t copied) {
	zane_context *c = zane_self;
	char *home = *field;
	zane_island *i = NULL;
	if (!copied)
		for (zane_island *k = c->islands; k && !i; k = k->next)
			if (!k->task && k->scope && k->home == home) i = k;
	if (!i) {
		if (!(i = calloc(1, sizeof *i))) zane_broken("out of memory for a subject region");
		i->mark.context = c;
		i->mark.depth = ZANE_ISLAND_DEPTH;
		if (!copied && (zane_page_entry(home) & 1)) {
			i->scope = zane_region_at(home);
			i->next = c->islands;
			c->islands = i;
		}
	}
	i->home = home;
	i->type = type;
	i->target = NULL;
	if (!i->value || i->size < size) {
		i->value = zane_alloc_held(&i->mark, size < 8 ? 8 : size, 16);
		i->mark.heap.live--;
	}
	i->size = size;
	memcpy(i->value, home, (size_t)size);
	i->moved = copied || c->shared == 0;
	if (i->moved) {
		zane_move(i->value, type, &i->mark, 0);
	} else if (type) {
		zane_work w;
		zane_work_start(&w);
		type->copy(i->value, (char *)&i->mark, 0, &w, 0);
		zane_work_run(&w);
	}
	*field = i->value;
	zane_pending_island = i;
}

/* The joined call's subject regions, on the joining thread, the context's
   own, once the call is done. A subject copied from a place reached
   through an owner is written back there, and its region's chunks are
   given back. A subject copied in from a local leaves the local's old
   value behind: ended now when no other call is out, so none can be
   following it, and otherwise kept until its region drains, a checked
   drain ending it there, as a write-back's replaced value. The subject
   then goes home. A local's region stays for the next call on it, its
   chunks listed on its scope; any other subject's chunks become its home
   region's. */
void zane_islands_home(zane_task *t) {
	zane_context *c = zane_self;
	for (zane_island **at = &c->islands; *at;) {
		zane_island *i = *at;
		if (i->task != t) {
			at = &i->next;
			continue;
		}
		i->task = NULL;
		zane_mark *r = &i->mark;
		if (i->target) {
			*at = i->next;
			zane_writeback(i->target, i->value, i->size, i->type);
			zane_unmap(r);
			free(i);
			continue;
		}
		if (i->home == i->value) {
			*at = i->next;
			zane_unmap(r);
			free(i);
			continue;
		}
		zane_mark *home = i->scope ? i->scope : zane_region_at(i->home);
		if (!i->moved && i->type) {
			if (c->shared == 1) {
				zane_end(i->home, i->type);
			} else if (zane_checking) {
				zane_retired *old = (zane_retired *)zane_alloc(home, (int64_t)sizeof *old + i->size, 8);
				memcpy(old + 1, i->home, (size_t)i->size);
				old->type = i->type;
				old->size = i->size;
				old->next = home->retired;
				home->retired = old;
			}
		}
		memcpy(i->home, i->value, (size_t)i->size);
		/* A call spawned on this subject in turn retired its old value
		   here; it ends where the chunks drain. */
		while (r->retired) {
			zane_retired *v = r->retired;
			r->retired = v->next;
			v->next = home->retired;
			home->retired = v;
		}
		while (r->mappings) {
			zane_mapping *m = r->mappings;
			r->mappings = m->next;
			if (!i->scope)
				for (size_t off = 0; off < m->size; off += ZANE_CHUNK) zane_set_page((char *)m + off, (uintptr_t)home);
			m->next = home->mappings;
			home->mappings = m;
		}
		if (i->scope) {
			at = &i->next;
			continue;
		}
		home->heap.live += r->heap.live;
		*at = i->next;
		free(i);
	}
}

/* Scope `m` of context `c` drains: the regions it kept for its locals'
   calls go, their chunks with its own. A checked drain finds none of their
   blocks out, since each local that owned one has ended. */
void zane_islands_drained(zane_context *c, zane_mark *m) {
	for (zane_island **at = &c->islands; *at;) {
		zane_island *i = *at;
		if (i->scope != m) {
			at = &i->next;
			continue;
		}
		if (zane_checking && i->mark.heap.live != 0) zane_broken("a dynamic block outlived its owner");
		*at = i->next;
		free(i);
	}
}

/* The call whose frame is filled starts (§3.6): the innermost scope waits
   for it, and its context counts it out. Its frame is in that scope's own,
   after a zeroed `zane_task` that lowering left room for. */
void zane_spawn(char *frame, void (*run)(char *), char *dest, const zane_type *type,
                int64_t size) {
	zane_task *t = (zane_task *)frame - 1;
	zane_context *c = zane_self;
	zane_mark *m = c->top;
	t->frame = frame;
	t->run = run;
	t->dest = dest;
	t->type = type;
	t->size = size;
	t->owner = c;
	/* A handle's free function may call back in while a finished call's
	   scope ends. */
	t->within = zane_working()->in.access;
	__atomic_store_n(&t->context, NULL, __ATOMIC_RELAXED);
	t->next = m->tasks;
	m->tasks = t;
	c->shared++;
	if (zane_pending_island) {
		zane_pending_island->task = t;
		/* A local's region is listed from when it is made. */
		if (!zane_pending_island->scope) {
			zane_pending_island->next = c->islands;
			c->islands = zane_pending_island;
		}
		zane_pending_island = NULL;
	}
	pthread_mutex_lock(&zane_pool);
	if (!zane_started) zane_start();
	pthread_mutex_unlock(&zane_pool);
	zane_deque *d = zane_deque_at(zane_mine);
	pthread_mutex_lock(&d->lock);
	t->deque = (int32_t)zane_mine;
	zane_set_state(t, ZANE_QUEUED);
	t->before = d->last;
	if (d->last) d->last->after = t;
	else d->first = t;
	d->last = t;
	/* Counted once it is in the deque, and before the signal: a thread
	   that read the count before waits by now, and is woken. */
	__atomic_add_fetch(&zane_queued, 1, __ATOMIC_RELAXED);
	pthread_mutex_unlock(&d->lock);
	pthread_mutex_lock(&zane_pool);
	pthread_cond_signal(&zane_waiting);
	pthread_mutex_unlock(&zane_pool);
}
