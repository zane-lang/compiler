#include "api.h"
#include "level.h"

int64_t clip_count;
_Thread_local int64_t clip_seen;

const clip_table clip_plugin = { 12, clip_entry };

int64_t clip_entry(int64_t x) { return clip_gain(x) + clip_scaled(x); }

/* The host defines `clip_count`, `clip_weak`, `clip_assembled` and
   `level_of` too, and this library uses its own. */
int64_t clip_scaled(int64_t x) {
	clip_count++;
	return x + clip_count - clip_count + clip_weak(1) + clip_assembled(1) + level_of(1);
}

__attribute__((weak)) int64_t clip_weak(int64_t x) { return 2 * x; }

int64_t clip_seen_twice(void) { return 2 * clip_seen; }

/* Kept inside the library by its visibility, whatever names it exports. */
#ifndef _WIN32
__attribute__((visibility("hidden")))
#endif
int64_t clip_hidden(int64_t x) { return x; }
