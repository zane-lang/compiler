#include "lib.h"
struct io_t { int unused; };
struct other_t { int unused; };
io_t io_global;
_Thread_local io_t io_thread;
other_t io_other;
const io_t io_constant;
io_t io_a;
io_t io_b;
io_t io_c;
io_t io_d;
void io_start(io_t *io) { io->unused = 1; }
int io_start_counted(io_t *io) { io->unused = 1; return 0; }
void io_start_const(const io_t *io) { (void)io; }
void io_start_bare(void) {}
