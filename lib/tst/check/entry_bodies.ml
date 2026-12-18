(* Pass 5: the body of an entry point (effects.md §6.1). Each capability
   parameter of a capability type names that type's one instance, and each
   wrapper parameter is a local the body declares first, made by the
   wrapper's constructor from the instance, as the start-up code makes it.
   [Program] enters `main`'s body this way, and [Lambdas] an exported
   lambda's. *)

open Env
module N = Sst.Nodes
module T = Nodes

open Context

let package_of = Env.package

(* The name a wrapper's constructor is passed the instance under: no
   program can write it, since `%` is in no identifier. *)
let hidden name = name ^ "%instance"

(* `name W = W(hidden);`, the wrapper parameter [p] made from its
   capability's instance by the wrapper's [constructor], written as the
   constructor is declared: `W.member(hidden)` for a named one, and
   `W{ field = hidden; }` for one that takes fields. A wrapper's type takes
   no arguments, so it is written as a named type with none. *)
let wrapper_decl (p : N.Param.t) (constructor : Signature.t) =
  match (p.N.Param.type_.N.Param_type.node, constructor.Signature.kind, constructor.Signature.params) with
  | ( N.Param_type.Concrete ({ N.Type_expr.node = N.Type_expr.Path { name; generics = [] }; _ } as te),
      Signature.Constructor { member; fields; _ },
      [ field ] ) ->
      let span = p.N.Param.span in
      let arg_name = { N.Name.text = hidden p.N.Param.name.N.Name.text; span = p.N.Param.name.N.Name.span } in
      let arg = { N.Expr.node = N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident arg_name; span }; span } in
      let args =
        if fields then N.Constructor_args.Fields [ { N.Field_arg.name = { N.Name.text = field.Signature.name; span }; value = arg; span } ]
        else N.Constructor_args.Positional [ { N.Call_arg.node = N.Call_arg.Value arg; span } ]
      in
      let member = Option.map (fun text -> { N.Name.text; span }) member in
      let call =
        {
          N.Verb_call.node =
            N.Verb_call.Constructor
              {
                name = { N.Constructor_name.type_ = name; member; span = te.N.Type_expr.span };
                args = { N.Constructor_args.node = args; span };
                abort_handle = None;
              };
          span;
        }
      in
      let value = { N.Expr.node = N.Expr.VerbCall call; span } in
      Some { N.Stat.node = N.Stat.Decl { N.Decl.node = N.Decl.Var { name = p.N.Param.name; type_ = te; value }; span }; span }
  (* Default: a wrapper is a named type without arguments, made by a constructor with one
     parameter, so any other written form or verb is none. *)
  | _ -> None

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
        | Entry_points.Wrapper { capability; constructor; _ } ->
            let instance = (hidden name, { value = Entry_points.instance env capability p.N.Param.span; parameter = None }) in
            (instance :: instances, Option.to_list (wrapper_decl p constructor) @ prelude, capability :: held)
        | Entry_points.Ambiguous _ | Entry_points.Not_capability -> (instances, prelude, held))
      caps ([], [], [])
  in
  let holds = if (package_of env package).is_root then Some held else None in
  ({ ctx with instances; writes_instances = true; holds; exported = false }, prelude)

(* [body] with [prelude] before its statements. *)
let with_prelude prelude (body : N.Block.t) = { body with N.Block.stats = prelude @ body.N.Block.stats }
