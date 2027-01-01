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
Cambrian's own host without a window. The component has 297 KB.
