(* Where a reference may come from, and where one may be stored: the local
   half of the store rules, an analysis over the finished TST
   (docs/design/semantics.md D1).

   This file checks two rules, each decided by looking at one store alone,
   and the rule about overwriting a foreign handle in place (ffi.md §4.3),
   all checked the same way:

   - A new reference is minted only from a settled place (memory.md §2.8): a
     settled symbol or package constant, or a path from one -- or from an
     `&T` parameter, or through any reference -- that passes only through
     struct fields and `ArrayRef` elements. A roaming owner may still move, a
     list's element and a variant's payload come and go, a borrow belongs to
     the caller for the call, and a temporary is no place at all. A value that
     is already a reference is copied, and may come from anywhere. A declared
     subscript is followed to the projection its body ends at (functions.md
     §2.9).
   - A store never goes through a reference (lifetimes.md §1.1). The storage
     beyond a reference belongs to a tree that the path's root does not name.
     A reference parameter, or `this`, may be the root: the call site settles
     a store through it.

   - An assignment to a settled place, or to a borrowed place, which may be
     the caller's settled owner, writes the replacement where the old value
     is, so the assignment is an error when the overwritten value holds a
     foreign handle without a setter, directly or through owning fields.

   Every borrow falls out of the first rule and the move rule together
   (moves.ml): a borrow is no place to mint from and no owner to move, so it
   is never stored or returned. The scope comparison of lifetimes.md §1.1,
   and where a parameter comes to rest (§1.11), need more than the store at
   hand, and are checked in scopes.ml. *)

module T = Nodes
module S = Signature

type walk = {
  states : States.t;
  (* Where a `return` and a `resolve` send their value. *)
  mutable ret : Ty.t;
  (* Where an `abort` sends its value: the enclosing verb's abort type. *)
  mutable abort : Ty.t;
  mutable resolve : Ty.t list;
}

(* The declared type of a struct field or a variant case, with the type's
   arguments substituted. *)
let member_type env (t : Ty.t) name =
  match Types.definition (Type_decls.types env) (Ty.strip_mode t) with
  | Some (Types.Struct ms | Types.Variant ms) -> List.assoc_opt name ms
  | _ -> None

(* A foreign handle without a setter that a value of [t] holds in place: the
   value itself, or a handle reached through the owning fields of the
   structs it holds, its arrays' elements, and the type a distinct type
   wraps. A list's element and a variant's payload are replaced whole, and a
   reference holds no owner.

   The walk is [Types.find_map]'s, over the members a value holds in place:
   a struct's fields, the type a distinct type wraps, an array's elements,
   and the type a `^` owner holds. *)
let unsettable_handle env (t : Ty.t) =
  let follow _ (m : Types.member) =
    match m.held with
    | Types.Field _ | Types.Wrapped | Types.Owned | Types.Element (Types.Array | Types.Array_ref) -> true
    (* A list's element and a variant's payload are replaced whole, a
       reference holds no owner, and a worker pool and a concept type are no
       storage the overwrite reaches. *)
    | Types.Case _ | Types.Element (Types.List | Types.List_ref) | Types.Referent | Types.Pool_element
    | Types.Pool_state | Types.Pool_events | Types.Argument | Types.Type_argument | Types.Entry | Types.Block_value ->
        false
  in
  Types.find_map (Type_decls.types env) ~follow
    (fun ~path:_ (t : Ty.t) ->
      match t with
      | Ty.Named (tid, _) -> (
          match Types.declared (Type_decls.types env) tid with
          | Some { definition = Some (Types.Handle { Handle.set = None; _ }); _ } -> Some tid.Ty.name
          | _ -> None)
      | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> None)
    t

(* ffi.md §4.3: overwriting a settled place writes the replacement where
   the old value is, so a foreign handle that the old value holds is replaced
   through its setter, and a handle without a setter is never overwritten
   there. A borrow is the caller's owner, which may be settled. *)
let overwrite env w (target : T.Expr.t) =
  let refuse place =
    match unsettable_handle env target.T.Expr.ty with
    | Some name ->
        Env.error env target.T.Expr.span
          (Printf.sprintf
             "%s and holds a %s, which has no setter: a settled foreign handle is replaced only in place, \
              through its setter (ffi.md §4.3)"
             place (Env.quote name))
    | None -> ()
  in
  match States.state w.states target with
  | States.Settled -> refuse "this place is settled"
  | States.Borrowed -> refuse "this place is lent by the caller, whose owner may be settled,"
  | States.Roaming | States.Contingent | States.Fresh -> ()

(* ---------------------------------------------------------------------- *)
(* The two rules                                                          *)
(* ---------------------------------------------------------------------- *)

let mint env w (v : T.Expr.t) =
  let say = Env.error env v.T.Expr.span in
  match States.described w.states v with
  | States.Settled, _ -> ()
  | States.Roaming, _ ->
      say
        "a new reference must come from a settled place, and this is a roaming owner, which \
         may still move; settle it first by moving it into an owner declared without `^`"
  | States.Borrowed, _
    when match States.field_path v with
         | Some (l, _) -> Hashtbl.mem w.states.States.subjects l.T.Local.id
         | None -> false ->
      say
        "`this` is a borrow, never a source of a reference; a verb that hands out a reference \
         into an object takes the object as an `&T` parameter"
  | States.Borrowed, _ ->
      say
        "a new reference must come from a settled place, and this is a borrow, which is the \
         caller's only for the call; take the parameter as `&T` to keep a reference to it"
  | States.Contingent, (T.Expr.Case_read _ | T.Expr.Var _) ->
      say
        "a new reference must come from a settled place, and a variant case's payload is \
         roaming: the variant may change case while it lives"
  | States.Contingent, T.Expr.Subscript _ ->
      say
        "a new reference must come from a settled place, and a `ListRef`'s element is roaming: \
         elements come and go while the list lives; an `ArrayRef`'s elements may be referenced"
  | States.Contingent, _ ->
      say "a new reference must come from a settled place, and this is part of a temporary value"
  | States.Fresh, _ -> say "a new reference names a place, and this is a temporary value"

(* A value [v] stored where a value of type [into] goes. *)
let store env w (into : Ty.t) (v : T.Expr.t) =
  if Ty.is_ref into then
    match v.T.Expr.ty with Ty.Reference _ | Ty.Error | Ty.Param _ -> () | _ -> mint env w v

(* lifetimes.md §1.1: no step of a store's destination goes through a
   reference, unless that reference is the root and a parameter. The object a
   reference names is changed by a `mut` call on the reference (effects.md
   §4.3), and the error message points to that. *)
let rec through env w (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } | T.Expr.Case_read { target; _ }
    ->
      let param_root =
        match target.T.Expr.node with
        | T.Expr.Var (T.Name_ref.Local l) ->
            Hashtbl.mem w.states.States.params l.T.Local.id
            || Hashtbl.mem w.states.States.subjects l.T.Local.id
        | _ -> false
      in
      if Ty.is_ref target.T.Expr.ty && not param_root then
        Env.error env target.T.Expr.span
          "a store may not go through a reference, since what it names belongs to a tree this \
           path's root does not hold; change it with a `mut` method called through the reference"
      else through env w target
  | _ -> ()

(* ---------------------------------------------------------------------- *)
(* Walking a body                                                         *)
(* ---------------------------------------------------------------------- *)

let rec expr env w (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Bool_lit _
  | T.Expr.Type_arg _ | T.Expr.Enum_member _ | T.Expr.Invalid | T.Expr.Var _ | T.Expr.Foreign_global _ ->
      ()
  | T.Expr.Text_lit pieces -> List.iter (expr env w) (Traverse.interpolations pieces)
  | T.Expr.Array_lit _ | T.Expr.Map_lit _ ->
      List.iter
        (fun (_, t, entry) ->
          expr env w entry;
          store env w t entry)
        (Entries.typed e)
  | T.Expr.Case { case; payload } ->
      expr env w payload;
      Option.iter (fun t -> store env w t payload) (member_type env e.T.Expr.ty case)
  | T.Expr.Field { target; _ } | T.Expr.Map_read { target; _ } -> expr env w target
  | T.Expr.Case_read { target; handler; _ } ->
      expr env w target;
      handler_block env w e.T.Expr.ty handler
  | T.Expr.Spawn inner | T.Expr.Comptime inner -> expr env w inner
  | T.Expr.Init fields ->
      fields_ env w (fun f -> member_type env e.T.Expr.ty f.T.Field_value.name) fields
  | T.Expr.Match m ->
      List.iter (expr env w) m.T.Match.scrutinees;
      List.iter
        (fun (a : T.Arm.t) ->
          List.iter
            (fun (p : T.Pattern.t) -> Option.iter (States.binder w.states) p.T.Pattern.binder)
            a.T.Arm.patterns;
          (* A `return` in an arm gives the arm's value (docs/design/semantics.md
             §9). *)
          let verb = w.ret in
          w.ret <- e.T.Expr.ty;
          block env w a.T.Arm.body;
          w.ret <- verb)
        m.T.Match.arms;
      opt_handler env w e.T.Expr.ty m.T.Match.handler
  (* Every call: a subscript's target, an operator's operands and a
     function value's subject are its arguments too (Call.of_expr). *)
  | T.Expr.Call { handler; _ }
  | T.Expr.Construct { handler; _ }
  | T.Expr.Construct_fields { handler; _ }
  | T.Expr.Op { handler; _ }
  | T.Expr.Flip { handler; _ } ->
      pass env w (Option.value ~default:[] (Call.of_expr e));
      opt_handler env w e.T.Expr.ty handler
  | T.Expr.Call_value { callee; args; handler } ->
      expr env w callee;
      (match Call.of_expr e with Some passes -> pass env w passes | None -> List.iter (arg env w) args);
      opt_handler env w e.T.Expr.ty handler
  | T.Expr.Subscript _ | T.Expr.Coerce _ | T.Expr.Coerce_elements _ -> pass env w (Option.value ~default:[] (Call.of_expr e))
  | T.Expr.Lambda l -> lambda env w e l

(* A call's arguments, in order, each value stored into the parameter it
   fills, at the call's instance. A method takes its subject as a borrow, and
   never mints a reference for it (memory.md §2.9); a type or a number that
   picks the instance passes nothing. *)
and pass env w passes =
  List.iter
    (fun (p : Call.pass) ->
      arg env w p.Call.arg;
      match (p.Call.role, p.Call.arg) with Call.Value, T.Arg.Value v -> store env w p.Call.ty v | _ -> ())
    passes

and arg env w = function T.Arg.Value e -> expr env w e | T.Arg.Block b -> block env w b

and fields_ env w slot_type fields =
  List.iter
    (fun (f : T.Field_value.t) ->
      let v = f.T.Field_value.value in
      expr env w v;
      Option.iter (fun t -> store env w t v) (slot_type f))
    fields

and opt_handler env w ty = Option.iter (handler_block env w ty)

and handler_block env w ty (h : T.Handler.t) =
  w.resolve <- ty :: w.resolve;
  block env w h.T.Handler.body;
  w.resolve <- (match w.resolve with _ :: r -> r | [] -> [])

and lambda env w (e : T.Expr.t) (l : T.Lambda.t) =
  let has_this, ret, abort =
    match e.T.Expr.ty with
    | Ty.Verb v -> (Option.is_some v.Ty.this_, v.Ty.ret, Option.value ~default:Ty.Error v.Ty.abort)
    | _ -> (false, Ty.Error, Ty.Error)
  in
  let saved = (w.ret, w.abort, w.resolve) in
  params w has_this l.T.Lambda.params;
  w.ret <- ret;
  w.abort <- abort;
  w.resolve <- [];
  block env w l.T.Lambda.body;
  let r, a, s = saved in
  w.ret <- r;
  w.abort <- a;
  w.resolve <- s

and block env w (b : T.Block.t) =
  (* A block argument's binder borrows, as a parameter does
     (control-flow.md §2.5). *)
  Option.iter (States.param w.states) b.T.Block.binder;
  List.iter (stat env w) b.T.Block.stats

and stat env w (s : T.Stat.t) =
  match s.T.Stat.node with
  | T.Stat.Expr e | T.Stat.Spawn e -> expr env w e
  (* An abort hands its value to the caller's handler as a return does
     (lifetimes.md §1.7). *)
  | T.Stat.Abort e ->
      expr env w e;
      store env w w.abort e
  | T.Stat.Let { local; value } ->
      expr env w value;
      store env w local.T.Local.ty value
  | T.Stat.Assign { target; value } ->
      expr env w value;
      expr env w target;
      through env w target;
      overwrite env w target;
      store env w target.T.Expr.ty value
  | T.Stat.Return e ->
      expr env w e;
      store env w w.ret e
  | T.Stat.Resolve e -> (
      expr env w e;
      match w.resolve with ty :: _ -> store env w ty e | [] -> ())

and params w has_this (ps : T.Local.t list) =
  List.iteri
    (fun i (p : T.Local.t) ->
      if i = 0 && has_this then States.subject w.states p else States.param w.states p)
    ps

(* ---------------------------------------------------------------------- *)
(* Declarations                                                           *)
(* ---------------------------------------------------------------------- *)

let fresh ?(abort = Ty.Error) projections ret =
  { states = States.create projections; ret; abort; resolve = [] }

let verb env projections (sg : S.t) ps run =
  let w = fresh ?abort:sg.S.abort projections sg.S.ret in
  States.parameters w.states ps;
  run w

let run env (p : T.Program.t) =
  let projections = States.projections p in
  List.iter
    (fun (b : Bodies.t) ->
      match b.Bodies.form with
      | Bodies.Verb { signature; params; body } ->
          Bodies.within env b (fun () -> verb env projections signature params (fun w -> block env w body))
      (* A subscript's body is a place, which it hands back without storing
         it anywhere (functions.md §2.9). *)
      | Bodies.Subscript { signature; params; place } ->
          Bodies.within env b (fun () -> verb env projections signature params (fun w -> expr env w place))
      | Bodies.Constant { ty; value; _ } ->
          let w = fresh projections ty in
          expr env w value;
          store env w ty value
      | Bodies.Enum_map { ty; entries; _ } ->
          let w = fresh projections ty in
          List.iter
            (fun (_, v) ->
              expr env w v;
              store env w ty v)
            entries
      (* A default is stored in its slot by each call that leaves its entry
         out, so it is checked once here as that store. *)
      | Bodies.Default { ty; value; _ } ->
          let w = fresh projections ty in
          expr env w value;
          store env w ty value)
    (Bodies.all p)
