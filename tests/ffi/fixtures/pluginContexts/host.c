/* A host of a library whose exported lambda `tally_add` is also the
   callback a foreign method of the library passes a context: the host
   writes a C-held object through `tally_add`, then has the library pass a
   `Tally` of its own to C as `ctx_twice`'s context, with `add` as the
   callback, which must reach the lambda through the context's entry. A
   library named without a directory is the file of that name beside the
   host. */
#include <stddef.h>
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
	void *(*make)(int64_t) = (void *(*)(int64_t))find(library, "tally_new");
	int64_t (*add)(void *, int64_t) = (int64_t (*)(void *, int64_t))find(library, "tally_add");
	int64_t (*total)(const void *) = (int64_t (*)(const void *))find(library, "tally_total");
	int64_t (*local)(int64_t) = (int64_t (*)(int64_t))find(library, "tally_local");
	void (*end)(void *) = (void (*)(void *))find(library, "tally_end");
	if (!make || !add || !total || !local || !end) return 2;
	void *a = make(10);
	printf("added: %lld\n", (long long)add(a, 3));
	printf("total: %lld\n", (long long)total(a));
	printf("local: %lld\n", (long long)local(100));
	printf("total after: %lld\n", (long long)total(a));
	fflush(stdout);
	end(a);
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
