/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

/* The Zane runtime's ABI (docs/design/lowering.md low-L17): what emitted code
   calls, and what a program defines for it. A program's `main` is `zane_main`,
   which the runtime's C `main` calls once the runtime is ready. A plugin
   package's dynamic library defines no `zane_main`: compiled with
   ZANE_LIBRARY, the runtime has no C `main` and starts as the library is
   loaded (main.c). Everything else here is what an intrinsic lowers to. */

#ifndef ZANE_H
#define ZANE_H

#include <stdint.h>

/* `@primitives$String`, a value type, and `@primitives$List[T]` and
   `@primitives$ListRef[T]`, a value and a reference type: each a handle to
   its bytes or elements. A string has no terminator, and its length is in
   bytes; a list's is in elements. `room` is the size of the block the
   handle owns, or 0 when it owns none: a literal's bytes are the program's
   own and are never returned.

   A handle may start at any byte: a struct that C's layout would pad is
   packed (docs/design/lowering.md low-L5), and a handle in it follows the
   member before it with no padding. So both types are declared with an
   alignment of 1, and C reads and writes a handle through a pointer without
   assuming more. */
#define ZANE_ANYWHERE __attribute__((aligned(1)))
typedef struct {
	const char *bytes;
	int64_t length, room;
} zane_text ZANE_ANYWHERE;

#if defined(ZANE_FRAME_REFS)
/* Experimental (docs/experiments/goose-comparison): the items a pointer,
   and the count and the room in 32 bits each, the room counted in elements
   (ZL_ELEMENTS), so a list holds at most 2^32 - 1 elements. */
typedef struct {
	char *items;
	uint32_t count, room;
} zane_list ZANE_ANYWHERE;
#define ZL_ITEMS(l) ((l)->items)
#define ZL_SET_ITEMS(l, p) ((l)->items = (p))
#define ZL_MAKE(p, c, r) ((zane_list){ (p), (uint32_t)(c), (uint32_t)(r) })
#else
typedef struct {
	char *items;
	int64_t count, room;
} zane_list ZANE_ANYWHERE;
#define ZL_ITEMS(l) ((l)->items)
#define ZL_SET_ITEMS(l, p) ((l)->items = (p))
#define ZL_MAKE(p, c, r) ((zane_list){ (p), (c), (r) })
#endif
#define ZL_COUNT(l) ((int64_t)(l)->count)
#define ZL_ROOM(l) ((int64_t)(l)->room)

/* What a list's room counts: its elements with frame references, else its
   bytes. A block of `room` elements `stride` bytes wide is that many bytes
   rounded up to a word, the same for every allocation and return of it. A
   pool, a list of bytes, is counted the same either way. */
#ifdef ZANE_FRAME_REFS
#define ZL_ELEMENTS 1
#else
#define ZL_ELEMENTS 0
#endif
static inline int64_t zl_unit(int64_t stride) { return ZL_ELEMENTS ? stride : 1; }
static inline int64_t zl_block_bytes(int64_t room, int64_t stride) {
	return ZL_ELEMENTS ? (room * stride + 7) / 8 * 8 : room;
}
#define ZL_ROOM_BYTES(l, stride) zl_block_bytes(ZL_ROOM(l), stride)
/* Whether the list's block holds `n` more elements `stride` bytes wide. */
#define ZL_FITS(l, n, stride) \
	(ZL_ELEMENTS ? ZL_COUNT(l) + (n) <= ZL_ROOM(l) : (ZL_COUNT(l) + (n)) * (stride) <= ZL_ROOM(l))

/* A scope's region, and the jobs of one walk over a value's blocks: what a
   walk is handed, kept opaque here. */
typedef struct zane_mark zane_mark;
typedef struct zane_work zane_work;

/* A walk over the blocks one type's values own (memory.md §3.6): the
   compiler emits a table of five for each type that owns any
   (docs/design/lowering.md §9), the last an overwrite of a settled place,
   which replaces a foreign handle through its setter (docs/design/ffi.md
   ffi-F12), and is the overwrite itself for a type that holds none. Each takes
   the place the value is at, what the walk works with -- the region a copy
   or a move puts blocks in, or the value an overwrite writes -- and a
   number: where a move's blocks leave from, or the size of the value an
   overwrite writes. A walk follows a nested value's blocks by calling the
   walk of its type, `depth` deeper, or past a fixed depth by handing it to
   `work` (`zane_defer`), so a value nested any number of boxes deep is
   walked without the machine stack growing with it. */
typedef void (*zane_walk)(char *at, char *with, int64_t extra, zane_work *work, int64_t depth);

typedef struct {
	zane_walk copy, end, move, overwrite, set;
} zane_type;

/* A thunk of a package's glue (docs/design/ffi.md ffi-F8): it takes the
   addresses of slots holding its arguments, and of a slot for its
   result. A handle's free and set thunks take its objects' pointers. */
typedef void (*zane_thunk)(void *const *args, void *result);

/* What the program defines: its entry, which a dynamic library has none of,
   and the size of the range each
   context reserves for its frames, the main context's and each spawned
   call's (memory.md §3.1, dependencies.md §2.1). */
void zane_main(void);
extern const int64_t zane_fixed_region, zane_spawned_fixed_region;

/* main.c */
extern int zane_checking;
void zane_main_aborted(const zane_text *message);

/* arena.c */
extern _Thread_local zane_mark *zane_open;
zane_mark *zane_scope_enter(int64_t size);
zane_mark *zane_region_at(const void *at);
char *zane_alloc(zane_mark *region, int64_t size, int64_t align);
char *zane_relocate(zane_mark *region, char *old, int64_t size, int64_t align, int64_t copied);
char *zane_alloc_held(zane_mark *region, int64_t size, int64_t align);
char *zane_box_held(zane_mark *region, int64_t size, int64_t align);
char *zane_box_in(zane_mark *region, int64_t size, int64_t align);
void zane_free(char *block, int64_t size, int64_t align);

/* block.c */
void zane_defer(zane_work *work, void (*walk)(char *, char *, int64_t, zane_work *, int64_t),
                char *at, char *with, int64_t extra);
void zane_defer_return(zane_work *work, char *block, int64_t size, int64_t align);
void zane_copy(char *value, const zane_type *type);
void *zane_box(int64_t size, int64_t align);
void zane_print(const zane_text *text);
void zane_text_join(zane_text *out, const zane_text *left, const zane_text *right);
int64_t zane_text_expect(void);
void zane_text_taken(zane_text *out, const zane_text *view, int64_t mark);
int64_t zane_text_equal(const zane_text *left, const zane_text *right);
void zane_text_i32(zane_text *out, int32_t value);
/* A String holding a List[U8]'s bytes. */
void zane_text_bytes(zane_text *out, const zane_list *bytes);
/* `size` bytes at `at`, one part of the value `toBytes` copies. */
typedef struct {
	const char *at;
	int64_t size;
} zane_piece;
void zane_text_pieces(zane_text *out, const zane_piece *pieces, int64_t count);
void zane_clear(char *at, int64_t size);
void zane_text_i64(zane_text *out, int64_t value);
void zane_text_f32(zane_text *out, float value);
void zane_text_f64(zane_text *out, double value);
int64_t zane_parse_i64(const zane_text *text, int64_t *out);
int64_t zane_parse_f64(const zane_text *text, double *out);
int64_t zane_parse_f64_at(const zane_text *text, double *out, int64_t start, int64_t count);
int64_t zane_text_hash(const zane_text *text);
void zane_byte_set(zane_list *out, const uint8_t *flags);
int64_t zane_text_find_any(const zane_text *text, int64_t at, int64_t count, const zane_list *set);
int64_t zane_text_find_pair(const zane_text *text, int64_t at, int64_t count, const zane_list *first, int64_t gap, const zane_list *second);
void zane_arguments(zane_list *out);
void zane_file_read(zane_text *out, const zane_text *path, int64_t *status);
int64_t zane_file_write(const zane_text *path, const zane_text *bytes, int64_t append);
int64_t zane_file_kind(const zane_text *path);
int64_t zane_file_remove(const zane_text *path, int64_t directory);
int64_t zane_dir_make(const zane_text *path);
int64_t zane_file_rename(const zane_text *from, const zane_text *to);
void zane_dir_list(zane_list *out, const zane_text *path, int64_t *status);

/* value.c */
int64_t zane_constant_begin(int64_t *state);
void zane_constant_end(int64_t *state, char *value, const zane_type *type);
int64_t zane_leaves(const char *block, zane_mark *region, int64_t from);
void zane_arrive(char *slot, const zane_type *type);
void zane_promote(char *value, const zane_type *type, zane_mark *scope);
void zane_overwrite(char *slot, char *incoming, int64_t size, const zane_type *type);
void zane_overwrite_handles(char *slot, char *incoming, int64_t size, const zane_type *type);
void zane_overwrite_settled(char *slot, char *incoming, int64_t size, const zane_type *type);

/* list.c */
void zane_list_new(zane_list *out);
void *zane_list_push(zane_list *list, int64_t stride);
void *zane_list_reserve(zane_list *list, int64_t stride, int64_t n);
void zane_list_room(zane_list *list, int64_t stride, int64_t n);
void zane_list_sort(zane_list *list, int64_t kind);
void zane_list_sort_by(zane_list *list, const zane_list *keys);
void zane_list_append(zane_list *list, const zane_list *from, int64_t start, int64_t count, int64_t stride);
void zane_list_copy(zane_list *list, int64_t at, const zane_list *from, int64_t start, int64_t count, int64_t stride);
int64_t zane_list_same(const zane_list *list, int64_t start, const zane_list *other, int64_t other_start, int64_t count,
                       int64_t stride);
int64_t zane_list_hash(const zane_list *list, int64_t start, int64_t count, int64_t stride);
void *zane_list_at(zane_list *list, int64_t index, int64_t stride);
void zane_list_remove(zane_list *list, int64_t index, int64_t stride);
void zane_list_swap_remove(zane_list *list, int64_t index, int64_t stride);
/* Experimental pooled variants (runtime/list.c). */
char *zane_pool_root(zane_list *pool, int64_t size);
char *zane_link(char *link);
void zane_pool_copy(zane_list *out, const char *node, int64_t size, int64_t m0, int64_t m1, int64_t m2,
                    int64_t m3);
void zane_pool_new(zane_list *out);
void zane_pool_reserve(zane_list *pool, int64_t total);
void zane_pool_new_unbounded(zane_list *out);
int64_t zane_pool_push(zane_list *pool, const char *node, int64_t size, int64_t n, int64_t o0, int64_t l0,
                       int64_t o1, int64_t l1, int64_t o2, int64_t l2, int64_t o3, int64_t l3);
int64_t zane_pool_append(zane_list *pool, zane_list *from, int64_t size);
void *zane_array_at(char *array, int64_t index, int64_t count, int64_t stride);
void zane_out_of_range(void);
void zane_bad_bytes(void);

/* slot.c */
void zane_hold(char *slot, const zane_type *type);

/* handle.c */
int64_t zane_handle_made(void *object);
void zane_no_object(void);
void zane_handle_end(char *at, zane_thunk free_thunk);
void zane_handle_set(char *at, char *with, zane_thunk set_thunk);

/* snapshot.c */
void zane_callback_attach(void);
void zane_callback_detach(void);

/* held.c: the top-level scope of an object a host holds (packages.md §8.5). */
char *zane_c_held_new(int64_t size, int64_t align);
void zane_c_held_settle(char *object, const zane_type *type);
void zane_c_held_lend(char *object, char *value, int64_t size, const zane_type *type);
void zane_c_held_renew(char *object);
int64_t zane_c_held_enter(char *object);
void zane_c_held_leave(char *object, int64_t index);
void zane_c_held_write(char *object, char *copy, int64_t size, const zane_type *type);
void zane_c_held_lock(int64_t *pairs, int64_t n);
void zane_c_held_unlock(int64_t *pairs, int64_t n);
void zane_c_held_end(char *object);

/* region.c */
void zane_too_deep(void);

/* spawn.c */
int64_t zane_set_threads(int64_t count);
void zane_set_threads_auto(void);
void zane_spawn(char *frame, void (*run)(char *), char *dest, const zane_type *type,
                int64_t size);
/* A spawned call's subject goes into a region of its own (docs/design/lowering.md §9). */
void zane_island_make(char **field, int64_t size, const zane_type *type, int64_t copied);

/* workers.c: worker pools (concurrency.md §6), `register`'s timer, and the
   monotonic clock, in nanoseconds. */
int64_t zane_monotonic_ns(void);
int64_t zane_tick_start(int64_t interval);
int64_t zane_tick(int64_t interval, int64_t deadline);
void *zane_workers_new(int64_t stateful, char *state, int64_t state_size, const zane_type *state_type, void *funnel,
                       void (*funnel_thunk)(char *), int64_t event_size, const zane_type *event_type,
                       int64_t event_id);
void zane_workers_start(char *handle, char *element, int64_t size, const zane_type *type, void (*thunk)(char *),
                        void *step, void *test, void *publish, int64_t has_sources, const zane_list *sources,
                        int64_t readable);
void zane_workers_publish(char *event, int64_t size, int64_t id);
char *zane_workers_state(char *handle);
char *zane_workers_finish(char *handle);
void zane_workers_elements(zane_list *out, char *handle, int64_t stride, const zane_type *type);
void zane_workers_free(void *const *args, void *result);

/* snapshot.c */
void zane_snapshot(char *out, const char *from, int64_t size);
void zane_writeback(char *at, char *copy, int64_t size, const zane_type *type);
void zane_join(char *frame);
void zane_scope_drain(zane_mark *scope);

/* tier.c: called first by tier 0 of a tiered build, with its slots and
   what tier 1 may take from it (docs/design/tiers.md). */
struct zane_tier0;
void zane_tier_up(const struct zane_tier0 *tier);

#ifdef __wasm__
void *zane_callback_entry(void *value);
#endif

#endif
