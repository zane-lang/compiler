#include <zane_ffi.h>

/* Calls `on_frame` with the context `run` and each of 1 to `frames`, and
   returns what the last call returns. */
int64_t loop_run(void *run, int64_t (*on_frame)(void *run, int64_t n), int32_t frames);
