#include "local.h"

local_t app_local = {5};

int64_t local_step(const local_t *l) {
	return l->step;
}
