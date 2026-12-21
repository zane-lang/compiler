/* A host whose library stops while the library's pool is busy (packages.md
   §6.3, §8.1). One host thread calls `stop_pair`, whose two spawned calls
   sleep in C for 3 seconds; the main thread waits until they have started and then
   calls `stop_at` with an index past the end of an array. The stop ends the
   whole process at once, so neither call's return is ever printed. A
   runtime that ran the library's destructor on the way out would join the
   pool's threads first, and the first thread would print its result; a
   runtime that ended the process by `exit` would also run `ran_atexit`,
   which prints a line whatever the pool's threads are doing. A library
   named without a directory is the file of that name beside the
   host. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#include <windows.h>
#else
#include <dlfcn.h>
#include <pthread.h>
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

static int64_t (*pair)(int64_t);

/* Two spawned calls on the library's pool that sleep 3 seconds each. */
#ifdef _WIN32
static DWORD WINAPI busy(LPVOID unused) {
#else
static void *busy(void *unused) {
#endif
	(void)unused;
	printf("the pair returned %lld\n", (long long)pair(3000));
	fflush(stdout);
	return 0;
}

/* Never runs: a stop ends the process without `atexit` handlers. */
static void ran_atexit(void) {
	printf("the atexit handler ran\n");
	fflush(stdout);
}

static void nap(int ms) {
#ifdef _WIN32
	Sleep((DWORD)ms);
#else
	struct timespec t = { ms / 1000, (long)(ms % 1000) * 1000000L };
	nanosleep(&t, NULL);
#endif
}

int main(int argc, char **argv) {
#ifdef _WIN32
	/* The output is compared byte for byte, so a newline the host prints
	   stays one byte, as the libraries' consoles write it. */
	_setmode(_fileno(stdout), _O_BINARY);
#endif
	if (argc < 2) return 2;
	void *library = open_library(argv[0], argv[1]);
	if (!library) {
		fprintf(stderr, "cannot load %s\n", argv[1]);
		return 2;
	}
	pair = (int64_t (*)(int64_t))find(library, "stop_pair");
	int64_t (*at)(int64_t) = (int64_t (*)(int64_t))find(library, "stop_at");
	int64_t (*begun)(void) = (int64_t (*)(void))find(library, "stop_begun");
	if (!pair || !at || !begun) return 2;
	if (atexit(ran_atexit)) return 2;
	printf("in range: %lld\n", (long long)at(3));
	fflush(stdout);
#ifdef _WIN32
	if (!CreateThread(NULL, 0, busy, NULL, 0, NULL)) return 2;
#else
	pthread_t thread;
	if (pthread_create(&thread, NULL, busy, NULL)) return 2;
#endif
	/* Wait until both spawned calls sleep in C, for at most 10 seconds. */
	int waited = 0;
	while (begun() < 2) {
		if (waited >= 10000) return 2;
		nap(1);
		waited++;
	}
	printf("stopping\n");
	fflush(stdout);
	printf("out of range: %lld\n", (long long)at(4));
	fflush(stdout);
	return 0;
}
