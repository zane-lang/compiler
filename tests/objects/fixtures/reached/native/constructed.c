#include "native.h"

// An assembled source that defines no global function: its object names the
// package only where it calls the package's C.
__asm__(".text\n");

__attribute__((constructor)) static void construct(void) { calls_nowhere(); }
