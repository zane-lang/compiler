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

(* Where each generic parameter of [s] is introduced in [d]'s signature
   ([Introductions]), which a declaration in the body that reuses one
   names. An `@concepts$Int` parameter introduces a number parameter when
   its identifier is one of [s]'s generic parameters. *)
let generic_spans (d : decl) (s : S.t) =
  let names = List.map (fun (p : Ty.param) -> p.Ty.name) s.S.generics in
  match d.kind with
  | Verb v ->
      let scan = Introductions.of_verb ~numbers:names v in
      List.filter_map
        (fun name -> Option.map (fun (i : Introductions.introduction) -> (name, i.at)) (Introductions.first scan name))
        names
  | _ -> []

(* The context a verb's body is checked in, at one set of generic arguments:
   its parameters as locals, and the explicit `T Type` / `n @concepts$Int`
   parameters bound to the types and numbers they were given. *)
let verb_context ~walk env (d : decl) (s : S.t) subst =
  let spans = param_spans d in
  let span_of name = Option.value ~default:d.span (List.assoc_opt name spans) in
  let identifier_spans = param_name_spans d in
  let name_spans = if (Env.uses env).Uses.recording then identifier_spans else [] in
  (* A field constructor's own fields are what its callers' labels name
     (Constructor_calls.field_constructor_call). *)
  (match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields _; _ }; _ }; _ } ->
      List.iter (fun (name, span) -> Uses.add (Env.uses env) ~declaration:true span (Uses.Label (d.id, name))) name_spans
  | _ -> ());
  let params = List.map (fun ((p : Ty.param), a) -> (p.name, a)) (binding_args s subst) @ d.file.bound in
  let scope = Scope.push ~kind:Scope.List (Scope.create ~generics:(generic_spans d s) d.file) in
  let parameters =
    List.concat
      (List.mapi
         (fun index (p : S.param) ->
           match p.binds with
           | Some _ -> []
           | None ->
               let local = fresh_local env p.name (Ty.subst subst p.ty) (span_of p.name) in
               let subject = Call.is_subject s index in
               (* Pass 4 declared the parameters ([Verb_signatures.declare_params]),
                  so they are bound here without a second check. *)
               let at = Option.value ~default:local.T.Local.span (List.assoc_opt p.name identifier_spans) in
               Scope.bind scope p.name at { local; role = (if subject then This else Parameter) };
               Option.iter
                 (fun span -> Uses.local (Env.uses env) ~declaration:true ~parameter:true ~span local)
                 (List.assoc_opt p.name name_spans);
               [ { T.Parameter.param = p; index; local; subject } ])
         s.params)
  in
  let ctx =
    {
      file = d.file;
      package = d.package;
      instances = [];
      holds = None;
      writes_instances = false;
      exported = false;
      params;
      generics = List.map (fun (p : Ty.param) -> (p.Ty.name, p)) s.S.generics;
      (* The body's locals are declared in a block of their own, so a local
         that reuses a parameter is a reuse, not a duplicate parameter. *)
      scope = Scope.push scope;
      ret_target = To_verb { ret = Ty.subst subst s.ret; abort = Option.map (Ty.subst subst) s.abort };
      resolve_target = No_resolve;
      is_mut = s.is_mut;
      building =
        (match s.kind with
        (* An associated function returns its result, and builds nothing. *)
        | S.Constructor { associated = Some _; _ } -> None
        | S.Constructor _ -> Some (Ty.subst subst s.ret) | _ -> None);
      walk;
    }
  in
  (ctx, parameters)
