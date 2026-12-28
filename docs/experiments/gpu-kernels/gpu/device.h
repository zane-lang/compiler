#include <stdbool.h>
#include <stdint.h>
#include <zane_ffi.h>

/* The program's one GPU. */
typedef struct zane_gpu zane_gpu;
extern zane_gpu zane_gpu_here;

/* Bytes on the GPU. */
typedef struct zane_gpu_memory zane_gpu_memory;

/* Whether the GPU is ready; `zane_gpu_problem` is why it is not. */
bool zane_gpu_start(zane_gpu *gpu);
zane_bytes zane_gpu_problem(const zane_gpu *gpu);
zane_bytes zane_gpu_name(const zane_gpu *gpu);

zane_gpu_memory *zane_gpu_upload(zane_gpu *gpu, zane_bytes bytes);
void zane_gpu_free(zane_gpu_memory *memory);

/* Names the next input of the next run. */
void zane_gpu_input(zane_gpu *gpu, zane_gpu_memory *memory);
/* Runs `kernel` `count` times on the inputs named since the last run. */
zane_gpu_memory *zane_gpu_run(zane_gpu *gpu, zane_bytes kernel, int64_t count);
/* The same, once for each element of the list that is the first input. */
zane_gpu_memory *zane_gpu_map(zane_gpu *gpu, zane_bytes kernel);

/* Waits for the runs before it and copies the bytes back. */
zane_bytes zane_gpu_read(zane_gpu *gpu, zane_gpu_memory *memory);
/* Whether a kernel stopped at an index out of range before the last read. */
bool zane_gpu_stopped(const zane_gpu *gpu);
