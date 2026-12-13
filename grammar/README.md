# One grammar directory for the compiler and editors

Edit this directory, then run `python3 -m tools.grammar` from the repository
root. Menhir **20260209** must be on `PATH`: run the commands below inside
`pixi shell`, which provides it (the root README's Setup). Regeneration also uses Python **3.11+**, the pinned **coda-format 3.1.1**
parser, Node/npm and **Tree-sitter CLI 0.27.1**:

```sh
python3 -m venv .grammar-venv
.grammar-venv/bin/python -m pip install -r tools/grammar/requirements.txt
npm ci --prefix editors/tree-sitter-zane
export GRAMMAR_PYTHON="$PWD/.grammar-venv/bin/python"
just generate-grammar
```

On Windows a venv keeps its interpreter in `Scripts/`, so the path there is
`.grammar-venv/Scripts/python.exe`, here and below.

The CLI is taken from the local npm installation, or from `PATH` when that is
absent. `--tree-sitter PATH` (or `TREE_SITTER`) selects it explicitly. The generator checks its version
because conflict discovery consumes that CLI's structured diagnostic schema.

| Source | Owns |
|---|---|
| `syntax.mly` | Productions, precedence, OCaml actions and the start symbol |
| `lexicon.coda` | Tokens, portable lexical expressions, trivia, payload conversion, token node names and highlighting roles |
| `tree-sitter.coda` | Public nodes, `%inline` rules kept as editor nodes, and contextual highlight queries |

[Coda](https://github.com/zane-lang/coda) supports comments and flat tables.
Literal tokens use a table; lexical expressions and payload tokens use nested
blocks. Coda leaves are strings: the loader explicitly interprets only version
numbers, highlighting priorities, `eof` and `any`. A spelling such as `true`,
or a range endpoint such as `0`, remains a string. The dependency is pinned to
the published 3.1.1 release; no custom Coda parser is included.

The productions retain Menhir notation rather than introducing a second grammar
DSL. Token declarations are inserted at `(* @generated-tokens *)`; do not put
`%token` declarations in the template. Productions use symbolic token names,
so a literal spelling is defined only in the lexicon. Compiler actions still call the existing
OCaml modules in `lib/cst/`. No compiler production or action was changed in the
initial migration: Menhir's action-erased expanded output is byte-for-byte
identical to the previous grammar.

## Outputs and regeneration

| Generated output | Consumer |
|---|---|
| `lib/cst/parser.mly` | Menhir / Dune and the existing ambiguity/proof tools |
| `lib/cst/lexer.ml` | Sedlex / Dune; its `is_lower_identifier` classifies the package names `zanec` options give |
| `editors/tree-sitter-zane/grammar.js` | Tree-sitter CLI |
| `editors/tree-sitter-zane/conflicts.json` | Generated discovery report with rule groups, example prefixes and lookahead tokens |
| `editors/tree-sitter-zane/queries/highlights.scm` | Tree-sitter highlighting, and the start of Neovim's query |
| `editors/tree-sitter-zane/tree-sitter.json`, `package.json` | Tree-sitter build metadata and pinned CLI |
| `editors/typst/Zane.sublime-syntax` | Typst `raw(syntaxes: ...)` |
| `editors/neovim/queries/highlights.scm` | Neovim's query, which nvim-treesitter installs: the shared query plus Neovim-only captures |

```sh
.grammar-venv/bin/python -m tools.grammar
.grammar-venv/bin/python -m tools.grammar --check
# Equivalent development recipes:
just generate-grammar
just check-grammar-generation
```

Generated text is committed. Dune and the proof tools keep their existing paths;
`just rebuild` and CI fail if outputs have drifted. `--check` does not modify
generated outputs; parser generation runs in disposable temporary directories.
`--source DIR`, `--output-root DIR`, `--menhir PATH` and `--tree-sitter PATH`
support isolated trials.
The generator computes every output before overwriting any existing file.

### Lexical expressions

Expressions are Coda blocks containing one operator:
`literal`, `ref`, `seq`, `choice`, `star`, `plus`, `optional`, `range`, `not`,
`unicode`, or `any`. They compile to Sedlex expressions and regexes. `unicode` supports
`alphabetic`, `lowercase` and `uppercase`; `range` takes two characters and
`not` takes a nonempty list of excluded characters. For example:

```coda
decimal_lit {
  seq [
    {
      ref int_lit
    }
    {
      literal .
    }
    {
      ref digits
    }
  ]
}
```

`seq` and `choice` are arrays of expression blocks, including a `literal`
block for literal children. This avoids Coda's ambiguity between scalar lists
and table headers. `pattern_tokens` is an array of blocks; `literal_tokens`
is a table with `name`, `literal`, `capture` and `scope` columns. `eof_token`
is a single block. Pattern tokens are ordered first, followed by literal rows
and EOF; the compiler emitter explicitly puts literal matches before patterns.

The initial lexicon preserves Unicode names, a privacy underscore only at the
start, apostrophes between integer digit groups, decimals with digits on both
sides of the dot, and strings with a backslash escaping any character. Unicode tables are supplied by each
backend; their version can differ.

Each token has exactly one of `literal`, `pattern`, or
`eof`. Pattern tokens carry a string payload and a named Tree-sitter leaf.
They also carry an example alias; literal aliases are derived from the spelling.
The string token's `value: "unquote"` strips its delimiters for the compiler.
`capture` names a Tree-sitter capture; `scope` names a Sublime scope.
`highlight_priority` controls overlapping Sublime rules: decimals precede
integers. Compiler and Tree-sitter lexers select longest matches themselves.

## Previews

[`renders/sample.zn`](renders/sample.zn) as each editor shows it. Neovim uses
the Tree-sitter parser and `editors/neovim/queries/highlights.scm`; Typst uses
`Zane.sublime-syntax`.
The light Neovim render has one colour per capture. The dark renders use each
theme's own colours: Kanagawa (wave), Tokyo Night (night) and Catppuccin Mocha
from their Neovim plugins, and the `.tmTheme` files those projects publish.

| | Neovim | Typst |
|---|---|---|
| Light | ![Zane in Neovim, one colour per capture](renders/neovim-light.png) | ![Zane in Typst, default light theme](renders/typst-light.png) |
| Kanagawa | ![Zane in Neovim, Kanagawa wave theme](renders/neovim-kanagawa.png) | ![Zane in Typst, Kanagawa theme](renders/typst-kanagawa.png) |
| Tokyo Night | ![Zane in Neovim, Tokyo Night theme](renders/neovim-tokyonight.png) | ![Zane in Typst, Tokyo Night theme](renders/typst-tokyonight.png) |
| Catppuccin Mocha | ![Zane in Neovim, Catppuccin Mocha theme](renders/neovim-catppuccin.png) | ![Zane in Typst, Catppuccin Mocha theme](renders/typst-catppuccin.png) |

## Typst

Copy `editors/typst/Zane.sublime-syntax` beside your Typst document, then use:

````typst
#set raw(syntaxes: "Zane.sublime-syntax")

```zane
type Result = struct { value Int; }
```
````

Both `zane` and `zn` tags are recognized. This highlights the rendered document.
It does not configure the Typst web editor or your text editor.

## Neovim

Install the [`zane-nvim`](https://github.com/zane-lang/zane-nvim) plugin. It
registers the parser with nvim-treesitter, which downloads
`editors/tree-sitter-zane` and `editors/neovim/queries` from this repository,
builds the parser and installs both ([`editors/neovim`](../editors/neovim/README.md)).

To build the parser without nvim-treesitter, use Neovim **0.11 or newer**,
Node/npm and a C compiler. Generate the grammar text first, then build with
the pinned Tree-sitter CLI **0.27.1**:

```sh
npm ci --prefix editors/tree-sitter-zane
npm run generate --prefix editors/tree-sitter-zane
npm run build --prefix editors/tree-sitter-zane
```

The default parser ABI is **15**. Both identifier casing classes exclude the
keyword spellings from the shared lexicon; the generator emits regexes without
lookahead using a finite prefix trie. This preserves the compiler's keyword
priority even in positions where Tree-sitter expects an identifier.

Then, with the `zane-nvim` plugin still installed, put the parser and Neovim's
query on Neovim's runtime path. Run `:TSUninstall zane` first if nvim-treesitter
has installed the parser: its install directory comes earlier on the runtime
path and would hide the copies. For example on Linux:

```sh
mkdir -p ~/.local/share/nvim/site/parser ~/.local/share/nvim/site/queries/zane
cp editors/tree-sitter-zane/zane.so ~/.local/share/nvim/site/parser/zane.so
cp editors/neovim/queries/highlights.scm ~/.local/share/nvim/site/queries/zane/
```

Neovim's query uses the plugin's `zane-bound?` predicate to colour a parameter
where it is used. Use `:Inspect` and `:InspectTree` to inspect captures and
tree structure. When updating the grammar or highlight queries, rebuild the
parser and copy the query again, then restart Neovim. Queries can name new
editor nodes that an older `zane.so` does not provide.

## Validation

Every CI build checks generated-file drift. When a change touches the grammar,
the generator, the editor files or the compiler parser, CI also installs Neovim
and Typst and runs the backend and consumer tests. To run them locally:

```sh
python3 -m venv .highlighting-venv
.highlighting-venv/bin/python -m pip install -r tests/highlighting/requirements.txt
npm ci --prefix editors/tree-sitter-zane
export GRAMMAR_PYTHON="$PWD/.highlighting-venv/bin/python"
just test-highlighting
```

The recipe uses the npm-installed Tree-sitter CLI.

The backend suite builds the C parser, parses every accepted example from the
existing compiler syntax suite, checks the larger parser fixtures, loads
highlight queries, checks reserved words and incomplete edits, and reruns the
compiler's acceptance/rejection suite through a parser-only driver. The
Neovim and Typst tests run if their executables are present; Neovim's also
needs a [`zane-nvim`](https://github.com/zane-lang/zane-nvim) checkout in
`.zane-nvim` (or `ZANE_NVIM_PLUGIN`). CI clones the plugin's branch named
like the pull request's when there is one, else its `main`, and the plugin's
own CI installs the parser from this repository the same way. To reproduce the
full consumer check, install both and set `ZANE_REQUIRE_HIGHLIGHTING_TOOLS=1`,
as CI does, so that a missing tool fails the run instead of skipping its tests.

The initial implementation was tested with Menhir 20260209, Sedlex 3.7,
Tree-sitter CLI 0.27.1 / Python binding 0.26.0, Neovim 0.12.6 and Typst 0.15.1.
The existing grammar regressions and span goldens also passed. With Lean 4.34.1,
the existing checker verified source-grammar unambiguity and GLR unambiguity
and correspondence for the regenerated compiler grammar.

## Scope and limitations

This is a Zane-specific generator, not a general converter for every Menhir
extension. It uses `--only-preprocess-uu` to expand parameterized and `%inline`
rules and erase OCaml actions. The reader supports the resulting production
format and standard-library `@name` attributes; unsupported syntax fails with
an error. Nullable helpers become optional references to their nonempty rules,
since Tree-sitter forbids empty non-start rules.

Tree-sitter conflicts are discovered on every regeneration, including `--check`.
The generator starts with no declarations, runs `tree-sitter generate --json`,
adds only the diagnostic's `AddConflict` rule group, and repeats until generation
succeeds. It currently discovers 19 groups. No generated report or previously
declared conflict is used as input. It stops on other errors, duplicate groups,
or more than 128 groups, and computes all outputs before replacing any file.
The committed report makes changes reviewable without requiring manual upkeep.

This uses the conflicts of the translated grammar directly. Menhir's conflicts
would need a mapping across the nullable-rule rewrite and different automata;
they are not needed for this discovery method. The default policy retains
competing parses rather than inventing extra precedence. New groups are
automatically accepted, so review report diffs and run the backend suite;
discovery does not establish correctness or acceptable runtime performance.
Source precedence is translated per
production. Menhir `%nonassoc` becomes Tree-sitter `prec`, which does not by
itself implement rejection on equal precedence. This translation is tested
against Zane's examples; it is not a proven language-equivalence transformation.

Tree-sitter provides an editor tree and error recovery. It does not execute
OCaml actions or `Statement_check`, so it accepts some constructs the compiler
rejects, including certain trailing-block continuations, mismatched import
alias casing, and statement terminators after braces. Compiler checks remain
authoritative. The editor tree also differs from the compiler's constructed
CST: public nodes are selected in the overlay, and expanded helper nodes are
hidden. `%inline` rules leave no node of their own, so the overlay's
`kept_inline_rules` names those the editor tree keeps as rules, such as `param`.
Only the Tree-sitter translation sees that change; the compiler grammar still
inlines them, and the backend suite checks that `@variable.parameter` captures
exactly the parameters the compiler's CST records. Qualified names, imported
members, struct fields and initializer fields also retain editor nodes so the
queries can distinguish namespaces, callees and members. Highlighting includes
lexical roles plus contextual namespace, function, member and parameter captures.
An intrinsic is the qualified name whose text starts with `@`, and its captures
are builtin ones: `@module.builtin` for the namespace, `@type.builtin` for a type,
`@function.builtin` for a callee and `@constant.builtin` for any other name. The
language server sends no semantic token for an intrinsic, so these captures
alone set its color (`docs/design/language-server.md` lsp-D13). The
shared query marks a parameter where it is declared. Neovim's query
also marks each use, through `zane-bound?`, which looks for a parameter of that
name in an enclosing verb or lambda. That needs no further name resolution
because no declaration may reuse a parameter's identifier (spec `lexical.md` §4.5,
`docs/design/semantics.md` sem-D14).
The overlay's `binders` names the rules that bind an identifier; the generator passes
them to each `zane-bound?` call, with the node types the grammar lets hold one
as a direct child, so the predicate scans only those and the plugin holds
nothing grammar-specific. Other Tree-sitter consumers
read only the shared query. A block's binder `(name);` is a `stat` of its
own, so the shared query marks the binder where it is declared, but
`zane-bound?` does not mark its uses: the binder is a sibling of the
statements that use it, not a child of one of their ancestors.

Grammar edits can produce new Tree-sitter conflicts. Regenerate, review the
generated conflict report, and rerun the backend suite. Keep source grammar edits
subject to the existing `just verify-grammar` policy. The compiler's formal
proof does not cover the generated Tree-sitter parser.
