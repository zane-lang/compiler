/* A runtime part: an exported function, a static one it calls, and a struct
   both use. */
struct fixture_pair {
	int left;
	int right;
};

static int fixture_sum(struct fixture_pair *pair) {
	return pair->left + pair->right;
}

int fixture_part_entry(void) {
	struct fixture_pair pair = {1, 2};
	return fixture_sum(&pair);
}
