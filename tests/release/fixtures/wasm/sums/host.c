/* The app's exports as its host calls them, in the component model's ABI
   (sums.wit). */
#define _GNU_SOURCE
#include "host.h"

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>

typedef uint32_t address;

void sums_greet(zane_bytes name);
int64_t sums_total(int64_t last);

void sums_say(zane_bytes words) {
	printf("Hello, %.*s\n", (int)words.size, (const char *)words.data);
	fflush(stdout);
}

__attribute__((export_name("greet"))) void app_greet(address name, address size) {
	sums_greet((zane_bytes){(void *)(uintptr_t)name, size});
	if (size) free((void *)(uintptr_t)name); /* an empty string has no memory */
}

__attribute__((export_name("total"))) int64_t app_total(int32_t last) { return sums_total((uint32_t)last); }

__attribute__((export_name("host"))) int32_t app_host(void) {
	struct timespec now;
	uint64_t a = 0, b = 0;
	return clock_gettime(CLOCK_MONOTONIC, &now) == 0 && getentropy(&a, sizeof a) == 0 && getentropy(&b, sizeof b) == 0 && a != b;
}
