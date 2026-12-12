(* Matches over [Tree.node] and [kind], the types tests/code_map/dune passes
   as --match-types, one function per rule of what counts as a default arm
   (tools/code_map/matches.ml). [Tree] is declared as `module rec ... : sig
   ... end = Tree`, whose types only the signature holds. *)

module rec Tree : sig
  type t = { node : node; size : int }
  and node = Leaf of int | Pair of t * t | Empty
end =
  Tree

type kind = Small | Large

(* Lists every constructor: no default arm. *)
let exhaustive (t : Tree.t) = match t.node with Tree.Leaf n -> n | Tree.Pair _ -> 2 | Tree.Empty -> 0

(* A wildcard over the node: a default arm. *)
let wildcard (t : Tree.t) = match t.node with Tree.Leaf n -> n | _ -> 0

(* A variable is a catch-all as much as `_` is. *)
let named = function Tree.Leaf n -> n | other -> Hashtbl.hash other

(* A catch-all on the whole record stands for one on its [node] field. *)
let record (t : Tree.t) = match t with { node = Tree.Leaf n; _ } -> n | _ -> 0

(* A field the pattern leaves out stands for a catch-all on it. *)
let omitted (t : Tree.t) = match t with { node = Tree.Leaf n; _ } -> n | { size; _ } -> size

(* The head of a list of nodes: `_ :: rest` is a default arm for the head. *)
let rec leaves = function Tree.Leaf n :: rest -> n + leaves rest | _ :: rest -> leaves rest | [] -> 0

(* `Some _` after `Some (Leaf _)` covers the other nodes. *)
let first = function Some (Tree.Leaf n) -> n | Some _ -> 1 | None -> 0

(* Both components of a pair of kinds; `(_, _)` covers both. *)
let both = function Small, Small -> true | _, _ -> false

(* A guarded catch-all is not a default arm: the guard selects its values. *)
let guarded k = match k with Large -> 1 | _ when Sys.word_size = 64 -> 2 | Small -> 3

(* A catch-all inside a constructor's fields is not a default arm unless
   another arm tests a constructor there. *)
let payload = function Tree.Pair (_, _) -> true | Tree.Leaf _ | Tree.Empty -> false

(* A catch-all in a field where another arm tests a node is one. *)
let inner = function
  | Tree.Pair ({ node = Tree.Empty; _ }, _) -> 0
  | Tree.Pair (_, _) -> 1
  | Tree.Leaf _ | Tree.Empty -> 2

let commented_same_line = function Small -> 1 | _ -> 0 (* Default: a later kind is not small. *)

let commented_above = function
  | Small -> 1
  (* Default: a later kind is not small,
     so it takes the large answer. *)
  | _ -> 0

(* Any other comment leaves the arm unexplained. *)
let other_comment = function
  | Small -> 1
  (* Not small. *)
  | _ -> 0

(* A catch-all at the root covers a constructor nested under another one. *)
let nested (t : Tree.node option) = match t with Some (Tree.Leaf n) -> n | _ -> 0

(* The marker inside a string literal is no comment. *)
let quoted k = match k with Large -> "" | _ -> "(* Default: not a comment *)"
