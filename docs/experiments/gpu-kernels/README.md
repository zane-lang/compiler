# GPU kernels

**Question.** Can Zane run an ordinary function value on a GPU, for any type a
program declares, without giving `std` a privilege that another package lacks?

**Answer so far.** Yes, for functions that compute on numbers and on structs,
variants, arrays and lists of numbers. The prototype has run only on Mesa's
software Vulkan driver (lavapipe), which executes shaders on the CPU, so its
results are checked and its speed on a GPU is unknown.

The experiment started on commit `a945ea0`, with `zane-lang/std` at `f448149`.
Its switch, `ZANE_GPU=1`, exists, and it is off by default: without it, a
program cannot name the three intrinsics below.

## How to build and run

```bash
just _zanec
docs/experiments/gpu-kernels/run /path/to/std
```

`run` calls `fetch.sh`, which downloads
[wgpu-native](https://github.com/gfx-rs/wgpu-native) from the wheel of the
Python package `wgpu` 0.33.0, then builds and runs each program in `programs/`.
Name a program to run it alone, such as `run /path/to/std bodies`, and set
`ZANEC_FLAGS=--optimize` for an optimized build. wgpu-native picks the fastest
GPU itself. A machine without one can use lavapipe through
`VK_ICD_FILENAMES`.

| Path | Holds |
|---|---|
| `gpu/` | The Zane package `gpu` and its C file |
| `programs/agreement` | A comparison of CPU and GPU results |
| `programs/bodies` | The timing of one all-pairs loop on both |
| `programs/plain` | A kernel in a program that does not import `core` |
| `programs/stars`, `programs/stop` | A small example, and an index out of range |
| `results/` | What `run` printed, unoptimized and optimized |

## What a program writes

```zane
type Star = struct { place Vec; mass F32; alive Bool; id Int; }

near Buffer[List[Star]] = gpu!upload(stars);
pulls Buffer[List[F32]] = gpu!fill(1000, near, F32(i Int, all List[Star]) => total(all, all[i]));
made List[F32] = gpu!read(pulls);
```

`fill` calls the lambda once for each position from 1 through 1000, at the same
time and in no order. `total` is a normal verb that the CPU can call too. A
`Buffer` stays in the GPU's memory, and a later `fill` can take it as an input.

## Step 1: three intrinsics

**Design.** The compiler gains three intrinsics, whose signatures name only
type parameters and `@primitives$` types:

| Intrinsic | Gives |
|---|---|
| `@primitives$String.kernel(make)` | The WGSL text of a compute shader that calls `make` with each position and with up to four inputs |
| `@primitives$toBytes(value)` | The bytes that a value, or each element of a list, is stored in |
| `@primitives$fromBytes(T, bytes)` | The `T` that such bytes hold |

Every rule about them is a rule about layouts. A type may be used when its
layout holds no address, or when the layout is one list of such values.
Lowering (`Lower_data.stored`) checks it and points at the call. The compiler
converts the position to the lambda's own position type as it does for
`Array.fill`, by the implicit constructor that type declares.

The `gpu` package is ordinary Zane and C. Another package can replace it, use
another graphics library, or only print the shader.

**Results.** `programs/plain` makes a kernel from its own position type, element
type and list wrapper, and imports no package.

## Step 2: from a function to a shader

**Design.** `lib/kernel` runs on the code-generation tree of the whole program,
after `comptime` calls and before optimization.

- `Program` finds which function each kernel is made from. A verb such as
  `gpu`'s `fill` receives that function as a parameter, so the pass copies the
  verb once for each function its callers pass. The kernel call in each copy
  then becomes a string constant.
- `Translate` writes the shader. It expands every call in place, because a
  shader has no recursion and no function values, and it tracks addresses and
  lists while it translates, because a shader has no general pointers.
- `Wgsl` reads and writes values in the exact bytes Zane stores them in,
  including packed structs and variants whose tag is a spare byte of the
  payload. Uploading and reading back are therefore plain copies.

A function that no shader can run is a build error with the reason:

```text
Error: `app$main()$lambda1` cannot be a GPU kernel: it calls `app$listed(core$Int)`, which makes a list
```

Recursion, strings, new lists, boxed members, C calls, capabilities and a
function value chosen at run time are refused this way.

An index out of range cannot stop a shader. The invocation records the index and
ends, later kernels do nothing, and the next `gpu!read` stops the program with
the usual `index out of range`.

**Results.** `programs/agreement` runs 40 checks, and all of them pass in
unoptimized and optimized builds:

- 35 compare the results of one function at 300 positions on the CPU and the
  GPU, by their bytes or, for a variant with unused bytes, by a text of the
  value. They cover each kind of type, each exact scalar operation at edge
  values, and returns from inside loops.
- One allows a difference: the approximate functions of a 32-bit float must
  agree within 0.0003.
- Four check runs of other shapes: a value, a list and an earlier result as
  inputs of one kernel; an empty list; no positions; and 5,000,000 positions.

## Step 3: rounding

`programs/stars` adds up products and quotients of 32-bit floats, and 992 of its
1000 results are bit for bit the CPU's. The others differ because a shader's
compiler may reorder float operations. One case shows it: for `a = 0.1`, the
32-bit product `a * a * 1000000000.0` is 10000001 in the written order, which is
the CPU's result, and 10000000 as `a * (a * 1000000000.0)`, which is the GPU's.
Single operations agreed in every check. In `programs/bodies`, sums of 8192
terms differ from the CPU's by at most 2.2e-7 of their size.

WGSL has no way to forbid the reordering. A language rule for GPU code would
have to allow it, or the compiler would have to emit SPIR-V, whose
`NoContraction` decoration restricts it.

## Step 4: time

`programs/bodies` computes 8192 × 8192 pairs on one CPU thread and through the
GPU path. lavapipe runs the shader on this machine's 4 CPU threads, so the
table compares two ways of using the CPU, and says nothing about a GPU.

| Optimized build | CPU, 1 thread | Shader on 4 threads, second run |
|---|---|---|
| 16-byte elements | 53 ms | 32 ms |
| 21-byte elements | 51 ms | 52 ms |

The times are of one run each. The 21-byte elements start at any byte, so the
shader reads each member from two words. The CPU has no such cost.

## Limits of the devices

| Needed for | Vulkan | Metal | Direct3D 12 |
|---|---|---|---|
| 64-bit integers, which every kernel's position is | yes | yes | yes |
| 64-bit floats | yes | no | no |

The table is what wgpu-native's header lists; a single GPU can lack either one.
Browsers offer neither.

## What remains

- **A real GPU.** Correctness and speed are unmeasured on one. Run
  `ZANEC_FLAGS=--optimize run /path/to/std agreement bodies`.
- **Separate compilation.** The pass needs every caller of a verb that takes a
  kernel's function. A build of the whole program with one `zanec` call has
  them. A build that compiles packages to objects of their own is untested.
- **Error positions.** A refusal names the lambda by its symbol, not its line,
  because the code-generation tree holds no source positions.
- **Unused bytes.** A variant's shorter payload leaves bytes that hold whatever
  was in memory, and `toBytes` copies them. Two equal variants can therefore
  give different bytes.
- **Work the prototype has no form for.** A kernel makes one value for each
  position. Sums over a list, writes to chosen positions and shared memory
  between invocations need further intrinsics.
- **Repeated reads.** The shader checks an index each time the program writes
  it, even twice in a row. The effect on speed is unmeasured.
- **Delivery.** The `gpu` package opens wgpu-native with `dlopen`, so it does
  not build on Windows, and nothing installs the library.
