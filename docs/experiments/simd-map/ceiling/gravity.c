// The gravity step, written once and compiled for each lane count (-DW=1, 2,
// 4 or 8). W lanes hold W stars `i`; the inner loop over `j` is the scalar
// loop, so each star's additions keep their written order.
// -DORDERED=1 instead puts the lanes on the inner loop: it computes W pulls
// on one star at once and adds them one by one, in order.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#ifndef W
#define W 1
#endif
#define N 2000
typedef struct { double x, y; } Vec;
typedef struct { Vec pos, vel; } Star;
static Star stars[N];
static Vec acc[N];
static const double gravity = 1, starMass = 0.00005, coreMass = 1, soft = 0.03, step = 0.005;

static double seconds(void) {
	struct timespec t;
	clock_gettime(CLOCK_MONOTONIC, &t);
	return t.tv_sec + t.tv_nsec * 1e-9;
}

static inline Vec pull(Vec from, Vec to, double mass) {
	double dx = to.x - from.x, dy = to.y - from.y;
	double d2 = dx * dx + dy * dy + soft * soft;
	double f = gravity * mass / (d2 * __builtin_sqrt(d2));
	return (Vec){dx * f, dy * f};
}

static inline Vec accelerate(Vec at) {
	Vec a = pull(at, (Vec){0, 0}, coreMass);
	for (int j = 0; j < N; j++) {
		Vec p = pull(at, stars[j].pos, starMass);
		a.x += p.x;
		a.y += p.y;
	}
	return a;
}

#if W > 1
typedef double D __attribute__((vector_size(8 * W)));
typedef struct { D x, y; } VecW;
static inline D splat(double d) { return d - (D){0}; }
static inline D root(D v) { return __builtin_elementwise_sqrt(v); }
static inline VecW pullW(VecW from, VecW to, double mass) {
	D dx = to.x - from.x, dy = to.y - from.y;
	D d2 = dx * dx + dy * dy + splat(soft * soft);
	D f = splat(gravity * mass) / (d2 * root(d2));
	return (VecW){dx * f, dy * f};
}
#endif

__attribute__((noinline)) static void accelerations(void) {
	int i = 0;
#if W > 1 && defined ORDERED
	for (; i < N; i++) {
		Vec at = stars[i].pos, a = pull(at, (Vec){0, 0}, coreMass);
		VecW from = {splat(at.x), splat(at.y)};
		int j = 0;
		for (; j + W <= N; j += W) {
			VecW to;
			for (int k = 0; k < W; k++) to.x[k] = stars[j + k].pos.x, to.y[k] = stars[j + k].pos.y;
			VecW p = pullW(from, to, starMass);
			for (int k = 0; k < W; k++) a.x += p.x[k], a.y += p.y[k];
		}
		for (; j < N; j++) {
			Vec p = pull(at, stars[j].pos, starMass);
			a.x += p.x, a.y += p.y;
		}
		acc[i] = a;
	}
#elif W > 1
	for (; i + W <= N; i += W) {
		VecW at;
		for (int k = 0; k < W; k++) at.x[k] = stars[i + k].pos.x, at.y[k] = stars[i + k].pos.y;
		VecW a = pullW(at, (VecW){splat(0), splat(0)}, coreMass);
		for (int j = 0; j < N; j++) {
			VecW p = pullW(at, (VecW){splat(stars[j].pos.x), splat(stars[j].pos.y)}, starMass);
			a.x += p.x;
			a.y += p.y;
		}
		for (int k = 0; k < W; k++) acc[i + k] = (Vec){a.x[k], a.y[k]};
	}
#endif
	for (; i < N; i++) acc[i] = accelerate(stars[i].pos);
}

int main(int argc, char **argv) {
	int steps = atoi(argv[1]);
	uint64_t seed = 12345;
	for (int i = 0; i < N; i++) {
		double r[4];
		for (int k = 0; k < 4; k++) {
			seed = (seed * 1103515245 + 12345) % 2147483648u;
			r[k] = (double)seed / 2147483648.0 * 2 - 1;
		}
		stars[i] = (Star){{r[0], r[1]}, {r[2], r[3]}};
	}
	double t = seconds();
	for (int s = 0; s < steps; s++) {
		accelerations();
		for (int i = 0; i < N; i++) stars[i].vel.x += acc[i].x * step, stars[i].vel.y += acc[i].y * step;
		for (int i = 0; i < N; i++) stars[i].pos.x += stars[i].vel.x * step, stars[i].pos.y += stars[i].vel.y * step;
	}
	t = seconds() - t;
	uint64_t sum = 0;
	for (int i = 0; i < N; i++) {
		uint64_t b[2];
		memcpy(b, &stars[i].pos, 16);
		sum = (sum * 31 + b[0]) * 31 + b[1];
	}
	printf("%016lx\n", sum);
	fprintf(stderr, "%.6f\n", t);
}
