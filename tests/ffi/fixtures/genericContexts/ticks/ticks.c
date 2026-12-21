#include "ticks.h"

int64_t ticker_run(const void *ticker, int64_t (*step)(const void *ticker, int64_t i), int32_t times) {
  int64_t sum = 0;
  for (int32_t i = 0; i < times; i++) sum += step(ticker, i);
  return sum;
}
