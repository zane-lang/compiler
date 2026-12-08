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

(* The facts an analysis records about the body of the function it is in:
   which locals are the subject, ordinary parameters, and match binders. *)
type t = {
  subjects : (int, unit) Hashtbl.t;
  params : (int, unit) Hashtbl.t;
  binders : (int, unit) Hashtbl.t;
  (* A declared subscript's place, by declaration: its `this` and the place
     its body projects (functions.md §2.9). *)
  projections : (int, int * T.Expr.t) Hashtbl.t;
}

let create projections =
  {
    subjects = Hashtbl.create 2;
    params = Hashtbl.create 8;
    binders = Hashtbl.create 8;
    projections;
  }

let subject s (l : T.Local.t) = Hashtbl.replace s.subjects l.T.Local.id ()
let param s (l : T.Local.t) = Hashtbl.replace s.params l.T.Local.id ()
let binder s (l : T.Local.t) = Hashtbl.replace s.binders l.T.Local.id ()

(* A body's parameters: its subject, and each other parameter. *)
let parameters s (ps : T.Parameter.t list) =
  List.iter
    (fun (p : T.Parameter.t) -> if p.T.Parameter.subject then subject s p.T.Parameter.local else param s p.T.Parameter.local)
    ps

(* The place each declared subscript's body projects, read from the
   declaration, or from any instance of a generic subscript: the projected
   place does not depend on the type arguments. *)
let projections (p : T.Program.t) =
  let table = Hashtbl.create 8 in
  List.iter
    (fun (pkg : T.Package.t) ->
      List.iter
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Subscript { params = this :: _; value = Some v; _ } ->
              Hashtbl.replace table d.T.Decl.id (this.T.Parameter.local.T.Local.id, v)
          | _ -> ())
        pkg.T.Package.decls)
    p.T.Program.packages;
  List.iter
    (fun (i : T.Instance.t) ->
      match (i.T.Instance.params, i.T.Instance.body.T.Block.stats) with
      | this :: _, [ { T.Stat.node = T.Stat.Return v; _ } ]
        when i.T.Instance.signature.S.kind = S.Subscript
             && not (Hashtbl.mem table i.T.Instance.decl) ->
          Hashtbl.replace table i.T.Instance.decl (this.T.Parameter.local.T.Local.id, v)
      | _ -> ())
    p.T.Program.instances;
  table

let is_intrinsic name = function
  | Ty.Intrinsic { namespace = "primitives"; name = n; _ } -> n = name
  | _ -> false

(* A step into fixed storage keeps its base's state. A member of a fresh
   value is part of a temporary, which, like a list element, is neither an
   owner a store may move from nor a place a reference may name. *)
let fixed base = match base with Fresh -> Contingent | s -> s

(* A local's own state: a binder is contingent, a subject is borrowed, and
   any other local's state follows from its type and whether it is a
   parameter. *)
let local_state s (l : T.Local.t) =
  if Hashtbl.mem s.binders l.T.Local.id then Contingent
  else if Hashtbl.mem s.subjects l.T.Local.id then Borrowed
  else
    match l.T.Local.ty with
    | Ty.Roaming _ -> Roaming
    | Ty.Reference _ -> Settled
    | _ -> if Hashtbl.mem s.params l.T.Local.id then Borrowed else Settled

(* [inside] maps a subscript body's `this` to the state of the place the
   subscript was called on, while that body's projection is followed. *)
let rec state ?(inside = []) s (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> (
      match List.assoc_opt l.T.Local.id inside with Some st -> st | None -> local_state s l)
  | T.Expr.Var (T.Name_ref.Global _ | T.Name_ref.Intrinsic _) -> Settled
  | T.Expr.Var _ -> Fresh
  | T.Expr.Field { target; _ } ->
      if Ty.is_ref target.T.Expr.ty then Settled else fixed (state ~inside s target)
  | T.Expr.Subscript { target; impl; _ } -> (
      let base () = if Ty.is_ref target.T.Expr.ty then Settled else state ~inside s target in
      match impl.T.Verb_ref.owner with
      | S.Intrinsic _ ->
          let t = Ty.strip_mode target.T.Expr.ty in
          if is_intrinsic "ListRef" t then Contingent else fixed (base ())
      | S.Declared id -> (
          match Hashtbl.find_opt s.projections id with
          (* A projection that keeps reaching subscripts never finds a place
             that settles it, so after 16 nested projections the place is
             taken as [Contingent], the dynamic state. *)
          | Some (this, body) when List.length inside < 16 ->
              state ~inside:((this, base ()) :: inside) s body
          | _ -> Contingent))
  | T.Expr.Case_read _ -> Contingent
  | _ -> if Ty.is_ref e.T.Expr.ty then Settled else Fresh

(* The step that makes a place [Contingent]: a field of a list's element or
   of a payload is contingent because of that element or payload, and a
   message names that step. *)
let rec contingent_step (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } when not (Ty.is_ref target.T.Expr.ty) -> contingent_step target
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
  | _ -> None

(* Every body's subjects, parameters and match binders at once, for a pass
   after semantics that looks up a place's state: lowering looks up the state of
   an overwritten place holding a foreign handle (docs/design/ffi.md F12).
   Each local's id is unique in the program, so the locals of two bodies
   never collide. *)
let of_program (p : T.Program.t) =
  let s = create (projections p) in
  let params has_this ps =
    List.iteri (fun i (l : T.Local.t) -> if i = 0 && has_this then subject s l else param s l) ps
  in
  let verb (_ : S.t) = parameters s in
  let rec block (b : T.Block.t) =
    Option.iter (param s) b.T.Block.binder;
    List.iter (fun st -> List.iter expr (Traverse.stat_exprs st)) b.T.Block.stats
  and expr (e : T.Expr.t) =
    (match e.T.Expr.node with
    | T.Expr.Match m ->
        List.iter
          (fun (a : T.Arm.t) ->
            List.iter (fun (p : T.Pattern.t) -> Option.iter (binder s) p.T.Pattern.binder) a.T.Arm.patterns)
          m.T.Match.arms
    | T.Expr.Lambda l ->
        params (match e.T.Expr.ty with Ty.Verb v -> Option.is_some v.Ty.this_ | _ -> false) l.T.Lambda.params
    | _ -> ());
    List.iter
      (function
        | Traverse.Same x -> expr x
        | Traverse.Arm b | Traverse.Handler b | Traverse.Block b | Traverse.Lambda b -> block b)
      (Traverse.parts e)
  in
  List.iter
    (fun (pkg : T.Package.t) ->
      List.iter
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Verb { signature; body = T.Decl.Checked { params; body } } ->
              verb signature params;
              block body
          | T.Decl.Subscript { signature; params; value = Some v } ->
              verb signature params;
              expr v
          | T.Decl.Constant { value; _ } -> expr value
          | T.Decl.Enum_map { entries; _ } -> List.iter (fun (_, v) -> expr v) entries
          | _ -> ())
        pkg.T.Package.decls)
    p.T.Program.packages;
  List.iter
    (fun (i : T.Instance.t) ->
      verb i.T.Instance.signature i.T.Instance.params;
      block i.T.Instance.body)
    p.T.Program.instances;
  s
