#include "api.h"

int64_t misplaced(const int64_t *xs) { return (int64_t)((uintptr_t)xs % _Alignof(int64_t)); }
int64_t misplaced_floats(const float *xs) { return (int64_t)((uintptr_t)xs % _Alignof(float)); }

int64_t total(const int64_t *xs, const int64_t *ys) {
  int64_t s = 0;
  for (int i = 0; i < 3; i++) s = s * 10 + xs[i] + ys[i];
  return s;
}

zane_bytes first_bytes(const int32_t *xs) { return (zane_bytes){ (const uint8_t *)xs, 4 }; }
