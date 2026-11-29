/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

/* ---------------------------------------------------------------------- */
/* C-held objects (packages.md §8.5, docs/design/ffi.md F22)              */
/* ---------------------------------------------------------------------- */

/* An owner an exported lambda returns to C settles in a top-level scope of
   its own, which nests in no other scope, since a host creates and ends
   objects in any order. Its depth is ZANE_ISLAND_DEPTH, a spawned call's
   subject region's depth, so it outlives no scope and has no frame, and its
   context is one of its own with no range, which keeps the region's warm
   chunks: the host rule (concurrency.md §4.7) lets one host call at a time
   write the object, so only that call allocates or returns a block in the
   region, and no lock guards it; calls that read the object meanwhile
   only read it. The object's bytes are the first block of
   the region, so C's pointer to them finds the scope through the chunk
   map. */
/* A value an exported lambda with the object as its `this T mut` subject
   returned, whose lists C reads as views (packages.md §8.2): its blocks
   live in the object's scope until the next call that borrows the object
   mutably, or ends it, ends the value. */
typedef struct zane_lent {
	struct zane_lent *next;
	const zane_type *type;
	char value[];
} zane_lent;

/* An object's value that a write-back replaced (zane_c_held_write): the
   blocks it owns stay where they are while a call that borrows the object
   read-only may still follow them. */
typedef struct zane_replaced {
	struct zane_replaced *next;
	const zane_type *type;
	char value[];
} zane_replaced;

/* A host may run calls that borrow an object read-only while one call
   writes it (concurrency.md §4.7). Such a writer works on a copy and
   writes it back, so a reader sees the old value or the new value, and the
   blocks the old value owned are reclaimed in epochs. A reader counts
   itself in `readers[epoch % 2]` for its whole call. A write-back puts the
   value it replaces on `replaced[epoch % 2]`; when no reader is counted in
   the epoch before, which no new reader enters, it first frees what that
   epoch replaced and then advances the epoch, so the list and the counter
   it reuses are empty. Otherwise it leaves the epoch as it is, and a later
   write-back frees the older list. A writer never waits. An object that
   owns a foreign handle is not copied, since a copy shares each handle's C
   object: its readers and its writer take `lock` instead, so reads and
   writes of the handle's state are serialized (concurrency.md §4.5). */
typedef struct zane_c_held {
	zane_mark mark;
	zane_context context;
	zane_lent *lent;
	uint64_t epoch;
	int64_t readers[2];
	zane_replaced *replaced[2];
	pthread_rwlock_t lock;
} zane_c_held;

static zane_c_held *zane_c_held_of(const char *object) {
	zane_mark *m = zane_region_at(object);
	if (!m || !zane_is_island(m)) zane_broken("a pointer a host passed names no object it holds");
	return (zane_c_held *)m;
}

/* A new top-level scope, and the address of `size` bytes in it aligned to
   `align` for the object an exported lambda's result is written into. */
char *zane_c_held_new(int64_t size, int64_t align) {
	zane_c_held *h = calloc(1, sizeof *h);
	if (!h) zane_broken("out of memory for an object a host holds");
	h->mark.context = &h->context;
	h->mark.depth = ZANE_ISLAND_DEPTH;
	if (pthread_rwlock_init(&h->lock, NULL)) zane_broken("no lock for an object a host holds");
	return zane_alloc_held(&h->mark, size < 8 ? 8 : size, align < 8 ? 8 : align);
}

/* The object at `object`, of `type`, written there by the call that made it:
   the blocks it owns move from the call's scopes into its own, where they
   stay while the host holds it. */
void zane_c_held_settle(char *object, const zane_type *type) {
	if (type) zane_move(object, type, &zane_c_held_of(object)->mark, 0);
}

/* The value at `value`, `size` bytes of `type`, which an exported lambda
   whose subject is the object at `object` returned: its blocks move into
   the object's scope, and it is kept there for C to read its lists through
   views. */
void zane_c_held_lend(char *object, char *value, int64_t size, const zane_type *type) {
	if (!type) return;
	zane_c_held *h = zane_c_held_of(object);
	zane_move(value, type, &h->mark, 0);
	zane_lent *l = malloc(sizeof *l + (size_t)size);
	if (!l) zane_broken("out of memory for a value a host reads");
	l->type = type;
	memcpy(l->value, value, (size_t)size);
	l->next = h->lent;
	h->lent = l;
}

/* Every value the object's subject calls lent C ends, and its blocks go
   back to the object's scope. */
static void zane_c_held_return(zane_c_held *h) {
	while (h->lent) {
		zane_lent *l = h->lent;
		h->lent = l->next;
		zane_end(l->value, l->type);
		free(l);
	}
}

/* A call that borrows the object at `object` mutably begins: the views C
   was given by the calls before it end (packages.md §8.5). */
void zane_c_held_renew(char *object) { zane_c_held_return(zane_c_held_of(object)); }

/* The values on `list` end. Each foreign handle they hold is also held by
   their replacements, since a copy shares a handle's C object, so no
   handle is released. */
static void zane_c_held_free(zane_replaced **list) {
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

/* A call that borrows the object at `object` read-only begins: it counts
   itself in the current epoch, and gives the counter's index for
   zane_c_held_leave. An epoch the writer advanced between the read and
   the count is counted again. */
int64_t zane_c_held_enter(char *object) {
	zane_c_held *h = zane_c_held_of(object);
	for (;;) {
		uint64_t e = __atomic_load_n(&h->epoch, __ATOMIC_SEQ_CST);
		__atomic_fetch_add(&h->readers[e % 2], 1, __ATOMIC_SEQ_CST);
		if (__atomic_load_n(&h->epoch, __ATOMIC_SEQ_CST) == e) return (int64_t)(e % 2);
		__atomic_fetch_sub(&h->readers[e % 2], 1, __ATOMIC_SEQ_CST);
	}
}

/* That call is over, and follows no block of the object any more. */
void zane_c_held_leave(char *object, int64_t index) {
	__atomic_fetch_sub(&zane_c_held_of(object)->readers[index], 1, __ATOMIC_RELEASE);
}

/* The copy at `copy` of the object at `object`, `size` bytes of `type`,
   which a call that borrowed the object mutably worked on, replaces it in
   one publishing store (zane_publish), which a snapshot taken meanwhile
   retries. The copy's blocks move into the object's scope first, and the
   value it replaces is kept until no reader can follow its blocks. */
void zane_c_held_write(char *object, char *copy, int64_t size, const zane_type *type) {
	zane_c_held *h = zane_c_held_of(object);
	uint64_t e = __atomic_load_n(&h->epoch, __ATOMIC_SEQ_CST);
	int quiet = __atomic_load_n(&h->readers[(e + 1) % 2], __ATOMIC_SEQ_CST) == 0;
	if (quiet) zane_c_held_free(&h->replaced[(e + 1) % 2]);
	if (type) {
		zane_move(copy, type, &h->mark, 0);
		zane_replaced *r = malloc(sizeof *r + (size_t)size);
		if (!r) zane_broken("out of memory for a value a host's reader may follow");
		r->type = type;
		memcpy(r->value, object, (size_t)size);
		r->next = h->replaced[e % 2];
		h->replaced[e % 2] = r;
	}
	zane_publish(object, copy, size);
	if (quiet) __atomic_store_n(&h->epoch, e + 1, __ATOMIC_SEQ_CST);
}

/* A call on objects that own foreign handles begins. `pairs` holds `n`
   pairs of words, each an object's address and whether the call writes
   it: the call takes each object's lock, as a reader, which may run beside
   other readers, or as the writer, which runs alone. Every call takes its
   locks in the order of the objects' addresses, so two calls that each
   lock two of the objects never wait on each other. An object named twice
   is locked once. */
void zane_c_held_lock(int64_t *pairs, int64_t n) {
	for (int64_t i = 1; i < n; i++)
		for (int64_t j = i; j > 0 && (uintptr_t)pairs[2 * j] < (uintptr_t)pairs[2 * j - 2]; j--) {
			int64_t at = pairs[2 * j], write = pairs[2 * j + 1];
			pairs[2 * j] = pairs[2 * j - 2];
			pairs[2 * j + 1] = pairs[2 * j - 1];
			pairs[2 * j - 2] = at;
			pairs[2 * j - 1] = write;
		}
	for (int64_t i = 0; i < n; i++) {
		int write = pairs[2 * i + 1] != 0;
		if (i > 0 && pairs[2 * i] == pairs[2 * i - 2]) continue;
		/* A host passes one object twice only as two read-only borrows,
		   since a `this T mut` subject's lambda takes no second path to a
		   `T`. */
		zane_c_held *h = zane_c_held_of((char *)(intptr_t)pairs[2 * i]);
		if (write ? pthread_rwlock_wrlock(&h->lock) : pthread_rwlock_rdlock(&h->lock))
			zane_broken("the lock of an object a host holds failed");
	}
}

/* That call is over: each lock `pairs` names, once, is given back. */
void zane_c_held_unlock(int64_t *pairs, int64_t n) {
	for (int64_t i = 0; i < n; i++) {
		if (i > 0 && pairs[2 * i] == pairs[2 * i - 2]) continue;
		pthread_rwlock_unlock(&zane_c_held_of((char *)(intptr_t)pairs[2 * i])->lock);
	}
}

/* The object at `object` ended, by an exported lambda that took its owner,
   whose scope ended its value: the lists it lent C end, its top-level
   scope drains, and its memory
   goes back whole (memory.md §3.1). When drains are checked, a block the
   object's value did not give back stops the program, as a scope's does. */
void zane_c_held_end(char *object) {
	zane_c_held *h = zane_c_held_of(object);
	zane_c_held_return(h);
	zane_c_held_free(&h->replaced[0]);
	zane_c_held_free(&h->replaced[1]);
	h->mark.heap.live--;
	if (zane_checking && h->mark.heap.live != 0) zane_broken("an object a host held drained with blocks still out");
	zane_unmap(&h->mark);
	zane_give_spares(&h->context);
	pthread_rwlock_destroy(&h->lock);
	free(h);
}
