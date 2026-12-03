/* A waiting call holds back only its caller (concurrency.md §3.4), tested
   in C on its own: the timer a `register` waits on (zane_tick), and the
   stand-in thread the pool starts for a pool thread while that thread
   waits in a `register`, for a constant another thread is making, or for a
   worker pool to finish. The pool in this process has one thread from its
   start. Each check prints `yes` when it
   holds and `no` when it does not. */

#include "walks.h"

#include <time.h>
#ifdef _WIN32
#include <windows.h>
#endif

static int64_t test_now(void) {
#ifdef _WIN32
	LARGE_INTEGER count, rate;
	QueryPerformanceCounter(&count);
	QueryPerformanceFrequency(&rate);
	return (int64_t)((double)count.QuadPart * 1e9 / (double)rate.QuadPart);
#else
	struct timespec t;
	clock_gettime(CLOCK_MONOTONIC, &t);
	return (int64_t)t.tv_sec * 1000000000 + t.tv_nsec;
#endif
}

static void check(int ok) { puts(ok ? "yes" : "no"); }

static const int64_t MS = 1000000, S = 1000000000;

static int64_t started, set, done, saw;

/* A spawned `register` on a 1 ms timer, which runs until the flag is set or
   two seconds have passed. */
static void waiter(char *frame) {
	(void)frame;
	__atomic_store_n(&started, 1, __ATOMIC_RELEASE);
	int64_t deadline = zane_tick_start(MS);
	for (int i = 0; i < 2000 && !__atomic_load_n(&set, __ATOMIC_ACQUIRE); i++) deadline = zane_tick(MS, deadline);
	__atomic_store_n(&saw, __atomic_load_n(&set, __ATOMIC_ACQUIRE), __ATOMIC_RELEASE);
	__atomic_store_n(&done, 1, __ATOMIC_RELEASE);
}

static void setter(char *frame) {
	(void)frame;
	__atomic_store_n(&set, 1, __ATOMIC_RELEASE);
}

/* How many threads the pool runs now. */
static int64_t threads(void) {
	pthread_mutex_lock(&zane_pool);
	int64_t n = zane_threads;
	pthread_mutex_unlock(&zane_pool);
	return n;
}

/* Whether the pool reaches `n` threads within two seconds. */
static int reaches(int64_t n) {
	for (int i = 0; i < 2000; i++) {
		if (threads() == n) return 1;
		zane_sleep(MS);
	}
	return 0;
}

/* A constant the program's thread makes, and a spawned call that reads it. */
static int64_t constant_state, constant_read;

static void constant_reader(char *frame) {
	(void)frame;
	zane_constant_begin(&constant_state);
	__atomic_store_n(&constant_read, 1, __ATOMIC_RELEASE);
}

/* A step's frame as lowering lays it out (zane_step_frame). */
typedef struct {
	void *step, *test, *publish;
	char *element, *state;
	uint8_t result;
} step_frame;

static int64_t released;

/* A step that runs again at once until `released` is set. */
static void spinning_step(char *frame) {
	step_frame *f = (step_frame *)frame;
	f->result = !__atomic_load_n(&released, __ATOMIC_ACQUIRE);
}

static int64_t pool_ended;

/* A spawned call that makes a pool of one worker and ends it, which waits
   until the step returns false. */
static void pool_ender(char *frame) {
	(void)frame;
	void *p = zane_workers_new(0, NULL, 0, NULL, NULL, NULL, 0, NULL, 0);
	char handle[16];
	int64_t stamp = zane_handle_made(p);
	memcpy(handle, &p, sizeof p);
	memcpy(handle + sizeof p, &stamp, sizeof stamp);
	int64_t element = 0;
	zane_workers_start(handle, (char *)&element, sizeof element, NULL, spinning_step, NULL, NULL, NULL, 0, NULL, 1);
	void *const args[2] = { &p, NULL };
	zane_workers_free(args, NULL);
	__atomic_store_n(&pool_ended, 1, __ATOMIC_RELEASE);
}

static void releaser(char *frame) {
	(void)frame;
	__atomic_store_n(&released, 1, __ATOMIC_RELEASE);
}

void zane_main(void) {
	/* An interval below 1 is always ready: no first deadline, no wait. */
	check(zane_tick_start(0) == 0 && zane_tick_start(-5) == 0);
	check(zane_tick(0, 7) == 7);

	/* The wait lasts until the deadline, and the next deadline is one
	   interval on. */
	int64_t first = zane_tick_start(3 * MS);
	int64_t next = zane_tick(3 * MS, first);
	int64_t after = test_now();
	check(after >= first && next > first && (next - first) % (3 * MS) == 0);

	/* A deadline already past waits not at all, and missed ticks merge: the
	   next deadline is the first after now. The deadline is 21 s past on a
	   10 s timer, so a wait for any deadline would last about 9 s. The
	   check fails on a correct runtime only if the system keeps this thread
	   from running for a whole second. */
	int64_t late = zane_tick_start(10 * S) - 31 * S;
	int64_t before = test_now();
	next = zane_tick(10 * S, late);
	check(test_now() - before < S && next > before && (next - late) % (10 * S) == 0);

	/* A deadline past the largest time an int64_t holds becomes that time,
	   both as the first deadline and as the deadline after a tick. The tick's
	   own deadline here is already past, so it waits not at all. */
	check(zane_tick_start(INT64_MAX) == INT64_MAX);
	check(zane_tick(INT64_MAX, 1) == INT64_MAX);

	/* With one thread, a call spawned while the first waits still runs: the
	   waiting thread has a stand-in. Nothing here joins either call before
	   the waiter is done, so this thread runs neither. */
	check(zane_set_threads(1) == 1);
	zane_mark *scope = zane_scope_enter(0);
	char *w = test_frame(scope, 8), *s = test_frame(scope, 8);
	zane_spawn(w, waiter, NULL, NULL, 0);
	while (!__atomic_load_n(&started, __ATOMIC_ACQUIRE)) zane_sleep(MS / 10);
	zane_spawn(s, setter, NULL, NULL, 0);
	while (!__atomic_load_n(&done, __ATOMIC_ACQUIRE)) zane_sleep(MS / 10);
	zane_scope_drain(scope);
	check(saw == 1);

	/* A pool thread that waits for a constant the program's thread is
	   making has a stand-in: the pool runs a second thread until the
	   constant is made. The stand-in of the wait above leaves first. */
	check(reaches(1));
	check(zane_constant_begin(&constant_state) == 1);
	scope = zane_scope_enter(0);
	char *r = test_frame(scope, 8);
	zane_spawn(r, constant_reader, NULL, NULL, 0);
	check(reaches(2) && !__atomic_load_n(&constant_read, __ATOMIC_ACQUIRE));
	int64_t value = 7;
	zane_constant_end(&constant_state, (char *)&value, NULL);
	zane_scope_drain(scope);
	check(constant_read == 1);

	/* A pool thread that ends a pool whose step runs again at once has a
	   stand-in, which runs the call that lets the step return false. The
	   pool's own thread, busy with the step, would never run it. */
	check(reaches(1));
	scope = zane_scope_enter(0);
	char *e = test_frame(scope, 8), *l = test_frame(scope, 8);
	zane_spawn(e, pool_ender, NULL, NULL, 0);
	check(reaches(2));
	zane_spawn(l, releaser, NULL, NULL, 0);
	zane_scope_drain(scope);
	check(pool_ended == 1);
}
