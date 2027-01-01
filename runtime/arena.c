/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

/* ---------------------------------------------------------------------- */
/* Scope arenas (memory.md §3.1–3.2, docs/design/lowering.md low-L8)          */
/* ---------------------------------------------------------------------- */

/* What threads share and change -- the chunk map's levels, the spare
   chunks idle contexts gave back, and the contexts -- changes under this
   lock. */
pthread_mutex_t zane_memory = PTHREAD_MUTEX_INITIALIZER;

/* What every 1 MiB of the address space belongs to, by its address over
   1 MiB: 0 for nothing of the runtime's, a dynamic chunk's region record,
   or a context with its lowest bit set, for each MiB of the range it
   reserved for its frames, guard included. An oversized block's chunks are
   each listed. The fault handler reads it too (region.c), so a level, once
   made, stays, and every entry is read and written whole. Like every
   variable the runtime reads on a hot path, it is not `static`, so the
   functions that read it may be inlined into a program
   (lib/codegen/runtime_bodies.ml). */
uintptr_t *zane_pages[ZANE_PAGES];

uintptr_t *zane_page(const void *at, int make) {
	uintptr_t page = (uintptr_t)at >> 20;
	if (page / ZANE_PAGES >= ZANE_PAGES) {
		if (make) zane_broken("memory beyond a 48-bit address");
		return NULL;
	}
	uintptr_t **level = &zane_pages[page / ZANE_PAGES];
	uintptr_t *entries = __atomic_load_n(level, __ATOMIC_ACQUIRE);
	if (!entries) {
		if (!make) return NULL;
		pthread_mutex_lock(&zane_memory);
		entries = __atomic_load_n(level, __ATOMIC_ACQUIRE);
		if (!entries) {
			entries = calloc(ZANE_PAGES, sizeof *entries);
			if (!entries) zane_broken("out of memory for the chunk map");
			__atomic_store_n(level, entries, __ATOMIC_RELEASE);
		}
		pthread_mutex_unlock(&zane_memory);
	}
	return entries + page % ZANE_PAGES;
}

/* What the MiB that holds `at` belongs to, as `zane_pages` lists it. */
uintptr_t zane_page_entry(const void *at) {
	uintptr_t page = (uintptr_t)at >> 20;
	if (page / ZANE_PAGES >= ZANE_PAGES) return 0;
	uintptr_t *entries = __atomic_load_n(&zane_pages[page / ZANE_PAGES], __ATOMIC_ACQUIRE);
	return entries ? __atomic_load_n(&entries[page % ZANE_PAGES], __ATOMIC_ACQUIRE) : 0;
}

void zane_set_page(const void *at, uintptr_t entry) {
	__atomic_store_n(zane_page(at, 1), entry, __ATOMIC_RELEASE);
}

#if defined(ZANE_CHUNK_BOXES) && defined(ZANE_FRAME_REFS)
/* Experimental (docs/experiments/goose-comparison): each MiB of a
   context's frames and of a chunk has a number from 1, so that a boxed
   member's block is stored as its MiB's number and its offset in 8-byte
   units, in 32 bits (List_handle.encode_box). `zane_mib_bases` gives a
   number's MiB, and `zane_mib_ids` the number of the MiB at an address's
   bits from 20 up: a table of 256 MiB of addresses, of which only the
   pages a program's MiBs index are ever touched. Numbers given back are
   used again. */
#define ZANE_MIB_IDS ((size_t)1 << 15)
__attribute__((visibility("hidden"))) char *zane_mib_bases[ZANE_MIB_IDS];
__attribute__((visibility("hidden"))) uint16_t zane_mib_ids[(size_t)1 << 27];
static pthread_mutex_t zane_ids_lock = PTHREAD_MUTEX_INITIALIZER;
static uint16_t zane_ids_free[ZANE_MIB_IDS];
static size_t zane_ids_freed, zane_ids_next = 1;

static void zane_ids_add(char *at, size_t bytes) {
	pthread_mutex_lock(&zane_ids_lock);
	for (size_t off = 0; off < bytes; off += ZANE_CHUNK) {
		size_t id = zane_ids_freed ? zane_ids_free[--zane_ids_freed] : zane_ids_next++;
		if (id >= ZANE_MIB_IDS) zane_broken("out of numbers for MiBs");
		/* The table covers 128 TiB, all the addresses the system gives
		   a mapping made without a hint. */
		if (((uintptr_t)(at + off) >> 20) >= ((size_t)1 << 27)) zane_broken("a chunk past 128 TiB");
		zane_mib_bases[id] = at + off;
		zane_mib_ids[(uintptr_t)(at + off) >> 20] = (uint16_t)id;
	}
	pthread_mutex_unlock(&zane_ids_lock);
}

static void zane_ids_drop(char *at, size_t bytes) {
	pthread_mutex_lock(&zane_ids_lock);
	for (size_t off = 0; off < bytes; off += ZANE_CHUNK) {
		uint16_t *id = &zane_mib_ids[(uintptr_t)(at + off) >> 20];
		zane_ids_free[zane_ids_freed++] = *id;
		zane_mib_bases[*id] = NULL;
		*id = 0;
	}
	pthread_mutex_unlock(&zane_ids_lock);
}
#else
#define zane_ids_add(at, bytes) ((void)0)
#define zane_ids_drop(at, bytes) ((void)0)
#endif

/* Every context made, by its id, and those free for the next spawned call.
   A context takes its id under the lock, and is listed once its range is
   reserved. */
zane_context *zane_contexts[ZANE_CONTEXTS];
int32_t zane_context_count;
zane_context *zane_idle, *zane_idle_hosts;

/* The context running on this thread, and the program's own region. */
_Thread_local zane_context *zane_self;
zane_mark *zane_program;

/* The innermost region of the context running on this thread, or null
   while the thread runs none. Only this thread reaches its context's
   regions: a spawned call's subject is in a region of its own
   (`zane_island`). Emitted code takes a box's block there itself, and opens
   and drains a scope there itself (docs/design/lowering.md §9). Whatever
   changes the context or its innermost scope sets it again. */
_Thread_local zane_mark *zane_open;

void zane_reopen(void) {
	zane_context *c = zane_self;
	zane_open = c ? c->top : NULL;
}

/* The context with id `id`, once it is listed. */
zane_context *zane_context_at(int32_t id) { return __atomic_load_n(&zane_contexts[id], __ATOMIC_ACQUIRE); }

/* No context has a lock: only its own thread changes its scopes and
   regions, and a spawned call's subject is in a region of its own. When
   drains are checked, a region another thread is asked for stops the
   program, as a defect (`zane_check_region`); a context whose call is over
   is given back by the thread that joined it, after it is done, and is no
   such defect. */
zane_mark *zane_constants_region;

_Thread_local zane_context *zane_joining;

zane_context *zane_working(void) { return zane_joining ? zane_joining : zane_self; }

void zane_region_checked(zane_mark *r) {
	if (r->context != zane_self && r->context != zane_joining && !zane_is_island(r))
		zane_broken("a region taken from another thread");
}

/* A context for the program's `main`, the first context made, or for a
   spawned call, with the range its frames go in. A context a call is over
   with keeps its range for the next. */
static zane_context *zane_context_from(zane_context **idle, int host) {
	pthread_mutex_lock(&zane_memory);
	zane_context *c = *idle;
	if (c) {
		*idle = c->next;
		pthread_mutex_unlock(&zane_memory);
		return c;
	}
	if (zane_context_count == ZANE_CONTEXTS) zane_broken("too many spawned calls out at once");
	c = calloc(1, sizeof *c);
	if (!c) zane_broken("out of memory for a context");
	c->id = zane_context_count++;
	c->host = host;
	pthread_mutex_unlock(&zane_memory);
	zane_reserve(c, c->id == 0 || host ? zane_fixed_region : zane_spawned_fixed_region);
	zane_ids_add(c->base, (size_t)(c->limit - c->base));
	for (char *at = c->base; at < c->limit + ZANE_GUARD; at += ZANE_CHUNK)
		zane_set_page(at, (uintptr_t)c | 1);
	__atomic_store_n(&zane_contexts[c->id], c, __ATOMIC_RELEASE);
	return c;
}

zane_context *zane_context_new(void) { return zane_context_from(&zane_idle, 0); }

/* A context for a host's call of an exported lambda, whose range is the
   main context's size, `fixed-region` (memory.md §3.7, dependencies.md
   §2.1), and which goes back to a pool of its own, apart from spawned
   calls'. */
zane_context *zane_host_context_new(void) { return zane_context_from(&zane_idle_hosts, 1); }

/* The scope a new one skips to (`zane_mark`): the scope around it, or that
   scope's skip's skip when the two spans below it are equal. */
static zane_mark *zane_skip_of(zane_mark *outer) {
	zane_mark *a = outer->skip, *b = a->skip;
	return outer->depth - a->depth == a->depth - b->depth ? b : outer;
}

/* A scope opens with a frame of `size` bytes, its record first, and the
   record's address names it from now. Emitted code does the same inline,
   and calls this where the thread runs no context yet. A frame past the
   range's end stops the program here, as one past its guard would. */
zane_mark *zane_scope_enter(int64_t size) {
	zane_context *c = zane_self;
	if (size < (int64_t)sizeof(zane_mark)) size = (int64_t)sizeof(zane_mark);
	size = (size + 15) / 16 * 16;
	zane_mark *m = (zane_mark *)c->frontier;
	if (size > c->limit - c->frontier) zane_too_deep_in(c);
	c->frontier += size;
	zane_mark *outer = c->top;
	*m = (zane_mark){ .context = c, .depth = outer ? outer->depth + 1 : 0, .outer = outer };
	m->skip = outer ? zane_skip_of(outer) : m;
	c->top = m;
	zane_reopen();
	return m;
}

/* The scope of context `c` whose frame holds `at`: the innermost whose
   record is at or below it. Every frame starts with its record and lies
   above the frames around it, so a record above `at` and every record
   between it and its skip are above it too. */
static zane_mark *zane_scope_holding(zane_context *c, const char *at) {
	zane_mark *m = c->top;
	while (m && (const char *)m > at) m = (const char *)m->skip > at ? m->skip : m->outer;
	return m;
}

/* The region that holds `at`: the region whose dynamic chunk it is in, or the
   scope of the context whose range it is in whose frame holds it. Anything
   else, such as a value on the machine stack, is the innermost scope's
   here. Most slots asked about are the innermost scope's own, so the
   search checks that scope first. Only this thread searches its context's
   scopes; when drains are checked, a search from another thread stops the
   program.

   It keeps no pointer to `at`: a list's push looks its handle up here, and
   the compiler declares to LLVM that the push keeps none
   (lib/codegen/runtime_facts.ml). */
zane_mark *zane_region_at(const void *at) {
	uintptr_t entry = zane_page_entry(at);
	if (entry == 0) return zane_self->top;
	if (!(entry & 1)) return (zane_mark *)entry;
	zane_context *c = (zane_context *)(entry & ~(uintptr_t)1);
	if (zane_checking && c != zane_self && c != zane_joining) zane_broken("another thread's scopes searched");
	zane_mark *top = c->top;
	if (top && (const char *)at >= (const char *)top) return top;
	zane_mark *m = zane_scope_holding(c, at);
	if (!m) zane_broken("an address in a context's range below its first scope");
	return m;
}

/* Every block is at least a word, and aligned to one. */
static int64_t zane_word(int64_t n) { return n < 8 ? 8 : (n + 7) / 8 * 8; }

/* Dynamic chunks come from the system directly, at a 1 MiB boundary, so
   that a drained one's pages can go back to it. A spare chunk is warm, its
   pages resident, or cold, its pages after the first given back: the first
   holds its header and the link of the list it is on. A drained chunk stays
   warm on its context, which keeps ZANE_WARM_KEPT of them for good and the
   rest while fewer than ZANE_COOLING of its later drains have passed, and
   a context going idle gives its warm ones to the pool, which keeps up to
   ZANE_POOL_WARM. Every other spare turns cold, and past ZANE_COLD_KEPT
   cold ones goes back to the system whole, as an oversized block's chunks
   always do. A region takes its context's latest warm spare first, then
   the pool's, then a cold one, whose pages come back zeroed when touched,
   then a new chunk. The pool's lists and every count change under
   `zane_memory`; a context's own warm list, only on its own thread. */
static zane_mapping *zane_spare, *zane_cold;
int64_t zane_warm_spares, zane_cold_spares, zane_cold_reuses;

static char *zane_reserve_for(zane_context *c, size_t bytes, char **raw);

#ifdef ZANE_SLABS
/* Windows gives back a reservation only whole, and a 1 MiB-aligned one costs
   an extra MiB of addresses, so chunks are carved from slabs of 64 MiB, or
   one of its own for a larger block. A slab counts its chunks that are live
   or warm. A cold chunk keeps its first page committed; one given back
   whole is decommitted entirely and only its slab's addresses remain. Once
   every chunk carved from a slab is cold or given back, and no more will be
   carved from it, its cold chunks leave the cold list and the slab goes back
   to the system. Slabs change under `zane_memory`. */
enum { ZANE_SLAB = 64 * ZANE_CHUNK };

typedef struct zane_slab {
	char *raw, *base;
	size_t bytes, carved;
	int64_t held;
} zane_slab;

static zane_slab *zane_carving;

static zane_slab *zane_slab_new(zane_context *c, size_t bytes) {
	zane_slab *s = calloc(1, sizeof *s);
	if (!s || !(s->base = zane_reserve_for(c, bytes, &s->raw)))
		zane_broken("out of addresses for a dynamic chunk");
	s->bytes = bytes;
	return s;
}

static void zane_slab_release(zane_slab *s) {
	for (zane_mapping **at = &zane_cold; *at;)
		if ((*at)->slab == s) {
			zane_ids_drop((char *)*at, ZANE_CHUNK);
			*at = (*at)->next;
			zane_cold_spares--;
		} else {
			at = &(*at)->next;
		}
	zane_release_addresses(s->raw, s->base, s->bytes);
	free(s);
}

/* `chunks` of a slab's chunks are cold or given back. */
static void zane_slab_drop(zane_slab *s, size_t chunks) {
	s->held -= (int64_t)chunks;
	if (s->held == 0 && s != zane_carving) zane_slab_release(s);
}
#endif

/* `size` bytes of new chunks, usable, for a region of context `c`. */
static zane_mapping *zane_chunks_new(zane_context *c, size_t size) {
	char *base;
#ifdef ZANE_SLABS
	pthread_mutex_lock(&zane_memory);
	zane_slab *s = zane_carving;
	if (size >= ZANE_SLAB) {
		s = zane_slab_new(c, size);
	} else if (!s || s->bytes - s->carved < size) {
		zane_slab *old = s;
		s = zane_carving = zane_slab_new(c, ZANE_SLAB);
		if (old && old->held == 0) zane_slab_release(old);
	}
	base = s->base + s->carved;
	s->carved += size;
	s->held += (int64_t)(size / ZANE_CHUNK);
	pthread_mutex_unlock(&zane_memory);
	zane_ids_add(base, size);
#elif defined(ZANE_WINDOW)
	(void)c;
	if (!(base = zane_window_take(size))) zane_broken("out of addresses for a dynamic chunk");
#else
	char *raw;
	if (!(base = zane_reserve_for(c, size, &raw))) zane_broken("out of addresses for a dynamic chunk");
	zane_ids_add(base, size);
#endif
	if (!zane_commit_range(base, size)) zane_broken("out of memory for a dynamic chunk");
	zane_mapping *m = (zane_mapping *)base;
#ifdef ZANE_SLABS
	m->slab = s;
#else
	m->slab = NULL;
#endif
	return m;
}

/* Chunks of `size` bytes from `m` given back to the system whole. */
static void zane_chunks_drop(zane_mapping *m, size_t size) {
#ifdef ZANE_SLABS
	/* The header is in the range decommitted, so its slab is read first. */
	zane_slab *slab = m->slab;
	zane_ids_drop((char *)m, size);
	zane_decommit_range((char *)m, size);
	pthread_mutex_lock(&zane_memory);
	zane_slab_drop(slab, size / ZANE_CHUNK);
	pthread_mutex_unlock(&zane_memory);
#elif defined(ZANE_WINDOW)
	zane_window_give((char *)m, size);
#else
	zane_ids_drop((char *)m, size);
	zane_release_addresses(NULL, (char *)m, size);
#endif
}

/* A drained chunk no context keeps warm turns cold, or goes back to the
   system past the cold chunks kept. */
static void zane_chill(zane_mapping *m) {
	size_t page = zane_page_bytes();
	if (!zane_decommit_range((char *)m + page, ZANE_CHUNK - page)) {
		zane_chunks_drop(m, ZANE_CHUNK);
		return;
	}
	pthread_mutex_lock(&zane_memory);
	if (zane_cold_spares < ZANE_COLD_KEPT) {
		m->next = zane_cold;
		zane_cold = m;
		zane_cold_spares++;
#ifdef ZANE_SLABS
		zane_slab_drop(m->slab, 1);
#endif
		pthread_mutex_unlock(&zane_memory);
		return;
	}
	pthread_mutex_unlock(&zane_memory);
	zane_chunks_drop(m, ZANE_CHUNK);
}

/* What a kept reservation counts against ZANE_WARM_SPAN_BYTES: a list's
   usable bytes. An unbounded pool's (zane_alloc_unbounded) lists one chunk
   however much of it was touched, so it counts nothing and the context
   keeps at most ZANE_WARM_POOLS of them instead. A list's span is never a
   single chunk, since it is larger than one. */
static int zane_span_pool(const zane_mapping *m) { return m->size == ZANE_CHUNK; }
static size_t zane_span_charge(const zane_mapping *m) { return zane_span_pool(m) ? 0 : m->size; }

/* A kept reservation unlisted from its context's, at `at`, and given
   back to the system whole. */
static void zane_span_drop(zane_context *c, zane_mapping **at) {
	zane_mapping *m = *at;
	*at = m->next;
	c->span_count--;
	c->span_bytes -= zane_span_charge(m);
	zane_release_addresses(m->raw, (char *)m, m->reserved);
}

/* Every reservation a context keeps, given back: when it goes idle, and
   when the system will not reserve addresses for a new one, since the
   kept reservations may be what uses up the addresses. */
static void zane_spans_give_back(zane_context *c) {
	while (c->spans) zane_span_drop(c, &c->spans);
}

/* A kept reservation of at least `reserved` addresses, unlisted from its
   context's, or null; a list's alone where `lists` is set. A list takes no
   pool's, whose pages may be resident far past where the list ends, which
   neither its size nor ZANE_WARM_SPAN_BYTES would then count. Only the
   context's own thread takes one, so that a subject region's call takes
   none of its spawner's. */
static zane_mapping *zane_span_take(zane_context *c, size_t reserved, int lists) {
	for (zane_mapping **at = &c->spans; c == zane_self && *at; at = &(*at)->next) {
		zane_mapping *m = *at;
		if (m->reserved >= reserved && !(lists && zane_span_pool(m))) {
			*at = m->next;
			c->span_count--;
			c->span_bytes -= zane_span_charge(m);
			return m;
		}
	}
	return NULL;
}

/* Addresses for `bytes` at a 1 MiB boundary (zane_reserve_aligned), or
   null. Where the system will not reserve them, the context gives its kept
   reservations back to the system first and reserves again. */
static char *zane_reserve_for(zane_context *c, size_t bytes, char **raw) {
	char *base = zane_reserve_aligned(bytes, raw);
	if (!base && c == zane_self && c->spans) {
		zane_spans_give_back(c);
		base = zane_reserve_aligned(bytes, raw);
	}
	return base;
}

/* A context's warm spares: the latest given back first, the earliest
   last. */
static void zane_keep_warm(zane_context *c, zane_mapping *m) {
	m->stamp = c->drains;
	m->prev = NULL;
	m->next = c->spare;
	if (c->spare) c->spare->prev = m;
	else c->spare_last = m;
	c->spare = m;
	c->warm++;
}

static zane_mapping *zane_take_warm(zane_context *c) {
	zane_mapping *m = c->spare;
	c->spare = m->next;
	if (c->spare) c->spare->prev = NULL;
	else c->spare_last = NULL;
	c->warm--;
	return m;
}

/* A context going idle gives its warm chunks to the pool, so an idle one
   never keeps the peak its last call reached; past what the pool keeps
   warm, they turn cold. */
void zane_give_spares(zane_context *c) {
	zane_spans_give_back(c);
	if (!c->spare) return;
	pthread_mutex_lock(&zane_memory);
	while (c->spare && zane_warm_spares < ZANE_POOL_WARM) {
		zane_mapping *m = zane_take_warm(c);
		m->next = zane_spare;
		zane_spare = m;
		zane_warm_spares++;
	}
	pthread_mutex_unlock(&zane_memory);
	while (c->spare) zane_chill(zane_take_warm(c));
}

/* Chunks of its own for one region: `size` bytes in all, a whole number of
   chunks, listed in the chunk map as the region's. A whole chunk is a warm
   spare of its context's or the pool's when there is one, else a cold one,
   made usable again, else a new one. A subject region on its call's
   thread takes no spare of its spawner's. */
static zane_mapping *zane_map(zane_mark *region, size_t size) {
	zane_context *c = region->context;
	zane_mapping *m = NULL;
	if (size == ZANE_CHUNK) {
		/* A subject region's call takes no spare of its spawner's. */
		if (c == zane_self && c->spare) {
			m = zane_take_warm(c);
		} else {
			int cold = 0;
			pthread_mutex_lock(&zane_memory);
			if ((m = zane_spare)) {
				zane_spare = m->next;
				zane_warm_spares--;
			} else if ((m = zane_cold)) {
				zane_cold = m->next;
				zane_cold_spares--;
				zane_cold_reuses++;
				cold = 1;
#ifdef ZANE_SLABS
				m->slab->held++;
#endif
			}
			pthread_mutex_unlock(&zane_memory);
			size_t page = zane_page_bytes();
			if (cold && !zane_commit_range((char *)m + page, ZANE_CHUNK - page))
				zane_broken("out of memory for a dynamic chunk");
		}
	}
	if (!m) m = zane_chunks_new(c, size);
	for (size_t at = 0; at < size; at += ZANE_CHUNK) zane_set_page((char *)m + at, (uintptr_t)region);
	m->size = size;
	m->reserved = 0;
	m->raw = NULL;
	m->boxed = 0;
	m->next = region->mappings;
	region->mappings = m;
	return m;
}

/* A drained list's reservation kept mapped, its pages resident, for the
   context's next list that grows past 1 MiB (zane_alloc_growable). The
   context keeps at most ZANE_WARM_SPANS of them, holding at most
   ZANE_WARM_SPAN_BYTES usable bytes: the reservations it has kept longest
   go back to the system to make room, and one larger than all of that goes back
   itself. An unbounded pool's is kept only while fewer than
   ZANE_WARM_POOLS are (zane_span_charge). */
static void zane_keep_span(zane_context *c, zane_mapping *m) {
	int pools = 0;
	for (zane_mapping *k = c->spans; k; k = k->next) pools += zane_span_pool(k);
	if (zane_span_charge(m) > ZANE_WARM_SPAN_BYTES || (zane_span_pool(m) && pools >= ZANE_WARM_POOLS)) {
		zane_release_addresses(m->raw, (char *)m, m->reserved);
		return;
	}
	while (c->spans && (c->span_count >= ZANE_WARM_SPANS || c->span_bytes + zane_span_charge(m) > ZANE_WARM_SPAN_BYTES)) {
		zane_mapping **oldest = &c->spans;
		while ((*oldest)->next) oldest = &(*oldest)->next;
		zane_span_drop(c, oldest);
	}
	m->stamp = c->drains;
	m->next = c->spans;
	c->spans = m;
	c->span_count++;
	c->span_bytes += zane_span_charge(m);
}

/* A region's chunks given back, whatever is still in them (memory.md
   §3.2): each leaves the chunk map, and a whole chunk stays warm for the
   next region of the same context, until it has sat unused through
   ZANE_COOLING of the context's drains past the ZANE_WARM_KEPT it keeps
   for good. A list's growable span is kept for the context's next list
   (zane_keep_span) or gives back its whole reservation, and an
   oversized block its chunks. */
void zane_unmap(zane_mark *region) {
	zane_context *c = region->context;
	if (region->mappings) c->drains++;
	while (region->mappings) {
		zane_mapping *m = region->mappings;
		region->mappings = m->next;
		for (size_t at = 0; at < m->size; at += ZANE_CHUNK) zane_set_page((char *)m + at, 0);
		if (m->reserved) zane_keep_span(c, m);
		else if (m->size != ZANE_CHUNK) zane_chunks_drop(m, m->size);
		else zane_keep_warm(c, m);
	}
	while (c->warm > ZANE_WARM_KEPT && c->drains - c->spare_last->stamp >= ZANE_COOLING) {
		zane_mapping *m = c->spare_last;
		c->spare_last = m->prev;
		c->spare_last->next = NULL;
		c->warm--;
		zane_chill(m);
	}
	for (zane_mapping **at = &c->spans; *at;) {
		if (c->drains - (*at)->stamp < ZANE_COOLING) at = &(*at)->next;
		else zane_span_drop(c, at);
	}
	region->heap = (zane_heap){ 0 };
	region->stacks = NULL;
}

/* Whether scope `m`'s frame stretches to `end`: it does while the scope is
   its context's innermost, by at least ZANE_STRETCH bytes and to a 16-byte
   boundary, as long as the frame stays within `most` bytes and the range
   (zane_internal.h). The frontier moves to its new end, and so does
   the end of the scope's heap. */
int zane_stretch(zane_mark *m, char *end, int64_t most) {
	zane_context *c = m->context;
	if (c->top != m) return 0;
	uintptr_t to = (uintptr_t)end, least = (uintptr_t)c->frontier + ZANE_STRETCH;
	if (to < least) to = least;
	to = (to + 15) & ~(uintptr_t)15;
	if (to - (uintptr_t)m > (uintptr_t)most || to > (uintptr_t)c->limit) return 0;
	c->frontier = m->heap.end = (char *)to;
	return 1;
}

/* Bytes from a region's frontier: where its heap has room, else in its
   frame, stretched to hold them, else in a fresh chunk, which becomes where
   the heap is. A block too large for any chunk is an oversized one, with
   chunks of its own (§3.1). A frame already past ZANE_STRETCHED, by its
   own slots or by a list that stretched it (list.c), may stretch by
   ZANE_STRETCH more, up to a chunk's size, so a small block after such a
   list, such as the record of the stack its old block goes to, takes no
   chunk of its own. The heap's own room is looked at inline in each
   caller, and the rest is out of line (zane_frontier_past), so that each
   caller's common path is the few instructions of a bump. */
static __attribute__((noinline)) char *zane_frontier_past(zane_mark *m, int64_t size, uintptr_t mask) {
	zane_heap *h = &m->heap;
	if (zane_is_island(m)) {
		/* A subject region has no frame to stretch. */
		uintptr_t at = ((uintptr_t)h->bump + mask) & ~mask;
		if (h->bump && at + (uintptr_t)size <= (uintptr_t)h->end) {
			h->bump = (char *)(at + (uintptr_t)size);
			return (char *)at;
		}
		if (size > ZANE_CHUNK - ZANE_LINE) {
			size_t chunks = ((size_t)size + ZANE_LINE + ZANE_CHUNK - 1) / ZANE_CHUNK;
			return (char *)zane_map(m, chunks * ZANE_CHUNK) + ZANE_LINE;
		}
		char *chunk = (char *)zane_map(m, ZANE_CHUNK);
		h->end = chunk + ZANE_CHUNK;
		h->bump = chunk + ZANE_LINE + size;
		return chunk + ZANE_LINE;
	}
	char *frontier = m->context->frontier;
	uintptr_t start = (((uintptr_t)(h->bump && h->end == frontier ? h->bump : frontier)) + mask) & ~mask;
	int64_t most = frontier - (char *)m;
	most = most > ZANE_STRETCHED && most <= ZANE_CHUNK - ZANE_STRETCH ? most + ZANE_STRETCH : ZANE_STRETCHED;
	if (zane_stretch(m, (char *)(start + (uintptr_t)size), most)) {
		h->bump = (char *)(start + (uintptr_t)size);
		return (char *)start;
	}
	if (size > ZANE_CHUNK - ZANE_LINE) {
		size_t chunks = ((size_t)size + ZANE_LINE + ZANE_CHUNK - 1) / ZANE_CHUNK;
		return (char *)zane_map(m, chunks * ZANE_CHUNK) + ZANE_LINE;
	}
	char *chunk = (char *)zane_map(m, ZANE_CHUNK);
	start = (uintptr_t)chunk + ZANE_LINE;
	h->end = chunk + ZANE_CHUNK;
	h->bump = (char *)(start + (uintptr_t)size);
	return (char *)start;
}

static inline __attribute__((always_inline)) char *zane_frontier_of(zane_mark *m, int64_t size, int64_t align) {
	zane_heap *h = &m->heap;
	uintptr_t mask = (uintptr_t)align - 1;
	uintptr_t start = ((uintptr_t)h->bump + mask) & ~mask;
	if (h->bump && start + (uintptr_t)size <= (uintptr_t)h->end) {
		h->bump = (char *)(start + (uintptr_t)size);
		return (char *)start;
	}
	return zane_frontier_past(m, size, mask);
}

/* Experimental pooled variants (list.c): exactly `size` bytes, aligned to
   a word, at a region's frontier, counted as a block out. */
char *zane_pool_frontier(zane_mark *m, int64_t size) {
	m->heap.live++;
	return zane_frontier_of(m, (size + 7) & ~(int64_t)7, 8);
}

/* The whole chunks an oversized block of `size` bytes takes, its mapping's
   header included. */
static size_t zane_span_bytes(int64_t size) {
	return ((size_t)size + ZANE_LINE + ZANE_CHUNK - 1) / ZANE_CHUNK * ZANE_CHUNK;
}

/* How many times a list's oversized block may grow in place, in bytes, over
   the size it is first made at. WebAssembly's reservations take memory
   (region.c), so there a list's is the span alone. */
#ifdef __wasm__
enum { ZANE_HEADROOM = 1 };
#else
enum { ZANE_HEADROOM = 64 };
#endif

/* An oversized block the region was given back, whose reservation holds
   `reserved` addresses, taken from the top of its stack, or null (memory.md
   §3.2): a list's block replaced by an overwrite, or left by a list whose
   region is still open, so the next block past 1 MiB there takes its pages
   rather than mapping fresh ones. One of `size` bytes is taken first, and
   else the smallest that fits, so a small block leaves a larger one for a
   later request that needs it. Only a block a list's reservation starts is
   looked at: a boxed payload's chunks (zane_map) have none, and stay for
   another boxed payload, and a pool's stays a pool's (zane_span_take). */
static char *zane_returned_span(zane_mark *region, int64_t size, size_t reserved) {
	zane_stack *best = NULL;
	for (zane_stack *s = region->stacks; s; s = s->next) {
		if (s->size <= ZANE_CHUNK - ZANE_LINE || s->align > ZANE_LINE || !s->top) continue;
		zane_mapping *m = (zane_mapping *)(s->top - ZANE_LINE);
		if (m->reserved < reserved || zane_span_pool(m)) continue;
		if (s->size == size) {
			best = s;
			break;
		}
		if (!best || s->size < best->size) best = s;
	}
	if (!best) return NULL;
	char *block = best->top;
	best->top = *(char **)block;
	return block;
}

/* A list's oversized block of `size` bytes in a region, at the start of a
   reservation of addresses `ZANE_HEADROOM` times its span, so that it grows
   in place as the list doubles (memory.md §3.6). Reserving costs addresses,
   not memory: only the usable bytes are charged, and only touched pages
   take RAM. Where a process may not reserve that many addresses, the
   reservation is the span alone. A reservation the region was given back,
   then one its context kept from a drained region, is taken before a new
   one, when it holds as many addresses; its pages are still resident, as
   far as its last list grew, and stay usable. Kept out of zane_alloc_held,
   whose every call would otherwise save the registers this rare path
   uses. */
__attribute__((noinline)) char *zane_alloc_growable(zane_mark *region, int64_t size) {
	size_t bytes = zane_span_bytes(size), reserved = bytes * ZANE_HEADROOM;
	int fits = reserved / ZANE_HEADROOM == bytes;
	size_t wanted = fits ? reserved : bytes;
	char *block = zane_returned_span(region, zane_word(size), wanted);
	if (block) {
		zane_extend(region, block, size);
		region->heap.live++;
		return block;
	}
	zane_context *c = region->context;
	char *raw = NULL, *base = NULL;
	zane_mapping *kept = zane_span_take(c, wanted, 1);
	if (kept) {
		base = (char *)kept;
		raw = kept->raw;
		reserved = kept->reserved;
		if (kept->size > bytes) bytes = kept->size;
	}
	if (!base && fits) base = zane_reserve_for(c, reserved, &raw);
	if (!base) base = zane_reserve_for(c, reserved = bytes, &raw);
	if (!base) zane_broken("out of addresses for a list's elements");
	zane_huge(base, reserved, 0, bytes);
	if (!zane_commit_range(base, bytes)) zane_broken("out of memory for a list's elements");
	zane_mapping *m = (zane_mapping *)base;
	for (size_t at = 0; at < bytes; at += ZANE_CHUNK) zane_set_page(base + at, (uintptr_t)region);
	m->size = bytes;
	m->reserved = reserved;
	m->raw = raw;
	m->boxed = 0;
	m->next = region->mappings;
	region->mappings = m;
	region->heap.live++;
	return base + ZANE_LINE;
}

/* Experimental pooled variants (docs/experiments/goose-comparison): a
   block of `ZANE_UNBOUNDED` bytes in a region, writable from the start and
   backed only where it is touched, as Goose reserves a data stack, so a
   pool in it never needs its room checked. Only its first chunk is in the
   chunk map: no caller looks up the region of an address past it. It is
   kept warm for the context's next pool, as a list's span is. */
char *zane_alloc_unbounded(zane_mark *region) {
	size_t total = (size_t)ZANE_UNBOUNDED + ZANE_CHUNK;
	zane_context *c = region->context;
	char *raw = NULL, *base = NULL;
	zane_mapping *kept = zane_span_take(c, total, 0);
	if (kept) {
		base = (char *)kept;
		raw = kept->raw;
		total = kept->reserved;
		zane_huge(base, total, 0, 0);
	}
	if (!base && !(base = zane_reserve_for(c, total, &raw))) zane_broken("out of addresses for a pool");
	/* A kept span was made usable only as far as its list grew. */
	if (!zane_commit_range(base, total)) zane_broken("out of memory for a pool");
	zane_mapping *m = (zane_mapping *)base;
	zane_set_page(base, (uintptr_t)region);
	m->size = ZANE_CHUNK;
	m->reserved = total;
	m->raw = raw;
	m->boxed = 0;
	m->next = region->mappings;
	region->mappings = m;
	region->heap.live++;
	return base + ZANE_LINE;
}

/* The oversized block at `block`, in `region`, grown in place to `size`
   bytes, or 0 when its reservation cannot hold them: what follows its
   usable bytes is made usable and listed as the region's. */
int zane_extend(zane_mark *region, char *block, int64_t size) {
	zane_mapping *m = (zane_mapping *)(block - ZANE_LINE);
	size_t bytes = zane_span_bytes(size);
	if (bytes > m->reserved) return 0;
	if (bytes > m->size) {
		zane_huge((char *)m, m->reserved, m->size, bytes);
		if (!zane_commit_range((char *)m + m->size, bytes - m->size))
			zane_broken("out of memory for a list's elements");
		for (size_t at = m->size; at < bytes; at += ZANE_CHUNK) zane_set_page((char *)m + at, (uintptr_t)region);
		m->size = bytes;
	}
	return 1;
}

/* The size class of a block of `size` bytes aligned to `align`, both
   already rounded to words, or -1 when no class holds it. */
static int64_t zane_class(int64_t size, int64_t align) {
	return align == 8 && size <= 8 * ZANE_CLASSES ? size / 8 - 1 : -1;
}

/* A region's stack of returned blocks of one size and alignment, if any
   has been returned there. */
zane_stack *zane_find_stack(zane_mark *m, int64_t size, int64_t align) {
	for (zane_stack *s = m->stacks; s; s = s->next)
		if (s->size == size && s->align == align) return s;
	return NULL;
}

/* The same stack, made the first time a block is returned to it. */
zane_stack *zane_stack_of(zane_mark *m, int64_t size, int64_t align) {
	zane_stack *s = zane_find_stack(m, size, align);
	if (s) return s;
	s = (zane_stack *)zane_frontier_of(m, sizeof *s, 8);
	*s = (zane_stack){ m->stacks, size, align, NULL };
	m->stacks = s;
	return s;
}

/* A block in a region: one returned there of the same size and alignment,
   or else new bytes from its frontier (§3.2). Emitted code calls this when
   its own inline path finds neither (docs/design/lowering.md §9). */
char *zane_alloc_held(zane_mark *region, int64_t size, int64_t align) {
	size = zane_word(size);
	if (align < 8) align = 8;
	zane_heap *h = &region->heap;
	int64_t class = zane_class(size, align);
	char *block;
	if (class >= 0) {
		block = h->classes[class];
		if (block) h->classes[class] = *(char **)block;
	} else {
		zane_stack *s = zane_find_stack(region, size, align);
		block = s ? s->top : NULL;
		if (block) s->top = *(char **)block;
	}
	if (!block) {
		if (size > ZANE_CHUNK - ZANE_LINE && align <= ZANE_LINE) return zane_alloc_growable(region, size);
		block = zane_frontier_of(region, size, align);
	}
	h->live++;
	return block;
}

char *zane_alloc(zane_mark *region, int64_t size, int64_t align) {
	zane_check_region(region);
	char *block = zane_alloc_held(region, size, align);
	return block;
}

/* A list's or a string's block of `size` bytes that must move into
   `region` (a type's move walk, lib/codegen/walks.ml, for a block past
   ZANE_CHUNK - ZANE_LINE bytes): a list's growable span (an oversized block
   with a reservation, zane_alloc_growable) in another region of the same
   context is the one block of its mapping, so the mapping itself leaves
   the old region's list for the new region's, and its chunks are the new
   region's in the chunk map, with no byte copied. Any other block is
   copied into a block of the new region as `copied` bytes and the old
   block returned. A list that LZW's decoder moves into its state each step is a
   megabyte that would be copied each time. */
enum { ZANE_REHOMED = 2 };

char *zane_relocate(zane_mark *region, char *old, int64_t size, int64_t align, int64_t copied) {
	if (zane_word(size) > ZANE_CHUNK - ZANE_LINE && align <= ZANE_LINE) {
		zane_mapping *m = (zane_mapping *)(old - ZANE_LINE);
		zane_mark *from = zane_region_at(old);
		if (m->reserved && m->boxed != 1 && !zane_span_pool(m) && from != region && from->context == region->context &&
		    !zane_is_island(from) && !zane_is_island(region)) {
			zane_check_region(region);
			for (zane_mapping **at = &from->mappings; *at; at = &(*at)->next)
				if (*at == m) {
					*at = m->next;
					m->next = region->mappings;
					region->mappings = m;
					m->boxed = ZANE_REHOMED;
					for (size_t b = 0; b < m->size; b += ZANE_CHUNK) zane_set_page((char *)m + b, (uintptr_t)region);
					from->heap.live--;
					region->heap.live++;
					return old;
				}
		}
	}
	char *fresh = zane_alloc(region, size, align);
	memcpy(fresh, old, (size_t)copied);
	zane_free(old, size, align);
	return fresh;
}

/* Every block past ZANE_CHUNK - ZANE_LINE bytes is the one block of its
   mapping, a cache line in: no frame holds one, since a frame stretches to
   at most a chunk with its record first, and no chunk's heap does. */
_Static_assert(sizeof(zane_mark) >= ZANE_LINE, "no frame holds an oversized block");

/* The stack a box's returned payload past 1 MiB goes to, apart from every
   other block's of its size: only another box's payload reuses its chunks
   (memory.md §3.6). Every other stack's alignment is a power of two. */
static int64_t zane_box_key(int64_t align) { return align + 1; }

/* A box's payload in a region (memory.md §3.6), as zane_alloc_held finds
   any block, except past 1 MiB: there it is a box's payload of its size
   returned there, or whole chunks of its own (zane_map), which lie within
   the program image's reach like every chunk (§3.1), and never an
   oversized span, which may lie anywhere and is a list's or a string's
   alone. Emitted code calls this for a payload no size class holds
   (lib/codegen/walks.ml, `take`). */
char *zane_box_held(zane_mark *region, int64_t size, int64_t align) {
	size = zane_word(size);
	if (align < 8) align = 8;
	if (size <= ZANE_CHUNK - ZANE_LINE || align > ZANE_LINE) return zane_alloc_held(region, size, align);
	zane_stack *s = zane_find_stack(region, size, zane_box_key(align));
	char *block = s ? s->top : NULL;
	if (block) s->top = *(char **)block;
	else {
		zane_mapping *m = zane_map(region, zane_span_bytes(size));
		m->boxed = 1;
		block = (char *)m + ZANE_LINE;
	}
	region->heap.live++;
	return block;
}

/* The same in a region checked first, as zane_alloc is. */
char *zane_box_in(zane_mark *region, int64_t size, int64_t align) {
	zane_check_region(region);
	return zane_box_held(region, size, align);
}

/* A block returned to its region, for the next of its size and alignment. */
void zane_free(char *block, int64_t size, int64_t align) {
	zane_mark *region = zane_region_at(block);
	size = zane_word(size);
	if (align < 8) align = 8;
	zane_check_region(region);
	/* A span zane_relocate handed over goes back to its context's kept
	   ones, where the next list past a chunk in any of its regions takes it
	   with its pages resident, rather than to this region's stack, which
	   only this region's next block of its size would take. */
	if (size > ZANE_CHUNK - ZANE_LINE && ((zane_mapping *)(block - ZANE_LINE))->boxed == ZANE_REHOMED &&
	    region->context == zane_self) {
		zane_mapping *m = (zane_mapping *)(block - ZANE_LINE);
		for (zane_mapping **at = &region->mappings; *at; at = &(*at)->next)
			if (*at == m) {
				*at = m->next;
				for (size_t b = 0; b < m->size; b += ZANE_CHUNK) zane_set_page((char *)m + b, 0);
				m->boxed = 0;
				zane_keep_span(region->context, m);
				region->heap.live--;
				return;
			}
	}
	int64_t class = zane_class(size, align);
	if (size > ZANE_CHUNK - ZANE_LINE && ((zane_mapping *)(block - ZANE_LINE))->boxed == 1) align = zane_box_key(align);
	char **top = class >= 0 ? &region->heap.classes[class] : &zane_stack_of(region, size, align)->top;
	*(char **)block = *top;
	*top = block;
	region->heap.live--;
}

/* How many blocks are out in every open region, for the runtime's own
   tests: each is counted until it is returned or its region drains. Only
   a test asks, between calls it has joined. */
int64_t zane_blocks(void) {
	int64_t n = 0;
	for (int32_t i = 0; i < zane_context_count; i++) {
		zane_context *c = __atomic_load_n(&zane_contexts[i], __ATOMIC_ACQUIRE);
		if (c)
			for (zane_mark *m = c->top; m; m = m->outer) n += m->heap.live;
	}
	return n;
}
