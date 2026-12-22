(* Pass 5: the body of an entry point (effects.md §6.1). Each capability
   parameter of a capability type names that type's one instance, and each
   wrapper parameter is a local the body declares first, made by the
   wrapper's constructor from the instances, as the start-up code makes it.
   [Program] enters `main`'s body this way, and [Lambdas] an exported
   lambda's. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Instances

let package_of = Env.package

(* A name for what the wrapper parameter [name] is made with or as: no
   program can write it, since `%` is in no identifier. *)
let hidden name part = name ^ "%" ^ part

(* The call of a wrapper's capability constructor with [instances], one for
   each of its parameters. It is built as typed, not resolved: the type's
   other constructors, and those another package declares, take no part in
   selecting it (effects.md §6.1). *)
let made (constructor : S.t) (instances : T.Expr.t list) span =
  let ctor = verb_ref constructor [] in
  let node =
    match constructor.S.kind with
    | S.Constructor { fields = true; _ } ->
        let field slot ((p : S.param), value) = { T.Field_value.name = p.S.name; slot; value; span } in
        T.Expr.Construct_fields { ctor; fields = List.mapi field (List.combine constructor.S.params instances); handler = None }
    (* Default: a capability constructor that takes no fields is positional. *)
    | _ -> T.Expr.Construct { ctor; args = List.map (fun e -> T.Arg.Value e) instances; handler = None }
  in
  mk node constructor.S.ret span

(* `name W = object;`, which declares the wrapper parameter [p] as the
   object bound to the hidden name [object_]. *)
let wrapper_decl (p : N.Param.t) object_ =
  match p.N.Param.type_.N.Param_type.node with
  | N.Param_type.Concrete type_ ->
      let span = p.N.Param.span in
      let name = { N.Name.text = object_; span = p.N.Param.name.N.Name.span } in
      let value = { N.Expr.node = N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident name; span }; span } in
      Some { N.Stat.node = N.Stat.Decl { N.Decl.node = N.Decl.Var { name = p.N.Param.name; type_; value }; span }; span }
  | N.Param_type.Concept _ | N.Param_type.InferredType _ -> None

(* The context a body of an entry point declared in [package] is typed in,
   and the statements it starts with, for its capability parameters
   [caps]: each with its written parameter and resolution. *)
let enter env ctx ~package (caps : (N.Param.t * Entry_points.resolution) list) =
  let instances, prelude, held =
    List.fold_right
      (fun ((p : N.Param.t), r) (instances, prelude, held) ->
        let name = p.N.Param.name.N.Name.text in
        match r with
        | Entry_points.Capability t ->
            let value = Entry_points.instance env t p.N.Param.span in
            let span = p.N.Param.name.N.Name.span in
            let local = fresh_local env name value.T.Expr.ty span in
            Uses.local (Env.uses env) ~declaration:true ~parameter:true ~span local;
            ((name, { value; parameter = Some local }) :: instances, prelude, t :: held)
        | Entry_points.Wrapper { capabilities; constructor } ->
            let span = p.N.Param.span in
            let bind part value = (hidden name part, { value; parameter = None }) in
            let taken = List.map (fun t -> Entry_points.instance env t span) capabilities in
            let bound = bind "object" (made constructor taken span) :: List.mapi (fun i e -> bind (string_of_int i) e) taken in
            (bound @ instances, Option.to_list (wrapper_decl p (hidden name "object")) @ prelude, Entry_points.resolves_to r @ held)
        | Entry_points.Ambiguous _ | Entry_points.Not_capability -> (instances, prelude, held))
      caps ([], [], [])
  in
  let holds = if (package_of env package).is_root then Some held else None in
  ({ ctx with instances; writes_instances = true; holds; exported = false }, prelude)

(* [body] with [prelude] before its statements. *)
let with_prelude prelude (body : N.Block.t) = { body with N.Block.stats = prelude @ body.N.Block.stats }
