#include "native.h"

int64_t defined_nowhere(void);

int64_t calls_nowhere(void) { return defined_nowhere(); }
