# The C interface: building, calling and folding C

> **Status: built**, in the order of §8: compiling a
> package's C (ffi-F1, ffi-F2, ffi-F3, ffi-F5) and reading its interface headers (ffi-F6), in
> `lib/foreign/` and `lib/c_interface/`; foreign verbs, handles and
> foreign capabilities in the grammar and semantics (ffi-F7); and calls of
> foreign verbs whose types are scalars, `Bool`, `Unit`, strings, arrays,
> lists, C-compatible value types and handles, through the glue (ffi-F8), with
> each package's C renamed (ffi-F9), linked into an optimized build (ffi-F13, the
> program's own packages) and compiled apart in an unoptimized or tiered
> one (ffi-F14); handles, foreign capabilities and their start-up functions
> at run time (ffi-F12); function
> values as C functions, with a foreign method's subject as their context (ffi-F11); lists of
> C-compatible structs and structs that hold lists, converted for C by a
> plan (ffi-F10); and `package.coda`'s `archive` and `system`
> rows, an `archive` row naming a file or a URL, with an archive's members and each source holding assembly
> renamed as objects (ffi-F4, ffi-F9), both reaching a program built against a
> release (ffi-F15); release archives' hashes of their C modules, with
> a dependency's C retained for an optimized build to inline where the
> hashes match (ffi-F13, ffi-F15); and C folded at compile time, in `lib/optimize/`
> (ffi-F16–ffi-F19); exported lambdas and dynamic libraries (ffi-F20, ffi-F21), with the
> objects C holds (ffi-F22), and calls on one outside state taking turns (ffi-F23); the
> fixtures of §7 and the entries of
> [`optimizations.md`](../optimizations.md) for ffi-F13 and ffi-F16 are in place
> too, so every step of §8 is built. This page describes how the compiler implements the spec's C
> interface
> ([`ffi.md`](https://github.com/zane-lang/spec/blob/8ee0f38/spec/ffi.md)):
> compiling a package's C code, checking foreign verbs against it, calling
> it, and evaluating it at compile time. Each decision is numbered
> (**ffi-F1**…), and §8 lists the order they are built in.

The two documents divide the C interface between them. The spec states
everything a Zane program or a package's C code can rely on: what is
accepted, a call's behaviour, which errors a build reports, and when a call is
evaluated at compile time. This page holds only how the compiler meets
that: mechanisms a user cannot observe, such as the clang it links, the
glue it generates, how it renames symbols and caches modules, and how it
evaluates C. A rule a user can observe belongs in the spec and is cited
here, never restated; a mechanism belongs here and nowhere in the spec.

Each mechanism below cites the spec section whose rule it implements, and
the rule itself is read there. Three of those sections shape the whole
design together: compiling C for the build's target (`ffi.md` §2.2),
checking foreign verbs as that target sees their declarations (§3.7), and
folding calls into C (§5.4), which means running C inside the compiler with
the target's meaning, not the host's. A fourth constraint is the compiler's
own: it implements no target's C calling convention by hand.

Every decision below follows from one choice: the compiler holds the C code
as LLVM IR, made by a clang of its own LLVM, in the same `LLVMContext` as the
Zane code it builds. Codegen links that IR into the package's module,
LLVM's pipeline optimizes the two languages together, and stage 5 reads the
same IR to evaluate it.

---

## 1. Compiling C

**ffi-F1. The C front end is a clang linked into `zanec`, of the compiler's own
LLVM.** The compiler already links LLD into itself
([`lowering.md`](lowering.md) §7, `lib/codegen/lld_stubs.cpp`) so that a
build never starts a second LLVM. It links clang's front end the same way,
in `lib/foreign/clang_stubs.cpp`, and runs a compilation in process: the
linked clang's own driver (`clang::driver::Driver`) turns a command line
for the target into a `clang::CompilerInvocation`, an `EmitLLVMOnlyAction`
runs it, and the `llvm::Module` it makes is written as bitcode, the form
the cache keeps it in (ffi-F3), which codegen reads into its own context.
Every front-end option is therefore one the linked clang made itself, so
all of them are ones it accepts. The clang is the environment's, of the same
LLVM 21 release (`pixi.toml`), so it links the same LLVM libraries.

The clang has to be the compiler's own because LLVM IR crosses no LLVM
release. The released toolchain's `zig cc` is built on its own LLVM, which
need not be the compiler's (21, `lowering.md` low-L2), and its bitcode might
not load. So
the C compiler is asked only for the facts it has that the linked clang
lacks: where the target's C library headers are. The first build for a C
compiler and a target runs it once on an empty source with `-E -v` for the
build's target, so a cross build probes the target's headers, not the
host's. A clang or `zig cc`, which `--version` names, is given `--target=`.
A GCC builds for the one target it was configured for and takes no such
option, so it is run as it is and its `-dumpmachine` must name the build's
target, the host's when none is named, since the C is compiled for that
target either way. The two triples are normalized as LLVM normalizes one and
compared by architecture, operating system and environment, leaving out
the vendor, which normalizing keeps (`pc` stays, a missing one becomes
`unknown`) and which names no ABI on these targets, so `x86_64-linux-gnu`
and `x86_64-pc-linux-gnu` match; one that names another is an error that recommends setting `ZANE_CC` to a GCC
for that target. The probe reads
the list after `#include <...> search starts here:`, which GCC, clang and
`zig cc` all print in that form; the list is kept in the cache, keyed by
the C compiler's command, the file it runs (a bare `gcc` names whichever
one `PATH` finds first), its `--version` output, the target, and the values
of the environment variables that change a C compiler's search
(`CPATH`, `C_INCLUDE_PATH` and `SDKROOT`), so changing any of them probes
again. Every
compilation passes it to the linked driver as `-nostdlibinc` followed by
one `-isystem` per directory, in order. An entry the list marks
`(framework directory)`, as clang prints the SDK's framework paths on
macOS, is passed as `-iframework` instead, so `<Foundation/Foundation.h>`
is found as the C compiler would find it. The C compiler's own builtin
headers are dropped from the list: the directory it names for
`-print-file-name=include`, which GCC and clang answer, and, for GCC, the
`include-fixed` beside it. `zig cc` answers that with a bare `include`, so
a directory holding clang's own `__stddef_max_align_t.h`, which no C library
ships, is taken for a builtin one too. Those hold its intrinsics and
`<stddef.h>`, written for its own builtins, so the linked clang reads its
own instead: they are embedded in the compiler, written once into the
cache directory, and named with `-resource-dir`, which `-nostdlibinc`
leaves searched. Nothing else the C compiler would do is replayed, so a GCC's `cc1` options or a newer clang's never reach the
linked clang. `ZANE_CC` keeps its meaning: it names the C compiler that is
asked for the headers.

MSVC's `cl.exe`, and `clang-cl` in its mode, take no `-E -v` and print no
such list: they search the directories of the `INCLUDE` environment
variable, which a Visual Studio developer shell sets. A `ZANE_CC` whose
`--version` or `/?` names either is therefore not run for the list. Its
directories are read from `INCLUDE` in each build, never cached, split on
`;`, and passed the same
way, and a build that finds `INCLUDE` unset fails with an error that recommends
running from a developer shell. The default `ZANE_CC`, `zig cc`, needs neither,
since it carries its own headers for every target.

**ffi-F2. Every C source is compiled with fixed flags first, then the package's
settings.** The fixed flags are `-std=c17`, `-ffp-contract=off`,
`-fno-fast-math`, `-fno-finite-math-only`, `-fno-associative-math` and
`-fno-rounding-math` (`ffi.md` §2.2), the target triple (the host's when the
build names none), for a macOS triple that names no version
`-mmacosx-version-min=11.0` (`Compile.oldest_macos`: clang takes such a
triple for macOS 10.4, which has no thread-local variables), the processor the program's own code is emitted for
(`-march` on x86-64, `-mcpu` elsewhere: the baseline `x86-64`, `generic` on
AArch64 or `generic-rv64` on 64-bit RISC-V, never the `penryn` or `apple-m1`
clang defaults to on macOS; none on a target whose clang default is its
baseline already),
`-isystem` for the directory holding `zane_ffi.h`, and
`-O2 -Xclang -disable-llvm-passes`, so the
module comes out of the front end unoptimized but optimizable: `-O0` would
mark every function `noinline`, which no later pipeline undoes, and ffi-F13's
inlining across the two languages would never happen. `-Wall` follows them;
its warnings stop no build (ffi-F3 lists the warnings shown). A function the front
end stamps with the compile's own processor, its `target-cpu`,
`target-features` and `tune-cpu`, loses them, as the runtime's bodies do,
and is compiled for the program's target: LLVM inlines a body only into a
caller whose processor has every feature the body's has, and the program's
functions name none, so the target machine's stand for theirs. On AArch64
that machine adds the base architecture, `+v8a`, to its processor: clang
names it on every function it compiles for the architecture and LLVM's
`generic` processor lacks it, so without it every C body would be kept out
of the program. Since the compile is for the program's processor, a body that loses
the stamp is emitted for the processor it was compiled for; one whose
features that processor lacks keeps them, and so does a function given a
processor of its own by `__attribute__((target))`. The package's
`include` and `define` rows come after, in the order its `package.coda` writes them
(`ffi.md` §2.3). A setting that names one of the fixed flags is an error
naming the row: a `define` of a macro those flags set, `__FAST_MATH__`,
`__FINITE_MATH_ONLY__`, `__ROUNDING_MATH__`, `__NO_MATH_ERRNO__`,
`__STDC__`, `__STDC_VERSION__` or `__STDC_HOSTED__`.

`zane_ffi.h` is embedded in the compiler like the runtime's headers
([`lowering.md`](lowering.md) §7) and written once into the cache directory.

An editor's C language server compiles a package's sources with none of
these flags, so `zane_ffi.h` and the `include` and `define` rows are
missing to it. `zanec --compile-commands OUT` writes the compilation
database it reads, `compile_commands.json`: for each C source of each
package without a stamp, the package's directory, the source's path, and
the flags above with the package's rows and `-Wall`, its directories
spelled as they are, with neither ffi-F3's maps nor the two flags that only
shape the module, `-O2 -Xclang -disable-llvm-passes`. It reads the
`package.coda` files and checks nothing else, and the headers it names are the
cache's, which it writes as a build does. `zane check` writes one at the
project's root.

**ffi-F3. One package's C is one module, cached by what it was made from.** Each
C source compiles to a module of its own, and the package's modules, with its
glue (ffi-F8), are linked into one with LLVM's linker. A source's module is kept
in the cache directory as bitcode of the compiler's own LLVM, under a hash of
the source's preprocessed text, with its line markers, the front-end
command, and the linked clang's full version, since that clang makes the
module from them. The preprocessed text is what the
compilation reads, and its line markers name the file each line came from,
so the key changes with any header's contents, with which file an include
resolves to, and with what `__FILE__` expands to. A later build whose source
preprocesses to the same text loads the bitcode instead. With no cache directory, every build compiles every source.

A build whose C files are all as an earlier build found them does not preprocess
them either. The cache keeps what a build read of a package's C, of each source
and of the glue (ffi-F8), each with the state of every file it was read from:
its size, its modification and change times, and its inode. Windows gives a file's
creation time instead of a change time, so there an edit that keeps the size and
the modification time goes unnoticed. It also keeps that
there was no file at each path where a header would be found instead of one
that was read, in a directory searched earlier or beside the file that includes
it, or where a file would answer a `__has_include` or `__has_embed`
(`Compile.watched`). The tests in a system or framework header are not among
these, so a build does not notice an optional header added to the system. A later
build takes the kept result only while each path is
in that state. A header reached through a symbolic link is on record by both
paths, so pointing the link elsewhere is noticed. Nothing is kept of a package
whose own C tests for a file it names by a macro or holds `__DATE__`, `__TIME__`
or `__TIMESTAMP__`, of a file modified while the build ran, or of a build that
failed (`tests/tiers/kept_test.py`).

Two directories differ between machines without changing the code: the
package's own, wherever its checkout lies, and the cache directory, which
holds `zane_ffi.h` and the builtin headers (ffi-F1, ffi-F2). Each is mapped to a
fixed name, `/zane/pkg` and `/zane/cache`: `-ffile-prefix-map` makes
`__FILE__` and debug information spell them so, and the hash applies the
same mapping to the line markers and the front-end command. So the hash is the same for the same code wherever it
is built, which ffi-F13's comparison of a publisher's hash with a consumer's
relies on, and a path elsewhere, such as a system header's, still changes
it. A fixed name is also a directory the front end can read: a clang VFS
overlay remaps each to the directory it stands for, so a source that
includes itself through `__FILE__` finds itself
(`tests/ffi/fixtures/selfInclude`). On a Windows host a path needs a
drive to be absolute, so the front end takes `/zane/pkg/api.c` for a
relative name and looks for it under the directories it searches: there
the overlay puts each fixed name again under `C:\zane-fixed`, a directory
that exists only in the overlay, searched last with `-idirafter`, and
`-ffile-prefix-map` spells that directory as nothing, so `__FILE__` is
the fixed name on every host. The hash leaves out those two flags and
spells a line marker's file under that directory as the fixed name, so a
Windows host's hash is any host's. `-fno-file-reproducible` keeps the
host's `/` in `__FILE__` for every target: for a Windows target clang
would spell it `\zane\pkg\…`, a name a Unix host reads as one file
in no directory, which no overlay root can name. The glue's directory, a build's own,
is spelled `/zane/glue` the same way (ffi-F8). The overlay is a file of its
own, named by a hash of its text, in the cache's `foreign/` directory
beside the headers, or in the build's work directory for the glue, and the
hash leaves it out of the front-end command, since the maps it follows
from are in it already.

The front end's warnings are kept apart from its errors. A module's are
written to the cache beside it, before it, as text: a line each, file,
line, column and message apart by tabs, each escaped. So a module taken
from the cache warns again, as the compile that made it did. The driver
shows, after a check or a build that goes on, the warnings of files
directly in a package's own directory, for the packages that carry no
stamp: a vendored tree's, below it, and a dependency's are their authors'
(`tests/ffi/fixtures/warnings`).

**ffi-F4. Archives and system libraries go to the link.** An `archive` row's
static library is read member by member with LLVM's archive reader
(`lib/foreign/object_stubs.cpp`) when the package's C is compiled, so a
check reports what a build would: a member for another architecture than
the build's target is refused there, naming the member, rather than at
the link. Each member is renamed, unless the build offers a host the package's C
names (ffi-F9), and
written back as a static library by LLVM's archive writer
(`lib/codegen/archive_stubs.cpp`), in the archive format the target's linker reads:
GNU's for ELF, Darwin's for Apple's targets and COFF's for Windows, with
a symbol table. The renamed libraries are passed to the link after every
object, the program's and its dependencies', so each member an object
uses is taken. A stamped dependency's archives reach the link of a
program built against its release this way too: they are read from its
source checkout and renamed with its stamped prefix (ffi-F15), so the members
match the C names its rewritten object defines and uses. A `system` row becomes a `-l` on the link command, in the
order the rows are written, after the program's objects and archives and
before the runtime and its libraries. For an Apple target the row becomes
`-framework X` instead when the target's system libraries include a
framework of that name (`ffi.md` §2.4). `zanec` reads which frameworks those
are from the directories that the C compiler marks `(framework directory)` in
its search list for the target (ffi-F1), so a package that names a `system`
library runs the C compiler for an Apple target even when it holds no C. The
name must match in its own case, since macOS holds an `LDAP` framework beside
a plain `ldap`. `zig cc` marks no directory of its own, so a program that
links a framework needs a `ZANE_CC` that finds the target's SDK, such as
Apple's `clang`. A system library the target's C compiler cannot find is
an error naming the package and the row: the linker's own words for it,
`unable to find library -lX` from LLD, `library not found for -lX` from
`ld64` and `cannot find -lX` from GNU `ld`, or `framework not found X`,
are read from what the link
writes, and the error names the row of the `package.coda` that names the
library in their place. A C function a foreign verb names that nothing
linked defines, declared by an interface header and given by no source,
archive or system library, is read from the link's words the same way:
`undefined reference to` from GNU `ld`, `undefined symbol:` from LLD and
`referenced from:` from `ld64`, each with the function referencing it, which
for a foreign verb's thunk is the verb's symbol and `.ffi`. The error names
the verb and the C function in their place
(`tests/ffi/fixtures/reject/undefinedC`).

An `archive` row whose value is a URL (`ffi.md` §2.4) names a file that `zane`
downloads, and `zanec` opens no connection. The two divide the work over two
flags. `--url-archives OUT` writes the archives that the build's packages
have downloaded for its target, a line `SHA256 URL PACKAGE` for each: the
hash in lower case, the URL without its fragment, and the package by its
path after its stamp, or by its directory's name when its `--package` flag
gives no path. It reads each package's `package.coda` and no other file, so `zane`
can run it before the archives are there; `zane` gives it only the packages
that the build reaches ([`separate-compilation.md`](separate-compilation.md)
sep-C13). It leaves out a line that repeats
an earlier one, and writes an empty file when no row names a URL. `--archives DIR`
gives every other run the directory in which `zane` keeps each archive under
its hash, and the archive is then read as one in the package is. `zanec`
computes the file's SHA-256 on each read, with LLVM's `SHA256`, and refuses a
file whose hash is not the row's, naming the row, the URL and the file
(`tests/ffi/fixtures/reject/archiveHash`), so a file damaged after its
download reaches no link. A run that compiles the package's C without the
flag, or without the file, is an error at the row; `--compile-commands`
reads no archive and needs neither. A value holding `://` that is not such a
URL is an error in every run that reads the `package.coda`, whatever the row's
target (`Foreign.Settings.download`).

**ffi-F5. `zanec` reads a package's `package.coda` itself.** The settings live in the
package's directory (`packages.md` §2.8), in tables named `package`, `link` and
`c`, beside the `.c` and `.h` files the
compiler already reads from each `--package` directory, so they need no flags
and nothing from the `zane` CLI. The compiler parses the file, keeps the rows
whose `target` pattern matches the build's target, expands `source` patterns
to the `.c` files they match (a `.h` or any other file a pattern matches is
not a C source and is skipped; a `*` matches within one directory name, as
`vendor/*.c` and `vendor/*/*.c` do), and checks that every path stays inside the
package's directory (`ffi.md` §2.3), which is the `--package` directory the
compiler was given. An `archive` row's URL names no such path (ffi-F4). A
path that leaves it, or a `source` pattern that matches nothing, is an error
naming the file, the table and the row. A directory that holds a `c.coda`, the
file's earlier name, is an error too, since a build that passed over the file
would leave its settings out.

`zane` needs two parts of the file before a build starts: the
targets the package runs on (`packages.md` §2.7) and the extension of a dynamic
library (`packages.md` §2.8). `zane` cannot read them itself, because both depend on
the packages a build reaches. `--targets OUT` therefore takes the `--package`,
`--import` and `--root` or `--no-root` flags of a build, and `--target` when the
user gave one, and writes a line for each build to `OUT`:

    TARGET EXTENSION PACKAGE...

- With `--root`, the one line is for the build of the first package. With
  `--no-root`, each package has a line, as the start of a build of its own.
- `TARGET` is the target the build is for, as `--target` takes it, or `host`.
  In a `--no-root` line, `-` marks a package that does not run on the target.
- `EXTENSION` is the dynamic library's, with its dot. In a `--no-root` line it
  is `-`.
- `PACKAGE...` names the first package and every package that it reaches.

`--targets` runs no C compiler (`lib/driver/targets.ml`). It fails when no
target suits a root, and when two packages give different extensions. Every other
run that reads a package's C checks the targets again, so a build for a target
that a package does not run on is refused whoever starts it. The
target of a WebAssembly app is named `wasm32`, which a command, a `targets` list
and the patterns of a `package.coda` all use; `zanec` refuses any other name that
starts with `wasm`.

---

## 2. Checking foreign verbs

**ffi-F6. Interface declarations are read from clang's AST, not parsed by the
compiler.** Each package's interface headers are compiled once more, with the
package's flags, each as a translation unit of its own that includes only
it, since two headers that are each valid need not be valid together (each
may define its own `static inline` helper, say), and `clang_stubs.cpp` walks
the ASTs. What it hands back is a table, by name, of
every function, variable, `struct` and `typedef` whose expansion location
is in an interface header (so a declaration a macro from an included header
writes, invoked in an interface header, is the interface header's): each variable's canonical type, whether it has
external linkage, whether it is thread-local, and whether it is `const`; each function's canonical parameter and result types,
`const` qualification of pointees, whether it is variadic, and whether it
has a prototype at all; each `struct`'s fields with their canonical types,
offsets, and bit widths where a field is a bit-field, and the record's size
and alignment from clang's `ASTRecordLayout`. A declaration that only an
included header makes is not in the table, which is how `ffi.md` §2.1's
"seen by the C compiler and by nothing else" holds, with one exception: each
struct an included header declares, by its tag or by a typedef naming it,
is listed apart as **reached**, by name and identity alone, since a handle's
`cType` may name it (`ffi.md` §4.1), as SQLite's `sqlite3` is named from
the library's own header. Nothing else reads the reached list.

The table travels from C++ as text, words with names written as their
length and bytes (`lib/foreign/interface.ml` reads it), so the stubs build
no OCaml values beyond a string. An integer type also carries the first of
`<stdint.h>`'s and `<stddef.h>`'s typedefs its sugar passes (`int64_t`,
`size_t`, …), since §3.3 names those as well as the builtin types, and on a
64-bit Linux target `int64_t` is canonically a `long`.

Stage 3 checks each foreign verb against that table by the rules of
`ffi.md` §3.3 and §3.7. A C type is matched by its canonical form, so a
`typedef` such as zlib's `uLong` is checked as the `unsigned long` it names,
unless it was written through one of those standard typedefs, which is
matched by that name.
An integer type's size is checked against its width in clang's target
information, which counts value bits, so a type with padding bits, whose
width is less than its size, matches no primitive, full-width or narrow
(`ffi.md` §3.3).
A type §3.3 refuses is reported with its type on the target and a pointer
to the converting C function §3.3 requires. A C-compatible value type is compared field by field against the
`struct`'s offsets and sizes, its fields laid out in declaration order as C
lays a `struct` out ([`platforms.md`](platforms.md), "64-bit targets only"),
which is the layout it crosses in (ffi-F10), and the two must
have the same size and alignment: a `struct` aligned more strictly than its
fields, as `_Alignas` makes one, is passed differently by C and would sit
in an under-aligned slot. Two forms are
refused outright, whatever their sizes. A function declared without a
prototype, such as `int f();`, gives no parameter types to check, so a
foreign verb naming one is an error; the header has to write `int f(void);`
or the parameters. A `struct` with a bit-field can match a Zane field's
offset and size while holding fewer bits, so no `struct` with one
corresponds to a C-compatible value type (`ffi.md` §3.3's full-width fields
exclude it). A `zane_bytes` or `zane_span` is the type `<zane_ffi.h>`
declares (§3.4) only when its layout is: a `const` pointer to `uint8_t`, or
to `void`, at offset 0 and a `size_t` after it, and nothing else. The
toolchain puts `<zane_ffi.h>`'s directory on the include path but includes
nothing itself, so a header may declare a struct of the tag of its own,
and one laid out otherwise is refused. The check runs in
every build, so `zane check` reports what a build would.

**ffi-F7. The TST knows foreign verbs, handles and foreign capabilities.** The
grammar adds two keywords, `foreign` and `handle`. A foreign verb is a
function or method whose SST declaration carries its C symbol in a
`foreign` field, with an empty body over the `foreign` clause, so every
pass that handles a function or a method handles it, and pass 5 checks no
body. Its TST body is `Foreign { symbol; package; access; c_function }`:
the C function's type is its entry in the table (ffi-F6), and its capability
facts (`effects.md` §5.2) are not derived from a body but given by its
signature, as `ffi.md` §5.2's table states, in `access` (`Pure`, `Reads`
or `Writes`), which later stages read as they read a verb's derived ones.
A method on a context (ffi-F11) reaches the foreign capabilities and
outside handles that the context's type holds in its own fields, read
through any distinct type, also one of an `&`; what a field's type holds in turn does not
count (`Tst.Types.holds_outside`). Pass 4 tests this on the verb's declaration.
When a verb is generic over its context, a type argument may be the handle
or the capability, so lowering repeats the test for each instance
(`Lower_foreign.at_instance`). Each
instance has a thunk of its own symbol, so a call of an instance whose
context holds neither still folds.

A foreign handle is a type declaration whose definition is
`Handle { c_type; set; free; extern }`, a reference type with no fields: it is
settled or roaming, moved and referenced, and destroyed, exactly like a
`#struct`. A `#handle` names its `free` (`ffi.md` §4.1). Its `handle_kind`
is `Capability` when it is declared with `#extern`, whose `extern` carries
the C global and the start-up function (`Handle.extern`). Otherwise it
waits until every package's signatures are known, then is read from the
foreign verbs that return the type, by `ffi.md` §4.2. A method on a context
settles no `handle_kind`, since what the context reaches follows from the
`handle_kind` of each field's type. Such a method may return a data handle when the context's type holds
no capability and no outside handle in a field, and returns no handle
otherwise (`ffi.md` §5.2). Pass 5 repeats that test for each instance of a
generic foreign verb (`Foreign_decls.check_instance_maker`). Each check of §4.4
and §5.3 is then a test of the `handle_kind` against the verb's signature, so none
of them needs to look past the declaration. All of this is
`lib/tst/passes/foreign_decls.ml`, the last step of pass 4, which reads
each package's table through `Env.interface`, which only a pass whose read
set holds `` `Interfaces`` may call (`semantics.md` §3), and writes the
`handle_kind`s and the foreign verbs into pass 4's tables. The one rule that needs a place's
state, that a settled handle without a setter is never overwritten
(`ffi.md` §4.3), is in `references.ml` beside the other store rules.

A foreign capability's one instance is its C global (`ffi.md` §5.1), and
only an entry point receives it, as a capability parameter or inside a
wrapper (`effects.md` §6.1, `Entry_points`). `Foreign_decls.check_extern`
reads the global from the declaring package's table: its linkage,
thread-local storage, `const` qualification and C type, since a `const`
global is another C type than the capability's, whose `mut` methods C
receives a writable pointer for. Whether the package's C code defines it is
read from its compiled sources: ffi-F3's modules list the variables they
define with external linkage, which the table carries as `defined`. The
start-up function must be declared in an interface header as a function
taking one non-`const` pointer to the C type and returning `void`. Unlike
the global, its definition is not checked at the declaration: it links as
a foreign verb's C function does, so it may come from the package's C, an
archive or a `system` library, and a missing one is a link error. The
global differs because §5.1 makes it the package's own object, which the
one-object rule and the package's C renaming (ffi-F9) rely on.
`check_globals` refuses two capability types whose globals are one
variable. The table pairs each defined name with the variable it is: itself,
or the target of an alias a source makes, with `ZANE_ALIAS` or C's `alias`
attribute; an internal target is qualified by its source's path, since
another source's internal variable of that name is another object. An
assembled object's or an archive's symbols pair with themselves, since an
object file keeps no record of which symbols alias which
(`docs/spec-divergences.md` §24); a source holding file-scope assembly is
one of these. A weak definition gives way to a strong one of its name in
another source, as linking the package's modules makes it
(`Foreign.defined_objects`). Pass 5
types the instance an entry point's body receives as a TST
`Foreign_global { symbol; package }`, naming the package that declares the
capability's type.

An outside handle belongs to the capability whose method makes it
(`handle_owners`). A `!` call on a local or a temporary that reaches one,
through what it owns or through an `&`, writes that capability
(`Places.written_handles`), so `Places.check_handles` allows it only where
the capability may be written: in an entry point's body holding it, or in
a `mut` method whose `this` reaches it, being the capability or holding
an `&` to it through fields and the references they hold
(`Places.reaches_capability`, `effects.md` §3). A write to an instance
itself, through an assignment or a `!` call, is checked by the same rule
(`Places.writes_capability`), which `Places.check_writable` asks for the
instance's own capability type. Both walks follow references only to ask
what a call writes; ownership is unchanged.

---

## 3. Calling C

**ffi-F8. Generated C does every call, so the compiler implements no C ABI.**
How a `struct` is passed by value differs between SysV x86-64, Windows x64
and AArch64, and LLVM leaves that classification to the front end. Rather
than reimplement clang's for each target, the compiler writes, for each
package, the glue: one C file per interface header, which includes that
header and is compiled with the package's settings, so clang does the
classification it already implements. The header comes first, so a feature-test
macro it defines, such as `_GNU_SOURCE`, selects what the system headers
declare as it does in a source including it first; `<stdint.h>` follows,
for the fixed-width types the thunks read slots as. After the includes, the file `#undef`s the
name of every C function its entries call, so a macro the header defines
with that name, such as `#define f(x) ((x) + 1)` after `int f(int);`,
never stands in for the function the foreign verb names. Each entry goes in the file of the header
that declares its C function. The glue holds:

- one **thunk** per foreign verb, with a pointer ABI codegen can call
  trivially:

  ```c
  void thunk(void *const *__zane_args, void *__zane_result) {
      *(int64_t *)__zane_result = zane_crc32(*(const int64_t *)__zane_args[0], *(const zane_bytes *)__zane_args[1]);
  }
  ```

  Every identifier the glue declares begins `__zane_`, a name C reserves
  to the implementation, so none hides a function the header declares,
  as a parameter `result` would hide a C function `result`. Each
  `__zane_args[i]` points to an argument already laid out as C lays out its
  type. The thunk does the conversions of `ffi.md` §3.3 as C casts: an
  `@primitives$I32` passed to a `uint8_t` keeps its low bits, a returned
  `int16_t` widens by its sign. The byte primitive
  `@primitives$U8` crosses as a `uint8_t`, whatever 8-bit type C
  declares, so a returned `signed char` of `-1` is `255`. A string passed to a `const char *`
  (`ffi.md` §3.4) is copied with a NUL after it, into a 256-byte buffer in
  the thunk's frame when it is shorter, else into `malloc`'s memory, freed
  after the call. A string's block is exactly as long as its bytes, so the
  NUL has no room in place; the copy is the thunk's, so a verb whose C
  takes a `zane_bytes` pays nothing for it, and the stage-5 evaluator
  runs it as it runs any C (`tests/ffi/fixtures/cStrings`).
- one **free thunk** per foreign handle type with a free function, and one
  **set thunk** per type with a setter: thunks of the same pointer ABI,
  whose arguments are the objects' pointers, which call the free function
  with the single pointer and the setter with the two. A library's object defines
  them for each of its handle types, since another object's ends and
  overwrites call them.
- for function values, the entries of ffi-F11.

A thunk's name is the foreign verb's symbol ([`symbols.md`](symbols.md))
with `.ffi` after it, a free or set thunk's is the handle type's symbol with
`.free` or `.setter`, and ffi-F11's entries are named the same way from the lambda's
symbol, or by the object's package when other objects lift the lambda too,
given in C with an `__asm__` label, since a verb's
symbol is not a C identifier. Clang names a labelled function in IR `\01`
followed by the label, which LLVM emits as written, with no global prefix,
so the label is the symbol after the target's global prefix (`_` on macOS,
read from the target's data layout), and lowering declares each glue entry
under that same IR name, `@"\01_pkg.ffi"` on macOS, so a call and the
glue's definition are one function once the modules are linked. An optimized build links the glue into the
package's module (ffi-F13), where LLVM inlines each thunk into its caller, so an
optimized call into C is a direct call with the target's own convention.

**ffi-F9. A package's C globals are renamed before its module is linked.** Once a
package's C modules and glue are linked into one, every global value it
defines with external linkage, except the glue's thunks, is renamed
to the package's
symbol with `%c$` and its C name after it: `!zlib$%c$deflate` in a
library, `viewer$%c$deflate` in a program. Renaming a global in its module
renames its uses with it. The global values are the functions and
variables, and also the aliases and indirect functions that
`__attribute__((alias))`, `ZANE_ALIAS` and `__attribute__((ifunc))`
define, which LLVM keeps as global values of their own: an alias exported
under its C name would meet the same alias from another version of the
package.

`<zane_ffi.h>`'s `ZANE_ALIAS("target")` after a declaration is an alias
on every target, Mach-O's among them, whose C has no `alias` attribute. It
marks the declaration with an annotation, and the compile that turns a
source into its module (`lib/foreign/clang_stubs.cpp`) makes each marked
name an LLVM alias of its target once clang has emitted the module,
giving it the declaration's uses and its linkage: a `static` declaration's
alias is internal, as the `alias` attribute makes it. The front end rejects a mark, where it is
written, unless it is on a declaration of a function or variable that the
source does not define, and the source defines its target, likewise a
function or a variable, with external linkage, neither has an `__asm__` label, which
would name a symbol other than the C name the alias is made under, and the
declaration is not weak: Mach-O has no weak alias, and LLVM writes one
there as a weak reference, which defines nothing. A
thread-local variable's alias is thread-local.

An `available_externally` definition, such as the inline copy of `atoi`
glibc's `<stdlib.h>` can give, is not one the package defines: it stands
for the C library's symbol, keeps its name, and is never a definition that
leaves the glue's copy a declaration.
An alias's target and an indirect function's resolver are renamed by the
same rule when they are external, and keep their names when internal, as
any internal global does. The fetch-time rewrite then stamps the
placeholder like any other (`separate-compilation.md` sep-C9). A name holding
`%c$` cannot be a Zane symbol, since no package name starts with `%`.
The glue's entries (ffi-F8, ffi-F11) keep their names, which lowering's calls
already use: they are derived from Zane symbols, so they carry the
package's placeholder and cannot meet another package's. They are found
by their labels, not as whatever the glue defines: a function an interface
header defines is compiled into the glue too, and is renamed as the
sources' functions are. A source that includes that header compiles the
same definition, so each glue module is linked after the sources with
every definition the modules before it already hold, a function's, a
variable's, an alias's or an indirect function's, made a declaration
(`zane_drop_defined`), and the package keeps one copy. Every object a
build emits, its C's included, places an ELF target's constructors and
destructors in `.init_array` and `.fini_array`, as clang does, since the
C library runs no `.ctors` (`zane_use_init_array`). A constructor or
destructor with external linkage is one of those definitions, and the
glue's list leaves it out when a module before the glue lists it itself,
so it runs once. A constructor or
destructor that header defines `static` is local to each copy, so the glue's is
left out of its list when a source that includes the header runs one of
the same name whose instructions use the same constants and globals. A
source's preprocessed text, read every build for its key (ffi-F3), names in
its line markers every file it includes, compared by real path, and the
source can hold only one local function of that name, the header's: the
constructor runs once, as it would for the C alone. One of a header no
source includes runs from the glue, even beside a source's own of the
same name.
The header's private objects, variables local to its translation unit
whose address the program can see, are one object each in the C alone,
which the header's functions share: state an external setter writes and a
`static inline` getter a thunk calls reads, or a constant whose address
both take. The glue's copy of each is the source's: before the link, each
private variable the glue defines that the one source including the
header defines too, by name and type, and for a constant with the same
value, is the source's. A constant's value may point at other objects of
the header's: it is the same when each pointed at is the other module's
copy, a private object by name and value, a string literal by content,
anything else by name; a struct type matches the other module's copy of
it field by field, as each module read names its own. A private function
whose address the glue takes, as comparing it with a pointer of the
header's does, is shared the same way, so the address the glue sees is
the address the source's pointers hold; one the glue only calls stays its own.
A constructor or destructor whose address is taken is shared so too, and
the glue's list no longer runs it, since the source's does, unless it sets
up private state the glue keeps a copy of. Such a variable or function
is the source's,
renamed `zane.shared.N.NAME` (`N` the source's place in the package)
and made visible to the link, with the glue's made a declaration of it
(`zane_share_state`); once the package's modules are linked it is local
again under its own name (`zane_localize_shared`). Within one
translation unit a variable at file scope, or a function's own `static`,
is one variable per name, so the source's of that name is the header's.
A string literal, or any other variable whose address LLVM may merge, is
none of these. A header whose writable private state the glue defines and
that two or more of the sources including it define too is refused, naming
them: C gives each of them a copy of its own, so none is the header's. A
constant several sources define has one value, so the glue keeps a copy of
its own, as C gives each source one. A header whose writable private
state a source assembled apart (below) defines is refused too, since that
copy is in an object of its own, which the glue's cannot share, and so is
one whose state, private constant or function, or own constructor a
dependency's source holds when the glue is an instance's that a later
build writes, since that source is in the dependency's object
(semantics.md sem-D15), and so is
one an archive's member holds a variable of its own of the same name as,
read from the member's local symbols: that member includes the header.
Each is compared by its C name, so a variable an `__asm__` label names is
compared by its label, as the header's external definitions are. A
local symbol named after it with a `.` suffix counts too, since an
optimized member's copy may be split or specialized into such pieces, as
`state.0` and `state.1` for the fields of a struct `state`. And a member
defining the header's external definitions, whose copies the glue drops
for its, compiled the header, so it is refused whatever its local symbols
show, as when an archive is stripped of the names no relocation needs.
Each holds for a private constant or function whose address the program
can see, a copy of which is told apart from it, as it does for writable
state; a function only called, or run from the constructor list, is not
one.
A constructor that sets up private state the glue keeps a copy of, which
a function the glue keeps reads, stays, itself, through a function of the
glue it calls or through a private variable's initializer, such as a
pointer to the state, since the source's copy sets up only the source's
state; so does one that calls through a pointer, or calls a function
another function calls too.
A source assembled apart, or an archive built from sources, that includes
the header defines the same copies outside the module: the glue's
definitions of every name the package's objects define are made
declarations too (`zane_drop_defined_apart`), a labelled one's matched by
its label, as an object names it, and an assembled source's
constructors are read from its module, as a linked source's are, so the
glue leaves out the constructors its object runs; one with external linkage the
glue's copy of is a declaration so is left out of the glue's list too.
An archive shows neither which of a header's constructors its members run
nor whether a member is linked, nor which headers a member includes. So
a header whose glue runs a constructor or destructor, local or external,
is refused when an archive could have compiled it too: when the archive
defines what the glue defines or uses, a labelled definition again read
by its label, or when a member runs constructors or destructors of its
own, from `.init_array`, `.ctors`, `__mod_init_func` or `.CRT$XC` and
their destructor sections. A header of declarations, inline functions and
a static constructor shares no definition with a member including it, and
the member's copy of the constructor may be folded into the initial
value of a variable it sets, which the glue's copy uses. With no source in the module,
the glue is linked into an empty module, so each glue module is still
linked after one.

An `archive` row's members are renamed through the object rewriter that
stamps placeholders (sep-C9). The set of symbols the package's archives define
is read first, before the package's module is renamed, and joins the map:
each member is rewritten with it, and so is every declaration in the
package's module of a symbol an archive defines, such as a thunk's call of
a function an archive provides. So the module's references and the
archive's definitions carry the same new name, and neither can bind to a
symbol of that C name elsewhere. Undefined references, to the C library or
a `system` library, keep their names.

A C source whose module holds assembly takes the archive's route. Clang
keeps file-scope `__asm__` as the module's `module asm` text and a
function's `__asm__` statement as an inline-assembly string, and either
can define or name a symbol (`.globl foo`, `jmp foo`) that no global
value in the module stands for, so renaming the module's globals would
leave the assembly on the old name. Such a module is never linked into
the package's module. It is optimized with `-O2` and emitted as an object of its own
for the build's target and processor, as ffi-F14 emits C, when the package's
C is compiled, so a check holds its sections to the test below, and the
object is kept in the cache under how it is emitted, the module's key
(ffi-F3), the target and the processor. Once assembled, its definitions and references are
symbols like any object's: the symbols it defines join the map with the
archives' before the package's module is renamed, and the object is
rewritten with the map. Its functions are then called and never inlined
or folded, since no module that ffi-F13 or ffi-F16 reads holds their bodies.
Assembly that reaches the glue through an interface header has no such
route, since the glue is linked into the package's module, and is
refused with an error that recommends moving it into a C source.

The map holds every C name the package defines with external linkage:
those its module renames, which `zane_rename_c_globals` hands back, and
those its archives' members and assembled objects define, which renamed
the module's declarations of them first. Each maps from the name the
object spells, after the target's global prefix, to the name the module's
global takes, the prefix and the package's symbol and `%c$` before the C
name, so an object's definitions and references both move, and the
module's calls into an object and an object's into the module meet. The
rewriter renames each object's symbols in place
([`separate-compilation.md`](separate-compilation.md) sep-C9), so the
objects keep the sections, relocations and code the archive or the
assembler made.

On Windows, an object's symbol `__imp_S` follows `S` although the map holds
only `S` (`Foreign_c.renamed_symbol`). It holds the address of a function a
DLL gives, and the linker looks for that address under that spelling alone.
A Rust archive defines both symbols for each system function it calls.

Section names are not renamed, so a linker set is refused (`ffi.md` §2.5).
Two versions that both place entries in a section named `plugins` would
share one `__start_plugins`/`__stop_plugins` range, and the boundary
symbols are undefined references, which keep their names. After ffi-F3 compiles
a module, any global it places in an explicit section that is a linker set
in its object format's form (`Settings.is_linker_set`) is an error naming
the package, the section and the global:

- a name that is a C identifier, the only kind ELF's linker makes
  `__start_`/`__stop_` symbols for;
- a Mach-O `SEGMENT,section` either of whose names lacks the `__` Apple's
  own take, since `ld64` gathers any section by name and names its range
  `section$start$SEGMENT$section`;
- a COFF grouped section `name$suffix`, which the linker gathers under
  `name`, unless `name` is one the compiler, linker or C library groups
  itself: `.text` (LLVM's MinGW output places a COMDAT function in
  `.text$name`), `.data`, `.rdata`, `.bss`, `.xdata`, `.pdata`, `.tls`,
  `.CRT` (constructors), `.idata` (import libraries), `.debug` (CodeView)
  and the control-flow guard's tables.

The same test is applied to the sections of an archive's members and of
an object assembled from a module holding assembly, as LLVM's object
reader names them, a Mach-O one as `SEGMENT,section`: an error naming the
archive and its member, or the source, and the section. Any other section,
such as `.text.hot`, `__DATA,__const` or `.rdata$zzz`, is allowed.
A COFF object's linker directives, its `.drectve` section, are not
renamed either: one naming a symbol the package renames, whichever of
its sources, glue, archive members or assembled objects defines it, such
as the `/EXPORT:` that `__declspec(dllexport)` writes, or an `/INCLUDE:`
or `/ALTERNATENAME:`, would ask the link for the old name, so it is an
error naming the archive and its member, or the source, and the symbol.
A source linked into the package's module is no object yet, so its module's
`dllexport` definitions and `#pragma comment(linker, ...)` options are read
instead (`Clang.directives`).
So is a Mach-O global symbol without the `_` every C name takes there,
which an `__asm__` label or assembly can define: it has no C name to
rename it by, so two versions of the package would both define it.

A dynamic-library build or a test build offers a host the C names of its root
package and of each package that the root's export lines name
(`packages.md` §8.3; `Driver.keeps_c_names`), so that a host finds a
symbol by the fixed name it looks it up by, such as CLAP's `clap_entry`.
Each module is still renamed as any package's is, since a dependency's
object carries its renamed C whichever build links it. The link then
undoes the renaming (`Build.offer_c_names`): each object it takes, the
program's own, the C's and each `--link` file, that names a symbol with
one of those packages' prefixes is rewritten by the object rewriter,
`PACKAGE$%c$NAME` becoming `NAME` in definitions and references alike. One
rule so covers C compiled with the root, a source holding assembly, and a
release's object, in optimized and unoptimized builds. Those packages'
archives are never renamed, so an archive's member reaches the package's C,
and the C a member, under the C name. The link takes a member as any link
does, when code already linked uses one of its symbols, so a name that only
an unused member defines is not offered.

The definitions keep the visibility the C gives them, default unless a
`visibility` attribute hides one. COFF has no visibility, so a DLL offers a
hidden definition too. On COFF each object also gains an
`/EXPORT:` directive for each such name it defines (`Rewrite.export`), in
the one `.drectve` section lld reads. A thread-local definition gets none
there: its address differs on each thread, while `GetProcAddress` gives
one. On Mach-O a thread-local variable's symbol names its descriptor, so a
host that finds it with `dlsym` calls the descriptor's thunk for the
calling thread's variable. A package's C does not mark a definition
`__declspec(dllexport)` itself: the directive it writes names the C name
the build renames, which the check above refuses.

A build holds one copy of the root and links one version of each package an
export line names, but two of these packages may define one C name, or one
of them the C name of an exported lambda. `Driver.offered` reads every
name they define, from their modules and archives and from the `--link`
objects, and reports a second definition with both packages (`packages.md`
§8.2). Under their C names these symbols are ordinary C symbols: another package's C
that declares one reaches it, as it reaches an exported lambda. One of these
packages that defines a function of the C library's, such as `strlen`, so
defines it for all the C of the build.

**ffi-F10. A foreign call is one CGT node, with its arguments laid out for C.**
Lowering gives each foreign verb a Zane function whose body is one
`Foreign_call { thunk; args }`, and the program's list of thunks records
how each argument and the result cross: as a scalar, a `Bool`, a view, a
terminated string, an address, an array's elements, a value, or a value
converted by a plan. Which a string is follows from
its C parameter's type in the interface header. A call of the verb is a call of that function, which
an optimized build inlines. Codegen lowers each argument to a slot holding
its C layout, and the node passes the slots' addresses:

| Zane argument | Slot holds |
|---|---|
| scalar primitive | the scalar |
| `@primitives$Bool` | an `i8`, 0 or 1 |
| `@primitives$String` | a `zane_bytes`: the string's byte address and length, from its handle; for a `const char *` parameter the same, which the thunk terminates (ffi-F8) |
| `@primitives$Array[T, n]` | the address of the array, which already lays out as `T[n]`, and which the thunk replaces with an aligned copy's when it is no multiple of `T`'s alignment (below) |
| `@primitives$List[T]` | a `zane_span`: the list's block address and count, which the thunk converts when C lays out `T` otherwise than Zane (below) |
| C-compatible value type | the value in C's layout, its fields in declaration order, with its padding bytes zeroed |
| C-compatible value type that holds a list | the value in Zane's layout, which the thunk converts (below) |
| a handle | its pointer |
| a foreign method's subject of a reference type that is no handle, a context (`ffi.md` §3.8) | the address of the subject's place |

A string, array or list is passed where it is, never copied going in,
except an array that lies where C could not read it (below):
`ffi.md` §3.4 and `memory.md` §2.9.1 together guarantee that nothing writes it during
the call. So is one a conversion such as `core`'s `implicit
@primitives$String(v String) => v._value` gives, when nothing else in the
call can write the source: the call reads the member where the source keeps
it ([`lowering.md`](lowering.md) low-L11, "Lent conversions").

So C is given a list's block and count as values, never the address of
the list's handle, and a call into C changes no Zane list's count or
block unless C calls back into Zane (ffi-F11). An optimized build of a whole
program that gives C no function value, exports no lambda (an exported
lambda with a `this T mut` subject may return a list, which lends C the
list's view, ffi-F22), and holds every function's body,
counts on this: a loop that calls into C still reads the lists it indexes
once before it ([`../optimizations.md`](../optimizations.md), "List
handles read once before a loop").

An array inside a packed value can start at any byte
([`lowering.md`](lowering.md) low-L5), while C may count on an `E *` being
aligned for `E` (`ffi.md` §3.4). Lowering cannot tell the two cases apart in
the foreign verb's function, whose parameter is the address of the caller's
place, so the thunk tests the address (`Foreign.Elements`, `keeps` in
`lib/foreign/glue.ml`). It gives C an aligned array's own address, and
otherwise the address of a copy in a block it frees once the C function
returns, as it frees a conversion's blocks. An array of bytes or of no
elements is passed with no test. A list's block is aligned to a word, so its
elements need none.

A C-compatible value type crosses as a copy, and its two layouts differ:
Zane places a struct's fields by alignment
([`lowering.md`](lowering.md) low-L5), and C in declaration order. So the
foreign verb's function rebuilds the argument field by field in C's order,
recursively for a struct field, before the call, and the result from C's
order after it (`Callback.to_c`, `Callback.of_c` in `lib/cgt/nodes.ml`).
An array of none is made afresh on the other side, since Zane lays it out
as holding nothing and C as holding its element type. A struct whose two
layouts are alike, however deep, crosses as it is.

A list's elements and a list a struct holds cannot be rebuilt as a CGT
value, since their count is known only at run time, so the glue converts
them (`ffi.md` §3.3, §3.4). Lowering gives such a value a plan
(`C_views.plan`, `Plan` in `lib/cgt/nodes.ml`): for each struct it meets,
which bytes go from which offset in Zane's layout to which in C's, and
where each list's handle and `zane_span` are, with the handle's count 32
bits wide where frame references make it so. A list of scalars, and a
list of structs that C lays out as Zane does, every byte at the same
offset and no padding, needs no plan and is lent in place: C reads the
list's own block. Any other list of structs, and any struct that holds a
list, crosses as `Foreign.Converted`: its slot holds the Zane value, a
list as its `zane_span`, and the thunk's static converters, which the glue
writes from the plan (`Glue.converters`), copy it into a local of the C
parameter's type, each list's elements into a block of their own. Every
block is zeroed, so C reads zero padding, and chained through its first
word, with its size in the second, and the thunk frees the chain once the
C function returns. A string C returns from inside one of those blocks is
copied into a block of `zane_bytes_alloc` first (`__zane_kept`), as one
from inside a terminated argument's copy is. A struct that holds a list
of itself gets one converter that calls itself. A plan's walk spends fuel
at each type it reaches, and one that runs out raises
`C_views.Exhausted`, never an answer that the value needs no plan: a
crossing then stops the build as a compiler bug, and a lambda's type that
holds the value gives the lambda no C entry. A value that holds no list
is not walked, since it needs no plan.

The walk is why zanec limits the size of a struct a plan walks: one that
holds a list, or a list's element type. Pass 5 refuses one that holds
more than 65,536 structs and fields inline,
counting each struct field's own (`Foreign_decls.expansion_limit`), so a
crossing it accepts never runs out of fuel. The limit is the compiler's
own, which `ffi.md` §3.3 does not set: a chain of 15 structs, each holding
two of the struct before it, passes it, though its source is short. A
struct that holds no list and is passed on its own crosses as it is,
whatever its size.
`tests/ffi/fixtures/reject/structSpans` holds the refusal.

An
array lent in place is one of scalars, since pass 5 refuses an array of
structs ([`../spec-divergences.md`](../spec-divergences.md) §26). So no
struct lies in memory that Zane and C both read unless its two layouts
are alike byte for byte. A fold stops at a converted argument
(`C_cross.call`).

The result arrives in a slot of its C layout, and lowering makes the Zane
value from it. A `zane_bytes` result is taken by the runtime before any
other foreign call can run on this thread. `<zane_ffi.h>`'s
`zane_bytes_alloc` gives C a block in the call's destination region, the
region the string is made in, and the runtime keeps every block it gives
on each thread. Each call that returns a string holds the count it began
at, its mark, as a value: `zane_text_expect` returns it and
`zane_text_taken` reads it back, so that a call reached from a function
value C calls inside another keeps its own blocks, and an expect whose
take a fold made a constant leaves nothing behind. When the call returns, a view
that starts at its last block and fits in it becomes the string as it is,
its room the block's size; any other view, of C's own memory or inside the
block, is copied into a new string in that region. The call's blocks the
string does not take go back to their region then, since C keeps none of
them, and a block of an earlier call, or memory since given to C at the
same address, is never taken. The expect before the call is never
folded: a fold would make its mark 0, and the running program's take
would then free an outer call's blocks too (ffi-F18). A fold copies C's bytes either way (ffi-F18), and the stage-5
evaluator's C library gives `zane_bytes_alloc` as `malloc`
(`tests/ffi/fixtures/allocated`). A handle result is checked for
null (`ffi.md` §3.5): the abort lowers as any `Unit` abort does
([`lowering.md`](lowering.md) low-L12), and the stop prints "a foreign function
returned no object".

**ffi-F11. A function value of a C-compatible type is the address of a C
function.** C can call a function pointer and nothing else, so a value that
only Zane can call cannot be handed to C. The one state a function value
reaches besides its arguments is the context C hands back (`ffi.md` §3.8),
below. So every lambda whose type is C-compatible (`ffi.md` §3.6) is
lifted with three functions: its Zane function (low-L14); an **adapter**, a
Zane function of a thunk's pointer ABI that reads the arguments from their
slots, calls the Zane function and stores its result, a struct rebuilt
between C's order and its own as ffi-F10's are, named by the
lambda's symbol with `.adapter` after it; and a **C entry** in the glue,
named with `.c`, which takes the arguments with the C convention, hands
the adapter their addresses, a `Bool` as a byte, and returns what it
stores in a result slot whose padding bytes are zeroed, as ffi-F10's are. The
C types the entry takes and gives are read from the lambda's Zane type when
it is lowered, not from its CGT type: a value type of one field has its
field's CGT type, and C passes a struct of one `float` and a `float`
differently.

What C passes as an argument the adapter turns into the Zane value before
it calls the Zane function, once the thread has a context. A string or a
list arrives as the `zane_bytes` or `zane_span` C lends; the entry puts it
in a slot laid out as the value's handle, whose room is its length, so
that the copy the adapter makes of it, as any copy of a value is made,
takes a block of its own rather than sharing C's, which a handle with no
room would. A handle counts a list's elements in 32 bits
([`memory.md`](https://github.com/zane-lang/spec/blob/d5a5c89/spec/memory.md)
§3.6) and a `zane_span` in 64, so the entry checks the count first, as the
converters do for a list inside a value (`Glue.counting`): a span of more
than 2^32 - 1 elements stops the program with "a list past 2^32 - 1
elements" before anything reads an element
(`tests/ffi/fixtures/longSpan`, `longSpanField`). The adapter holds that copy in an arena of the call's, which
ends it once the lambda returns, so the lambda reads nothing of C's while
it runs, even bytes C writes during it. An array arrives as a pointer to its elements, which the adapter
reads through. A data handle arrives as its C object's pointer, which the
adapter stamps as a handle is made (ffi-F12), stopping the program on a null
one as a foreign verb's handle result does: a borrowed handle is passed
as the address of a place holding it, and a roaming owner as the handle,
whose end, the lambda's, calls its free thunk
(`tests/ffi/fixtures/callbackValues`). A fold reads a string and an array
out of C memory as it reads a result (ffi-F18), and stops at a list or a C
object C passes, which the running program alone makes values of. Every
lambda of such a type gets the three functions, so one taking a string
does whether or not C is ever handed it.

A list of structs that C lays out otherwise than Zane, or a struct that
holds a list, arrives in C's layout, a list as its `zane_span`
(`Callback.Converted`). The C entry declares the parameter as the C
struct, each list a `struct __zane_view`, so C passes it as its own
struct, converts it by the plan into a buffer in Zane's layout, each
list's elements into a block of their own whose handle has room for them,
and the adapter copies the value from there as it copies a lent list. The
entry frees the blocks once the adapter returns. A fold stops at such an
adapter.

A foreign method whose subject is a reference type that is no handle, a
reference struct or an intrinsic reference type such as a `ListRef`,
passes C the address of the subject's place, the context, in the slot
ffi-F10 gives an address (`Lower_foreign.crossing`, which tests for a
context before any other crossing), and passes nothing
else for it: C reads no byte of the object, so pass 5 accepts a `void *`
or a `const void *` for it (`Foreign_decls.void_pointer`). A lambda
whose subject is such a type, `this T` or `this T mut`, has a C-compatible
type when its other parameters and its result do
(`Lower_foreign.c_signature`), and its C entry takes the context first, as
a `void *` whichever of the two C's function type declares, since the
entries' file includes no interface header, which the adapter passes on
as the lambda's subject
(`Callback.Context`): a reference-typed subject is passed as the address
of its place, `mut` or not ([`lowering.md`](lowering.md) low-L6), so the
lambda reads and writes the foreign method's own subject in place. Pass 5
checks that the subject is the context's type, and `this T mut` only for a
`mut` method (`Foreign_decls.function_corresponds`). Since only such a
method hands C a lambda with a subject, a lambda whose subject's type is
no foreign method's context, matched by the type's name, gets no C entry
(`Lower_foreign.context_reached`): the address an entry holds in prefix
data would keep LLVM from inlining a lambda that C never calls, as a
worker's step is (`tests/perf/subjects`). A foreign method's
subject is a reference type, a handle, a foreign capability or a context;
pass 5 refuses a value-typed one, C-compatible or not (`Foreign_decls.corresponds`),
and a C-compatible value type goes to C as an ordinary parameter, the copy
ffi-F10 makes of any value argument. A fold
stops at an adapter that takes a context (`C_cross.shape_ty`), whose
place the running program alone holds.

A foreign method may be generic over its context (`ffi.md` §3.1): a type
or number parameter, the verb's own or its package's, may appear in the
subject's type and in the subject of a function value parameter's type,
and nowhere else in the signature (`Foreign_decls.check_parameters`). The
verb's own parameters are found in its resolved types. An instance of a
parameterized package already holds its arguments in its types, so its
parameters are found in the types as written, through the package's own
aliases (`Foreign_decls.package_params_in`); a struct of the package that
holds a parameter is left to the layout check, which each instance
meets, and the check of the package where it is declared skips
(`Foreign_decls.left_to_instances`). A verb that places a parameter elsewhere is not checked against
its header, which would report the same mistake as a type that does not
cross. Pass 5 checks the generic verb against its header once, with the
parameters in the context's type, since C sees the context only as a
`void *`. Pass 5 makes an instance for each call's arguments, as for
any generic verb, and records it with its parameters at the arguments and
no body (`Program.check_instance`); lowering gives each instance the verb's
C function (`Cgt.Program.prepare`), and each instance's function calls
a thunk of its own symbol (`Lower_foreign`), every one of which calls the C
function the symbol names (`tests/ffi/fixtures/genericContexts`).

An instance's function is emitted in each object that uses it
([`separate-compilation.md`](separate-compilation.md) sep-C4), and so is the
glue of its thunk: a dependency's object was built before the consumer's
types existed, so the consumer's build writes the thunk against the C names
that object defines. The driver treats these thunks as it treats those of a
package instance's foreign verbs ([`semantics.md`](semantics.md) sem-D15). A
library's own object shares the thunks of the instances the library uses, so
the linker keeps one copy.

An exported lambda whose subject is a reference type is both: its value's
C entry takes a context, and its export takes a C-held object
(ffi-F22), which C passes as a pointer to the object's bytes rather than
to a place. The two cannot share an entry, so such an export is a
callback record of its own (`Callback.export`), with an adapter named
apart (`Callback.adapter_of`), which C reaches only by the export's name;
the lambda's value keeps the context's entry, which a foreign method
passing it a context reaches (`Lower_lambda.lambda`,
`tests/ffi/fixtures/pluginContexts`). An export with the same shapes as
its lambda's value, or whose lambda's value C cannot call, stays one record.

The object that defines the lambda defines all three, after
lowering (`lib/cgt/callbacks.ml`), and the object's C entries
are a glue module of their own, compiled and linked as a package's glue is
(ffi-F9, ffi-F13, ffi-F14). A lambda several objects lift, as each that makes a
generic instance holding it does, has an entry of each object's own, named
by its package with `$entry` and the lambda's symbol after it, and an
adapter shared as the instance is, so that the linker keeps one.

A function value of a C-compatible type is its Zane function's address, as
any function value is, so a Zane call through it is a call through a
pointer to the Zane function and costs what any call through a function
value costs. C takes the C entry instead: the Zane function carries it in
its **prefix data**, the 32 bits LLVM places just before the function's
code, which hold the offset from the code of a constant of the same object
holding the entry's address, named by the entry's symbol with `.address`
after it. A call into C that passes a function value reads the offset, then
the constant, once per pass (`Emit.foreign_call`). An offset, not an
address, needs no relocation of the code where the program is
position-independent, and an offset to a variable the object defines,
rather than to the entry another object defines, is one every object format
can write: ELF, COFF and Mach-O, x86-64 Mach-O's included. Each object that
defines a lambda gives its definition the prefix, so the copy of a lambda
several objects define that the linker keeps points at an entry of its own
object. Tier 0's value of a function is the entry that calls through its
slot (`tiers.md` tier-T4), which takes the prefix data with the function's
other uses; tier 1 defines no C entry, so its value of such a lambda is
tier 0's, read from its import table under the lambda's symbol with
`.tier.value` after it, and tier 1 calls its own copy only directly.

C may call a function value on a thread it started itself, which has no
context of the runtime's. The adapter reads the runtime's context of the
thread, `zane_self`, and when there is none has the runtime make one with
one scope for the call (`zane_callback_attach`) and give it back once the
call returns (`zane_callback_detach`): the arena of the arguments the
adapter copies is drained before that, and the result C takes is a C-compatible value and
holds no block. The runtime's alternate signal
stack, which its fault handler runs on, stands in for the thread's own for
the call, and the thread has its own back after. Both are cold, so an optimized C
entry is its lambda's body behind one load and one branch. A call on a
thread of the program runs in that thread's context, as any call does.
Stage 5 never folds the read: the value of a variable another object
defines is unknown to it.

The representation is fixed by the type alone, so it needs no analysis of
where a function value flows, and the two agree in every object
([`lowering.md`](lowering.md), "Fixed while compiling").

**ffi-F12. A handle is a pointer whose end calls its free thunk.** A handle's
CGT type is a pair of words: the C object's pointer and the 64-bit stamp
below, so the stamp travels with the handle wherever it is stored, in a
local, a field or a list element, and needs no slot of its own. C
receives only the pointer (ffi-F10). A handle type with a free function is a
position of its layout, as a string's handle is
([`lowering.md`](lowering.md) §9), naming its free and set thunks. Its end
calls the runtime's `zane_handle_end`, which calls the free thunk when the
pointer is not null and nulls it, so `ffi.md` §4.2's free runs exactly
once; a vacated place holds a null pointer, so a handle moved on is ended
only where it lands. Its copy and move do nothing: a handle is a
reference type and is never copied, and a C object never moves, so its
two words move with the value that holds them. A capability is no
position, since nothing frees a C global, and the instance an entry point
receives lowers to the address of its global under the name ffi-F9 gives
it, with a stamp of 0 that nothing reads.

A foreign capability's start-up function (`ffi.md` §5.1) is called once,
before the first entry point runs, for each capability `main` or an
exported lambda receives (`Program.startups`, each once). The spec leaves
the order of the calls open, and a start-up function depends on no other;
the compiler makes them in declaration order, which is not promised. Each
call goes through a thunk of its own, named after the global with
`.init`, passing the global's address. A program's `zane.start` makes the
calls first, then makes every package constant (low-L16), then calls
`main`. A plugin's library defines `zane_capabilities_start` with them,
which the library runtime calls as each loaded file starts, once
`zane_constants_start` has made the constants' region and before any
exported lambda can run (`runtime/main.c`); a plugin makes each constant
at its first read, not there. Nothing releases the global. A `comptime` call that
reads through the capability calls the build's counterpart before its
first read (`Eval.start_capability`), once in each run's C memory, which
starts from C's initial state as each run of the program does.

An assignment to a settled or lent place whose value holds a handle that
is no variant's payload and no list's element is an `Overwrite` marked
`setters`, which calls the runtime's `zane_overwrite_settled`. That runs
the type's fifth walk, a settled overwrite, which is the overwrite except
at such a handle: there `zane_handle_set` takes the place's pointer and
the replacement's, and writes the place's pointer and stamp over the
replacement's before the replacement's bytes are copied in, so the place
keeps its stamp (below): handles made from the old object since hold the
same address, so they still end first. The replacement is dropped
without its `.end`, since the set thunk consumes it. A handle in a
payload or a list is ended and replaced, as a roaming owner's is.

A drain ends a scope's values with no order among them
([`lowering.md`](lowering.md) §9), but `ffi.md` §4.2 orders free functions.
So each handle a call makes is stamped as it is made with a number from
one process-wide counter, a 64-bit atomic fetch-and-add. Handles made by
spawned calls on different pool threads still get distinct, comparable
stamps, and a handle made from another is made after it in the program's
happens-before order, so its stamp is larger. A move keeps the stamp,
since the handle is unchanged. A null pointer is stamped 0, which
lowering tests for the abort or stop of `ffi.md` §3.5.

A slot whose value may hold a handle is listed among its scope's held
slots whether or not drains are checked, and a scope holding one drains
through the runtime. The drain ends those slots, collecting each free
thunk with its handle's stamp, and once every slot has ended runs them by
descending stamp. An overwrite of a type that may hold a handle calls
`zane_overwrite_handles`, or `zane_overwrite_settled` when it is marked
`setters`, and either collects the thunks of the handles it ends or sets
the same way, so the set thunks of `ffi.md` §4.3 run by descending stamp
of the places, the order a drain frees them in, and a handle's old object
is released before the old object it was made from. Every other
overwrite calls `zane_overwrite`, which collects nothing.

**ffi-F23. Calls that reach the same outside state take turns.** Two
concurrent accesses to one state may overlap only when both read it
([`concurrency.md`](https://github.com/zane-lang/spec/blob/4ae54c0/spec/concurrency.md#45-effect-conflicts-on-external-resources)
§4.5). The states are one for each foreign capability and one for each
outside handle's object (spec `ffi.md` §5.6), and the filesystem's. Each is
named by one word. For a handle it is its C object's address, and for the
filesystem that of a variable of the runtime's. For a capability it is a
hash of its package's path and its C global's name with the top bit set,
which no address has (`Type_layout.capability_state`), rather than the
global's address: the glue would have to declare the global again under its
renamed symbol, and Mach-O's assembler labels make that a second global in
one module. The path has no release stamp, so two versions of a package in
one program share their capabilities' identities: their calls wait for each
other more often than they must, and never less.

*An access* is one foreign call, from its start until the string or
the value C returned is copied, or one of the filesystem's functions. The
spec's rule is "One access is one call" (`concurrency.md` §4.5). So a Zane
method that makes two foreign calls makes two accesses, and another may fall
between them.

*Which states a call reaches* follows from its signature (`ffi.md` §5.2),
and lowering records them on its thunk (`Foreign.states`): the capability
that is its subject, each outside handle it is passed, and for a context
each capability and outside handle among the context type's own fields.
Lowering passes the thunk the values of those handles after C's arguments;
the thunk reads the other handles from C's arguments, and a capability's
identity is written in it. The free
function and the setter of an outside handle write the handle's state and
its capability's own. The call writes all of them when the method is `mut`,
and otherwise reads them.

*The thunk* takes the states before it calls C and gives them back after
(`zane_access_begin`, `zane_access_end`, `runtime/access.c`). The runtime
keeps every access that is running and every one that waits in one table,
under one mutex held only while the table is read or changed:

- An access takes all its states at once or waits holding none of them, so
  two calls that reach the same two states in opposite orders never wait
  on each other.
- Those waiting are served in the order they came: an access waits for an
  earlier one it conflicts with, even one that waits too. So reads that
  keep arriving never hold back a write, nor writes a read. Only an access
  within another passes those that wait, since the outer access, which they
  may wait for, cannot end before it.
- A pool thread that waits has a stand-in (`zane_block_begin`), as in every
  other wait, so waiting accesses never use up the thread pool.

*A callback* of a foreign call is a function value the call was passed, or an
exported lambda that C calls before the call returns, on the thread that
made it. It runs while the call holds its states. If it waited for them, it
would wait for itself. So an access never waits for one it runs **within**,
which is suspended in the callback meanwhile. The runtime sees only that the
callback has not returned. It relies on the C code of the call to read and
write none of the states the call holds until then, on any thread, which a
binding has to keep to. An access runs within another when it is made

- by a function value or an exported lambda that C called, on the same
  thread, during the other;
- by a call spawned there, which carries the access it was spawned within
  (`zane_task.within`);
- by the work of a worker pool that such code waits for: while a context
  waits for a pool, the pool's steps and funnel run within whatever the
  context runs within (`zane_umbrella`);
- by a function value C called on a thread of C's own, for which the runtime
  does not know which call it belongs to. It counts as within every running call that
  passed C a function value. `ffi.md` §3.6 has C call the function values
  that touch a capability one at a time, and none after the call returns.

An access within a call that is itself within another is within both. Two
accesses within one call still take turns with each other unless one is
within the other: a step's own write and the write of a call the step
spawned conflict as anywhere else.

An exported lambda that C calls on any other thread is no callback, though a
foreign call may run meanwhile. It comes with a context of its own that is
within nothing (`zane_host_call`), so its accesses wait for that call. C that
waits for such a thread before it returns may so wait forever, which a
binding has to avoid.

*An event loop* (`ffi.md` §3.8) is one call, so its state is its own until
it returns, and an access from outside waits that long. The accesses
its callbacks make are within it and do not wait.

*Waits that would never end.* A callback of a loop on one capability may
write a second, whose own loop's callback writes the first. Each write is
right to wait for the other loop, and neither loop would end. So when an
access starts to wait, and when a context starts to wait for a pool, the
runtime searches for circles in who waits for whom (`zane_stuck`, the
strongly connected parts of that graph), and an access on a circle stops
waiting for the calls of the circle. Each of those is suspended: a callback
of its own waits, so its C does not run. Three rules keep two pieces of C
from touching one state at once:

- The access still waits for every other access it conflicts with, such as
  a plain read that runs beside a suspended one. It runs only once all it
  waits for is on the circle, which is looked at again whenever an access
  ends.
- The overlapped call stays suspended until the access ends. The callback's
  access that kept it so may itself get its turn first, so an access that
  ends does not return to the call it ran within while an access that began
  later overlaps that call (`zane_holds_back`).
- One access is let through at a time, and the circles are searched again
  after each.

None of this brings a new hang. If only waiting accesses are left, some
circle leads to nothing outside itself, and an access on it waits for that
circle alone. A circle has an access that is not ending, since one that
overlaps a call always began after it, and that order has no circle.

The spec has the same rule: a circle of waits is broken by letting one of
its accesses run (`concurrency.md` §4.5).

For an access on a thread that C made, the runtime cannot tell which call it
belongs to, so every running call that passed C a function value counts as
suspended in it. When two such calls run, one that is not may be
overlapped (`docs/spec-divergences.md` §29).

*When no access can run beside another*, a thunk that passes C no function
value tests one variable, `zane_concurrent`, and takes nothing. The
variable is above zero from the first spawned call or worker pool on, in a
dynamic library and in a program with exported lambdas from the start, and
while a call that passed C a function value runs, since C may call that on
a thread of its own. A program that spawns nothing pays the test of a
variable for each foreign call that reaches outside state, and other
foreign calls pay nothing.

*An object C holds that owns a foreign handle* (ffi-F22) is locked through
the same table, as one more state that a host's call takes for its whole
run, so that a circle through both kinds is found too. There the overlapped
call may be suspended in an exported lambda that waits for an object. An
object's lock is never let through.

A string C returns may be bytes that the next write changes. A call that
took its states so copies the string into a block of `zane_bytes_alloc`
before it gives them back (`zane_access_text`), unless it already is one.

A fold makes no access: the evaluator runs one call at a time, reads
`zane_concurrent` as 0, and passes over the runtime's functions named here.
The glue of a program with exports raises the variable from a constructor
through one of them, `zane_access_always`, since a fold runs a program's
constructors and would stop at an atomic write.

A lock for each capability, a `pthread_rwlock_t` beside the global, was
the other candidate. It does not separate a callback's access from an unrelated one:
a write inside a write waits for itself, and a spawned call's thread is
not the thread that holds the lock. A recursive lock solves the first and not
the second. Refusing such programs at compile time was not one, since the
spec allows them.

---

## 4. Optimized and unoptimized builds

**ffi-F13. An optimized build links the C into the Zane module.** The package's
C module is linked into the module codegen makes for the package before
LLVM's `-O2` pipeline runs, so the pipeline inlines across the two
languages: a one-line Zane wrapper over a thunk over a small C function
becomes the C function's body at the call site. A dependency's C is
retained the way its Zane is (`separate-compilation.md` sep-C12, and
[`optimization.md`](optimization.md) opt-O10): compiled from the checkout to a
module (ffi-F3), linked with `available_externally` linkage so LLVM may inline it
and emits nothing for it, and defined in the dependency's own object. The
retained copy drops the module's `llvm.global_ctors`,
`llvm.global_dtors`, `llvm.used` and `llvm.compiler.used`: a C constructor
or destructor runs once, from the dependency's object, and an object marked
`used` or `retain` is emitted there, so linking any of those records in again
would run or emit it twice.

Two conditions keep a retained body the same code the dependency's object
runs:

- **It is the code the object was built from.** A release archive records,
  for each C source and for the package's glue (ffi-F8), the hash ffi-F3 keys its
  module by: the preprocessed text, the front-end command and the
  compiler's version (ffi-F15). The glue's files include every interface header between them, so
  its hash covers what the thunks were made from even for a package whose
  C is all in an archive or a system library, which has no C source to
  hash. The consumer
  computes the same hash for the module it rebuilds from the checkout, and
  retains that module only when the two agree. Where they differ, because
  the consumer's system headers, include directories or compiler differ from
  the publisher's, the dependency's C is called and never inlined or folded
(`ffi.md` §2.6).
  A `source` or path dependency is built by the consumer, so its modules'
  hashes always match.

  The glue the consumer compares is the publisher's own: it is written
  for every foreign verb of the package that is not generic and the free and set thunks of
  each of its handle types, as the package's library build lowers them,
  whichever of them the program reaches (only an optimized build given
  the hash file lowers them all), and each file of it holds its
  thunks in the order of their labels, under the labels the hash file
  names, the publisher's `!` placeholder where its build had one. Once
  compiled, its thunks take the dependency's stamped names. Each source
  module and each glue module is retained on its own hash, and one whose
  hash differs is called.
- **It shares no state the object owns.** A retained function that reaches
  a C variable with internal linkage that is not `const`, or is `volatile`
  (a file-scope `static` counter, or a `static const volatile` status
  word), is not retained: a copy of the variable in the
  consumer would be a second variable, and the function's inlined and
  called forms would each see their own. Such a function, and everything
  that reaches it, is called. A `static const` table and a `static`
  function are copied only where the copy is indistinguishable from the
  original, so never one placed in an explicit section, which the linker
  may gather into a table that would then hold both: their contents are read and the function is called, and their
  address is never returned, stored, compared, converted to an integer or
  passed on. A function that lets such an address out would give one
  address inlined and another called, so it is called, like one that
  reaches mutable state. A string literal's address, which LLVM may
  merge with another's, is copied freely. A function that takes a label's
  address, as a computed `goto`'s table does, lets out the address of a
  label the copy has again, so it is called too.

A retained variable is a declaration, and so is a constant that holds a
`static` object's address or a label's, a weak definition another object may
override, an alias and an indirect function: only bodies indistinguishable
from the object's are copied. An optimized build links the retained
modules into the program's module after the program's own C, since LLVM's
linker takes an `available_externally` body only into a module that
already uses it. A build that compiles the C apart (ffi-F14) retains none.

**ffi-F14. An unoptimized build compiles the C apart.** `zane run` builds
unoptimized and answers to the time from the command to the result
([`optimization.md`](optimization.md) opt-O12). C written to be compiled with
optimization is many times slower without it, and its module is cached
(ffi-F3), so an unoptimized build optimizes the package's C module on its own
with `-O2` and emits it as an object of its own, kept in the cache beside
the module, with the package's renamed archives and assembled objects
(ffi-F9) and a list naming them all, written last, so a later build takes
the whole set or compiles it again; the Zane module stays unoptimized and calls its thunks. A
tiered build's tier 0 links the C the same way, and tier 1 takes none of
it: tier 1 calls tier 0's thunks through its imports
([`tiers.md`](tiers.md) tier-T5), so the program has one copy of its C's
state, as it has one of the runtime's, whichever tier is running.

**ffi-F15. A release archive holds a package build's object, C included, and
the objects of its sources holding assembly.** `--object OUT` writes the
package's object with its C linked in (ffi-F13 or ffi-F14), and one beside
it for each other package of the project, as
[`separate-compilation.md`](separate-compilation.md) sep-C3 describes. Beside
each object it writes `STEM.c.hashes`, `STEM` being the object's path without
its extension: for each of the package's C sources and glue modules, the
hash ffi-F3 keys its module by, which ffi-F13's first condition reads
(`lib/foreign/hashes.ml`). It is a Coda table, `c-hashes`, of the package as the object's symbols name it,
the package as its glue's labels name it, whether the module is a
`source` or `glue`, the source or interface header it was compiled from,
and the hash. `--rewrite` stamps the first column as it stamps the
objects, and leaves the labels as they are; a consumer names the
rewritten file with `--c-hashes`. An object holding no C module has no
such file, and one an earlier build wrote there is removed. Each
source holding assembly is an object of its own (ffi-F9), renamed with the
`!` placeholder as the package's object is, and `--object` writes these
beside `OUT` too, as `STEM.c.0.o`, `STEM.c.1.o` and so on, `STEM` being
`OUT` without its extension; one an earlier build wrote there under that
name is removed first. (`--object` also writes the empty marker
`STEM.arguments` when a `comptime` call read the build's arguments, and
removes one an earlier build left when none did; the marker concerns
`comptime` calls rather than C: [`separate-compilation.md`](separate-compilation.md)
sep-C3.) LLVM's linkers cannot join objects into one for
Apple's targets or Windows, so they stay apart: the release archive's
`build/` directory holds them all (`dependencies.md` §3.1), fetching
rewrites each (sep-C9 of [`separate-compilation.md`](separate-compilation.md)),
and the consumer's link takes each with `--link`. An `archive` row's
library is a file of the source checkout, or one `zane` downloaded for the
consumer, whose build reads it from `--archives` as the dependency's own
build did. It is renamed at the consumer's link (ffi-F4, ffi-F9). There they are renamed after the C names the
dependency's objects, the `--link` files, define with its stamped prefix:
exactly the names its own build renamed, its glue's among them, which its
archive's members use to reach the package's own C. Only the archives and
its `system` libraries reach the link.

---

## 5. Folding through C

**ffi-F16. Stage 5 evaluates C by interpreting its LLVM IR.** `lib/optimize/c_eval.ml`
runs a function of a package's C module, before LLVM has optimized it, with
the target's data layout. It is a second evaluator beside `eval.ml`, for a
second language: `eval.ml` models a Zane program's meaning and never where
its bytes are (opt-O5), and C can tell where its bytes are, so `c_eval.ml`
models memory as bytes.

The module is the module an optimized build links (ffi-F13): every package's C
of the program, and each dependency's retained C where its hashes match,
built before stage 5 runs and kept for codegen. `lib/optimize/c_ir_stubs.cpp`
writes out each function and global the evaluator reaches, once, as text
`c_ir.ml` reads, with every offset already computed from the data layout:
a `getelementptr` as a base, a constant offset and a scale for each
variable index, a struct field at its offset, and a `byval` argument's
size. A `dead_on_return` argument, which LLVM gives a large aggregate an
ABI such as AArch64's passes by the address of a copy the caller makes,
is copied for the call as a `byval` one is, so the callee's parameter ends
when it returns. Clang 21 marks none, so on AArch64 the evaluator sees that
copy as the caller's, which outlives the call. A math function a target compiles to an intrinsic,
as macOS's `llvm.sin` for `sin`, is the call it stands for. A function
that is only declared, or that the linker may replace, has no body
there.

Each fold's C starts from the state a run of the program starts its Zane
code in: the module's globals made from their initializers as the fold
first reaches each, and its constructors, the functions
`llvm.global_ctors` lists, run by priority when the fold first calls into
C. A constructor that stops stops every call into C of that fold, since
no state it leaves is the state the running program has. A variable that is
`thread_local` stops the fold, since each thread has its own, and so do
calls nested more than 2,000 deep.

- **Memory** is a set of allocations, each a byte array with a size, an
  alignment and a record of which bytes have been written: one per
  `alloca`, one per global the module defines, made from its initializer,
  and one per `malloc`, `calloc` or `realloc`. A pointer is an allocation
  and an offset into it, and arithmetic on it keeps the allocation, so a
  pointer is never confused with an integer that happens to equal it. A
  `ptrtoint` gives an **address-derived integer**: it keeps the allocation
  and offset it came from, and arithmetic on it keeps them too. One
  narrower than a pointer, from a `ptrtoint` to a smaller integer or a
  `trunc`, stops the fold, since the bits it drops are the running
  address's and the evaluator has none to drop. An
  `inttoptr` of one gives the pointer back, and two derived from one
  allocation compare and subtract as their offsets do. An `and` with a
  mask below the allocation's alignment, as a test of alignment is, gives
  the offset's bits, which are the running address's too. Anything else that
  would let the address's number matter stops the fold: returning one,
  storing it where the Zane side reads it, comparing ones from two
  allocations, or branching, hashing or dividing on one. Where a program's
  allocations land is a fact of the running process, so no folded value
  may depend on it.
- **Instructions** are evaluated with LLVM's own meaning, and with the
  target's sizes: integer arithmetic at its width, with `nsw` and `nuw`
  overflow giving poison; IEEE float arithmetic as `eval.ml` does it, except
  for a NaN's bits. `eval.ml` makes every NaN one canonical NaN, which no
  Zane program can tell apart (opt-O5), but C can read a float's bytes. So a NaN
  that C arithmetic makes is a NaN of unknown bits: computing with it
  folds, and reading its representation, by a `bitcast`, by loading its
  bytes as an integer, or by copying them where they are read so, stops the
  fold, since its sign and payload are the target machine's. A NaN written
  as bits, as a constant or by storing an integer, keeps the bits it was
  written with. A float instruction carrying any fast-math flag
  (`contract`, `reassoc`, `nnan`, `ninf`, `nsz`, `arcp`, `afn`) stops the
  fold: a `#pragma` in the source can set one despite ffi-F2's flags, and the
  optimized module may then fuse or reorder what the fold computed step by
  step; `getelementptr`
  with the target's offsets; `load` and `store`, except a `volatile` or
  atomic one, which stops the fold, as a `volatile` `memcpy`, `memmove` or
  `memset`, an `atomicrmw`, a `cmpxchg` and a `fence` do: a volatile access
  is one the program makes at run time, and an atomic one exists to be seen
  by another thread, which the fold cannot see;
  `phi`, `select`, `br`, `switch`; vectors elementwise; and the intrinsics clang emits with its LLVM passes disabled
  (`memcpy`, `memmove`, `memset`, the overflow, bit-count, funnel-shift,
  `abs`, `smin`/`smax` families, the exact float functions, `lifetime`,
  which does nothing, and `assume`, whose condition is evaluated: a false or
  poison one is undefined behavior and stops the fold, as the next item
  explains, since the optimized module may treat that path as unreachable).
- **Calls** to a function the module defines are evaluated. A call to a
  function it only declares is evaluated when it is one of the C library's
  functions whose meaning is exact, which `c_eval.ml` models: `memcpy`,
  `memmove`, `memset`, `memcmp`, `memchr`, `strlen`, `strcmp`, `strncmp`,
  `malloc`, `calloc`, `realloc`, `free`, `abs`, `labs`, `llabs`. Any other is
  unknown, so the fold stops there, which is what keeps `sin` and its kin to
  the run time, as the Zane approximate functions are kept (opt-O3).

  Two of these give less than an exact value, and are modelled by the C
  standard's guarantee. `memcmp`, `strcmp` and `strncmp` guarantee only the sign of their
  result, so the evaluator's result is a **sign-only** integer: comparing it
  with zero folds, and anything else that would read its value (returning
  it, storing it where Zane reads it, arithmetic on it) stops the fold.
  `malloc`, `calloc` and `realloc` of a size of zero may or may not give a
  null pointer, so a fold that makes one stops. An allocation of any other
  size succeeds at compile time while it fits the budget (ffi-F19). A run that
  runs out of memory there is a run the program could have had and did not,
  as a spawned call's order is one of the orders it could have had (opt-O8):
  the folded program computes what a run with the memory it needed
  computes, and a Zane program out of memory stops anyway
  ([`lowering.md`](lowering.md) §9). A `malloc` allocation's bytes start
  unwritten, so reading one before it is written stops the fold (next
  item); a `calloc` allocation's start written as zero, as C requires; and
  `realloc` keeps the written state of the bytes it carries over and leaves
  any it adds unwritten. A `calloc` whose count times size overflows
  `size_t` gives null, as every C library does for it, and the fold goes on
  with that null.
- **Undefined behavior stops the fold.** A read of a byte never written, an
  access outside an allocation or through a freed one, poison reaching a
  branch, a store or a call, a misaligned access, and a division by zero
  each stop evaluation and leave the call to run time, as an index out of
  range does in `eval.ml` (opt-O6). C code with undefined behavior has no
  meaning the spec defines, so leaving it to run is never wrong, and folding
  it might be.

  A load of an integer some of whose bytes were written is no such read.
  AArch64 returns a struct of 16 bytes or fewer in integer registers, so
  the callee loads whole words from a temporary whose padding bytes it
  never wrote. The load gives a **partly written** integer, which records
  the bytes it read and which of them were written. Storing it writes those
  bytes and leaves the others unwritten. Anything else done with it stops
  the fold. The caller then reads the struct's fields, all written, and the
  call folds as it does on x86-64.

The IR evaluated is the IR the program runs, before the pipeline has
optimized it. Code without undefined behavior behaves the same before and
after optimization, and ffi-F2's fixed flags take away the two freedoms that
would let a float result differ between them: contraction into a fused
operation and reassociation. So a folded call gives what the run would
(`ffi.md` §5.4).

**ffi-F17. A foreign call is classed by its signature.** The table of
[`optimization.md`](optimization.md) opt-O3 gains a row:

| Foreign call | Class |
|---|---|
| touching no capability, its C body in the build | computed, by `c_eval.ml` |
| touching no capability, its C in an archive or a system library | input |
| reading a capability | input |
| writing a capability | input, and left in place |

A write through a capability is not replayed the way a `print` is (opt-O4): the
evaluator cannot know what C would have written, so the call stays where it
is, and nothing after it that depends on its result folds.

Each thunk in the CGT (`Foreign.t`) records whether it reaches a capability:
a foreign verb's when its signature reads or writes one, a context's fields
included (ffi-F7), and a handle
type's free and set thunks when the handle is an outside one. A fold
reaching one stops. One whose C is in an archive or a system library
reaches a function the module only declares, which stops it as ffi-F16 says.

**ffi-F18. Values cross between the evaluators in the target's C layout.** When
a Zane fold reaches a `Foreign_call`, its arguments are known values of
`eval.ml`; `c_eval.ml` writes each into an allocation of its own laid out as
ffi-F10's slots are, padding bytes zero as there, runs the thunk, and reads the result back into an `eval.ml`
value. A function value C calls while it runs is run by `eval.ml` through
`C_cross.adapter`, which rebuilds each struct argument from C's order in
Zane's and the result back in C's, as the adapter does at run time (ffi-F11). A view into a string, array or list is a read-only allocation
holding a copy of its bytes, and a store into it stops the fold. `eval.ml`
models a value and not where it is stored (opt-O5), so whether two views share
storage at run time is unknown: two arguments from one variable do, two
equal strings from different variables do not. A view's allocation is
therefore marked as standing for storage of unknown identity, and comparing
or subtracting a pointer into it with one into another allocation stops the
fold (`ffi.md` §5.4's first exclusion). So does comparing the pointer of an
empty view with null, since an empty string or list may hold a null block
or a block it once used. Pointers into two allocations that
C made compare unequal, as C gives them, except where either allocation is a
global marked `unnamed_addr` or `local_unnamed_addr`, such as a string
literal, which the optimizer or the linker may merge with an equal one, or
where either points one past its allocation's end, which C lets equal the
start of the object laid out next. Such a comparison stops the fold.

A data handle made during a fold is an allocation of `c_eval.ml`'s,
which the handle's `eval.ml` value names. A fold that ends with such a
handle alive in a known local does not fold, as one that gives a lent
address does not (opt-O6): a C allocation has no CGT form, so it cannot be
written back as code (opt-O7). Released within the fold, by the evaluator's model of the handle's
`.end`, it folds. The evaluator models ffi-F12's run-time rules: each handle a
fold makes takes the next stamp of a count the fold keeps, a scope's drain
ends the handles its held slots hold, an overwrite ends the old value's
handles or, in a settled place, calls the set thunk with the old and the
incoming object, and the thunks a drain or an overwrite calls run by
descending stamp. A handle ended is nulled, as the runtime leaves it.

A C call to a function value's C entry (ffi-F11) is evaluated by `eval.ml`, with
the arguments read from C memory, so a C sort with a Zane comparison folds.

**ffi-F19. C evaluation spends the fold's budget.** Each instruction is a step,
and work that grows with a size, a `memcpy` or a `memset`, costs a step for
each 64 bytes, as opt-O6 counts it. The limits of opt-O6 hold across both
evaluators, so a fold that calls C cannot run longer than one that does not.

---

## 6. Exports and dynamic libraries

**ffi-F20. An exported lambda is a C entry under its C name.** A package-scope
lambda-variable followed by `export "cName";` (`packages.md` §8.2) is a
lambda constant like any other in the TST, whose `Constant` records the
C name. Pass 5 checks its signature against the function values C may
call (`Tst.Check.Exports.check_lambda`, using the same tests of
parameter and result types as `ffi.md` §3.6, `Foreign_decls.function_param`
and `function_result`, or the C-held objects of ffi-F22): no abort type, a
subject only of a type whose objects C may hold, and a C identifier for
the exported symbol, the string after `export`. The program's `exports` lists the exported
lambdas the build gives C symbols: the root's own and those of the
libraries its export lines name, each C name once (§8.2), and none in a
build without a root, where an exported lambda stays an ordinary lambda
constant.

Lowering lifts each listed lambda, which roots it whether or not any code
calls it, and so gives it ffi-F11's adapter and C entry, with ffi-F22's shapes
for C-held objects (`Lower_foreign.export_signature`); the CGT's `exports`
pairs the lifted symbol with the C name. The object's callbacks glue then
defines one more C function per export, under its C name, with the C
entry's body: it calls the lambda's adapter, which makes a context for a
thread that has none (ffi-F11). The glue keeps those names when the package is
renamed (ffi-F9), as it keeps its thunks'. The entries the program calls
itself are hidden; an export is of default visibility, or `dllexport` on
COFF. An exported lambda of a stamped dependency is defined in that
dependency's object, whose adapter the root's glue calls, so the export
works whether the library is a package of the project or a dependency
linked as an object.

An exported lambda has entry-point rights in every build (`packages.md`
§8.4): pass 5 checks its body as it checks `main`'s, with its capability
parameters writable (`Entry_points`, `Entry_bodies`). A wrapper parameter
is a type with exactly one capability constructor
([`effects.md`](https://github.com/zane-lang/spec/blob/bfb2e88/spec/effects.md) §6.1). The body first declares
it as a local, made by a call of that constructor with the instance of each
capability type it takes. The call is built typed and is not resolved, since
the type's other constructors, or another package's, could accept the same
arguments. The parameter resolves to every capability type the constructor
takes: the start-up function of each is called, once per build, and an
exported lambda is called only by an entry point that holds them all
(`Exports.check_name`). Several parameters may resolve to one capability
type, and each reaches its one instance. A name that resolves to an exported
lambda in a package that is not the root is an error where it is
resolved (`Name_values.constant_ref`), so a library calls none, its own
included, and passes none on as a function value.

**ffi-F21. A plugin package builds into a dynamic library.** A root without
`main` is a plugin's when it carries an export line or declares an
exported lambda (`Driver.root_kind`), and `--library OUT` builds it into
the dynamic library at the path `OUT`, whose extension (`.so`, `.dylib`,
`.dll` or `.wasm`) the caller chooses; a
program's root builds with `--build`, and each refuses the other's root.
Lowering a plugin starts from its exports and has no entry, so no start
function makes the package constants first: each constant's function
makes it at its first read (`lowering.md` low-L16), on whatever thread the
host calls from. A plugin's program is never `exclusive`, since a host may
call its exports from several threads at once (`concurrency.md` §4.7).

`Build.dynamic_library` links the module as a shared library with the
runtime compiled with `-DZANE_LIBRARY` (`Build.library_flags`). That
runtime has no C `main`: `runtime/main.c`'s constructor runs as the host
loads the file, once per loaded file, and makes the console, the regions,
the program's own scope and the constants' region in a context no thread
runs, with `arguments` empty, since a host passes no command line
(`packages.md` §8.1). Each host call runs in a context the adapter makes
for it, as ffi-F11's call on a thread C started does, and writes out what it
printed before it returns (`zane_callback_detach`). An export's C function
sets `zane_host_call` around its call of the adapter, so the runtime takes
that context from a pool of host contexts whose range is `fixed-region`,
the main context's size, rather than `spawned-fixed-region` (`memory.md`
§3.7, `zane_host_context_new`); a host call that nests too deep stops the
program, and with it the host's process. Every stop in a library ends the
process at once (`packages.md` §6.3): `zane_stops` (`runtime/main.c`), which
an index out of range, a null handle, a cycle of constants and a publish
outside its pool call, writes out what the library printed and its
message, then ends the process with status 1 by `_exit`, or by
`TerminateProcess` on Windows, as the fault path's stop does
(`runtime/region.c`). A program's stop ends it by `exit`, which runs the
`atexit` handlers and library destructors; a fault, a full region or
stack, ends even a program by `_exit` or `TerminateProcess` and runs
neither. In a library `exit` would run the library's own destructor, whose
join of the pool's threads waits for calls still running there, and each
other library's destructor too, and on Windows a destructor whose flush waits for a mutex a thread
`ExitProcess` ended may hold. So a stop writes out the stopping library's
output and nothing else: what the host's C library buffers and what
another Zane library buffers are lost, as `packages.md` §6.3 states. A fault's stop
writes the library's output only where `zane_flush_output_in_fault` can
without blocking: a pipe's output is dropped on Windows and on systems
other than Linux. Everything a call
printed has reached the library's output when the host gets the call's
result. That flush covers only this library's buffer: the order against
the host's own buffered output, or another library's, is the host's to
keep. The constructor keeps the library loaded until the process ends,
whatever the host unloads: Windows pins the module, and the other systems
mark it `RTLD_NODELETE` (macOS never unloads a library with thread-local
variables in any case). A pool thread may still run the library's code,
other code may have saved the library's fault handler as the previous
handler it passes faults on to, and the runtime's regions and buffers stay with it,
so none of them outlives the code. A later load of the same file reaches
the same runtime. As the process ends, a destructor joins the pool's
threads, except on Windows, which has ended them already and holds the
loader lock that a thread needs to end, and then writes out the rest of
the output.

Two Zane libraries in one host each have a runtime of their own, and
share no runtime state. So nothing of either is reached from outside it
but its exports and the C names it offers (ffi-F9): the runtime is compiled with
`-fvisibility=hidden`, codegen hides every definition of the Zane code
before the C is linked in (`Build.hide_definitions`), and an ELF library
links with `-Bsymbolic`, so its references to its own definitions bind to
them even when another library offers the same name, as two copies of
one release do, or when the host defines the name of one it offers. Mach-O's two-level namespace and a DLL's imports bind
them so already. On ELF the runtime is position-independent.

A library looks its thread's variables up through the C library, as a C
compiler has a shared library do by default: the runtime is compiled without
a model of its own, and the Zane code reads the runtime's variables the same
way (`Walks.runtime_thread_variable`). A program reads them at a fixed offset
from the thread's pointer. For a library that `dlopen` loads, a fixed offset
comes out of the static thread-local storage, a small reserve of the C
library that every library of the process shares, graphics drivers included.
A linker marks a library that takes from it with `STATIC_TLS`. The reserve
of glibc 2.39 held four plugins that draw with tessera, and `dlopen` refused
the fifth. A library's Zane code declares the runtime's variables hidden,
since the library defines them itself, so LLVM looks the library's block up
once for several reads. An archive that a package's `package.coda` names keeps the
model it was compiled with, and may still take from the reserve.

The lookup made the gain plugin of clap about 0.1 microseconds slower for a
block of 64 samples with eight events on x86-64, by the median of 323 runs:
2.73 microseconds instead of 2.65. A block without events took the same time,
1.5 microseconds. Such a block lasts 1333 microseconds at 48 kHz. x86-64's other way to look
a variable up, TLS descriptors (`-mtls-dialect=gnu2`), took the same time.
A glibc without the fix for its
[bug 31372](https://sourceware.org/bugzilla/show_bug.cgi?id=31372) can lose
the vector registers of the caller there, which hold samples, so the library
uses none. On ARM64 descriptors are the C compiler's default, and LLVM's.

The C library may allocate the library's block when a thread first reads a
variable of it. A new thread's first block of samples took 7.4 microseconds,
and 5.5 with a fixed offset. The runtime itself allocates in that call too, for
the thread's context, so a host's audio thread may allocate in its first call
of each library, and the compiler does nothing about it.

The runtime's fault handler reads no thread-local variable for that reason.
It runs for every fault in the process, also on threads that never called the
library, before it passes the fault on to the handler that was there before.
A host's thread that faults inside `malloc` holds the lock an allocation would
wait for, and the host would hang instead of ending with its own report of the
crash. The handler finds what it needs of its thread in a list instead, by
`pthread_self` (`zane_own_record`, `runtime/region.c`).

A C module is emitted without the "PIE Level" flag clang sets for an
executable, in a library's object and a source holding assembly too, since a
plugin may link either: with the flag, LLVM reads a thread-local variable
of the module's own in the local-exec model.
A release bundles the library runtime beside the program's
(`Build.bundle_runtime`).

For WebAssembly the dynamic library is a component (`lowering.md` §7), whose
host calls the functions that the app's interface declares. The package whose C
defines or calls those functions gives the interface in a constant:

```c
__attribute__((used, section("component-type:clock"))) static const unsigned char interface[] = {
```

Its bytes are the encoding of a WIT world that `wasm-tools` and `wit-bindgen`
write, and `dev/wasm/component-type` generates the C file from a `.wit` file.
`Wasm_link.place_interfaces` moves each such constant out of the app's memory
into a custom section of the same name, where `wasm-tools` finds it. Several packages
of one app may each give an interface, and the component has all of them. A build
without any is an error. The package's C follows the component model's calling
convention: it names an imported function with the attributes `import_module` and
`import_name`, and an exported one with `export_name`.

**ffi-F22. C holds an object in a top-level scope of its own.** An exported
lambda may pass C-held objects (`packages.md` §8.5): objects of a
reference type that is no foreign handle (`Foreign_decls.c_held`). Pass 5
checks the signature rules (`Exports.check_lambda`): a `^T` result makes
an object, a `T` parameter or a `this T` subject borrows one, a
`this T mut` subject borrows one mutably, and a `^T` parameter ends one.
A lambda whose subject is `this T mut` takes no other parameter through
which a `T` is reachable (`concurrency.md` §4.7), since C may pass one
pointer twice, and only such a lambda returns a value whose lists C reads
as `zane_span` views: a list, or a C-compatible value type that holds one. The moves analysis keeps a body from moving a `^T`
parameter that ends an object (`Moves.move_roaming`), so the object always
dies with the lambda's scope.

C holds each object as a pointer to the object's bytes, and the export's
C function passes that pointer to the adapter, which ffi-F11 builds with one
more shape, `Callback.Held`, and `runtime/held.c` keeps the object's
scope:

- For a `^T` result, the adapter calls the lambda, asks
  `zane_c_held_new` for a block of the result's size in a new top-level
  scope, writes the result there, and moves the blocks the result owns
  into that scope (`zane_c_held_settle`). C gets the block's address. The
  scope nests in no other, since a host makes and ends objects in any
  order. Its depth is `ZANE_ISLAND_DEPTH`, a spawned call's subject
  region's depth, which outlives no scope, and it has a context of its own
  that has no range. The block is the scope's first,
  so the chunk map finds the scope from C's pointer.
- For a borrowed `T` parameter or a subject, the adapter passes C's
  pointer on: a borrowed reference type passes the address of its place
  (`lowering.md` low-L6), and the object's bytes are that place. A write
  through a `this T mut` subject is an ordinary `mut` method's write, and
  the blocks it makes arrive in the object's scope, which is the region
  of the slot they are written to. The subject of a *shared* type, below,
  is a copy instead when the type owns no foreign handle.
- For a `^T` parameter, the adapter passes the value read through C's
  pointer, which the lambda holds in its body's arena as any `^T`
  parameter, so the body's drain ends it. Once the adapter's scope has
  drained, `zane_c_held_end` drains the object's scope and gives its
  memory back whole. With checked drains, a block the object's value did
  not give back stops the program.
- A value whose lists C reads as views, a list or a struct that holds
  one, that a `this T mut` subject's lambda returns moves into the
  subject's scope (`zane_c_held_lend`), which keeps the value. C gets a
  list of scalars, or of structs laid out alike, as the handle's first two
  words: the glue reads the handle the adapter writes and returns a
  `struct __zane_view`. Any other such value the C entry converts by its
  plan into the C type it returns, as a thunk converts an argument
  (ffi-F10), and hands the chain of blocks it took to
  `zane_c_held_keep`, which keeps them with the subject. The next call
  that borrows that object mutably as its subject, or that ends it, first
  ends every value the calls before it lent and frees the blocks kept for
  them (`zane_c_held_renew`), so a view stays valid until then.

The host rule (`concurrency.md` §4.7) lets a host run one call that
borrows an object mutably beside any number that borrow it read-only. A
host never runs a call that takes the object's owner as `^T` beside any
other call on the object: that call ends the object
(`zane_c_held_end`), which drains its scope and frees the block a
concurrent call would still read, so the runtime does not guard against
it.
Lowering marks a C-held type *shared* when some export of the build
borrows it read-only and some has it as a `this T mut` subject
(`Program.c_held_shared`). A build of a library's object lowers without
the program's other exports, so it takes every C-held type as shared. For a shared
type:

- The writer works on a copy. The adapter deep-copies the object into a
  slot of the call's scope, so a block the lambda stores through its
  subject arrives in that scope and outlives the lambda's own scopes. The
  adapter passes the copy as the subject, and once the lambda has
  returned writes it back (`zane_c_held_write`): the copy's blocks move
  into the object's scope, and its bytes replace the object's in one
  publishing store under the count spawned write-backs use
  (`zane_publish`, `lowering.md` §9). A reader therefore sees the old
  value or the new value.
- Readers take snapshots. Each reference type the shared type holds
  inline, itself included, is a place written back into
  (`Program.c_held_written`, `st.written_back`), so a read of a value
  member through an owner of one of those types is a snapshot
  (`Type_layout.snapshots`), retried when a write-back ran meanwhile. An
  element of a list there is indexed through a snapshot of the list's
  handle, so its block and its count are of one value (`lowering.md` §9,
  "Snapshots"); a write-back never changes a block it has published, since
  the writer changed its copy's.
- Replaced values are reclaimed in epochs. The value a write-back replaces
  still owns its blocks, and a reader may be following them. A reader's
  adapter counts the call in the object's current epoch for its whole run
  (`zane_c_held_enter`, `zane_c_held_leave`), and a write-back keeps the
  value it replaces on the current epoch's list. When no reader is counted
  in the epoch before, which no new reader enters, the write-back frees
  that epoch's list and advances the epoch, whose list and counter it
  reuses are then empty; otherwise it leaves the epoch as it is, and a
  later write-back frees the older list. A writer never waits, and ending
  the object frees both lists. A worker pool's state and elements are
  reclaimed by the same code (`zane_epochs`, `runtime/snapshot.c`).

A shared type that owns a foreign handle, inline or in a block it owns,
is *serialized* instead (`Layout.holds_handle`). A copy would share
each handle's C object, so a foreign `mut` call or a replaced handle in
the writer's copy would reach the C object that readers use. Reads and
writes of an outside handle's state are serialized (`concurrency.md`
§4.5), so the adapters of such a type take the object's reader/writer
lock around the call (`zane_c_held_lock`, `zane_c_held_unlock`): the
writer alone and in place, readers together, and neither copies, takes a
snapshot's retry, or counts itself in an epoch. The locks are states in
ffi-F23's table, and a call takes all of its objects' as one access, so two
calls that each lock two objects never wait on each other.

A type that is written but never borrowed read-only, or read but never
written, is not shared: its writer writes in place, and its readers count
themselves in no epoch. The one writer the host rule allows is the only
call that allocates in or frees into an object's scope, so no lock guards
it. A fold stops at an adapter with a C-held shape (`C_cross.shape_ty`),
since the object's scope lives across the host's calls, which only the
running program makes.

## 7. How it is tested

- `tests/ffi/` holds packages with C code, built for every target the
  codegen fixtures run on, plain and optimized, each held to one golden
  output: a pure C function called with a literal and with an argument, a
  data handle made, written, replaced through its setter and released (its
  releases counted by the C code), a struct holding a data handle and one
  made from it overwritten as a whole (the C code logging the order its
  setters run in), a capability read and write, a file
  opened, written and closed through a capability, a string returned from C, a list and
  an array lent to C, a C sort calling a Zane comparison, and a C library
  vendored by two versions of one package in one program, which defines
  a function, an alias of it and, on ELF targets, an indirect function,
  as an `archive` row's library built by the test rules for the target,
  beside a `system` row and a function in file-scope assembly that C calls
  and that jumps to a C function of another of its sources. The same
  program is linked against releases of its two packages too (ffi-F15): each
  built by `--object`, its objects and its file of hashes rewritten with a
  stamp as fetching rewrites them, and the program built against them,
  its archives renamed from the checkout at its link.
- A release's C retained (ffi-F13): a dependency's C linked as a release
  prints what it prints compiled in, and the optimized build still calls
  only what reaches a `static` counter or lets out a `static const`'s
  address, besides the code in its archives and assembled objects, a
  source holding assembly among them, while
  every thunk, a pure function, one reading a `static const` table and
  one reading what a constructor with external linkage counted, which
  runs once, are inlined. With hashes none of which match, every thunk is
  called. `tests/unit/` checks the retained copy rule by rule, the hash
  file read, written and rewritten, and the glue's thunk order.
- The `folding` fixture's `golden/folding.optimized.cgt` shows what folded:
  the literal checksum as a constant, the handle's whole life gone, the
  capability calls in place, the call reaching `sin` left as a call.
- The `hazard` fixture holds the hazard of `ffi.md` §5.5 as this compiler shows it. A
  call that reaches the C library's own outside state, such as `getenv`,
  never folds, since the C library has no body here (ffi-F16); what does fold
  is C state of the package's own. So the fixture declares with no
  capability a C function that returns the next value of a file-scope
  counter, and calls it three times with its result printed and once with
  its result unused. The test asserts the optimized build's output (each
  call folded from the counter's first value, 1, 1, 1, in
  `golden/hazard.optimized.out`) against what a plain build prints (1, 2,
  3), so a change that stops folding such calls is a decision, not an
  accident.
- `tests/unit/` checks `c_eval.ml` instruction by instruction against the
  same IR compiled and run, a constructor's state among it; its
  undefined-behavior, `volatile`, atomic, fast-math and thread-local
  stops, the view-identity stop, the modelled C library functions, the
  budget, and a constructor that stops stopping every call.
- The interface check's errors each have a fixture: a missing symbol, a
  wrong count, a type of another size on one target only (a typedef that is
  `long long` on Linux and `int` on `x86_64-windows-gnu`), `long`, whose size differs
  between targets,
  a handle whose `const` qualification differs from C's as a subject, a
  parameter or a result, a
  `struct` laid out differently, a fixed flag a `define` tries to change, an
  overwrite of a settled handle without a setter, an outside handle passed
  to a verb that is no method on a capability, a `!` call on an outside
  handle where its capability may not be written, a `#handle` without
  `free`, an `#extern` naming a missing global, a `_Thread_local` one, or a
  start-up function no header declares with the right type, a package whose C places a global in a section
  named `plugins`, one whose archive member or file-scope assembly places
  data in a linker set, an archive member and a source each exporting a
  function it defines through a linker directive, one naming in a directive a function another
  member defines, one defining a Mach-O symbol no C name
  renames, and a `system` row naming a library the
  linker cannot find.
- `fixtures/plugin`, a plugin package (ffi-F20, ffi-F21), is built into a dynamic
  library unoptimized and optimized, and its C host `host.c` loads both at
  once and calls their exports, from its own thread and from four it
  starts (`golden/plugin.plugin.out`): each library prints through its
  own console, counts in its own C state, reads a constant made at the
  first call, gets no arguments, and offers its root's C function
  `plugin_entry` under that name, which calls an export of the library
  its export line names, but no export of a library no line names and no
  symbol of the runtime. `fixtures/pluginHeld`'s host makes two C-held
  objects (ffi-F22), writes and reads them through subjects and parameters,
  reads the list one of them lends as a view across a later write, has
  each store a new list, one from its lambda's body and one from a block
  nested in it, and ends both, the second-made first, in both libraries, with drains checked
  and not; then one thread adds to a third object while another checks,
  through a read-only export, that the list it reads is always a whole
  earlier value, which a block freed under a reader would break.
  `fixtures/pluginLocked`'s host bumps a foreign handle's C object
  through a `this T mut` export on one thread while another reads it, and
  no read lands mid-bump.
  `fixtures/serialized` and `fixtures/serializedCallbacks` run conflicting
  accesses to one state at once (ffi-F23). Each access stays in C until
  another joins it or 200 ms pass, and C counts those that overlap a
  conflicting one, so an access that nothing serializes is counted
  whatever the scheduler does. `fixtures/pluginSerialized` does so from two
  threads of a host, and has a loop's callback need an object whose own call
  waits for the loop. `tests/runtime/filesystem.c` holds the filesystem's
  calls to the same rule through a named pipe, whose open blocks until the
  test opens its other end. `tests/runtime/turns.c` builds a circle of waits
  beside calls that are not on it, one step at a time, and
  `tests/runtime/accesses.c` nests accesses at random, where no two that
  conflict may touch their state at once.
  `fixtures/heldSnapshot`'s `heldSnapshot.cgt` holds the writer's copy and
  write-back, a reader's epoch count, and its element read through a
  snapshot of the list's handle. `fixtures/pluginDepth`'s host nests one call's frames past
  `spawned-fixed-region` and then past `fixed-region`, which stops the
  host (ffi-F21). `fixtures/pluginStop`'s host keeps the library's pool
  busy with two spawned calls that sleep in C and, once an export reports
  that both have started, indexes past an array's end on another thread: the process ends at once with the stop's
  message, before either spawned call returns and without running the
  host's `atexit` handler, which would print a line (ffi-F21). `fixtures/testHost` is a test package whose C
  calls the exports and the C of a library its export line names, and its own
  exports. `fixtures/pluginExported`'s host finds the C of a library an export
  line names by its C names, compiled with the plugin and from a release, and
  `fixtures/reject/exportedNames` defines one C name in two such packages (ffi-F9).
  `fixtures/contexts` passes a generic reference struct holding a value
  type of a string and a list as the context of a `mut` method, whose
  function values write it through `this T mut`, and of a read-only one
  whose C declares the context `const void *`, a `ListRef` as a context,
  and a C-compatible value as an ordinary parameter;
  `fixtures/pluginContexts` exports a lambda with a `this T mut` subject
  and passes the same lambda to a foreign method as a context's callback;
  `fixtures/reject/contexts` holds §3.8's refusals.
  `fixtures/genericContexts` passes `Running[I64]` and `Running[String]`
  to one foreign method generic over its context, and uses two instances
  of a parameterized package whose foreign method's context holds the
  package's parameter; `fixtures/packageInstances` uses the foreign capability
  of a parameterized package through two instances, which reach one C global;
  `fixtures/reject/genericContexts` refuses a type
  parameter as a parameter's type, as a result and as a function value's
  parameter, and a package parameter passed to C by value, bare and
  through an alias.
  `fixtures/structSpans` passes C a list of structs Zane lays out
  otherwise than C, which C finds with zero padding, a list of structs
  laid out alike, lent in place, a struct holding a list, a struct
  holding lists of bytes, of such structs and of events, and a struct
  holding a list of itself; C passes function values the same in its own
  layout. `fixtures/pluginSpans`'s host passes exports a struct holding a
  list and a list of structs, and reads back a list of structs and a
  struct holding a list that a `this T mut` export lends, across a later
  write. `fixtures/reject/structSpans` holds the refusals: a struct
  holding a list as a result, of a foreign verb or of a function value, a
  list field C declares as no `zane_span`, and an array of structs.
  `tests/semantics/` holds the rules (`typing.exports.err`,
  `project.plugin*`, `project.program-library.err`).

---

## 8. The order it is built in

1. Reading `package.coda` and filtering its rows by target (ffi-F5), then the clang
   front end in process, with the C compiler's include directories kept in
   the cache, compiling a C file with the package's `include` and `define`
   rows to a module of the compiler's context (ffi-F1, ffi-F2, ffi-F3).
2. The interface table from the AST (ffi-F6).
3. Foreign verbs, handle types and foreign variables in the TST, with the
   interface check and the signature-given capability facts (ffi-F7).
4. The glue and its thunks, `Foreign_call` lowering and codegen, renaming and
   linking the package's C module, for scalar, string, array, list and value
   type arguments and results (ffi-F8, ffi-F9, ffi-F10, ffi-F13, ffi-F14).
5. Handles: free and set thunks, walks, null results (ffi-F12).
6. Function values as C functions, with their C entries in prefix data (ffi-F11).
7. `package.coda`'s `archive` and `system` rows, `--url-archives` and `--archives`
   (ffi-F4).
8. Release archives and dependencies' C, retained for inlining (ffi-F13, ffi-F15).
9. `c_eval.ml`, its classes in stage 5, and the crossing between the two
   evaluators (ffi-F16–ffi-F19).
10. Exported lambdas, export lines and dynamic libraries (ffi-F20, ffi-F21), then
    the objects C holds (ffi-F22).
11. The fixtures of §7 for each step as it lands, and an entry in
    [`optimizations.md`](../optimizations.md) for the cross-language
    inlining (ffi-F13) and the folding through C (ffi-F16).
