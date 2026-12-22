/* A host that calls a library's exports from two threads at once, each of
   which writes one foreign capability (concurrency.md §4.5, §4.7): no two
   writes overlap. Then one thread's loop holds the capability and calls
   back in to read an object, while the other's call has that object and
   waits for the capability: both end. A library named without a directory
   is the file of that name beside the host. */
#define _POSIX_C_SOURCE 200809L

#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#include <windows.h>
#else
#include <dlfcn.h>
#include <time.h>
#endif

static void *open_library(const char *host, const char *name) {
	char path[4096];
	const char *slash = NULL;
	for (const char *c = host; *c; c++)
		if (*c == '/' || *c == '\\') slash = c;
	if (strchr(name, '/') || strchr(name, '\\')) snprintf(path, sizeof path, "%s", name);
	else if (slash) snprintf(path, sizeof path, "%.*s/%s", (int)(slash - host), host, name);
	else snprintf(path, sizeof path, "./%s", name);
#ifdef _WIN32
	return (void *)LoadLibraryA(path);
#else
	return dlopen(path, RTLD_NOW | RTLD_LOCAL);
#endif
}

static void *find(void *library, const char *name) {
#ifdef _WIN32
	return (void *)GetProcAddress((HMODULE)library, name);
#else
	return dlsym(library, name);
#endif
}

static void pause_ms(int ms) {
#ifdef _WIN32
	Sleep((DWORD)ms);
#else
	struct timespec t = { ms / 1000, (long)(ms % 1000) * 1000000 };
	nanosleep(&t, NULL);
#endif
}

static int64_t (*cell_bump)(void), (*held_bump)(void *), (*held_peek)(const void *);
static void *held;
static int bumping;
static int64_t peeked;
static pthread_t other;

static void *bump_cell(void *arg) {
	(void)arg;
	for (int i = 0; i < 2; i++) cell_bump();
	return NULL;
}

static void *bump_held(void *arg) {
	(void)arg;
	__atomic_store_n(&bumping, 1, __ATOMIC_RELEASE);
	held_bump(held);
	return NULL;
}

/* Called by the loop, once the other thread has had time to take the object
   and wait for the capability. */
static void hook(void) {
	pthread_create(&other, NULL, bump_held, NULL);
	while (!__atomic_load_n(&bumping, __ATOMIC_ACQUIRE)) pause_ms(1);
	pause_ms(100);
	peeked = held_peek(held);
}

static int run(const char *host, const char *name) {
	void *library = open_library(host, name);
	if (!library) {
		fprintf(stderr, "cannot load %s\n", name);
		return 2;
	}
	cell_bump = (int64_t (*)(void))find(library, "cell_bump");
	held_bump = (int64_t (*)(void *))find(library, "held_bump");
	held_peek = (int64_t (*)(const void *))find(library, "held_peek");
	int64_t (*overlapped)(void) = (int64_t (*)(void))find(library, "cell_overlapped");
	pthread_t one, two;
	pthread_create(&one, NULL, bump_cell, NULL);
	pthread_create(&two, NULL, bump_cell, NULL);
	pthread_join(one, NULL);
	pthread_join(two, NULL);
	printf("two threads overlap %lld\n", (long long)overlapped());
	held = ((void *(*)(void))find(library, "held_new"))();
	bumping = 0;
	((void (*)(void (*)(void)))find(library, "taken_hook"))(hook);
	((int64_t (*)(void))find(library, "cell_drive"))();
	pthread_join(other, NULL);
	printf("the loop read %lld\n", (long long)peeked);
	fflush(stdout);
	((void (*)(void *))find(library, "held_end"))(held);
	return 0;
}

int main(int argc, char **argv) {
#ifdef _WIN32
	/* The output is compared byte for byte, so a newline the host prints
	   stays one byte, as the libraries' consoles write it. */
	_setmode(_fileno(stdout), _O_BINARY);
#endif
	for (int i = 1; i < argc; i++) {
		int status = run(argv[0], argv[i]);
		if (status) return status;
	}
	return 0;
}
