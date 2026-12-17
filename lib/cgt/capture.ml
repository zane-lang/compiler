(* Lowering's arguments to concept-typed parameters (docs/design/lowering.md
   §4, low-L11). [classify] determines once how each argument is passed, and
   [walk] lists once the capture plan of a literal.

   A verb with a concept-typed parameter is expanded where it is called
   (low-L11), and the literal it is given stands for itself in its body. The
   values written inside such a literal (each value interpolated into a
   string literal, each key and value of a map literal, each element of an
   array literal whose elements are values) still run once, where the
   literal is written, in written order (types.md §2.8, generics.md §8.7).
   Those values are the literal's leaves. An ordinary call holds each leaf
   in a slot of the caller's scope (Lower_calls.captured), a spawned call
   passes each leaf to the function it runs on another thread
   (Lower_spawn.specialized), and `List.keys` or `List.values` of a map
   literal written straight into the call runs the half it does not read and
   drops it (Lower_data.entries). The three differ only in the [store]
   function they give [walk]. *)

module T = Tst.Nodes
module Tty = Tst.Ty
open State
open Literals

(* The way lowering passes an argument to its parameter. Lowering reads
   the parameter and the argument through the call view (State.bound) and
   classifies them here, and each call site matches the result
   exhaustively. *)
type t =
  (* The parameter is not concept-typed: the argument is a value. *)
  | Value of T.Expr.t
  (* A block, or a block given on by a parameter that holds one. *)
  | Block
  (* An array literal written with stored elements, given to a
     `@concepts$Array[T, n]` parameter whose element type [elem] has
     storage (Build.stored_elements): the array of [count] elements is
     made where the call is written, from the argument as [written]. *)
  | Array of { elem : Tty.t; count : Tty.number; written : T.Expr.t }
  (* A literal read through a local bound to a slot or a pointer, which the
     parameter names in its place. Lowering binds such a local only to an
     array literal of stored elements that an earlier call made into its
     array. *)
  | Held of binding
  (* Any other literal, as [literal_of] reads it through the parameters
     that passed it on: a string, map or array literal, or an integer or
     decimal literal. It stands for itself, and its leaves are captured by
     [walk]; one with no leaves is passed as written. *)
  | Written of T.Expr.t

(* The element type and count of a `@concepts$Array[T, n]` type whose
   elements have storage. *)
let stored_array (ty : Tty.t) =
  match ty with
  | Tty.Concept (Tty.Array_lit _) -> (
      match (Tst.Entries.ty T.Part.Elements ty, Tst.Entries.count ty) with
      | Some elem, Some count when Build.stored_elements elem -> Some (elem, count)
      | _ -> None)
  (* Default: only an array type with stored elements and a known count is a stored array; any other
     type is not. *)
  | _ -> None

(* How the argument [a] is passed to the parameter [p]. *)
let classify ctx span (p : T.Local.t) (a : T.Arg.t) =
  match (a, p.T.Local.ty) with
  (* Default: only a block argument, or one given to a block concept, is code; any other argument is
     a value or a literal, below. *)
  | T.Arg.Block _, _ | T.Arg.Value _, Tty.Concept (Tty.Block _) -> Block
  | T.Arg.Value e, Tty.Concept _ -> (
      let lit = literal_of ctx e in
      match (stored_array p.T.Local.ty, lit.T.Expr.node) with
      | Some (elem, count), T.Expr.Array_lit _ -> Array { elem; count; written = e }
      | _, T.Expr.Var (T.Name_ref.Local l) -> (
          match lookup ctx span l with (Slot _ | Pointer _) as b -> Held b | _ -> Written lit)
      (* Default: only a local held in a slot or a pointer is captured as held; any other binding is
         written out. *)
      | _ -> Written lit)
  (* Default: any other literal is written out. *)
  | T.Arg.Value e, _ -> Value e

(* One leaf of a literal: the value an interpolation or an entry holds,
   which runs once, where the literal is written. [name] is the identifier
   of the local the rewritten literal reads it through ([interpolated_name]
   or [entry_name]), [ty] its type, and [source] the expression that gives
   it. A leaf captured before, when the literal was passed on from a
   parameter, is already a read of the local that holds it, which [held]
   names: an ordinary call names that local again, and a spawned call
   passes its value on. *)
type leaf = { name : string; ty : Tty.t; source : T.Expr.t; held : T.Local.t option }

let leaf name ty (source : T.Expr.t) =
  let held =
    match source.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) when l.T.Local.name = name -> Some l
    (* Default: only the entry local is a leaf; any other expression is not. *)
    | _ -> None
  in
  { name; ty; source; held }

(* The capture plan of the literal [lit]: [store] receives each leaf, in
   written order, and returns what it emits for the leaf and the local the
   literal reads in the leaf's place. Returns everything [store] emitted, in
   order, and the literal rewritten to read those locals.

   - A string literal's leaves are the values interpolated into it; a string
     literal with none has no leaves.
   - An array or map literal's leaves are its entries, each typed by the
     entry type of the literal's own type. An entry whose type is a concept
     is a literal itself, which has no storage: its own leaves are walked in
     its place, so a string element's interpolated values, or the stored
     elements of a map's value `[effect(), I64(2)]`, run where the outer
     literal is written.
   - Any other literal has no leaves. *)
(* A grouping's flags, each stored as a leaf of its own after the
   entries (Lower_calls.grouped). *)
let held_rows ~store rows =
  let local name (l : T.Local.t) =
    store (leaf name l.T.Local.ty { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = l.T.Local.ty; span = l.T.Local.span })
  in
  let row acc { T.Expr.kept; source } =
    let k = local kept_name kept in
    let s = local source_name source in
    (fst k @ fst s, { T.Expr.kept = snd k; source = snd s }) :: acc
  in
  let held = List.rev (List.fold_left row [] rows) in
  (List.concat_map fst held, List.map snd held)

let rec walk ctx span ~store (lit : T.Expr.t) =
  match lit.T.Expr.node with
  | T.Expr.Text_lit pieces ->
      let prim = Tst.Intrinsics.prim Tst.Intrinsic.String in
      let piece = function
        | T.Expr.Interpolation v ->
            let out, l = store (leaf interpolated_name prim v) in
            (out, T.Expr.Interpolation { v with T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = prim })
        | f -> ([], f)
      in
      (* A fold, so each piece runs [store] in written order. *)
      let held = List.rev (List.fold_left (fun acc p -> piece p :: acc) [] pieces) in
      (List.concat_map fst held, { lit with T.Expr.node = T.Expr.Text_lit (List.map snd held) })
  | T.Expr.Array_lit _ | T.Expr.Map_lit _ -> (
      let out, lit = Option.value ~default:([], lit) (Tst.Entries.fold_map (entry ctx span ~store lit.T.Expr.ty) lit) in
      match Tst.Entries.grouping lit with
      (* A map literal grouped where it was held passes on its flags as
         leaves too, after its entries (Lower_calls.grouped). *)
      | T.Expr.Grouped rows ->
          let flags, rows = held_rows ~store rows in
          (out @ flags, Tst.Entries.regrouped lit (T.Expr.Grouped rows))
      (* A map literal grouped again on conversion passes on the flags of
         its first grouping the same way. *)
      | T.Expr.Again { by; first = T.Expr.Grouped rows } ->
          let flags, rows = held_rows ~store rows in
          (out @ flags, Tst.Entries.regrouped lit (T.Expr.Again { by; first = T.Expr.Grouped rows }))
      (* An array literal, or a map literal not grouped yet, has only its entries. *)
      | T.Expr.By _ | T.Expr.Ungrouped | T.Expr.Again { first = T.Expr.By _ | T.Expr.Ungrouped | T.Expr.Again _; _ } ->
          (out, lit))
  (* Default: only a text, array or map literal has entries to walk; any other literal stands as it
     is. *)
  | _ -> ([], lit)

(* The entry [e] of [part] of a literal of type [ty], walked as [walk]
   walks each entry. *)
and entry ctx span ~store ty part (e : T.Expr.t) =
  match Tst.Entries.ty part ty with
  | Some (Tty.Concept _) -> walk ctx span ~store (literal_of ctx e)
  (* Default: an entry of a concept type is walked as a literal; any other type is stored in a leaf.
     *)
  | Some t ->
      let out, l = store (leaf entry_name t e) in
      (out, { e with T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = t })
  | None -> Diagnostic.bug ~span "lowering found a literal's entry that its type gives no type"

(* The leaves of [lit], in written order, as [walk] gives them to [store]. *)
let leaves ctx span lit =
  fst
    (walk ctx span lit ~store:(fun leaf ->
         ([ leaf ], { T.Local.id = 0; name = leaf.name; ty = leaf.ty; span = leaf.source.T.Expr.span })))
