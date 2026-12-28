# GPU kernels

**Question.** Can Zane run an ordinary function value on a GPU, for any type a
program declares, without giving `std` a privilege that another package lacks?

The language's rules are in the spec's
[`kernels.md`](https://github.com/zane-lang/spec/blob/main/spec/kernels.md).

**Answer so far.** Yes, for functions that compute on numbers and on structs,
variants, arrays and lists of numbers. The prototype has run only on Mesa's
software Vulkan driver (lavapipe), which executes shaders on the CPU, so its
results are checked and its speed on a GPU is unknown.

The experiment started on commit `a945ea0`, with `zane-lang/std` at `f448149`.
Its switch, `ZANE_GPU`, is removed: the intrinsics below exist in every build.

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
`VK_ICD_FILENAMES`. The program loads the library from the path in
`ZANE_GPU_LIBRARY`, which `run` sets and which only `gpu/device.c` reads.

| Path | Holds |
|---|---|
| `gpu/` | The Zane package `gpu` and its C file |
| `programs/agreement` | A comparison of CPU and GPU results |
| `programs/bodies` | The timing of one all-pairs loop on both |
| `programs/damaged` | `fromBytes` on valid bytes, or on bytes damaged as three arguments ask |
| `programs/plain` | A kernel in a program that does not import `core` |
| `programs/stars`, `programs/stop` | A small example, and an index out of range |
| `results/` | What `run` printed, unoptimized and optimized |

## What a program writes

```zane
type Star = struct { place Vec; mass F32; alive Bool; id Int; }

// One result for each star.
pulls List[F32] = gpu!map(stars, stars, F32(star Star, all List[Star]) => total(all, star));

// One result for each position from 1 through the count.
pixels List[Color] = gpu!fill(1920 * 1080, scene, Color(i Int, scene Scene) => trace(scene, i));
```

`map` calls the lambda once for each element of its first argument, and `fill`
calls it once for each position from 1 through the count. The calls run at the
same time and in no order. `total` and `trace` are normal verbs that the CPU can
call too. The names are the CPU's, `List.fill` and `values:map(make)`.

The second argument is the state, which every call receives and which either
verb can go without. `map` can also pass each element's position, before the
state. A state is a value, a list, or a struct whose members are values and
lists, such as a `Scene` with a list of shapes and a list of lights.

Both verbs copy their arguments to the GPU and the results back in every call. A
program that runs several kernels over the same data keeps it on the GPU:

```zane
near Buffer[List[Star]] = gpu!upload(stars);
ids Buffer[List[Int]] = gpu!map(near, Int(star Star) => star.id);
made List[Int] = gpu!read(ids);
```

`map` and `fill` return a `Buffer` when their arguments are buffers. A `fill`
without a state has no argument that marks whether the caller wants a list or a
buffer, so its buffer form has a name of its own, `fillBuffer`.

## Step 1: the intrinsics

**Design.** The compiler gains intrinsics, whose signatures name only
type parameters and `@primitives$` types:

| Intrinsic | Gives |
|---|---|
| `@primitives$String.kernel(make)` | The WGSL text of a compute shader that calls `make` with each position and with up to four inputs |
| `@primitives$String.mapKernel(make)` | The same for a `make` that receives an element of the first input, then its position or a state or both (step 5) |
| `@primitives$toBytes(value)` | The bytes that a value, or each element of a list, is stored in |
| `@primitives$fromBytes(T, bytes)` | The `T` that such bytes hold |

Every rule about them is a rule about layouts. A type may be used when its
layout holds no address, when the layout is one list of such values, or when it
is a struct of both (step 5).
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

**Results.** `programs/agreement` ran 40 checks, and all of them passed in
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
Every check of a single operation gave the same value on both. In `programs/bodies`, sums of 8192
terms differ from the CPU's by at most 2.2e-7 of their size.

WGSL has no way to forbid the reordering, and its specification allows more than
lavapipe does: a division may be off by 2.5 units in the last place, a subnormal
may become zero, and an infinity or a NaN may give any value. The language's
rule therefore makes every float operation in a kernel approximate.

## Step 4: time

`programs/bodies` computes 8192 × 8192 pairs on one CPU thread and through the
GPU path. lavapipe runs the shader on this machine's 4 CPU threads, so the
table compares two ways of using the CPU and holds no measurement of a GPU.

| Optimized build | CPU, 1 thread | Shader on 4 threads, second run |
|---|---|---|
| 16-byte elements | 53 ms | 31 ms |
| 21-byte elements | 51 ms | 51 ms |

The times are of one run each. The 21-byte elements start at any byte, so the
shader reads each member from two words. The CPU has no such cost.

## Step 5: `map`, and a state with several lists

**Design.** The first version had only `fill` over buffers, so the shortest
program took three calls, and a state could be one value or one list.

- **The one-call verbs** are written in Zane in the `gpu` package: they upload,
  run and read back.
- **`mapKernel`** passes the element itself. `gpu`'s `map` cannot wrap its `make`
  in a lambda that reads `all[i]`, because a lambda cannot use the verb's
  parameter `make`. A version for a state takes the state's type as an argument,
  `mapKernel(S, make)`, because a function of two arguments does not show whether
  the second is a position or a state.
- **A struct with lists** becomes one block of bytes. A header holds each member
  that is not a list, and for each list the offset of its first element and its
  count. The elements follow, each list from a multiple of 4 bytes. In the
  shader, each list is then a place in the one buffer, and a member is read only
  where the kernel uses it. Lists may be members of a struct inside the struct.

Lists inside a list, a variant or an array stay refused, as do strings,
references and boxed members. A kernel's result may not hold a list, because
each call would need its own room.

**Results.** Six more checks in `programs/agreement` pass, 46 in all, in
unoptimized and optimized builds. They cover each form of `map` on plain values
and on buffers, a chain of four runs, an empty list, a state with four lists and
an array, a kernel that writes to its copy of that state, and the same struct
sent to the GPU and back. An index out of range in a state's list stops the
program, and `@primitives$fromBytes` stops on bytes too short for the lists their
header names.

`@primitives$fromBytes` also stops the program with "the bytes hold no value of
the type" when a `Bool`, an enum member or a variant case in the bytes does not
exist. It checks the bytes before it reads a value from them, and it runs no
check for a type of only numbers. `programs/damaged` reads six values: an enum,
a `Bool`, a variant with a tag, a variant without one, a list of structs and a
struct with two lists. We replaced each of their bytes with eight different
values, 1904 inputs in all. Every input gave a value or stopped the program, and
the unoptimized and the optimized build agreed on all but two. Those two change
a variant to a case with a longer payload, which covers a byte that `toBytes`
had left unset, so their result differed from one run to the next (see step 6).

**Values of 4 GiB and more.** The first version of `toBytes` passed the bytes to
the runtime in a list's handle, whose count is 32 bits wide. A list of 524289
arrays of 1024 `Int` takes 4294975488 bytes, and `toBytes` gave a string of the
low 32 bits of that number, 8192 bytes, without an error. A struct that holds
the same list stopped the program. The runtime now joins the pieces of the value
into the string (`zane_text_pieces`) with 64-bit sizes, and both values give all
of their bytes. `fromBytes` stops the program at more elements than a list can
hold. We ran these cases by hand, because each needs 8 GiB of memory. A kernel
receives the byte count of an input in 32 bits, so the `gpu` package stops the
program when an input or a run's results take more than 2^32 - 1 bytes.

## Step 6: bytes that hold no part of a value

A variant's shorter payload leaves bytes beside it that hold whatever was in
memory, and `toBytes` copied them. A program that passed its bytes on could
pass on an old value or an address with them. `toBytes` now writes zeros there
(`cleared` in `lib/cgt/lower_data.ml`). A type without such bytes is still one
copy, and a list whose elements have them takes one more pass over its elements.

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
  them. A library's object cannot hold an exported verb that takes a
  kernel's function, and `zanec` refuses it. A generic verb such as `gpu!map` is made again in each
  object that calls it, and `tests/objects/kernels_test.py` links such a program.
- **Error positions.** A refusal names the lambda by its symbol, not its line,
  because the code-generation tree holds no source positions.
- **Compile time.** `comptime` refuses `toBytes` and `fromBytes`, and the
  language does not ([`spec-divergences.md`](../../spec-divergences.md) §31).
- **Changing a buffer in place.** A run always makes a new buffer. `each` is the
  name kept for a verb that updates the elements of a buffer, where each call
  may write only its own element.
- **Lists inside elements.** A list of structs that hold lists needs an offset
  and a count for every element.
- **Work the prototype has no form for.** A kernel makes one value for each
  position or element. Sums over a list, writes to chosen positions and shared memory
  between invocations need further intrinsics.
- **Repeated reads.** The shader checks an index each time the program writes
  it, even twice in a row. The effect on speed is unmeasured.
- **Delivery.** The `gpu` package opens wgpu-native with `dlopen`, so it does
  not build on Windows, and nothing installs the library.
