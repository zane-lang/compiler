(* Pass 5: calls to functions, to intrinsic operations, to the worker
   intrinsics (control-flow.md §4.1), and to function values. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Overloads
open Supplied
open Walk
open Arguments
open Handlers
open Places
open Name_values
open Subscripts

(* Calling a function value. A function value is one value with one type, so
   there is one candidate; the call's arguments are still coercion sites. *)
let call_value env ~flow ?(as_method = false) ctx span (fn : T.Expr.t) actuals handle =
  match Ty.strip_mode fn.T.Expr.ty with
  | Ty.Veiled p ->
      Veiled.call env span p;
      skip_handler env ctx handle;
      invalid span
  | Ty.Error ->
      skip_handler env ctx handle;
      invalid span
  | Ty.Verb v -> (
      let params =
        (match v.Ty.this_ with Some t -> [ t ] | None -> []) @ v.Ty.params
      in
      (* A message names a lambda-variable by its own identifier; any other
         function value has no identifier to give. *)
      let name, what =
        match fn.T.Expr.node with
        | T.Expr.Var (T.Name_ref.Local { T.Local.name; _ })
        | T.Expr.Var (T.Name_ref.Global { name; _ }) ->
            (name, quote name)
        (* Default: only a variable has a name to show; any other callee, a new node included, is
           named generically. *)
        | _ -> ("this function value", "this function value")
      in
      let s =
        {
          S.owner = S.Intrinsic (Intrinsic.stand_in "<value>");
          name;
          home = S.Package ctx.package;
          (* Written as a method, the call passes its subject first, which is
             never converted (Call.is_subject). *)
          kind = (if as_method && Option.is_some v.Ty.this_ then S.Method else S.Function);
          generics = [];
          params = List.mapi (fun i t -> S.param (string_of_int i) t) params;
          ret = v.Ty.ret;
          abort = v.Ty.abort;
          is_mut = v.Ty.is_mut;
        }
      in
      match Call_sites.(resolve env ctx (site Value ~callee:what ~span ~handle actuals) [ [ s ] ]) with
        | None -> invalid span
        | Some o ->
            let handler = owe_handler env ~flow ctx ~what ~span ~abort:v.Ty.abort ~ok:v.Ty.ret handle in
            let args = List.filter_map Fun.id o.converted in
            mk (T.Expr.Call_value { callee = fn; args; handler }) v.Ty.ret span)
  (* Default: any other callee type, a new one included, is not a function value, and is reported.
     *)
  | other ->
      error env fn.T.Expr.span (Printf.sprintf "%s is not a function value, so it cannot be called" (quote (Ty.to_string other)));
      skip_handler env ctx handle;
      invalid span

(* A call to the intrinsic operation [name], resolved among its [cands]. *)
let intrinsic_call env ~flow ctx ?at span name cands actuals handle =
  Call_sites.(call env ~flow ctx ?at (site Function ~callee:(quote name) ~span ~handle actuals) [ cands ])
    (fun callee args handler -> T.Expr.Call { callee; args; handler })

let function_call env ~flow ctx span (callee : N.Expr.t) actuals handle =
  (* A function the kind of a veiled argument's type requires (generics.md §3.8,
     §3.11): `plusOne(x)` on `x T Bumped` reaches `Int plusOne(x Bumped);`.
     A requirement is offered when the call's name reaches a function of its
     package and name, so `mass(x)` after `import lib$weight as mass` and
     `l$weight(x)` after `import lib as l` reach `weight` as `weight(x)` does.
     Each parameter's requirements are offered once, ahead of the declared
     functions, as a method's are. *)
  let required (fns : decl list) =
    let reached (s : S.t) =
      match s.S.home with
      | S.Package pkg -> List.exists (fun (d : decl) -> d.package = pkg && decl_name d = s.S.name) fns
      | S.Namespace _ -> false
    in
    List.fold_left
      (fun kept (a : actual) ->
        match Requirements.veiled_param a.aty with
        | Some p when not (List.exists (fun (q : Ty.param) -> q.Ty.id = p.Ty.id) kept) -> kept @ [ p ]
        | Some _ | None -> kept)
      [] actuals
    |> List.concat_map (fun p -> Requirements.through env p ~wanted:(fun s -> s.S.kind = S.Function && reached s))
  in
  let call_decls ~at ~name cands =
    let required = required cands in
    let cands = List.filter_map (fun (d : decl) -> Verbs.signature (Env.verbs env) d.id) cands in
    Call_sites.(call env ~flow ctx ~at (site Function ~callee:(quote name) ~span ~handle actuals) [ required; cands ])
      (fun callee args handler -> T.Expr.Call { callee; args; handler })
  in
  let value_call (fn : T.Expr.t) = call_value env ~flow ctx span fn actuals handle in
  match callee.N.Expr.node with
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident id; span = at } -> (
      let text = id.N.Name.text in
      probe_name env ctx id;
      match find_local ctx text with
      | Some b ->
          Uses.local (Env.uses env) ~span:id.N.Name.span b.local;
          value_call (mk (T.Expr.Var (T.Name_ref.Local b.local)) b.local.T.Local.ty at)
      | None -> (
          match lookup_values env ctx.file text with
          | d :: _ when not (is_function d) ->
              Uses.add (Env.uses env) id.N.Name.span (Uses.Decl d.id);
              value_call (constant_ref env ctx d at)
          | [] ->
              let hint = missing_import_hint env ctx.file text ~members:(package_values env) in
              error env at (Printf.sprintf "no function named %s is in scope%s" (quote text) hint);
              skip_handler env ctx handle;
              invalid span
          | fns -> call_decls ~at:id.N.Name.span ~name:text fns))
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Qualified { package = q; args = written; ident }; span = at } -> (
      match Package_instances.qualified env ctx.file q written ident.N.Name.text ~members:(package_values env) with
      | Error (where, message) ->
          error env where message;
          skip_handler env ctx handle;
          invalid span
      | Ok (pkg, found, reachable) -> (
          Uses.add (Env.uses env) q.N.Name.span (Uses.Package pkg);
          let name = pkg ^ "$" ^ ident.N.Name.text in
          match reachable with
          | d :: _ when not (is_function d) ->
              Uses.add (Env.uses env) ident.N.Name.span (Uses.Decl d.id);
              value_call (constant_ref env ctx d at)
          | [] ->
              error env at
                (if found <> [] then Messages.private_to ~package:pkg ident.N.Name.text
                 else Printf.sprintf "the package %s has no function %s" (quote pkg) (quote ident.N.Name.text));
              skip_handler env ctx handle;
              invalid span
          | fns -> call_decls ~at:ident.N.Name.span ~name fns))
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Intrinsic { package = ns; ident }; span = at } -> (
      let ns = ns.N.Name.text and text = ident.N.Name.text in
      match Intrinsics.find_functions ns text with
      | [] ->
          error env at (Printf.sprintf "no intrinsic operation named %s" (quote ("@" ^ ns ^ "$" ^ text)));
          skip_handler env ctx handle;
          invalid span
      | cands when List.exists Intrinsics.is_worker cands ->
          (* A worker intrinsic is a method of its subject (control-flow.md
             §4.1), so no function of that name exists. *)
          error env at
            (Cite.spec "control-flow.md" [ "4.1" ] @@ Printf.sprintf
               "%s is a `mut` method of its subject, called as `subject!%s(...)`"
               (quote ("@" ^ ns ^ "$" ^ text)) ("@" ^ ns ^ "$" ^ text));
          skip_handler env ctx handle;
          invalid span
      | cands -> intrinsic_call env ~flow ctx ~at span ("@" ^ ns ^ "$" ^ text) cands actuals handle)
  | _ -> value_call (expr env ctx callee)

(* `@controlflow$work` and `@controlflow$register` (control-flow.md §4.1),
   called as methods. The call writes its subject as every `!` call does:
   never converted, and checked writable. The step's result type
   `R` is read off the step, and the checker supplies the last parameter,
   `test`: a lambda converting an `R` to `@primitives$Bool` by the implicit
   constructor that applies, as a condition reaches `branch`. A call cannot
   write that conversion itself, since the conversion applies to a function
   value's result rather than to a value. *)
let worker_call env ~flow ctx span name cands actuals handle =
  let written (s : S.t) = { s with S.params = List.filteri (fun i _ -> i < List.length s.S.params - 1) s.S.params } in
  let site = Call_sites.site Call_sites.Function ~callee:(quote name) ~span ~handle actuals in
  match Call_sites.resolve env ctx site [ List.map written cands ] with
  | None -> invalid span
  | Some o ->
      write_subject env ctx (List.hd actuals);
      let full = List.find (fun (s : S.t) -> s.S.owner = o.sig_.S.owner) cands in
      let step = List.nth o.sig_.S.params (List.length o.sig_.S.params - 1) in
      let result =
        (* Default: a step parameter whose type is not a verb failed to check, so the result is the
           error type. *)
        match Ty.subst o.subst step.S.ty with Ty.Verb v -> v.Ty.ret | _ -> Ty.Error
      in
      let test = worker_test env span result in
      let o = { o with sig_ = full; converted = o.converted @ [ Some (T.Arg.Value test) ] } in
      Call_sites.finish env ~flow ctx site o (fun callee args handler -> T.Expr.Call { callee; args; handler })
