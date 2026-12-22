#include "meters.h"

meter_t zane_water;
meter_t zane_power;
meter_t zane_idle;

void meter_start(meter_t *m) {
	m->starts++;
	m->count = 100;
}

int64_t meter_add(meter_t *m, int64_t by) {
	m->count += by;
	return m->count;
}

int64_t meter_starts(const meter_t *m) {
	return m->starts;
}
