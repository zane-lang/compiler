#include "api.h"

/* What a host looks up by name, and the test package calls (packages.md §8.3). */
int64_t widget_entry(int64_t x) { return widget_scale(x) + 1; }
