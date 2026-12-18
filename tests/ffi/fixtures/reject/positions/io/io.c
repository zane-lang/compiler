#include "io.h"

struct io_t {
	int64_t opened;
};

io_t io_global;
io_t other_global;
