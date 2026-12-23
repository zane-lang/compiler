(* Pass 5's package constants: each constant's type and typed value, settled
   once by the rule a local follows too ([Declarations]). [Program] settles
   every constant, in package order, before it checks any body, so a value is
   typed with that check's diagnostics and instance requests. A body, or
   another constant's value, then reads the settled type.

   A constant's type comes from its written type, without its value, so a
   value may name its own constant: whether a constant is made before it is
   read is a question for lowering (docs/design/lowering.md low-L16). A constant
   declared with a bare generic type name, `numbers Array([...])`, takes the
   type's arguments from its value instead, so its type is settled when its
   value is typed, and a value that names its own constant, directly or
   through other such constants, has no type to take. *)

open Env
module N = Sst.Nodes
module T = Nodes

open Context

(* A constant's value, an enum-map entry and an exported lambda are typed in
   the context of their package, with no locals and no generic parameters.
   An exported lambda's value binds its capability parameters
   ([Lambdas]). *)
let package_context ~walk env (d : decl) =
  {
    file = d.file;
    package = d.package;
    instances = [];
    holds = None;
    writes_instances = false;
    exported = (match d.kind with Constant { export = Some _; _ } -> true | _ -> false);
    params = d.file.bound;
    generics = [];
    scope = Scope.push (Scope.create d.file);
    ret_target = No_return;
    resolve_target = No_resolve;
    is_mut = false;
    building = None;
    walk;
  }

(* The typed value of constant [d], typed the first time a program asks for
   it; [None] while it is being typed, and for a declaration that is not a
   constant. *)
let rec value ~walk env (d : decl) =
  match (d.kind, Hashtbl.find_opt (Env.constant_values env) d.id) with
  | Constant _, Some v -> v
  | Constant { name; type_; value; _ }, None ->
      (* Whichever check reads the constant first, its value is the
         program's: its diagnostics are kept and it requests its instances. A
         template's constant is part of the check of the template alone. *)
      let env = if is_template env d.package then env else Env.within (Env.outermost env) Provenance.Plain in
      Hashtbl.replace (Env.constant_values env) d.id None;
      let ctx = package_context ~walk env d in
      let declared = if Declarations.bare_generic env ctx type_ then None else Some (constant_type ~walk env d) in
      let s = Declarations.symbol env ctx ~what:"a constant" ~roaming:false ?declared name type_ value in
      (* A cycle through the value has settled the type already, as an error. *)
      if Verbs.constant_type (Env.verbs env) d.id = None then Env.set_constant_type env d.id s.declared;
      Hashtbl.replace (Env.constant_values env) d.id (Some s.value);
      Some s.value
  | _ -> None

(* Constant [d]'s type. *)
and constant_type ~walk env (d : decl) =
  match (Verbs.constant_type (Env.verbs env) d.id, d.kind) with
  | Some ty, _ -> ty
  | None, Constant { name; type_; _ } ->
      let ctx = package_context ~walk env d in
      let ty =
        (* The written type is checked as storage where it is first
           resolved, so every reader of the constant, its own value
           included, sees [Ty.Error] for a rejected type
           ([Type_decls.storage]). [Declarations.symbol] checks the
           type it is handed again, and finds nothing more to report. *)
        if not (Declarations.bare_generic env ctx type_) then
          Type_decls.storage env type_.N.Type_expr.span (Type_decls.Stored "a constant")
            (Type_decls.resolve env (type_scope ctx) type_)
        else if Hashtbl.mem (Env.constant_values env) d.id then begin
          error env name.N.Name.span
            (Printf.sprintf
               "%s takes its type's arguments from its value, and its value depends on %s itself; \
                write the arguments out"
               (quote name.N.Name.text) (quote name.N.Name.text));
          Ty.Error
        end
        else begin
          ignore (value ~walk env d);
          Option.value ~default:Ty.Error (Verbs.constant_type (Env.verbs env) d.id)
        end
      in
      let ty = match d.kind with Constant { export = Some _; _ } -> without_capabilities env ty | _ -> ty in
      Env.set_constant_type env d.id ty;
      ty
  | None, _ -> Ty.Error

(* An exported lambda's type without its capability parameters, which the
   start-up code fills and no caller passes (packages.md §8.2, §8.4). *)
and without_capabilities env (t : Ty.t) =
  match t with
  | Ty.Verb v -> Ty.Verb { v with Ty.params = List.filter (fun p -> Entry_points.resolve env p = Entry_points.Not_capability) v.Ty.params }
  (* Default: only a function type has parameters to leave out. *)
  | t -> t

(* The capability types an exported lambda's capability parameters resolve
   to, read from its written type. *)
let capabilities env (d : decl) =
  match d.kind with
  (* A type that failed to resolve was reported where the constant's type was settled. *)
  | Constant { export = Some _; _ } when (match Verbs.constant_type (Env.verbs env) d.id with Some t -> Ty.unknown t | None -> true) -> []
  | Constant { export = Some _; type_; _ } -> (
      match Type_decls.resolve env (Type_decls.scope d.file) type_ with
      | Ty.Verb v -> List.concat_map (fun p -> Entry_points.resolves_to (Entry_points.resolve env p)) v.Ty.params
      (* Default: only a function type has capability parameters. *)
      | _ -> [])
  | _ -> []
