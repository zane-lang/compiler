/* Accesses to outside state that conflict take turns (concurrency.md §4.5,
   docs/design/ffi.md ffi-F23): many spawned calls each make accesses to one
   or two of a few states, the pair in either order, some from inside
   another and some from calls that one spawns. The states are plain
   memory that nothing else guards, so ThreadSanitizer reports an overlap
   that the counts below miss. Each check prints `yes` when it holds and
   `no` when it does not. */

#include "scopes.h"

#include <sched.h>

static void check(int ok) { puts(ok ? "yes" : "no"); }

enum { CELLS = 4, CALLS = 48, TIMES = 40 };

/* A write leaves the two counts apart until it ends. */
static struct { int64_t first, second; } cells[CELLS];
static int64_t torn, writes[CELLS];

static uint64_t next(uint64_t *seed) {
	*seed = *seed * 6364136223846793005u + 1442695040888963407u;
	return *seed >> 33;
}

static void look(const zane_reach *s) {
	int64_t i = (int64_t)((char *)s->at - (char *)cells) / (int64_t)sizeof cells[0];
	if (cells[i].first != cells[i].second) __atomic_add_fetch(&torn, 1, __ATOMIC_RELAXED);
	if (!s->write) return;
	cells[i].first++;
	sched_yield();
	cells[i].second++;
	__atomic_add_fetch(&writes[i], 1, __ATOMIC_RELAXED);
}

/* What a call does inside another: `ordered` accesses never wait on a
   cycle, since each is to a state after its outer access's own. */
typedef struct {
	uint64_t seed;
	int64_t after, depth, ordered;
} work;

static void nested(work w);

static void run(char *frame) { nested(*(work *)frame); }

static void one_access(uint64_t *seed, work w) {
	zane_reach states[2];
	int64_t n = 0, from = w.ordered ? w.after + 1 : 0, last = 0;
	for (int64_t i = 0; i < 2 && from < CELLS; i++) {
		int64_t c = from + (int64_t)(next(seed) % (uint64_t)(CELLS - from));
		if (n && states[0].at == &cells[c]) break;
		states[n++] = (zane_reach){ &cells[c], next(seed) % 3 == 0 };
		if (c > last) last = c;
	}
	if (n == 0) return;
	zane_access a;
	zane_access_begin(&a, states, n, w.depth ? ZANE_ACCESS_CALLS_BACK : 0);
	for (int64_t i = 0; i < n; i++) look(&states[i]);
	if (w.depth) {
		work inner = { next(seed), last, w.depth - 1, w.ordered };
		zane_mark *scope = zane_scope_enter(0);
		if (next(seed) % 2) {
			char *frame = test_frame(scope, sizeof inner);
			memcpy(frame, &inner, sizeof inner);
			zane_spawn(frame, run, NULL, NULL, 0);
		}
		inner.seed = next(seed);
		nested(inner);
		zane_scope_drain(scope);
		/* Its C goes on after the callback. */
		for (int64_t i = 0; i < n; i++) look(&states[i]);
	}
	zane_access_end(&a);
}

static void nested(work w) {
	uint64_t seed = w.seed;
	int64_t times = w.after < 0 ? TIMES : 2;
	for (int64_t i = 0; i < times; i++) one_access(&seed, w);
}

static void all(int64_t depth, int64_t ordered) {
	zane_mark *scope = zane_scope_enter(0);
	for (int64_t i = 0; i < CALLS; i++) {
		work w = { (uint64_t)(i + 1) * 2654435761u, -1, depth, ordered };
		char *frame = test_frame(scope, sizeof w);
		memcpy(frame, &w, sizeof w);
		zane_spawn(frame, run, NULL, NULL, 0);
	}
	zane_scope_drain(scope);
}

static int whole(void) {
	int right = torn == 0;
	for (int i = 0; i < CELLS; i++) right &= cells[i].first == writes[i] && cells[i].second == writes[i] && writes[i] > 0;
	return right;
}

void zane_main(void) {
	check(zane_set_threads(4) == 1);
	all(0, 1);
	check(whole());
	/* From inside others, at a state after each. */
	all(2, 1);
	check(whole());
	/* In any order, so that accesses wait on each other in circles: all end,
	   and one overlaps another only while a callback suspends one of them. */
	all(2, 0);
	check(whole());
}
