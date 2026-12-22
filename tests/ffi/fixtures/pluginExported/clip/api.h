#include <zane_ffi.h>

typedef struct {
	int64_t version;
	int64_t (*enter)(int64_t);
} clip_table;

extern const clip_table clip_plugin;
extern _Thread_local int64_t clip_seen;
int64_t clip_entry(int64_t x);
int64_t clip_scaled(int64_t x);
int64_t clip_weak(int64_t x);
int64_t clip_assembled(int64_t x);
int64_t clip_seen_twice(void);
int64_t clip_gain(int64_t x);
