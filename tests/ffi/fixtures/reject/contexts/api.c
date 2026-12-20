#include "api.h"

void pair_bump(pair p) { (void)p; }
int64_t title_size(zane_bytes title) { return (int64_t)title.size; }
int64_t loose(int64_t (*f)(void *, int64_t)) { (void)f; return 0; }
int64_t const_context(const void *app) { (void)app; return 0; }
int64_t typed_context(int64_t *app) { (void)app; return 0; }
int64_t other_subject(void *app, int64_t (*f)(void *, int64_t)) { return f(app, 1); }
int64_t read_only(void *app, int64_t (*f)(void *, int64_t)) { return f(app, 1); }
int64_t not_void(void *app, int64_t (*f)(int64_t *, int64_t)) { (void)app; (void)f; return 0; }
int64_t on_pair(pair p, int64_t (*f)(void *, int64_t)) { (void)p; (void)f; return 0; }
