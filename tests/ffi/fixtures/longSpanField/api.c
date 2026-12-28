#include <signal.h>
#include <stdlib.h>

#include "api.h"

/* The abort that ends the program, turned into an exit status. */
static void aborted(int signal) {
    (void)signal;
    _Exit(1);
}

/* Cut to 32 bits, the count would be 2, which the array holds. */
int64_t with_long(int64_t (*f)(track_t track)) {
    static const event_t events[2] = { { 5, 1, 0 }, { 6, 2, 0 } };
    signal(SIGABRT, aborted);
    return f((track_t){ 1, { events, ((size_t)1 << 32) + 2 } });
}
