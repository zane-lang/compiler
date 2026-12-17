(* Exits (control-flow.md §2.3, §4.2): an
   analysis over the finished TST (docs/design/semantics.md sem-D1).

   A verb exits when `@controlflow$exitFromCall` is in its own frame: its
   body, or a block written there. A call to such a verb ends the run of the
   block the call is written in, so the call must be written in a block: a
   body cannot end without the `return` it ends in. A lambda is called through
   a function value, and a function value's type does not record whether the
   function exits, so a lambda's own frame may hold no
   `@controlflow$exitFromCall` at all. A field constructor's default runs
   only in a call that omits its entry, so a default that exits, or that
   calls a verb that exits, makes only such a call exit. *)

module Cite = Diagnostic.Cite

module T = Nodes
module S = Signature

open Traverse

(* Each call to `@controlflow$exitFromCall` in a block's own frame. *)
let rec exits (b : T.Block.t) =
  List.concat_map (fun s -> List.concat_map expr_exits (stat_exprs s)) b.T.Block.stats

and expr_exits (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee = { owner = S.Intrinsic { Intrinsic.exits = true; _ }; _ }; _ } -> [ e ]
  (* Default: only a call to an exiting intrinsic exits by itself; any other node, a new one
     included, exits where its parts do. *)
  | _ ->
      List.concat_map
        (function Same x -> expr_exits x | Arm b | Handler b | Block b -> exits b | Lambda _ -> [])
        (parts e)

(* Whether `@controlflow$exitFromCall` is in a block's own frame. *)
let block b = exits b <> []

(* The reference of a call that names a declared verb, and its
   declaration. *)
let declared (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee = r; _ }
  | T.Expr.Construct { ctor = r; _ }
  | T.Expr.Construct_fields { ctor = r; _ }
  | T.Expr.Op { impl = r; _ }
  | T.Expr.Flip { impl = r; _ }
  | T.Expr.Coerce { ctor = r; _ }
  | T.Expr.Coerce_elements { ctor = r; _ }
  | T.Expr.Subscript { impl = r; _ } -> (
      match r.T.Verb_ref.owner with S.Declared id -> Some (id, r) | _ -> None)
  (* Default: only calls name a declared verb; any other node, a new one included, calls none. *)
  | _ -> None

(* The verb a call names, when the call names a declared verb. *)
let callee e = Option.map (fun (id, (r : T.Verb_ref.t)) -> (id, r.T.Verb_ref.name)) (declared e)


(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics ]

(* What the analysis finds: the verbs that can exit, by declaration, and
   the entry slots whose default exits, by constructor and slot. *)
type t = { verbs : (int, unit) Hashtbl.t; defaults : (int * int, unit) Hashtbl.t }

(* The slots of the constructor [id] whose default exits and that a call
   writing the entries [fields] omits. *)
let omitted_exits defaults id (fields : T.Field_value.t list) =
  Hashtbl.fold
    (fun (d, slot) () acc ->
      if d = id && not (List.exists (fun (f : T.Field_value.t) -> f.T.Field_value.slot = slot) fields) then
        slot :: acc
      else acc)
    defaults []

(* Whether [e] itself is a call that can exit: a call to an exiting verb,
   or a constructor call that omits an entry whose default exits. *)
let call_exits t (e : T.Expr.t) =
  (match callee e with Some (id, _) -> Hashtbl.mem t.verbs id | None -> false)
  ||
  match e.T.Expr.node with
  | T.Expr.Construct_fields { ctor = { owner = S.Declared id; _ }; fields; _ } ->
      omitted_exits t.defaults id fields <> []
  (* Default: only a constructor call omits a default; any other node, a new one included, omits
     none. *)
  | _ -> false

(* Reports each call to an exiting verb written in no block, and gives the
   exiting verbs and the exiting defaults ([t]). *)
let run (env : reads Env.t) (p : T.Program.t) =
  let exiting = Hashtbl.create 8 in
  (* The entry slots whose default exits, by constructor: a default runs
     only in a call that omits its entry, so only such a call exits. *)
  let exiting_defaults = Hashtbl.create 8 in
  (* Every body: a call written in a subscript's place is written out where
     the subscript is used, and a lambda in a constant's value, an enum
     map's entry or a default has a frame of its own, which may not exit
     either. *)
  let bodies = Bodies.all p in
  List.iter
    (fun (b : Bodies.t) ->
      match (b.Bodies.form, Bodies.code b) with
      | Bodies.Default _, _ -> ()
      | _, Bodies.Block body -> if block body then Hashtbl.replace exiting b.Bodies.decl ()
      | _, (Bodies.Value _ | Bodies.Entries _) ->
          if List.exists (fun v -> expr_exits v <> []) (Bodies.values b) then
            Hashtbl.replace exiting b.Bodies.decl ())
    bodies;
  let report (e : T.Expr.t) message = Env.error env e.T.Expr.span message in
  (* [in_block]: whether the call is written in a block argument.
     [escape] receives each call in no block that can exit, with the error
     that names it. [lambdas]: whether to enter a lambda, whose frame is its
     own, so its calls are reported whatever [escape] does. *)
  let rec walk_block ~escape ~lambdas in_block (b : T.Block.t) =
    List.iter (fun s -> List.iter (walk ~escape ~lambdas in_block) (stat_exprs s)) b.T.Block.stats
  and walk ~escape ~lambdas in_block (e : T.Expr.t) =
    (match callee e with
    | Some (id, name) when Hashtbl.mem exiting id && not in_block ->
        escape e
          (Printf.sprintf
             "`%s` can exit, which ends the block its call is written in, and this call is in \
              no block"
             name)
    | _ -> ());
    (match e.T.Expr.node with
    | T.Expr.Construct_fields { ctor = { owner = S.Declared id; name; _ }; fields; _ }
      when (not in_block) && omitted_exits exiting_defaults id fields <> [] ->
        escape e
          (Printf.sprintf
             "`%s` can exit through the default of an entry this call omits, which ends the \
              block its call is written in, and this call is in no block"
             name)
    (* Default: only a call that omits an exiting default needs an enclosing block; any other node,
       a new one included, does not. *)
    | _ -> ());
    List.iter
      (function
        | Same x -> walk ~escape ~lambdas in_block x
        | Arm b | Handler b -> walk_block ~escape ~lambdas in_block b
        | Block b -> walk_block ~escape ~lambdas true b
        (* A lambda has a frame of its own, so its body is in no block. A
           call through a function value cannot record that the function
           exits, so the lambda's body may not exit (control-flow.md §4.2). *)
        | Lambda b ->
            if lambdas then begin
              List.iter
                (fun x ->
                  report x
                    (Cite.spec "control-flow.md" [ "4.2" ] "`@controlflow$exitFromCall` cannot be written in a lambda's body: a call \
                     through a function value cannot say that it exits"))
                (exits b);
              walk_block ~escape:report ~lambdas false b
            end)
      (parts e)
  in
  (* A default exits when its own frame does, or when it holds a call in no
     block that can exit: the call is written out in the constructor call
     that omits the entry, so it ends the block that call is in. One
     default can omit another's entry, so the slots are found to a fixed
     point. *)
  let defaults =
    List.filter_map
      (fun (b : Bodies.t) ->
        match b.Bodies.form with Bodies.Default { slot; value; _ } -> Some (b.Bodies.decl, slot, value) | _ -> None)
      bodies
  in
  let rec settle () =
    let grew = ref false in
    List.iter
      (fun (decl, slot, value) ->
        if not (Hashtbl.mem exiting_defaults (decl, slot)) then begin
          let found = ref (expr_exits value <> []) in
          walk ~escape:(fun _ _ -> found := true) ~lambdas:false false value;
          if !found then begin
            Hashtbl.replace exiting_defaults (decl, slot) ();
            grew := true
          end
        end)
      defaults;
    if !grew then settle ()
  in
  settle ();
  List.iter
    (fun (b : Bodies.t) ->
      let escape = match b.Bodies.form with Bodies.Default _ -> fun _ _ -> () | _ -> report in
      Bodies.walk ~block:(walk_block ~escape ~lambdas:true false) ~value:(walk ~escape ~lambdas:true false) b)
    bodies;
  (* The runtime calls the root's `main`, from no block (packages.md §6.2). *)
  (match p.T.Program.packages with
  | root :: _ ->
      List.iter
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Verb { signature = { S.kind = S.Function; name = "main"; _ }; _ }
            when Hashtbl.mem exiting d.T.Decl.id ->
              Env.error env d.T.Decl.span
                "`main` cannot exit: the runtime calls it from no block for the exit to end"
          | _ -> ())
        root.T.Package.decls
  | [] -> ());
  { verbs = exiting; defaults = exiting_defaults }
