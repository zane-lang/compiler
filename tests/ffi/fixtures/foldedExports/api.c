#include "api.h"

#include <stdlib.h>

int64_t zane_seven(void);

static char *kept;
__attribute__((constructor)) static void start(void) { kept = malloc(8); }

int64_t triple(int64_t n) { return kept ? 3 * n : 0; }
int64_t back(void) { return zane_seven(); }
