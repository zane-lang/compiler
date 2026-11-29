#include "api.h"

#include <stdlib.h>

struct gauge_t {
	volatile int64_t first, second;
};

gauge_t *gauge_new(void) { return calloc(1, sizeof(gauge_t)); }

/* The first count, then a pause, then the second. */
void gauge_bump(gauge_t *gauge) {
	gauge->first += 1;
	for (volatile int i = 0; i < 2000; i++) {
	}
	gauge->second += 1;
}

int64_t gauge_even(const gauge_t *gauge) { return gauge->first == gauge->second; }

void gauge_free(gauge_t *gauge) { free(gauge); }
