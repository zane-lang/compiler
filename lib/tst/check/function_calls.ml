(* Pass 5: calls to functions, to intrinsic operations, to the worker
   intrinsics (control-flow.md §4.1), and to function values. *)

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
let call_value env ~flow ctx span (fn : T.Expr.t) actuals handle =
  match Ty.strip_mode fn.T.Expr.ty with
  | Ty.Veiled p ->
      Veiled.call env span p;
      skip_handler env ctx handle;
      (invalid span, None)
  | Ty.Error ->
      skip_handler env ctx handle;
      (invalid span, None)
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
        | _ -> ("this function value", "this function value")
      in
      let s =
        {
          S.owner = S.Intrinsic "<value>";
          name;
          home = S.Package ctx.package;
          kind = S.Function;
          generics = [];
          params = List.mapi (fun i t -> { S.name = string_of_int i; ty = t; binds = None; has_default = false }) params;
          ret = v.Ty.ret;
          abort = v.Ty.abort;
          is_mut = v.Ty.is_mut;
        }
      in
      if any_failed actuals then (skip_handler env ctx handle; (invalid span, None))
      else
        match
          report_resolution env ~veiled:(any_veiled actuals) ~slots_for:(positional actuals) ~span
            ~what
            ~args:(describe_args actuals) (resolve env [ s ] (positional actuals)) [ s ]
        with
        | None ->
            skip_handler env ctx handle;
            (invalid span, None)
        | Some o ->
            let handler = owe_handler env ~flow ctx ~what ~span ~abort:v.Ty.abort ~ok:v.Ty.ret handle in
            let args = List.filter_map Fun.id o.converted in
            (mk (T.Expr.Call_value { callee = fn; args; handler }) v.Ty.ret span, None))
  | other ->
      error env fn.T.Expr.span (Printf.sprintf "%s is not a function value, so it cannot be called" (quote (Ty.to_string other)));
      skip_handler env ctx handle;
      (invalid span, None)

(* A call to the intrinsic operation [name], resolved among its [cands]. *)
let intrinsic_call env ~flow ctx ?at span name cands actuals handle =
  if any_failed actuals then (
    skip_handler env ctx handle;
    (invalid span, None))
  else
    match
      report_resolution env ~veiled:(any_veiled actuals) ~slots_for:(positional actuals) ~span
        ~what:(quote name)
        ~args:(describe_args actuals) (resolve env cands (positional actuals)) cands
    with
    | None ->
        skip_handler env ctx handle;
        (invalid span, None)
    | Some o ->
        finish_call env ~flow ctx ?at ~span ~what:(quote name) o handle (fun callee args handler ->
            T.Expr.Call { callee; args; handler })

let function_call env ~flow ctx span (callee : N.Expr.t) actuals handle =
  let call_decls ~at ~name cands =
    let cands = List.filter_map (fun (d : decl) -> Verbs.signature env.verbs d.id) cands in
    if any_failed actuals then begin
      skip_handler env ctx handle;
      (invalid span, None)
    end
    else
      match
        report_resolution env ~veiled:(any_veiled actuals) ~slots_for:(positional actuals) ~span
          ~what:(quote name)
          ~args:(describe_args actuals) (resolve env cands (positional actuals)) cands
      with
      | None ->
          skip_handler env ctx handle;
          (invalid span, None)
      | Some o ->
          finish_call env ~flow ctx ~at ~span ~what:(quote name) o handle (fun callee args handler ->
              T.Expr.Call { callee; args; handler })
  in
  let value_call (fn : T.Expr.t) = call_value env ~flow ctx span fn actuals handle in
  match callee.N.Expr.node with
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident id; span = at } -> (
      let text = id.N.Name.text in
      probe_name env ctx id;
      match find_local ctx text with
      | Some b ->
          Uses.local env.uses ~span:id.N.Name.span b.local;
          value_call (mk (T.Expr.Var (T.Name_ref.Local b.local)) b.local.T.Local.ty at)
      | None -> (
          match lookup_values env ctx.file text with
          | d :: _ when not (is_function d) ->
              Uses.add env.uses id.N.Name.span (Uses.Decl d.id);
              value_call (constant_ref env ctx d at)
          | [] ->
              let hint = missing_import_hint env ctx.file text ~members:(package_values env) in
              error env at (Printf.sprintf "no function named %s is in scope%s" (quote text) hint);
              skip_handler env ctx handle;
              (invalid span, None)
          | fns -> call_decls ~at:id.N.Name.span ~name:text fns))
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Qualified { package = q; ident }; span = at } -> (
      match qualified env ctx.file q.N.Name.text ident.N.Name.text ~members:(package_values env) with
      | Error message ->
          error env q.N.Name.span message;
          skip_handler env ctx handle;
          (invalid span, None)
      | Ok (pkg, found, reachable) -> (
          Uses.add env.uses q.N.Name.span (Uses.Package pkg);
          let name = pkg ^ "$" ^ ident.N.Name.text in
          match reachable with
          | d :: _ when not (is_function d) ->
              Uses.add env.uses ident.N.Name.span (Uses.Decl d.id);
              value_call (constant_ref env ctx d at)
          | [] ->
              error env at
                (if found <> [] then Printf.sprintf "%s is private to the package %s" (quote ident.N.Name.text) (quote pkg)
                 else Printf.sprintf "the package %s has no function %s" (quote pkg) (quote ident.N.Name.text));
              skip_handler env ctx handle;
              (invalid span, None)
          | fns -> call_decls ~at:ident.N.Name.span ~name fns))
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Intrinsic { package = ns; ident }; span = at } -> (
      let ns = ns.N.Name.text and text = ident.N.Name.text in
      match Intrinsics.find_functions ns text with
      | [] ->
          error env at (Printf.sprintf "no intrinsic operation named %s" (quote ("@" ^ ns ^ "$" ^ text)));
          skip_handler env ctx handle;
          (invalid span, None)
      | _ when Intrinsics.is_worker ("@" ^ ns ^ "$" ^ text) ->
          (* A worker intrinsic is a method of its subject (control-flow.md
             §4.1), so no function of that name exists. *)
          error env at
            (Printf.sprintf
               "%s is a `mut` method of its subject, called as `subject!%s(...)` (control-flow.md §4.1)"
               (quote ("@" ^ ns ^ "$" ^ text)) ("@" ^ ns ^ "$" ^ text));
          skip_handler env ctx handle;
          (invalid span, None)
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
  let actuals = match actuals with a :: rest -> { a with subject = true } :: rest | [] -> [] in
  let written (s : S.t) = { s with S.params = List.filteri (fun i _ -> i < List.length s.S.params - 1) s.S.params } in
  let views = List.map written cands in
  match
    report_resolution env ~veiled:(any_veiled actuals) ~slots_for:(positional actuals) ~span
      ~what:(quote name)
      ~args:(describe_args actuals) (resolve env views (positional actuals)) views
  with
  | None ->
      skip_handler env ctx handle;
      (invalid span, None)
  | Some o ->
      write_subject env ctx (List.hd actuals);
      let full = List.find (fun (s : S.t) -> s.S.owner = o.sig_.S.owner) cands in
      let step = List.nth o.sig_.S.params (List.length o.sig_.S.params - 1) in
      let result =
        match Ty.subst o.subst step.S.ty with Ty.Verb v -> v.Ty.ret | _ -> Ty.Error
      in
      let test = worker_test env span result in
      let o = { o with sig_ = full; converted = o.converted @ [ Some (T.Arg.Value test) ] } in
      finish_call env ~flow ctx ~span ~what:(quote name) o handle (fun callee args handler ->
          T.Expr.Call { callee; args; handler })
