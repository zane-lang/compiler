#include <zane_ffi.h>

/* Counts a started call, then sleeps `ms` milliseconds and returns `ms`. */
int64_t stop_sleep(int64_t ms);

/* How many calls of `stop_sleep` have started. */
int64_t stop_started(void);
