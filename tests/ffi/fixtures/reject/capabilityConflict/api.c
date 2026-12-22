#include "api.h"

counter_t zane_counter;

int64_t counter_add(counter_t *c) {
	return ++c->count;
}

int64_t counter_read(const counter_t *c) {
	return c->count;
}
