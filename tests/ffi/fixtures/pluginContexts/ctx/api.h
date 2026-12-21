#include <zane_ffi.h>

/* Calls `f` twice with the context `tally` and `n`, and returns what the
   second call returns. */
int64_t ctx_twice(void *tally, int64_t (*f)(void *tally, int64_t n), int64_t n);
