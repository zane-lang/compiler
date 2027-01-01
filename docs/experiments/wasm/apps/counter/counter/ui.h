#include <zane_ffi.h>

void ui_create(int32_t node, int32_t kind);
void ui_text(int32_t node, zane_bytes text);
void ui_append(int32_t parent, int32_t child);
void ui_listen(int32_t node, int32_t event);
void ui_commit(void);
