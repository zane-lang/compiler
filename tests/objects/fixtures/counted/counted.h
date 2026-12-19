static long long counted_total;

static inline long long counted_read(void) { return counted_total; }
long long counted_bump(long long by);
