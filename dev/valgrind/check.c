/* The program dev/valgrind/check.py runs under the patched Callgrind to
   check its branch predictor (dev/valgrind/README.md). Built with -O0 and
   -fno-toplevel-reorder, its functions keep the branches written here, in
   the order written here.

   Each function from `always` to `rivals` runs a loop of N passes whose
   branches each take a fixed pattern of outcomes, and check.py holds the mispredicted
   branches Callgrind counts in each function's own code to what that
   behaviour allows.

   `low` and `high` test bits of pseudo-random values at many branches. The
   program is built once for each PAD, with PAD bytes of padding between
   them, which moves every branch of `high` relative to every branch of
   `low`. Each build takes the same branches in the same order, so check.py
   requires the same counts from every build. */

#include <stdio.h>

#ifndef PAD
#define PAD 0
#endif
#define STRING(x) #x
#define SKIP(n) ".skip " STRING(n)

#define N 100000

/* The pseudo-random sequence every function below draws from: a 64-bit
   linear congruential generator, read from its high bits. */
static unsigned long long state = 12345;
static unsigned long next(void) {
  state = state * 6364136223846793005ULL + 1442695040888963407ULL;
  return state >> 33;
}

/* The loop's own branch, taken on every pass but the last. */
static unsigned long always(void) {
  unsigned long acc = 0;
  for (int i = 0; i < N; i++)
    acc += i;
  return acc;
}

/* A branch taken on every other pass, a pattern the global history
   holds. */
static unsigned long alternating(void) {
  unsigned long acc = 0;
  for (int i = 0; i < N; i++)
    if (i & 1)
      acc++;
  return acc;
}

/* A branch on a pseudo-random bit, whose outcome no history of earlier
   outcomes predicts. */
static unsigned long random_bits(void) {
  unsigned long acc = 0;
  for (int i = 0; i < N; i++)
    if (next() & 1)
      acc++;
  return acc;
}

static unsigned long one(unsigned long x) { return x + 1; }
static unsigned long two(unsigned long x) { return x + 2; }

/* An indirect call that always reaches `one`. */
static unsigned long same_target(void) {
  unsigned long (*volatile target)(unsigned long) = one;
  unsigned long acc = 0;
  for (int i = 0; i < N; i++)
    acc = target(acc);
  return acc;
}

/* An indirect call that reaches `one` and `two` in turn. */
static unsigned long two_targets(void) {
  unsigned long (*const targets[])(unsigned long) = {one, two};
  unsigned long acc = 0;
  for (int i = 0; i < N; i++)
    acc = targets[i & 1](acc);
  return acc;
}

/* Two functions of the same code, each on a 128-byte boundary, so their
   branches lie at the same offsets and share their low 7 address bits.
   Each first tests the 7 bits of PATTERN, which `rivals` passes both the
   same, so both reach their `if (go)` with the same 7 outcomes in the
   global history. Stock Callgrind therefore gives both `if (go)`s one
   counter, which `rival_taken` (`go` set, its body run) moves towards
   "not taken" and `rival_skipped` (`go` clear) towards "taken". */
#define PATTERN_TESTS \
  if (pattern & 1) acc += 1; \
  if (pattern & 2) acc += 2; \
  if (pattern & 4) acc += 3; \
  if (pattern & 8) acc += 4; \
  if (pattern & 16) acc += 5; \
  if (pattern & 32) acc += 6; \
  if (pattern & 64) acc += 7;

__attribute__((aligned(128), noinline)) static unsigned long rival_taken(unsigned long acc, int pattern, int go) {
  PATTERN_TESTS
  if (go)
    acc++;
  return acc;
}

__attribute__((aligned(128), noinline)) static unsigned long rival_skipped(unsigned long acc, int pattern, int go) {
  PATTERN_TESTS
  if (go)
    acc++;
  return acc;
}

static unsigned long rivals(void) {
  unsigned long acc = 0;
  for (int i = 0; i < N; i++)
    acc = rival_skipped(rival_taken(acc, 0x55, 1), 0x55, 0);
  return acc;
}

/* A branch taken when bits K and K + 1 of V are both set, a quarter of the
   time, and one taken when bit K + 7 is set, half the time. */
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

static unsigned long shifted(void) {
  unsigned long acc = 0;
  for (int i = 0; i < N; i++) {
    unsigned long v = next();
    acc = high(low(acc, v), v >> 2);
  }
  return acc;
}

int main(void) {
  unsigned long acc = always() + alternating() + random_bits() + same_target() + two_targets() + rivals() +
                      shifted();
  printf("%lu\n", acc);
  return 0;
}
