#include <zane_ffi.h>

/* Calls `step` with the context `ticker` `times` times, and returns the
   sum of what it returns. */
int64_t ticker_run(const void *ticker, int64_t (*step)(const void *ticker, int64_t i), int32_t times);
