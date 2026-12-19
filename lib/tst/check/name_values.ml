(* Pass 5: an identifier read as a value -- a local, a constant, an exported
   lambda or a function named without a call. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Verb_context

let constant_ref env ctx (d : decl) span =
  Exports.check_name env ~package:ctx.package ~holds:ctx.holds ~fills:(fun () -> Constants.capabilities env d) d span;
  let ty = Constants.constant_type ~walk:ctx.walk env d in
  mk (T.Expr.Var (T.Name_ref.Global { decl = d.id; name = decl_name d })) ty span

let call_only env span name =
  error env span
    (Cite.spec "functions.md" [ "7.1" ] @@ Printf.sprintf
       "%s is a function, and a function has no value form: call it, or hold a \
        function value in a lambda-variable"
       (quote name));
  invalid span

(* The placeholder a completion wrote, met as a bare identifier: the
   declarations in scope there. *)
let probe_name env ctx (id : N.Name.t) =
  if Uses.is_placeholder (Env.uses env) id.N.Name.text then
    Uses.probe (Env.uses env) id.N.Name.span
      (Uses.Name_in { locals = locals_in_scope ctx; package = ctx.package; path = ctx.file.path })

let name_value env ctx (n : N.Name_expr.t) =
  let span = n.N.Name_expr.span in
  match n.N.Name_expr.node with
  | N.Name_expr.Ident id -> (
      let text = id.N.Name.text in
      probe_name env ctx id;
      match (find_local ctx text, List.assoc_opt text ctx.instances) with
      | Some b, _ ->
          Uses.local (Env.uses env) ~span:id.N.Name.span b.local;
          mk (T.Expr.Var (T.Name_ref.Local b.local)) b.local.T.Local.ty span
      (* A capability parameter names its type's one instance (effects.md §6.1). *)
      | None, Some { value; parameter } ->
          Option.iter (fun l -> Uses.local (Env.uses env) ~span:id.N.Name.span l) parameter;
          { value with T.Expr.span }
      | None, None -> (
          match List.assoc_opt text ctx.params with
          | Some (Ty.Number value) ->
              (match (List.assoc_opt text ctx.generics, value) with
              | Some p, _ | None, Ty.Number_param p -> Uses.param (Env.uses env) id.N.Name.span p
              | None, Ty.Known _ -> ());
              mk (T.Expr.Var (T.Name_ref.Number_param { name = text; value })) (Ty.Concept Ty.Integer_lit) span
          | Some (Ty.Type t) ->
              (match (List.assoc_opt text ctx.generics, t) with
              (* Default: only a generic or a type parameter records a use; any other type, a new
                 one included, has none to record. *)
              | Some p, _ | None, Ty.Param p -> Uses.param (Env.uses env) id.N.Name.span p
              (* Default: any other type with no generic of that name, a new one included, records
                 no use. *)
              | None, _ -> ());
              mk (T.Expr.Type_arg t) (Ty.Concept Ty.Type_value) span
          | None -> (
              match lookup_values env ctx.file text with
              | d :: _ when not (is_function d) ->
                  Uses.add (Env.uses env) id.N.Name.span (Uses.Decl d.id);
                  constant_ref env ctx d span
              | _ :: _ -> call_only env span text
              | [] ->
                  error env span
                    (Printf.sprintf "no name %s is in scope%s" (quote text)
                       (missing_import_hint env ctx.file text ~members:(package_values env)));
                  invalid span)))
  | N.Name_expr.Qualified { package = q; ident } -> (
      match qualified env ctx.file q.N.Name.text ident.N.Name.text ~members:(package_values env) with
      | Error message ->
          error env q.N.Name.span message;
          invalid span
      | Ok (pkg, found, reachable) -> (
          Uses.add (Env.uses env) q.N.Name.span (Uses.Package pkg);
          match reachable with
          | d :: _ when not (is_function d) ->
              Uses.add (Env.uses env) ident.N.Name.span (Uses.Decl d.id);
              constant_ref env ctx d span
          | _ :: _ -> call_only env span (pkg ^ "$" ^ ident.N.Name.text)
          | [] ->
              error env span
                (if found <> [] then
                   Messages.private_to ~package:pkg ident.N.Name.text
                 else Messages.no_package_member ~package:pkg ident.N.Name.text);
              invalid span))
  | N.Name_expr.Intrinsic { package = ns; ident } -> (
      let ns = ns.N.Name.text and text = ident.N.Name.text in
      let spelling = "@" ^ ns ^ "$" ^ text in
      (* No intrinsic namespace holds a value: a capability's one instance
         reaches a program only as a capability parameter of an entry point
         (effects.md §6.1). *)
      if Intrinsics.find_functions ns text <> [] then
        error env span (Printf.sprintf "%s is an intrinsic operation, and has no value form" (quote spelling))
      else begin
        (* The retired `@program$` values were named after the capability
           types an entry point now receives in their place: `console` and
           `filesystem`, each its type's name in lower case, and `runtime`,
           whose type was split into the arguments, the clock and the
           threads. *)
        let named p = quote (Ty.to_string (Ty.prim_ty p)) in
        let retired =
          if ns = "program" then
            if text = "runtime" then
              Some
                (Printf.sprintf "%s, a %s or a %s" (named Intrinsic.Arguments) (named Intrinsic.Clock)
                   (named Intrinsic.Threads))
            else
              List.find_opt
                (fun p -> String.lowercase_ascii (snd (Intrinsic.prim_spelling p)) = text)
                [ Intrinsic.Console; Intrinsic.Filesystem ]
              |> Option.map named
          else None
        in
        (match retired with
        | Some capability ->
            error env span
              (Cite.spec "effects.md" [ "6.1" ] @@ Printf.sprintf
                 "no intrinsic namespace holds the program's capabilities: %s was retired, and an entry point, `main` or an exported lambda, receives a %s as a capability parameter instead"
                 (quote spelling) capability)
        | None -> error env span (Printf.sprintf "no intrinsic named %s" (quote spelling)))
      end;
      invalid span)
