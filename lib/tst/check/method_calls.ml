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
let any_subject env ctx text =
  let generic (s : S.t) = S.takes_any_subject s && accessible_sig ctx s in
  let declared pkg name =
    Verbs.methods (Env.verbs env) name |> List.filter (fun (s : S.t) -> s.home = S.Package pkg && generic s)
  in
  (declared ctx.package text
  @ List.concat_map (fun (b : Env.bare) -> declared b.Env.from b.Env.member) (Hashtbl.find_all ctx.file.Env.bare text))
  |> List.rev

(* A method on a veiled subject (generics.md §3.8): a requirement of the
   kind of its type, then a method declared for a subject of any type. A
   method the type that fills the parameter declares is never reached. *)
let veiled_method env ctx span (p : Ty.param) text ~resolve =
  let required = Requirements.through env p ~wanted:(fun s -> s.S.kind = S.Method && s.S.name = text) in
  let generic = any_subject env ctx text in
  if required = [] && generic = [] then begin
    Veiled.unrequired env span ~form:"method" ~name:(quote text) p;
    invalid span
  end
  else resolve [ required; generic ] text

(* functions.md §6.1: the subject type's home package first, then the
   current package, then a method declared for every type; a qualified call
   names its package instead. *)
let method_call env ~flow ctx span (callee : N.Expr.t) actuals ~is_mut handle =
  let subject = List.hd actuals in
  (* A method declared for every type belongs to no single type, so only
     step 3 and a qualified call reach it. *)
  let named_in ?(any = false) home name =
    Verbs.methods (Env.verbs env) name
    |> List.filter (fun (s : S.t) -> s.home = home && accessible_sig ctx s && (any || not (S.takes_any_subject s)))
    |> List.rev
  in
  let check_marker (s : S.t) =
    if s.is_mut && not is_mut then
      error env span
        (Messages.mut_marker ~is_mut:true s.name)
    else if (not s.is_mut) && is_mut then
      error env span
        (Messages.mut_marker ~is_mut:false s.name)
  in
  let resolve_in ~at stages name =
    (* A pool's `start` is resolved without the parameters the checker
       supplies (pool_start). *)
    let stages = List.map (List.map pool_view) stages in
    let missing () =
      let home =
        match Verb_signatures.home subject.aty with
        | Some h -> Printf.sprintf " in %s, the home of %s," (quote (S.home_to_string h)) (quote (Ty.to_string subject.aty))
        | None -> ""
      in
      (* A method for every type that the file's spelling does not reach
         bare is written with its package's qualifier (functions.md §6.1). *)
      let elsewhere =
        Verbs.methods (Env.verbs env) name
        |> List.filter_map (fun (s : S.t) ->
               match s.home with
               | S.Package p when S.takes_any_subject s && accessible_sig ctx s && p <> ctx.package -> Some p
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
        (Printf.sprintf "no method named %s is declared%s or in this package%s" (quote name) home hint)
    in
    let site = Call_sites.site Call_sites.Method ~callee:(quote name) ~span ~handle actuals in
    match Call_sites.resolve env ctx ~missing site stages with
    | None -> invalid span
    | Some o ->
        check_marker o.sig_;
        if o.sig_.is_mut && is_mut then write_subject env ctx subject;
        let o = pool_method env span o in
        Call_sites.finish env ~flow ctx ~at site o (fun callee args handler -> T.Expr.Call { callee; args; handler })
  in
  match callee.N.Expr.node with
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident id; span = at } -> (
      let text = id.N.Name.text in
      if Uses.is_placeholder (Env.uses env) text then Uses.probe (Env.uses env) id.N.Name.span (Uses.Member_of { ty = subject.aty; package = ctx.package; path = ctx.file.path });
      (* A lambda-variable with a subject is called the way a method is. *)
      let value =
        match find_local ctx text with
        | Some b -> Some (mk (T.Expr.Var (T.Name_ref.Local b.local)) b.local.T.Local.ty at)
        | None -> None
      in
      match value with
      | Some ({ T.Expr.ty = Ty.Verb { Ty.this_ = Some _; is_mut = m; _ }; node = T.Expr.Var (T.Name_ref.Local l); _ } as fn) ->
          Uses.local (Env.uses env) ~span:id.N.Name.span l;
          if m <> is_mut then
            error env span
              (if m then "this function value is `mut`, so it is called with `!`"
               else "this function value is not `mut`, so it is called with `:`")
          else if m then write_subject env ctx subject;
          call_value env ~flow ~as_method:true ctx span fn actuals handle
      (* Default: only a local function value with a subject is called as a method here; any other
         value, a new node or type included, is looked up as a method by name. *)
      | _ -> (
          match Requirements.veiled_param subject.aty with
          | Some p -> veiled_method env ctx span p text ~resolve:(resolve_in ~at:id.N.Name.span)
          | None ->
          let home_stage =
            match Verb_signatures.home subject.aty with Some h -> named_in h text | None -> []
          in
          let current =
            if Verb_signatures.home subject.aty = Some (S.Package ctx.package) then []
            else named_in (S.Package ctx.package) text
          in
          resolve_in ~at:id.N.Name.span [ home_stage; current; any_subject env ctx text ] text))
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Qualified { package = q; args = written; ident }; _ } -> (
      match Package_instances.qualified_package env ctx.file q written with
      | Error (where, message) ->
          error env where message;
          skip_handler env ctx handle;
          invalid span
      | Ok pkg ->
          Uses.add (Env.uses env) q.N.Name.span (Uses.Package pkg);
          if Uses.is_placeholder (Env.uses env) ident.N.Name.text then
            Uses.probe (Env.uses env) ident.N.Name.span
              (Uses.Package_method { ty = subject.aty; of_ = pkg; package = ctx.package });
          resolve_in ~at:ident.N.Name.span [ named_in ~any:true (S.Package pkg) ident.N.Name.text ] ident.N.Name.text)
  | N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Intrinsic { package = ns; ident }; _ } -> (
      if Uses.is_placeholder (Env.uses env) ident.N.Name.text then
        Uses.probe (Env.uses env) ident.N.Name.span (Uses.Member_of { ty = subject.aty; package = ctx.package; path = ctx.file.path });
      let spelling = "@" ^ ns.N.Name.text ^ "$" ^ ident.N.Name.text in
      match Intrinsics.find_functions ns.N.Name.text ident.N.Name.text with
      | cands when List.exists Intrinsics.is_worker cands ->
          (* The worker intrinsics are `mut` methods of a subject of any
             type, named with their namespace (control-flow.md §4.1). *)
          if not is_mut then
            error env span (Messages.mut_marker ~is_mut:true spelling);
          if any_failed actuals then (skip_handler env ctx handle; invalid span)
          else worker_call env ~flow ctx span spelling cands actuals handle
      | _ -> resolve_in ~at:ident.N.Name.span [ named_in (S.Namespace ns.N.Name.text) ident.N.Name.text ] ident.N.Name.text)
  | _ ->
      error env callee.N.Expr.span "a method is called by its name";
      skip_handler env ctx handle;
      invalid span
