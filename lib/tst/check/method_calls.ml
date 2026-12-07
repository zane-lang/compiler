(* Pass 5: method calls (functions.md §6.1), resolved in the subject type's
   home package first, then in the calling package, then among the methods
   declared for a subject of any type. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Overloads
open Supplied
open Arguments
open Handlers
open Places
open Function_calls

(* The methods named [text] whose subject is a type parameter
   (generics.md §3.7) that the file writes bare: the methods of its own
   package, and those an import spells [text] (functions.md §6.1, step 3). *)
let any_type (s : S.t) = match s.S.params with { S.ty = Ty.Param _; _ } :: _ -> true | _ -> false

let any_subject env ctx text =
  let generic (s : S.t) = any_type s && accessible_sig ctx s in
  let declared pkg name =
    Verbs.methods env.verbs name |> List.filter (fun (s : S.t) -> s.home = S.Package pkg && generic s)
  in
  (declared ctx.package text
  @ List.concat_map (fun (b : Env.bare) -> declared b.Env.from b.Env.member) (Hashtbl.find_all ctx.file.Env.bare text))
  |> List.rev

(* functions.md §6.1: the subject type's home package first, then the
   current package, then a method declared for every type; a qualified call
   names its package instead. *)
let method_call env ~flow ctx span (callee : N.Expr.t) actuals ~is_mut handle =
  let actuals = match actuals with a :: rest -> { a with subject = true } :: rest | [] -> [] in
  let subject = List.hd actuals in
  (* A method declared for every type belongs to no single type, so only
     step 3 and a qualified call reach it. *)
  let named_in ?(any = false) home name =
    Verbs.methods env.verbs name
    |> List.filter (fun (s : S.t) -> s.home = home && accessible_sig ctx s && (any || not (any_type s)))
    |> List.rev
  in
  let check_marker (s : S.t) =
    if s.is_mut && not is_mut then
      error env span
        (Printf.sprintf "%s is a `mut` method, so it is called with `!`" (quote s.name))
    else if (not s.is_mut) && is_mut then
      error env span
        (Printf.sprintf "%s is not a `mut` method, so it is called with `:`" (quote s.name))
  in
  let resolve_in ~at stages name =
    if any_failed actuals then (skip_handler env ctx handle; (invalid span, None))
    else
      (* A pool's `start` is resolved without the parameters the checker
         supplies (pool_start). *)
      let stages = List.map (List.map pool_view) stages in
      let all = List.concat stages in
      let rec try_stages = function
        | [] -> No_match
        | [] :: rest -> try_stages rest
        | cands :: rest -> (
            match resolve env cands (positional actuals) with
            | No_match -> try_stages rest
            | r -> r)
      in
      if all = [] then begin
        let home =
          match Verb_signatures.home subject.aty with
          | Some h -> Printf.sprintf " in %s, the home of %s," (quote (S.home_to_string h)) (quote (Ty.to_string subject.aty))
          | None -> ""
        in
        (* A method for every type that the file's spelling does not reach
           bare is written with its package's qualifier (functions.md §6.1). *)
        let elsewhere =
          Verbs.methods env.verbs name
          |> List.filter_map (fun (s : S.t) ->
                 match s.home with
                 | S.Package p when any_type s && accessible_sig ctx s && p <> ctx.package -> Some p
                 | _ -> None)
          |> List.sort_uniq String.compare
        in
        let hint =
          match elsewhere with
          | [] -> ""
          | p :: _ ->
              Printf.sprintf
                "; %s declares one for a subject of any type, which a call reaches through the \
                 qualifier this file gives %s, or bare once an import spells it bare"
                (quote p) (quote p)
        in
        error env span
          (Printf.sprintf "no method named %s is declared%s or in this package%s" (quote name) home hint);
        skip_handler env ctx handle;
        (invalid span, None)
      end
      else
        match
          report_resolution env ~veiled:(any_veiled actuals) ~slots_for:(positional actuals) ~span
            ~what:(Printf.sprintf "method %s" (quote name))
            ~args:(describe_args actuals) (try_stages stages) all
        with
        | None ->
            skip_handler env ctx handle;
            (invalid span, None)
        | Some o ->
            check_marker o.sig_;
            if o.sig_.is_mut && is_mut then write_subject env ctx subject;
            let o = pool_method env span o in
            finish_call env ~flow ctx ~at ~span ~what:(quote name) o handle (fun callee args handler ->
                T.Expr.Call { callee; args; handler })
  in
  match callee.N.Expr.node with
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident id; span = at } -> (
      let text = id.N.Name.text in
      if Uses.is_placeholder env.per_check.uses text then Uses.probe env.per_check.uses id.N.Name.span (Uses.Member_of { ty = subject.aty; package = ctx.package; path = ctx.file.path });
      (* A lambda-variable with a subject is called the way a method is. *)
      let value =
        match find_local ctx text with
        | Some b -> Some (mk (T.Expr.Var (T.Name_ref.Local b.local)) b.local.T.Local.ty at)
        | None -> None
      in
      match value with
      | Some ({ T.Expr.ty = Ty.Verb { Ty.this_ = Some _; is_mut = m; _ }; node = T.Expr.Var (T.Name_ref.Local l); _ } as fn) ->
          Uses.local env.per_check.uses ~span:id.N.Name.span l;
          if m <> is_mut then
            error env span
              (if m then "this function value is `mut`, so it is called with `!`"
               else "this function value is not `mut`, so it is called with `:`")
          else if m then write_subject env ctx subject;
          call_value env ~flow ctx span fn actuals handle
      | _ ->
          let home_stage =
            match Verb_signatures.home subject.aty with Some h -> named_in h text | None -> []
          in
          let current =
            if Verb_signatures.home subject.aty = Some (S.Package ctx.package) then []
            else named_in (S.Package ctx.package) text
          in
          resolve_in ~at:id.N.Name.span [ home_stage; current; any_subject env ctx text ] text)
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Qualified { package = q; ident }; _ } -> (
      match qualified_package env ctx.file q.N.Name.text with
      | Error message ->
          error env q.N.Name.span message;
          skip_handler env ctx handle;
          (invalid span, None)
      | Ok pkg ->
          Uses.add env.per_check.uses q.N.Name.span (Uses.Package pkg);
          resolve_in ~at:ident.N.Name.span [ named_in ~any:true (S.Package pkg) ident.N.Name.text ] ident.N.Name.text)
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Intrinsic { package = ns; ident }; _ } -> (
      if Uses.is_placeholder env.per_check.uses ident.N.Name.text then
        Uses.probe env.per_check.uses ident.N.Name.span (Uses.Member_of { ty = subject.aty; package = ctx.package; path = ctx.file.path });
      let spelling = "@" ^ ns.N.Name.text ^ "$" ^ ident.N.Name.text in
      match Intrinsics.find_functions ns.N.Name.text ident.N.Name.text with
      | cands when Intrinsics.is_worker spelling ->
          (* The worker intrinsics are `mut` methods of a subject of any
             type, named with their namespace (control-flow.md §4.1). *)
          if not is_mut then
            error env span (Printf.sprintf "%s is a `mut` method, so it is called with `!`" (quote spelling));
          if any_failed actuals then (skip_handler env ctx handle; (invalid span, None))
          else worker_call env ~flow ctx span spelling cands actuals handle
      | _ -> resolve_in ~at:ident.N.Name.span [ named_in (S.Namespace ns.N.Name.text) ident.N.Name.text ] ident.N.Name.text)
  | _ ->
      error env callee.N.Expr.span "a method is called by its name";
      skip_handler env ctx handle;
      (invalid span, None)
