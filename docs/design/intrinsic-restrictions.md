# Type restrictions that a signature does not show

> **Status: a list to keep current.** This page lists every intrinsic whose
> signature accepts more types than the compiler does. When a change adds,
> removes or alters such a restriction, the same pull request updates this
> page.

A signature states what it accepts through its parameter types and through
the kinds of its type parameters
([`generics.md`](https://github.com/zane-lang/spec/blob/d5a5c89/spec/generics.md)
§3.3). `T Type` accepts every value type, and `T Either` every type. Some
intrinsics accept fewer types than that, and Zane has no way to write the
difference. The compiler then looks through the argument's type itself and
refuses the call.

Every such restriction has two costs:

- A package that calls the intrinsic cannot state the restriction in its own
  signature. `gpu!map` accepts any type for its state, although it passes the
  state to `@primitives$toBytes`.
- The compiler reports the error at the call of the intrinsic, inside the
  package, and not at the user's call of the package.

No restriction depends on a package. The compiler looks through structs and
distinct types down to the primitives, so a list type of any package over
`@primitives$List` is treated like `core`'s `List`.

## 1. Restrictions checked in lowering

Lowering knows how a type is laid out, so it checks the restrictions that
depend on the layout. "Own memory" means a string, a list, a byte set or a
boxed member, whose data lies outside the value.

| Intrinsic | The signature accepts | The compiler accepts | Reason |
|---|---|---|---|
| `@primitives$toBytes`, `@primitives$fromBytes` (experimental, `ZANE_GPU=1`) | any value type | a value that holds no address, a list of such values, or a struct of these | the bytes leave the program's memory, where an address has no meaning |
| `@primitives$String.kernel`, `@primitives$String.mapKernel` (experimental, `ZANE_GPU=1`) | any types in the type of `make` | as `toBytes` for each input; a value that holds no address and no list for the result, and for the element `mapKernel` passes | the GPU finds result number `i` at `i` times the size of one result, so all results have one size |
| `@primitives$appendRange`, `@primitives$appendOwn`, `@primitives$copyRange` | a list of any element type | elements that own no memory and are no references | the runtime copies the range as bytes, which would give one block two owners |
| `@primitives$sameRange`, `@primitives$hashRange` | a list of any element type | `I32`, `I64`, `U8`, `Bool`, or a struct of one such field | the runtime compares and hashes bytes, and two equal floats can have different bytes |
| `@primitives$sort` | a list of any element type | `I32`, `I64`, `U8`, or a struct of one such field | the runtime compares the elements as integers |
| `@primitives$sortBy` | two lists of any element types | a list of `I32` and keys of `I64`, or structs of one such field | as for `sort` |
| `@primitives$text` | a list of any element type | `U8`, or a struct of one `U8` | the runtime copies the list's elements as the string's bytes |

The checks are in `lib/cgt/lower_data.ml` (`stored`, `kernel`) and
`lib/cgt/lower_intrinsics.ml`. `just check-central-modules` counts the
refusals in these two files, so a pull request that adds one there fails until
its author updates the count, whose message names this page. The check does not
see a refusal written in another file.

The compiler also refuses a function passed to `kernel` or `mapKernel` when the
function's body makes a list or calls the function itself, for example. Those
refusals concern the body and not a type, so this page does not list them
([`experiments/gpu-kernels`](../experiments/gpu-kernels/README.md)).

## 2. Restrictions checked in semantics

| Intrinsic | The signature accepts | The compiler accepts | Checked in |
|---|---|---|---|
| `elements` of `@primitives$WorkerPool` | a pool of any element type | a pool of value-typed elements, since the call copies each element | `lib/tst/check/supplied.ml` |
| `state` of `@primitives$WorkerPool` | a pool of any state type | a pool with a value-typed state, since the call copies the state | `lib/tst/check/supplied.ml` |
| the type `@primitives$WorkerPool` | any element, state and event types | an event type that is a value type; a state that is a value type, or a reference type whose every field is a value or an `&`; an element type that reaches no `&` to a capability | `lib/tst/passes/type_kinds.ml` |
| `@primitives$ArrayRef` and `@primitives$ListRef` from a literal | a literal of any element type | value-typed elements, or references; `roaming` takes owners and `refs` references them | `lib/tst/check/overloads.ml` |

A pool's elements and its state may also hold an `&` only when it names a
package constant or, in the state, a capability. That rule depends on where the
reference came from and not on its type
(`lib/tst/analyses/pool_elements.ml`).

## 3. Conversions the compiler requires

Some intrinsics pass a value of a primitive type to a function the caller
supplies, and the signature accepts any type for that function's parameter or
result. The compiler converts between the two types with the one implicit
constructor between them. A call without such a constructor is an error
(`lib/tst/check/supplied.ml`).

| Intrinsic | Required conversion |
|---|---|
| `fill` and `map` of the containers, `kernel` and `mapKernel`, with a position | from `@primitives$I64` to the type in which `make` takes its position |
| `start` of `@primitives$WorkerPool` | from the step's result to `@primitives$Bool`, and from `@primitives$Unit` to the result of the step's publish function |

## 4. Which restrictions the language could state

- `elements` and `state` could be declared over `T Type` in place of a
  parameter that accepts both sides. A pool of a reference type would then not
  match the signature, and the compiler would need no separate check.
- `text` is declared over `@primitives$List[@primitives$U8]` in the spec
  (generics.md §8.6). Only the compiler's own signature is wider.
- `appendRange`, `appendOwn` and `copyRange` take every element type in the
  spec, so their restriction is a gap in the compiler
  ([`spec-divergences.md`](../spec-divergences.md) §30).
- The restrictions on `toBytes`, `fromBytes`, `kernel` and `mapKernel` depend on
  the whole structure of a type. The compiler could provide a kind for them, as
  it provides `@kinds$Equal`, and a package could then write
  `T @kinds$Transferable` in its own signatures. `@kinds$Transferable` is only an
  example and does not exist today.
- `sameRange`, `hashRange`, `sort` and `sortBy` serve `core`, whose methods of
  the same names state their requirement with `Equal`, `Key` and `Ordered` and
  call the intrinsics only for the element types these accept.

## 5. A similar rule outside the intrinsics

A foreign verb accepts only types that cross into C, and an exported verb only
types that C can pass. Neither rule can be written as a kind.
[`ffi.md`](ffi.md) describes both.
