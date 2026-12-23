# Symbols

What a program's types, verbs and variables are called in the LLVM IR and in
the binary. The rule is the same for all of them: each is called by its
declaration as written, fully qualified. That name is already unique across
the program, so nothing is encoded, and the name a reader sees in the source is
the name in the IR, in a stack trace and in `nm`, with `%` for the `@` of an
intrinsic namespace (see [Types](#types)). Generic instances follow the
same rule; [`generics.md`](generics.md) covers them.

`lib/cgt/symbol.ml` defines the spelling. A symbol is an ABI, so it has one
definition of its own, and the TST's printers stay free to change how a
diagnostic reads.

## Types

A type is called by its package or intrinsic namespace, its name, and its
arguments, each qualified the same way:

```text
geometry$Point
geometry$List[%primitives$Int]
%primitives$Int
```

Arguments are separated by `, `. A reference is written `&` before its type,
and a roaming owner `^`.

An intrinsic namespace is written with `%` where the source writes `@`:
`%primitives$I64` is `@primitives$I64`. A linker reads `@` in an exported
symbol as the start of a symbol version (`name@VERSION`), so a name holding
one could not be exported from a shared library. `%` has no meaning to a
linker, and no package name starts with it.

An instance of a parameterized package (`packages.md` §2.6) is called by its
home package with the instance's arguments, spelled as a type's are, and each
declaration of the instance follows that name:

```text
clap[synth$Synth]$describe(%primitives$I64)
store[%primitives$I64, 16]$capacity()
```

Every package that a symbol names takes its own prefix, those among an
instance's arguments included (`Symbol.package`): a dependency's version and
identity hash, a `!` that fetching replaces with them in a library's object,
and nothing for a package of the program's own project. So in the object of a
library `drum` that depends on `clap`, `drum`'s instance is called
`v1.0%3f9a1c02b7e4d6a8%clap[!drum$Drum]`
([`separate-compilation.md`](separate-compilation.md) sep-C5, sep-C6).

## Verbs

A verb is called by its package, its name, and its parameter types. A
method's subject comes first, after `this`:

```text
pkg$swapWeapon(this pkg$Player, pkg$Weapon)
pkg$distance(geometry$Point, geometry$Point)
pkg$+(pkg$Vec, pkg$Vec)
geometry$Point(%primitives$Int, %primitives$Int)
```

- The package is the package that declares the verb, which is not necessarily
  the package that declares its subject's type.
- An operator is named by its token, and a subscript by `[]`.
- A constructor is named by the type it builds, followed by `.member` for a
  named constructor. A field constructor writes its entries in braces, each
  with its name, as it is declared:
  `geometry$Point{x %primitives$Int; y %primitives$Int}`. A positional
  constructor of the same types is a different verb, and keeps its
  parentheses. The type may be another package's
  ([types.md §3.11](https://github.com/zane-lang/spec/blob/6062dcd/spec/types.md)), and is named bare all
  the same, `feed$Text(feed$Json)` for `words`'s `Text`. A package that
  declares a constructor of one name and the same parameter types for two
  types of one name writes the package of each type that is not its own:
  `grid$maps$Point.at(grid$Cell)` beside `grid$shapes$Point.at(grid$Cell)`.
  A constructor of an intrinsic type is named by that type, with `%` for its
  `@`: `geometry$%primitives$I64(geometry$Point)`.
- A generic verb's instance writes its arguments after its name, as a type
  does, and its parameter types with those arguments in place:
  `pkg$first[%primitives$Int](this pkg$List[%primitives$Int])`. An explicit
  `T Type` or number parameter writes its concept (`Type`, `%concepts$Int`),
  since the argument it takes is already among the instance's.
- The return type, parameter names and `mut` are left out. Overloads cannot
  differ by them ([functions.md §4.1](https://github.com/zane-lang/spec/blob/b0675d6/spec/functions.md)),
  so the parameter types are enough to tell every overload of a verb name apart.

## Variables and lambdas

A package variable is called by its package and its name, with no signature:

```text
pkg$requestHandler
```

That is the name of the function that makes a constant and gives its address
([`lowering.md`](lowering.md) low-L16). Its two variables add `.value` and
`.state`: `pkg$limit.value` holds the constant, and `pkg$limit.state` how far
its making has got.

A lambda stored in a package variable is called by that variable's name
([`lowering.md`](lowering.md) low-L14 lifts it to a function of its own).

Every other lambda, whether held by a local or written where a value goes, is
called by the verb it is written in and its place among that verb's lambdas,
counted from 1 in source order, nested ones included:

```text
pkg$serve(pkg$Request)$lambda1
pkg$serve(pkg$Request)$lambda2
```

A generic verb's lambdas are counted within each instance, under the
instance's name.

A lambda in an enum map's entries is counted the same way under the map,
which is called by its enum and its property:

```text
pkg$Op.apply$lambda1
```

## A verb's local copies

A pass that gives a verb a second body, local to the object, calls it by the
verb's name with a suffix:

- `.taken`: the copy that takes a value parameter's fresh argument, for a
  verb whose own calls keep their signature ([`lowering.md`](lowering.md)
  §9);
- `.memo` and `.plain`: a memoized verb's two bodies
  ([`memoization.md`](memoization.md)).

## Walk tables

The table of walks over the blocks a type's values own, which the runtime is
handed ([`lowering.md`](lowering.md) §9), is called by the type's name, or
by the first by name of the types laid out alike that share it. An
outcome's table is called `outcome of T`, with ` ? A` added when the verb can
abort with `A`. Each walk is called by the table's name and its operation:
`.copy`, `.end`, `.move` and `.overwrite`, and `.vacate` for the walk that
emitted code calls itself.

## Names that stay C identifiers

The runtime is C, and it finds what it calls by a C name. These keep one:

- the program's entry, `zane_main`, whatever its `main` is called
  ([`lowering.md`](lowering.md) low-L16);
- an exported lambda's C function, under the C name its `export` gives
  it, which a dynamic library offers its host and a test package's C
  calls ([`ffi.md`](ffi.md) ffi-F20), and in a plugin's or a test package's
  build the C globals of the root and of the packages its export lines name,
  under the names their C gives them ([`ffi.md`](ffi.md) ffi-F9); a `$` in every Zane symbol keeps these apart
  from it;
- the runtime's own functions, all `zane_*`. The program's entry and every
  Zane symbol stay apart from them, since the entry is the runtime's own
  and every Zane symbol contains a `$`. An export's C name or one of these C
  globals can still be one of them, since the spec reserves no prefix, and
  the link then fails on the symbol both define.

A function or variable the compiler makes for itself, with no declaration behind it, is named
under `zane.`: the function each spawned call runs through (`zane.spawn.N`),
the function a spawned call to a verb expanded where it is called
(`zane.expanded.N`) or to an intrinsic (`zane.intrinsic.N`) is made into
([`lowering.md`](lowering.md) §9), the functions through which the runtime
calls a worker pool's step and its funnel (`zane.step.N`, `zane.funnel.N`,
[`lowering.md`](lowering.md) §8, step 13), each string literal's bytes
(`zane.text`), the entry that makes a program's constants and then calls
`main` (`zane.start`), and the variable whose address a reference to a
program value such as the console an entry point receives holds
(`zane.value.@instance$console`).

## The current implementation

- Verbs, types and walk tables are named as above, by `Symbol.verb` and
  `Symbol.ty`.
- Lambdas are named as "Variables and lambdas" describes. A lambda that
  expands into more than one place keeps its one name, and is lifted once.
- A package constant's function and variables are named as "Variables and
  lambdas" describes. They are
  local to a program's object, and shared by every object of a library or a
  stamped dependency that reads them. So are the verbs, constants and
  lambda-variables of an instance of a library's or a stamped dependency's
  parameterized package
  ([`separate-compilation.md`](separate-compilation.md) sep-C4).
- A program builds into one module ([`lowering.md`](lowering.md) low-L15), so
  every verb but `zane_main` is local to it: a verb's symbol is in the
  binary, for a debugger or a profiler, but no other object links against
  it. A plugin's dynamic library hides every verb its own build compiles, and
  offers its host its exports and C names ([`ffi.md`](ffi.md) ffi-F9, ffi-F21);
  a verb of a dependency's object keeps the visibility it was emitted with. A walk table is private and has no
  symbol in the binary at all, and its walks are local.
- A library built into an object of its own carries the `!` placeholder
  before its package's name, in its verbs' names and in its types' names
  wherever a symbol names one: `!geometry$sum(this !geometry$Point)`. Its
  verbs are exported, the instances of its generics are shared, and what it
  reaches in other packages is local. The object also defines a constant
  named after its package, `!geometry$%object`, or `!geometry$%library` when
  `--for-library` laid it out, which marks it as that package's object
  ([`separate-compilation.md`](separate-compilation.md) sep-C4, sep-C5).
- A dependency given a stamp is named with it, and arrives as objects of its
  own: its verbs are declared, not defined, and an instance of its generics
  is made under its stamp and shared (sep-C1, sep-C6).
- `zanec --rewrite` turns a library object's placeholders into its stamp,
  as fetching does, for ELF, Mach-O and COFF objects (sep-C9).
- LLVM's struct types are unnamed: a CGT type is structural, and carries no
  name for a struct to take.
