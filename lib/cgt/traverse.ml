(* Walking and rewriting the code-generation tree, for every pass over it:
   the parts of each node, a walk over every node, and a rewrite. A pass
   that only reads the tree uses [expr_parts], [stat_parts] or a walk; [map_*]
   rebuilds every node it visits, so it is for a pass that changes the tree. *)

open Nodes

(* The parts of an expression or a statement: the expressions directly in
   it, and the statement lists directly in it, each in the order they
   run. *)
let expr_parts (e : Expr.t) : Expr.t list * Stat.t list list =
  match e.Expr.node with
  | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _
  | Expr.Address _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ ->
      ([], [])
  | Expr.Deref x | Expr.Flip x | Expr.Convert x | Expr.Snapshot x -> ([ x ], [])
  | Expr.Call { args; _ } | Expr.Runtime { args; _ } | Expr.Math { args; _ } | Expr.Foreign_call { args; _ } ->
      (args, [])
  | Expr.Call_value { fn; args } -> (fn :: args, [])
  | Expr.Binary { left; right; _ } -> ([ left; right ], [])
  | Expr.Expand { body; _ } | Expr.Make_list { body; _ } -> ([], [ body ])
  | Expr.Record ms -> (List.map snd ms, [])
  | Expr.Member { value; _ } | Expr.Payload { value; _ } | Expr.Case { payload = value; _ }
  | Expr.Copy { value; _ } | Expr.Box { value; _ } | Expr.Escape { value; _ } ->
      ([ value ], [])
  | Expr.Offset { base; _ } -> ([ base ], [])
  | Expr.Take { address; _ } -> ([ address ], [])
  (* The value runs before the list makes room for it. *)
  | Expr.Push { list; value; _ } -> ([ value; list ], [])
  | Expr.Held { value; _ } -> ([ value ], [])

let stat_parts (s : Stat.t) : Expr.t list * Stat.t list list =
  match s with
  | Stat.Let { value; _ } | Stat.Hold { value; _ } | Stat.Assign { value; _ } -> ([ value ], [])
  | Stat.Eval e | Stat.Return e -> ([ e ], [])
  | Stat.Scope { body; _ } -> ([], [ body ])
  | Stat.If { cond; body } | Stat.While { cond; body } -> ([ cond ], [ body ])
  | Stat.Repeat { count; body; _ } -> ([ count ], [ body ])
  | Stat.Switch { value; cases } -> ([ value ], List.map snd cases)
  | Stat.Store { address; value } | Stat.Overwrite { address; value; _ }
  | Stat.Place { address; value; _ } ->
      ([ address; value ], [])
  | Stat.Spawn { args; _ } -> (args, [])
  | Stat.Leave _ | Stat.Reserve _ | Stat.Join _ -> ([], [])

(* Every expression and statement, outermost first. *)
let rec walk_expr ve vs (e : Expr.t) =
  ve e;
  let es, bodies = expr_parts e in
  List.iter (walk_expr ve vs) es;
  List.iter (walk_stats ve vs) bodies

and walk_stats ve vs ss = List.iter (walk_stat ve vs) ss

and walk_stat ve vs (s : Stat.t) =
  vs s;
  let es, bodies = stat_parts s in
  List.iter (walk_expr ve vs) es;
  List.iter (walk_stats ve vs) bodies

let exists_in stats ~expr ~stat =
  let found = ref false in
  walk_stats (fun e -> if expr e then found := true) (fun s -> if stat s then found := true) stats;
  !found

(* Whether [stats] can end at a point other than after their last statement:
   a statement returns, or leaves an expansion that is not inside [stats]. A
   [Leave] of an expansion inside [stats], the `return` of a verb expanded
   there, ends only that expansion. *)
let leaves stats =
  let inside = Hashtbl.create 8 in
  walk_stats
    (* Default: only an expansion has a label a [Leave] can name; any other node defines none. *)
    (fun e -> match e.Expr.node with Expr.Expand { label; _ } -> Hashtbl.replace inside label () | _ -> ())
    ignore stats;
  exists_in stats ~expr:(fun _ -> false) ~stat:(function
    | Stat.Return _ -> true
    | Stat.Leave l -> not (Hashtbl.mem inside l)
    | Stat.Let _ | Stat.Hold _ | Stat.Scope _ | Stat.Assign _ | Stat.Eval _ | Stat.If _
      | Stat.Repeat _ | Stat.While _ | Stat.Switch _ | Stat.Store _ | Stat.Overwrite _
      | Stat.Place _ | Stat.Reserve _ | Stat.Spawn _ | Stat.Join _ -> false)

(* A node with [me] applied to each expression directly in it and [ms] to
   each statement list directly in it, in the order [expr_parts] and
   [stat_parts] list them, which is the order they run in. *)
let map_expr_parts me ms (e : Expr.t) : Expr.t =
  let node =
    match e.Expr.node with
    | ( Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _
      | Expr.Address _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ ) as n ->
        n
    | Expr.Deref x -> Expr.Deref (me x)
    | Expr.Flip x -> Expr.Flip (me x)
    | Expr.Convert x -> Expr.Convert (me x)
    | Expr.Snapshot x -> Expr.Snapshot (me x)
    | Expr.Call { fn; args; from } -> Expr.Call { fn; args = List.map me args; from }
    | Expr.Runtime { fn; args } -> Expr.Runtime { fn; args = List.map me args }
    | Expr.Foreign_call { thunk; args } -> Expr.Foreign_call { thunk; args = List.map me args }
    | Expr.Math { fn; args } -> Expr.Math { fn; args = List.map me args }
    | Expr.Call_value { fn; args } ->
        let fn = me fn in
        Expr.Call_value { fn; args = List.map me args }
    | Expr.Binary { op; left; right } ->
        let left = me left in
        Expr.Binary { op; left; right = me right }
    | Expr.Expand { label; body; result } -> Expr.Expand { label; body = ms body; result }
    | Expr.Make_list { list; body } -> Expr.Make_list { list; body = ms body }
    | Expr.Record m -> Expr.Record (List.map (fun (i, x) -> (i, me x)) m)
    | Expr.Member { value; index } -> Expr.Member { value = me value; index }
    | Expr.Payload { value; index } -> Expr.Payload { value = me value; index }
    | Expr.Case { index; payload } -> Expr.Case { index; payload = me payload }
    | Expr.Copy { value; layout } -> Expr.Copy { value = me value; layout }
    | Expr.Box { value; layout } -> Expr.Box { value = me value; layout }
    | Expr.Escape { value; layout; exit } -> Expr.Escape { value = me value; layout; exit }
    | Expr.Offset { base; within; path } -> Expr.Offset { base = me base; within; path }
    | Expr.Take { address; layout } -> Expr.Take { address = me address; layout }
    | Expr.Push p ->
        let value = me p.value in
        Expr.Push { p with value; list = me p.list }
    | Expr.Held h -> Expr.Held { h with value = me h.value }
  in
  { e with Expr.node }

let map_stat_parts me ms (s : Stat.t) : Stat.t =
  match s with
  | Stat.Let { id; value } -> Stat.Let { id; value = me value }
  | Stat.Hold h -> Stat.Hold { h with value = me h.value }
  | Stat.Scope { id; body } -> Stat.Scope { id; body = ms body }
  | Stat.Assign { place; value } -> Stat.Assign { place; value = me value }
  | Stat.Eval e -> Stat.Eval (me e)
  | Stat.Return e -> Stat.Return (me e)
  | Stat.If { cond; body } ->
      let cond = me cond in
      Stat.If { cond; body = ms body }
  | Stat.While { cond; body } ->
      let cond = me cond in
      Stat.While { cond; body = ms body }
  | Stat.Repeat { count; pass; independent; at; body } ->
      let count = me count in
      Stat.Repeat { count; pass; independent; at; body = ms body }
  | Stat.Switch { value; cases } ->
      let value = me value in
      Stat.Switch { value; cases = List.map (fun (i, b) -> (i, ms b)) cases }
  | (Stat.Leave _ | Stat.Reserve _ | Stat.Join _) as s -> s
  | Stat.Store { address; value } ->
      let address = me address in
      Stat.Store { address; value = me value }
  | Stat.Overwrite o ->
      let address = me o.address in
      Stat.Overwrite { o with address; value = me o.value }
  | Stat.Place p ->
      let address = me p.address in
      Stat.Place { p with address; value = me p.value }
  | Stat.Spawn sp -> Stat.Spawn { sp with args = List.map me sp.args }

(* A rewrite, outermost first: [fe] and [fs] replace a node whole, or return
   [None] to keep the node and rewrite its parts. *)
let rec map_expr fe fs (e : Expr.t) : Expr.t =
  match fe e with Some e -> e | None -> map_expr_parts (map_expr fe fs) (map_stats fe fs) e

and map_stats fe fs ss = List.concat_map (map_stat fe fs) ss

and map_stat fe fs (s : Stat.t) : Stat.t list =
  match fs s with Some ss -> ss | None -> [ map_stat_parts (map_expr fe fs) (map_stats fe fs) s ]

(* The ids a node names in fields of its own, not in its parts: a local, a
   label, an arena or a spawned call's task, whether the node binds it or
   reads it. Every constructor is matched, so a new node that names an id
   does not compile here until its ids are listed. A pass that copies code
   with fresh ids, or picks ids no function uses, goes through [expr_ids],
   [stat_ids] and [rename] (tests/unit/traversals.ml checks them). *)
let expr_ids (e : Expr.t) : int list =
  match e.Expr.node with
  | Expr.Local i | Expr.Address i -> [ i ]
  | Expr.Expand { label; result; _ } -> label :: Option.to_list result
  | Expr.Make_list { list; _ } -> [ list ]
  | Expr.Held { id; scope; _ } -> [ id; scope ]
  | Expr.Escape { exit; _ } -> Option.to_list exit
  | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Deref _ | Expr.Call _
  | Expr.Call_value _ | Expr.Runtime _ | Expr.Foreign_call _ | Expr.Math _ | Expr.Binary _
    | Expr.Flip _
  | Expr.Convert _ | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _
    | Expr.Take _
  | Expr.Copy _ | Expr.Box _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ | Expr.Snapshot _
    | Expr.Push _ ->
      []

let stat_ids (s : Stat.t) : int list =
  match s with
  | Stat.Let { id; _ } -> [ id ]
  | Stat.Hold { id; scope; _ } | Stat.Reserve { id; scope; _ } -> [ id; scope ]
  | Stat.Scope { id; _ } -> [ id ]
  | Stat.Assign { place; _ } -> [ place.Expr.local ]
  | Stat.Repeat { pass; _ } -> Option.to_list pass
  | Stat.Leave l | Stat.Join l -> [ l ]
  | Stat.Spawn { task; scope; dest; _ } -> task :: scope :: Option.to_list dest
  | Stat.Eval _ | Stat.Return _ | Stat.If _ | Stat.While _ | Stat.Switch _ | Stat.Store _
    | Stat.Overwrite _
  | Stat.Place _ ->
      []

(* The ids among [expr_ids] and [stat_ids] that the node defines: a new
   local, label, arena or task, which a copy of the node gives a fresh
   number. *)
let expr_binds (e : Expr.t) : int list =
  match e.Expr.node with
  | Expr.Expand { label; result; _ } -> label :: Option.to_list result
  | Expr.Make_list { list; _ } -> [ list ]
  | Expr.Held { id; _ } -> [ id ]
  | Expr.Local _ | Expr.Address _ | Expr.Escape _ | Expr.Int _ | Expr.Float _ | Expr.Bool _
    | Expr.Text _ | Expr.Unit
  | Expr.Deref _ | Expr.Call _ | Expr.Call_value _ | Expr.Runtime _ | Expr.Foreign_call _
    | Expr.Math _ | Expr.Binary _
  | Expr.Flip _ | Expr.Convert _ | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _
    | Expr.Offset _
  | Expr.Take _ | Expr.Copy _ | Expr.Box _ | Expr.Layout _ | Expr.Function _ | Expr.Global _
    | Expr.Snapshot _ | Expr.Push _ ->
      []

let stat_binds (s : Stat.t) : int list =
  match s with
  | Stat.Let { id; _ } | Stat.Hold { id; _ } | Stat.Reserve { id; _ } | Stat.Scope { id; _ } -> [ id ]
  | Stat.Repeat { pass; _ } -> Option.to_list pass
  | Stat.Spawn { task; dest; _ } -> task :: Option.to_list dest
  | Stat.Assign _ | Stat.Leave _ | Stat.Join _ | Stat.Eval _ | Stat.Return _ | Stat.If _
    | Stat.While _
  | Stat.Switch _ | Stat.Store _ | Stat.Overwrite _ | Stat.Place _ ->
      []

(* The largest id [stats] name, or 0. *)
let largest_id stats =
  let top = ref 0 in
  let see i = if i > !top then top := i in
  walk_stats (fun e -> List.iter see (expr_ids e)) (fun s -> List.iter see (stat_ids s)) stats;
  !top

(* A node with every id [expr_ids] or [stat_ids] lists for it mapped by
   [f], its parts left as they are. *)
let renamed_stat f (s : Stat.t) : Stat.t =
  match s with
  | Stat.Let l -> Stat.Let { l with id = f l.id }
  | Stat.Hold h -> Stat.Hold { h with id = f h.id; scope = f h.scope }
  | Stat.Reserve r -> Stat.Reserve { r with id = f r.id; scope = f r.scope }
  | Stat.Scope sc -> Stat.Scope { sc with id = f sc.id }
  | Stat.Assign a -> Stat.Assign { a with place = { a.place with Expr.local = f a.place.Expr.local } }
  | Stat.Repeat r -> Stat.Repeat { r with pass = Option.map f r.pass }
  | Stat.Leave l -> Stat.Leave (f l)
  | Stat.Join l -> Stat.Join (f l)
  | Stat.Spawn sp -> Stat.Spawn { sp with task = f sp.task; scope = f sp.scope; dest = Option.map f sp.dest }
  | ( Stat.Eval _ | Stat.Return _ | Stat.If _ | Stat.While _ | Stat.Switch _ | Stat.Store _
    | Stat.Overwrite _
    | Stat.Place _ ) as s ->
      s

let renamed_expr f (e : Expr.t) : Expr.t =
  let node =
    match e.Expr.node with
    | Expr.Local i -> Expr.Local (f i)
    | Expr.Address i -> Expr.Address (f i)
    | Expr.Expand x -> Expr.Expand { x with label = f x.label; result = Option.map f x.result }
    | Expr.Make_list m -> Expr.Make_list { m with list = f m.list }
    | Expr.Held h -> Expr.Held { h with id = f h.id; scope = f h.scope }
    | Expr.Escape x -> Expr.Escape { x with exit = Option.map f x.exit }
    | ( Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Deref _
      | Expr.Call _
      | Expr.Call_value _ | Expr.Runtime _ | Expr.Foreign_call _ | Expr.Math _ | Expr.Binary _
        | Expr.Flip _
      | Expr.Convert _ | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _
        | Expr.Offset _ | Expr.Take _
      | Expr.Copy _ | Expr.Box _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ | Expr.Snapshot _
        | Expr.Push _ ) as n ->
        n
  in
  { e with Expr.node }

(* [stats] with every id [expr_ids] and [stat_ids] list mapped by [f]. *)
let rec rename f stats = List.map (rename_stat f) stats
and rename_stat f s = map_stat_parts (rename_expr f) (rename f) (renamed_stat f s)
and rename_expr f e = map_expr_parts (rename_expr f) (rename f) (renamed_expr f e)

(* [stats] with each push, borrowed value, new list and pass counter
   written out as the statements and expansions they stand for
   (Stat.explicit, Stat.push_expansion, Stat.held_expansion,
   Stat.list_expansion), [fresh] giving the ids they
   need. For a pass that rewrites a loop statement by statement, such as
   one that gives each local of a copy its own storage. *)
let rec expanded ~fresh stats = List.concat_map (expanded_stat ~fresh) stats

and expanded_stat ~fresh (s : Stat.t) =
  let ex = expanded_expr ~fresh and ss = expanded ~fresh in
  match s with
  | Stat.Repeat { pass = Some _; _ } -> List.map (map_stat_parts ex ss) (Stat.explicit s)
  (* Default: only a loop with a step between passes is written out here; [map_stat_parts] carries
     every other statement, a new one included, through with its parts expanded. *)
  | s -> [ map_stat_parts ex ss s ]

and expanded_expr ~fresh (e : Expr.t) =
  match e.Expr.node with
  | Expr.Make_list { list; body } -> Stat.list_expansion ~fresh ~list ~body:(expanded ~fresh body) e.Expr.ty
  | Expr.Push { list; value; stride; layout } ->
      Stat.push_expansion ~fresh ~list:(expanded_expr ~fresh list) ~value:(expanded_expr ~fresh value) ~stride ~layout
  | Expr.Held { id; scope; value; layout } ->
      Stat.held_expansion ~fresh ~id ~scope ~value:(expanded_expr ~fresh value) ~layout
  (* Default: [map_expr_parts] carries every other node, a new one included, through with its parts
     expanded. *)
  | _ -> map_expr_parts (expanded_expr ~fresh) (expanded ~fresh) e

(* [stats] as [expanded] writes them out, with ids below 0, for a pass that
   only measures or queries code: a size or a cost counts what a push, a new
   list or a pass counter runs, so a pass with a budget accepts the same
   code as when lowering wrote each out itself. *)
let as_written stats =
  let next = ref 0 in
  expanded
    ~fresh:(fun () ->
      decr next;
      !next)
    stats

(* How many nodes [stats] run, each push, new list and pass counter counted
   as written out ([as_written]). *)
let size stats =
  let n = ref 0 in
  walk_stats (fun _ -> incr n) (fun _ -> incr n) (as_written stats);
  !n
