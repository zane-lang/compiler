#!/usr/bin/env bash
# `.github/scripts/central-modules` against a copy of the repository's
# lib/: the copy passes, and each kind of change the check exists to catch
# makes it fail, while the forms it allows still pass.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

fail() {
	echo "FAIL: $*" >&2
	exit 1
}

# A fresh repository holding the tracked files under lib/ as they are now.
fresh() {
	rm -rf "$scratch/repo"
	mkdir -p "$scratch/repo"
	git -C "$root" ls-files -z -- lib | while IFS= read -r -d '' file; do
		mkdir -p "$scratch/repo/$(dirname "$file")"
		cp "$root/$file" "$scratch/repo/$file"
	done
	git -C "$scratch/repo" init --quiet
	git -C "$scratch/repo" add .
}

# Run the check in the copy; [expect] is `pass` or a text its output holds.
check() {
	local expect=$1 out status=0
	out=$(cd "$scratch/repo" && "$root/.github/scripts/central-modules" 2>&1) || status=$?
	if [[ "$expect" == pass ]]; then
		((status == 0)) || fail "expected a pass, got: $out"
	else
		((status != 0)) || fail "expected a failure holding '$expect', got a pass"
		grep -qF -- "$expect" <<<"$out" || fail "expected '$expect' in: $out"
	fi
}

# Add [text] as a new tracked file [file] in the copy.
add() {
	mkdir -p "$(dirname "$scratch/repo/$1")"
	printf '%s\n' "$2" >"$scratch/repo/$1"
	git -C "$scratch/repo" add "$1"
}

fresh
check pass

# A literal's payload bound outside Tst.Entries.
fresh
add lib/tst/analyses/extra.ml 'let f e = match e with T.Expr.Array_lit items -> items | _ -> []'
check "lib/tst/analyses/extra.ml:1: a literal's payload is bound outside Tst.Entries"

fresh
add lib/cgt/extra.ml 'let f = function Ty.Concept (Ty.Map_lit (k, _)) -> Some k | _ -> None'
check "lib/cgt/extra.ml:1: a literal's payload is bound outside Tst.Entries"

# A payload on the next line, or bound to a name that starts with `_`.
fresh
add lib/cgt/extra.ml 'let f e = match e with
  | T.Expr.Array_lit
      items -> items
  | _ -> []'
check "lib/cgt/extra.ml:2: a literal's payload is bound outside Tst.Entries"

fresh
add lib/cgt/extra.ml 'let f = function T.Expr.Map_lit _entries -> 1 | _ -> 0'
check "lib/cgt/extra.ml:1: a literal's payload is bound outside Tst.Entries"

# One more in a file that is listed fails too.
fresh
printf '%s\n' 'let extra = function Ty.Concept (Ty.Array_lit (e, _)) -> Some e | _ -> None' \
	>>"$scratch/repo/lib/cgt/symbol.ml"
check "more than the 2 listed"

# A wildcard payload, a comment and a string name the constructor without
# binding its payload.
fresh
add lib/tst/analyses/extra.ml '(* An Array_lit items list. *)
let f e = match e with T.Expr.Array_lit _ | T.Expr.Map_lit _ -> "Map_lit (k, v)" | _ -> ""'
check pass

# A comment between the constructor and its payload still separates them.
fresh
add lib/cgt/extra.ml 'let f = function T.Expr.Array_lit(* entries *)items -> items | _ -> []'
check "lib/cgt/extra.ml:1: a literal's payload is bound outside Tst.Entries"

# A comment that holds a quoted `(*` closes once, so the code after it is read.
fresh
add lib/cgt/extra.ml '(* The opener is "(*". *)
let f = function T.Expr.Array_lit items -> items | _ -> []'
check "lib/cgt/extra.ml:2: a literal's payload is bound outside Tst.Entries"

# A quoted string names the constructor without binding its payload.
fresh
add lib/cgt/extra.ml 'let message = {|Array_lit items|} and other = {id|Map_lit (k, v)|id}'
check pass

# An analysis, a checker module or a pass that writes an intrinsic spelling.
fresh
add lib/tst/analyses/extra.ml 'let f = function S.Intrinsic "@primitives$push" -> true | _ -> false'
check "lib/tst/analyses/extra.ml:1: a pass writes an intrinsic spelling"

fresh
add lib/tst/analyses/extra.ml 'let f = function Ty.Intrinsic { name = "List"; _ } -> true | _ -> false'
check "lib/tst/analyses/extra.ml:1: a pass writes an intrinsic spelling"

fresh
add lib/tst/check/extra.ml 'let f ns = ns = "controlflow"'
check "lib/tst/check/extra.ml:1: a pass writes an intrinsic spelling"

# Lowering that writes an intrinsic spelling.
fresh
add lib/cgt/extra.ml 'let f s = s = "@primitives$push"'
check "lib/cgt/extra.ml:1: lowering writes an intrinsic spelling"

# A spelling in a comment is not compared.
fresh
add lib/tst/analyses/extra.ml '(* Finds "@primitives$push". *)
let f = ()'
check pass

# A removed exception must leave the list.
fresh
values="$scratch/repo/lib/tst/check/name_values.ml"
sed 's/ns = "program"/ns = program/' "$values" >"$values.new"
mv "$values.new" "$values"
check "lib/tst/check/name_values.ml has no matches left"

# An analysis that names every expression constructor keeps a walk of its own.
fresh
ctors=$(sed -n '/^module rec Expr : sig/,/^end/p' "$root/lib/tst/model/nodes.ml" |
	sed -n '/and node =/,/^  and /p' | sed -n 's/^ *| *\([A-Z][A-Za-z_]*\).*/T.Expr.\1/p' | paste -sd ' ')
add lib/tst/analyses/extra.ml "let names = [ $(sed 's/ /; /g' <<<"$ctors") ]"
check "lib/tst/analyses/extra.ml names every constructor of Expr.node"

# A pass that writes a record a view of Tst.Env hands out, outside the pass
# that fills it.
fresh
add lib/tst/check/extra.ml 'let f p = p.decls <- []'
check "lib/tst/check/extra.ml:1: a record a view of Tst.Env hands out is written outside the pass that fills it"

fresh
add lib/tst/analyses/extra.ml 'let f e = e.definition <- None'
check "lib/tst/analyses/extra.ml:1: a record a view of Tst.Env hands out is written outside the pass that fills it"

# The pass that fills the records may not gain writes beyond its count.
fresh
echo 'let extra p = p.export_lines <- []' >>"$scratch/repo/lib/tst/passes/collect.ml"
check "lib/tst/passes/collect.ml has 4 matches"

# Reading such a record, or naming a write in a comment, still passes.
fresh
add lib/tst/check/extra.ml '(* Pass 1 sets p.decls <- []. *)
let f p = p.decls'
check pass

# A `ZANE_*` variable read outside Switches.
fresh
add lib/cgt/extra.ml 'let on () = Sys.getenv_opt "ZANE_EXTRA" = Some "1"'
check "lib/cgt/extra.ml:1: a \`ZANE_*\` variable is read outside Switches"

# Asking Switches, or naming a variable in a comment, still passes.
fresh
add lib/cgt/extra.ml '(* Sys.getenv_opt "ZANE_EXTRA" is read in Switches. *)
let on () = Switches.get Switches.loop_pushes'
check pass

# A type restriction added to an intrinsic without its row in the docs.
fresh
echo 'let extra span = refuse span "takes only integers"' >>"$scratch/repo/lib/cgt/lower_intrinsics.ml"
check "list the restriction in docs/design/intrinsic-restrictions.md"

echo "central-modules: all checks passed"
