(* The entries of an array or map literal, reached by [Nodes.Part]: an array
   literal's elements, or a map literal's keys or values, and the entry types
   of the literal's concept type (types.md §4.2). The module holds the shape
   of each literal kind in two functions: [rows] gives the parts a literal
   expression has and its entries grouped into written rows, and
   [Ty.literal] gives the entry types of a concept type and rebuilds it.
   [Ty.literal] lives in [Ty], below this module, because [Ty.components]
   lists a literal concept's entry types among the types it holds. Every
   other function here is written over those two, so a new literal kind
   adds one row to each. The matches over [Ty.concept] elsewhere, in
   [Ty.components], [Ty.map_parts] and [Ty.same_concept_head] among them,
   are exhaustive, so the compiler then reports each one that must name the
   new constructor.

   A pass that steps from a literal, or from its concept type, to its
   entries calls this module. Elsewhere, a pass writes a literal's
   constructor only with a wildcard payload (`T.Expr.Array_lit _`), to
   choose between an array literal and a map literal.
   `just check-central-modules` holds that rule
   (`.github/scripts/central-modules`). The passes that still bind a
   literal's payload themselves are listed there, each with its reason: the
   literal checker and the type resolution build literals and their types;
   [Ty]'s own walks, the checker's comparisons of two literal types, and the
   renderers read the payload as a type or a node, not as entries. *)

module T = Nodes

(* An entry of [part], as a message names it. *)
let noun = function T.Part.Elements -> "element" | T.Part.Keys -> "key" | T.Part.Values -> "value"

(* ---------------------------------------------------------------------- *)
(* The shape of each literal kind                                         *)
(* ---------------------------------------------------------------------- *)

(* The literal expression [e] as the parts it has entries in, its entries
   grouped by written row (an array element alone, or a map entry's key and
   value), each with its part, and a function that rebuilds [e] from rows of
   new entries of the same lengths; [None] when [e] is not an array or map
   literal. *)
let rows (e : T.Expr.t) =
  let single = function [ x ] -> x | _ -> invalid_arg "Entries: an array row holds one element" in
  let pair = function [ k; v ] -> (k, v) | _ -> invalid_arg "Entries: a map row holds a key and a value" in
  let rebuilt node = { e with T.Expr.node } in
  match e.T.Expr.node with
  | T.Expr.Array_lit items ->
      Some
        ( [ T.Part.Elements ],
          List.map (fun x -> [ (T.Part.Elements, x) ]) items,
          fun rows -> rebuilt (T.Expr.Array_lit (List.map single rows)) )
  | T.Expr.Map_lit { entries; grouping } ->
      Some
        ( [ T.Part.Keys; T.Part.Values ],
          List.map (fun (k, v) -> [ (T.Part.Keys, k); (T.Part.Values, v) ]) entries,
          fun rows -> rebuilt (T.Expr.Map_lit { entries = List.map pair rows; grouping }) )
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Text_lit _ | T.Expr.Bool_lit _ | T.Expr.Var _
  | T.Expr.Type_arg _ | T.Expr.Enum_member _ | T.Expr.Case _ | T.Expr.Construct _ | T.Expr.Construct_fields _
  | T.Expr.Map_read _ | T.Expr.Init _ | T.Expr.Spawn _ | T.Expr.Match _ | T.Expr.Call _ | T.Expr.Call_value _
  | T.Expr.Op _ | T.Expr.Flip _ | T.Expr.Coerce _ | T.Expr.Lambda _ | T.Expr.Invalid | T.Expr.Foreign_global _
  | T.Expr.Comptime _ | T.Expr.Coerce_elements _ | T.Expr.Field _ | T.Expr.Subscript _ | T.Expr.Case_read _ ->
      None

(* The shape of an array or map concept type: its entry types, each with
   its part, its count, and a function that rebuilds it. [Ty.literal]
   holds it, below this module, since [Ty.components] lists a literal
   concept's entry types too. *)
type concept = Ty.literal

(* The shape of [t], or [None] when [t] is not an array or map concept
   type. *)
let concept (t : Ty.t) : concept option = Ty.literal t

(* ---------------------------------------------------------------------- *)
(* Concept types                                                          *)
(* ---------------------------------------------------------------------- *)

(* The entry types of the concept type [t], each with its part, in written
   order; none when [t] is not an array or map concept type. *)
let entry_types (t : Ty.t) = match concept t with Some c -> c.Ty.types | None -> []

(* The number of entries an array literal of type [t] has, when [t] is an
   array concept type. *)
let count (t : Ty.t) = Option.bind (concept t) (fun c -> c.Ty.count)

(* The type of the entries [part] reaches in a literal of type [t], when [t]
   is an array or map concept type. *)
let ty part (t : Ty.t) = List.assoc_opt part (entry_types t)

(* [t] with the type of the entries [part] reaches replaced by [f] of it;
   [t] itself when it has no such entries. *)
let map_ty part f (t : Ty.t) =
  match concept t with
  | Some c -> c.Ty.rebuild ~ty:(fun p x -> if p = part then f x else x) ~number:Fun.id
  | None -> t

(* [t] with the entry type at the end of [path] replaced by [leaf]. *)
let rec replace_ty path leaf (t : Ty.t) =
  match path with [] -> leaf | part :: rest -> map_ty part (replace_ty rest leaf) t

(* The parts a literal of type [t] has entries in. *)
let parts (t : Ty.t) = List.map fst (entry_types t)

(* ---------------------------------------------------------------------- *)
(* Literal expressions                                                    *)
(* ---------------------------------------------------------------------- *)

(* The entries of the literal [e], each with its part, in written order, a
   map entry's key before its value; none when [e] is not an array or map
   literal. *)
let entries (e : T.Expr.t) = match rows e with Some (_, rows, _) -> List.concat_map Fun.id rows | None -> []

(* The entries of the literal [e] grouped by written row: each array element
   alone, and each map entry's key and value together; none when [e] is not
   an array or map literal. *)
let entry_rows (e : T.Expr.t) =
  match rows e with Some (_, rows, _) -> List.map (List.map snd) rows | None -> []

(* The entries of the literal [e], each with its part and its entry type
   in the literal's type, in written order, a map entry's key before its
   value; none when [e] is not an array or map literal. An entry whose
   part the type lacks has the type [Error]. *)
let typed (e : T.Expr.t) =
  let types = entry_types e.T.Expr.ty in
  List.map (fun (part, x) -> (part, Option.value ~default:Ty.Error (List.assoc_opt part types), x)) (entries e)

(* The literal [e] rebuilt from [f part entry] for each entry, in written
   order, a map entry's key before its value, together with the lists [f]
   returns, joined in that order. A lowering pass uses this to run each
   entry once where the literal is written. [None] when [e] is not an array
   or map literal. *)
let fold_map (f : T.Part.t -> T.Expr.t -> 'a list * T.Expr.t) (e : T.Expr.t) =
  match rows e with
  | Some (_, rows, rebuild) ->
      (* A fold, so [f] runs on the entries in written order: List.map
         does not promise an order. *)
      let in_order g l = List.rev (List.fold_left (fun acc x -> g x :: acc) [] l) in
      let held = in_order (in_order (fun (part, x) -> f part x)) rows in
      Some (List.concat_map (List.concat_map fst) held, rebuild (List.map (List.map snd) held))
  | None -> None

(* The literal [e] rebuilt from [f part entry] for each entry, or [None]
   when [e] is not an array or map literal or [f] gives [None] for an
   entry. [f] runs on every row in written order, and within a row stops at
   the first [None], so a map entry whose key gives [None] skips its value
   while the entries after it still run. *)
let map_opt (f : T.Part.t -> T.Expr.t -> T.Expr.t option) (e : T.Expr.t) =
  let rec row = function
    | [] -> Some []
    | (part, x) :: rest -> Option.bind (f part x) (fun y -> Option.map (fun ys -> y :: ys) (row rest))
  in
  (* Every row has run by now; this only gathers their results. *)
  let rec all acc = function
    | [] -> Some (List.rev acc)
    | Some x :: rest -> all (x :: acc) rest
    | None :: _ -> None
  in
  match rows e with
  | Some (_, rows, rebuild) -> Option.map rebuild (all [] (List.map row rows))
  | None -> None

(* An array literal of the elements [items], with [e]'s span and type. *)
let array (e : T.Expr.t) items = { e with T.Expr.node = T.Expr.Array_lit items }

(* The literal [e] with each entry [part] reaches replaced by [f] of it, or
   [None] when [e] is not a literal with entries in [part]. The result keeps
   [e]'s type, which a caller that changes the entries' type replaces. *)
let map part f (e : T.Expr.t) =
  match rows e with
  | Some (parts, rows, rebuild) when List.mem part parts ->
      Some (rebuild (List.map (List.map (fun (p, x) -> if p = part then f x else x)) rows))
  | _ -> None

(* A map literal's grouping by key (generics.md §8.7, [T.Expr.grouping]):
   [map_literal] builds the node of a map literal of [entries] grouped as
   [grouping], [grouping] reads a literal's, [Ungrouped] for any other
   expression, and [regrouped] gives a map literal another grouping. *)
let map_literal entries grouping = T.Expr.Map_lit { entries; grouping }

let grouping (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Map_lit { grouping; _ } -> grouping
  (* Default: only a map literal is grouped by key. *)
  | _ -> T.Expr.Ungrouped

let regrouped (e : T.Expr.t) grouping =
  match e.T.Expr.node with
  | T.Expr.Map_lit { entries; _ } -> { e with T.Expr.node = map_literal entries grouping }
  (* Default: any other expression has no grouping to replace. *)
  | _ -> e

(* A map literal's entries, each key with its value, in written order. *)
let pairs (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Map_lit { entries; _ } -> entries
  (* Default: an array literal, or any other value, has no key and value pairs. *)
  | _ -> []
