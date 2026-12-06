(* Which block arguments run more than once (docs/design/semantics.md §9):
   `@controlflow$repeat`'s body, and a block a verb runs more than once,
   found to a fixed point over every body. A block run at most once sees
   nothing that an earlier run of the same block left behind, and the
   read-only and spawn analyses both rely on that. *)

module T = Nodes
module S = Signature

(* The arguments a call passes, by position: a type written where a value
   goes, or a number given to an explicit number parameter, picks the
   instance and passes nothing (generics.md §5.3), so the remaining arguments
   line up with the instance's parameters. *)
let passed env callee args =
  let bound =
    match Env.signature_of env callee with
    | Some sg when List.length sg.S.params = List.length args ->
        List.map (fun (p : S.param) -> Option.is_some p.S.binds) sg.S.params
    | _ -> List.map (fun _ -> false) args
  in
  List.combine bound args
  |> List.filter_map (fun (bound, arg) ->
         match arg with
         | T.Arg.Value { T.Expr.node = T.Expr.Type_arg _; _ } -> None
         | _ -> if bound then None else Some arg)

(* Whether the argument at [i] of a call to [r] is run more than once: it is
   when it is `@controlflow$repeat`'s body, or a block parameter that
   [declared] reports the verb runs more than once. *)
let runs_often_by declared (r : T.Verb_ref.t) i =
  match r.T.Verb_ref.owner with
  | S.Intrinsic "@controlflow$repeat" -> i = 1
  (* A worker's step runs again and again, but it is a function value and
     never a block (control-flow.md §4.1); if it were a block, it would run
     more than once. *)
  | S.Intrinsic "@controlflow$work" -> i = 1
  | S.Intrinsic "@controlflow$register" -> i = 2
  (* So is a worker pool's (concurrency.md §6.2): it follows the pool and
     the element, and the sources when there are any. *)
  | S.Intrinsic ("@primitives$start" | "@primitives$startAlone") -> i = 2
  | S.Intrinsic ("@primitives$startOn" | "@primitives$startAloneOn") -> i = 3
  | S.Declared id -> declared id i
  | S.Intrinsic _ -> false

let runs_often multi = runs_often_by (fun id i -> Hashtbl.mem multi (id, i))

let call_parts env (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } ->
      Some (callee, passed env callee args)
  | _ -> None

(* One body's walk in the fixed point. A verb's summary is the indices of the
   block parameters it runs more than once: a verb runs a block parameter more
   than once when it passes the parameter to a position that runs more than
   once, passes it anywhere from inside a block that runs more than once, or
   passes it at more than one call. *)
let find_multi env summaries (id, (params : T.Local.t list), (body : T.Block.t)) =
  let mark id i = Fixpoint.add summaries id [ i ] in
  let runs_often = runs_often_by (fun id i -> List.mem i (Fixpoint.read summaries id)) in
  let param l =
    let rec find i = function
      | [] -> None
      | (p : T.Local.t) :: rest -> if p.T.Local.id = l then Some i else find (i + 1) rest
    in
    find 0 params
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
            | _ -> ())
          args
    | _ -> ());
    (match call_parts env e with
    | Some (callee, args) ->
        List.iteri
          (fun i a ->
            match a with
            | T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); _ } -> (
                match param l.T.Local.id with
                | Some p ->
                    if often || runs_often callee i then mark id p;
                    (* A block parameter passed at two calls may run once
                       at each, as `both` runs its block (control-flow.md
                       §4.4). *)
                    if Hashtbl.mem passes p then mark id p else Hashtbl.replace passes p ()
                | None -> ())
            | _ -> ())
          args
    | None -> ());
    let blocks =
      match call_parts env e with
      | Some (callee, args) ->
          List.concat
            (List.mapi
               (fun i a ->
                 match a with T.Arg.Block b -> [ (b, often || runs_often callee i) ] | _ -> [])
               args)
      | None -> (
          match e.T.Expr.node with
          | T.Expr.Call_value { args; _ } ->
              List.filter_map (function T.Arg.Block b -> Some (b, true) | _ -> None) args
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
  block false body

(* Every verb body with its declaration and parameters, instances included. *)
let bodies (p : T.Program.t) =
  List.concat_map
    (fun (pkg : T.Package.t) ->
      List.filter_map
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Verb { body = T.Decl.Checked { params; body }; _ } ->
              Some (d.T.Decl.id, params, body)
          | _ -> None)
        pkg.T.Package.decls)
    p.T.Program.packages
  @ List.map
      (fun (i : T.Instance.t) -> (i.T.Instance.decl, i.T.Instance.params, i.T.Instance.body))
      p.T.Program.instances

(* Each block parameter, by verb and index, that its verb runs more than
   once. *)
let compute env (p : T.Program.t) =
  let summaries = Fixpoint.create ~empty:[] ~union:(fun a b -> List.sort_uniq compare (a @ b)) ~equal:( = ) in
  let bodies = bodies p in
  Fixpoint.settle summaries bodies (fun ~report body -> if not report then find_multi env summaries body);
  let multi : (int * int, unit) Hashtbl.t = Hashtbl.create 16 in
  List.iter
    (fun (id, _, _) -> List.iter (fun i -> Hashtbl.replace multi (id, i) ()) (Fixpoint.read summaries id))
    bodies;
  multi

(* For each of a call's arguments, whether it is a block run more than once.
   The checker cannot see into a call through a function value, so every
   block passed to such a call is taken to run more than once. *)
let often env multi (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } ->
      let kept = passed env callee args in
      List.map
        (fun a ->
          match a with
          | T.Arg.Block _ -> (
              let rec index i = function
                | [] -> None
                | x :: rest -> if x == a then Some i else index (i + 1) rest
              in
              match index 0 kept with Some i -> runs_often multi callee i | None -> false)
          | T.Arg.Value _ -> false)
        args
  | T.Expr.Call_value { args; _ } ->
      List.map (function T.Arg.Block _ -> true | T.Arg.Value _ -> false) args
  | _ -> []
