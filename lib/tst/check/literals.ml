(* Pass 5: string literals with their interpolation sites (lexical.md §7.1),
   and array and map literals (syntax.md §2.9). *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Instances
open Overloads
open Walk
open Name_values

(* The span of [length] bytes at [offset] in a string literal's written
   text, which starts after the opening quote of the literal at [span].
   Spans requested left to right each continue from where the previous span
   ended. *)
let within_literal (span : Source.Span.t) written =
  let rec advance (p : Lexing.position) i upto =
    if i >= upto then p
    else
      let cnum = p.pos_cnum + 1 in
      let p =
        if written.[i] = '\n' then { p with pos_cnum = cnum; pos_lnum = p.pos_lnum + 1; pos_bol = cnum }
        else { p with pos_cnum = cnum }
      in
      advance p (i + 1) upto
  in
  let first = { span.start_ with pos_cnum = span.start_.pos_cnum + 1 } in
  let last = ref (0, first) in
  fun offset length ->
    let i, p = if fst !last <= offset then !last else (0, first) in
    let start_ = advance p i offset in
    let end_ = advance start_ offset (offset + length) in
    last := (offset + length, end_);
    { Source.Span.start_; end_ }

let interpolated env (v : T.Expr.t) =
  let dst = Intrinsics.prim Intrinsic.String in
  if Ty.unknown v.T.Expr.ty || Ty.assignable ~dst ~src:v.T.Expr.ty then v
  else
    match implicit_constructors env ~src:v.T.Expr.ty ~dst with
    | [ ((s, subst) as found) ] ->
        ignore (request env s subst v.T.Expr.span);
        coerce_value v found
    | [] ->
        error env v.T.Expr.span
          (Messages.no_conversion
             (Printf.sprintf "an interpolation site requires %s, and this is %s" (quote (Ty.to_string dst))
                (quote (Ty.to_string v.T.Expr.ty))));
        v
    | several ->
        error env v.T.Expr.span
          (Messages.ambiguous_conversion ~src:v.T.Expr.ty ~dst several);
        v

(* lexical.md §7.1: the literal's structure, read once. Each interpolation
   site names a value symbol of this scope, and requires `@primitives$String`.
   Each site is a coercion site, so a value of another type is converted by
   the single implicit constructor that applies (types.md §2.8). *)
let text_literal env ctx span written =
  let at = within_literal span written in
  let piece = function
    | Cst.Text_literal.Text text -> Some (T.Expr.Fragment text)
    | Cst.Text_literal.Name { text; offset } ->
        let span = at offset (String.length text) in
        let name = { N.Name_expr.node = N.Name_expr.Ident { N.Name.text; span }; span } in
        Some (T.Expr.Interpolation (interpolated env (name_value env ctx name)))
    | Cst.Text_literal.Bad_name { found; offset } ->
        let message, written =
          match found with
          | Cst.Text_literal.Nothing ->
              ("`\\%` starts an interpolation site, and a value identifier must follow it", "")
          | Cst.Text_literal.Keyword k ->
              (Printf.sprintf "an interpolation site names a value symbol, and %s is a keyword" (quote k), k)
          | Cst.Text_literal.Type_identifier t ->
              ( Printf.sprintf "an interpolation site names a value symbol, and %s is a type identifier"
                  (quote t),
                t )
        in
        error env (at offset (2 + String.length written)) message;
        None
  in
  let pieces = List.filter_map piece (Cst.Text_literal.scan written) in
  mk (T.Expr.Text_lit pieces) (Ty.Concept Ty.Text_lit) span

(* syntax.md §2.9: every element must already have the same element type;
   nothing searches for a common type. The exception is a literal that mixes
   owners of one type and references to that type, which only `&T` elements
   accept (generics.md §8.4). *)
(* The type that owns an entry: a reference's target, or the entry's own type. *)
let owned (i : T.Expr.t) =
  match i.T.Expr.ty with
  | Ty.Reference t -> t
  (* Default: only a reference entry is owned through its target; every other type, a new one
     included, is its own owner type. *)
  | t -> t

let array_literal env ctx span items =
  let items = List.map (expr env ctx) items in
  match items with
  | [] ->
      error env span "an array literal holds at least one element; name the type to build an empty one";
      invalid span
  | first :: _
    when (not (Ty.is_ref (owned first)))
         && List.exists (fun (i : T.Expr.t) -> Ty.is_ref i.T.Expr.ty) items
         && List.exists (fun (i : T.Expr.t) -> not (Ty.is_ref i.T.Expr.ty)) items
         && List.for_all (fun i -> Ty.agrees (owned i) (owned first)) items ->
      mk (T.Expr.Array_lit items)
        (Ty.Concept (Ty.Mixed_lit (owned first, Ty.Known (List.length items))))
        span
  | first :: rest ->
      List.iter
        (fun (item : T.Expr.t) ->
          if not (Ty.agrees item.T.Expr.ty first.T.Expr.ty) then
            error env item.T.Expr.span
              (Printf.sprintf
                 "every element of an array literal has one type: this one is %s, and \
                  the first is %s"
                 (quote (Ty.to_string item.T.Expr.ty))
                 (quote (Ty.to_string first.T.Expr.ty))))
        rest;
      mk (T.Expr.Array_lit items)
        (Ty.Concept (Ty.Array_lit (first.T.Expr.ty, Ty.Known (List.length items))))
        span

(* syntax.md §2.10: every key has one type and every value has one type. As
   for an array literal, the exception is a literal whose values are owners
   of one type and references to that type, which only an `&V` parameter
   accepts (generics.md §8.7). *)
let map_literal env ctx span entries =
  let entries = List.map (fun (k, v) -> (expr env ctx k, expr env ctx v)) entries in
  let values = List.map snd entries in
  match entries with
  | [] ->
      error env span "a map literal holds at least one entry";
      invalid span
  | (k0, v0) :: _
    when (not (Ty.is_ref (owned v0)))
         && List.exists (fun (v : T.Expr.t) -> Ty.is_ref v.T.Expr.ty) values
         && List.exists (fun (v : T.Expr.t) -> not (Ty.is_ref v.T.Expr.ty)) values
         && List.for_all (fun v -> Ty.agrees (owned v) (owned v0)) values
         && List.for_all (fun ((k : T.Expr.t), _) -> Ty.agrees k.T.Expr.ty k0.T.Expr.ty) entries ->
      mk (map_node env span entries k0.T.Expr.ty) (Ty.Concept (Ty.Mixed_map_lit (k0.T.Expr.ty, owned v0))) span
  | (k0, v0) :: rest ->
      List.iter
        (fun ((k : T.Expr.t), (v : T.Expr.t)) ->
          if not (Ty.agrees k.T.Expr.ty k0.T.Expr.ty) then
            error env k.T.Expr.span
              (Printf.sprintf "every key of a map literal has one type: this one is %s, and the first is %s"
                 (quote (Ty.to_string k.T.Expr.ty)) (quote (Ty.to_string k0.T.Expr.ty)));
          if not (Ty.agrees v.T.Expr.ty v0.T.Expr.ty) then
            error env v.T.Expr.span
              (Printf.sprintf "every value of a map literal has one type: this one is %s, and the first is %s"
                 (quote (Ty.to_string v.T.Expr.ty)) (quote (Ty.to_string v0.T.Expr.ty))))
        rest;
      mk (map_node env span entries k0.T.Expr.ty) (Ty.Concept (Ty.Map_lit (k0.T.Expr.ty, v0.T.Expr.ty))) span
