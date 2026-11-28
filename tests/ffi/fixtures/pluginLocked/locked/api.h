#include <zane_ffi.h>

/* A gauge whose two counts a bump writes one after the other, so a reader
   that runs during a bump finds them unequal. */
typedef struct gauge_t gauge_t;

gauge_t *gauge_new(void);
void gauge_bump(gauge_t *gauge);
int64_t gauge_even(const gauge_t *gauge);
void gauge_free(gauge_t *gauge);
