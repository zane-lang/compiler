#include "api.h"

/* `clip`'s C, by the C name this build gives it. */
int64_t clip_entry(int64_t x);

int64_t amp_entered(void) { return clip_entry(0); }

/* The root's own C name. */
int64_t amp_enter(int64_t x) { return clip_entry(x) + amp_raise(x); }
