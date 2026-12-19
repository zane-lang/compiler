#include "started.h"

__asm__(".globl started_mark\nstarted_mark:\n");

long long started_runs;

long long started_runs_read(void) { return started_runs; }
