#include <stdint.h>

/* A member nothing uses, so the link leaves it out, and with it the
   function it calls, which nothing defines. */
int64_t level_missing(void);
int64_t level_unused(void) { return level_missing(); }
