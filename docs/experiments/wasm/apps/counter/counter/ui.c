/* Cambrian's `tree` interface (wit/ui.wit) as Zane calls it, and the app's
   exports as Cambrian calls them, in the component model's ABI. */
#include "ui.h"
#include <stdlib.h>

#define TREE(name) __attribute__((import_module("browser:ui/tree@0.1.0"), import_name(name)))
typedef uint32_t address;

TREE("create-node") void tree_create_node(int32_t, int32_t);
TREE("set-text") void tree_set_text(int32_t, address, address);
TREE("append-child") void tree_append_child(int32_t, int32_t);
TREE("listen") void tree_listen(int32_t, int32_t);
TREE("commit") void tree_commit(void);

void ui_create(int32_t node, int32_t kind) { tree_create_node(node, kind); }
void ui_text(int32_t node, zane_bytes text) { tree_set_text(node, (address)(uintptr_t)text.data, (address)text.size); }
void ui_append(int32_t parent, int32_t child) { tree_append_child(parent, child); }
void ui_listen(int32_t node, int32_t event) { tree_listen(node, event); }
void ui_commit(void) { tree_commit(); }

void *counter_new(void);
void counter_clicked(void *app, int32_t node);

static void *app;

__attribute__((export_name("init"))) void app_init(address url, address size) {
	app = counter_new();
	if (size) free((void *)(uintptr_t)url); /* an empty string has no memory */
}

/* `kind` is the event's case in the WIT, 0 a click. */
__attribute__((export_name("on-event"))) void app_event(int32_t node, int32_t kind, int32_t a, int32_t b, int32_t c, int32_t d, int32_t e,
	int32_t shift, int32_t control, int32_t alt, int32_t command) {
	(void)a, (void)b, (void)c, (void)d, (void)e, (void)shift, (void)control, (void)alt, (void)command;
	if (kind == 0) counter_clicked(app, node);
}

__attribute__((export_name("on-response")))
void app_response(int32_t id, int32_t failed, int32_t a, int32_t b, int32_t c, int32_t d, int32_t e) {
	(void)id, (void)failed, (void)a, (void)b, (void)c, (void)d, (void)e;
}
