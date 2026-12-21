#include <zane_ffi.h>

typedef struct { int64_t a; int32_t b; } pair;

/* Calls `on_resize` with the context `app` once per frame, `frames`
   times, and `on_frame` once more at the end. */
void app_run_loop(void *app, void (*on_resize)(void *app, int32_t w, int32_t h), int64_t (*on_frame)(void *app, int64_t n),
                  int32_t frames);

/* Calls `size` with the context `app` and each of 1, 2 and 3, and returns
   the sum of what it returns. */
int64_t app_peek(const void *app, int64_t (*size)(const void *app, int64_t at));

/* Reads a copy of a C-compatible value. */
int64_t pair_total(pair p);

/* Calls `at` with the context `nums` and each of 1 and 2, and returns ten
   times the first result plus the second. */
int64_t nums_walk(const void *nums, int64_t (*at)(const void *nums, int64_t i));
