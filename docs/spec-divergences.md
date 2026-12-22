# Where the compiler differs from the spec

The [spec](https://github.com/zane-lang/spec) is authoritative for anything not
listed here. This file records the places the compiler deliberately departs
from the spec, or settles a question the spec leaves open, so a contributor
reading a spec section and then the compiler knows which of the two is
currently ahead.

The syntax is still experimental, so divergences are expected to appear and
close. The intent is to reconcile in the spec's direction once the surface
settles, in one pass rather than section by section. Until then:

- **When a change here creates or closes a divergence, update this file in the
  same pull request.** An entry that survives the behaviour it describes is
  worse than no entry, because it is read as current.
- Each entry cites the spec section it departs from and states both rules, so
  the claim can be rechecked rather than taken on trust.

A choice the spec leaves open is recorded here when a running program can
observe it. The rest sit beside the design they belong
to: what the type checker determines is in
[`design/semantics.md`](design/semantics.md) §9, with sem-D12, and how
lowering and the runtime place and represent values is in
[`design/lowering.md`](design/lowering.md) §9.

Each entry's links point at the spec commit the entry was last checked
against, so a later spec edit cannot silently make a quotation here differ
from the text it links to. Re-pin them when the entries are rechecked. Where a claim is
about what the parser accepts, it was measured with
`ambiguity search --check-tokens`, which reports how many parses a token
sequence has: `0` is a syntax error, `1` is accepted.

Three entries closed at the `034f11a` re-pin, when the spec moved to `;`-terminated
statements and a brace that ends one. The widest divergence — the
spec separating statements by newline where the compiler terminated them — is
gone, and with it the same-line rule for a trailing block and the disagreement
over what may follow one. The **Closed** section at the end records those and
everything else that has closed since; an entry that simply vanishes reads as
an oversight.

---

## 9. A case is not a type

**Spec** — [`adt.md`](https://github.com/zane-lang/spec/blob/7fa876f/spec/adt.md)
§3: "A member projected as a type is written `Expr.intLit`", and §5.2: "if the
scrutinee's static type is already a single case (`Expr.strLit`), that arm is
chosen statically with no jump."

**Compiler** — `Type.case` names a case only where a value is built or read:
`Expr.intLit("5")` builds one, `e.intLit ? x { … }` reads one, and a `match`
arm selects one. It is not a type, so no parameter, field or local can be
declared at one, and every `match` dispatches on the live tag.

```zane
e Expr = Expr.intLit(text);          // accepted
String f(x Expr.intLit) => …;       // rejected: a syntax error
```

Nothing is lost that the compiler could otherwise rely on: a value of a
projected case type would still be the whole variant (§3.2), and the
narrowing it enables is an optimization the tag jump already gives. Reconciling
means adding the type form and its narrowing, or the spec dropping it.

---

## 11. A blocking call into C holds its pool thread

**Spec** — [`concurrency.md`](https://github.com/zane-lang/spec/blob/7f5d48f/spec/concurrency.md#34-a-wait-holds-back-only-its-caller)
§3.4 names the two calls that wait, a read of a spawned call's result and
`register`, and has a waiting call hold back only its caller. No spec
section covers a call into C that blocks.

**Compiler** — every wait the runtime sees on a pool thread has a stand-in
thread, up to the pool's ceiling of 2^24 deques, past which the program
stops. A call into C that blocks is not one of
them: the runtime cannot tell it from a C call that computes, so the pool
thread that makes it stays with it until it returns, and queued work waits
for another of the pool's threads. `runtime/spawn.c` (`zane_block_begin`)
is the decision.

Only a program whose C calls block while queued work they depend on waits
for a thread observes the difference.

Reconciling means either the spec stating that a blocking call into C
holds its thread, or the runtime giving each call into C a stand-in.

---

## 16. A `comptime` call runs no worker pool

**Spec** — [`concurrency.md`](https://github.com/zane-lang/spec/blob/1ecd047/spec/concurrency.md#65-the-funnel-is-the-one-writer-of-the-shared-state)
§6.5: "A pool created inside a `comptime` call runs at compile time with
that call".

**Compiler** — the evaluator that runs a marked call runs neither a worker
pool nor a worker's timer, so a marked call that reaches one is a
compile-time error naming the call.
[`design/comptime.md`](design/comptime.md) ct-K6 is the decision.

Closing this divergence is **not planned**: no use for a pool at compile
time has come up, so the spec may drop the rule instead.

---

## 17. The compiler refuses a local that a loop around a `comptime` call writes

**Spec** — [`effects.md`](https://github.com/zane-lang/spec/blob/788fc3c/spec/effects.md#56-explicit-compile-time-evaluation)
§5.6: "An argument qualifies when everything it depends on is a literal, a
constant, the result of another marked call, or a computation §5.3 permits
to be evaluated at compile time". A local that each run of a loop sets to a
literal before the call qualifies, since the call sees that literal on
every run.

**Compiler** — a local declared outside a block that can run more than
once, and written anywhere inside that block, is refused when a marked call
inside the block names it. `x Int(0); loop(3) { x = Int(5); y Int =
comptime double(x); }` is refused, though `x` holds 5 at every run of the
call. The compiler cannot yet tell such an overwrite from `x = x + 1`,
which gives the call another value on each run.
[`design/comptime.md`](design/comptime.md) ct-K2 is the decision, and
`tests/semantics/fixtures/typing/reject/bad/comptime.zn` the case.

Reconciling means taking a write inside the loop as the local's value at
the call when it fixes the value on every run before the call.

---

## 20. A parameterized package is checked only through its instances

**Spec** — [`packages.md`](https://github.com/zane-lang/spec/blob/fa2a787/spec/packages.md#26-a-library-package-may-take-type-and-number-parameters)
§2.6: a value whose type is a package parameter is a veiled value, reached
only through the requirements of `AppKind` in `package clap[App
AppKind];`, and a kind the package declares
names none of its parameters, so it is the same in every instance. A build
links one copy of each instance.

**Compiler** — each instance is a package of its own, checked with its
arguments in place of the parameters
([`design/semantics.md`](design/semantics.md) sem-D15), so:

- The package's own files are never checked under the veiled-value rules:
  a body that calls a verb on a value of type `App` that `AppKind` does not
  require is accepted when every instance's argument allows it, and a package that
  no build imports is not checked at all.
- A kind the package declares is filed once per instance, so
  `clap[synth$Synth]$AppKind` and `clap[drum$Drum]$AppKind` are two kinds.
- Each compilation that reaches an instance emits its code as local symbols,
  so a program whose packages compile separately can hold more than one copy.

---

## 22. `core`'s range operations and sorts run on integers only

**Spec** — [`generics.md`](https://github.com/zane-lang/spec/blob/034439e/spec/generics.md#86-operations-on-the-container-primitives)
§8.6: `core`'s `List` declares `sameRange` and `hashRange` over `Key` and
`sort` over `Ordered`, and `sortBy` sorts a `List[I32]` of positions by keys
of any `Ordered` type. Each body uses only the requirements of `Key` or
`Ordered`, so it accepts every element or key type that satisfies them, and
each call applies that type's own `==`, `hash` or `<`. An implementation may
compile an instance to one pass over the storage where that gives the same
result.

**Compiler** — `core` declares those signatures, but each body calls an
untyped `@primitives$List` method (`sameRange`, `hashRange`, `sort`,
`sortBy`) that reads the elements as integers. Lowering accepts an integer,
or a struct around one, as the element of `sort`, `sameRange` and
`hashRange`, as the positions of `sortBy` when it is 32 bits wide and as its
keys when it is 64 bits wide, and refuses any other type. A struct around one
integer is ordered, compared and hashed as that integer, so its own `<`, `==`
and `hash` are never called, and a `<` that orders it differently gives a
different sort than the spec's. A program whose type satisfies `Ordered` or
`Key` with other fields type-checks, then fails to build. Reconciling needs the four bodies written over `==`, `hash`
and `<` in `core`, with the primitive kept as the one-pass form for the
integer instances.

## 23. A map of `&` values passes to any verb whose `V` is `@kinds$Either`

**Spec** — [`generics.md`](https://github.com/zane-lang/spec/blob/cf0edc9/spec/generics.md#87-map-literals)
§8.7, as spec pull request #323 words it: a parameter that writes `&` on
its `V` passes to `@primitives$List.keys`, with `V` the reference type, since
a verb's `V` is never an `&` type (§3.10). It names only `List.keys`.

**Compiler** — a `@concepts$Map[K, &X]` passes to any parameter written
`@concepts$Map[K, V]` whose `V` is of kind `@kinds$Either`, or of a declared
kind over it alone such as `core`'s `Either` (`Ty.spans_either`), `List.keys`
included, and fills that `V` with `X`. The compiler states the rule in one place,
`Ty.held_as`, which pairs an argument's type with its parameter's and is
given no verb. No program that this rule accepts takes or writes a value
through `V`: `ListRef.values` and `ListRef.refValues` declare a narrower
kind for `V`, so the rule does not reach them, and `List.values` resolves
but its result `List[X]` then holds a reference type in a value slot, which
the kind check rejects. To reconcile, either the spec states the rule for
every such verb, or the compiler checks the callee by name.

## 24. Two capabilities on one C object are refused only by name in object files

**Spec** — [`ffi.md`](https://github.com/zane-lang/spec/blob/ea42560/spec/ffi.md#51-foreign-capabilities-come-from-c-globals)
§5.1: "Two foreign capability types whose globals are one C object, named
directly or through an alias (§2.5), are a compile-time error."

**Compiler** — follows an alias a C source compiled to bitcode makes,
`ZANE_ALIAS` or C's `alias` attribute, to its target (`Foreign_decls.check_globals`,
[`design/ffi.md`](design/ffi.md) ffi-F6). An object file keeps no record of
which symbols alias which, so a capability naming an alias that an
assembled source, an assembled object or an archive defines, and another
naming its target, both compile. A source holding file-scope assembly is
one of these, since it is assembled into an object of its own. To
reconcile, the compiler reads an object file's symbols by address and
section, or the spec limits the rule to aliases it can see.

---

## 26. An array of C-compatible value types does not cross into C

**Spec** — [`ffi.md`](https://github.com/zane-lang/spec/blob/7cfe2f9/spec/ffi.md#33-types-at-the-boundary)
§3.3: "A **C-compatible element type** is a scalar primitive,
`@primitives$U8`, or a C-compatible value type", and
`@primitives$Array[T, n]` of one crosses as "`const E *`, `E` the C type of
`T`". A C-compatible value type's field may be such an array too.

**Compiler** — an array crosses into C, as a parameter, a function value's
parameter or a struct's field, only when its elements are scalars. Pass 5
refuses an array of structs (`Foreign_decls.corresponds`), and a struct
with such a field is no C-compatible value type, so it crosses nowhere.
Lists of structs do cross ([`design/ffi.md`](design/ffi.md) ffi-F10).
`tests/ffi/fixtures/reject/structSpans` holds the refusal.

A program observes the difference only when it passes C an array of
structs, or a struct that holds one.

To reconcile the two, the compiler lends such an array as it lends a list
of structs: in place when C lays the elements out as Zane does, and
otherwise converted by a plan into a block of C's layout.

## 27. A type is a wrapper by its capability constructors alone

**Spec** — [`effects.md`](https://github.com/zane-lang/spec/blob/6062dcd/spec/effects.md#61-capabilities-must-be-passed-or-stored-explicitly)
§6.1: a wrapper is "a type with exactly one constructor (`types.md` §3) whose only
parameter is an `&` to a capability type and which declares no abort type".

**Compiler** — a wrapper is a type with exactly one *capability
constructor*: an unnamed one, positional or with fields, declared in the
type's home package, whose every parameter is an `&` to a capability type.
Any other constructor changes nothing: a named one, one that also takes
another value, or one that another package declares
([`types.md`](https://github.com/zane-lang/spec/blob/6062dcd/spec/types.md)
§3.11), so no dependency can make a type stop being a wrapper. A
capability constructor may take several capabilities, and the parameter
resolves to each of them. A type with two capability constructors is an
error as an entry point's parameter
([`design/ffi.md`](design/ffi.md) ffi-F20). Two parameters of one entry
point may resolve to one capability type, which the spec makes an error.
Spec [#344](https://github.com/zane-lang/spec/pull/344), open and not
merged, states the compiler's rule
([`effects.md`](https://github.com/zane-lang/spec/blob/9ff3fd1/spec/effects.md) §6.1).

A program observes the difference when a wrapper's type declares another
constructor or takes several capabilities, or when two parameters of an
entry point reach one capability.

---

## 28. Concurrent accesses to one capability are not all serialized

**Spec** — [`concurrency.md`](https://github.com/zane-lang/spec/blob/6062dcd/spec/concurrency.md#45-effect-conflicts-on-external-resources)
§4.5: of two concurrent accesses to the same capability-backed state,
"read/write: serialized" and "write/write: serialized", and "The compiler
enforces this from effect signatures; the programmer does not add locks."

**Compiler** — a write through a wrapper beside a spawned read through a
wrapper is a compile-time error, since the spawn check goes by the type
each reaches (`lib/tst/analyses/spawns.ml`,
`tests/ffi/fixtures/reject/capabilityConflict`). Nothing checks or
serializes these accesses to a foreign capability, which overlap at run
time:

- a write beside a spawned read, when the write, the read or both go
  through a parameter of the capability type itself rather than a wrapper;
- two spawned calls of exported lambdas, each of which receives the
  capability from the start-up code and writes it;
- a worker pool's funnel that writes a capability the pool's state reaches,
  beside the body that started the pool.

Each happens with one capability parameter in each entry point, and so does not depend on
two parameters that reach one capability (27).

The compiler's own capabilities are affected in part. Each `print` of the
console holds the output's mutex, and each resize of the thread pool holds
the pool's, so a single call is whole, though the calls of two writers may
interleave. The arguments and the clock are only read. The
filesystem's calls take no lock (`runtime/files.c`), so a read of a file beside a
write of it may see part of what is written.

To reconcile the two, a foreign call on a capability would hold a
reader/writer lock of that capability, as the readers and the writer of a
C-held object with a foreign handle do (`runtime/held.c`). One question is
open: a C function may call back into Zane, through a function value, while
its call holds the lock, and Zane code that then reaches the same
capability would wait for itself.

---

## Closed

Kept briefly so a reader who remembers them can see they were closed on
purpose, and by what. The first three closed at the `034f11a` re-pin, when the
spec moved to `;`-terminated statements and a brace that ends one. The next
closed from the other side, when the compiler adopted a spec rule it had been
standing in for, the next when the compiler followed the spec in removing a
form, the next when the spec's memory model made the compiler's departure
unnecessary, the next when the spec settled a question the compiler had
answered differently, the next when the spec dropped a form the compiler
never had, the next two when the spec gave a package-scope declaration the
terminator a statement takes, the next when the spec stated what may
continue a value that closes on a brace, the next, which was §3, when
the compiler widened a form it had limited to constructors to every call,
the next, most of §11, when the spec dropped parking and the runtime
gave a waiting pool thread a stand-in, the next, most of §16, when the spec
made every write in a `comptime` expression an error and the compiler found
them from the code, the next eleven when the spec
adopted rules the compiler had settled first (spec PR
[#298](https://github.com/zane-lang/spec/pull/298) carried nine of them,
the spec had already settled the out-of-range entry, and the build's
arguments turned out to belong to `zane`'s documentation), the next, which
was §8, when the compiler followed a reference to every owner it may name,
the next, which was §12, when a worker pool's writers began publishing
copies, so that its readers stopped waiting for them, the next, the
rest of §11 but a blocking call into C, when the pool gave every wait it
sees a stand-in, up to 2^24 waits at once, the next, which was §15,
when the compiler began computing the locals a `comptime` call names from
the statements before the call, and the next when the spec forbade
shadowing for every declaration, which the compiler had forbidden for locals
alone, the next, which was §21, when a parameter of kind `A` began carrying
a requirement of `B` that `A` declares under its own name, the next,
which was §18, when the checker stopped accepting a veiled value where
another type is expected, the next, which was §19, when the compiler
implemented associated aliases, and the last, which was §25, when the spec
stated which output a stop inside a dynamic library writes out.

- **Statements are terminated, not separated.** The spec separated statements
  by newline and called it "the one place a newline is structural"; the
  compiler has always terminated them with `;` and given newlines no meaning.
  Spec [#181](https://github.com/zane-lang/spec/pull/181) adopted the
  terminator — "a `;` **terminates** every statement in a code block" — and
  with it "**`Newlines are never structural`**". The compiler's rule is now the
  spec's. What the compiler had to generalize was the other half of the new
  rule.

  A statement that ends in a `}` takes no terminator. The compiler already
  behaved that way for the statements whose *form* made it look obvious — a
  block-bodied verb, any mould, a call closed by a trailing block — each of
  which reached `stat` by a production with no terminator in it. Reading the
  rule off the form made that wrong for one of them: the peer mould's
  contents are a flat list, so it closes on a `]` and never had a brace to end
  it. It took no terminator anyway, and taking one was a syntax error. This
  pull request narrowed the no-terminator productions to the brace moulds and
  routed the peer mould through the ordinary terminated path.

  The compiler lacked the rule stated over a statement's
  **tail** rather than its form, which is the rule that reaches a variable bound to a
  `match`, an assignment, a `return`, and a `=> expr` verb whose expression
  ends in a brace. The grammar now determines whether a statement takes a `;`;
  only a stray `;` after its closing brace, and a trailing argument's `}` with
  more code after it, are checked after the parse.

- **A trailing block is placed by position, not by line.** The spec required a
  trailing block's `{` to open on the same line as its call, to tell it from a
  statement block on the next line. Spec #181 removed the rule along with the
  statement block itself: a `{ }` may no longer open a statement
  ([`lexical.md`](https://github.com/zane-lang/spec/blob/034f11a/spec/lexical.md)
  §6.3.1), so nothing is left for the line to disambiguate. The compiler never
  had a statement block and never read a newline, so it already behaved this
  way; `Unit use() { { work(); } }` is rejected, and the scoped form is
  `do() { work(); }`.

- **A call statement closed by a trailing block takes no handler.** The spec
  gave `expr ? binder { ... }` for any abortable operation, which read as
  permitting a handler after a trailing block. Spec #181 settled it the other
  way: "A trailing argument **MUST** be the last thing in its statement [...] <!-- prose-lint: ignore placeholder-noun -->
  neither a `;` nor anything that would continue the call may come after it."
  The compiler now enforces exactly that, for a handler and for a further call
  or subscript alike, and an abortable call that needs a handler writes its
  block inside the argument list:

  ```zane
  done Unit = retry(count, { attempt(); }) ? e {
      resolve Unit();
  }
  ```

- **`and` and `or` were keywords here.** The spec's
  [`operators.md`](https://github.com/zane-lang/spec/blob/034f11a/spec/operators.md)
  §2.4 has no `and` or `or`: `Bool` draws from the same fixed operator set as
  every other type, where `*` is conjunction and `+` is disjunction, and a
  deferred right operand is an overload taking one rather than a token that
  implies it. The compiler kept them as keywords producing a `Logic` node,
  because dropping them would have left nothing to write in their place —
  `a * b` binds too tightly to join two comparisons, so every such line would
  have needed parentheses the spec does not write.

  §3.1's loose tier is what the spec puts there instead, and adding it removed
  the reason to keep them. `a '* b '+ c` groups exactly as `a and b or c` did,
  so the rewrite is one-for-one and the grouping is unchanged:

  ```zane
  settled Bool = Float(0) < middle '* middle < Float(100) '+ answer == Float(42);
  ```

  The `Logic` node and `Logic_op` went with the keywords, since a loose
  operator is an ordinary `Op` carrying the same `Operator.t` as the operator
  it mirrors. `and` and `or` are ordinary lowercase names again, reserved by
  nothing.

  The spec later retired the loose tier and brought `and` and `or` back
  ([`operators.md`](https://github.com/zane-lang/spec/blob/6e232ce/spec/operators.md) §2.4) as reserved operator words,
  not keywords: intersection and union, overloadable like `+`, with both
  operands evaluated. The compiler followed, and they are again two levels
  below the comparisons, now carried by `Op` like every other operator.

- **The compiler had a pipe, `callable|value`.** The spec fixed only its
  grouping, at level 2 of the precedence table, and never defined its behaviour.
  Spec [#190](https://github.com/zane-lang/spec/pull/190) removed it, and the
  compiler followed: `|` is not a token, so `show|Color.red` stops at the
  lexer, and the call is written `show(Color.red)`. The `Pipe` and
  `MethodTarget` nodes went with it, since a method target was only ever a
  pipe's callee.

- **The console's `print` took a reference.** The spec declares
  `print(this @capabilities$Console, text @primitives$String)`, and while
  `@primitives$String` was a reference type a plain parameter of it consumed
  its argument, which would have spent the caller's string and left `core`'s
  `String` no way to pass the view it holds in a field. The compiler took
  `text &@primitives$String` instead. Spec
  [#209](https://github.com/zane-lang/spec/pull/209) made
  `@primitives$String` a value type, whose parameter is a read-only borrow,
  and [#212](https://github.com/zane-lang/spec/pull/212) made a bare
  reference-type parameter a borrow too, so the spec's own signature reads the
  text without taking it. The compiler now declares `print` exactly as the
  spec does, and a string built in the argument is passed as it is.

- **An integer division by zero stopped the program.** The spec was silent
  about it, and the compiler stopped with status 1 after writing `division by
  zero` to stderr. Spec [#222](https://github.com/zane-lang/spec/pull/222)
  gives it a result, zero (`operators.md` §2.6), and makes `truncate` total
  too: it saturates a float its target
  cannot hold and gives zero for a NaN (`types.md` §2.9). The compiler follows, and the runtime functions that stopped the
  program at either are gone; `tests/codegen/fixtures/scalars` checks both.

- **A block yielded a value.** The spec typed a block `@concepts$Block<T>`
  when it yielded a `T`, ending each yielding path with `resolve`, and used
  one for a condition computed only when reached:
  `ran!elif({ resolve expensiveCheck() }) { … }`. The compiler never accepted
  a type argument on `@concepts$Block`, since no `@controlflow$` intrinsic
  hands a block's value back to the verb that received it. Spec
  [#225](https://github.com/zane-lang/spec/pull/225) dropped the form: a
  block yields nothing, `resolve` in one finishes the handler around the call
  and is an error with no handler, and a condition that must run only when
  reached is nested in the chain's `else` (`control-flow.md` §2.4 and §3.3).
  That is the compiler's rule, and the rejection in
  `tests/semantics/fixtures/typing/reject/bad/exits.zn` now cites the spec.

- **A declaration inside a body was terminated like the statement it is.**
  The spec stated that a package-scope declaration "is not a statement and takes no
  terminator of its own"; the compiler followed that rule at package scope and applied the
  statement rule inside a body, so moving a declaration between the two levels
  changed how it was spelled. Spec
  [`lexical.md`](https://github.com/zane-lang/spec/blob/482bf99d4db1fa34c48042357e0baabc75126830/spec/lexical.md)
  §6.3 now gives package scope the statement rule: a declaration ends with a
  `;`, unless it ends in a `}`. The compiler follows at both levels, with
  `top_decl` taking the declaration forms of `stat`, and a declaration is
  spelled the same wherever it stands. Five conflict states in each automaton
  went with it ([`ambiguity/proof-obligations.md`](ambiguity/proof-obligations.md)).

- **`package` and `import` were terminated.** The spec wrote them bare, and
  the compiler required a `;` after them, because `import core$` followed by
  `main Unit() { }` parses two ways without one. The same §6.3 terminates them
  with every other declaration that does not end in a brace, so the
  compiler's `;` is now the spec's rule.

- **A value closed by a brace took no postfix.** The spec stated only that
  nothing continues a statement past the brace that ends it, and the compiler
  held a `match`, a map literal, an `init` and a constructor call by fields to
  that in every position: none took a call, a subscript, a field access or a
  method call, so `Vector2{x = 0; y = 0;}.x` was a syntax error. Spec
  [`syntax.md`](https://github.com/zane-lang/spec/blob/8ed220ca1ce5dd18cdd277006f79eb8e2e93f94d/spec/syntax.md)
  §4.9 now states the rule by token: a `.`, `:` or `!` opens no statement and
  continues the value directly, except a map literal's, which a statement
  would otherwise open with; a `(` or `[` can open one, so a call or subscript
  is written on the parenthesized value. The compiler follows, with no new
  conflict state ([`ambiguity/proof-obligations.md`](ambiguity/proof-obligations.md)).

- **A type was passed only to a constructor.** The spec lets any verb declare
  a `T Type` parameter and receive a type "positionally in `()`, like any other
  value"
  ([`generics.md`](https://github.com/zane-lang/spec/blob/034f11a/spec/generics.md)
  §5.3). The compiler took a type only as a whole positional argument of a
  constructor call, and later of every call, because `<` both compared and
  opened a type argument list: as an operand, `x Result = Foo<1>[]() {}` was
  both a lambda returning `Foo<1>[]` and `(Foo < 1) > ([]() {})`. Spec PR
  [#316](https://github.com/zane-lang/spec/pull/316) moved type argument lists
  and function types into `[ ]`
  ([`lexical.md`](https://github.com/zane-lang/spec/blob/3a30e37/spec/lexical.md)
  §5), which leaves `<` and `>` to comparisons, and made a type an operand of
  any operator
  ([`operators.md`](https://github.com/zane-lang/spec/blob/3a30e37/spec/operators.md)
  §2.8). The compiler follows: a type is an expression, so it may be an
  argument, an operand, an entry or an initial value, and the type checker
  rejects it wherever no `Type` parameter takes it. `count * Int` resolves to
  an operator such as `Size *(count Count, T Type)` in the home package of
  `Count`, and an operator with two type operands finds no candidate.

- **A spawned worker's wait no longer holds back the pool.** The spec had a
  stalling call made with `spawn`, or in a worker pool's step, "parked by the
  runtime so it does not consume a worker thread while waiting", and never
  listed the calls that stall. The compiler parked nothing: `workEvery` slept on
  the thread that ran it, so a pool of `n` threads ran at most `n` waiting
  workers. Spec [#292](https://github.com/zane-lang/spec/pull/292) dropped
  parking for "A waiting call holds back only its caller"
  ([`concurrency.md`](https://github.com/zane-lang/spec/blob/88cc67f/spec/concurrency.md)
  §3.4) and replaced `workEvery` with `register`. The runtime now gives a
  pool thread a stand-in while it waits in a join or a `register`, so the
  pool keeps its threads for the work that does not wait. The rest of §11
  closed later, but for a blocking call into C (the entry on waits that hold a pool thread, below).

- **A `comptime` call's writes were refused when they were made.** The
  spec judged a marked call's writes from its body and replayed a write its
  arguments made at run time; the compiler refused a write only when its
  run made one, arguments included, so it accepted a write on a branch the
  run did not take. Spec
  [`effects.md`](https://github.com/zane-lang/spec/blob/7f5d48f/spec/effects.md#56-explicit-compile-time-evaluation)
  §5.6 now refuses a write anywhere in a marked expression, its arguments
  and handler included, and the compiler finds every write the expression
  can reach before it runs it ([`design/comptime.md`](design/comptime.md)
  ct-K7). What remains is §16: pools are not run at compile time.

- **A `match` arm whose body was a block took no `;`.** The spec terminated
  every arm, the same as every entry of a `{ }` body. It now ends a
  block-bodied arm at its brace, as a statement ending in `}` is ended, and
  keeps the `;` on an `=> expr` arm
  ([`lexical.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/lexical.md#61--terminates-an-entry-inside--) §6.1).

- **A constructor call with nothing else to pass did not trail.** The spec
  let every call trail its last `{ }` argument, which collided with the
  lambda literal `TypeName() { body }`. It now keeps a constructor call's
  only block argument inside the `( )`, as the compiler did
  ([`syntax.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/syntax.md#48-block-arguments-and-trailing-arguments) §4.8).

- **A `match` parenthesized its scrutinee list.** The spec wrote the list
  bare, which has two parses before a binary operator. It now writes
  `match (e) { … }` and `match (a, b) { … }`, on the reasoning that the `( )`
  delimits the list and forms no tuple
  ([`syntax.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/syntax.md#47-match-expressions) §4.7,
  [`adt.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/adt.md#56-matching-several-scrutinees) §5.6).

- **A `'` separated groups of digits.** The spec's numeric literals had no
  separator. It now takes `'` between two digits before the `.`, for the
  reason the compiler had: `,` and `.` swap roles between American and
  German notation, and the Swiss `'` means only grouping
  ([`lexical.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/lexical.md#7-literals) §7). `parseI64` and `parseF64`
  still read digits without it.

- **An exit ended the run of a block.** The spec had an exit end the
  invocation that called the exiting verb, which therefore had to return
  `Unit`. It now ends the run of the innermost block the call is written in,
  and a call to an exiting verb is legal only in a block, since a body ends in
  the `return` its verb needs
  ([`control-flow.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/control-flow.md#23-a-block-is-transparent-to-return-and-abort-and-an-exit-ends-its-run)
  §2.3, §3.6, §4.2).

- **A spawned call's handler ran where the call settled.** The spec left the
  time and place open. It now settles the call once, on the spawning thread, at
  the first read of its symbol or where its block ends, and a block left early
  runs no handler
  ([`concurrency.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/concurrency.md#33-abortable-spawned-calls-are-handled-at-the-spawn-site) §3.3).

- **A block did not write an owner it lent a running spawn.** The spec was
  silent on the spawning block's own writes. It now lends a spawn every
  owner passed to it and bars the spawning scope from writing one until the
  block drains (§4.3). The compiler first judged a write through a reference
  it could not follow by the reference's type; that part, §8, closed later.

- **An index out of range stopped the program.** The spec had left the
  outcome open. It now stops the program for a position or a range outside its
  sequence ([`control-flow.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/control-flow.md#52-a-position-outside-its-sequence-stops-the-program)
  §5.2), with a status other than `0`
  ([`packages.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/packages.md#63-a-program-ends-with-an-exit-status) §6.3),
  which the compiler's status 1 is.

- **A publish function called outside its pool's work stopped the program.**
  The spec left that case open. It now has a publish function publish to the pool of
  its event type whose work is running the call, and stop the program where
  none is
  ([`concurrency.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/concurrency.md#65-the-funnel-is-the-one-writer-of-the-shared-state) §6.5).

- **Missed timer ticks merged.** The spec left open what a step slower than
  its interval sees. A timer is now ready at most once per call of its step,
  with its next deadline the first deadline on its schedule after the call
  ([`concurrency.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/concurrency.md#63-when-a-step-runs) §6.3).

- **The build's arguments came from `--build-argument`.** The spec's
  `arguments` inside a `comptime` call gives "the arguments the build was
  started with", and how a build is started belongs to the tool that starts
  it. `zane`'s own
  [`docs/design/cli.md`](https://github.com/zane-lang/zane/blob/main/docs/design/cli.md)
  documents `--build-argument`, which it passes on to `zanec`.

- **A write through a reference was judged by type.** The spec makes a write
  reached through a reference a write of the owner the reference names
  ([`concurrency.md`](https://github.com/zane-lang/spec/blob/b158a77b47b03590543750f08ea46d8b04559197/spec/concurrency.md#43-single-writer-per-storage-location)
  §4.3). Where the compiler lost track of a reference, after a branch that
  bound it again or behind an `&` field, it counted a write through the
  reference as a write of every lent owner of its type. It now follows the
  reference to every owner it may name: after a branch, the owners from
  before the branch and from inside it; behind an `&` field or in a
  call's result, only owners reached from a parameter and owners whose
  references escaped into storage the compiler does not follow
  ([`design/semantics.md`](design/semantics.md), Spawns). Two parameters name one owner
  only when a caller passes one for both, so the compiler checks such a
  pair where the verb is called.

- **A read of a pool's state or elements waited for a writer.** The spec
  reads a value another live spawn is mutating as "a coherent snapshot of
  the value rather than blocking", so "a real-time reader never waits on a
  writer", and takes a pool's state and each element that way
  ([`concurrency.md`](https://github.com/zane-lang/spec/blob/7f5d48f/spec/concurrency.md#44-reads-take-a-coherent-snapshot)
  §4.4, §6.2, §6.6). The compiler's funnel applied an event while it held
  the pool's state lock, which a step's snapshot and `state` took too, and
  `elements` took each element's lock, which its step held while it ran.
  The funnel and each step of a value-typed element now work on a copy and
  publish it whole, as a spawned call's write-back does, and every read is a
  `zane_snapshot` retried against that publish. The blocks a replaced value
  owned go back once no reader can follow them, so §4.4's bounded walk has
  nothing to guard against ([`design/lowering.md`](design/lowering.md),
  Worker pools).

- **A wait held its pool thread when the pool had none to spare.** The
  spec has a waiting call hold back only its caller: "Every other spawned
  call, and every worker of every worker pool (§6), keeps running while the
  wait lasts"
  ([`concurrency.md`](https://github.com/zane-lang/spec/blob/7f5d48f/spec/concurrency.md#34-a-wait-holds-back-only-its-caller)
  §3.4). The runtime gave a pool thread a stand-in while it waited in a
  join or a `register`, but kept at most 4095 threads, so a wait past that
  held its thread, and gave none to a wait for a package constant another
  thread was making. The pool now makes its deques in blocks as it grows,
  up to 2^24 of them, so every wait gets a stand-in however many wait at
  once, until the system refuses a thread, and a wait for a
  constant and a worker pool's end get one too. A waiting call still keeps
  its pool thread while a stand-in runs queued work in its place; the runtime
  does not suspend it off its thread, since code LLVM compiled may hold the
  first thread's thread-local addresses after it resumes on another
  ([`design/lowering.md`](design/lowering.md) §9, "A wait on a pool thread
  has a stand-in"). A blocking call into C is still §11.

- **A `comptime` call was given no local of its verb.** The spec lets an
  argument of a marked call depend on "a literal, a constant, the result of
  another marked call, or a computation §5.3 permits to be evaluated at
  compile time"
  ([`effects.md`](https://github.com/zane-lang/spec/blob/7f5d48f/spec/effects.md#56-explicit-compile-time-evaluation)
  §5.6), and §5.3 permits any computation that depends on no parameter and
  no read of capability-backed state, so a local bound to a literal
  qualifies. The compiler refused every local but a foreign variable,
  because every build evaluates a marked call and an unoptimized build runs
  no fold to track a local's value. The compiler now takes the statements
  before the call that compute the locals the call names, transitively, and
  runs them in the function the call is lifted into, so `x Int(3); y Int =
  comptime f(x);` is accepted in every build. The compiler refuses a local whose value
  those statements do not fix: a parameter, a binder around the call, a
  local whose type is not a value type, and a local written again in a loop
  around the call or by a write the statement holding the call makes besides
  its own assignment or `!` call
  ([`design/comptime.md`](design/comptime.md) ct-K2).

- **Only a local was forbidden to shadow.** The spec forbade an import from
  shadowing and was silent on every other declaration; the compiler refused
  a local that reused an identifier in scope and accepted a parameter, a
  type parameter or a binder that did. Spec
  [#312](https://github.com/zane-lang/spec/pull/312) forbids shadowing for
  every declaration a file reaches by a bare identifier
  ([`lexical.md`](https://github.com/zane-lang/spec/blob/788fc3c/spec/lexical.md#45-a-bare-identifier-names-one-declaration-wherever-it-is-visible)
  §4.5), and the compiler checks parameters, type and number parameters,
  every binder and a type's `[ ]` header as well, with one message for
  every kind of declaration
  ([`design/semantics.md`](design/semantics.md) sem-D14).

- **A requirement of `B` was carried only by a kind that names `B`.** The spec lets a
  type parameter satisfy another kind "by the same rule, with the
  requirements of the kind of the parameter in place of the declarations of
  a home package"
  ([`generics.md`](https://github.com/zane-lang/spec/blob/034439e/spec/generics.md#312-a-type-satisfies-a-kind-by-declaring-a-match-for-each-requirement)
  §3.12). The compiler took a parameter of kind `A` to carry the
  requirements of `B` only when `A` named `B`, through `and` or on both
  branches of an `or`. It now compares the requirements themselves: a parameter of kind `A`
  fills a parameter of kind `B` when each requirement of `B`, read for the
  parameter, equals one `A` carries apart from parameter names
  ([`design/semantics.md`](design/semantics.md) §9, "A kind's requirements").

- **A generic body's function calls and subscripts waited for an
  instance.** The spec has a generic body reach a veiled value "only
  through the requirements of the kind of its type"
  ([`generics.md`](https://github.com/zane-lang/spec/blob/034439e/spec/generics.md#38-a-generic-body-reaches-a-veiled-value-only-through-the-requirements-of-the-kind-of-its-type)
  §3.8), and names "a subscript, which no kind requires" among the uses a
  body may not make. The compiler resolved methods, operators and
  constructors against the requirements, but accepted a veiled value
  wherever any type was expected, so `g(x)` with `g(x Int)`, and `x[i]`, were checked
  only in each instance. A veiled type now equals only itself: a call
  that passes one resolves, or fails to, where the body writes it, and is
  reported there even when an instance would resolve it, and a
  subscript of a veiled value is reported there
  ([`design/semantics.md`](design/semantics.md) sem-D12).

- **Associated aliases were not implemented.** The spec lets a type declare
  an associated alias, `alias Synth.Dsp = SynthDsp;`, and a kind require one
  ([`types.md`](https://github.com/zane-lang/spec/blob/bc40660/spec/types.md#34-associated-members)
  §3.4, `generics.md` §3.11). The compiler parsed neither. It now declares
  and resolves the alias after its type, checks it for cycles, and reads
  `T.Rifle` through a type parameter in a body or a type definition, under
  `alias Shooter.Rifle = Weapon;` as a type parameter of kind `Weapon`,
  and under `alias Shooter.Ammo = Int;` as `Int`. Under `or`, it carries an alias requirement both branches
  declare alike, and drops a requirement that writes an alias `A or B`
  does not carry ([`design/semantics.md`](design/semantics.md) §9, "A
  kind's requirements").

- **A stop inside a dynamic library writes out only that library's
  output.** The spec stated that a stop inside a dynamic library "ends the host's
  whole process, as a stop ends a program", and left open whether the
  output the host's C library and another loaded library had buffered is
  written. The compiler writes the stopping library's output and the
  stop's message, then ends the process without running any `atexit`
  handler or library destructor. Spec
  [#335](https://github.com/zane-lang/spec/pull/335) adopted that rule:
  the library writes what it printed, then a message naming the stop, and
  output the host or another library has not yet written is lost
  ([`packages.md`](https://github.com/zane-lang/spec/blob/4f88107/spec/packages.md#63-a-program-ends-with-an-exit-status)
  §6.3, [`design/ffi.md`](design/ffi.md) ffi-F21).
