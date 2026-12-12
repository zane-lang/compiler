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

module Cite = Diagnostic.Cite

module T = Nodes
module S = Signature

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
let overwrite env states (target : T.Expr.t) =
  let refuse place =
    match unsettable_handle env target.T.Expr.ty with
    | Some name ->
        Env.error env target.T.Expr.span
          (Cite.spec "ffi.md" [ "4.3" ] @@ Printf.sprintf
             "%s and holds a %s, which has no setter: a settled foreign handle is replaced only in place, \
              through its setter"
             place (Env.quote name))
    | None -> ()
  in
  match States.state states target with
  | States.Settled -> refuse "this place is settled"
  | States.Borrowed -> refuse "this place is lent by the caller, whose owner may be settled,"
  | States.Roaming | States.Contingent | States.Fresh -> ()

(* ---------------------------------------------------------------------- *)
(* The two rules                                                          *)
(* ---------------------------------------------------------------------- *)

let mint env states (v : T.Expr.t) =
  let say = Env.error env v.T.Expr.span in
  let state, node = States.described states v in
  match state with
  | States.Settled -> ()
  | States.Roaming ->
      say
        "a new reference must come from a settled place, and this is a roaming owner, which \
         may still move; settle it first by moving it into an owner declared without `^`"
  | States.Borrowed
    when match States.field_path v with
         | Some (l, _) -> Bindings.is_subject states.States.bindings l
         | None -> false ->
      say
        "`this` is a borrow, never a source of a reference; a verb that hands out a reference \
         into an object takes the object as an `&T` parameter"
  | States.Borrowed ->
      say
        "a new reference must come from a settled place, and this is a borrow, which is the \
         caller's only for the call; take the parameter as `&T` to keep a reference to it"
  | States.Contingent -> (
      match node with
      | T.Expr.Case_read _ | T.Expr.Var _ ->
          say
            "a new reference must come from a settled place, and a variant case's payload is \
             roaming: the variant may change case while it lives"
      | T.Expr.Subscript _ ->
          say
            "a new reference must come from a settled place, and a `ListRef`'s element is \
             roaming: elements come and go while the list lives; an `ArrayRef`'s elements may \
             be referenced"
      (* Default: only a case payload and an element have a message of their own; any
         other part of a temporary, a new node included, gets the general message, and
         the check reports an error for it like for the two above. *)
      | _ ->
          say "a new reference must come from a settled place, and this is part of a temporary value")
  | States.Fresh -> say "a new reference names a place, and this is a temporary value"

(* A value [v] stored where a value of type [into] goes. *)
let store env states (into : Ty.t) (v : T.Expr.t) =
  if Ty.is_ref into then
    match v.T.Expr.ty with
    | Ty.Reference _ | Ty.Error | Ty.Param _ -> ()
    | Ty.Named _ | Ty.Intrinsic _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Veiled _ -> mint env states v

(* lifetimes.md §1.1: no step of a store's destination goes through a
   reference, unless that reference is the root and a parameter. The object a
   reference names is changed by a `mut` call on the reference (effects.md
   §4.3), and the error message points to that. *)
let rec through env states (e : T.Expr.t) =
  match Traverse.projected e with
  | Some target ->
      let param_root =
        match target.T.Expr.node with
        | T.Expr.Var (T.Name_ref.Local l) ->
            Bindings.is_lent states.States.bindings l || Bindings.is_subject states.States.bindings l
        (* Default: only a lent or subject parameter may be a root that a store goes through; any
           other node, a new one included, is not. *)
        | _ -> false
      in
      if Ty.is_ref target.T.Expr.ty && not param_root then
        Env.error env target.T.Expr.span
          "a store may not go through a reference, since what it names belongs to a tree this \
           path's root does not hold; change it with a `mut` method called through the reference"
      else through env states target
  | None -> ()

(* ---------------------------------------------------------------------- *)
(* The hooks on the shared walk                                           *)
(* ---------------------------------------------------------------------- *)

(* The type a `return` or a `resolve` stores its value as: the body's
   result type, or the type of the match or handled expression whose value
   it gives. *)
let ret_type = function Flow.Result ty -> Some ty | Flow.Arm { match_; _ } -> Some match_.T.Expr.ty

let resolve_type r =
  match Flow.resolve_target r with
  | Flow.Handler { expr; _ } -> Some expr.T.Expr.ty
  | Flow.No_handler | Flow.Block_arg _ -> None

(* Each store, at the type of its destination. A method takes its subject as
   a borrow, and never mints a reference for it (memory.md §2.9); a type or a
   number that picks the instance passes nothing. *)
let hooks env states =
  let store _ dest (v : T.Expr.t) () =
    let into =
      match dest with
      | Flow.Entry t | Flow.Local { T.Local.ty = t; _ } | Flow.Abort t | Flow.Declared t | Flow.Default t -> Some t
      | Flow.Payload { variant; case } -> member_type env variant.T.Expr.ty case
      | Flow.Field { init; name } -> member_type env init.T.Expr.ty name
      | Flow.Pass { pass = { Call.role = Call.Value; ty; _ }; _ } -> Some ty
      | Flow.Pass _ -> None
      | Flow.Place target ->
          through env states target;
          overwrite env states target;
          Some target.T.Expr.ty
      | Flow.Return r -> ret_type r
      | Flow.Resolve r -> resolve_type r
      | Flow.Nowhere | Flow.Interpolation | Flow.Projected -> None
    in
    Option.iter (fun t -> store env states t v) into
  in
  { Flow.nothing with store }

(* How the hooks treat each constructor's events (Flow.coverage): every
   check runs at a store. *)
let coverage =
  {
    Flow.exprs =
      Flow.acts
        [
          "Array_lit"; "Map_lit"; "Case"; "Init"; "Construct"; "Construct_fields"; "Call"; "Call_value"; "Op";
          "Flip"; "Coerce"; "Coerce_elements"; "Subscript";
        ]
      @ Flow.irrelevant "a read stores nothing" [ "Var"; "Field" ]
      @ Flow.irrelevant (Cite.spec "types.md" [ "2.8" ] "a string literal copies the values it interpolates") [ "Text_lit" ]
      @ Flow.irrelevant
          "the `return`s in the arms and the `resolve`s in a handler are stores of their own statements, and a \
           lambda's body is walked as any block"
          [ "Match"; "Case_read"; "Lambda" ]
      @ Flow.irrelevant Flow.passes_through [ "Map_read"; "Spawn"; "Comptime" ];
    stats =
      Flow.acts [ "Let"; "Assign"; "Abort"; "Return"; "Resolve" ]
      @ Flow.irrelevant Flow.reads_nothing [ "Expr"; "Spawn" ];
  }

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Note
  | `Types ]

let run (env : reads Env.t) states (p : T.Program.t) =
  let h = hooks env states in
  List.iter
    (fun (b : Bodies.t) ->
      match b.Bodies.form with
      | Bodies.Verb { signature; params; body } ->
          Bodies.within env b (fun () ->
              Flow.verb h (Flow.body ~ret:signature.S.ret ~abort:(Option.value ~default:Ty.Error signature.S.abort)) params body)
      (* A subscript's body is a place, which it hands back without storing
         it anywhere (functions.md §2.9). *)
      | Bodies.Subscript { signature; params; place } ->
          Bodies.within env b (fun () ->
              Flow.place h (Flow.body ~ret:signature.S.ret ~abort:(Option.value ~default:Ty.Error signature.S.abort)) params place)
      | Bodies.Constant { ty; value; _ } -> Flow.value h (Flow.body ~ret:ty ~abort:Ty.Error) (Flow.Declared ty) value
      | Bodies.Enum_map { ty; entries; _ } ->
          List.iter (fun (_, v) -> Flow.value h (Flow.body ~ret:ty ~abort:Ty.Error) (Flow.Declared ty) v) entries
      (* A default is stored in its slot by each call that leaves its entry
         out, so it is checked once here as that store. *)
      | Bodies.Default { ty; value; _ } -> Flow.value h (Flow.body ~ret:ty ~abort:Ty.Error) (Flow.Default ty) value)
    (Bodies.all p)
