# Generic instances

A generic type or verb is compiled once for each distinct set of arguments it is
used at. This page covers two facts about such an instance: which package it
belongs to, and what it is called. How a generic verb's body is type-checked,
once where it is declared and once for each instance, is described in
[`semantics.md`](semantics.md) sem-D12, and how instances
reach the CGT in [`lowering.md`](lowering.md) low-L4.

## Where an instance lives

An instance belongs to the **home package of the generic**. When the compiler
meets `List[Int]`, it requests that instance from `List`'s package, and the
instance is named there, whichever package used it. So:

- each instance exists exactly once in a linked program, however many
  packages use it;
- every variant of a generic is named in one predictable place, next to the
  generic itself, instead of being spread across its callers.

The body's calls lead out of that package. A call to a constructor, an
associated function or an operator that a kind requires runs the match, which
any home package the call searches may declare
([generics.md §3.12](https://github.com/zane-lang/spec/blob/6062dcd/spec/generics.md)), so the instance
calls into that package by its symbol whether or not the generic's package
imports it.

Once packages compile separately, the object that needs an instance emits it
under its home package's name, and the linker keeps one copy
([`separate-compilation.md`](separate-compilation.md) sep-C4).

## What an instance is called

An instance's name is its **fully qualified type as written**, arguments
included:

```text
geometry$List[%primitives$Int]
```

Every argument is qualified with its own package, so this name is already
unique across the whole program, and it identifies the instance on its own.
Nothing needs to be encoded. The one change from the source is `%` in place of
an intrinsic namespace's `@`, which a linker would read as a symbol version
([`symbols.md`](symbols.md)). Both LLVM and object files accept the name as an
identifier: LLVM quotes a name that holds characters such as `$`, `<` or spaces
(`@"geometry$List[%primitives$Int]"`), and an ELF symbol name can be any byte
string. So the name a reader sees in the source is, but for that one
character, the name the compiler uses internally, in the IR and in the binary.
That makes an instance easy to refer to and easy to find when debugging.

A generic verb's instance is named the same way, with its parameter types
after the arguments, as every verb is:

```text
geometry$first[%primitives$Int](this geometry$List[%primitives$Int])
```

[`symbols.md`](symbols.md) gives the naming rules for every type, verb and
variable, generic or not.
