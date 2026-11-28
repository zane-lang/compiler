/* A host that holds two objects of a generic distinct type of a reference
   struct, writes each through its library's exports and reads them back. A
   library named without a directory is the file of that name beside the
   host. */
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

static int run(const char *host, const char *name) {
	void *library = open_library(host, name);
	if (!library) {
		fprintf(stderr, "cannot load %s\n", name);
		return 2;
	}
	void *(*make)(int64_t) = (void *(*)(int64_t))find(library, "counted_new");
	void (*add)(void *, int64_t) = (void (*)(void *, int64_t))find(library, "counted_add");
	int64_t (*get)(const void *) = (int64_t (*)(const void *))find(library, "counted_get");
	int64_t (*count)(const void *) = (int64_t (*)(const void *))find(library, "counted_count");
	void (*end)(void *) = (void (*)(void *))find(library, "counted_end");
	void *a = make(10), *b = make(100);
	for (int64_t i = 1; i <= 50; i++) add(a, i);
	add(b, 7);
	printf("a: %lld after %lld adds, b: %lld after %lld\n", (long long)get(a), (long long)count(a), (long long)get(b),
	       (long long)count(b));
	fflush(stdout);
	end(b);
	end(a);
	fflush(stdout);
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
