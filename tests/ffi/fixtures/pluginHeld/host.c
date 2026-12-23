/* A host that holds two Zane objects (packages.md §8.5): it makes them,
   writes and reads them, reads the list one of them lends it as a view
   until its next mutable call, has each store a new list, and ends both,
   the second-made first. Then one thread adds 1, 2, … to a third object
   while another checks it (concurrency.md §4.7), through a copy of its
   list and by indexing the list in place: every check must find a whole
   list, of a size that never shrinks. A library named without a directory
   is the file of that name beside the host. */
#include <pthread.h>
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

static void print_view(const char *label, view v) {
	printf("%s:", label);
	for (size_t i = 0; i < v.count; i++) printf(" %lld", (long long)((const int64_t *)v.data)[i]);
	printf("\n");
}

enum { ADDS = 3000 };

struct race {
	void (*add)(void *, int64_t);
	int64_t (*check)(const void *);
	int64_t (*direct)(const void *);
	void *tally;
	int done;
	int64_t checks, broken, shrank;
};

static void *writer(void *arg) {
	struct race *r = arg;
	for (int64_t i = 1; i <= ADDS; i++) r->add(r->tally, i);
	__atomic_store_n(&r->done, 1, __ATOMIC_RELEASE);
	return NULL;
}

static void *reader(void *arg) {
	struct race *r = arg;
	int64_t last = 0, last_direct = 0;
	do {
		int64_t n = r->check(r->tally), d = r->direct(r->tally);
		r->checks++;
		if (n < 0 || d < 0) r->broken++;
		else {
			if (n < last || d < last_direct) r->shrank++;
			if (n > last) last = n;
			if (d > last_direct) last_direct = d;
		}
	} while (!__atomic_load_n(&r->done, __ATOMIC_ACQUIRE));
	return NULL;
}

static int run(const char *host, const char *name) {
	void *library = open_library(host, name);
	if (!library) {
		fprintf(stderr, "cannot load %s\n", name);
		return 2;
	}
	void *(*make)(int64_t) = (void *(*)(int64_t))find(library, "tally_new");
	void (*add)(void *, int64_t) = (void (*)(void *, int64_t))find(library, "tally_add");
	int64_t (*total)(const void *) = (int64_t (*)(const void *))find(library, "tally_total");
	int64_t (*sum)(const void *, const void *) = (int64_t (*)(const void *, const void *))find(library, "tally_sum");
	view (*seen)(void *) = (view (*)(void *))find(library, "tally_seen");
	void (*end)(void *) = (void (*)(void *))find(library, "tally_end");
	int64_t (*check)(const void *) = (int64_t (*)(const void *))find(library, "tally_check");
	int64_t (*direct)(const void *) = (int64_t (*)(const void *))find(library, "tally_direct");
	void (*replace)(void *, int64_t) = (void (*)(void *, int64_t))find(library, "tally_replace");
	int64_t (*refill)(void *, int64_t) = (int64_t (*)(void *, int64_t))find(library, "tally_refill");
	int64_t (*first_of)(const void *) = (int64_t (*)(const void *))find(library, "tally_first");
	void *a = make(10), *b = make(100);
	for (int64_t i = 1; i <= 40; i++) add(a, i);
	add(b, 5);
	printf("total a: %lld, b: %lld, sum: %lld\n", (long long)total(a), (long long)total(b), (long long)sum(a, b));
	view first = seen(b);
	print_view("b seen", first);
	add(b, 6);
	view second = seen(b);
	print_view("b seen again", second);
	view many = seen(a);
	printf("a seen %zu, last %lld\n", many.count, (long long)((const int64_t *)many.data)[many.count - 1]);
	replace(a, 7);
	int64_t other = refill(b, 8);
	printf("replaced: a %lld, b %lld beside %lld others\n", (long long)first_of(a), (long long)first_of(b), (long long)other);
	fflush(stdout);
	end(b);
	end(a);
	fflush(stdout);
	struct race r = { add, check, direct, make(0), 0, 0, 0, 0 };
	pthread_t w, q;
	pthread_create(&q, NULL, reader, &r);
	pthread_create(&w, NULL, writer, &r);
	pthread_join(w, NULL);
	pthread_join(q, NULL);
	printf("raced: checked %s, broken %lld, shrank %lld, final %lld\n", r.checks > 0 ? "yes" : "no", (long long)r.broken,
	       (long long)r.shrank, (long long)check(r.tally));
	fflush(stdout);
	end(r.tally);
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
