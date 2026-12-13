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
   An exported constant is root-package code ([Exports]). *)
let package_context ~walk env (d : decl) =
  {
    file = d.file;
    package = d.package;
    is_root = (package env d.package).is_root || (match d.kind with Constant { export = Some _; _ } -> true | _ -> false);
    params = [];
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
      Env.set_constant_type env d.id ty;
      ty
  | None, _ -> Ty.Error
