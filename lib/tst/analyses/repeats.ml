(* Which block arguments run more than once (docs/design/semantics.md §9):
   `@controlflow$repeat`'s body, and a block a verb runs more than once,
   found to a fixed point over every body. A block run at most once sees
   nothing that an earlier run of the same block left behind, and the
   read-only and spawn analyses both rely on that. *)

module T = Nodes
module S = Signature

(* Whether the argument at parameter [i] of a call to [r] is run more than
   once: it is when the intrinsic's row lists the parameter (Intrinsic.often),
   such as `@controlflow$repeat`'s body, or when it is a block parameter that
   [declared] reports the verb runs more than once. [i] is the parameter's
   index in the signature (Call.pass.index). A worker's step and a worker
   pool's step run again and again too; each is a function value and never a
   block (control-flow.md §4.1, concurrency.md §6.2), but the row lists it,
   since a block there would run more than once. *)
let runs_often_by declared (r : T.Verb_ref.t) i =
  match r.T.Verb_ref.owner with
  | S.Intrinsic row -> List.mem i row.Intrinsic.often
  | S.Declared id -> declared id i

let runs_often multi = runs_often_by (fun id i -> Hashtbl.mem multi (id, i))

(* A call to a verb, with the arguments that pass a value or a block
   (Call.passed). *)
let call_parts (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } ->
      Some (callee, Call.passed (Call.of_ref callee args))
  (* Default: only calls and constructs have a callee reference; any other node, a new one included,
     has no call parts. *)
  | _ -> None

(* One body's walk in the fixed point. A verb's summary is the indices of the
   block parameters it runs more than once: a verb runs a block parameter more
   than once when it passes the parameter to a position that runs more than
   once, passes it anywhere from inside a block that runs more than once, or
   passes it at more than one call. A block parameter is counted by its
   index in the signature. *)
let find_multi summaries (b : Bodies.t) =
  let id = b.Bodies.decl and params = Bodies.params b in
  let mark id i = Fixpoint.add summaries id [ i ] in
  let runs_often = runs_often_by (fun id i -> List.mem i (Fixpoint.read summaries id)) in
  let param l =
    Option.map
      (fun (p : T.Parameter.t) -> p.T.Parameter.index)
      (List.find_opt (fun (p : T.Parameter.t) -> p.T.Parameter.local.T.Local.id = l) params)
  in
  let passes = Hashtbl.create 4 in
  let rec block often (b : T.Block.t) =
    List.iter (fun s -> List.iter (expr often) (Traverse.stat_exprs s)) b.T.Block.stats
  and expr often (e : T.Expr.t) =
    (* The checker cannot see into a function value, so a function value
       may run a block it is given any number of times. *)
    (match e.T.Expr.node with
    | T.Expr.Call_value { args; _ } ->
        List.iter
          (function
            | T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); _ } -> (
                match param l.T.Local.id with Some p -> mark id p | None -> ())
            (* Default: only a local passed as an argument can be a parameter passed again; any
               other argument, a new node included, marks nothing. *)
            | _ -> ())
          args
    (* Default: only these calls pass locals to parameters; any other node, a new one included,
       marks nothing. *)
    | _ -> ());
    (match call_parts e with
    | Some (callee, args) ->
        List.iter
          (fun (pass : Call.pass) ->
            let i = pass.Call.index in
            match pass.Call.arg with
            | T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); _ } -> (
                match param l.T.Local.id with
                | Some p ->
                    if often || runs_often callee i then mark id p;
                    (* A block parameter passed at two calls may run once
                       at each, as `both` runs its block (control-flow.md
                       §4.4). *)
                    if Hashtbl.mem passes p then mark id p else Hashtbl.replace passes p ()
                | None -> ())
            (* Default: only a local passed as an argument can be a parameter passed again; any
               other argument, a new node included, marks nothing. *)
            | _ -> ())
          args
    | None -> ());
    let blocks =
      match call_parts e with
      | Some (callee, args) ->
          List.filter_map
            (fun (pass : Call.pass) ->
              match pass.Call.arg with
              | T.Arg.Block b -> Some (b, often || runs_often callee pass.Call.index)
              | T.Arg.Value _ -> None)
            args
      | None -> (
          match e.T.Expr.node with
          | T.Expr.Call_value { args; _ } ->
              List.filter_map (function T.Arg.Block b -> Some (b, true) | _ -> None) args
          (* Default: only a call through a value has its own block arguments here; any other node,
             a new one included, has none. *)
          | _ -> [])
    in
    List.iter
      (function
        | Traverse.Same x -> expr often x
        | Traverse.Block b -> (
            match List.assq_opt b blocks with
            | Some o -> block o b
            | None -> block often b)
        | Traverse.Arm b | Traverse.Handler b -> block often b
        | Traverse.Lambda _ -> ())
      (Traverse.parts e)
  in
  Bodies.walk ~block:(block false) ~value:(expr false) b

(* Each block parameter, by verb and index, that its verb runs more than
   once. *)
let compute (p : T.Program.t) =
  let summaries = Fixpoint.create ~empty:[] ~union:(fun a b -> List.sort_uniq compare (a @ b)) ~equal:( = ) in
  (* Only a verb or a subscript has block parameters; a value has none. *)
  let bodies = Bodies.signed (Bodies.all p) in
  Fixpoint.settle summaries bodies (fun ~report body -> if not report then find_multi summaries body);
  let multi : (int * int, unit) Hashtbl.t = Hashtbl.create 16 in
  List.iter
    (fun (b : Bodies.t) ->
      List.iter (fun i -> Hashtbl.replace multi (b.Bodies.decl, i) ()) (Fixpoint.read summaries b.Bodies.decl))
    bodies;
  multi

(* For each of a call's arguments, whether it is a block run more than once.
   The checker cannot see into a call through a function value, so every
   block passed to such a call is taken to run more than once. *)
let often multi (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } ->
      List.map
        (fun (pass : Call.pass) ->
          match pass.Call.arg with
          | T.Arg.Block _ -> runs_often multi callee pass.Call.index
          | T.Arg.Value _ -> false)
        (Call.of_ref callee args)
  | T.Expr.Call_value { args; _ } ->
      List.map (function T.Arg.Block _ -> true | T.Arg.Value _ -> false) args
  (* Default: only calls pass blocks; any other node, a new one included, has no block arguments. *)
  | _ -> []
