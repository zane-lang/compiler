(* Pass 5: lambdas (functions.md §7). *)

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
  let inner_scope = Hashtbl.create 8 in
  let this_ =
    Option.map
      (fun te ->
        let t = Type_decls.resolve env sc te in
        let local = fresh_local env "this" t te.N.Type_expr.span in
        Hashtbl.replace inner_scope "this" { local; role = This };
        (t, local))
      this_type
  in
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
                (Printf.sprintf
                   "%s is a concept type, and only a named verb's parameter may have one: a lambda is \
                    one value with one exact type, and a generic function value is not specified \
                    (generics.md §9)"
                   (quote (Ty.to_string c)));
              Ty.Error
          (* A lambda is a function value, which is storage, so a concept
             type inside a storage type in a parameter's type is storage
             too (syntax.md §2.8). *)
          | t -> Type_decls.storage env p.N.Param.span (Type_decls.Parameter p.N.Param.name.N.Name.text) t
        in
        (* A lambda captures nothing, so only its file's package members and
           imported names, and the generic parameters of the verb it is
           written in, are visible where its parameters are declared
           (lexical.md §4.5). *)
        let name = p.N.Param.name in
        if Hashtbl.mem inner_scope name.N.Name.text then
          error env name.N.Name.span
            (Printf.sprintf "the parameter %s is declared twice" (quote name.N.Name.text))
        else if List.mem_assoc name.N.Name.text ctx.params then
          error env name.N.Name.span
            (Printf.sprintf "%s is a type or number parameter of this verb, and a lambda's parameter may not reuse it (lexical.md §4.5)"
               (quote name.N.Name.text))
        else Env.report_shadowing env ctx.file ~what:"a parameter" name;
        let local = fresh_local env p.N.Param.name.N.Name.text t p.N.Param.span in
        Hashtbl.replace inner_scope local.T.Local.name { local; role = Parameter };
        Uses.local env.per_check.uses ~declaration:true ~parameter:true ~span:p.N.Param.name.N.Name.span local;
        (t, local))
      params
  in
  let ret, abort = Type_decls.ret_type_of env sc ret_type in
  let inner =
    {
      ctx with
      scopes = [ inner_scope ];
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
  | _ -> ());
  Type_decls.check_function_types env span (Ty.Verb v);
  mk
    (T.Expr.Lambda { params = List.map snd (Option.to_list this_) @ List.map snd ps; body = typed })
    (Ty.Verb v) span
