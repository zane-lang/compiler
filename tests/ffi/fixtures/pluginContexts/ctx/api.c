#include "api.h"

int64_t ctx_twice(void *tally, int64_t (*f)(void *tally, int64_t n), int64_t n) {
	(void)f(tally, n);
	return f(tally, n);
}
