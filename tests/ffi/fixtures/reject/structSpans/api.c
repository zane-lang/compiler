#include "api.h"

block_t make_block(void) { return (block_t){ 0, { 0, 0 } }; }
int64_t raw_total(raw_t raw) { return raw.channel; }
int64_t with_made(block_t (*f)(int32_t channel)) { return f(1).channel; }
int64_t pass_blocks(const block_t *blocks) { return blocks[0].channel; }
