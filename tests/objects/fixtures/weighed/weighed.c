#include "weighed.h"

int64_t weigh_with(void *scale, int64_t n) {
  (void)scale;
  return n * 3;
}

int64_t weigh_twice(int64_t n) { return weigh_with(0, weigh_with(0, n)); }
