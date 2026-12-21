#include <zane_ffi.h>

/* An event as tessera's plugin API lays it out: its fields in declaration
   order, with padding after `code`, which Zane moves to the end. */
typedef struct {
	int64_t time;
	uint8_t code;
	float value;
} event_t;

/* Laid out alike in Zane and C, so lent in place. */
typedef struct {
	float x, y;
} vec2_t;

typedef struct {
	int32_t channel;
	zane_span samples; /* float */
} block_t;

typedef struct {
	zane_span name;   /* uint8_t */
	zane_span blocks; /* block_t */
	zane_span events; /* event_t */
} bus_t;

typedef struct {
	int32_t value;
	zane_span kids; /* node_t */
} node_t;

/* An owner holds a list of leaves, each of which holds an owner inline:
   the list breaks the cycle. */
typedef struct {
	int32_t tag;
	zane_span leaves; /* leaf_t */
} owner_t;

typedef struct {
	int32_t weight;
	owner_t owner;
} leaf_t;

/* Two lists of one element type C reads in place. */
typedef struct {
	zane_span from; /* vec2_t */
	zane_span to;   /* vec2_t */
} path_t;

int64_t sum_events(zane_span events);
double sum_vecs(zane_span vecs);
double path_length(path_t path);
double block_total(block_t block);
double const_total(const block_t block);
zane_bytes first_code(zane_span events);
int64_t owner_sum(zane_span owners);
int64_t leaf_sum(zane_span leaves);
int64_t bus_digest(bus_t bus);
int64_t tree_sum(node_t node);
int64_t with_events(int64_t (*f)(zane_span events));
int64_t with_bus(int64_t (*f)(bus_t bus));
int64_t with_tree(int64_t (*f)(node_t node));
