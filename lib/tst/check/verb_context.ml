(* Pass 5: the context a verb's body is checked in. [Program] builds one for
   each body it checks, and [Subscripts] for each subscript body. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Instances
open Places

(* The span of each parameter's identifier, by name, which is what a rename
   edits: [param_spans] gives each parameter's whole declaration. *)
let param_name_spans (d : decl) =
  let params ps = List.map (fun (p : N.Param.t) -> (p.N.Param.name.N.Name.text, p.N.Param.name.N.Name.span)) ps in
  match d.kind with
  | Verb v -> (
      match v.N.Verb_decl.node with
      | N.Verb_decl.Func { params = ps; _ }
      | N.Verb_decl.Op { params = ps; _ }
      | N.Verb_decl.Flip { params = ps; _ }
      | N.Verb_decl.Meth { params = ps; _ }
      | N.Verb_decl.Subscript { params = ps; _ } ->
          params ps
      | N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Positional ps; _ }; _ } ->
          params ps
      | N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields fs; _ }; _ } ->
          List.map
            (fun (f : N.Constructor_field.t) -> (f.N.Constructor_field.name.N.Name.text, f.N.Constructor_field.name.N.Name.span))
            fs)
  | _ -> []

(* Where each of a verb's parameters was written, by name: these are the
   spans the parameters' locals take, as for a lambda's parameters. *)
let param_spans (d : decl) =
  let params ps = List.map (fun (p : N.Param.t) -> (p.N.Param.name.N.Name.text, p.N.Param.span)) ps in
  let this_ (t : N.Type_expr.t) = ("this", t.N.Type_expr.span) in
  match d.kind with
  | Verb v -> (
      match v.N.Verb_decl.node with
      | N.Verb_decl.Func { params = ps; _ }
      | N.Verb_decl.Op { params = ps; _ }
      | N.Verb_decl.Flip { params = ps; _ } ->
          params ps
      | N.Verb_decl.Meth { this_type; params = ps; _ }
      | N.Verb_decl.Subscript { this_type; params = ps; _ } ->
          this_ this_type :: params ps
      | N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Positional ps; _ }; _ } ->
          params ps
      | N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields fs; _ }; _ } ->
          List.map
            (fun (f : N.Constructor_field.t) -> (f.N.Constructor_field.name.N.Name.text, f.N.Constructor_field.span))
            fs)
  | _ -> []

(* The context a verb's body is checked in, at one set of generic arguments:
   its parameters as locals, and the explicit `T Type` / `n @concepts$Int`
   parameters bound to the types and numbers they were given. *)
let verb_context env (d : decl) (s : S.t) subst =
  let pkg = package env d.package in
  let spans = param_spans d in
  let span_of name = Option.value ~default:d.span (List.assoc_opt name spans) in
  let name_spans = if env.per_check.uses.Uses.recording then param_name_spans d else [] in
  (* A field constructor's own fields are what its callers' labels name
     (Constructor_calls.field_constructor_call). *)
  (match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields _; _ }; _ }; _ } ->
      List.iter (fun (name, span) -> Uses.add env.per_check.uses ~declaration:true span (Uses.Label (d.id, name))) name_spans
  | _ -> ());
  let params = List.map (fun ((p : Ty.param), a) -> (p.name, a)) (binding_args s subst) in
  let scope = Hashtbl.create 8 in
  let parameters =
    List.concat
      (List.mapi
         (fun index (p : S.param) ->
           match p.binds with
           | Some _ -> []
           | None ->
               let local = fresh_local env p.name (Ty.subst subst p.ty) (span_of p.name) in
               let subject = Call.is_subject s index in
               Hashtbl.replace scope p.name { local; role = (if subject then This else Parameter) };
               Option.iter
                 (fun span -> Uses.local env.per_check.uses ~declaration:true ~parameter:true ~span local)
                 (List.assoc_opt p.name name_spans);
               [ { T.Parameter.param = p; index; local; subject } ])
         s.params)
  in
  let ctx =
    {
      file = d.file;
      package = d.package;
      is_root = pkg.is_root;
      params;
      generics = List.map (fun (p : Ty.param) -> (p.Ty.name, p)) s.S.generics;
      scopes = [ scope ];
      ret_target = To_verb { ret = Ty.subst subst s.ret; abort = Option.map (Ty.subst subst) s.abort };
      resolve_target = No_resolve;
      is_mut = s.is_mut;
      building = (match s.kind with S.Constructor _ -> Some (Ty.subst subst s.ret) | _ -> None);
    }
  in
  (ctx, parameters)
