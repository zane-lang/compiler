#include <stdint.h>
typedef struct { int64_t count; } counter_t;
extern counter_t zane_counter;
int64_t counter_add(counter_t *c);
int64_t counter_read(const counter_t *c);
