(* A scope's frame (docs/design/lowering.md §9): the runtime's record of the
   scope first, then every slot the scope places and every call it spawns,
   each at an offset fixed here. Every size is known now, so the runtime
   places a whole frame at once when the scope opens, and a slot is an
   address the frame's start plus a constant. *)

open Cgt.Nodes

(* A frame's record, and the header before a spawned call's own frame
   (runtime/zane_abi.h). *)
let record = Abi.mark_size
let task = Abi.task_size

(* The guard after a context's range (ZANE_GUARD): a frame no larger is
   stopped by the guard if it does not fit, and a larger one is checked
   before it is placed. *)
let guard = Abi.guard

type t = {
  size : int;
  (* Where each slot is, by its local, and each spawned call's header, by
     its task. *)
  offsets : (int, int) Hashtbl.t;
  (* Whether a slot the scope places has a layout [handles] holds: only
     such a slot is listed for the drain whether or not drains are checked. *)
  handles : bool;
  (* Whether the scope spawns a call: only such a scope's drain may have a
     call to wait for, since a spawned call waits on the scope it is placed
     in, the innermost open scope where it starts (runtime/spawn.c). *)
  spawns : bool;
}

(* The frame of scope [id], whose statements are [body]. A slot the scope
   places is placed once per entry, so one under a loop with no scope of its
   own, which would take a new slot each time round, or in a nested scope,
   which places its own, is lowering's mistake. Every offset is checked
   against Ty.limit before it is taken, and a frame that reaches it raises
   Ty.Too_large. *)
let layout ?(handles = fun _ -> false) symbol id body =
  let offsets = Hashtbl.create 8 in
  let holds = ref false and spawns = ref false in
  let size = ref record in
  let place key (bytes, align) =
    if align > 16 then Diagnostic.bug (Printf.sprintf "frames: `%s` has a slot aligned past 16" symbol);
    let at = Ty.round_up !size align in
    Hashtbl.replace offsets key at;
    size := Ty.below_limit (Ty.add at bytes)
  in
  let placed ~again =
    if again then
      Diagnostic.bug
        (Printf.sprintf "frames: `%s` places a slot of arena %%%d under a loop or a nested scope"
           symbol id)
  in
  let rec stat again (s : Stat.t) =
    (match s with
    | Stat.Hold { id = local; scope; value; layout } when scope = id ->
        placed ~again;
        if handles layout then holds := true;
        place local (Ty.size_align value.Expr.ty)
    | Stat.Reserve { id = local; scope; ty; layout } when scope = id ->
        placed ~again;
        if handles layout then holds := true;
        place local (Ty.size_align ty)
    | Stat.Spawn { task = t; scope; frame; dest; _ } when scope = id ->
        placed ~again;
        spawns := true;
        let bytes, align = Ty.size_align frame in
        if align > 8 then
          Diagnostic.bug (Printf.sprintf "frames: `%s` spawns a call whose frame is aligned past a word" symbol);
        place t (Ty.add task bytes, 8);
        (* Default: a spawned call's frame starts with its result; a frame of any other type holds
           none. *)
        let result = match frame with Ty.Struct (r :: _) -> r | _ -> Ty.Void in
        Option.iter (fun d -> place d (Ty.size_align result)) dest
    | Stat.Hold _ | Stat.Reserve _ | Stat.Spawn _ | Stat.Let _ | Stat.Scope _ | Stat.Assign _
      | Stat.Eval _ | Stat.Return _ | Stat.If _ | Stat.Repeat _ | Stat.While _ | Stat.Switch _
      | Stat.Leave _ | Stat.Store _ | Stat.Overwrite _ | Stat.Place _ | Stat.Join _ -> ());
    let es, bodies = Cgt.Traverse.stat_parts s in
    let inner =
      match s with
      | Stat.Repeat _ | Stat.While _ | Stat.Scope _ -> true
      | Stat.Let _ | Stat.Hold _ | Stat.Assign _ | Stat.Eval _ | Stat.Return _ | Stat.If _
        | Stat.Switch _ | Stat.Leave _ | Stat.Store _ | Stat.Overwrite _ | Stat.Place _
        | Stat.Reserve _ | Stat.Spawn _ | Stat.Join _ -> again
    in
    List.iter (expr again) es;
    List.iter (List.iter (stat inner)) bodies
  and expr again (e : Expr.t) =
    (match e.Expr.node with
    | Expr.Held { id = local; scope; value; layout } when scope = id ->
        placed ~again;
        if handles layout then holds := true;
        place local (Ty.size_align value.Expr.ty)
    | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _
      | Expr.Address _ | Expr.Deref _ | Expr.Call _ | Expr.Call_value _ | Expr.Runtime _
      | Expr.Foreign_call _ | Expr.Math _ | Expr.Binary _ | Expr.Flip _ | Expr.Convert _
      | Expr.Expand _ | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _
      | Expr.Take _ | Expr.Copy _ | Expr.Box _ | Expr.Layout _ | Expr.Function _ | Expr.Global _
      | Expr.Snapshot _ | Expr.Escape _ | Expr.Make_list _ | Expr.Push _ | Expr.Held _ -> ());
    let es, bodies = Cgt.Traverse.expr_parts e in
    List.iter (expr again) es;
    List.iter (List.iter (stat again)) bodies
  in
  List.iter (stat false) body;
  { size = Ty.below_limit (Ty.round_up !size 16); offsets; handles = !holds; spawns = !spawns }
