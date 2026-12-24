# Separate compilation: one object per package

> **Status: built through §5 step 7.** This page describes how the compiler builds
> one package into an object file of its own, so a library can ship prebuilt
> objects ([`dependencies.md`](https://github.com/zane-lang/spec/blob/main/spec/dependencies.md)
> §3.1) and a program can link against them. Each decision is numbered
> (**sep-C1**…). §5 lists the order they are built in, and §6 the questions still
> open. The targets these objects are built for, and how well each is
> supported, are [`platforms.md`](platforms.md)'s.

A dependency reaches a build in two forms. Its **source** is the verified
checkout in the package cache (`dependencies.md` §7), and its **objects** are
the objects its release archive carries, with every symbol it defines spelled
with the `!` placeholder that fetching rewrites (`dependencies.md` §6.1). The
compiler reads the first and links the second: it type-checks a package
against its dependencies' source, and generates code for that package alone.
A release's objects are laid out for programs, so a plugin links objects
compiled from the source instead (sep-C3).

---

## 1. What one compilation reads and writes

**sep-C1. A compilation generates code for its first package and every package
that shares its stamp.** The first `--package` comes first, and the others
are its dependencies, direct and transitive. Every package the build reaches
(sep-C13) is loaded and checked, since the first package's types and calls
name theirs. The packages whose stamp is the first package's, or that are
unstamped with it, are the project being compiled: its library packages and,
in a program's build, the program package (`packages.md` §2.1). A library's
build writes an object for each of them (sep-C3). A package with another stamp (sep-C6) is a
dependency that arrives as prebuilt objects, so lowering and codegen emit
nothing it declares: only what the project's own packages declare, plus the
generic instances they need (sep-C4). Every build also retains reachable
dependency bodies for inlining and folding alone (sep-C12); their ordinary definitions
still belong to the dependency objects. With no stamps at all, that is the whole
program in one module.

In a program's or a plugin's build the first package is the root, whose
`main` is the build's entry point. A library's build, given
`--no-root`, has no root at all (`packages.md` §6.1), so it has no `main`,
and none of its
exported lambdas gets a C symbol: the build that names the library in an
export line defines that symbol, calling the adapter the library's object
defines ([`ffi.md`](ffi.md) ffi-F20), and gives the library's C its C names
back (ffi-F9).

**sep-C2. A dependency is read from source.** The compiler type-checks against a
dependency's source, the same `.zn` files its objects were built from at the
pinned commit, rather than against an interface file. So nothing besides the
source and the objects needs publishing, and nothing new needs versioning
with the compiler. The cost is that every build parses and checks every
package it reaches (sep-C13); caching that is left to measurement (§6).

**sep-C3. `--object OUT` writes an object file for each of the project's
packages.** With `--no-root`, `OUT` holds the first package, and
`STEM.PATH.o` beside it holds each other library package the project
compiles (sep-C1), subpackages and `_`-prefixed packages included
(`dependencies.md` §3.1). `STEM` is `OUT` without its extension, and PATH is
the package's path, such as `gui.opengl`. A program that reaches one package
of a library then links that package's object without the others' (sep-C7),
whose C may need libraries the program has not got. LLVM's linker for
Windows reports a missing symbol even in code that nothing calls, so one
object could not serve both.

Each object is lowered and optimized on its own (`Driver.led_by`), with the
project's other packages treated as dependencies are: their functions are
`Imported`, and their bodies and their C are there to inline (sep-C12,
[`ffi.md`](ffi.md) ffi-F13). Each defines a constant whose name is the package's
identity followed by `$%object`, or by `$%library` for an object laid out for
a dynamic library, which names the package the object holds to
`Driver.reached_objects`.

A program and a dynamic library lay out memory differently: a program stores
a reference as a 32-bit distance from its image and a list's handle in 16
bytes, and a dynamic library takes neither (`Cgt.Ref32.library`,
[`optimizations.md`](../optimizations.md)). An object is laid out for a
program unless `--for-library` is given, and only `--no-root` takes that
flag. `Driver.reached_objects` reads the layout from the constant, and refuses an
object laid out for the other kind of build, with a diagnostic naming the
file. A release holds objects for programs, so `zane` compiles a plugin's
dependencies from source.

`--object` is the library's counterpart to `--build`: no runtime and no
link, only the objects, and beside each the objects of its package's C
sources holding assembly, which cannot be renamed inside it, and the file of
its C modules' hashes
([`ffi.md`](ffi.md) ffi-F15). When a `comptime` call of the build read the
runtime's `arguments`, `--object` also writes an empty `STEM.arguments`
beside the object, `STEM` being `OUT` without its extension, and when none
did, it removes such a file an earlier build wrote there
([`comptime.md`](comptime.md) ct-K6). `zane` reads the marker to key its
cache of the object on the build's arguments. Only an entry point
receives the runtime (`effects.md` §6.6), so the object of a library's
build, given `--no-root`, carries the marker only when a marked call in
one of its exported lambdas reads them. `zanec` refuses an `OUT` whose extension is `.arguments` in any letter
case, since that object would be its own marker on a file system that
ignores case. A release whose objects
carry the marker is one `zane` compiles from source, so `--rewrite` (sep-C9)
is never given the marker.
`--build OUT` keeps its meaning, a linked executable, and for a root with
dependencies it compiles the root's object and links it with theirs (sep-C7).

**sep-C10. A package is known by its identity, and imports through its own
keys.** A package's identity is its path within its project's `lib/`, after
its stamp when it has one: `v1.0.1%3f9a1c02b7e4d6a8%math`, or
`v1.0.1%3f9a1c02b7e4d6a8%gui.opengl` for a subpackage, whose directory names
are joined by `.` (`dependencies.md` §6.1). The last part of the path is the
name its files declare (`packages.md` §2.2), and a part may begin with `_`
(§4.4). Two versions of one package have two
stamps, and two packages of one name have two identity hashes, so each is a
package of the build of its own, with types, verbs and symbols of its own
(`dependencies.md` §11). The driver gives a package its stamp in its
`--package`:

```text
--package v1.0.1%3f9a1c02b7e4d6a8%math=DIR
```

`--stamp PATH=STAMP` says the same for the one package whose path is
`PATH`.

Source imports a package by its import path (`packages.md` §3.1): a
package of its own project by its name, `import mesh`, and a dependency's
shelf by the key its project's manifest gives the dependency's library, `.`,
and the shelf's name, `import std.core`. Which packages a package may import
depends on where it lies in its project (§4.3), and only `zane` reads the
manifest that holds the keys. So each package resolves its imports through
keys the driver gives it, as the importing package, the import path and the
package it names:

```text
--import app:geo.geometry=v2.0%0123456789abcdef%geometry
--import v1.0%fedcba9876543210%atlas:geo.geometry=v1.0%0123456789abcdef%geometry
--import v1.0%0123456789abcdef%geometry:shapes=v1.0%0123456789abcdef%shapes
```

A path names the package; its members are spelled after the path's package
name, `geometry$Point`, so the library key never reaches a use site, and two
libraries' shelves of one name have distinct paths. A file that
imports both gives one of them an `as` alias, since one spelling naming two
packages is an error at the import (§3.4).

Once the driver gives any `--import`, every package imports through its
keys alone, and a package given none imports nothing: an import of a
package it was not given is an error stating that it may not import it, or,
for a dependency's shelf, that the package reaches no library under that
key, or that the library offers it no such shelf. A build
given no `--import` at all imports a package by its name, which then has to
name one package of the build, as in the test fixtures; a package name two packages
share is an error at the import, naming both, and a path with a library key
is an error, since such a build has no keys.

**sep-C13. A build holds only the packages it reaches.** `zane` gives a build
the packages of its dependencies, and the program may import only some. The build
starts from its root, or with `--no-root` from every package that shares the
first package's stamp, and takes in each package that an import or an export
line of a package it holds names (`Assembly.load_reached`). `zanec` reads no
file of any other package: its Zane is not checked, its C is not compiled,
and the link takes neither its objects (sep-C7) nor its archives and
`system` libraries. So a program that uses one package of a library needs
nothing that another package's C needs. `--compile-commands` holds every
package it is given, since an editor opens the files of each.

`--reached OUT` writes the identities of the packages that a build with the
same `--root`, `--package` and `--import` flags reaches, a line each, in the
order of the `--package` flags. It fails when a reached package's import or
export line names no package it is given, and `zane` then runs the build with
every package, whose diagnostic names the packages the library has. It reads their Zane files alone, so `zane`
runs it before any archive is there. A tier-0 build writes the same list to
`FILE.reached` itself ([`tiers.md`](tiers.md) tier-T14), so `zane run` runs
`--reached` only when an archive may have to be downloaded. `zane` then gives the build only those
packages, compiles for each dependency only those of its packages, and
downloads only their archives ([`ffi.md`](ffi.md) ffi-F4).

---

## 2. The symbols

**sep-C4. A generic instance is emitted where it is needed, and named by its home
package.** An instance belongs to the generic's home package and is named
there ([`generics.md`](generics.md)). A library's prebuilt objects cannot
hold the instances a consumer needs, since the library was built before the
consumer's types existed. So whichever object needs an instance emits it,
under the home package's name, with LLVM's `linkonce_odr` linkage: every
copy is the same code, and the linker keeps one. An instance the library
itself uses is in the library's objects, and a consumer that needs the same
instance emits a copy that merges with it.

A program links the package that declares each verb it calls, imported or
not. A call `T(...)` or `T.name(...)` searches the home packages of its
arguments' types ([types.md §3.11](https://github.com/zane-lang/spec/blob/6062dcd/spec/types.md)), and an
instance runs matches declared there. A value of such a type reaches the
caller only through imports, its own or those of a package it imports, and a
build holds every package reached that way (sep-C13), so the declaring
package is always in the build and its objects at the link.
`tests/objects/homes_test.py` links such a program from objects built apart.

A package constant of a library is shared the same way. Its function and
its two variables ([`lowering.md`](lowering.md) low-L16) are emitted in every
object that reads the constant, with `linkonce_odr` linkage, so one program
has one copy of each, and the constant is made once whichever object reads it
first. The library needs no initializer of its own: the program that links
it makes the constant before `main`, or when it is first read.

An instance of a parameterized package (`packages.md` §2.6) is shared the
same way, whole: each of its verbs, its lambda-variables and its constants is
emitted in every object that needs it, under the instance's name
([`symbols.md`](symbols.md)). The object of the library that declares the
package holds only the instances the library makes itself. A program's object
keeps an instance local when the program's own project declares the
parameterized package, since no other object can name that instance.
`tests/objects/instances_test.py` links a library and a program that make
the same instances, and counts one copy of each.

On ELF and COFF each copy sits in a COMDAT of its own name. A COFF linker
keeps one copy of a COMDAT and refuses a second plain definition as a
duplicate, so without one two objects that make the same instance would not
link. Mach-O has no COMDATs; its linker merges the copies as weak
definitions.

**sep-C5. Every symbol a library defines carries the `!` placeholder.** That
covers its public verbs, its `_`-private ones, its lambdas, and the generic
instances it emits, whatever package their arguments come from. Private
verbs need it as much as public ones: a public generic verb's instance,
emitted in a consumer's object (sep-C4), calls the library's private verbs, and
two versions of one library define the same private names. So the
placeholder marks what the library *defines*, and fetching rewrites all of
it to the version and identity hash (`dependencies.md` §6.1).

A type the library declares carries the placeholder too, wherever a symbol
names it: in a verb's parameters, and in a generic instance's arguments.
Two versions of one library lay out their types each in their own way, so an
instance of another package's generic at each version's type must have a
name of its own, or the linker would keep one copy for both (sep-C4):

```text
!math$length(this !math$Vec)   →   v1.0.1%3f9a1c02b7e4d6a8%math$length(this v1.0.1%3f9a1c02b7e4d6a8%math$Vec)
```

Every placeholder in a symbol is rewritten, wherever it stands. No other `!`
can stand in a symbol: no operator is spelled with one
([`operators.md`](https://github.com/zane-lang/spec/blob/main/spec/operators.md)
§5.2), and a mutating call's `!` is call syntax, not part of the verb's name
([`functions.md`](https://github.com/zane-lang/spec/blob/main/spec/functions.md)
§2.5). So the rewriter replaces every `!` it finds (sep-C9).

A program's root package defines no placeholder symbols: nothing links
against it.

**sep-C6. A reference to a dependency's symbol is written already stamped.** When
a package calls into its dependency `math`, the compiler writes the stamped
name, `v1.0.1%3f9a1c02b7e4d6a8%math$length(...)`, which is what `math`'s
rewritten objects define. So the compiler takes each dependency's stamp from
the driver:

```text
--package math=DIR --stamp math=v1.0.1%3f9a1c02b7e4d6a8%
```

`zane` computes the stamp: the pinned tag, `%`, the identity hash of the
package's URL, and `%` (`dependencies.md` §6.1). A dependency given no
`--stamp` is compiled into the same module as the root (sep-C1). Instances of a
dependency's generics (sep-C4) carry that dependency's stamp too.

A library's own packages are named with the `!` placeholder when they have
no stamp. Fetching rewrites the library's `!` placeholders and leaves the stamped names alone, which is what
`dependencies.md` §6.3 asks: a library's references to its own dependencies
are already versioned when it is built.

A library whose packages are given a stamp of their own is named with that
stamp instead of the placeholder. That is a dependency compiled from source
(`dependencies.md` §12.1): it is built for one version already known, so its
object comes out the way a rewritten release's would, and no rewriting is
needed.

---

## 3. Rewriting and linking

**sep-C7. A program links its root object, its dependencies' objects, and the
runtime.** `--build OUT` takes each dependency's rewritten objects with
`--link FILE`, leaves out each that holds packages of which the build reaches none
(`Driver.reached_objects`, sep-C13), and has `clang` link them with the
root's object and the runtime, as it links the runtime today. The program's
entry stays `zane_main` ([`lowering.md`](lowering.md) low-L16), so only the
root may declare it.

**sep-C8. Walk tables stay private to each object.** A type's walk table is read
only by the runtime, through the pointer its object passes, and its walks are
called only by that table and that object's code ([`symbols.md`](symbols.md)).
Each object that needs a type's walks makes its own, and nothing compares two
tables' addresses, so private copies cost a little code and need no shared
name.

**sep-C9. `zanec --rewrite STAMP INPUT OUTPUT` turns a library's placeholder into
its stamp.** Fetching runs it on each object a release archive carries
(`dependencies.md` §6.1), and on the file of C module hashes beside them,
whose packages it stamps ([`ffi.md`](ffi.md) ffi-F15). It is the compiler's step rather than `zane`'s
because the symbol spelling is the compiler's: the `zanec` that the project
pins rewrites objects that it or an earlier compiler of its major built, and a
major keeps its symbol spelling, so `zane` never has to know how any version
spells a symbol (§4).

The rewriter reads ELF, Mach-O and COFF objects, and edits a symbol table and
nothing else. A stamped name is longer than the placeholder, so the new names
cannot go where the old names are: they are added after the end of the string
table, and each renamed symbol points at its new name. Mach-O and COFF put
the string table last in the file, so it grows where it is; ELF does not, so
its table is copied to the end of the file first, and the old table stays
behind, unread. A COFF symbol holds a name of up to 8 bytes in its own
record, and a stamped name never fits there, so it moves to the string
table. A Mach-O indirect symbol, the alias `_alias = _target` defines,
names its target by a string-table offset in its value, so that name is
renamed as a symbol's is. Nothing else in the object moves, since
relocations, section groups and COMDATs name a symbol by its index. The
rewritten object defines exactly the symbols of an object built from source
with `--stamp`.

**sep-C11. `zanec --remap FROM TO INPUT OUTPUT` moves an object's references
from one version of a package to another.** Remapping collapses versions of
a package that its `version-pattern` says are interchangeable onto one
(`dependencies.md` §15), so an object built against a displaced version has
to name the chosen version instead: every symbol that starts with the stamp
`FROM` is renamed to start with `TO`, as in
`v6.2.9%3f9a1c02b7e4d6a8%math$vec` → `v6.3.4%3f9a1c02b7e4d6a8%math$vec`
(§15.6). The two stamps must share their identity hash, since remapping
moves a reference between versions of one package and never to another
package. A stamp counts only where it starts a package's name, so `v1.0%…%`
inside `xv1.0%…%` is left alone. It renames the symbol table the way sep-C9
does, and an instance the object made at a displaced version's types is
renamed with it, so it merges with the chosen version's copies (sep-C4).

**sep-C12. A caller can see a dependency's body without defining it.** The
checked source sep-C2 already loads contains the bodies at the pinned commit. In
every build, lowering retains each reachable ordinary dependency function as
`Available`, and follows what it calls, including private helpers and other
stamped dependencies. In an optimized build, stage 5 evaluates calls with
known inputs. Codegen gives LLVM these definitions with
`available_externally` linkage, which permits inlining and analysis but emits
no function definition in the caller's object. A call LLVM leaves behind uses
the original stamped symbol, and the dependency object still resolves it.
A call that passes a fresh argument to a value parameter the function only
copies calls a local copy of it, `<symbol>.taken`, defined in the caller's own
object ([`lowering.md`](lowering.md) §9), so the dependency object needs no
symbol for it.
Named lambda-variables use the same linkage; generic
instances and package constants retain sep-C4's shared definitions. The original
object may be optimized or unoptimized. Symbols still contain their full
package identity, so different versions' bodies cannot replace one another.

No bitcode or LTO plugin is needed: both optimizers use the already checked
source. The compiler and source pins in §4 are also the contract that makes
these body imports sound.

---

## 4. What a compilation must keep consistent

A consumer computes a dependency's layouts, its verbs' signatures and its
generic bodies from source, and links against objects built elsewhere. Those
match because they are built from the same source, pinned by commit, by
compilers of one major (`dependencies.md` §14). The project being built
names the compiler for its whole graph, and a dependency's `zane-version`
names the oldest compiler that builds it, which is the compiler that wrote
its release objects. Within a major, a compiler computes the layouts and
signatures an earlier compiler did and links the objects the earlier compiler wrote,
so a consumer built by a newer compiler agrees with an archive built by an
older one.
`zane` refuses a graph holding a package of another major, or one that needs
a newer compiler than the project's; it records the pin a cache entry was
rewritten with (`dependencies.md` §7), and refuses to reuse it under another.

Major `0` is exempt from that promise (`dependencies.md` §14). While the
compiler is at major `0`, a release may change layouts, signatures, the
symbol spelling of sep-C9 and the language itself, and it carries no code to
read source, objects or flags of an earlier `0.x` compiler. `zane` adds no
check of its own for major `0`: it accepts a dependency whose floor is an
earlier `0.x`, and that build may fail, or link objects that do not match
the consumer and misbehave at run time.

---

## 5. The order it is built in

Each step is one PR, ends with programs that run, and keeps every earlier
test passing.

1. **This design.** [`generics.md`](generics.md) and
   [`lowering.md`](lowering.md) low-L15 point here.
2. **One object per package.** `--object`, codegen for the root package only,
   `!` on a library's symbols (sep-C5), and generic instances as `linkonce_odr`
   (sep-C4). A test builds a library's object and lists its symbols.
3. **Stamps and linking.** `--stamp` and `--link` (sep-C6, sep-C7). A test builds a
   library's object, renames its `!` symbols as fetching will, and links a
   program against it.
4. **The rewriter for ELF.** `--rewrite` (sep-C9) for ELF objects. A test
   rewrites a library's object, compares its symbols with the same library
   built from source with its stamp, and links a program against it.
5. **The rewriter for Mach-O and COFF.** The same, for macOS and Windows
   objects, and generic instances in COMDATs on COFF and ELF (sep-C4). The tests
   compare a rewritten object's symbols with the stamped build's, since a
   Linux runner cannot link for those targets.
6. **Identities and keys.** Stamped `--package` names and `--import` (sep-C10).
   A test links a program with two versions of one library, one of them
   through another library and the other under a key that is not its name.
   Import paths that name a dependency's shelf after its library's key
   (`packages.md` §3.1) reach the same `--import`, keyed by the whole path.
7. **Remapping.** `--remap` (sep-C11). A test remaps a library's object from one
   version of its dependency onto another, checks no reference to the first
   is left, and links a program with the second alone.

---

## 6. Open questions

- **Checking every package on every build.** sep-C2 parses and checks every
  package the build reaches each time. Caching a checked dependency is left to measurement.
