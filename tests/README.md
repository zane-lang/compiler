# Tests

One directory per tested component. Each suite has a `just` recipe, and `just test`
runs the compiler, grammar, ambiguity-tool and grammar-generator suites. CI
runs the slower suites separately, so a change that cannot affect the grammar or
the ambiguity tools does not wait on them (`.github/scripts/ci-suites` selects
which suites run from the files a pull request or a queued commit changes).
`ci/scripts.sh` tests that selection, and the merge queue's reuse of a pull
request run (`.github/scripts/tested-tree`), against real Git repositories.
`ci/central_modules.sh` tests `.github/scripts/central-modules`, the check
behind `just check-central-modules`, against a copy of `lib/`: each kind of
change the check exists to catch makes it fail, and the forms it allows pass.

## `just test-compiler`

The compiler itself. `just test-compiler-part PART` runs one part of it:
`objects`, `codegen`, `ffi` and `runtime` run those directories' golden
files, `rest` runs the other directories' golden files, and `scripts` runs the
Python suites and the memory probes. CI's Windows jobs run one part per runner.

- `dune runtest` holds the golden files in `parser/`, `semantics/`, `parity/`,
  `codegen/`, `ffi/`, `runtime/`, `objects/`, `unit/`, `nesting/` and `code_map/`. The span files in
  `parser/golden/` and `semantics/golden/` are the only place a moved span or a
  rewrite that stopped happening shows up: the Python suites check whether a
  file parses and what shape it parsed to, never where a node is or what the
  desugared or typed tree looks like. Read the diff, check that each moved
  span still covers what its node stands for, and accept it with
  `just promote`.
  - `unit/` tests the shared helpers directly, so a broken one is named rather
    than found in a diff.
  - `differential/` compares the compile-time evaluator with the two other
    implementations of what it computes: each runtime function's C body in
    `runtime/` (`runtime_corpus.ml`), and the code codegen emits for each
    CGT node (`agreement.ml`), each on a corpus of edge values.
  - `nesting/` holds `just check-nesting`'s count to small fixtures.
  - `code_map/` holds `just code-map`'s graph of two fixture libraries, a
    stub file and a runtime part to a golden file, and the tool's list of
    match sites and default arms in `fixtures/defaults.ml` to two more.
  - `read_sets/` holds the table of each checker pass's capabilities in
    [`docs/design/semantics.md`](../docs/design/semantics.md) §3 to the
    passes' `reads` types, and compiles probes that each must fail: a read
    outside a pass's list, and the other ways around the list.
  - `ffi/` holds packages with C code ([`docs/design/ffi.md`](../docs/design/ffi.md)).
  - `parity/` writes each fixture's declarations once in a function body and
    once at package scope, and fails when the checker reports different
    diagnostics for the two placements, since the language gives a local and
    a package constant one meaning (`parity/parity.ml` describes the fixture
    format). Its golden file holds the diagnostics both placements share.
- `parser/syntax_test.py` checks parser acceptance.
- `code_map/code_map_test.py` runs `just code-map`'s tool over the compiler
  itself and checks the stage order, the stub and runtime links, and the page;
  run on Linux only.
- `runtime/valgrind_test.py` runs `runtime/faults.c` under Valgrind, which
  `dune runtest` built, and holds it to the same golden file; skipped
  where Valgrind is not installed.
- `dev/wrapper_test.py` checks which arguments the `zanec` command of the pixi
  environment (`dev/bin/zanec`) expands as paths and which it passes as written.
  It runs on Linux and macOS, where that command exists.
- `lsp/lsp_test.py` starts `zanec --lsp` and drives it over the Language
  Server Protocol against the project in `lsp/fixtures/project/`
  ([`docs/design/language-server.md`](../docs/design/language-server.md)).
- `tiers/` runs tiered builds ([`docs/design/tiers.md`](../docs/design/tiers.md))
  as `zane run` does: a program moving to tier 1 while it runs, the libraries
  the runtime refuses, and the cache.
- `memory-probes/run --check` holds each probe to its committed `NAME.out`. It
  fails on any difference, on a probe that failed to build, and on one whose
  optimized build differs, unless the probe's `EXPECTED` file permits it. To
  accept an intended change, run `tests/memory-probes/run` without `--check`
  and read the `git diff`.
- `memory-probes/reclaim.py --check` holds each allocating loop to the same
  peak RSS at 10,000 and 1,000,000 iterations, or at a case's own two
  counts where each iteration does much work, and its leaking control to
  clear growth.

## `just test-grammar`

The grammar's ambiguity regressions in `grammar/`: token sequences with a fixed
number of derivations, and the tree each unambiguous one groups to, plus the
conflict census that [`docs/ambiguity/proof-obligations.md`](../docs/ambiguity/proof-obligations.md)
keeps. Every check expands the grammar afresh, a few seconds per case, so this
is the slow suite.

## `just test-ambiguity-tools`

The ambiguity tools' own tests in `ambiguity/`: the search engine on small
grammars, the search CLI and its profiles, and the visible-stack proof's
checker. They test whether the tools are right, not whether the grammar is.

## `just test-grammar-generation` and `just test-highlighting`

`highlighting/` tests the generator that turns `grammar/` into the compiler's
and the editors' files. `test-grammar-generation` checks the committed
generated files are current and runs the generator's unit tests.
`test-highlighting` also runs the editor grammars against the compiler parser.
It needs `tests/highlighting/requirements.txt` and the pinned Tree-sitter CLI
(`npm ci --prefix editors/tree-sitter-zane`); the Typst and Neovim consumer
tests run when those executables are present.

## `just test-perf`

`perf/` holds programs timed under Valgrind, optimized and plain, and compared
with main's numbers on the `perf-log` branch. The compiler is timed the same
way while it compiles one of them. Linux only; see
[`perf/README.md`](perf/README.md). `just promote-perf` rewrites
`perf/golden/` for a new program or one whose output moved on purpose.

## `just test-windows`

The test programs built for Windows (`dev/bin/cross-programs`) and run
under Wine, as CI runs them on Windows itself, and the programs it builds for
macOS on macOS ([`docs/design/platforms.md`](../docs/design/platforms.md)).
Needs `zig` and `wine64`; set `RUNNER` to run them under another command.

## `just verify-grammar`

Not a suite here, but the grammar's machine-checked proof: the Lean checker in
`formal/` proves the parse relation `parser.mly` defines unambiguous, then
proves the GLR parser's relation unambiguous and maps it onto the source
grammar ([`docs/ambiguity/verification-roadmap.md`](../docs/ambiguity/verification-roadmap.md)).
Needs Lean (elan) besides Menhir, and takes about ten minutes.
