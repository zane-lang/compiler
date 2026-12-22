#include <zane_ffi.h>

/* `n` weighed for the context `scale`, which C does not read. */
int64_t weigh_with(void *scale, int64_t n);
/* `n` weighed twice. */
int64_t weigh_twice(int64_t n);
