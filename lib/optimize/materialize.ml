(* What the evaluator computed, as CGT again (docs/design/optimization.md opt-O4,
   opt-O7): a constant as the expression that builds it, and an output as the
   runtime call that makes it. *)

open Cgt.Nodes
module V = Value

let max_size = V.max_size

let ptr node = { Expr.node; ty = Ty.Ptr }
let int n = { Expr.node = Expr.Int (Int64.of_int n); ty = Ty.I64 }

(* A list of at least this many elements, all one plain value, the same to
   the bit ([V.same]: `0.0` and `-0.0` are two values), is made by
   a loop that pushes it that many times, rather than by a push of each:
   `List(Int(256), Bool(false))` folded is a few statements, not 256. *)
let looped_from = 16

(* Whether [e], an element's value made again, is plain: built of scalars
   alone, so making it again each time round a loop makes the same value
   and owns no block. *)
let rec plain (e : Expr.t) =
  match e.Expr.node with
  | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Unit -> true
  | Expr.Record ms -> List.for_all (fun (_, m) -> plain m) ms
  | Expr.Case { payload; _ } -> plain payload
  (* Default: any other node, a new one included, may own a block or differ each time, so the list
     is pushed one element at a time. *)
  | _ -> false

(* [fresh] gives a number for each new local and label a list needs, which
   the function the code goes into does not use yet. *)
let rec expr ?fresh (t : Ty.t) (c : V.const) : Expr.t option =
  let made node = Some { Expr.node; ty = t } in
  match (t, c) with
  | (Ty.I64 | Ty.I32 | Ty.I8), V.Int i -> made (Expr.Int i)
  | (Ty.F64 | Ty.F32), V.Float f -> made (Expr.Float f)
  | Ty.I1, V.Bool b -> made (Expr.Bool b)
  | Ty.Void, V.Unit -> made Expr.Unit
  | Ty.Handle, V.Text s -> made (Expr.Text s)
  | Ty.Ptr, V.Func s -> made (Expr.Function s)
  | Ty.Ptr, V.Instance g -> made (Expr.Global g)
  (* A reference to it, converted as lowering converts one. *)
  | Ty.Ref, V.Instance _ -> Option.bind (expr ?fresh Ty.Ptr c) (fun p -> made (Expr.Convert p))
  | (Ty.Struct ts | Ty.Packed (Ty.Struct ts)), V.Record a when List.length ts = Array.length a -> members ?fresh t ts a
  | Ty.Array (e, n), V.Record a when n = Array.length a -> members ?fresh t (List.init n (fun _ -> e)) a
  | (Ty.Sum ts | Ty.Packed (Ty.Sum ts)), V.Case (i, p) when i < List.length ts ->
      Option.bind (expr ?fresh (List.nth ts i) p) (fun payload -> made (Expr.Case { index = i; payload }))
  (* A boxed member's payload in a block of its own, as lowering builds one. *)
  | Ty.Ptr, V.Box { ty; layout = Some layout; payload } ->
      Option.map (fun value -> ptr (Expr.Box { value; layout })) (expr ?fresh ty payload)
  (* The same box as a compact offset, as lowering converts one. *)
  | Ty.Box32, V.Box _ -> Option.bind (expr ?fresh Ty.Ptr c) (fun box -> made (Expr.Convert box))
  (* A list, made where it is used as a list is made anywhere: empty, then
     each element pushed in order, in the region of the scope the code is
     in, as a call's result would be. A long one of one plain element is
     pushed by a loop ([looped_from]). *)
  | (Ty.Handle | Ty.Handle16), V.List { stride; element; layout; items } -> (
      match fresh with
      | None -> None
      | Some fresh ->
          let r = fresh () in
          let push value =
            Stat.Eval { Expr.node = Expr.Push { list = ptr (Expr.Address r); value; stride; layout }; ty = Ty.Void }
          in
          let made body = Some { Expr.node = Expr.Make_list { list = r; body }; ty = t } in
          let looped =
            match items with
            | first :: rest when List.length items >= looped_from && List.for_all (V.same first) rest -> (
                match expr ~fresh element first with
                | Some value when plain value ->
                    made [ Stat.Repeat { count = int (List.length items); pass = None; independent = false; at = None; body = [ push value ] } ]
                | _ -> None)
            | _ -> None
          in
          (* A list of anything else, such as a long one of one string, has
             each element pushed in turn. *)
          match looped with
          | Some e -> Some e
          | None ->
              let values = List.map (expr ~fresh element) items in
              if List.for_all Option.is_some values then made (List.map (fun v -> push (Option.get v)) values)
              else None)
  (* Default: a value of any other type is not made again, and the expression stays as it is. *)
  | _ -> None

(* A struct's members, or an array's elements, each at its index. *)
and members ?fresh t ts a =
  let built = List.mapi (fun i m -> Option.map (fun e -> (i, e)) (expr ?fresh m a.(i))) ts in
  if List.for_all Option.is_some built then
    Some { Expr.node = Expr.Record (List.map Option.get built); ty = t }
  else None

(* The value an expression that [expr] could have made stands for, which is
   the value the fold records for a local once one is stored in it. *)
let rec const (e : Expr.t) : V.const option =
  match e.Expr.node with
  | Expr.Int i -> Some (V.Int (V.int e.Expr.ty i))
  | Expr.Float f -> Some (V.Float f)
  | Expr.Bool b -> Some (V.Bool b)
  | Expr.Unit -> Some V.Unit
  | Expr.Text s -> Some (V.Text s)
  | Expr.Function s -> Some (V.Func s)
  | Expr.Global g when V.instance_symbol g -> Some (V.Instance g)
  | Expr.Convert ({ Expr.node = Expr.Global g; _ }) when e.Expr.ty = Ty.Ref && V.instance_symbol g -> Some (V.Instance g)
  | Expr.Case { index; payload } -> Option.map (fun p -> V.Case (index, p)) (const payload)
  | Expr.Record ms -> (
      let n =
        match e.Expr.ty with
        | Ty.Struct ts | Ty.Packed (Ty.Struct ts) -> List.length ts
        | Ty.Array (_, n) -> n
        (* Default: only a struct and an array have a count of fields; any other type gives none,
           and the record is not read. *)
        | _ -> -1
      in
      let given = List.map (fun (i, m) -> (i, const m)) ms in
      if n < 0 || List.length given <> n || List.exists (fun (_, c) -> c = None) given then None
      else
        let a = Array.make n V.Unit in
        List.iter (fun (i, c) -> if i < n then a.(i) <- Option.get c) given;
        Some (V.Record a))
  | Expr.Box { value; layout } ->
      Option.map (fun payload -> V.Box { ty = value.Expr.ty; layout = Some layout; payload }) (const value)
  | Expr.Convert ({ Expr.node = Expr.Box _; _ } as box) when e.Expr.ty = Ty.Box32 -> const box
  | Expr.Make_list { list; body } ->
      let rec items acc = function
        | [] -> Some (List.rev acc)
        | Stat.Eval { Expr.node = Expr.Push { list = { Expr.node = Expr.Address l; _ }; value; stride; layout }; _ } :: rest
          when l = list -> (
            match const value with
            | Some c -> items ((stride, value.Expr.ty, layout, c) :: acc) rest
            | None -> None)
        (* Default: any other statement in a new list's body, a new one included, is not a push of a
           constant, so the list is not read. *)
        | _ -> None
      in
      let items =
        match body with
        | [ Stat.Repeat { count = { Expr.node = Expr.Int n; _ }; pass = None; body; _ } ] when Int64.compare n 0L > 0 ->
            Option.map
              (fun one -> List.concat (List.init (Int64.to_int n) (fun _ -> one)))
              (items [] body)
        (* Default: any other body is read push by push. *)
        | _ -> items [] body
      in
      Option.map
        (fun items ->
          match items with
          | [] -> V.List { stride = 0; element = Ty.Void; layout = None; items = [] }
          | (stride, element, layout, _) :: _ ->
              V.List { stride; element; layout; items = List.map (fun (_, _, _, c) -> c) items })
        items
  (* Default: any other node, a new one included, has no constant value here. *)
  | _ -> None

let literal e = Option.is_some (const e)

(* An output made again where the folded code was: the call that made it,
   with its arguments as constants. A count given to `setThreads` resizes
   the pool or aborts; which of the two happened is already part of what
   the fold computed. *)
let output (o : Eval.output) =
  let arg (c, t) =
    match expr t c with Some e -> e | None -> Diagnostic.bug "stage 5: an output's argument it cannot write"
  in
  Stat.Eval { Expr.node = Expr.Runtime { fn = o.Eval.fn; args = List.map arg o.Eval.args }; ty = o.Eval.ty }

(* The bytes an output's call adds to the code: each argument's, a string
   its handle and its bytes, and at least a word for the call. *)
let output_size (o : Eval.output) =
  max 8 (List.fold_left (fun n (c, _) -> n + match c with V.Text s -> 24 + String.length s | _ -> 8) 0 o.Eval.args)
