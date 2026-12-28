/* A handle inside a packed struct starts at any byte (docs/design/lowering.md
   low-L5), so every part of the runtime that takes a string's or a list's
   handle is run with one a byte past a word. The fixture and the runtime
   are built with traps on accesses that are less aligned than their C type
   requires (tests/gen/gen_rules.ml). */

#include "scopes.h"

static void check(int ok) { puts(ok ? "yes" : "no"); }

/* The unaligned handles, as a packed struct in a slot holds them. */
typedef struct __attribute__((packed)) {
	char before;
	zane_list a, b, keys;
	zane_text left, right, joined;
} handles;

static void push(zane_list *list, int64_t value) { *(int64_t *)zane_list_push(list, 8) = value; }

static int holds(const zane_list *list, int64_t count, const int64_t *values) {
	return ZL_COUNT(list) == count && memcmp(ZL_ITEMS(list), values, (size_t)count * 8) == 0;
}

static int is(const zane_text *text, const char *expected) {
	return text->length == (int64_t)strlen(expected) && memcmp(text->bytes, expected, strlen(expected)) == 0;
}

static void lists(handles *h) {
	zane_list *a = &h->a, *b = &h->b, *keys = &h->keys;
	zane_list_new(a);
	zane_list_new(b);
	zane_list_new(keys);
	for (int64_t i = 1; i <= 40; i++) push(a, 41 - i);
	zane_list_sort(a, 1);
	check(ZL_COUNT(a) == 40 && *(int64_t *)zane_list_at(a, 1, 8) == 1 && *(int64_t *)zane_list_at(a, 40, 8) == 40);

	zane_list_room(b, 8, 4);
	zane_list_append(b, a, 1, 3, 8);
	*(int64_t *)zane_list_reserve(b, 8, 1) = 9;
	check(holds(b, 4, (int64_t[]){ 1, 2, 3, 9 }));
	zane_list_copy(b, 2, a, 10, 2, 8);
	check(holds(b, 4, (int64_t[]){ 1, 10, 11, 9 }));
	check(zane_list_same(b, 2, a, 10, 2, 8) && zane_list_hash(b, 2, 2, 8) == zane_list_hash(a, 10, 2, 8));
	zane_list_remove(b, 1, 8);
	zane_list_swap_remove(b, 1, 8);
	check(holds(b, 2, (int64_t[]){ 9, 11 }));

	for (int64_t i = 1; i <= 3; i++) push(keys, 10 - i);
	zane_list_new(b);
	for (int32_t i = 1; i <= 3; i++) *(int32_t *)zane_list_push(b, 4) = i;
	zane_list_sort_by(b, keys);
	check(memcmp(ZL_ITEMS(b), (int32_t[]){ 3, 2, 1 }, 12) == 0);
}

static void texts(handles *h) {
	zane_text *left = &h->left, *right = &h->right, *joined = &h->joined;
	zane_text_i64(left, -12);
	zane_text_f64(right, 2.5);
	zane_text_join(joined, left, right);
	check(is(joined, "-122.5"));
	check(!zane_text_equal(left, right) && zane_text_hash(left) != zane_text_hash(right));
	int64_t whole = 0;
	double part = 0;
	check(zane_parse_i64(left, &whole) && whole == -12);
	check(zane_parse_f64(right, &part) && part == 2.5);
	check(zane_parse_f64_at(joined, &part, 4, 3) && part == 2.5);

	zane_list_new(&h->a);
	for (const char *c = "bytes"; *c; c++) *(char *)zane_list_push(&h->a, 1) = *c;
	zane_text_bytes(joined, &h->a);
	check(is(joined, "bytes"));
	/* A set is a flag per byte. */
	uint8_t flags[256] = { 0 };
	flags['t'] = 1;
	zane_byte_set(&h->b, flags);
	check(zane_text_find_any(joined, 1, 5, &h->b) == 3);
	/* Each piece starts at a multiple of 4 bytes, after zeros. */
	const zane_piece pieces[] = { { ZL_ITEMS(&h->a), 5 }, { NULL, 0 }, { ZL_ITEMS(&h->a) + 1, 3 } };
	zane_text_pieces(joined, pieces, 3);
	check(joined->length == 11 && memcmp(joined->bytes, "bytes\0\0\0yte", 11) == 0);
	zane_clear((char *)joined->bytes + 1, 3);
	check(memcmp(joined->bytes, "b\0\0\0s\0\0\0yte", 11) == 0);
	zane_text_pieces(joined, pieces + 1, 1);
	check(is(joined, ""));
}

static void outside(handles *h) {
	zane_arguments(&h->a);
	check(ZL_COUNT(&h->a) >= 0);
	int64_t status = 0;
	h->left = (zane_text){ "unaligned.missing", 17, 0 };
	check(zane_file_kind(&h->left) == 0);
	zane_file_read(&h->joined, &h->left, &status);
	check(status != 0);
	zane_dir_list(&h->a, &h->left, &status);
	check(status != 0);
}

void zane_main(void) {
	zane_mark *scope = zane_scope_enter(0);
	handles *h = test_slot(scope, sizeof *h, 8, NULL);
	check((uintptr_t)&h->a % 8 == 1 && (uintptr_t)&h->left % 8 == 1);
	lists(h);
	texts(h);
	outside(h);
	zane_scope_drain(scope);
}
