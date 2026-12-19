#include "started.h"

__asm__(".text\n");

long long started_runs;

long long started_runs_read(void) { return started_runs; }
