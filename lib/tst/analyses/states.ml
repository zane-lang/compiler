(* The state of the place an expression denotes (memory.md §2.1, §2.8.1). The
   move, reference and scope analyses all read this state from here, so that
   no two of them can determine it differently.

   An owner of a reference type is settled or roaming. A bare symbol of a
   reference type and a package constant are settled; a symbol or parameter
   declared `^T` is roaming. The object a reference names is settled. A
   borrow -- a bare reference-type parameter, and `this` -- is neither: it
   is the caller's owner, lent for the call (§2.9). Fixed storage, such as a
   struct field or an `ArrayRef` element, takes its root's state. Dynamic
   storage is [Contingent]: a list's element and a variant's payload come and
   go while their container lives, so they are not settled, and they are
   never moved out of their container either (lifetimes.md §1.2). A verb's
   result and a case form are [Fresh]: nothing owns them yet.

   Every state is determined from the declared types along the path, so a
   place's state is the same at every point of the body. *)

module T = Nodes
module S = Signature

type state = Settled | Roaming | Borrowed | Contingent | Fresh

(* The binding table of the program, which marks the subjects, the
   parameters and the match binders, and each declared subscript's place,
   by declaration: its `this` and the place its body projects
   (functions.md §2.9). *)
type t = { bindings : Bindings.t; projections : (int, int * T.Expr.t) Hashtbl.t }

(* The place each declared subscript's body projects, read from the
   declaration, or from any instance of a generic subscript: the projected
   place does not depend on the type arguments. *)
let projections (p : T.Program.t) =
  let table = Hashtbl.create 8 in
  List.iter
    (fun (b : Bodies.t) ->
      match b.Bodies.form with
      | Bodies.Subscript { params = this :: _; place; _ } when not (Hashtbl.mem table b.Bodies.decl) ->
          Hashtbl.replace table b.Bodies.decl (this.T.Parameter.local.T.Local.id, place)
      | _ -> ())
    (Bodies.all p);
  table

(* A step into fixed storage keeps its base's state. A member of a fresh
   value is part of a temporary, which, like a list element, is neither an
   owner a store may move from nor a place a reference may name. *)
let fixed base = match base with Fresh -> Contingent | s -> s

(* A local's own state: a match binder is contingent, a subject is
   borrowed, and any other local's state follows from its type and whether
   its caller lends it. *)
let local_state s (l : T.Local.t) =
  match Bindings.kind s.bindings l with
  | Some Bindings.Pattern_binder -> Contingent
  | _ when Bindings.is_subject s.bindings l -> Borrowed
  | _ -> (
      match l.T.Local.ty with
      | Ty.Roaming _ -> Roaming
      | Ty.Reference _ -> Settled
      | Ty.Named _ | Ty.Intrinsic _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error ->
          if Bindings.is_lent s.bindings l then Borrowed else Settled)

(* [inside] maps a subscript body's `this` to the state of the place the
   subscript was called on, while that body's projection is followed. *)
let rec state ?(inside = []) s (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> (
      match List.assoc_opt l.T.Local.id inside with Some st -> st | None -> local_state s l)
  | T.Expr.Var (T.Name_ref.Global _ | T.Name_ref.Intrinsic _) | T.Expr.Foreign_global _ -> Settled
  | T.Expr.Var _ -> Fresh
  | T.Expr.Field { target; _ } ->
      if Ty.is_ref target.T.Expr.ty then Settled else fixed (state ~inside s target)
  | T.Expr.Subscript { target; impl; _ } -> (
      let base () = if Ty.is_ref target.T.Expr.ty then Settled else state ~inside s target in
      match impl.T.Verb_ref.owner with
      | S.Intrinsic _ ->
          let t = Ty.strip_mode target.T.Expr.ty in
          if Ty.is_prim Intrinsic.List_ref t then Contingent else fixed (base ())
      | S.Declared id -> (
          match Hashtbl.find_opt s.projections id with
          (* A projection that keeps reaching subscripts never finds a place
             that settles it, so after 16 nested projections the place is
             taken as [Contingent], the dynamic state. *)
          | Some (this, body) when List.length inside < 16 ->
              state ~inside:((this, base ()) :: inside) s body
          | _ -> Contingent))
  | T.Expr.Case_read _ -> Contingent
  (* Default: any other node, a new one included, is a computed value: settled when it is a
     reference, fresh otherwise. *)
  | _ -> if Ty.is_ref e.T.Expr.ty then Settled else Fresh

(* The step that makes a place [Contingent]: a field of a list's element or
   of a payload is contingent because of that element or payload, and a
   message names that step. *)
let rec contingent_step (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } when not (Ty.is_ref target.T.Expr.ty) -> contingent_step target
  (* Default: only a field of a non-reference steps further; any other node, a new one included, is
     the step the message names. *)
  | _ -> e

(* A place's state, and the node that a message uses to describe the
   place. *)
let described s (e : T.Expr.t) =
  match state s e with
  | Contingent -> (Contingent, (contingent_step e).T.Expr.node)
  | st -> (st, e.T.Expr.node)

(* The local a place is reached from, and the field steps from it to the
   place, outermost first: `car.engine.rotor` is `car` and
   [engine; rotor]. [None] when the path holds any other step. *)
let rec field_path (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> Some (l, [])
  | T.Expr.Field { target; field; _ } when not (Ty.is_ref target.T.Expr.ty) ->
      Option.map (fun (l, path) -> (l, path @ [ field ])) (field_path target)
  (* Default: only a local and the fields of a non-reference form a field path; any other node, a
     new one included, has none. *)
  | _ -> None

(* Every body's place states at once, for the analyses and for a pass after
   semantics that looks up a place's state: lowering looks up the state of
   an overwritten place holding a foreign handle (docs/design/ffi.md ffi-F12). *)
let of_program (p : T.Program.t) = { bindings = Bindings.of_program p; projections = projections p }
