/* The program dev/bin/patched-valgrind runs to check its build's branch
   predictor. It is built once for each PAD, with -fno-toplevel-reorder so
   that PAD bytes of padding lie between its two functions `low` and
   `high`, which moves every branch of `high` relative to every branch of
   `low`. Each build takes the same branches in the same order, so the
   predictor must count the same mispredicted branches in the program's own
   code for every PAD. Stock Callgrind does not: it indexes its counters by
   7 bits of a branch's address, so which branches of `low` and `high`
   share counters changes with PAD.

   Each function tests bits of a pseudo-random value at many branches,
   some biased and some not, and `main` also calls through a table the
   value indexes, an indirect branch. */

#include <stdio.h>

#ifndef PAD
#define PAD 0
#endif
#define STRING(x) #x
#define SKIP(n) ".skip " STRING(n)

/* A branch taken when bits K and K + 1 of V are both set, a quarter of the
   time, and one taken when bit K is set, half the time. */
#define TEST(k) \
  if (((v >> (k)) & 3) == 3) acc += (k); \
  if ((v >> ((k) + 7)) & 1) acc ^= (k);
#define TESTS(k) TEST(k) TEST((k) + 1) TEST((k) + 2) TEST((k) + 3)

static unsigned long low(unsigned long acc, unsigned long v) {
  TESTS(0) TESTS(4) TESTS(8) TESTS(12)
  return acc;
}

#if PAD > 0
__asm__(".text\n" SKIP(PAD) "\n");
#endif

static unsigned long high(unsigned long acc, unsigned long v) {
  TESTS(1) TESTS(5) TESTS(9) TESTS(13)
  return acc;
}

static unsigned long (*const ops[])(unsigned long, unsigned long) = {low, high, high, low};

int main(void) {
  unsigned long state = 12345, acc = 0;
  for (int i = 0; i < 100000; i++) {
    state = state * 6364136223846793005UL + 1442695040888963407UL;
    unsigned long v = state >> 33;
    acc = ops[(v >> 20) & 3](acc, v);
    acc = low(acc, v >> 1);
    acc = high(acc, v >> 2);
  }
  printf("%lu\n", acc);
  return 0;
}
