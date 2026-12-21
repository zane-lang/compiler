#include "api.h"

void loop_store(void *run, int64_t value) { (void)run; (void)value; }
int64_t loop_first(const void *run) { (void)run; return 0; }
void loop_each(void *run, void (*f)(void *run, int64_t item)) { f(run, 1); }
