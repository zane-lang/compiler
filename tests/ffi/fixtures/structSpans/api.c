#include "api.h"

#include <stddef.h>
#include <string.h>

int64_t sum_events(zane_span events) {
	const event_t *e = events.data;
	int64_t total = 0;
	for (size_t i = 0; i < events.count; i++) total += e[i].time * e[i].code + (int64_t)e[i].value;
	return total;
}

double sum_vecs(zane_span vecs) {
	const vec2_t *v = vecs.data;
	double total = 0;
	for (size_t i = 0; i < vecs.count; i++) total += v[i].x * v[i].y;
	return total;
}

double path_length(path_t path) {
	return sum_vecs(path.from) + 10 * sum_vecs(path.to);
}

double block_total(block_t block) {
	const float *s = block.samples.data;
	double total = block.channel * 1000.0;
	for (size_t i = 0; i < block.samples.count; i++) total += s[i];
	return total;
}

double const_total(const block_t block) {
	return block_total(block) * 2;
}

/* A view of the first event's code, inside the block its conversion took,
   which the glue frees as the call returns: the glue copies the bytes
   first. */
zane_bytes first_code(zane_span events) {
	const event_t *e = events.data;
	return events.count ? (zane_bytes){ &e[0].code, 1 } : (zane_bytes){ 0, 0 };
}

static int64_t owner_weight(owner_t owner);

int64_t leaf_sum(zane_span leaves) {
	const leaf_t *l = leaves.data;
	int64_t total = 0;
	for (size_t i = 0; i < leaves.count; i++) total += l[i].weight + owner_weight(l[i].owner);
	return total;
}

static int64_t owner_weight(owner_t owner) {
	return owner.tag * 100 + leaf_sum(owner.leaves);
}

int64_t owner_sum(zane_span owners) {
	const owner_t *o = owners.data;
	int64_t total = 0;
	for (size_t i = 0; i < owners.count; i++) total += owner_weight(o[i]);
	return total;
}

/* The bus's digest: its name's bytes, each block's total and the events'
   sum, or -1 when some padding byte of an event is not zero
   (ffi.md §3.3). */
int64_t bus_digest(bus_t bus) {
	const uint8_t *name = bus.name.data;
	int64_t digest = 0;
	for (size_t i = 0; i < bus.name.count; i++) digest += 10000 * name[i];
	const block_t *b = bus.blocks.data;
	for (size_t i = 0; i < bus.blocks.count; i++) digest += (int64_t)block_total(b[i]);
	const unsigned char *bytes = bus.events.data;
	int padded = 0;
	for (size_t i = 0; i < bus.events.count; i++)
		for (size_t at = offsetof(event_t, code) + 1; at < offsetof(event_t, value); at++) padded |= bytes[i * sizeof(event_t) + at];
	return padded ? -1 : digest + sum_events(bus.events);
}

int64_t tree_sum(node_t node) {
	const node_t *k = node.kids.data;
	int64_t total = node.value;
	for (size_t i = 0; i < node.kids.count; i++) total += 10 * tree_sum(k[i]);
	return total;
}

int64_t with_events(int64_t (*f)(zane_span events)) {
	event_t e[3] = { { 100, 1, 0.5f }, { 200, 2, 1.5f }, { 300, 3, 2.5f } };
	int64_t r = f((zane_span){ e, 3 });
	/* The function value read a copy of its own. */
	memset(e, 0xff, sizeof e);
	return r;
}

int64_t with_bus(int64_t (*f)(bus_t bus)) {
	float left[] = { 1, 2, 3 }, right[] = { 10, 20 };
	block_t blocks[] = { { 1, { left, 3 } }, { 2, { right, 2 } } };
	event_t events[] = { { 5, 9, 0.25f } };
	const char *name = "main";
	bus_t bus = { { name, strlen(name) }, { blocks, 2 }, { events, 1 } };
	return f(bus);
}

int64_t with_tree(int64_t (*f)(node_t node)) {
	node_t leaves[] = { { 2, { 0, 0 } }, { 3, { 0, 0 } } };
	node_t mid[] = { { 4, { leaves, 2 } } };
	node_t root = { 1, { mid, 1 } };
	return f(root);
}
