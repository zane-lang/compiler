#include "api.h"

int64_t call_widgets(int64_t base) { return widget_scale(base) + test_triple(base); }

int64_t enter_widgets(int64_t x) { return widget_entry(x); }
