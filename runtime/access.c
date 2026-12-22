/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

/* ---------------------------------------------------------------------- */
/* Accesses to outside state (concurrency.md §4.5, docs/design/ffi.md ffi-F23) */
/* ---------------------------------------------------------------------- */

/* Two accesses to one state overlap only when both read it, or when one
   runs within the other. Every running access, and every one that waits,
   is in one of two lists under one mutex, held only while the lists are
   read or changed. An access takes all its states at once, so it holds
   none while it waits.

   A record lives in the frame of the call that makes the access, for as
   long as the access runs, and so do the addresses of its states. */

/* How many accesses may start at any time beside another: above zero from
   the first spawned call or pool on, in a dynamic library and a program
   with exports always, and while a call that passed C a function value
   runs. While it is zero, a call that passes none makes no record. */
int zane_concurrent;

/* From now on an access may always start beside another. */
void zane_access_always(void) { __atomic_add_fetch(&zane_concurrent, 1, __ATOMIC_RELAXED); }

static pthread_mutex_t zane_accesses = PTHREAD_MUTEX_INITIALIZER;
/* The accesses that run, in no order, and those that wait, oldest first. */
static zane_access *zane_running, *zane_waiting_first, *zane_waiting_last;
/* One number for each search for a cycle of waits, which marks the
   accesses it has been to. */
static uint64_t zane_search;

/* The address of the filesystem's state. */
static const char zane_files_state;

static int zane_conflict(const zane_access *a, const zane_access *b) {
	for (int64_t i = 0; i < a->count; i++)
		for (int64_t j = 0; j < b->count; j++)
			if (a->states[i].at == b->states[j].at && (a->states[i].write || b->states[j].write)) return 1;
	return 0;
}

/* Whether what runs within `in` runs within the access `a`, which may be
   null for whether it runs within any call of C that may be suspended in a
   callback. A pool's work runs within what waits for the pool. */
static int zane_within(zane_origin in, const zane_access *a) {
	for (;;) {
		for (const zane_access *o = in.access; o; o = o->in.access) {
			if (a ? o == a : !o->object) return 1;
			in = o->in;
		}
		if (in.adrift && (a ? a->calls_back : 1)) return 1;
		const zane_umbrella *u = in.workers ? zane_workers_umbrella(in.workers) : NULL;
		if (!u || !u->up) return 0;
		in = u->in;
	}
}

/* Whether the access `w`, waiting or about to, waits for `r`, which runs. */
static int zane_waits_for(const zane_access *w, const zane_access *r) {
	return zane_conflict(w, r) && !zane_within(w->in, r);
}

/* Whether `w` waits for `earlier`, which waits too: only an access that
   runs within no other does, since what another one runs within cannot end
   before it. */
static int zane_waits_behind(const zane_access *w, const zane_access *earlier) {
	return zane_conflict(w, earlier) && !zane_within(w->in, NULL);
}

static int zane_ready_to_run(const zane_access *w) {
	for (const zane_access *r = zane_running; r; r = r->next)
		if (zane_waits_for(w, r)) return 0;
	for (const zane_access *e = zane_waiting_first; e != w; e = e->next)
		if (zane_waits_behind(w, e)) return 0;
	return 1;
}

static void zane_run_access(zane_access *a) {
	a->before = NULL;
	a->next = zane_running;
	if (zane_running) zane_running->before = a;
	zane_running = a;
}

static void zane_wait_access(zane_access *a) {
	a->next = NULL;
	a->before = zane_waiting_last;
	if (zane_waiting_last) zane_waiting_last->next = a;
	else zane_waiting_first = a;
	zane_waiting_last = a;
}

/* A waiting access lets its thread go on. */
static void zane_let_run(zane_access *w) {
	if (w->before) w->before->next = w->next;
	else zane_waiting_first = w->next;
	if (w->next) w->next->before = w->before;
	else zane_waiting_last = w->before;
	zane_run_access(w);
	w->waits = 0;
	pthread_cond_signal(w->turn);
}

/* Every waiting access whose turn has come runs. */
static void zane_take_turns(void) {
	for (zane_access *w = zane_waiting_first, *next; w; w = next) {
		next = w->next;
		if (zane_ready_to_run(w)) zane_let_run(w);
	}
}

/* Whether the wait of `at` leads back to `target`: `at` waits for a
   running access, which cannot end before an access within it that waits
   in turn, or behind an earlier one. `*let` is then an access of the cycle
   that may run at once, or null when each is an object's. */
static int zane_leads_to(zane_access *at, const zane_access *target, zane_access **let) {
	if (at->seen == zane_search) return 0;
	at->seen = zane_search;
	int found = 0;
	for (zane_access *r = zane_running; r && !found; r = r->next) {
		if (!zane_waits_for(at, r)) continue;
		for (zane_access *w = zane_waiting_first; w && !found; w = w->next)
			if (zane_within(w->in, r)) found = w == target || zane_leads_to(w, target, let);
	}
	for (zane_access *e = zane_waiting_first; e != at && !found; e = e->next)
		if (zane_waits_behind(at, e)) found = e == target || zane_leads_to(e, target, let);
	if (found && !at->object) *let = at;
	return found;
}

/* While the wait of `w` is on a cycle, one access of the cycle runs. */
static void zane_break_cycles(zane_access *w) {
	while (w->waits) {
		zane_access *let = NULL;
		zane_search++;
		if (!zane_leads_to(w, w, &let) || !let) return;
		zane_let_run(let);
	}
}

/* The context whose work this thread does: a finished call's while its
   result comes home and its scope ends, and otherwise its own. A thread
   may have neither. */
static zane_context *zane_working(void) { return zane_joining ? zane_joining : zane_self; }

void zane_access_begin(zane_access *a, const zane_reach *states, int64_t count, int flags) {
	zane_context *c = zane_working();
	/* C may call the function values on threads of its own, so what this
	   thread does next may have company. */
	if (flags & ZANE_ACCESS_CALLS_BACK) __atomic_add_fetch(&zane_concurrent, 1, __ATOMIC_RELAXED);
	a->states = states;
	a->count = count;
	a->calls_back = (flags & ZANE_ACCESS_CALLS_BACK) != 0;
	a->object = (flags & ZANE_ACCESS_OBJECT) != 0;
	a->in = c ? c->in : (zane_origin){ NULL, NULL, 0 };
	a->context = c;
	a->seen = 0;
	pthread_cond_t turn;
	pthread_mutex_lock(&zane_accesses);
	/* The host rule (packages.md §8.5) keeps a host from calling back in to
	   write, or to read, an object the call it is in writes. */
	if (a->object)
		for (const zane_access *r = zane_running; r; r = r->next)
			if (r->object && zane_conflict(a, r) && zane_within(a->in, r))
				zane_broken("the lock of an object a host holds failed");
	zane_wait_access(a);
	a->waits = 1;
	a->turn = &turn;
	if (zane_ready_to_run(a)) {
		zane_waiting_last = a->before;
		if (a->before) a->before->next = NULL;
		else zane_waiting_first = NULL;
		zane_run_access(a);
		a->waits = 0;
	} else {
		pthread_cond_init(&turn, NULL);
		zane_break_cycles(a);
		if (a->waits) {
			/* The pool's lock is taken without this one, as everywhere. */
			pthread_mutex_unlock(&zane_accesses);
			int began = zane_block_begin();
			pthread_mutex_lock(&zane_accesses);
			while (a->waits) pthread_cond_wait(&turn, &zane_accesses);
			pthread_mutex_unlock(&zane_accesses);
			zane_block_end(began);
			pthread_mutex_lock(&zane_accesses);
		}
		pthread_cond_destroy(&turn);
	}
	pthread_mutex_unlock(&zane_accesses);
	if (c) c->in.access = a;
}

void zane_access_end(zane_access *a) {
	if (a->context) a->context->in.access = a->in.access;
	pthread_mutex_lock(&zane_accesses);
	if (a->before) a->before->next = a->next;
	else zane_running = a->next;
	if (a->next) a->next->before = a->before;
	if (zane_waiting_first) zane_take_turns();
	pthread_mutex_unlock(&zane_accesses);
	if (a->calls_back) __atomic_sub_fetch(&zane_concurrent, 1, __ATOMIC_RELAXED);
}

/* This context starts to wait for a pool to finish: the pool's work, which
   the wait lasts as long as, now runs within what this context runs
   within, and may be what that waits for. A context that runs within
   nothing changes nothing. */
void zane_umbrella_open(zane_umbrella *u) {
	zane_context *c = zane_working();
	if (!c || (!c->in.access && !c->in.workers && !c->in.adrift)) return;
	pthread_mutex_lock(&zane_accesses);
	u->in = c->in;
	u->up = 1;
	zane_take_turns();
	for (zane_access *w = zane_waiting_first, *next; w; w = next) {
		next = w->next;
		zane_break_cycles(w);
		/* The one let through may be the next, no longer in the list. */
		if (next && !next->waits) next = zane_waiting_first;
	}
	pthread_mutex_unlock(&zane_accesses);
}

void zane_umbrella_close(zane_umbrella *u) {
	if (!u->up) return;
	pthread_mutex_lock(&zane_accesses);
	u->up = 0;
	pthread_mutex_unlock(&zane_accesses);
}

/* An access of the program's filesystem (files.c), whether one was made:
   the state is one, and its reads may run together. */
int zane_files_begin(zane_access *a, int write) {
	static const zane_reach states[2] = { { &zane_files_state, 0 }, { &zane_files_state, 1 } };
	if (!__atomic_load_n(&zane_concurrent, __ATOMIC_RELAXED)) return 0;
	zane_access_begin(a, &states[write], 1, 0);
	return 1;
}
