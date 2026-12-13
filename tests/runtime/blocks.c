/* The runtime's lists, arrays, boxes, dynamic regions and package
   constants, tested in C on their own (docs/design/lowering.md low-L17), over
   hand-written walks. Each check prints `yes` when it holds and `no` when
   it does not. */

#include "walks.h"

static void check(int ok) { puts(ok ? "yes" : "no"); }

/* The scope whose region holds `at`. */
static zane_mark *zane_region_of(const void *at) { return zane_region_at(at); }

/* An owner of one `Int`. */
typedef struct {
	int64_t value;
} node;

/* A struct that boxes a node: `#struct { id Int; inner Box; }`, where the
   box holds `#struct { value Int; name String; }`. */
typedef struct {
	int64_t value;
	zane_text name;
} named;

typedef struct {
	int64_t id;
	char *inner;
} outer_t;

static void named_copy(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	text_copy_walk(at + offsetof(named, name), with, extra, w, depth);
}

static void named_end(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	text_end_walk(at + offsetof(named, name), with, extra, w, depth);
}

static void named_move(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	text_move_walk(at + offsetof(named, name), with, extra, w, depth);
}

static void named_overwrite(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	(void)depth;
	arrival(named_move, at, w);
	text_end(&((named *)at)->name);
	memcpy(at, with, (size_t)extra);
}

static const zane_type named_type = { named_copy, named_end, named_move, named_overwrite, named_overwrite };

static void outer_copy(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	(void)extra;
	box_copy(&((outer_t *)at)->inner, (zane_mark *)with, sizeof(named), &named_type, w, depth);
}

static void outer_end(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	(void)with, (void)extra;
	box_end(&((outer_t *)at)->inner, sizeof(named), &named_type, w, depth);
}

static void outer_move(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	box_move(&((outer_t *)at)->inner, (zane_mark *)with, extra, sizeof(named), &named_type, w, depth);
}

static void outer_overwrite(char *at, char *with, int64_t extra, zane_work *w, int64_t depth) {
	outer_t *o = (outer_t *)at, *in = (outer_t *)with;
	arrival(outer_move, at, w);
	char *kept = NULL;
	if (o->inner && in->inner) kept = o->inner;
	else box_end(&o->inner, sizeof(named), &named_type, w, depth);
	memcpy(at, with, (size_t)extra);
	if (kept) box_keep(&o->inner, kept, sizeof(named), &named_type, w, depth);
}

static const zane_type outer_type = { outer_copy, outer_end, outer_move, outer_overwrite, outer_overwrite };

static int depth(const countdown *c) { return c->tag == 1 ? 1 + depth((countdown *)c->more) : 0; }

void zane_main(void) {
	zane_mark *scope = zane_scope_enter(0);

	/* An element's bytes move with every block the list grows into, and
	   the list owns one block at a time. */
	zane_list *list = test_slot(scope, sizeof(zane_list), 8, NULL);
	zane_list_new(list);
	node *first = zane_list_push(list, sizeof(node));
	*first = (node){ 7 };
	/* A block after the list's keeps it from growing where it is. */
	void *after = zane_box(8, 8);
	for (int64_t i = 0; i < 100; i++) *(node *)zane_list_push(list, sizeof(node)) = (node){ i };
	zane_free(after, 8, 8);
	node *now = zane_list_at(list, 1, sizeof(node));
	check(now->value == 7 && now != first);
	check(list->count == 101 && list->room == 1024 && zane_blocks() == 1);
	zane_free(list->items, list->room, ZANE_LIST_ALIGN);
	*list = (zane_list){ NULL, 0, 0 };

	/* A list of strings returns every block it owns at the drain. */
	zane_list *words = test_slot(scope, sizeof(zane_list), 8, &texts_type);
	zane_list_new(words);
	zane_text ab = { "ab", 2, 0 };
	for (int i = 0; i < 3; i++) zane_text_join(zane_list_push(words, sizeof(zane_text)), &ab, &ab);
	check(zane_blocks() == 4);
	zane_scope_drain(scope);
	check(zane_blocks() == 0);

	/* A copy of a boxed value owns blocks of its own, and each is returned
	   once. */
	scope = zane_scope_enter(0);
	countdown *a = test_slot(scope, sizeof(countdown), 8, &countdown_type);
	countdown *inner = zane_box(sizeof(countdown), 8);
	*inner = (countdown){ 0, NULL };
	*a = (countdown){ 1, zane_box(sizeof(countdown), 8) };
	*(countdown *)a->more = (countdown){ 1, (char *)inner };
	countdown *b = test_slot(scope, sizeof(countdown), 8, &countdown_type);
	*b = *a;
	zane_copy((char *)b, &countdown_type);
	check(depth(a) == 2 && depth(b) == 2 && b->more != a->more && zane_blocks() == 4);
	countdown done = { 0, NULL };
	zane_overwrite((char *)a, (char *)&done, sizeof(countdown), &countdown_type);
	check(depth(a) == 0 && depth(b) == 2 && zane_blocks() == 2);
	zane_scope_drain(scope);
	check(zane_blocks() == 0);

	/* An overwrite is in place (memory.md §2.2): a boxed member keeps its
	   block, so an address into it still names the member, which now holds
	   the replacement; the replacement's own block and the bytes the old
	   member owned are returned. */
	scope = zane_scope_enter(0);
	outer_t *o = test_slot(scope, sizeof(outer_t), 8, &outer_type);
	named *kept_box = zane_box(sizeof(named), 8);
	*kept_box = (named){ 1, { NULL, 0, 0 } };
	zane_text_join(&kept_box->name, &ab, &ab);
	*o = (outer_t){ 10, (char *)kept_box };
	named *seen = (named *)o->inner;
	outer_t incoming = { 20, zane_box(sizeof(named), 8) };
	*(named *)incoming.inner = (named){ 2, { NULL, 0, 0 } };
	zane_text_join(&((named *)incoming.inner)->name, &ab, &(zane_text){ "cd", 2, 0 });
	check(zane_blocks() == 4);
	zane_overwrite((char *)o, (char *)&incoming, sizeof(outer_t), &outer_type);
	check(o->id == 20 && o->inner == (char *)kept_box && seen->value == 2 &&
	      memcmp(seen->name.bytes, "abcd", 4) == 0 && zane_blocks() == 2);
	zane_scope_drain(scope);
	check(zane_blocks() == 0);

	/* Arriving in an inner scope leaves blocks in an enclosing one where
	   they are, since that one outlives the destination; arriving in an
	   enclosing scope moves them out first, which is an escape (§3.5). */
	zane_mark *enclosing = zane_scope_enter(0);
	zane_text made;
	zane_text_join(&made, &ab, &ab);
	zane_mark *nested = zane_scope_enter(0);
	zane_text *down = test_slot(nested, sizeof(zane_text), 8, &text_type);
	*down = made;
	zane_arrive((char *)down, &text_type);
	check(zane_region_of(down->bytes) == enclosing);
	zane_text young;
	zane_text_join(&young, &ab, &ab);
	zane_promote((char *)&young, &text_type, nested);
	*down = (zane_text){ NULL, 0, 0 };
	zane_scope_drain(nested);
	check(zane_region_of(young.bytes) == enclosing);
	zane_text *up = test_slot(enclosing, sizeof(zane_text), 8, &text_type);
	*up = young;
	zane_text *other_up = test_slot(enclosing, sizeof(zane_text), 8, &text_type);
	*other_up = made;
	zane_scope_drain(enclosing);
	check(zane_blocks() == 0);

	/* A list's block grows where it is while it is the last block at its
	   region's frontier, and a block it gives back serves the next of its
	   size. */
	zane_mark *outer = zane_scope_enter(0);
	zane_list *ints = test_slot(outer, sizeof(zane_list), 8, NULL);
	zane_list_new(ints);
	for (int64_t i = 0; i < 16; i++) *(int64_t *)zane_list_push(ints, 8) = i;
	char *before = ints->items;
	*(int64_t *)zane_list_push(ints, 8) = 16;
	check(ints->items == before && ints->room == 256 && zane_blocks() == 1);
	zane_list *other = test_slot(outer, sizeof(zane_list), 8, NULL);
	zane_list_new(other);
	zane_list_push(other, 8);
	char *first_block = other->items;
	after = zane_box(8, 8);
	for (int64_t i = 0; i < 16; i++) zane_list_push(other, 8);
	zane_free(after, 8, 8);
	zane_list *third = test_slot(outer, sizeof(zane_list), 8, NULL);
	zane_list_new(third);
	zane_list_push(third, 8);
	check(other->items != first_block && third->items == first_block);

	/* A list pushed to from an inner scope keeps its block in the scope
	   that holds it, and a string leaving an inner scope moves its bytes
	   out before the drain. */
	zane_mark *inner_scope = zane_scope_enter(0);
	for (int64_t i = 0; i < 100; i++) zane_list_push(third, 8);
	zane_text left;
	zane_text_join(&left, &(zane_text){ "ab", 2, 0 }, &(zane_text){ "cd", 2, 0 });
	check(zane_region_of(left.bytes) == inner_scope);
	zane_promote((char *)&left, &text_type, inner_scope);
	zane_scope_drain(inner_scope);
	check(zane_region_of(third->items) == outer && zane_region_of(left.bytes) == outer &&
	      memcmp(left.bytes, "abcd", 4) == 0);
	zane_text *kept = test_slot(outer, sizeof(zane_text), 8, &text_type);
	*kept = left;
	zane_arrive((char *)kept, &text_type);
	zane_list *lists[] = { ints, other, third };
	for (int i = 0; i < 3; i++) {
		zane_list emptied = { NULL, 0, 0 };
		zane_list *l = lists[i];
		/* These lists were placed with no type, so return their blocks
		   by hand. */
		zane_free(l->items, l->room, ZANE_LIST_ALIGN);
		*l = emptied;
	}
	zane_scope_drain(outer);
	check(zane_blocks() == 0);

	/* A scope's first blocks go into its own frame, stretched past its
	   slots, which the drain gives back with the frame: the scope maps no
	   chunk. */
	zane_mark *small = zane_scope_enter(0);
	zane_list *few = test_slot(small, sizeof(zane_list), 8, NULL);
	zane_list_new(few);
	for (int64_t i = 0; i < 100; i++) *(int64_t *)zane_list_push(few, 8) = i;
	check(zane_region_of(few->items) == small && few->items > (char *)few &&
	      few->items + few->room <= zane_self->frontier && small->mappings == NULL);
	zane_free(few->items, few->room, ZANE_LIST_ALIGN);
	*few = (zane_list){ NULL, 0, 0 };
	zane_scope_drain(small);
	check(zane_self->frontier == (char *)small && zane_blocks() == 0);

	/* A list grows in place in its scope's frame up to
	   ZANE_LIST_SPAN_FROM bytes. Past that it moves into an oversized
	   block, its room doubled past a chunk at once, and goes on growing in
	   place there, and the record of the stack its old block is returned
	   to still fits in the frame, so the oversized block is the scope's
	   one mapping. */
	zane_mark *wide = zane_scope_enter(0);
	zane_list *many = test_slot(wide, sizeof(zane_list), 8, NULL);
	zane_list_new(many);
	int64_t pushed = 0;
	while (many->room < ZANE_LIST_SPAN_FROM) *(int64_t *)zane_list_push(many, 8) = pushed++;
	check(many->items > (char *)many && many->items + many->room <= zane_self->frontier && wide->mappings == NULL);
	while (many->room == ZANE_LIST_SPAN_FROM) *(int64_t *)zane_list_push(many, 8) = pushed++;
	char *moved = many->items;
	check(wide->mappings != NULL && wide->mappings->next == NULL && many->room > ZANE_CHUNK - ZANE_LINE);
	while (many->room < 4 * ZANE_CHUNK) *(int64_t *)zane_list_push(many, 8) = pushed++;
	check(wide->mappings != NULL && many->items == moved && zane_region_of(many->items) == wide &&
	      *(int64_t *)zane_list_at(many, pushed, 8) == pushed - 1);
	zane_free(many->items, many->room, ZANE_LIST_ALIGN);
	*many = (zane_list){ NULL, 0, 0 };
	zane_scope_drain(wide);
	check(zane_blocks() == 0);

	/* A box's payload past 1 MiB takes whole chunks of its own, listed in
	   the chunk map as its region's, with no reservation (memory.md §3.6):
	   only another box's payload of its size reuses them, and a string's
	   block of that size, a span, is never one. */
	zane_mark *boxes = zane_scope_enter(0);
	int64_t huge = ZANE_CHUNK + ZANE_CHUNK / 2;
	char *payload = zane_box(huge, 8);
	zane_mapping *chunks = (zane_mapping *)(payload - ZANE_LINE);
	int listed = 1;
	for (size_t at = 0; at < chunks->size; at += ZANE_CHUNK)
		listed &= zane_page_entry((char *)chunks + at) == (uintptr_t)boxes;
	check(listed && chunks->reserved == 0 && chunks->raw == NULL && chunks->size == 2 * ZANE_CHUNK &&
	      ((uintptr_t)chunks & (ZANE_CHUNK - 1)) == 0 && zane_region_of(payload + huge - 1) == boxes);
	zane_free(payload, huge, 8);
	char *span = zane_alloc(boxes, huge, 8);
	check(span != payload && ((zane_mapping *)(span - ZANE_LINE))->reserved != 0);
	zane_free(span, huge, 8);
	char *again = zane_box(huge, 8);
	check(again == payload && zane_blocks() == 1);
	zane_scope_drain(boxes);
	check(zane_blocks() == 0);

	/* A type that owns no blocks has no walks, and is passed as none. */
	int64_t plain = 1, replacing_plain = 2;
	zane_arrive((char *)&plain, NULL);
	zane_promote((char *)&plain, NULL, zane_self->top);
	zane_copy((char *)&plain, NULL);
	zane_overwrite((char *)&plain, (char *)&replacing_plain, 8, NULL);
	check(plain == 2);

	/* An array's element, counted from 1, is its stride apart from the element
	   before it. */
	int64_t numbers[3] = { 7, 8, 9 };
	check(*(int64_t *)zane_array_at((char *)numbers, 1, 3, 8) == 7 &&
	      *(int64_t *)zane_array_at((char *)numbers, 3, 3, 8) == 9);

	/* A package constant is made once, by the first reader, and the block
	   it owns moves into the constants' own region, where it outlives the
	   scope it was made in. */
	static int64_t state;
	static zane_text constant;
	zane_mark *making = zane_scope_enter(0);
	check(zane_constant_begin(&state) == 1);
	zane_text_join(&constant, &(zane_text){ "ab", 2, 0 }, &(zane_text){ "cd", 2, 0 });
	zane_constant_end(&state, (char *)&constant, &text_type);
	zane_scope_drain(making);
	check(zane_region_at(constant.bytes) == zane_constants_region && memcmp(constant.bytes, "abcd", 4) == 0);
	check(zane_constant_begin(&state) == 0);
}
