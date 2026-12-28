(* Experimental (docs/experiments/goose-comparison): unless ZANE_LOOP_PUSHES=0
   in the environment, a call in a loop's body to a function whose whole
   body is one push onto the list its first argument names -- `core`'s
   `push` -- is written out there as that push, so that codegen sees the
   loop push onto the list once each time round and can make room for all
   of them before it (Emit, [Stat.Repeat]). *)

open Cgt.Nodes

let on () = Switches.get Switches.loop_pushes

(* The stride and layout of [f] when its body is a push of its second
   parameter onto the list its first names, and nothing else: `List`'s
   `push`, whose first parameter is the list, or `ListRef`'s, whose first
   is a record of one handle, the list at its offset 0. *)
let push_function (f : Func.t) =
  let list_arg list (e : Expr.t) =
    match e.Expr.node with
    | Expr.Local l -> l = list
    | Expr.Offset { base = { Expr.node = Expr.Local l; _ }; path = [ 0 ]; _ } -> l = list
    (* Default: only the first parameter, bare or as a record's member 0, is the list; any other
       expression is not. *)
    | _ -> false
  in
  let push list value copy = function
    | [
        Stat.Eval { Expr.node = Expr.Push { list = l; value = { Expr.node = Expr.Local v; _ }; stride; layout = Some layout }; _ };
        Stat.Return { Expr.node = Expr.Unit; _ };
      ]
      when (v = value || Some v = copy) && list_arg list l ->
        Some (stride, layout)
    (* Default: only a push of the value then a return of unit is a push function's body. *)
    | _ -> None
  in
  match (f.Func.params, f.Func.body) with
  | [ (list, _); (value, _) ], Stat.Let { id; value = { Expr.node = Expr.Local v; _ } } :: rest when v = value ->
      push list value (Some id) rest
  (* Default: any other two-parameter body is checked as it is. *)
  | [ (list, _); (value, _) ], body -> push list value None body
  (* Default: only a function of two parameters can be a push function. *)
  | _ -> None

let func pushes (f : Func.t) =
  let written_out (s : Stat.t) =
    match s with
    | Stat.Eval { Expr.node = Expr.Call { fn; args = [ ({ Expr.node = Expr.Address _; _ } as list); value ] }; _ }
      -> (
        match Hashtbl.find_opt pushes fn with
        | Some (stride, layout) ->
            [ Stat.Eval { Expr.node = Expr.Push { list; value; stride; layout = Some layout }; ty = Ty.Void } ]
        | None -> [ s ])
    (* Default: only a call of a push function on a slot is written out; any other statement keeps
       its form. *)
    | s -> [ s ]
  in
  let rec stats ss = List.map stat ss
  and stat (s : Stat.t) =
    match s with
    | Stat.Repeat { count; pass; independent; at; body } -> Stat.Repeat { count; pass; independent; at; body = List.concat_map written_out (stats body) }
    | Stat.Scope { id; body } -> Stat.Scope { id; body = stats body }
    | Stat.If { cond; body } -> Stat.If { cond; body = stats body }
    (* A worker's loop counts nothing, so no room is made ahead for it;
       a loop inside its body may still have some. *)
    | Stat.While { cond; body } -> Stat.While { cond; body = stats body }
    | Stat.Switch { value; cases } -> Stat.Switch { value; cases = List.map (fun (i, b) -> (i, stats b)) cases }
    | Stat.Eval ({ Expr.node = Expr.Expand e; _ } as x) ->
        Stat.Eval { x with Expr.node = Expr.Expand { e with body = stats e.body } }
    (* Default: only a loop, a scope, an [if], a [while], a [switch] and an evaluated expansion hold
       statements to search; any other statement keeps its form. *)
    | s -> s
  in
  { f with Func.body = stats f.Func.body }

(* Whether [e] or [s] changes a list's count itself, or calls a function
   through a value or into C that may call back into Zane, through a lambda
   it was given (Cgt.List_pure's [c_stays]). *)
let grows_expr ~c_stays (e : Expr.t) =
  match e.Expr.node with
  | Expr.Call_value _ -> true
  | Expr.Foreign_call _ -> not c_stays
  (* Default: any other node grows a list only through the runtime function that [Expr.runtime_call]
     names, which lists every node that calls the runtime. *)
  | _ -> ( match Expr.runtime_call e with Some fn -> (Cgt.Runtime.facts fn).Cgt.Runtime.grows | None -> false)

let grows_stat = function
  | Stat.Spawn _ | Stat.Join _ | Stat.Overwrite _ -> true
  | Stat.Let _ | Stat.Hold _ | Stat.Scope _ | Stat.Assign _ | Stat.Eval _ | Stat.Return _ | Stat.If _
  | Stat.Repeat _ | Stat.While _ | Stat.Switch _ | Stat.Leave _ | Stat.Store _ | Stat.Place _ | Stat.Reserve _ ->
      false

module Symbols = List_facts.Symbols

(* The functions with a body for which [bad kept] finds nothing, calling
   only functions [kept] holds: every one is taken to be such a function,
   then each that is not is dropped, until none changes. An imported
   function's body is another object's, so an imported function is never
   kept. *)
let settle (p : Program.t) bad =
  let start =
    List.fold_left
      (fun kept (f : Func.t) -> if f.Func.linkage <> Linkage.Imported then Symbols.add f.Func.symbol kept else kept)
      Symbols.empty p.Program.funcs
  in
  let rec go kept =
    let dropped = List.filter (fun (f : Func.t) -> Symbols.mem f.Func.symbol kept && bad kept f) p.Program.funcs in
    if dropped = [] then kept else go (List.fold_left (fun kept (f : Func.t) -> Symbols.remove f.Func.symbol kept) kept dropped)
  in
  go start

(* Cgt.List_pure's facts about [p], without its pushers: whether C stays
   out of Zane, which functions cannot change a list's count, and which
   cannot change a list's handle. *)
let pure (p : Program.t) : Cgt.List_pure.t =
  let c_stays =
    p.Program.entry <> None
    && p.Program.callbacks = []
    && List.for_all (fun (f : Func.t) -> f.Func.linkage <> Linkage.Imported) p.Program.funcs
  in
  let functions =
    settle p (fun kept f ->
        Cgt.Traverse.exists_in f.Func.body
          ~expr:(fun e ->
            (* Default: only a call of a function not yet known to keep counts can grow a list as
               well; any other expression is checked by [grows_expr]. *)
            grows_expr ~c_stays e || match e.Expr.node with Expr.Call { fn; _ } -> not (Symbols.mem fn kept) | _ -> false)
          ~stat:grows_stat)
  in
  let handles =
    settle p (fun kept f ->
        Cgt.List_pure.changes { List_facts.none with handles = kept; c_stays } f.Func.body)
  in
  { functions; handles; pushers = Symbols.empty; c_stays }

(* [p] with its loops' calls of push verbs written out, unless switched
   off; Cgt.List_pure's facts about it either way, which codegen's other
   loop facts read too (Loop_shapes.invariant_lists). *)
let program (p : Program.t) =
  let facts = pure p in
  let pushes = Hashtbl.create 8 in
  let pushers =
    List.fold_left
      (fun pushers (f : Func.t) ->
        match push_function f with
        | Some push ->
            Hashtbl.replace pushes f.Func.symbol push;
            if f.Func.linkage <> Linkage.Imported then Symbols.add f.Func.symbol pushers else pushers
        | None -> pushers)
      Symbols.empty p.Program.funcs
  in
  let p = { p with Program.list_facts = { facts with pushers } } in
  if not (on ()) then p else { p with Program.funcs = List.map (func pushes) p.Program.funcs }
