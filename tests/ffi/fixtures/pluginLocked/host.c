/* A host that writes a Zane object owning a foreign handle on one thread
   while another reads it (concurrency.md §4.5, §4.7): every read must find
   the handle's C object between bumps, never during one. A library named
   without a directory is the file of that name beside the host. */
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
#endif

enum { STEPS = 20000 };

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

struct race {
	void (*step)(void *);
	int64_t (*even)(const void *);
	void *meter;
	int done;
	int64_t reads, uneven;
};

static void *writer(void *arg) {
	struct race *r = arg;
	for (int i = 0; i < STEPS; i++) r->step(r->meter);
	__atomic_store_n(&r->done, 1, __ATOMIC_RELEASE);
	return NULL;
}

static void *reader(void *arg) {
	struct race *r = arg;
	do {
		if (!r->even(r->meter)) r->uneven++;
		r->reads++;
	} while (!__atomic_load_n(&r->done, __ATOMIC_ACQUIRE));
	return NULL;
}

static int run(const char *host, const char *name) {
	void *library = open_library(host, name);
	if (!library) {
		fprintf(stderr, "cannot load %s\n", name);
		return 2;
	}
	void *(*make)(void) = (void *(*)(void))find(library, "meter_new");
	struct race r = { (void (*)(void *))find(library, "meter_step"), (int64_t (*)(const void *))find(library, "meter_even"),
			  make(), 0, 0, 0 };
	int64_t (*steps)(const void *) = (int64_t (*)(const void *))find(library, "meter_steps");
	void (*end)(void *) = (void (*)(void *))find(library, "meter_end");
	pthread_t w, q;
	pthread_create(&q, NULL, reader, &r);
	pthread_create(&w, NULL, writer, &r);
	pthread_join(w, NULL);
	pthread_join(q, NULL);
	printf("steps %lld, read %s, uneven %lld\n", (long long)steps(r.meter), r.reads > 0 ? "yes" : "no", (long long)r.uneven);
	fflush(stdout);
	end(r.meter);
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
