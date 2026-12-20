/* A host that passes a Zane library values whose lists are `zane_span`
   views and reads the values it lends back (packages.md §8.2, ffi.md
   §3.3): it feeds a mixer two blocks of samples and queues events, laid
   out as C lays them out, then reads the events and the latest block the
   mixer lends it, each in C's layout with its padding zero, and reads the
   latest block again after its next mutable call. A library named without
   a directory is the file of that name beside the host. */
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

typedef struct {
	const void *data;
	size_t count;
} view;

typedef struct {
	int64_t time;
	uint8_t code;
	float value;
} event;

typedef struct {
	int32_t channel;
	view samples;
} block;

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

static void print_block(const char *label, block b) {
	printf("%s %d:", label, b.channel);
	for (size_t i = 0; i < b.samples.count; i++) printf(" %g", ((const float *)b.samples.data)[i]);
	printf("\n");
}

static int run(const char *host, const char *name) {
	void *library = open_library(host, name);
	if (!library) {
		fprintf(stderr, "cannot load %s\n", name);
		return 1;
	}
	void *(*make)(void) = (void *(*)(void))find(library, "mixer_new");
	void (*feed)(void *, block) = (void (*)(void *, block))find(library, "mixer_feed");
	void (*queue)(void *, view) = (void (*)(void *, view))find(library, "mixer_queue");
	view (*events)(void *) = (view (*)(void *))find(library, "mixer_events");
	block (*latest)(void *) = (block (*)(void *))find(library, "mixer_latest");
	void (*end)(void *) = (void (*)(void *))find(library, "mixer_end");
	if (!make || !feed || !queue || !events || !latest || !end) {
		fprintf(stderr, "missing exports\n");
		return 1;
	}
	void *mixer = make();
	float first[] = { 0.5f, 1.5f, 2.5f };
	float second[] = { 8.0f };
	feed(mixer, (block){ 1, { first, 3 } });
	/* The library copied the samples. */
	memset(first, 0, sizeof first);
	event queued[] = { { 10, 1, 0.25f }, { 20, 2, 0.75f } };
	queue(mixer, (view){ queued, 2 });
	memset(queued, 0xff, sizeof queued);
	view e = events(mixer);
	const event *es = e.data;
	const unsigned char *bytes = e.data;
	int padded = 0;
	for (size_t i = 0; i < e.count; i++) {
		printf("event %lld %d %g\n", (long long)es[i].time, es[i].code, es[i].value);
		for (size_t at = offsetof(event, code) + 1; at < offsetof(event, value); at++) padded |= bytes[i * sizeof(event) + at];
	}
	printf("padding %s\n", padded ? "dirty" : "zero");
	print_block("latest", latest(mixer));
	feed(mixer, (block){ 2, { second, 1 } });
	print_block("latest", latest(mixer));
	end(mixer);
	fflush(stdout);
	return 0;
}

int main(int argc, char **argv) {
#ifdef _WIN32
	_setmode(_fileno(stdout), _O_BINARY);
#endif
	for (int i = 1; i < argc; i++)
		if (run(argv[0], argv[i])) return 1;
	return 0;
}
