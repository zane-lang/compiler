(* Exits (control-flow.md §2.3, §4.2): an
   analysis over the finished TST (docs/design/semantics.md D1).

   A verb exits when `@controlflow$exitFromCall` is in its own frame: its
   body, or a block written there. A call to such a verb ends the run of the
   block the call is written in, so the call must be written in a block: a
   body cannot end without the `return` it ends in. A lambda is called through
   a function value, and a function value's type does not record whether the
   function exits, so a lambda's own frame may hold no
   `@controlflow$exitFromCall` at all. A field constructor's default runs
   only in a call that omits its entry, so a default that exits makes only
   such a call exit. *)

module T = Nodes
module S = Signature

open Traverse

(* Each call to `@controlflow$exitFromCall` in a block's own frame. *)
let rec exits (b : T.Block.t) =
  List.concat_map (fun s -> List.concat_map expr_exits (stat_exprs s)) b.T.Block.stats

and expr_exits (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee = { owner = S.Intrinsic "@controlflow$exitFromCall"; _ }; _ } -> [ e ]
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
  | _ -> None

(* The verb a call names, when the call names a declared verb. *)
let callee e = Option.map (fun (id, (r : T.Verb_ref.t)) -> (id, r.T.Verb_ref.name)) (declared e)


(* Reports each call to an exiting verb written in no block, and gives the
   exiting verbs, by declaration. *)
let run env (p : T.Program.t) =
  let exiting = Hashtbl.create 8 in
  (* The entry slots whose default exits, by constructor: a default runs
     only in a call that omits its entry, so only such a call exits. *)
  let exiting_defaults = Hashtbl.create 8 in
  (* Every body: a call written in a subscript's place or in a default is
     written out where the subscript or the constructor is used, and a
     lambda in a constant's value, an enum map's entry or a default has a
     frame of its own, which may not exit either. *)
  let bodies = Bodies.all p in
  List.iter
    (fun (b : Bodies.t) ->
      let own =
        match Bodies.code b with
        | Bodies.Block body -> block body
        | Bodies.Value _ | Bodies.Entries _ -> List.exists (fun v -> expr_exits v <> []) (Bodies.values b)
      in
      match b.Bodies.form with
      | Bodies.Default { slot; _ } when own -> Hashtbl.replace exiting_defaults (b.Bodies.decl, slot) ()
      | _ -> if own then Hashtbl.replace exiting b.Bodies.decl ())
    bodies;
  (* The slots of [ctor] whose default exits and that a call writing the
     entries [fields] omits. *)
  let omitted_exits id (fields : T.Field_value.t list) =
    Hashtbl.fold
      (fun (d, slot) () acc ->
        if d = id && not (List.exists (fun (f : T.Field_value.t) -> f.T.Field_value.slot = slot) fields) then
          slot :: acc
        else acc)
      exiting_defaults []
  in
  (* [in_block]: whether the call is written in a block argument. *)
  let rec walk_block in_block (b : T.Block.t) =
    List.iter (fun s -> List.iter (walk in_block) (stat_exprs s)) b.T.Block.stats
  and walk in_block (e : T.Expr.t) =
    (match callee e with
    | Some (id, name) when Hashtbl.mem exiting id && not in_block ->
        Env.error env e.T.Expr.span
          (Printf.sprintf
             "`%s` can exit, which ends the block its call is written in, and this call is in \
              no block"
             name)
    | _ -> ());
    (match e.T.Expr.node with
    | T.Expr.Construct_fields { ctor = { owner = S.Declared id; name; _ }; fields; _ }
      when (not in_block) && omitted_exits id fields <> [] ->
        Env.error env e.T.Expr.span
          (Printf.sprintf
             "`%s` can exit through the default of an entry this call omits, which ends the \
              block its call is written in, and this call is in no block"
             name)
    | _ -> ());
    List.iter
      (function
        | Same x -> walk in_block x
        | Arm b | Handler b -> walk_block in_block b
        | Block b -> walk_block true b
        (* A lambda has a frame of its own, so its body is in no block. A
           call through a function value cannot record that the function
           exits, so the lambda's body may not exit (control-flow.md §4.2). *)
        | Lambda b ->
            List.iter
              (fun (x : T.Expr.t) ->
                Env.error env x.T.Expr.span
                  "`@controlflow$exitFromCall` cannot be written in a lambda's body: a call \
                   through a function value cannot say that it exits (control-flow.md §4.2)")
              (exits b);
            walk_block false b)
      (parts e)
  in
  List.iter (Bodies.walk ~block:(walk_block false) ~value:(walk false)) bodies;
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
  exiting
