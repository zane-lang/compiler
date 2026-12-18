(* Pass 5: lambdas (functions.md §7). *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Termination
open Walk
open Matches

(* A lambda does not capture (functions.md §7.4): its body sees its own
   parameters and the package-scope identifiers of its file, and no local of
   the verb it is written in. *)
let lambda env ctx span ~this_type ~params ~ret_type ~is_mut ~body =
  let sc = type_scope ctx in
  (* A lambda captures nothing, so only its file's package members and
     imported names, and the generic parameters of the verb it is written
     in, are visible where its parameters are declared (lexical.md §4.5). *)
  let inner_scope = Scope.push ~kind:Scope.List (Scope.lambda ctx.scope) in
  let this_ =
    Option.map
      (fun te ->
        let t = Type_decls.resolve env sc te in
        let local = fresh_local env "this" t te.N.Type_expr.span in
        Scope.bind inner_scope "this" local.T.Local.span { local; role = This };
        (t, local))
      this_type
  in
  (* An exported lambda's capability parameters are filled by the start-up
     code, not passed (packages.md §8.2): they bind the instances of its
     body, and its type leaves them out. *)
  let capability (p : N.Param.t) =
    if not ctx.exported then None
    else
      match p.N.Param.type_.N.Param_type.node with
      | N.Param_type.Concrete te -> (
          match Entry_points.resolve env (Type_decls.resolve env sc te) with
          | Entry_points.Not_capability -> None
          | r -> Some (p, r))
      | N.Param_type.Concept _ | N.Param_type.InferredType _ -> None
  in
  let caps = List.filter_map capability params in
  if ctx.exported then
    ignore
      (Entry_points.classify env ~what:"this exported lambda"
         (List.filter_map
            (fun (p : N.Param.t) ->
              match p.N.Param.type_.N.Param_type.node with
              | N.Param_type.Concrete te ->
                  Some (p.N.Param.name.N.Name.text, Type_decls.resolve env sc te, p.N.Param.span)
              | N.Param_type.Concept _ | N.Param_type.InferredType _ -> None)
            params));
  let params = List.filter (fun (p : N.Param.t) -> not (List.exists (fun ((c : N.Param.t), _) -> c == p) caps)) params in
  let ps =
    List.map
      (fun (p : N.Param.t) ->
        let t =
          match Type_decls.param_type env sc p.N.Param.type_ with
          (* A concept-typed parameter is fixed where a named verb is
             instantiated, and a lambda is one value of one exact type
             (functions.md §7.2): a lambda over a `Type` or a number would
             be a generic function value, which the spec does not define
             (generics.md §9). *)
          | Ty.Concept _ as c ->
              error env p.N.Param.span
                (Cite.spec "generics.md" [ "9" ] @@ Printf.sprintf
                   "%s is a concept type, and only a named verb's parameter may have one: a lambda is \
                    one value with one exact type, and a generic function value is not specified"
                   (quote (Ty.to_string c)));
              Ty.Error
          (* Default: a lambda is a function value, which is storage, so a concept type
             inside a storage type in a parameter's type is storage too (syntax.md §2.8);
             any other parameter type, a new one included, is checked as storage. *)
          | t -> Type_decls.storage env p.N.Param.span (Type_decls.Parameter p.N.Param.name.N.Name.text) t
        in
        let local = fresh_local env p.N.Param.name.N.Name.text t p.N.Param.span in
        Scope.declare env inner_scope ~what:"parameter" p.N.Param.name { local; role = Parameter };
        Uses.local (Env.uses env) ~declaration:true ~parameter:true ~span:p.N.Param.name.N.Name.span local;
        (t, local))
      params
  in
  let ret, abort = Type_decls.ret_type_of env sc ret_type in
  (* A lambda captures nothing, but the instances an entry point's
     capability parameters name outlive every scope, as a package constant
     does, so a lambda written in that body names them too, and reads them
     only. Only an exported lambda's own body binds instances of its own,
     and only an entry point's body holds capabilities. *)
  let ctx, prelude =
    if ctx.exported then Entry_bodies.enter env ctx ~package:ctx.package (List.map (fun ((p : N.Param.t), r) -> (p, r)) caps)
    else ({ ctx with writes_instances = false; holds = None }, [])
  in
  let body = Entry_bodies.with_prelude prelude body in
  let inner =
    {
      ctx with
      scope = Scope.push inner_scope;
      ret_target = To_verb { ret; abort };
      resolve_target = No_resolve;
      is_mut;
      building = None;
    }
  in
  let typed = block_in env inner body in
  if not (ends ~resolve:false typed.T.Block.stats) then
    error env body.N.Block.span "not every path through this lambda returns; a block body returns explicitly";
  let v = { Ty.this_ = Option.map fst this_; params = List.map fst ps; ret; abort; is_mut } in
  (match this_ with
  | Some (((Ty.Reference _ | Ty.Roaming _) as t), _) ->
      error env span
        (Printf.sprintf
           "the subject is written %s, and it is always a borrow, so neither `^` nor `&` is \
            written on `this`"
           (quote (Ty.to_string t)))
  (* Default: only a subject written with a mode is reported; a subject of any other type, a new one
     included, or no subject, is accepted. *)
  | _ -> ());
  Type_decls.check_function_types env span (Ty.Verb v);
  mk
    (T.Expr.Lambda { params = List.map snd (Option.to_list this_) @ List.map snd ps; body = typed })
    (Ty.Verb v) span
