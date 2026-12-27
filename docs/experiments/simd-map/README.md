# SIMD map

How much faster an O(n²) gravity loop gets when `map` runs a pure lambda on
several array elements at once with SIMD, and whether the compiler can
practically do it. Run from `main` at aafe4f1, in a cloud container with four
cores of an Intel Xeon that has AVX-512 (`lscpu`: model 167), with the pixi
environment's LLVM 21.1.8.

The program is gravity over 2000 stars: each star is pulled by the origin
and by all 2000 stars, one `sqrt` and one division per pull, and the pulls
are added in array order. Every variant prints a checksum over the bits of
the final positions, and all checksums must match.

## Step 1: the ceiling, without the compiler

**Design.** `ceiling/gravity.c` holds the step once, and `-DW=n` sets the lane
count. Three forms place the lanes:

- *elements*: `n` stars at once, the inner loop scalar in shape. This is what
  a SIMD `map` would emit.
- *inner loop, ordered adds, by hand*: `n` pulls on one star at once, whose
  results are then added one by one in order.
- *inner loop, ordered adds, by LLVM*: the scalar source, with LLVM started
  with `-force-ordered-reductions=true`. LLVM's loop vectorizer then makes
  the second form itself.

No variant uses a fast-math flag or a fused multiply-add
(`-ffp-contract=off`).

**Default target.** `zanec` builds for the processor `x86-64`
(`Build.cpu`), which has SSE2 and so two doubles per register. No flag
selects another processor.

**Results.** `python3 ceiling/measure.py CLANG`, 15 rounds in random order,
median (`results/ceiling.txt` has the quartiles, which are within 1% of the
medians, and the AVX-512 rows):

| target | scalar | elements, 2 lanes | elements, 4 lanes | elements, 8 lanes | inner loop, by LLVM |
| --- | ---: | ---: | ---: | ---: | ---: |
| x86-64 (default) | 10.85 ms | 5.51 ms, 1.97x | 5.45 ms, 1.99x | | 5.66 ms, **1.92x** |
| x86-64-v3 (AVX2) | 10.82 ms | 5.50 ms, 1.97x | 5.24 ms, 2.07x | 5.25 ms, 2.07x | 5.42 ms, **2.00x** |
| x86-64-v4 (AVX-512) | 10.81 ms | 5.46 ms, 1.99x | 5.25 ms, 2.07x | 5.43 ms, 2.00x | 8.31 ms, 1.31x |

All checksums match.

**Reading.**

1. The ceiling is 2x, and the default SSE2 target already reaches it.
   Wider registers add at most 5% on this processor. The likely cause is
   its divider, which takes about twice as long for four doubles as for
   two. A processor with a full-width divider should gain more from AVX2;
   no such machine was measured.
2. **LLVM gets 1.92x from the unchanged scalar loop, with bit-identical
   results, once it is allowed ordered reductions.** That is within 3% of
   the hand-written element lanes. For this benchmark the gain needs no
   `map` and no change to the language. LLVM computes the pulls two at a
   time and keeps the additions in order.

The ceiling is above the 1.3x limit set for stopping, so the experiment goes
on, with the LLVM option as the variant `map` has to beat.
