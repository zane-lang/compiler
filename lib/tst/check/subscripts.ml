(* Pass 5: subscripts (functions.md §2.9). A subscript declares no result
   type, so its result type is the type of its body, which pass 5 types once
   for each set of arguments a call gives it. *)

module Cite = Diagnostic.Cite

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
let subscript_body ~walk env (d : decl) (s : S.t) subst =
  match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Subscript { value; _ }; _ } ->
      let ctx, params = verb_context ~walk env d s subst in
      let v = expr env ctx value in
      let rec is_place (e : T.Expr.t) =
        match e.T.Expr.node with
        | T.Expr.Var (T.Name_ref.Local _) -> true
        | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } -> is_place target
        | T.Expr.Invalid -> true
        (* Default: any other node, a new one included, is not a place. *)
        | _ -> false
      in
      if not (is_place v) then
        error env v.T.Expr.span
          (Cite.spec "syntax.md" [ "3.6" ] "a subscript's body is a place expression: a symbol, a field of one, or a \
           subscript of one");
      Some (params, v)
  | _ -> None

(* A subscript declares no result type: its result type is the type of the
   place its body projects (functions.md §2.9), typed per set of arguments
   like any generic body. *)
(* Every body's `T` prints as `T`, so the key also names each parameter an
   argument mentions by its id: the result of `this[i]` in one generic body is
   that body's `T`, never the `T` of another body typed first. *)
let rec param_ids (a : Ty.arg) =
  match a with
  | Ty.Type (Ty.Param p | Ty.Veiled p) | Ty.Number (Ty.Number_param p) -> [ p.Ty.id ]
  (* Default: any other type mentions the parameters its parts mention. *)
  | Ty.Type t -> List.concat_map param_ids (Ty.components t)
  | Ty.Number (Ty.Known _) -> []

let arg_key a = Ty.arg_to_string a ^ "#" ^ String.concat "." (List.map string_of_int (param_ids a))

let subscript_key id subst (s : S.t) =
  string_of_int id ^ ":" ^ String.concat "," (List.map (fun (_, a) -> arg_key a) (binding_args s subst))

(* Each of [s]'s type parameters standing for itself, veiled: the
   substitution a generic body is checked once with where it is declared. *)
let veiled_subst (s : S.t) =
  List.filter_map
    (fun (p : Ty.param) ->
      match p.Ty.kind with
      | Ty.Type_kind -> Some (p.Ty.id, Ty.Type (Ty.Veiled p))
      | Ty.Number_kind -> None)
    s.S.generics

(* Whether [d]'s body, of signature [s], is to be read where it is declared
   before its first instance is typed, and is not read yet
   ([Program.read_ahead]). A body applies a requirement only through a type
   parameter of a declared kind: `@kinds$Equal` itself, a kind that names
   it or has requirements of its own, or a kind with an associated alias that
   reaches one. A constructor call with arguments and an operator, in any
   generic body or in a field constructor's defaults, are resolved there
   ([Chosen]). *)
let unread env (d : decl) (s : S.t) =
  let over_types = List.filter (fun (p : Ty.param) -> p.Ty.kind = Ty.Type_kind) s.S.generics in
  let carries (p : Ty.param) = Requirements.carried p.Ty.of_kind <> [] in
  let chooses () =
    let calls = match d.kind with Verb v -> Verb_signatures.body_calls v @ Verb_signatures.default_calls v | _ -> [] in
    List.exists
      (fun (c : N.Verb_call.t) ->
        match c.N.Verb_call.node with
        | N.Verb_call.Constructor { args = { N.Constructor_args.node = N.Constructor_args.Positional []; _ }; _ } -> false
        | N.Verb_call.Constructor _ | N.Verb_call.Op _ | N.Verb_call.Flip _ -> true
        (* Default: any other call reaches its verb by name, or through a declared kind. *)
        | _ -> false)
      calls
  in
  over_types <> []
  && (not (Hashtbl.mem (Env.instances env).read_ahead d.id))
  && (List.exists carries over_types || chooses ())

(* Reads [d]'s body by [read], quietly and without requests, for the verbs its
   calls resolve to ([unread]). The subscript
   results that read types are dropped after it: typed without requests,
   they hold no instance, and the call site that types one for the program
   must type it again to record its body. *)
let preread env (d : decl) read =
  Hashtbl.replace (Env.instances env).read_ahead d.id ();
  let results = (Env.instances env).subscript_results in
  let saved = Hashtbl.copy results in
  Fun.protect
    ~finally:(fun () ->
      Hashtbl.reset results;
      Hashtbl.iter (Hashtbl.replace results) saved)
    (fun () -> Env.quietly (Env.without_requests env) read)

let subscript_result ~walk env ?args (d : decl) (s : S.t) subst at =
  let key = subscript_key d.id subst s in
  match Hashtbl.find_opt (Env.instances env).subscript_results key with
  | Some (Some t) -> t
  | Some None ->
      error env at "this subscript's type depends on itself";
      Ty.Error
  | None -> (
      Hashtbl.replace (Env.instances env).subscript_results key None;
      (* An instance is typed here, as its call site is, so the
         body is read ahead first, as for a verb's instance
         ([Program.read_ahead]). *)
      if subst <> [] && unread env d s then
        preread env d (fun quiet -> ignore (subscript_body ~walk quiet d s (veiled_subst s)));
      let provenance = if subst <> [] then instance_provenance env ?args s subst at else Env.provenance env in
      let checked = subscript_body ~walk (Env.within env provenance) d s subst in
      match checked with
      | Some (locals, v) ->
          Hashtbl.replace (Env.instances env).subscript_results key (Some v.T.Expr.ty);
          (* An instance at a veiled argument is the declaration check's, and
             no program holds it. Nor does an instance the declaration check
             of a generic body reaches, which runs without requests: its
             number parameters are still parameters, as `n` is in
             `arr[Int(1)]` with `arr Array[Int, n]`. *)
          if (Env.instances env).requests <> None
             && not (List.exists (fun (_, a) -> Ty.arg_contains_error a) subst)
          then
            Hashtbl.replace (Env.instances env).subscript_instances key
              (s, subst, locals, v, Provenance.in_place provenance);
          v.T.Expr.ty
      | None -> Ty.Error)

let subscript env ctx span target args =
  let target = expr env ctx target in
  let args = List.map (expr env ctx) args in
  let homes = List.filter_map Verb_signatures.home [ target.T.Expr.ty ] @ [ S.Package ctx.package ] in
  let cands =
    List.filter (fun (s : S.t) -> List.mem s.home homes && accessible_sig ctx s) (Verbs.subscripts (Env.verbs env))
  in
  let actuals =
    value_actual target :: List.map value_actual args
  in
  let missing () = error env span (Printf.sprintf "%s declares no subscript" (quote (Ty.to_string target.T.Expr.ty))) in
  (* No kind requires a subscript, so a generic body applies none to a
     veiled value (generics.md §3.8, §3.11). A veiled index is an argument
     like any other: it fills only a parameter of a type parameter. *)
  match Requirements.veiled_param target.T.Expr.ty with
  | Some p ->
      Veiled.subscript env span p;
      invalid span
  | None ->
  match Call_sites.(resolve env ctx ~missing (site Subscript ~callee:"" ~span ~handle:None actuals) [ cands ]) with
      | None -> invalid span
      | Some o ->
          let ty =
            match o.sig_.owner with
            | S.Intrinsic _ -> Ty.subst o.subst o.sig_.ret
            | S.Declared id -> subscript_result ~walk:ctx.walk env ~args:o.converted (Names.decl (Env.names env) id) o.sig_ o.subst span
          in
          let args = List.filter_map (function Some (T.Arg.Value e) -> Some e | _ -> None) (List.tl o.converted) in
          mk (T.Expr.Subscript { target; impl = verb_ref o.sig_ o.subst; args }) ty span
