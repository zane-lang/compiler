(* Experimental partial inlining (docs/experiments/goose-comparison): when a
   function's body has a cheap exit path, each call the function makes to
   itself is preceded by a copy of that exit path, so the call is made only
   when the cheap path is not taken. A recursion's base case is the common
   cheap path: `make(depth - 1)` builds a leaf in its caller when `depth - 1`
   is 0, and `check(p.left)` counts one when `p.left` is a leaf, where each
   was a call before. LLVM never inlines a function into itself, and runs no
   partial inliner at `-O2`, so stage 5 does it (opt-O11).

   A function's copy is its body with every arm of a branch or a switch
   that calls anything, or does more than a few steps of work, replaced by
   a jump to the call. What is kept must change nothing the call would do
   again: anything with an effect may only be part of a value the copy
   returns, which ends it. A copy that keeps no way out is not made. The
   copy is of the body as lowering left it, which calls nothing, so it is
   made once whatever calls what. *)

open Cgt.Nodes

(* How many nodes a function's kept way out may have. *)
let budget = 48

(* The runtime functions the kept part of a copy may call outside a returned
   value: reads, which change nothing. *)
let reads fn = (Cgt.Runtime.facts fn).Cgt.Runtime.peel_read

exception Unfit

(* A value that names no local: a constant, such as a case with nothing in
   it. It owns no blocks, so its escape moves nothing, and a copy returns it
   without one ([instantiate]). *)
let constant (e : Expr.t) =
  not
    (Cgt.Traverse.exists_in [ Stat.Eval e ]
       ~expr:(fun e ->
         match e.Expr.node with
         | Expr.Local _ | Expr.Address _ | Expr.Call _ | Expr.Call_value _ | Expr.Box _ | Expr.Runtime _
         | Expr.Make_list _ | Expr.Push _ ->
             true
         | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Deref _ | Expr.Foreign_call _
         | Expr.Math _ | Expr.Binary _ | Expr.Flip _ | Expr.Convert _ | Expr.Expand _ | Expr.Record _
         | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _ | Expr.Take _ | Expr.Copy _
         | Expr.Layout _ | Expr.Function _ | Expr.Global _ | Expr.Snapshot _ | Expr.Escape _ | Expr.Held _ ->
             false)
       ~stat:(fun _ -> false))

(* The kept part of [f]'s body, with each arm that calls or loops replaced
   by [bail], or [None] when it keeps no way out or breaks a rule above. *)
let template (f : Func.t) bail : Stat.t list option =
  let costly ss =
    Cgt.Traverse.exists_in ss
      (* Default: only a call, a call through a value and [Held] make an arm leave for the call; any
         other expression stays in the copy, where [check_expr] refuses one with an effect. *)
      ~expr:(fun e -> match e.Expr.node with Expr.Call _ | Expr.Call_value _ | Expr.Held _ -> true | _ -> false)
      ~stat:(function
        | Stat.Repeat _ | Stat.While _ | Stat.Spawn _ | Stat.Join _ | Stat.Scope _ | Stat.Hold _ | Stat.Reserve _ -> true
        (* Default: only a loop, a spawn, a join, a scope, a hold and a reservation make an arm
           leave for the call; any other statement stays in the copy, where [check_stat] refuses one
           with an effect. *)
        | _ -> false)
  in
  (* An arm that calls or loops leaves for the call. A list is cut at its
     first statement that does, except where that statement's value is an
     expansion, whose body is cut the same way. *)
  let rec prune = function
    | [] -> []
    | s :: rest -> (
        match prune_stat s with Some s -> s :: prune rest | None -> [ Stat.Leave bail ])
  and arm body = if costly body then [ Stat.Leave bail ] else body
  and inside (e : Expr.t) =
    match e.Expr.node with
    | Expr.Expand x -> Some { e with node = Expr.Expand { x with body = prune x.body } }
    (* Default: only an expansion has a body to cut; any other value cannot be kept in part. *)
    | _ -> None
  and prune_stat (s : Stat.t) =
    match s with
    | Stat.If { cond; body } when not (costly [ Stat.Eval cond ]) -> Some (Stat.If { cond; body = arm body })
    | Stat.Switch { value; cases } when not (costly [ Stat.Eval value ]) ->
        Some (Stat.Switch { value; cases = List.map (fun (i, b) -> (i, arm b)) cases })
    | s when not (costly [ s ]) -> Some s
    | Stat.Let { id; value } -> Option.map (fun value -> Stat.Let { id; value }) (inside value)
    | Stat.Assign { place; value } -> Option.map (fun value -> Stat.Assign { place; value }) (inside value)
    | Stat.Eval e -> Option.map (fun e -> Stat.Eval e) (inside e)
    | Stat.Return e -> Option.map (fun e -> Stat.Return e) (inside e)
    (* Default: only a let, an assignment, an evaluation and a return can keep a costly value in
       part; any other statement is cut. *)
    | _ -> None
  in
  let bails ss = Cgt.Traverse.exists_in ss ~expr:(fun _ -> false) ~stat:(fun s -> s = Stat.Leave bail) in
  (* A copy is worth making when some arm of a branch gets out without
     leaving for the call, or when nothing in it leaves for the call. *)
  let useful kept =
    let found = ref false in
    Cgt.Traverse.walk_stats
      (fun _ -> ())
      (function
        | Stat.If { body; _ } -> if not (bails body) then found := true
        | Stat.Switch { cases; _ } -> if List.exists (fun (_, b) -> not (bails b)) cases then found := true
        (* Default: only an [if] and a [switch] have arms that can get out; any other statement has
           none. *)
        | _ -> ())
      kept;
    !found || not (bails kept)
  in
  (* Default: only a body that is one scope is unwrapped; any other body is used as it is. *)
  let body = match f.Func.body with [ Stat.Scope { body; _ } ] -> body | body -> body in
  let kept = prune body in
  (* Effects only inside a returned value, and nothing a scope would own. *)
  let returns = ref false in
  let rec check_expr ~returned (e : Expr.t) =
    (match e.Expr.node with
    | Expr.Escape { value; _ } when returned && constant value -> ()
    | Expr.Call _ | Expr.Call_value _ | Expr.Foreign_call _ | Expr.Escape _ | Expr.Box _ | Expr.Copy _ | Expr.Take _
    | Expr.Snapshot _ ->
        raise Unfit
    | Expr.Runtime { fn; _ } when not (returned || reads fn) -> raise Unfit
    | Expr.Make_list _ when not (returned || reads Cgt.Runtime.List_new) -> raise Unfit
    (* A push stores into the list's new element. *)
    | Expr.Push _ -> raise Unfit
    (* A borrowed value is held, as a [Hold] is. *)
    | Expr.Held _ -> raise Unfit
    | Expr.Runtime _ | Expr.Make_list _ | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit
    | Expr.Local _ | Expr.Address _ | Expr.Deref _ | Expr.Math _ | Expr.Binary _ | Expr.Flip _ | Expr.Convert _
    | Expr.Expand _ | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _
    | Expr.Layout _ | Expr.Function _ | Expr.Global _ ->
        ());
    let es, bodies = Cgt.Traverse.expr_parts e in
    List.iter (check_expr ~returned) es;
    List.iter (check_stats ~returned) bodies
  and check_stats ~returned ss = List.iter (check_stat ~returned) ss
  and check_stat ~returned (s : Stat.t) =
    match s with
    | Stat.Return e ->
        returns := true;
        check_expr ~returned:true e
    | Stat.Store _ | Stat.Overwrite _ | Stat.Place _ | Stat.Repeat _ | Stat.While _ | Stat.Spawn _
    | Stat.Join _ | Stat.Scope _ | Stat.Hold _ | Stat.Reserve _ ->
        raise Unfit
    (* A write through a pointer reaches the caller's place, which the call
       made after a bail would write again. *)
    | Stat.Assign { place; _ } when place.Expr.deref -> raise Unfit
    | (Stat.Let _ | Stat.Assign _ | Stat.Eval _ | Stat.If _ | Stat.Switch _ | Stat.Leave _) as s ->
        let es, bodies = Cgt.Traverse.stat_parts s in
        List.iter (check_expr ~returned) es;
        List.iter (check_stats ~returned) bodies
  in
  try
    check_stats ~returned:false kept;
    (* A push or a new list counts as what it runs (Cgt.Traverse.size). *)
    if !returns && Cgt.Traverse.size kept <= budget && useful kept then Some kept else None
  with Unfit -> None

(* The largest id [f] uses for a local, a label or a scope. *)
let largest (f : Func.t) = List.fold_left (fun m (i, _) -> max m i) (Cgt.Traverse.largest_id f.Func.body) f.Func.params

type copy = { params : (int * Ty.t) list; bail : int; kept : Stat.t list; ret : Ty.t; values : int list }

(* [kept] with each of its ids renamed by [rename], each `return` made a
   store into [result] and a leave of [out]. *)
let instantiate rename ~out ~result (kept : Stat.t list) =
  let rec stats ss = List.concat_map stat ss
  and stat (s : Stat.t) : Stat.t list =
    match s with
    | Stat.Return e -> (
        let e = expr e in
        match result with
        | Some (r, ty) -> [ Stat.Assign { place = { local = r; deref = false; ty; path = [] }; value = e }; Stat.Leave out ]
        | None -> [ Stat.Eval e; Stat.Leave out ])
    (* Default: any other statement is renamed and copied part by part. *)
    | s -> [ Cgt.Traverse.map_stat_parts expr stats (Cgt.Traverse.renamed_stat rename s) ]
  and expr (e : Expr.t) : Expr.t =
    match e.Expr.node with
    | Expr.Escape { value; _ } when constant value -> expr value
    (* Default: any other expression is renamed and copied part by part. *)
    | _ -> Cgt.Traverse.map_expr_parts expr stats (Cgt.Traverse.renamed_expr rename e)
  in
  stats kept

(* Every call in [f] to itself, when it has a copy, made to try the copy
   first. A call from outside the recursion is left as it is: it enters the
   recursion once, at a depth where the cheap path is rarely taken,
   so a copy there costs its test on every call and saves few. *)
let rewrite copies (f : Func.t) : Func.t =
  let next = ref (largest f) in
  let fresh () = incr next; !next in
  let added = ref [] in
  let fe (e : Expr.t) =
    match e.Expr.node with
    | Expr.Call { fn; args; from } when fn = f.Func.symbol -> (
        match Hashtbl.find_opt copies fn with
        | None -> None
        | Some c ->
            let out = fresh () and bail = fresh () in
            let table = Hashtbl.create 16 in
            let given = List.map (fun (p, ty) -> (p, fresh (), ty)) c.params in
            List.iter (fun (p, a, _) -> Hashtbl.replace table p a) given;
            Hashtbl.replace table c.bail bail;
            let rename i =
              match Hashtbl.find_opt table i with
              | Some j -> j
              | None ->
                  let j = fresh () in
                  Hashtbl.replace table i j;
                  if List.mem i c.values then added := j :: !added;
                  j
            in
            let result = if c.ret = Ty.Void then None else Some (fresh (), c.ret) in
            let lets = List.map2 (fun (_, a, _) arg -> Stat.Let { id = a; value = arg }) given args in
            let call = { e with node = Expr.Call { fn; args = List.map (fun (_, a, ty) -> { Expr.node = Expr.Local a; ty }) given; from } } in
            let tried = instantiate rename ~out ~result c.kept in
            let fallback =
              match result with
              | Some (r, ty) -> [ Stat.Assign { place = { local = r; deref = false; ty; path = [] }; value = call }; Stat.Leave out ]
              | None -> [ Stat.Eval call; Stat.Leave out ]
            in
            let body =
              lets
              @ [ Stat.Eval { Expr.node = Expr.Expand { label = bail; body = tried; result = None }; ty = Ty.Void } ]
              @ fallback
            in
            Some { e with node = Expr.Expand { label = out; body; result = Option.map fst result } })
    (* Default: the peel tries the copy first only for a call of the function to itself;
       any other expression keeps its form. *)
    | _ -> None
  in
  let body = Cgt.Traverse.map_stats fe (fun _ -> None) f.Func.body in
  { f with body; values = f.Func.values @ !added }

(* The pass precedes every function's calls to itself with the copy, when the
   copy fits. The pass runs unless `ZANE_PARTIAL_INLINE` is 0. *)
let program (p : Program.t) : Program.t =
  if not (Switches.get Switches.partial_inline) then p
  else begin
    let copies = Hashtbl.create 16 in
    List.iter
      (fun (f : Func.t) ->
        if f.Func.body <> [] then begin
          let bail = largest f + 1 in
          match template f bail with
          | Some kept ->
              Hashtbl.replace copies f.Func.symbol
                { params = f.Func.params; bail; kept; ret = f.Func.ret; values = f.Func.values }
          | None -> ()
        end)
      p.Program.funcs;
    { p with Program.funcs = List.map (rewrite copies) p.Program.funcs }
  end
