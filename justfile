# Project actions. `just` lists them by group; tests/README.md lists what each
# suite covers. Run in the pixi environment (`pixi shell`, or `pixi run just ...`),
# which provides the toolchain (README.md, "Setup").

set shell := ["bash", "-euo", "pipefail", "-c"]
set script-interpreter := ["bash", "-euo", "pipefail"]

# The Python that runs every Python suite and tool. CI and grammar/README.md
# point GRAMMAR_PYTHON at a virtualenv holding the grammar requirements.
python := env("GRAMMAR_PYTHON", "python3")

# The pixi environment's own Python, which has lizard (pixi.toml). conda's
# Python on Windows is `python.exe` alone, so `python3` there is whatever
# other Python is on PATH.
pixi_python := if os_family() == "windows" { "python" } else { "python3" }

[private]
default:
	@just --list --unsorted

# --- Building ---------------------------------------------------------------

[group('build')]
[doc('Build everything')]
build:
	dune build

[group('build')]
[doc('Delete the build directory')]
clean:
	dune clean

[group('build')]
[doc('Build everything from clean, and check the generated grammar files are current')]
rebuild: clean build check-grammar-generation

[group('build')]
[doc('Rebuild on every change')]
watch:
	dune build --watch

[group('build')]
[doc('Accept the golden files the last test run moved; read the diff first')]
promote:
	dune promote

# `@check` writes the `.cmt` file of every OCaml module, the executables'
# included, which a plain build leaves out; the map is read from them.
[group('build')]
[doc('Write the code map, an HTML page of how the code fits together, to reports/code-map/index.html')]
code-map *ARGS:
	dune build @check ./tools/code_map/code_map.exe
	_build/default/tools/code_map/code_map.exe -o reports/code-map/index.html {{ARGS}}

# The manifest of the matches over the compiler's tree types
# (CONTRIBUTING.md, "List the constructors a match decides on"), read from the
# same `.cmt` files as the code map.
[group('build')]
[doc('Rewrite docs/match-sites.md, the items that match on constructors of the tree types')]
match-sites:
	dune build @check ./tools/code_map/code_map.exe
	_build/default/tools/code_map/code_map.exe --matches -o docs/match-sites.md lib bin

# --- Grammar ----------------------------------------------------------------

[group('grammar')]
[doc('Regenerate the compiler and editor files grammar/ is the source of')]
generate-grammar: _require-menhir
	{{python}} -m tools.grammar

[group('grammar')]
[doc('Fail if a generated grammar file differs from what grammar/ generates')]
check-grammar-generation: _require-menhir
	{{python}} -m tools.grammar --check

[group('grammar')]
[doc('Dump the expanded LR automaton: --state N, --conflicts, --search NAME')]
explain *ARGS: _require-menhir
	{{python}} -m tools.ambiguity.explain_automaton {{ARGS}}

[group('grammar')]
[doc('Prove the grammar unambiguous with the Lean checker in formal/ (needs elan, ~10 min)')]
[script]
verify-grammar: _require-menhir
	command -v lake >/dev/null || { echo "lake not found on PATH; install Lean with elan" >&2; exit 1; }
	(cd formal && lake build zane-ambiguity-check)
	dir=$(mktemp -d)
	trap 'rm -rf "$dir"' EXIT
	cp lib/cst/parser.mly "$dir/"
	(cd "$dir" && menhir --GLR --dump parser.mly >/dev/null 2>"$dir/menhir.log") || { cat "$dir/menhir.log" >&2; exit 1; }
	formal/.lake/build/bin/zane-ambiguity-check prove-source lib/cst/parser.mly
	formal/.lake/build/bin/zane-ambiguity-check prove-glr lib/cst/parser.mly "$dir/parser.automaton"

# --- Tests ------------------------------------------------------------------

[group('test')]
[doc('Every compiler, grammar and generator suite')]
test: test-compiler test-grammar test-ambiguity-tools test-grammar-generation

# The compiler suite's Dune test directories, in the parts
# `test-compiler-part` runs. CI runs each part on its own Windows runner, and
# `test-compiler` runs every directory listed here, so a directory added to a
# part runs in both.
_objects_tests := "tests/objects"
_codegen_tests := "tests/codegen"
_ffi_tests := "tests/ffi"
_runtime_tests := "tests/runtime"
_rest_tests := "tests/parser tests/semantics tests/parity tests/unit tests/differential tests/nesting tests/code_map tests/read_sets"

[group('test')]
[doc('The compiler: golden files, parser acceptance, tiers and memory probes')]
test-compiler: _require-menhir _zanec && _compiler-scripts
	dune runtest {{_objects_tests}} {{_codegen_tests}} {{_ffi_tests}} {{_runtime_tests}} {{_rest_tests}}

[group('test')]
[doc('One part of test-compiler, as CI splits it across runners: objects, codegen, ffi, runtime, rest or scripts; jobs caps how many jobs Dune runs at once')]
[script]
test-compiler-part part jobs="": _require-menhir _zanec _warm-runtimes
	runtest=(dune runtest {{ if jobs == "" { "" } else { "-j " + jobs } }})
	case "{{part}}" in
		objects) "${runtest[@]}" {{_objects_tests}} ;;
		codegen) "${runtest[@]}" {{_codegen_tests}} ;;
		ffi) "${runtest[@]}" {{_ffi_tests}} ;;
		runtime) "${runtest[@]}" {{_runtime_tests}} ;;
		rest) "${runtest[@]}" {{_rest_tests}} ;;
		scripts) "{{just_executable()}}" --justfile "{{justfile()}}" _compiler-scripts ;;
		*)
			echo "unknown part '{{part}}'; one of objects, codegen, ffi, runtime, rest, scripts" >&2
			exit 1
			;;
	esac

# One build of a small program in each mode the suites link a runtime for, so
# zanec compiles each runtime once, into its cache. A part of the suite runs
# its tests side by side from the start, and tests compiling the same runtime
# at once can run past their timeouts.
[script]
_warm-runtimes: _zanec
	dir=$(mktemp -d)
	trap 'rm -rf "$dir"' EXIT
	zanec=_build/default/bin/zanec/zanec.exe
	"$zanec" --build "$dir/plain.exe" --package tests/codegen/fixtures/hello
	"$zanec" --build "$dir/optimized.exe" --optimize --package tests/codegen/fixtures/hello
	"$zanec" --build "$dir/tiered.exe" --tiered --package tests/codegen/fixtures/hello
	"$zanec" --tier-up "$dir/hello.tier1" --package tests/codegen/fixtures/hello

# The compiler suites that run as scripts rather than Dune rules.
_compiler-scripts:
	{{pixi_python}} -m unittest tests.nesting.lizard_check_test -v
	{{pixi_python}} -m unittest tests.code_map.code_map_test -v
	{{python}} -m unittest tests.parser.syntax_test -v
	{{python}} -m unittest tests.tiers.tiers_test -v
	{{python}} -m unittest tests.tiers.kept_test -v
	{{python}} -m unittest tests.runtime.valgrind_test -v
	{{python}} -m unittest tests.dev.wrapper_test -v
	{{python}} -m unittest tests.lsp.lsp_test -v
	tests/memory-probes/run --check
	{{python}} tests/memory-probes/reclaim.py --check

[group('test')]
[doc('The grammar: ambiguity regressions and the conflict census (slow)')]
test-grammar: _require-menhir
	dune build tools/ambiguity/engine/ambiguity_search.exe tools/inspect/parser_shape.exe
	dune runtest tests/grammar
	{{python}} -m unittest tests.grammar.ambiguity_test tests.grammar.type_arguments_test -v

[group('test')]
[doc("The ambiguity tools' own tests: engine, CLI and proof checker")]
test-ambiguity-tools: _require-menhir
	dune build tools/ambiguity/engine/ambiguity_search.exe
	{{python}} -m unittest discover -s tests/ambiguity -p '*_test.py' -t . -v

[group('test')]
[doc('The grammar generator: generated files current, and its unit tests')]
test-grammar-generation: check-grammar-generation
	{{python}} -m unittest tests.highlighting.generator_test tests.highlighting.conflicts_test -v

# Neovim's consumer test also needs the zane-nvim plugin, cloned into .zane-nvim
# (or named by ZANE_NVIM_PLUGIN); it is skipped without one.
[group('test')]
[doc('The editor grammars against the compiler parser (needs the pinned tree-sitter)')]
[script]
test-highlighting: test-grammar-generation
	# The CLI npm installs locally comes first on PATH, so the shell runs the pinned version.
	export PATH="{{justfile_directory()}}/editors/tree-sitter-zane/node_modules/.bin:$PATH"
	command -v tree-sitter >/dev/null || { echo "tree-sitter not found; npm ci --prefix editors/tree-sitter-zane" >&2; exit 1; }
	{{python}} -c 'import tree_sitter'
	dune build tests/highlighting/parser_check.exe tools/inspect/span_dump.exe
	{{python}} -m unittest tests.highlighting.backend_test -v

[group('test')]
[doc('The test programs built for Windows and run under Wine (set RUNNER to change)')]
test-windows:
	dev/bin/cross-programs x86_64-windows-gnu _build/windows-programs
	RUNNER="${RUNNER:-wine64}" dev/bin/check-programs _build/windows-programs

[group('test')]
[doc("Each perf program's and the compiler's cycles under Valgrind, against main's (Linux only)")]
test-perf: _zanec
	EVENT_NAME=local .github/scripts/perf

[group('test')]
[doc("The patched Valgrind's branch predictor against dev/valgrind/check.c (Linux only)")]
check-valgrind:
	valgrind=$(dev/bin/patched-valgrind) && dev/valgrind/check.py "$valgrind"

[group('test')]
[doc("Write tests/perf/golden/ from this build's output")]
promote-perf: _zanec
	tests/perf/run --promote

# --- Checks -----------------------------------------------------------------

[group('check')]
[doc('Every hand-written source file under 2,000 lines')]
check-file-sizes:
	.github/scripts/file-sizes

[group('check')]
[doc('No pass goes around Tst.Entries, Tst.Intrinsics, Tst.Traverse or Tst.Messages, or writes a record a view of Tst.Env hands out, and no module but Switches reads a ZANE_* variable, outside the listed exceptions')]
check-central-modules:
	.github/scripts/central-modules

[group('check')]
[doc('Every section of the specification or of a design note that lib/ and bin/ cite exists, and every diagnostic cites through Diagnostic.Cite')]
check-citations:
	{{pixi_python}} .github/scripts/citations

[group('check')]
[doc("Every cited decision label exists and carries its note's key, and docs/decisions.md is current")]
check-decisions:
	{{pixi_python}} .github/scripts/decisions

[doc("Write docs/decisions.md, the index of the design notes' decisions")]
decisions:
	{{pixi_python}} .github/scripts/decisions --write

# The specification is another repository, so the citation check reads the
# list of its sections this recipe writes from a checkout of REVISION.
[doc('Write tests/citations/sections.txt from zane-lang/spec at REVISION, for check-citations')]
[script]
spec-sections revision:
	dir=$(mktemp -d)
	trap 'rm -rf "$dir"' EXIT
	git clone -q https://github.com/zane-lang/spec "$dir/spec"
	git -C "$dir/spec" checkout -q "{{revision}}"
	{{pixi_python}} tests/citations/write-sections "$dir/spec" "$(git -C "$dir/spec" rev-parse HEAD)"

[group('check')]
[doc('docs/match-sites.md matches the code, and every default arm over the tree types states why it is conservative')]
[script]
check-match-sites:
	dune build @check ./tools/code_map/code_map.exe
	written=$(mktemp)
	trap 'rm -f "$written"' EXIT
	status=0
	_build/default/tools/code_map/code_map.exe --matches --check-defaults \
		-o "$written" lib bin || status=1
	if ! diff -u docs/match-sites.md "$written"; then
		echo "docs/match-sites.md is out of date; run \`just match-sites\` and commit it" >&2
		status=1
	fi
	exit $status

[group('check')]
[doc('Hand-written OCaml, C and Python nested at most five deep')]
check-nesting: check-nesting-ocaml check-nesting-c-python

[group('check')]
[doc('Hand-written OCaml under lib/, bin/ and tools/ nested at most five deep')]
check-nesting-ocaml:
	dune build tools/nesting/nesting.exe
	git ls-files -z -- 'lib/*.ml' 'bin/*.ml' 'tools/*.ml' | xargs -0 _build/default/tools/nesting/nesting.exe

# The scripts under dev/ and .github/scripts/ are listed whole: the check reads
# the scripts with a Python shebang and ignores the rest. lizard is in the pixi
# environment, so this is pixi's Python, not the grammar virtualenv's.
[group('check')]
[doc('Hand-written C and Python nested at most five deep, counted by lizard')]
check-nesting-c-python:
	git ls-files -z -- 'runtime/*.[ch]' 'lib/*.[ch]' 'tests/runtime/*.[ch]' '*.py' 'dev/*' '.github/scripts/*' \
		':!:*/fixtures/*' ':!:docs/experiments/*' ':!:vendor/*' \
		| xargs -0 {{pixi_python}} tools/nesting/lizard_check.py

# The recipe runs the prose-lint commit and lockfile that CI pins in prose.yml.
[group('check')]
[doc('Check the prose of Markdown files and code comments with prose-lint')]
[script]
prose:
	command -v uv >/dev/null || { echo 'just prose needs uv on PATH: https://docs.astral.sh/uv/' >&2; exit 1; }
	dir="${XDG_CACHE_HOME:-$HOME/.cache}/prose-lint/58c23886b093aaa76d3f5281d8340813805f22c3"
	if [ ! -d "$dir" ]; then
		# Each run clones into its own directory and links the cache path to
		# it. Creating the link fails when the path exists, so when two first
		# runs race, the run that links second deletes its own clone.
		mkdir -p "$(dirname "$dir")"
		tmp="$(mktemp -d "$dir.XXXXXX")"
		git clone -q https://github.com/zane-lang/prose-lint "$tmp"
		git -C "$tmp" checkout -q 58c23886b093aaa76d3f5281d8340813805f22c3
		ln -sn "$tmp" "$dir" 2>/dev/null || rm -rf "$tmp"
	fi
	uv run --frozen --project "$dir" prose-lint .

# --- Benchmarks -------------------------------------------------------------

[group('bench')]
[doc('How aggregates cross calls, measured; --quick only checks it works')]
bench-abi *ARGS:
	dev/bin/abi-bench {{ARGS}}

# --- Helpers ----------------------------------------------------------------

_zanec:
	dune build bin/zanec/zanec.exe

# The engine-backed tests skip themselves without Menhir, so a missing one
# fails here instead of reporting a green run that skipped them.
_require-menhir:
	@command -v menhir >/dev/null || { echo "menhir not found on PATH; enter the pixi environment first (pixi shell)" >&2; exit 1; }
