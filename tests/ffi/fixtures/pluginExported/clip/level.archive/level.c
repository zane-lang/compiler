#include <stdint.h>

int64_t level_step(void);
int64_t level_of(int64_t x) { return x * level_step(); }
