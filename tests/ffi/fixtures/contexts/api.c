#include "api.h"

void app_run_loop(void *app, void (*on_resize)(void *app, int32_t w, int32_t h), int64_t (*on_frame)(void *app, int64_t n),
                  int32_t frames) {
	for (int32_t i = 1; i <= frames; i++) on_resize(app, 100 * i, 50 * i);
	(void)on_frame(app, frames);
}

int64_t app_peek(const void *app, int64_t (*size)(const void *app, int64_t at)) {
	int64_t sum = 0;
	for (int64_t at = 1; at <= 3; at++) sum += size(app, at);
	return sum;
}

int64_t pair_total(pair p) { return p.a + p.b; }

int64_t nums_walk(const void *nums, int64_t (*at)(const void *nums, int64_t i)) { return 10 * at(nums, 1) + at(nums, 2); }
