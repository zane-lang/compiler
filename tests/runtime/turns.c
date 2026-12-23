/* Two calls whose callbacks each need the state the other holds would wait
   forever, so one callback's access overlaps the other call, which its own
   callback suspends (docs/design/ffi.md ffi-F23). It overlaps nothing else:
   not a call whose C runs, and the suspended call does not go on before the
   access ends. Each step here waits for the step before it, so the order of the
   accesses does not depend on the scheduler. Each check prints `yes` when
   it holds and `no` when it does not. */

#include "scopes.h"

static void check(int ok) { puts(ok ? "yes" : "no"); }

static const int64_t MS = 1000000;
static const char left, right;

/* An access to one state: `inside` once it runs, over when `leave` is set,
   and `gone` once it has given the state back. `callback` runs within it. */
typedef struct held {
	const char *state;
	int write;
	void (*callback)(void);
	int inside, leave, gone;
} held;

static int get(int *flag) { return __atomic_load_n(flag, __ATOMIC_ACQUIRE); }
static void set(int *flag) { __atomic_store_n(flag, 1, __ATOMIC_RELEASE); }

/* Whether `flag` is set within `ms`. */
static int soon(int *flag, int64_t ms) {
	for (int64_t i = 0; i < ms && !get(flag); i++) zane_sleep(MS);
	return get(flag);
}

static void hold(held *h) {
	zane_reach state = { h->state, h->write };
	zane_access a;
	zane_access_begin(&a, &state, 1, h->callback ? ZANE_ACCESS_CALLS_BACK : 0);
	set(&h->inside);
	if (h->callback) h->callback();
	while (!get(&h->leave)) zane_sleep(MS);
	zane_access_end(&a);
	set(&h->gone);
}

static void run(char *frame) { hold(*(held **)frame); }

static void spawn(zane_mark *scope, held *h) {
	char *frame = test_frame(scope, 8);
	memcpy(frame, &h, sizeof h);
	zane_spawn(frame, run, NULL, NULL, 0);
}

/* `one` reads the left state and `two` the right; beside each, a plain call
   reads the same state. Then a callback in `one` writes the right state,
   and a callback in `two` the left state. */
static held one, two, beside_left, beside_right, in_one, in_two, also_in_one;
static int go, go_also;

static void from_one(void) {
	zane_mark *scope = zane_scope_enter(0);
	while (!get(&go)) zane_sleep(MS);
	spawn(scope, &in_one);
	while (!get(&go_also)) zane_sleep(MS);
	if (also_in_one.state) spawn(scope, &also_in_one);
	zane_scope_drain(scope);
}

static void from_two(void) {
	while (!get(&go)) zane_sleep(MS);
	hold(&in_two);
}

static zane_mark *start(int also) {
	go = go_also = 0;
	one = (held){ .state = &left, .callback = from_one, .leave = 1 };
	two = (held){ .state = &right, .callback = from_two, .leave = 1 };
	beside_left = (held){ .state = &left };
	beside_right = (held){ .state = &right };
	in_one = (held){ .state = &right, .write = 1 };
	in_two = (held){ .state = &left, .write = 1, .leave = 1 };
	also_in_one = (held){ .state = also ? &right : NULL, .write = 1, .leave = 1 };
	held *all[] = { &one, &two, &beside_left, &beside_right };
	zane_mark *scope = zane_scope_enter(0);
	for (int i = 0; i < 4; i++) {
		spawn(scope, all[i]);
		check(soon(&all[i]->inside, 20000));
	}
	set(&go);
	return scope;
}

/* No write starts while the plain call that reads its state runs, and one
   starts once that ends. */
static void beside_running(void) {
	zane_mark *scope = start(0);
	check(!soon(&in_one.inside, 200));
	check(!get(&in_two.inside));
	set(&beside_right.leave);
	check(soon(&in_one.inside, 20000));
	check(!get(&in_two.inside));
	set(&in_one.leave);
	set(&go_also);
	set(&beside_left.leave);
	zane_scope_drain(scope);
	check(get(&in_two.gone) && get(&one.gone) && get(&two.gone));
}

/* While the write from `one` overlaps `two`, a second one from `one` waits
   on a cycle with the write from `two`, which may then overlap `one`. But
   it does not go back to `two`'s C before the first write ends. */
static void beside_overlap(void) {
	zane_mark *scope = start(1);
	set(&beside_right.leave);
	check(soon(&in_one.inside, 20000));
	set(&go_also);
	check(!soon(&also_in_one.inside, 100));
	set(&beside_left.leave);
	check(soon(&in_two.inside, 20000));
	check(!soon(&in_two.gone, 200));
	check(!get(&two.gone));
	set(&in_one.leave);
	zane_scope_drain(scope);
	check(get(&in_two.gone) && get(&also_in_one.gone) && get(&one.gone) && get(&two.gone));
}

/* A handle whose free function writes the left state and meanwhile calls
   back in, where a spawned call writes that state too. */
static held in_free;

static void free_handle(void *const *args, void *result) {
	(void)args;
	(void)result;
	in_free = (held){ .state = &left, .write = 1, .leave = 1 };
	zane_reach state = { &left, 1 };
	zane_access a;
	zane_access_begin(&a, &state, 1, 0);
	zane_mark *scope = zane_scope_enter(0);
	spawn(scope, &in_free);
	/* Another thread takes the call, since this one does not join it yet. */
	int within = soon(&in_free.gone, 20000);
	check(within);
	if (within) zane_scope_drain(scope);
	zane_access_end(&a);
	if (!within) zane_scope_drain(scope);
}

static void end_handle(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	(void)with;
	(void)extra;
	(void)w;
	(void)depth;
	zane_handle_end(at, free_handle);
}

static const zane_type handle_type = { NULL, end_handle, NULL, NULL, NULL };

/* The call's outermost scope, which ends as the call is joined, holds the
   handle. */
static void make_handle(char *frame) {
	(void)frame;
	static char object;
	char *slot = test_slot(zane_self->top, 16, 8, NULL);
	void *made = &object;
	int64_t stamp = zane_handle_made(made);
	memcpy(slot, &made, 8);
	memcpy(slot + 8, &stamp, 8);
	zane_hold(slot, &handle_type);
}

/* The accesses of a call spawned from a free function are within the release,
   also while the release runs for a finished call. */
static void inside_release(void) {
	zane_mark *scope = zane_scope_enter(0);
	zane_spawn(test_frame(scope, 8), make_handle, NULL, NULL, 0);
	zane_scope_drain(scope);
	check(get(&in_free.gone));
}

void zane_main(void) {
	check(zane_set_threads(12) == 1);
	beside_running();
	beside_overlap();
	inside_release();
}
