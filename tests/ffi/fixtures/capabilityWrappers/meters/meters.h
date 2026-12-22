#include <stdint.h>
typedef struct { int64_t starts; int64_t count; } meter_t;
extern meter_t zane_water;
extern meter_t zane_power;
extern meter_t zane_idle;
void meter_start(meter_t *m);
int64_t meter_add(meter_t *m, int64_t by);
int64_t meter_starts(const meter_t *m);
