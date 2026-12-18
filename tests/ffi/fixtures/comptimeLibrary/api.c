#include "api.h"

counter_t zane_counter = { 7 };

int64_t counter_read(const counter_t *counter) { return counter->count; }

void counter_start(counter_t *counter) { counter->count += 100; }
