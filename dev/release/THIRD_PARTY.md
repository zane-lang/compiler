# Bundled components

The compiler is GPL-3.0-only, and its runtime library, which the programs it
builds contain, is GPL-3.0-only with the Zane Compiler Runtime Library
Exception: the runtime does not make those programs GPL, so their authors
choose their terms, within what the licenses of the program's other code
allow. `LICENSE` contains both, with the exception's exact conditions. Its
source is
the commit in `toolchain.coda`, available from
https://github.com/zane-lang/compiler. The included `pixi.lock`, which pins
its conda-forge toolchain, and the OCaml bootstrap pins describe how it was
built. The license
notices of LLVM, OCaml, Coda and the OCaml libraries listed below,
Ryū, LGPL-2.1, and the GCC runtime exception are included here.

The archive also includes:

- LLVM 21, with its linker LLD and clang's C front end built into the
  compiler, and clang's builtin headers embedded in it (Apache-2.0 with LLVM
  exceptions): https://github.com/llvm/llvm-project/tree/llvmorg-21.1.8
- LLVM's OCaml bindings (Apache-2.0 with LLVM exceptions), built into the
  compiler from the copy of LLVM 21.1.8's `llvm/bindings/ocaml` at
  `vendor/llvm-ocaml`
- Ryū's digit search (Boost Software License 1.0), adapted in the runtime's
  `ryu.c`, which every program that writes a float as text contains. A
  compiled program needs no notice under that license:
  https://github.com/ulfjack/ryu
- Coda's parser and OCaml binding (MIT), built into the compiler from the
  submodule at `vendor/coda`: https://github.com/zane-lang/coda
- OCaml libraries built into the compiler:
  - sedlex (MIT), the lexer's runtime, and gen (BSD-2-Clause), which sedlex
    uses: https://github.com/ocaml-community/sedlex and
    https://github.com/c-cube/gen
  - MenhirLib and MenhirGLR, Menhir's runtime libraries, which the parser
    calls (LGPL-2.0 with Menhir's exception for linking into an executable):
    https://gitlab.inria.fr/fpottier/menhir
  - uucp and uuseg (ISC), the Unicode properties and grapheme segmentation
    a diagnostic reads to place its marker under the right character:
    https://erratique.ch/software/uucp and https://erratique.ch/software/uuseg
  - yojson (BSD-3-Clause), the language server's JSON:
    https://github.com/ocaml-community/yojson
- OCaml's native runtime (LGPL-2.1 with the OCaml linking exception):
  https://github.com/ocaml/ocaml
- The shared libraries the compiler loads that its system does not bring:
  on Linux the ELF loader and libraries in `lib/`, on macOS the dylibs in
  `lib/`, and on Windows the DLLs beside `bin/zanec.exe`. On Linux and
  Windows the accompanying `runtime-libraries.txt` identifies the files they
  were taken from, and the conda-forge packages that hold them are pinned by
  the included `pixi.lock`: https://conda-forge.org
  These include glibc (LGPL-2.1-or-later), GCC runtime libraries (GPL-3.0 with
  the GCC runtime library exception), and LLVM's library dependencies; on
  Windows, the Microsoft Visual C++ runtime, under its redistribution terms.
- Zig (the version and source recorded in the included `zig.json`) and its C toolchain libraries,
  with the start-up files, C library stubs and compiler runtimes it builds
  from them for each bundled target, which `share/runtime/link/files/`
  holds. Zig's `LICENSE` and the licenses in its `lib/` directory are
  retained with the distribution:
  https://ziglang.org/download/

- The files for WebAssembly builds in `share/wasm/`, with their licenses in its
  `licenses/`:
  - the C library in `lib/` and `include/`, which an app's component contains,
    compiled from Emscripten 4.0.9 (MIT or University of Illinois/NCSA):
    https://github.com/emscripten-core/emscripten. It holds musl (MIT),
    dlmalloc (public domain) and LLVM's compiler-rt (Apache-2.0 with LLVM
    exceptions).
  - Binaryen's `wasm-opt` (Apache-2.0, `share/licenses/Binaryen-LICENSE.txt`):
    https://github.com/WebAssembly/binaryen. It includes FP16 (MIT,
    `share/licenses/FP16-LICENSE.txt`), and on Linux mimalloc (MIT,
    `share/licenses/mimalloc-LICENSE.txt`).
  - `wasm-tools` (Apache-2.0 with LLVM exceptions):
    https://github.com/bytecodealliance/wasm-tools

The bundled libraries can be replaced where they are; on Linux the wrapper in
`bin/zanec` runs the compiler with the loader and libraries in `lib/`.
`ZANE_CC` selects a replacement C compiler wrapper, and `ZIG` selects a
replacement Zig executable.
