# Codegen tests

Stages 4 to 6: lowering, optimization and codegen (docs/design/lowering.md,
docs/design/optimization.md). Each directory under `fixtures/` is one package,
lowered and printed as its code-generation tree when `golden/NAME.cgt` exists,
printed as the tree an optimized build makes of it when
`golden/NAME.optimized.cgt` exists, and built into an executable and run when
`golden/NAME.out` exists, unoptimized, optimized and tiered: the golden
files hold the trees and what every build of the program wrote. The tiered
build is tier 0 run with its tier 1 loaded before `main`
(docs/design/tiers.md tier-T8), so all of the program but `main` itself runs tier
1's code, and a tier 1 that does not load stops it. A fixture whose
`expected-status` file holds a nonzero status stops with it, and its `.out`
holds stdout and stderr together. A fixture's `arguments` file, one argument
per line, is what every build of its program runs with, and its `flags` file,
one per line, what every one is built with besides.

Every program runs checked and unchecked, and both runs are held to the same
golden file; each rule sets `ZANE_CHECK` itself. Checked (`ZANE_CHECK=1`),
each drain returns its values' blocks one at a time, and a block still out in
the region afterwards stops the program (docs/design/lowering.md §9).
Unchecked (`ZANE_CHECK=0`), as a program built for use runs, a region is
released in bulk and nothing is checked, and a scope with nothing to wait for
drains in line, by the code `Emit.drain_scope` emits rather than in the
runtime.

The rules are written by `tests/gen/gen_rules.ml` into `dune.inc`. Every
fixture has at least one golden file, and every golden file names a fixture
that exists: the generator stops at either kind of orphan and names it, as it
does in `tests/parser/`, `tests/runtime/` and the `typing` builds of
`tests/semantics/`. A fixture is tested or it is deleted; none is kept and
skipped. To add a fixture, add its directory and an empty golden file, run
`dune runtest`, check the new rules in the `dune.inc` diff and `dune promote`,
then run it again, read the golden diff and promote that.

## Fixtures

- `intWrapping` holds `Int` to its wrapping (operators.md §2.6) where an
  optimizer would exploit overflow being impossible: `max + 1`, a doubling
  that halves back, a counter that passes the maximum, `-min`, a square. Its
  operands come from the `arguments` file, so no build folds them. Built with
  `nsw` on the program's arithmetic, it prints different text.
- `scalarTexts` exercises the four scalar String constructors end to end,
  including I32 wrapping, compact float notation, negative zero and special
  values. Optimized and unoptimized builds must print the same text.
- `arguments` is the program's arguments, read from the runtime, and numbers
  read from text with `parseI64` and `parseF64`, each held to what it accepts
  and when it aborts, then divided by 0 and -1 read at run time, which take
  the branch around the `sdiv` (`Emit.divide`). Both builds run with the `arguments` file's lines.
  `arguments.optimized.cgt` shows what folds before the read and that the
  read itself stays. Every check prints `yes` when it holds.
- `capabilityBorrows` is `main`'s arguments and console capability parameters
  passed to parameters declared without `&` (effects.md §6.1, §6.6). The capability types are
  reference types, so each such parameter is a borrow, and the call passes
  the address of the program's instance (docs/design/lowering.md low-L6). The
  fixture covers a call written out where it is, a call to a function, a
  borrow passed on to another borrow, and a spawned call. Every build runs
  with the `arguments` file's lines, and every check prints `yes` when it
  holds.
- `wrapperForms` is wrapper parameters of `main` (effects.md §6.1) whose one
  capability constructor is positional or takes fields, and one that takes
  two capabilities, each beside other constructors of its type. One of
  those would make a written call of the capability constructor ambiguous,
  so the program shows that the start of `main` selects it by the rule.
- `monotonicClock` is the monotonic clock, `@capabilities$monotonicNanoseconds`,
  read in `main` and through a clock passed to a verb: a later reading is
  never smaller than an earlier one. `monotonicClock.optimized.cgt` shows
  that every reading stays for the running program. Every check prints
  `yes` when it holds.
- `expressions` is verbs whose body is one expression, written out where they
  are called (docs/design/lowering.md low-L11): a generic one's instance, a chain
  of them, and one whose arguments print in the order they are written, each
  once. A spawned call to one still calls its function. `expressions.cgt`
  shows `main` calling only those kept as calls: `tripled`, `starts` and
  `first`, past the size bound or spawning, and `noted`, written as
  statements.
- `bracePostfix` is a value that closes on a `}` continued directly after its
  brace (syntax.md §4.9): a field constructor call followed by a `.` field, a
  `:` method and a `!` method, an `init{ }` by a `:` method, and a `match` by
  a `.` field.
- `hello` prints a string literal through `main`'s console: the first program
  that ran (docs/design/lowering.md §8 step 2).
- `interpolation` is string literals end to end (lexical.md §7.1, types.md
  §2.7, §2.8): the escaped quote and backslash, a backslash sequence kept
  as written, `\%name` with a primitive and with an implicit conversion,
  one beside another and before identifier punctuation, and a literal
  passed to a concept parameter, read twice and passed on. A block run
  before the literal is read changes the value it interpolated, and the
  text keeps the value it had when the literal was written.
  `String.escaped` reads `\n`, `\t` and `\\` in the literal's text and
  not in a value interpolated into it. A field constructor given
  its entries out of order runs an interpolated value's implicit conversion
  in written order, and two spawned literals that differ only in where a
  site falls beside a written `\%` each get their own function.
- `escapes.cgt` is every escape `String.escaped` reads, `\n`, `\t`, `\r`,
  `\0` and `\\`, in the text constant it lowers to, beside the plain
  constructor keeping the same sequences as written (types.md §2.7).
- `counting` is step 2 of docs/design/lowering.md §8: scalar arithmetic, verbs
  that call verbs, and the fixture's own `if`, `elif`, `else` and `to` expanded
  where they are called. Every check it makes prints `yes` when it holds.
- `math` is every `@math$` function on each type it takes (math.md §2):
  shift and rotation counts at and past the width, zero's leading and
  trailing zeros, `abs` of the most negative integer, `sqrt` below zero,
  rounding ties and signed zeros, an `fma` that a multiply and an add would
  round differently, `copySign` with a NaN, and `min` and `max` with a NaN
  and with both zeros, in a build that folds the exact functions and one that
  does not. The approximate functions are held to within a tolerance of the
  true value, since their last digit is the C math library's.
  `math.optimized.cgt` shows the exact functions folded and the approximate functions
  left as calls. Every check prints `yes` when it holds.
- `operators` is the derived operators of operators.md §2.3 on declared
  operators, written over `@operators$`: each gives its value, and a `a b`
  line shows its operands ran in written order however the desugaring passes
  them. Then `and` and `or`, operators that take a literal on either side,
  through the derived forms too, and numeric literals whose digits a `'`
  separates. Every check prints `yes` when it holds.
- `scalars` is every `@operators$` function on each type it takes, `F32`
  rounding, division by zero, and every conversion between two scalars
  (types.md §2.9), saturating truncation included, each
  checked in a build that folds it and one that does not. Every check prints
  `yes` when it holds.
- `shapes` is step 3: value structs of several members, variants and enums,
  copies, member reads and stores, `mut` subjects, `match` and enum maps. Every
  check it makes prints `yes` when it holds and `no` when it does not.
- `resolvedReferences` resolves a local into a handler whose call returns an
  `&`, which gives a reference to the local, so a write through the result
  writes the local itself.
- `outcomes` is step 4: aborts, `?` and `??` handlers, `resolve`, `match`
  handlers, case reads and `guard`. Every check prints `yes` when it holds and
  `no` when it does not; the check after a `guard` in the same block is never
  reached.
- `hosts` is step 5: reference types hosted in their scope's arena, moved and
  written in place, with every way out of a hosting block draining its arena.
  The runtime stops the program if a scope drains out of order or is left open,
  so a missed drain fails the run.
- `guests` is step 6: `&T` minted, read and written through, passed, returned
  and stored, following its host through moves, stable overwrites, merges and a
  variant payload's float.
- `texts` is step 7's strings: `@primitives$String` handles that own their
  bytes, joined, compared, printed, hosted, moved, guested, overwritten,
  floated, returned, discarded and aborted with. A checked drain stops a
  program that ends with a block still out.
- `lists` is step 7's lists: pushed to, measured, indexed and written at an
  index, of scalars, strings, hosts and lists, under a generic type with a
  declared subscript. Guests follow hosts into a list and through its growth.
- `blockValues` is block arguments that receive a value through a binder
  `(name);` (control-flow.md §2.5): `@controlflow$repeat` passes pass numbers
  1 through the count, and `@controlflow$run` passes a value once. `loop`,
  `loop(start, end)`, `guard` and `in` are declared as control-flow.md §3.4
  states them for `core`, and run nested and with zero passes; `in` reads
  owners in a list in place and
  hands a list's references on as themselves. Blocks without a binder ignore
  the value.
- `namedGeneric` is named constructors on a generic type (types.md §3.4):
  `Vector2[T].zeros(T Type)`, given its type as an argument (generics.md
  §5.3) and converting `T(0)`, built at `I64` and `I32`, and
  `Vector2[T].splat`, which infers `T` from its argument. `namedGeneric.cgt`
  shows each call written out as a record of its own instance's width.
- `mouldConstructors` is constructors on every mould (types.md §3.1,
  adt.md §2.2, §3.3): an enum's anonymous, named and implicit constructors
  return members, a variant's return cases beside its case forms, and a
  `#enum` and a `#variant` declare them as well.
- `veiledValues` is a generic body that reaches a value of its type
  parameter only through verbs (generics.md §3.8): `T()` and `T.at(...)`
  built at a struct, an enum and a variant, an operator on a `T`, and a
  function `Weighed` requires, `weight(x)`, at a struct and an enum.
- `associatedConstants` is constants declared after a type (types.md §3.4):
  `Synth.voices` read after its type, and `T.voices` read in a generic body
  through a kind that requires it (generics.md §3.11), at two types.
- `associatedAliases` is aliases declared after a type (types.md §3.4):
  `Soldier.Rifle` named and read through, `T.Rifle` in a generic body and
  a generic struct as a veiled type of kind `Weapon`, and
  `T.Ammo` as exactly `Int` (generics.md §3.8, §3.11).
- `typeValues` is a type passed to a call as an applied type or a
  reference (generics.md §5.3): a generic bag makes an empty
  `@primitives$ListRef(Pair[T])` over its own parameter, pushed to and read
  back at `Int`; the same list over `Pair[Int]`; and a constructor at `&Port`
  and `Pair[&Port]`, and `Array[Int, n]` over a number parameter `n` that
  only the passed type writes; and a verb type, a generic list of callbacks
  `@primitives$ListRef([T|T])` run at `Int`, and `@primitives$ListRef([Int|Int])`.
  A function takes a type the same way: `emptyOf(T Type)` makes a list of a
  type the package does not own, at `Pair[Int]` and `[Int|Int]`;
  `pairsOf(T Type)` passes its own parameter on as `Pair[T]`; and
  `zeroOf(T Type)` returns `T(0)` at `I64` and `I32`. A method,
  `port:tallied(Pair[Int])`, passes the type it is given to a constructor,
  and a `mut` one, `ports!grow(Pair[Int])`, takes a type beside its subject.
  `typeValues.cgt` shows the list built at `Pair[I64]` inside the bag's
  instance.
- `pushRuns` is runs of pushes onto a new list, each given its room at its
  first push (`Loop_shapes.runs`): one that fits the first block a scope makes
  itself, two that take the runtime's room, one pushed past its run, one a
  read cuts short, and one under a loop.
- `boxes` is step 7's boxed members: value types that contain themselves,
  copied whole, a reference chain whose guests hold while it moves, and case
  reads of boxed payloads. `Solo`, a struct whose one member is boxed, is a
  single address, so reading one out of a list takes the snapshot's acquire
  load.
- `distinctTypes` is distinct types of declared types (types.md §5.1):
  a distinct type of a reference struct built by its own constructor, one
  of a value struct, which a copy keeps apart from its source, one of a
  struct whose layout orders its members by alignment, a generic
  distinct type `Wrap[Pair]`, one of a variant whose payload is boxed
  because it leads back to the variant, `Chain`, which wraps `Opt[Chain]`
  and so leads back to itself, and a variant `Ring` whose payload is a
  distinct type of `Ring`. Each reads its members and matches
  its cases as the type it wraps.
- `longChain` is a chain of 300 distinct structs ending in an `Int` and a
  `String`, held beside a `&` member. However long a chain of types that
  does not grow is, its layout, its owned blocks and what a write reaches
  through its references are found, with no limit on its length.
- `removal` removes lists' elements with `remove`, which keeps the order of
  the rest, and `swapRemove`, which moves the last element in: of scalars,
  strings, owners and lists, each removed element kept, settled, pushed back
  or left to die where it was removed, a list emptied and grown again, and a
  list that is an element, removed from with an index that grows the list
  holding it, which the call locates only after the index runs. A list made
  by a call runs before the index, which prints `list index`, and a list of
  `Unit` only changes its count.
  `removalFolded` is removals the optimizer runs while folding. `removeRange`
  removes past a list's end, which stops the program as reading there does.
- `reflists` is a list of references, `@primitives$ListRef[&T]`: pushed from
  settled owners and from a reference, read and repointed by index, written
  to through an element, and removed from by `remove` and `swapRemove`,
  which hand the reference back; a generic owner over a `ListRef[T]` filled
  with an `&` type, and an `ArrayRef.roaming` literal of references. Then
  `List`, `ListRef`, `ListRef.refs` and `ListRef.roaming` built from
  literals, and an `Array` made by `Array.fill`.
- `literalLists` is lists made from an array literal by a verb written out
  where it is called, or by a spawned call (docs/design/lowering.md low-L11).
  The literal's elements own blocks: strings joined when the program runs,
  lists and structs that hold a string. The list owns the only copy of each
  element, so a checked build ends every block at the drain. Literals of
  scalars, references and owners are covered too.
- `headers` writes list elements, and what they own, between reads that need
  the list's current count or block: a field written and read again through
  the list, a push that grows the list between two reads of one element, a
  `swapRemove` between two writes at one index, lists in a list whose
  elements are pushed to, and a type holding a list beside a scalar. Its
  sizes come from the `arguments` file, so the optimized build leaves the
  loops for LLVM, which is told a list's header is not an element
  (docs/design/lowering.md §9). Every check prints `yes` when it holds.
- `range` indexes past a list's end: the program stops with status 1 after what
  it wrote so far, and writes the reason to stderr. `rangeZero` does the same
  with index 0, below a list's first element, and `sortByRange` with a
  `sortBy` position outside its keys, in a list of one element.
- `regions` is each scope's dynamic region: a value that leaves a scope --
  returned, left from an arm, aborted with, stored or pushed from an inner
  block -- takes its blocks out before the scope drains, and a checked drain
  that finds one still out stops the program.
- `keeping` is step 12: which callees keep what they are given
  (docs/design/lowering.md §9). A constructor that moves its `^T`
  parameters into its result, a function that builds a roaming result, and
  one that pushes into a list its caller lent open no arena, and `keeping.cgt`
  shows their owners held in slots of their own. A callee that drops a
  parameter keeps its arena, and so does a loop that moves fresh owners into
  it, on every pass; a value parameter whose last read copies it into the
  result takes a fresh argument, or a local the caller does not read again,
  and copies any other place where the call is; a function that lends
  a slot to a callee with an arena keeps its own; and a spawned call builds
  its result over the spawning context's blocks. Every check prints `yes`
  when it holds, and a checked drain stops a program with a block still out.
- `movedOut` moves a value that owns a block out of a local of the
  function's own on a `return`, an `abort` and a return to an expansion,
  where `movedOut.cgt` shows a take; a local lent to a spawned call keeps its
  copy.
  Every check prints `yes` when it holds, and a checked drain stops a
  program whose moved local's blocks are ended twice or left out.
- `lastReads` moves a value local where it is read for the last time: into a
  field, a stored argument, a list, each branch of an `if`, and each round of
  a loop. `lastReads.cgt` shows a take at each, and a copy at each read
  followed by another: the next round, code after both branches,
  a borrowing binder, an earlier operand, a spawned call. Every check prints
  `yes` when it holds, and a checked drain stops a program whose moved
  local's blocks are ended twice or left out.
- `spawns` is step 8: calls started with `spawn` run on the pool's threads.
  Their results come home when read or when their block drains, which waits for
  every call spawned in it, and a checked drain stops a program that ends
  with a block still out.
- `lambdas` is step 9: lambdas lifted to functions, held by lambda-variables
  in a body and at package scope, passed, returned, stored in a member and an
  enum map, called through and spawned, with an abort, a subject, a string, a
  host and a guest. Every check prints `yes` when it holds and `no` when it
  does not.
- `arrays` is step 10's fixed arrays: built from a literal, read and written
  at an index, copied whole, held in a struct, a host and a variant, and a
  type that boxes itself through one; a number parameter read as its number;
  and `@primitives$I32` arithmetic, which wraps at its own width. Every check
  prints `yes` when it holds and `no` when it does not.
- `fillIndex` is `@primitives$ArrayRef.fill` with a lambda that takes its
  position as a type with an implicit constructor from `@primitives$I64`
  (spec generics.md §8.4): called directly, through a wrapper whose `fill`
  introduces its element type at the return slot of `make`'s type (§3.2),
  for values and for owners, and many times in a loop, which returns every
  block it made. A parameter slot's introduction is read off a function
  value too. Every check prints `yes` when it holds and `no` when it does
  not.
- `arrayMaps` is `@primitives$Array.map` and `@primitives$ArrayRef.map` (spec
  generics.md §8.8) in each of their forms: with and without the position and
  the state; over values, owners and references; with elements and states
  that own blocks, hold references, are too large to pass by value or take no
  storage; over arrays of no elements; and through a wrapper. It runs with
  the `arguments` file's lines, so no build folds the checks. Each prints
  `yes` when it holds.
- `mapStops` stops in the lambda of a `map` after two of four strings are
  made. `mapInPlace.cgt` shows an array of numbers filled in the slot its
  value is read from, and an array of strings filled in a slot the scope
  holds.
- `bounds` indexes past an array's end: the program stops with status 1 after
  what it wrote so far, and writes the reason to stderr. `boundsNegative` does
  the same with a negative index.
- `stackPush` and `stackPop` run a worker that keeps its own stack in three
  lists, popped at the top of each step and pushed by a method, the shape of
  plb2's bedcov (zane-lang/compiler#397), with the walk inlined into `main`'s
  loop so the stack's height is a value the worker's loop carries. The walks
  that fit print their sums; then one pushes past the lists' end
  (`stackPush`) or pops an empty stack on its first step (`stackPop`), and the
  program stops with status 1, in every build: the optimized builds check the
  pop on the way into the loop alone (`lib/codegen/carried_checks.ml`).
- `stackShrink` runs the same worker, and on its third walk each step removes
  a cell from the first list before it pops. The list's size falls below the
  stack's height, and a pop reads past the list's end and stops the program
  with status 1, in every build. The pop's check compares the height with a
  size that changes inside the loop, so the optimized builds keep that check
  in the loop (`lib/codegen/carried_checks.ml`).
- `mainAborts` aborts `main`, whose abort type is `@primitives$String`: the
  program ends with status 1 after what it wrote so far, and writes the
  message and a line feed to stderr (packages.md §6.3). `mainAbortForwarded`
  passes on, from its handler, an abort with a message joined at run time, out
  of a `main` that returns a value. `mainAbortTypeReturns` declares the abort
  type and returns: status 0, its string result dropped by the start function.
  `mainAbortsEmpty` aborts with an empty message: a bare line feed on stderr.
- `defaults` is step 10's field constructors: called as verbs whose bodies
  run, with an entry left out given its default, the entries run in the
  order written, a generic constructor's defaults per instance, and a
  constructor expanded where it is called.
- `constants` is step 10's package constants: each made once before `main`,
  one reading another made first whatever their order, a string that owns
  its block, a host a guest names, and a value struct, read from a verb and a
  spawned call.
- `inferredConstants` is package constants declared with a bare generic type
  name, `numbers Array([...])`: each takes the type's arguments from its
  value, as a local does, including a constant read in a verb declared
  before it and one whose value names a later constant with a bare generic
  type name.
- `entryArray`, `entryString`, `entryStruct` and `entryUnit` are a `main`
  that returns an `Array[I64, 10]`, a `String` that owns its block, a
  `#struct` that owns a list, and `Unit`, which the start function discards
  (docs/design/lowering.md low-L16). Each `...Constant` twin adds a package
  constant nothing reads, which once changed which entry the runtime called.
  `entryWide` returns an `ArrayRef` of 65,536 `I64`s, too many parts to load
  as one value: the start function holds it in a frame of its own, as any
  dropped owner is held, rather than in a slot of the machine stack.
- `spawned` is step 10's spawned calls that need a function made for them: an
  intrinsic method, verbs expanded where they are called because they take
  literals, an array literal among them, one that aborts, and one with a
  `mut` subject; and a spawned call bound to a `mut` function type.
- `spawnGrouping` is a map literal given to a spawned call after another
  argument: the earlier argument runs first, then the literal's entries,
  then the grouping by the key type's `==`, all on the caller's thread
  before the call starts (generics.md §8.7). `spawnGrouping.cgt` shows the
  comparison ahead of the spawn, which the printed order alone cannot.
- `spawnSubjects` is spawned `mut` calls whose subjects own blocks, in the
  shapes `spawns` does not reach: a list's element, a subject passed to a
  function value, a spawned call that spawns on its own subject and on a
  local of its own, one that aborts after writing its subject, a reader
  spawned before the writer and one still out when its scope drains, the
  same local spawned on again, alone and from a loop, a result that owns a
  block it took from its subject, an intrinsic `mut` method spawned on a
  local and on an element reached through an owner, and a package constant
  that owns a block read from a spawned call. Written for subject regions
  (docs/experiments/subject-regions), which a checked drain of the nested
  case once stopped. Every check prints `yes` when it holds and `no` when it
  does not.
- `references` is step 10's `&` written before a place, minting and copying
  guests, and `main`'s console passed where a guest is wanted.
- `probed` keeps running what the memory-semantics probes
  (`tests/memory-probes/`) found broken: an `&` element read from an
  `ArrayRef`, and a recursive value 30,000 boxes deep built, copied,
  overwritten and destroyed, which the runtime walks in a loop rather than
  on the C stack, a 512 KiB array, moved as memory, and an element store and
  a `!` call on an element whose value grows the list, which find the element
  only after it has moved.
- `folding` is stage 5: what an optimized build computes at compile time.
  Each scalar at its edges, strings, values, an abort, a list and a boxed
  value built and measured inside a call, a list and a boxed value a call
  gives and the program then changes, recursion, a `mut` call, a function
  value and spawned calls. Every check prints `yes` when it holds, so the
  unoptimized build, which folds nothing, shows the folded build is right.
- `comptimeCalls` is calls marked `comptime` (docs/design/comptime.md),
  evaluated in every build: a result of each kind of value, package
  constants made by marked calls, a marked call in another's arguments,
  calls on a constant and through function values, both handler forms, the
  build's arguments, which its `flags` file gives, locals of the verb a
  marked call is in, and a loop several times
  past one fold's step budget. `comptimeCalls.cgt` is the unoptimized tree,
  each value built in. Every check prints `yes` when it holds.
- `runs` is a run of statements folded whole: a sieve makes a list, marks it
  in place and reads it, and the optimized build keeps only what it printed.
  A list still named after the arguments are read stays for the program.
  Every check prints `yes` when it holds.
- `heldFolds` is a value folded where a scope held it (docs/design/
  optimization.md opt-O7): a list a call makes, held as the argument of a call
  that copies it, folds to its pushes and is held by the same scope again,
  so the checked optimized build ends its block at the drain. The program's
  arguments keep the rest of `main` from folding. A local that folds to a
  string literal is held in no slot, though a branch moves the literal.
- `replayed` is what stage 5 keeps: output made while a value is computed,
  replayed in order; calls past the step budget, the depth and the size cap,
  left to run; a slot read when the program runs, after a store made by
  code that folded; and the values the optimizer still knows past a call left to run: a value
  it is given no address of, a string a `mut` call changed among them, but
  not an owner it reaches through a reference stored in another.
- `doubling` is output replayed from a remembered call, charged and capped
  (docs/design/optimization.md opt-O6): a call that makes its previous level
  twice and prints once at its base folds to its prints at ten levels, stays
  runtime code at seventeen levels of empty prints, which pass the output
  cap, and stops at the cap at forty levels, behind a condition that is
  false when the program runs, rather than make 2^40 outputs.
- `largeArrays` holds arrays of 2,000 elements in a struct, which codegen moves
  as memory: a field read beside the array, copies that a later write leaves
  alone, and arrays of constants and of zeros.
- `lentArrays` is arrays of 600 elements given to verbs written out where they
  are called (docs/design/lowering.md low-L11): a loop over a field that writes
  the field beside it or returns early, a loop over a member of a list's
  element, a block's binder copied and changed, a pair assigned from its
  own halves swapped, a `mut` verb with a block, a constant, and a `match`
  binder. Each check prints `yes` when it holds.
- `lentWriteBack` is a large field that a spawned call may write back, which a
  verb written out where it is called reads as a snapshot, beside one it reads
  in its place. Each check prints `yes` when it holds.
- `heldArguments` is large arguments of calls that run their arguments before
  the call itself (docs/design/lowering.md low-L11), which the compiler holds by
  address: `!` calls on elements of a list, an array and a `ListRef`, on an
  element of an element's list and on a field of an element, given a local, a
  field and another list's element; a later argument that grows the subject's
  list; a comparison with swapped operands; a field constructor with its
  entries out of order; and a spawned call given a map literal. The order in
  which the operands run is recorded and checked. An owner and a reference to
  it are each given to an `&` parameter and to a borrow. Each check prints
  `yes` when it holds.
- `heldCopies` is the large values such a call still copies: a field that a
  spawned call writes back while another reads it, and the index of a subject
  or of a store's destination that a later argument writes. Each check prints
  `yes` when it holds, and `no` when the compiler lends the place instead.
- `stringArrays` is arrays of strings described by one position each
  (docs/design/lowering.md §9, "Each type's walks"): an `ArrayRef` of
  100,000 strings filled, moved and dropped twenty times over, one of 50,000
  overwritten, and a value array of 20,000 strings, four arrays deep,
  copied whole and changed. Each pass sums its strings read back as
  numbers, and each check prints `yes` when it holds.
- `walks` is values nested deeper than an emitted walk calls itself
  (docs/design/lowering.md §9): a countdown a thousand boxes deep made,
  copied and overwritten by deeper and shallower ones, a variant whose
  cases own a string or a deep countdown, a list of deep values, a deep
  chain of owners each naming a string, and a spawned call's deep result.
  Past the depth each walk hands the rest on to the runtime, and the
  checked drains stop the program if a block is missed or returned twice.
  Every check prints `yes` when it holds and `no` when it does not.

`constants`, `counting` and `zero` also show the tree an optimized build
makes of them.

- `frames` is a scope's frame (docs/design/lowering.md §9): one of 1.5 MiB,
  larger than the guard after a context's range, and frames of 512 KiB and
  1.5 MiB a few deep, within the default range. Every check prints `yes`.
- `deepFrames`, `wideFrames` and `spawnedFrames` nest frames past a range
  their `flags` make 2 MiB: frames of 512 KiB that fault in the guard,
  frames of 1.5 MiB that the check before placing them stops, and frames in
  a spawned call's context. Each stops with status 1 and an error naming
  the range and its manifest field.
- `recursion` nests calls without end, and stops with status 1 when the
  machine stack is full, rather than crashing.
- `byteMemo` is a doubly recursive function of a `U8` with a `U8` result,
  which gets a table (docs/design/memoization.md memo-M1) whose key and result
  are one-byte scalars widened to a word and narrowed back. Without the
  table, `fib(90)` would not finish.
- `literalElements` passes array literals of bare literals where the
  element type is fixed: each element converts through its implicit
  constructor, in place, through verbs that pass the literal on once and
  twice, and where a `T Type` argument before or after the literal fixes the
  element type; then a body that builds an array of its literal's length
  `n` and reads it at a position, and a spawned call given a literal.
- `conceptParams` lets a concept type fill a type parameter: generic verbs
  pass on an array literal of literals, a nested one and string elements,
  each converting where it meets a fixed type (a bare literal converts at
  a fixed-type call directly, since a generic body passes a value of its
  type parameter to no fixed-type parameter, generics.md §3.8), a nested
  one at every level, in place, passed on and spawned; an argument
  at a bare occurrence converts to the type a marked one fixes; a literal
  selects a generic overload over a concrete one; and map literals' keys
  and values convert in place, passed on by a concept parameter or a
  generic one, interpolated and spawned; a map value that is an array of
  stored elements runs each element once though nothing reads it, and a
  spawned call takes such an element as a parameter; and the keys of a map
  whose values are literals are read without storing the values.
- `listAppend` copies a range of a list onto the end of another
  (`appendRange`) and of itself (`appendOwn`), doubling a list past its
  first block's room so a list's own range is read after the block grows;
  then appends in a loop, and onto a list that is an element, located once
  and only after a start that grows the list holding it; and copies a list
  of enum values, which own no block.
- `listSort` sorts lists of integers in place: a thousand 32-bit ones over
  eight keys, past the sizes insertion sort and the pivot's medians of
  medians take, and 64-bit ones in descending order, which one pass sorts;
  each result is checked whole, every neighbour in order and every key kept.
- `parseRange` reads numbers from ranges of an argument's bytes with
  `parseF64At`: ones the quick path rounds, ones past 2^53 or 19 digits
  the C library rounds, and ranges that spell no number.
- `listRanges` compares ranges of a list with `sameRange`, against its own
  later range and another list's, and hashes them with `hashRange`: equal
  ranges of every length up to past a 32-byte block hash alike, and a
  range's last element counts.
- `listOrders` copies a range of one list over a range of another with
  `copyRange`, at either end and of no elements, and sorts a hundred
  `I32` indices by the `I64` keys they name with `sortBy`, keys repeating
  in runs ascending, descending and flat, checking the order is stable.
- `byteSets` makes byte sets with the `@primitives$ByteSet` constructor, from arrays of 256 flags
  filled and then marked in place, and searches strings with
  `findAny` and `findPair`, one set of each kind the runtime tests a
  block of 16 by (a few members, a few non-members, a run, any other), in
  texts shorter than a block and longer than several, finding the first
  position counted from 1 or 0; and hashes equal strings made apart alike
  with `hashBytes`.
- `files` is the program's files (effects.md §6.7), in a directory named from
  the monotonic clock and the number of the attempt; a program that finds the
  name taken makes another attempt, and stops with `failed with 3` after 100,
  so that the builds the suite runs at once each work in their own: a file
  written, read back, appended to, emptied and made by an append, the file kind
  of each path, a directory listed in bytewise order with a directory among its
  files and listed empty, a rename over an existing file, each failure aborting
  with its code (nothing there, a file listed as a directory, a full directory
  removed, a path with a zero byte), and everything removed again; and, in a
  `comptime` call, the build machine's files: the fixture's own source, its
  directory and a missing file, read from the directory the build runs in.
- `mapEntries` reads a map literal's keys and values as lists
  (generics.md §8.7): one element per entry written, a repeated key
  included, in written order; each entry run once, key before value, though
  the body reads the literal twice; string keys; owners moving into a
  `ListRef`; and a spawned call, whose entries become its arguments.
- `mapRefValues` reads a map literal's values as references with
  `ListRef.refValues` (generics.md §8.7): settled owners, `&` values, and
  both in one literal (syntax.md §2.10); the owners stay put, so a later
  write to one shows through the list; and a `@concepts$Map[K, &V]`
  parameter passed on to `List.keys` and `ListRef.refValues`, each entry
  run once, key before value.
- `workers` runs workers (control-flow.md §3.7) through methods on a
  subject of any type: a step run until it returns false, with a limit
  read from the arguments so that no build folds it, one that returns false
  at once and runs once, one that returns `@primitives$Bool` itself, one
  whose subject owns a block, `register` waiting a millisecond for its timer
  between steps and not at all for an interval below one, a subject's own `work`
  preferred to the `work` for every type, and a spawned worker, which its
  scope waits for before the subject is read, spawned through a method and
  as the intrinsic itself. A worker used as a value is its `Unit`.
- `waits` holds the pool's waits to concurrency.md §3.4: a wait holds back
  only its caller, however many wait at once. With the pool at one thread,
  eight calls wait at once in a `register` while a queued `fib` still
  runs, and eight calls each join two calls that other threads may be
  running. Before `main`, making one package constant spawns eight readers
  of another, whose maker waits for calls it spawned while the other
  readers wait for the constant. Each wait on a pool thread has a stand-in
  thread (`runtime/spawn.c`, `zane_block_begin`), so the program finishes
  however the pool schedules the calls.
- `workerPools` runs worker pools (concurrency.md §6). Ten counters
  publish 55 events to a funnel, which sums them into a reference-typed
  state that owns a list and holds the console, and checks each counter's
  events arrive in order, with four threads and with one. A step writes
  only its element, so every other check a worker makes is an event its
  pool's funnel prints through a state holding the console (§6.4, §6.5).
  Elements that own a list each check it in their last step. One worker
  waits on a timer and one on an always-ready source. A worker started
  with no source wakes only when the funnel changes the state, which a
  second worker changes by publishing from calls it spawns. The elements
  and a value-typed state are read while the steps run. Two elements hold
  an `&` to a package constant and sum its list, one started directly and
  one through a verb whose `&` parameter its caller fills with the
  constant. Each pool's scope prints `drained` after it ends, so the
  golden file shows that the scope waits for every line its workers
  print.
- `finishedPools` is `finish` (concurrency.md §6.8). Two workers each
  publish 3, 2 and 1 to a funnel that sums them into a reference-typed
  state holding the console, which prints the sum, 12, through the state
  `finish` returns. A value-typed state is returned from a verb that takes
  the pool, its events counted whole; a scope finishes a fresh pool on
  each of twenty passes; and a pool without state finishes to a `Unit`.
  Each scope prints `drained` after it ends: a finished pool has left it,
  so it neither waits for the pool again nor ends it twice, which a
  checked run would catch.

## Rejects

Each package under `fixtures/reject/` is a program semantics accepts and
lowering refuses, and `golden/reject.NAME.err` is the error lowering reports.
There is one for each construct lowering does not handle yet
(docs/design/lowering.md §7), so implementing one changes its golden file, and
so does a refusal that stops firing by mistake:

- `valueFlow` uses a control-flow intrinsic as a value;
- `unitFuture` stores into a spawned call's `Unit` result.

`literalRange` is a refusal of the program itself: a literal too large for
its primitive, which reaches the primitive through a verb's literal parameter
and so is found only where the verb is written out.

`textOfInts` is a refusal of the program itself too: `@primitives$text` on a
`List[I64]`. The intrinsic is generic, so that `core`'s `List[U8]` passes,
but it copies the list's storage as the string's bytes, so lowering takes
only a list whose elements are each one byte.

`refusedInInstance` is the refusal of `textOfInts` inside an instance of a
generic verb, so its error carries the instance's chain as a note, as an
error pass 5 or an analysis finds inside an instance does. `refusedInLambda`
makes the same refusal in a lambda written in the instance, which lowering
lifts out and lowers after the instance's body. `refusedInBlock` makes it in
a block the instance passes to a verb expanded where it is called: the block
is the instance's code, so its error names the instance, not the verb that
runs the block.

`appendOwners` is one too: `@primitives$appendRange` on a `List[String]`.
The runtime copies the range's bytes, so lowering takes only elements that
own no blocks.

`sortFloats` is one too: `@primitives$sort` on a `List[F64]`. The runtime
sorts the elements as integers of their width, so lowering takes only lists
of integers.

`rangeFloats` is one too: `@primitives$hashRange` on a `List[F64]`. The
runtime reads the range's bytes, and equal floats need not be equal bytes,
so lowering takes only lists of integers.

`comptimeRefused` is a refusal of the program itself too: calls marked
`comptime` that the compiler refuses (docs/design/comptime.md ct-K7, ct-K9), one
that prints, one that reads past a list's end, one whose handler prints,
one that prints only on a branch its evaluation never takes, one whose
argument prints, one given a function value that prints, one that writes a
file and one that reads a file, each reported at its call.

`hugeArray`, `nestedArray`, `beyondLimit` and `beyondLimitField` are refusals of a type too
large to hold (docs/design/lowering.md §9): an `Array[I64, 4294967296]` and
an `Array[Array[I64, 65536], 65536]`, each 32 GiB, more than the main
context's range of frames, and an `Array[I64, 1152921504606846976]`, whose
size wrapped to 0 before it was checked and is past the `2^48` bytes any
type is limited to. `beyondLimitField` holds that array in a struct beside an
`I32`, whose fields are ordered before the struct is measured.
