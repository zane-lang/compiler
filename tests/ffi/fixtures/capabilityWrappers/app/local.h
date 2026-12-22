#include <stdint.h>
typedef struct { int64_t step; } local_t;
extern local_t app_local;
int64_t local_step(const local_t *l);
