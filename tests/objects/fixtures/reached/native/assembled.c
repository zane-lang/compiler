#include "native.h"

// A source holding assembly has an object of its own (ffi.md ffi-F13).
__asm__(".text\n");

int64_t calls_nowhere_twice(void);
int64_t calls_nowhere_twice(void) { return calls_nowhere() + calls_nowhere(); }
