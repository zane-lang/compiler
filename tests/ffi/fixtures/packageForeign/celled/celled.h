#ifndef CELLED_H
#define CELLED_H

#include <stdint.h>

typedef struct {
	int64_t value;
} celled_cell;

int64_t celled_read(celled_cell cell);

#endif
