/* The most elements a list's handle counts, 2^32 - 1 (memory.md §3.6), built
   with frame references, as a program is by default. A list of 2^31
   elements grows by one push, since its room doubled is cut to 2^32 - 1, and
   a list asked for one element more than 2^32 - 1 stops the program, by a
   push or by a request for room. The elements are single bytes that nothing
   writes, so the blocks take addresses and hardly any memory: a list is
   given its room, and its count is then set.

   A case that stops runs in a child, which ends with status 3 from a handler
   of the abort. */

#include "scopes.h"
#include "system.h"

#include <signal.h>

static const int64_t half = (int64_t)1 << 31, most = UINT32_MAX;

static void check(int ok) { puts(ok ? "yes" : "no"); }

static void aborted(int signal) {
	(void)signal;
	_exit(3);
}

/* An empty list given room for `n` bytes, and then counted as holding
   them. */
static void full(zane_list *list, int64_t n) {
	zane_list_new(list);
	zane_list_room(list, 1, n);
	list->count = (uint32_t)n;
}

static void grows(void) {
	zane_mark *scope = zane_scope_enter(0);
	zane_list *list = test_slot(scope, sizeof *list, 8, NULL);
	full(list, half);
	check(ZL_ROOM(list) == half);
	char *last = zane_list_push(list, 1);
	*last = 1;
	check(ZL_COUNT(list) == half + 1 && ZL_ROOM(list) == most && last == ZL_ITEMS(list) + half);
	zane_list_room(list, 1, most - ZL_COUNT(list));
	check(ZL_ROOM(list) == most);
	zane_free(ZL_ITEMS(list), ZL_ROOM_BYTES(list, 1), 8);
	zane_scope_drain(scope);
	check(zane_blocks() == 0);
}

/* The case `arg` that stops: a push onto a list of 2^32 - 1 elements, or
   room for 2^32 elements of an empty list. */
static void stops(const char *arg) {
	signal(SIGABRT, aborted);
	zane_mark *scope = zane_scope_enter(0);
	zane_list *list = test_slot(scope, sizeof *list, 8, NULL);
	if (strcmp(arg, "push") == 0) {
		full(list, most);
		zane_list_push(list, 1);
	} else {
		zane_list_new(list);
		zane_list_room(list, 1, most + 1);
	}
}

void zane_main(void) {
	if (child_case("stops")) {
		stops(child_arg());
		return;
	}
	grows();
	const char *message = "zane runtime: a list past 2^32 - 1 elements\n";
	check(child_stops("stops", "push", CHILD_NULL, TEST_NO_FD, 3, message));
	check(child_stops("stops", "room", CHILD_NULL, TEST_NO_FD, 3, message));
}
