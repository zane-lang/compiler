(* Pass 5: subscripts (functions.md §2.9). A subscript declares no result
   type, so its result type is the type of its body, which pass 5 types once
   for each set of arguments a call gives it. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Instances
open Overloads
open Walk
open Arguments
open Verb_context
open Members

(* A subscript's body typed at one set of arguments, with its parameters as
   locals. *)
let subscript_body env (d : decl) (s : S.t) subst =
  match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Subscript { value; _ }; _ } ->
      let ctx, locals = verb_context env d s subst in
      let v = expr env ctx value in
      let rec is_place (e : T.Expr.t) =
        match e.T.Expr.node with
        | T.Expr.Var (T.Name_ref.Local _) -> true
        | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } -> is_place target
        | T.Expr.Invalid -> true
        | _ -> false
      in
      if not (is_place v) then
        error env v.T.Expr.span
          "a subscript's body is a place expression: a symbol, a field of one, or a \
           subscript of one (syntax.md §3.6)";
      Some (locals, v)
  | _ -> None

(* A subscript declares no result type: its result type is the type of the
   place its body projects (functions.md §2.9), typed per set of arguments
   like any generic body. *)
let subscript_key id subst (s : S.t) =
  string_of_int id ^ ":"
  ^ String.concat "," (List.map (fun (_, a) -> Ty.arg_to_string a) (binding_args s subst))

let subscript_result env ?args (d : decl) (s : S.t) subst at =
  let key = subscript_key d.id subst s in
  match Hashtbl.find_opt env.instances.subscript_results key with
  | Some (Some t) -> t
  | Some None ->
      error env at "this subscript's type depends on itself";
      Ty.Error
  | None -> (
      Hashtbl.replace env.instances.subscript_results key None;
      let body () = subscript_body env d s subst in
      let checked = if subst <> [] then in_instance env ?args s subst at body else body () in
      match checked with
      | Some (locals, v) ->
          Hashtbl.replace env.instances.subscript_results key (Some v.T.Expr.ty);
          (* An instance at a veiled argument is the declaration check's, and
             no program holds it. Nor does an instance the declaration check
             of a generic body reaches, which runs without requests: its
             number parameters are still parameters, as `n` is in
             `arr[Int(1)]` with `arr Array<Int, n>`. *)
          if env.instances.requests <> None
             && not (List.exists (fun (_, a) -> Ty.arg_contains_error a) subst)
          then
            Hashtbl.replace env.instances.subscript_instances key (s, subst, locals, v);
          v.T.Expr.ty
      | None -> Ty.Error)

let subscript env ctx span target args =
  let target = expr env ctx target in
  let args = List.map (expr env ctx) args in
  let homes = List.filter_map Verb_signatures.home [ target.T.Expr.ty ] @ [ S.Package ctx.package ] in
  let cands =
    List.filter (fun (s : S.t) -> List.mem s.home homes && accessible_sig ctx s) (Verbs.subscripts env.verbs)
  in
  let actuals =
    { arg = T.Arg.Value target; aty = target.T.Expr.ty; aspan = target.T.Expr.span; subject = true }
    :: List.map (fun (a : T.Expr.t) -> { arg = T.Arg.Value a; aty = a.T.Expr.ty; aspan = a.T.Expr.span; subject = false }) args
  in
  (* A subscript of a veiled value, or with a veiled argument, resolves in
     each instance (generics.md §3.8); here it resolves only to a candidate
     generic over the parameter. *)
  if any_failed actuals || (cands = [] && any_veiled actuals) then invalid span
  else
    if cands = [] then begin
      error env span (Printf.sprintf "%s declares no subscript" (quote (Ty.to_string target.T.Expr.ty)));
      invalid span
    end
    else
      match
        report_resolution env ~veiled:(any_veiled actuals) ~slots_for:(positional actuals) ~span
          ~what:"subscript" ~args:(describe_args actuals)
          (resolve env cands (positional actuals)) cands
      with
      | None -> invalid span
      | Some o ->
          let ty =
            match o.sig_.owner with
            | S.Intrinsic _ -> Ty.subst o.subst o.sig_.ret
            | S.Declared id -> subscript_result env ~args:o.converted (Names.decl env.names id) o.sig_ o.subst span
          in
          let args = List.filter_map (function Some (T.Arg.Value e) -> Some e | _ -> None) (List.tl o.converted) in
          mk (T.Expr.Subscript { target; impl = verb_ref o.sig_ o.subst; args }) ty span
