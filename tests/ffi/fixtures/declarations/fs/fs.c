#include "fs.h"

struct zane_fs_t { int unused; };

zane_fs_t zane_fs;
__attribute__((weak)) zane_fs_t zane_spare;
zane_fs_t zane_other_object;
extern zane_fs_t zane_other ZANE_ALIAS("zane_other_object");
