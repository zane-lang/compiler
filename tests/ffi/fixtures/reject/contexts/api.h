#include <zane_ffi.h>

typedef struct { int64_t a; } pair;

void pair_bump(pair p);
int64_t title_size(zane_bytes title);
int64_t loose(int64_t (*f)(void *, int64_t));
int64_t typed_context(int64_t *app);
int64_t other_subject(void *app, int64_t (*f)(void *, int64_t));
int64_t read_only(void *app, int64_t (*f)(void *, int64_t));
int64_t not_void(void *app, int64_t (*f)(int64_t *, int64_t));
int64_t on_pair(pair p, int64_t (*f)(void *, int64_t));

typedef struct gate_t { int64_t open; } gate_t;
extern gate_t gate;

typedef struct token_t token_t;
token_t *make_token(void *app);
void free_token(token_t *token);
