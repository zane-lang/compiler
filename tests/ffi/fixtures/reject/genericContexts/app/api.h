#include <zane_ffi.h>

void loop_store(void *run, int64_t value);
int64_t loop_first(const void *run);
void loop_each(void *run, void (*f)(void *run, int64_t item));
