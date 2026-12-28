#include <signal.h>
#include <stdlib.h>

#include "api.h"

/* The abort that ends the program, turned into an exit status. */
static void aborted(int signal) {
    (void)signal;
    _Exit(1);
}

/* Cut to 32 bits, the count would be 2, which the array holds. */
int64_t with_long(int64_t (*f)(zane_span xs)) {
    static const int64_t xs[2] = { 5, 6 };
    signal(SIGABRT, aborted);
    return f((zane_span){ xs, ((size_t)1 << 32) + 2 });
}
