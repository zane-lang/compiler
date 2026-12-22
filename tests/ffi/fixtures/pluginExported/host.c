/* A host (packages.md §8.1) of a plugin whose export line names a library
   with C of its own: it finds that C by its C names (§8.3), and defines
   some of the names itself, as a host that uses the same C library may,
   which each plugin's own C must not reach. */
#define _POSIX_C_SOURCE 200809L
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

typedef struct {
	int64_t version;
	int64_t (*enter)(int64_t);
} clip_table;
#ifdef __APPLE__
/* What a Mach-O thread-local variable's symbol names (`plugin/host.c`). */
typedef struct { void *(*thunk)(void *); unsigned long key, offset; } tlv_descriptor;
#endif

/* The host's own, of the plugin's names. */
int64_t clip_count = -1;
int64_t clip_weak(int64_t x) { return -1000 * x; }
int64_t clip_assembled(int64_t x) { return -2000 * x; }
int64_t level_of(int64_t x) { return -3000 * x; }

static void *open_library(const char *host, const char *name) {
	char path[4096];
	const char *slash = NULL;
	if (!strchr(name, '/') && !strchr(name, '\\')) {
		for (const char *c = host; *c; c++)
			if (*c == '/' || *c == '\\') slash = c;
	}
	if (slash) snprintf(path, sizeof path, "%.*s/%s", (int)(slash - host), host, name);
	else if (!strchr(name, '/') && !strchr(name, '\\')) snprintf(path, sizeof path, "./%s", name);
	else snprintf(path, sizeof path, "%s", name);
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

typedef int64_t (*call)(int64_t);

static void show(void *library, const char *name) {
	call f = (call)find(library, name);
	if (f) printf("%s: %lld\n", name, (long long)f(5));
	else printf("%s: not offered\n", name);
}

static int seen(void *library) {
	void *found = find(library, "clip_seen");
	int64_t (*twice)(void) = (int64_t (*)(void))find(library, "clip_seen_twice");
#if defined(_WIN32)
	/* A DLL cannot export a thread-local variable. */
	return twice && !found;
#elif defined(__APPLE__)
	int64_t *value = found ? (int64_t *)((tlv_descriptor *)found)->thunk(found) : NULL;
	return twice && value && (*value = 21, twice() == 42);
#else
	int64_t *value = (int64_t *)found;
	return twice && value && (*value = 21, twice() == 42);
#endif
}

static void run(void *library, const char *which) {
	printf("-- %s\n", which);
	show(library, "amp_raise");
	show(library, "amp_enter");
	show(library, "clip_gain");
	show(library, "clip_entry");
	show(library, "clip_scaled");
	show(library, "clip_weak");
	show(library, "clip_assembled");
	show(library, "level_of");
	show(library, "level_unused");
	show(library, "quiet_entry");
	const clip_table *table = (const clip_table *)find(library, "clip_plugin");
	if (table) printf("clip_plugin: version %lld, enters %lld\n", (long long)table->version, (long long)table->enter(5));
	else printf("clip_plugin: not offered\n");
	int64_t *count = (int64_t *)find(library, "clip_count");
	printf("clip_count: %s\n", count && *count > 0 && clip_count == -1 ? "the plugin's own" : "the host's");
	printf("clip_seen: %s\n", seen(library) ? "right" : "wrong");
#ifdef _WIN32
	/* COFF has no visibility, so the DLL offers it (docs/design/ffi.md ffi-F9). */
	printf("clip_hidden: %s\n", find(library, "clip_hidden") ? "not offered" : "missing");
#else
	show(library, "clip_hidden");
#endif
}

int main(int argc, char **argv) {
#ifdef _WIN32
	_setmode(_fileno(stdout), _O_BINARY);
#endif
	for (int i = 1; i < argc && i < 3; i++) {
		void *library = open_library(argv[0], argv[i]);
		if (!library) {
			fprintf(stderr, "cannot load %s\n", argv[i]);
			return 1;
		}
		run(library, i == 1 ? "first library" : "second library");
	}
	return 0;
}
