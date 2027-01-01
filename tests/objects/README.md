# Object tests

Libraries built into objects of their own
(docs/design/separate-compilation.md), one object for each package. Each
fixture is one package, except where its entry below names several.
`golden/NAME.cgt` is a library's code-generation tree, which shows each
function's linkage, and `golden/NAME.symbols` the symbols its object defines,
as `nm` lists them without their addresses: `T` for an exported function, `W`
for a shared one such as a generic instance, `t` for one local to the
object, and `U` for one another object defines. `golden/NAME.out` is what a
program linked from several objects wrote.

## Fixtures

- `geometry` is a library on its own. Every function it declares is exported
  under the `!` placeholder, private ones included, and the instance of its
  generic verb that it uses is shared, as are the function and variables of
  the package constant that one of its verbs reads. Its other generic verb has no instance,
  so the object holds nothing for it. Its lambda-variable `double` has a
  type C can call, so the object also defines its adapter and C entry
  (docs/design/ffi.md ffi-F11), which call into the runtime for a context when
  C calls `double` on a thread of its own. The body of its generic verb
  `same` holds a lambda of such a type too, lifted with each instance, so
  that lambda's adapter and C entry are shared, as the instance is.
- `atlas` is a library package that uses `geometry` as another library
  package of the same project, built with it into an object for each. What
  both declare is exported under the `!` placeholder, an instance of geometry's
  generic at atlas's own type included.

  atlas is also built with a stamp of its own while geometry has none, so
  geometry is compiled into atlas's object rather than left to one of its
  own: `golden/atlas.stamped-root.symbols` shows what atlas reaches in
  geometry local to the object.
- `survey` is a program that uses `geometry` from an object geometry was
  built into on its own, with its stamp. Survey's object writes out
  geometry's verbs whose body is one expression and calls the rest, among
  them `shifted`, which takes and returns a struct, calls through
  `double`, which carries geometry's C entry before its code, makes the instances of
  geometry's generic that it needs, at survey's own type and at the type a
  verb it takes in uses, with the adapter and C entry of the lambda in it,
  which merge with geometry's, and its own copy of the geometry constant it reads, which
  merges with geometry's. The program links with geometry's object, and
  every check it makes prints `yes` when it holds.

  geometry's own placeholder object is also rewritten with that stamp, as
  fetching rewrites a release's objects. It must define exactly the symbols
  of the object built from source with the stamp, and survey links with it
  the same way. geometry is rewritten the same way for macOS and Windows on
  x86-64 and ARM64, and held to the stamped build for each.
  `golden/geometry.macos-x86_64.symbols` and
  `golden/geometry.windows-x86_64.symbols` list two of those rewritten
  objects' symbols, showing the instance a weak definition on macOS and in a
  COMDAT on Windows.
- `scaled` is a parameterized library with a foreign verb, built into an
  object of its own with its stamp, and `scaleduser` a program that makes
  the instance `scaled[2]` and calls that verb. The library's object holds
  its C and no glue for an instance it never saw; the program's build
  writes the instance's glue against the C names the object defines.
  `scaledmid` is a library built into an object of its own that makes
  `scaled[2]` too, and `scaledboth` a program that links it and makes the
  same instance: each object holds the instance's glue, shared, so the
  linker keeps one copy.
  `looped` is a library whose foreign method is generic over its context,
  and which calls that method with one type. `looper` is a program that
  calls it with that type and with another. The program's build writes the
  glue of both, and the linker keeps one copy of the glue that `looped`'s
  object holds too.
  `counted` and `counteduser` are the same as `scaled` and `scaleduser`,
  except that `counted`'s
  interface header defines a counter its source and an inline reader share.
  That counter is in the library's object, so the program's build refuses
  to write glue holding a second copy of it.
  `started` and `starteduser` are the same again, except that `started`'s
  interface header runs a constructor and its source holds assembly, so it
  is assembled into an object of its own that already runs the
  constructor. The program's build refuses to write glue that would run it
  a second time.
- `instances` holds the parameterized library `rack`, the library `mixer`,
  which makes an instance of `rack` at a type of the library `tone` and one
  at a type of its own, and the program `player`, which makes both
  instances too. `instances_test.py` checks that each type argument in an
  instance's symbols carries its own package's prefix, and that the program
  links one copy of each function and constant of the two instances.
- `reached` holds two packages of one library, `plain` without C, and
  `native`, whose C calls a function that nothing defines and whose
  `package.coda` names an archive by URL. The program `light` imports `plain`
  alone, so `--reached` lists no `native` for it, and it links beside
  `native`'s objects without that archive. The program `heavy` imports
  `native`, so its link fails. The program `argued` gives a type of `plain`
  as an argument to the parameterized package `cell`, and the plugin
  `plugin`, whose `main` is a method and so no entry point, reaches `plain` through an export line, so `--reached` lists
  `plain` for both.
- `rows` is a library whose code makes and grows a list, and `rower` a
  plugin and `rowreader` a program that read it from the object `rows` was
  built into. The plugin links only the object built with `--for-library`,
  and the program only the object built without the flag.
- `levels` is a library with an implicit constructor of an intrinsic type,
  and `leveler` a plugin that calls it, linked with the object `levels` was
  built into on its own. `optimization_test.py` loads the plugin's dynamic
  library and calls its export, which a linker makes only when no symbol
  it could export holds an `@`.
- `versions` holds two versions of `geometry` whose `Point`s differ in
  layout, `atlas`, which uses the first, and `app`, a program that uses the
  second under the key `geo` and uses atlas. Each library is built into an
  object of its own with its stamp, and the program links all three. Every
  check it makes prints `yes` when it holds. `golden/versions.ambiguous` is
  the error for atlas's `import geometry` when nothing names the version it
  refers to.

  `geometry11` is a later release of the first version, laid out the same,
  and `remapped` a program that uses it and atlas. atlas's object is
  remapped from the first version onto `geometry11`, keeps no reference to
  the first, and links with `geometry11` alone.
- `doubling` is a program of 24 verbs, each calling the verb below it
  twice. `optimization_test.py` checks that an unoptimized build keeps the
  upper levels as calls rather than inlining 2^24 copies of the first.
- `crossing` is a library of verbs that take and return values of one, two
  and three pieces, whose signatures `abi_test.py` reads for each target and
  with `--pack-aggregates`. A library exports them, so each keeps its
  function even where an unoptimized build inlines it into its callers.
- `poollibrary` is a library whose `pool` makes a worker pool, a few calls
  down itself so that the code in its object makes the pool rather than a
  copy a program inlined. `pooluser`, built apart from it, starts workers on
  that pool whose steps publish the library's event type, which owns a
  list. Each object has its own walk table for that type, and
  `pools_test.py` checks that the program prints the events' sum, in plain
  and optimized builds.
- `kernels` is a program that makes a GPU kernel
  (docs/experiments/gpu-kernels). `kernels_test.py` builds it, plain and
  optimized, and checks that it prints a kernel's shader and stops at bytes
  that hold no value. It also links a program against a library's object, each
  with a kernel of its own, and checks that `toBytes` hands on no byte that an
  overwritten value left. No test runs a shader.
- `layout` is a project laid out in `lib/` and `bin/`: `math`, which `gui`
  and its subpackage `gui.opengl` share, `_shaders`, private to the project,
  and the program `viewer`. Every library package is built into an object of
  its own, exported by its path, as `!gui.opengl$frame()`, and once more with a
  stamp, as a dependency compiled from source is. `viewer` is built from
  source and against the stamped objects, and prints `yes` both times.
  `golden/layout.noisy.err` is the error for a library function that writes
  the console it is passed, which only an entry point's body or a `mut`
  method holding it may, and
  `golden/layout.not-given.err` the errors for `gui.opengl` importing
  packages the driver gave it no keys for.

`optimization_test.py` checks optimized consumers of stamped objects. Its
`optimization` fixture exercises a folded loop, runtime arithmetic and
private helpers, a package constant, mutation, aborts, recursion and a named
lambda. It checks LLVM inlining and that imported ordinary functions have no
definitions in the caller's object, then compares optimized and unoptimized
program output while linking the same unoptimized dependency. It also runs
`survey` optimized and builds the two-version, transitive `versions` graph
with optimization enabled. Its `optimization/filled` program folds lists of
one element, long and short, a list of mixed elements, and 16 zeros of
which the last is `-0.0`: only the long list of one element is pushed by a
loop, the zeros keeping their signs.

Its `weigher` fixture makes an instance of a generic foreign method of
`weighed` and calls C of `weighed` at compile time. The program
`weigheruser` links the objects of both packages and prints `15`.

`thread_vars_test.py` loads 40 plugins into one process, each with a library's
object and C of its own, and calls them on two threads. It checks that each
thread has its own variables of each plugin, and, on Linux, that the plugin
takes nothing from the static thread-local storage that they would share
(docs/design/ffi.md ffi-F21). On Linux a C host also faults on a thread that
never called a plugin, and checks that the plugins' fault handlers pass the
fault on to its own without allocating.

`facts_test.py` checks the facts codegen gives LLVM
(docs/design/lowering.md §9, "What LLVM is told"). Its `facts` fixtures are
`cells`, a library whose verbs write list elements through an owner and read
them again; `quiet`, a
program over it that spawns nothing; `busy`, the same with one spawned
call; `pool`, a library that spawns; and `relay`, a program that spawns
nothing itself and calls `pool` as a stamped dependency; `warmer`, a
program that writes back into a cell of a `cells` grid; and `packs`, a
library whose owner holds a packed value with an 8-byte member in it;
`subjects`, a program whose loop reads and writes a struct local's fields
and grows one of its lists now and then; `worked`, a fetch loop run as
a worker, whose subject's frame is placed on two paths; and `handed`, a
program whose functions fill lists in loops and return them. In
`subjects` and `worked` the struct's fields stay in registers across the
loop, and in `handed` each list's count does; both builds of all three
print the results the test expects. Only
`quiet` reads without snapshots: `busy` and `relay` keep them where they
write back, and `cells` built as a library for any program keeps them all.
Built for one program, from the file `--write-backs` writes for it, `cells`
keeps only the snapshots of what that program writes back into: none for
`quiet`, `idle` and `busy`, the hits of a cell for `warmer`. A snapshot in
`packs` is one load aligned to 8, not a call into libatomic.
It also checks that the runtime's functions are declared with the
attributes their rows of `Cgt.Runtime.facts` give them, in a plain build and
after an optimized one links the runtime's bodies, that the runtime's small
list operations are made in line,
that the cell `drop` removes and discards, which owns no block, is held in
no scope, and
that in `quiet`'s optimized build LLVM leaves no index check in `sweep`'s
loop, then runs each program, optimized and not. `culls` is a program whose
`main` removes, in order, from a list of scalar structs and from a list of
strings: the scalar list's moves carry the scalar tag and, in the optimized
build, its loop keeps the count in a register, and the string list's moves
carry none. `pushes` is a program whose `gather` pushes four
scalars in a row onto a list of its own: each element it moves in carries
the scalar tag. `fills` is a program whose counted loop pushes once each
time round through a verb whose body is that push, as `core`'s `push` is:
its optimized build makes room for the whole loop with one
`zane_list_room` before it, and the loop that may return keeps its pushes.
`cases` is a program whose `deaths` tests each element of
a list of packed optional `Int`s, one-byte tag and payload: in the
optimized build that test is a `select`, with no branch on the tag around
the payload's load. `escapes` is a program with two counted loops that
return early: every build marks its arithmetic escape test to be unrolled
twice, and the optimized build unrolls it, while `first`'s loop, which
calls, is not marked. `walks` is a program whose loop calls `find`, a search
through a table it is given that returns from inside its own loop, which
the loop writes out while `main`'s call outside any loop calls it, and
`depth`, which calls itself, `spin`, given only a number, and `weighed`,
whose constructor's left-out default makes it too big, which stay calls;
each build prints the same output. `taking` is a library whose `Text` constructor
copies the string it is given once into the value it makes, and `takes` a
program over it, built against `taking`'s object: the fresh string it
passes goes to a local copy of `Text` that takes it with no copy, the string
it reads again is copied, the instance of its generic `Held` constructor,
which the program shares, takes a fresh string the same way, `named` returns
its local by moving it out, and the library's object still defines `Text` as
compiled and exports no copy. `lookahead` is a program whose `scan` reads
records at indices loaded from another list and branches on each: its optimized
build prefetches 32 iterations ahead and its plain one does not, nor does
an optimized build with `ZANE_PREFETCH=0`; the early reads reach the index
list's 40 entries past the records' end, and its own end, without stopping
the program, while the loop's own read of a bad index still stops it.
`gathers` is the same loop with no branch, which no build prefetches.
`interleaves` looks keys up in a binary search tree, one search an
iteration, in loops an optimized build interleaves
(`lib/codegen/interleave.ml`): a sum, retired in any order, and a push, a
float sum, a store to `out[i]`, a walk's result written over a local and a
sum guarded by its own running value, retired in iteration order, and a
walk whose prefetched index is a local of one step, and two walks that read
their nodes through a container's own `[]` verb, as `core`'s `List` has, while a
search keyed by a running total, a write before the walk and a walk of the
list the loop pushes onto are left alone (`ZANE_INTERLEAVE_REPORT=1` prints
which loops are interleaved). Each build prints the same at counts below, at
and above the 64 that interleaving needs, the float sum's bits included, and
a chain with a link out of range stops the program with the plain loop's
message after the same output.
`payloads` reads a list held in one case of a variant, only in that case's
arm and beside a call; holding the other case, it runs to the plain
build's answer, since no prefetch reads a list's handle through a variant's
payload.
`scans` is LangArena's Sort::Quick partition, whose scans are counted
loops that return after an element or two: optimized, IRCE splits none of
them, and every build sorts to the same order.
`pending` is LangArena's R5 shapes: a loop reading `this.adj[v]` that
pushes onto a list of its own only inside an `if`, as Graph::BFS's queue
does, which reads that list's items and count once before it in an
optimized build; a command dispatch whose one case pushes, called from a
loop over the commands; and a loop that pushes and could read an element
of `this.adj` at an index out of range, which it never reads, so the
program must not stop. Each build prints the same total.

`homes_test.py` checks that a program links every package a call reaches
through its arguments (types.md §3.11, generics.md §3.12). It builds each
library package of `tests/ffi`'s `argumentHomes` into an object of its own,
against only the packages that one reaches, and links the program with them,
plain and optimized: what it prints is what the program built whole prints.
It also checks that one package's associated function on two types of one
name gets two symbols.

`options_test.py` checks what `zanec` accepts for the options that name and
stamp packages. A package name in `--package NAME=DIR` or an `--import` key
is held to the lexer's identifier rule, so `bücher` and `_bücher` bind a
directory and key an import, while an uppercase first letter, a leading
digit, an empty name or a keyword does not. `--stamp` takes only a
well-formed stamp, and a malformed one is a usage error that writes no
object. Its packages are written to a temporary directory, so no file name
in the repository is Unicode.

`arguments_test.py` checks the empty `STEM.arguments` marker that
`--object` writes beside an object when a `comptime` call read the
build's `arguments` (`docs/design/comptime.md` ct-K6). A root whose marked
call reads them, directly or through a library's verb, gets the marker,
also when the build was given no arguments; a root whose marked call reads
nothing gets none; and a second build that reads nothing removes the marker
the first build wrote.

`clock_order_test.py` checks that an optimized build keeps the work a
program times between the two clock readings around it (spec effects.md
§6.6). The compiler adds no barrier at a reading, so the test holds LLVM's
optimizations to the rule: it builds, for x86-64 Linux, `main` timing a loop
once and three times inside an outer loop, and the optimized IR of `main`
must run a loop between every reading and the next, on every path, and run
it after no other reading. Two hand-written `main`s test the check itself,
one whose loop sits between the readings in the text but runs after them.

`memo_test.py` checks calls memoized while the program runs
(docs/design/memoization.md). Its `memo` fixtures are programs, each built
plain, optimized and tiered (tier 1 loaded before `main`), with and without
`--no-memoize`, and each must print the same in all six. `fib`, `ttt` (a board array), `moves` (a variant) and
`constant` (which reads a package constant) repeat their arguments and get
one table each, and so does `zeros`, whose first call of 0 meets an empty
entry and must miss. `tree`, `phase` and `shallowin` mostly do not repeat them. `rejected` holds recursions that are
left alone: one that calls itself once, one that takes a `String`, and one
that prints. `spawning` runs `fib` from two spawned calls at once, which
share its table, as do the threads of `memolibraryuser`, a program that
spawns and calls `fib` in the object of `memolibrary`, a library.
`merged` makes the same call twice, so it gets none in any build, since an
optimizer makes the two calls one, and so does `inlined`, whose first call
is inside a verb written out where it is called, which always runs. `stepped` makes two calls that read the
same local, which a mutating call between them changes through its address,
so they count as two and it gets a table. `apart` makes the same call in two
blocks that may each run without the other, so it gets one too. Every build gives the same functions a
table, so the two tiers of a tiered build emit the same module, every
table starts on a cache line, and none holds more than 256 KiB.
