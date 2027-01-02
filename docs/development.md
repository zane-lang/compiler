# Developing the compiler

The full setup for building and testing the compiler on Linux, macOS and
Windows. The README has the short version.

One [pixi](https://pixi.sh) environment, from `pixi.toml` and `pixi.lock`,
holds the whole toolchain on Linux (x86-64), macOS (Apple Silicon and Intel)
and Windows (x86-64): OCaml, opam, LLVM and clang 21, LLD, zig, `just`,
Python, Node and the rest. `pixi.lock` pins the environment's packages. The
OCaml libraries come from opam, which `pixi run setup` installs at the
versions `dev/setup/bootstrap-toolchain` pins, and opam resolves what those
depend on.

The compiler reads Coda files with Coda's own binding, which `vendor/coda`
holds as a Git submodule. Clone with `--recurse-submodules`, or fetch it in
an existing clone:

```sh
git submodule update --init
```

## Install pixi

On Linux and macOS, install pixi with its
[installer or a package manager](https://pixi.sh/latest/installation/), for
example `brew install pixi`, or download the release archive for your
platform from [pixi's releases](https://github.com/prefix-dev/pixi/releases)
and check it against the `.sha256` file beside it before unpacking it into a
directory on `PATH`.

On Windows, install it with `winget install prefix-dev.pixi`, or from the
same releases page.

## Windows: the C++ tools

On Windows, OCaml is the MSVC build, and its C and linking steps use MSVC's
`cl` and `link`. Install [Visual Studio or the Build
Tools](https://visualstudio.microsoft.com/downloads/) with the **Desktop
development with C++** workload (the `Microsoft.VisualStudio.Component.VC.Tools.x86.x64`
component). Activation (`dev/setup/activate.bat`) finds the newest
installation with `vswhere`, which the installer provides, and loads its
`vcvars64.bat`, so nothing more is configured by hand; in a developer
prompt, where `cl` is already on `PATH`, it leaves the prompt as it is.
Everything else comes from the pixi environment. `git` is needed to clone
the repository and its submodule.

## Provision the environment

```sh
pixi run setup
```

This installs the environment and then builds the project's opam switch (the
OCaml packages `dev/setup/bootstrap-toolchain` pins: dune, menhir, sedlex,
yojson for the language server, and the rest) in `_opam/`. Run it once, and again when a pin or `pixi.lock`
changes. The first run builds several packages from source and takes a while.

## Build and test

Run a command in the environment with `pixi run`, or enter it once with
`pixi shell`:

```sh
pixi run just build
pixi run just test-compiler
```

```sh
pixi shell
just test-compiler
```

The environment adds `dev/bin` to `PATH`. On Linux and macOS it sets
`ZANE_CC` to `dev/bin/clang-lld`, which is clang with LLVM's `lld` as its
linker on Linux and plain clang on macOS. `zanec` asks it for the line its linker
would run, on macOS with `-fuse-ld=lld` so that the line is `lld`'s, and
links with the `lld` built into it. On Windows it sets `ZANE_CC` to
`dev/bin/zig-cc.cmd`, which links through `zig cc` for MinGW. `ZANE_CC` is
left alone if it is already set. Set `ZANE_VERBOSE` to have a build say why
it links through the C compiler instead.

`ZANE_CC`, `ZANE_VERBOSE` and the experimental switches of code generation
are `ZANE_*` environment variables. `lib/switches/switches.ml` declares every
one with its default and the experiment or design note it belongs to, and
`zanec --switches` lists them with their values in the current environment.
A new variable is declared there, since `switches.mli` exports no way to
declare one elsewhere, and `just check-central-modules` fails on a read of
a `ZANE_*` variable anywhere else. A test gives a switch a value with
`Switches.with_values [ Switches.set Switches.verbose (Some "1") ]`.

## WebAssembly

A build for WebAssembly needs a C library and two tools that the environment does not
bring. A release holds them in `share/wasm/`, so set `ZANE_WASM` to that
directory of an installed release:

```sh
export ZANE_WASM=~/.zane/toolchains/<version>/share/wasm
```

To lay the directory out from scratch on x86-64 Linux, compile the C library and
fetch the tools as the release's packaging does:

```sh
pixi run --manifest-path dev/wasm/pixi.toml dev/wasm/build-library wasm-library
mkdir -p /tmp/wasm-files
RUNNER_TEMP=/tmp/wasm-files GITHUB_ENV=/tmp/wasm-files/env .github/scripts/install-wasm wasm-library x86_64-linux
export ZANE_WASM=/tmp/wasm-files/wasm
```

`tests/release/fixtures/wasm/sums` is an app that uses every host interface the
runtime calls. Each package job builds it with the finished archive
(`dev/release/check-archive`), and the Linux job runs it in Wasmtime
(`tests/release/run-app`). After a change to `sums.wit`, generate its
`interface.c` again:

```sh
cd tests/release/fixtures/wasm
WASM_TOOLS="$ZANE_WASM/bin/wasm-tools" ../../../../dev/wasm/component-type sums.wit app sums > sums/interface.c
```

## What each OS runs

`just test` passes on all three. CI runs `just test-compiler` natively on
each (on macOS only on `main`, in the merge queue and on manual runs; on
Windows split into the parts of `just test-compiler-part`, one runner each),
and the rest of `just test` on Linux, since what those suites check does not
depend on the host. CI also runs the test programs built on Linux for
Windows and macOS on those systems.
The highlighting consumers (`just test-highlighting`) and `just test-perf`
run on Linux only, as does `just test-windows`, which runs the Windows
programs under Wine. How the platforms differ, and what each is held to, is
in [`design/platforms.md`](design/platforms.md).

For grammar regeneration and the highlighting suite, install the pinned
generator dependencies with `pixi run .github/scripts/setup-grammar-dependencies`,
as [`grammar/README.md`](../grammar/README.md) describes.

## Developer tools

Common tools are available directly inside `pixi shell`, or through `pixi run`.
On Linux and macOS, `zanec` there builds the compiler if needed and runs it,
with paths taken relative to the directory you run it in. Name every package
a program imports with its own `--package`. On Windows the environment has no
`zanec` command; run `_build/default/bin/zanec/zanec.exe` instead:

```sh
zanec path/to/source.zn      # print the CST for a file, `-` for standard input
zanec --tst --package DIR    # type-check a package and print its typed tree
zanec --check --root --package app=path/to/project/bin/app   # what `zane check` runs for a program
ambiguity profiles
ambiguity search
ambiguity search deep-function-body --timeout 1h --output deep-search.txt
ambiguity check UIDENT LIDENT LPAREN RPAREN LCURLY RCURLY EOF
ambiguity prove-visible
grammar-stat
grammar-sentence
```

The `justfile` holds project actions: rebuilding, watching, the test suites,
promoting golden files, the machine-checked grammar proof
(`just verify-grammar`), and automaton explanations (`just explain`, which
takes arguments).

## Code map

`just code-map` writes `reports/code-map/index.html`, one HTML page that maps
how the compiler's code fits together. The page opens on the libraries, drawn
with each library above the libraries it uses, so the stages read top to bottom
in their order. Selecting a library shows its modules and C files, selecting a
module lists its functions, types, exceptions and `external`s, and selecting
one of those shows everything it uses and everything that uses it. The search
box finds any of them by name, and `/` moves the cursor into it. The page needs
nothing but itself, so it opens from disk or from a downloaded artifact.

The map's references are exact, not matched by name. `tools/code_map/` reads
the `.cmt` file that dune writes for every OCaml module (`dune build @check`
brings them all up to date, which the recipe runs first), where the OCaml
compiler records the definition each name refers to. It reads the C runtime
from the LLVM IR that clang produces for each `runtime/*.c` file, and each C or
C++ stub file from the symbols in the object that dune built for it. The map
draws seven kinds of reference:

| Reference | From | To |
|---|---|---|
| uses | an OCaml function, value or type | a value it names |
| names type | an OCaml item | a type its type expressions name |
| builds or matches | an OCaml item | the type whose constructor or record field it uses |
| binds C symbol | an OCaml `external` | the stub function that defines its symbol |
| emits a call to | an OCaml item | the runtime function whose name it holds as a string, which is how codegen calls into the runtime |
| calls | a C function | a C function it calls or takes the address of |
| uses struct | a C function | a struct its code uses |

A reference made inside a local function counts for the top-level item that
contains it. Vendored libraries (`lib/llvm`, `lib/coda`) show as one node
each, and generated modules (the menhir parser, the embedded runtime source)
as one node with no items. The standard library and opam packages are left
out. `just code-map --include-tests` adds `tests/`, without the test
fixtures under its `fixtures/` directories; `--repo-url` and `--rev`
link every node to its line on GitHub at that commit.

The same reading finds every `match` over the tree types that
[CONTRIBUTING.md](../CONTRIBUTING.md#list-the-constructors-in-a-match-over-a-tree-type)
names. `code_map --matches` writes the list of those items, which is
[`match-sites.md`](match-sites.md); `--check-defaults` also prints each
default arm that has no `Default:` comment and exits with status 1. `--match-types`
replaces the six tree types with others, which the tool's tests use.
`just match-sites` rewrites the file, and `just check-match-sites` compares it
with the code and runs the comment check.

The tool runs on Linux only, the system CI writes the map on; on macOS and
Windows it stops with a message, and its tests are skipped.

On each push to `main`, the `Code map` workflow (`.github/workflows/code-map.yml`)
runs the recipe, keeps the page as the run's `code-map` artifact, and
publishes it at <https://zane-lang.github.io/compiler/>, with links to the
pushed commit. The workflow's `publish` job deploys the page to GitHub Pages
directly, so the repository's Pages source is "GitHub Actions" (Settings,
Pages). `tests/code_map/` holds the tool's output on small
fixtures, and `just test-compiler` runs it, so a change that breaks the tool
fails in its pull request.
