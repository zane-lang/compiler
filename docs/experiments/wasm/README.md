# WebAssembly

This experiment tests whether a Zane program can run as an app of
[Cambrian](https://github.com/TheLazyCat00/cambrian), whose apps are
WebAssembly components, so that a
[tessera](https://github.com/zane-lang/tessera) UI can run there later. The
log records each step and what remains.

## Step 1: a counter in Cambrian

**Design.** `zanec` lays out every type for 8-byte pointers, and Cambrian runs
modules with a 32-bit memory. So `zanec` builds for `wasm64`, where its layout
holds, and after the link Binaryen's `--memory64-lowering` rewrites the module
to a 32-bit memory. Pointers stay 8 bytes wide inside the program. The app is
a plugin library (`--library`): Cambrian calls its exports, and the app keeps
its state in a C-held object.

What changed for a `wasm` target, and for no other:

- `lib/codegen/callback_entries.ml`: a function's C entry is found in a table in
  the section `zane_entries`, since a WebAssembly function has no code address
  to keep an offset before.
- `lib/codegen/build.ml`: the C names a plugin offers are given in the LLVM
  module, since the object rewriter does not read WebAssembly objects. A build
  therefore needs `--optimize` and links no prebuilt objects.
- `runtime/region.c`: a reservation is a zeroed block of the C heap, and no
  fault handler is installed.
- `runtime/spawn.c`: the pool keeps no thread, so a spawned call runs when it is
  joined.
- `runtime/arena.c`: a long list reserves only the memory it uses.

`wasm-cc` is the C compiler for these builds. It compiles C with clang, links
with `wasm-ld`, lowers the memory and makes the component. `system.c` stands in
for the operating system.

**Results.** `apps/counter` starts, and counts the clicks of `events.txt` in
Cambrian's own host without a window. The component has 297 KB. `apps/spawned`
adds up two lists in spawned calls, one of 200,000 numbers, and gets the right
sum twice.

## Step 2: tessera's task list

**Design.** The app is in tessera's repository, in
`docs/experiments/cambrian/tasks`. It runs the packages `gui`, `layout` and
`tasklist` unchanged and draws their primitives in one Cambrian `surface`.

**Results.** The task list starts, draws and answers clicks. Its log in tessera
has the numbers and the limits of drawing in a surface. tessera's package
`cambrian` runs any widget as an app, and shows it with Cambrian's own boxes, texts
and text fields.

## Setup

The tools are Emscripten 4.0.9 from conda-forge, which brings clang 21 and
`wasm-ld`, Binaryen 126 and wasm-tools 1.240.0 from their GitHub releases, and a
checkout of Cambrian. conda-forge's Binaryen refuses 64-bit tables, so the newer
one must come first on the `PATH`. Emscripten builds its C library once:

```bash
embuilder build --wasm64 libc libdlmalloc libstandalonewasm-nocatch-memgrow libcompiler_rt
```

`build APP` builds `apps/APP` to `APP.wasm` here, with the variables that
`wasm-cc` lists set. Cambrian runs the result without a window:

```bash
browser-app run counter.wasm --events apps/counter/events.txt
```

## What remains

- A build needs `--optimize`, because an unoptimized build gives C names back in
  object files, which `lib/foreign` cannot rewrite for WebAssembly.
- A call chain that overruns its frame region is not caught: WebAssembly has no
  protected pages, so the overrun writes over other memory.
- A program has one thread. A pool's workers and spawned calls run one after
  another.
- A frame region takes its memory at the start. The builds here ask for 8 MiB
  and 1 MiB with `--fixed-region` and `--spawned-fixed-region`.
- A list that outgrows its memory is copied, because no addresses are reserved
  after it.
- Pointers stay 8 bytes wide, so values that hold pointers take more memory than
  a true 32-bit layout would. A 32-bit layout in `zanec` would also make the
  lowering unnecessary.
- `zane build --target wasm64-unknown-emscripten` makes an app when `ZANE_COMPILER`
  names this compiler and `ZANE_CC` and `ZANE_BITCODE_CC` name `wasm-cc`. A compiler
  release holds none of the tools that `wasm-cc` runs, and CI does not test an app.
- The component model's calls are written by hand in C for each app.
