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

What changed for a WebAssembly target, and for no other:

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

A script, `wasm-cc`, was the C compiler for these builds. It compiled C with
clang, linked with `wasm-ld`, lowered the memory and made the component. The
steps are now in `zanec` (step 3).

**Results.** A counter starts, and counts clicks in
Cambrian's own host without a window. The component has 297 KB. A second app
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

## Step 3: the tools in the compiler

**Design.** `zanec` links with the LLD built into it and runs `wasm-opt` and
`wasm-tools` itself, and a release holds these tools and the C library.
[`lowering.md`](../../design/lowering.md) §7 describes the build and its limits.
An app's packages give its interface in their C
([`ffi.md`](../../design/ffi.md) ffi-F21), so no build names a `.wit` file. An app writes its
output to WASI's `stdout` instead of Cambrian's console interface.

**Results.** The app `tests/release/fixtures/wasm/sums` builds in half a second
without a C compiler, and runs in Wasmtime in 256 MiB. Its component has 48 KB,
since the link now drops the C library's debug information.

## What remains

- Pointers stay 8 bytes wide, so values that hold pointers take more memory than
  a 32-bit layout would.
- An unoptimized build would need `Rewrite` to read WebAssembly objects.
- The component model's calls are written by hand in C for each interface.
