#include "looped.h"

int64_t loop_run(void *run, int64_t (*on_frame)(void *run, int64_t n), int32_t frames) {
  int64_t last = 0;
  for (int32_t i = 1; i <= frames; i++) last = on_frame(run, i);
  return last;
}
