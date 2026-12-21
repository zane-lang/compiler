#include <zane_ffi.h>

typedef struct {
	int32_t channel;
	zane_span samples;
} block_t;

/* A list field declared as a pointer, which is no `zane_span`. */
typedef struct {
	int32_t channel;
	const float *samples;
} raw_t;

block_t make_block(void);
int64_t raw_total(raw_t raw);
int64_t with_made(block_t (*f)(int32_t channel));
int64_t pass_blocks(const block_t *blocks);
int64_t pass_wide(zane_span wide);
int64_t pass_tagged(zane_span tags_and_body);
