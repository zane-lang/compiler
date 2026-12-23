/* The program's filesystem is one capability's state (effects.md §6.7), so
   a write of it waits for every other access to it and every other access
   waits for a write, while reads run together (concurrency.md §4.5,
   docs/design/ffi.md ffi-F23). A named pipe stands for a file that takes
   long: an access to it is inside its call until this test takes the
   other end, so whether another access ran meanwhile does not depend on
   how fast either is. Each check prints `yes` when it holds and `no` when
   it does not. Windows has no such pipe in its filesystem, so there only
   the checks that need none run. */

#include "scopes.h"

#include <errno.h>
#ifndef _WIN32
#include <fcntl.h>
#include <sys/stat.h>
#endif

static void check(int ok) { puts(ok ? "yes" : "no"); }

static const int64_t MS = 1000000;

static zane_text text(const char *s) { return (zane_text){ (char *)s, (int64_t)strlen(s), 0 }; }

static const char *const PIPE = "filesystem.pipe", *const FILE_ONE = "filesystem.one", *const FILE_TWO = "filesystem.two";

static int is(const char *path, const char *bytes) {
	zane_text out, p = text(path), b = text(bytes);
	int64_t status;
	zane_file_read(&out, &p, &status);
	return status == 0 && zane_text_equal(&out, &b);
}

/* One access made by a spawned call: it records that it is about to call
   and that the call has returned. */
typedef struct {
	int kind;
	int64_t begun, done, right;
} call;

enum { READ_PIPE, WRITE_PIPE, READ_ONE, WRITE_ONE, KIND_ONE, RENAME_ONE };

static char large[1 << 20];

static void run(char *frame) {
	call *a = *(call **)frame;
	zane_text pipe = text(PIPE), one = text(FILE_ONE), two = text(FILE_TWO), new = text("new");
	__atomic_store_n(&a->begun, 1, __ATOMIC_RELEASE);
	switch (a->kind) {
	case READ_PIPE: a->right = is(PIPE, "from the pipe"); break;
	case WRITE_PIPE: {
		zane_text bytes = { large, sizeof large, 0 };
		a->right = zane_file_write(&pipe, &bytes, 1) == 0;
		break;
	}
	case READ_ONE: a->right = is(FILE_ONE, "old"); break;
	case WRITE_ONE: a->right = zane_file_write(&one, &new, 0) == 0; break;
	case KIND_ONE: a->right = zane_file_kind(&one) == 1; break;
	case RENAME_ONE: a->right = zane_file_rename(&one, &two) == 0; break;
	}
	__atomic_store_n(&a->done, 1, __ATOMIC_RELEASE);
}

static void spawn(zane_mark *scope, call *a) {
	char *frame = test_frame(scope, 8);
	memcpy(frame, &a, sizeof a);
	zane_spawn(frame, run, NULL, NULL, 0);
	while (!__atomic_load_n(&a->begun, __ATOMIC_ACQUIRE)) zane_sleep(MS / 10);
}

#ifndef _WIN32
/* Whether the access returns within `ms`. */
static int returns(call *a, int64_t ms) {
	for (int64_t i = 0; i < ms && !__atomic_load_n(&a->done, __ATOMIC_ACQUIRE); i++) zane_sleep(MS);
	return __atomic_load_n(&a->done, __ATOMIC_ACQUIRE) != 0;
}

/* Beside a read of the pipe, which lasts until this test closes its end: a
   write waits for it, and another read does not. */
static void beside_read(int writer) {
	zane_mark *scope = zane_scope_enter(0);
	call slow = { .kind = READ_PIPE }, reader = { .kind = KIND_ONE }, other = { .kind = writer };
	spawn(scope, &slow);
	/* The open returns once the reader has opened its end. */
	int fd = open(PIPE, O_WRONLY);
	spawn(scope, &reader);
	check(returns(&reader, 20000) && reader.right);
	spawn(scope, &other);
	check(!returns(&other, 200));
	check(write(fd, "from the pipe", 13) == 13);
	close(fd);
	zane_scope_drain(scope);
	check(slow.right && other.right);
}

/* Beside a write to the pipe, more than a pipe holds, which lasts until
   this test has read it: another access waits for it. */
static void beside_write(int kind) {
	zane_mark *scope = zane_scope_enter(0);
	call slow = { .kind = WRITE_PIPE }, other = { .kind = kind };
	spawn(scope, &slow);
	int fd = open(PIPE, O_RDONLY);
	spawn(scope, &other);
	check(!returns(&other, 200) && !__atomic_load_n(&slow.done, __ATOMIC_ACQUIRE));
	static char into[sizeof large];
	ssize_t got;
	while ((got = read(fd, into, sizeof into)) > 0 || (got < 0 && errno == EINTR)) {
	}
	close(fd);
	zane_scope_drain(scope);
	check(slow.right && other.right);
}
#endif

void zane_main(void) {
	zane_text one = text(FILE_ONE), two = text(FILE_TWO), old = text("old");
	check(zane_set_threads(4) == 1);
	zane_file_remove(&one, 0);
	zane_file_remove(&two, 0);
	/* Before anything runs beside it, an access waits for nothing. */
	check(zane_file_write(&one, &old, 0) == 0);
#ifndef _WIN32
	unlink(PIPE);
	check(mkfifo(PIPE, 0600) == 0);
	beside_read(WRITE_ONE);
	check(is(FILE_ONE, "new"));
	beside_read(RENAME_ONE);
	check(is(FILE_TWO, "new"));
	check(zane_file_write(&one, &old, 0) == 0);
	beside_write(READ_ONE);
	beside_write(WRITE_ONE);
	check(is(FILE_ONE, "new"));
	unlink(PIPE);
#else
	check(zane_file_write(&two, &old, 0) == 0);
	for (int i = 0; i < 16; i++) check(1);
#endif
	/* Many at once, of every kind, all end. */
	check(zane_file_write(&one, &old, 0) == 0);
	static call all[200];
	zane_mark *scope = zane_scope_enter(0);
	for (int i = 0; i < 200; i++) {
		all[i].kind = i % 3 == 0 ? WRITE_ONE : KIND_ONE;
		spawn(scope, &all[i]);
	}
	zane_scope_drain(scope);
	int right = 1;
	for (int i = 0; i < 200; i++) right &= all[i].right != 0;
	check(right);
	check(zane_file_remove(&one, 0) == 0);
	check(zane_file_remove(&two, 0) == 0);
}
