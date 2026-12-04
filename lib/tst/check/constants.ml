(* Pass 5's part in typing package constants: the context a constant's value
   is typed in, and the type of a constant declared with a bare generic type
   name, which pass 4 leaves to this pass because the type's arguments come
   from the value. *)

open Env
module N = Sst.Nodes
module T = Nodes

open Context

(* A constant's value, an enum-map entry and an exported lambda are typed in
   the context of their package, with no locals and no generic parameters.
   An exported constant is root-package code ([Exports]). *)
let package_context env (d : decl) =
  {
    file = d.file;
    package = d.package;
    is_root = (package env d.package).is_root || (match d.kind with Constant { export = Some _; _ } -> true | _ -> false);
    params = [];
    generics = [];
    scopes = [ Hashtbl.create 1 ];
    ret_target = No_return;
    resolve_target = No_resolve;
    is_mut = false;
    building = None;
  }

(* `p Pair(Int(1), Int(2))` declares `p` as the bare `Pair`, since the
   shorthand writes the constructor's name and a call carries no `< >`
   (docs/design/desugaring.md §2.7). A generic type named with no arguments
   takes its arguments from the value it is declared with. A local and a
   package constant are declared this way. *)
let rec declared_type env ctx (te : N.Type_expr.t) (value_ty : Ty.t) =
  match te.N.Type_expr.node with
  | N.Type_expr.Path { name; generics = [] } -> (
      match Type_decls.resolve_head env (type_scope ctx) name with
      | Type_decls.Declared d as head -> (
          match (Types.type_info env.types d.id, Ty.strip_mode value_ty) with
          | Some info, Ty.Named (tid, _) when info.params <> [] && tid = info.tid -> Ty.strip_mode value_ty
          | Some info, ((Ty.Error | Ty.Veiled _) as t) when info.params <> [] -> t
          | _ -> Type_decls.apply env (type_scope ctx) te.N.Type_expr.span head name [])
      | Type_decls.Intrinsic_type info as head when info.params <> [] -> (
          match Ty.strip_mode value_ty with
          | Ty.Intrinsic { namespace; name = n; _ } when namespace = info.namespace && n = info.name ->
              Ty.strip_mode value_ty
          | (Ty.Error | Ty.Veiled _) as t -> t
          | _ -> Type_decls.apply env (type_scope ctx) te.N.Type_expr.span head name [])
      | Type_decls.Unknown -> Ty.Error
      | head -> Type_decls.apply env (type_scope ctx) te.N.Type_expr.span head name [])
  (* `b ^Box(Int(1))` and `b ^Box = Box(Int(1))` infer the same way, and keep
     the `^`. *)
  | N.Type_expr.Roaming ({ N.Type_expr.node = N.Type_expr.Path { generics = []; _ }; _ } as inner) ->
      Type_decls.roaming env (type_scope ctx) te.N.Type_expr.span inner
        (declared_type env ctx inner value_ty)
  | _ -> Type_decls.resolve env (type_scope ctx) te

(* The typed value of a constant whose type comes from its value, typed the
   first time a program asks for it. [Program] asks for every such constant
   before it checks any body, so the value is typed with that check's
   diagnostics and instance requests, and a value that names another such
   constant types that constant first. A value that names its own constant,
   directly or through other constants, has no type to take. *)
let inferred env (d : decl) =
  match d.kind with
  | Constant { name; type_; value; _ } when Verbs.constant_type env.verbs d.id = None -> (
      match Hashtbl.find_opt env.inferred_constants d.id with
      | Some (Some v) -> Some v
      | Some None ->
          error env name.N.Name.span
            (Printf.sprintf
               "%s takes its type's arguments from its value, and its value depends on %s itself; \
                write the arguments out"
               (quote name.N.Name.text) (quote name.N.Name.text));
          Verbs.set_constant_type env.verbs d.id Ty.Error;
          None
      | None ->
          Hashtbl.replace env.inferred_constants d.id None;
          let ctx = package_context env d in
          let v = Walk.expr env ctx value in
          let ty = declared_type env ctx type_ v.T.Expr.ty in
          Type_decls.check_storage env type_.N.Type_expr.span "a constant" ty;
          (* The value's own type may have been settled by a cycle the value
             went through; that error stands for this constant. *)
          if Verbs.constant_type env.verbs d.id = None then Verbs.set_constant_type env.verbs d.id ty;
          Hashtbl.replace env.inferred_constants d.id (Some v);
          Some v)
  | Constant _ -> Hashtbl.find_opt env.inferred_constants d.id |> Option.join
  | _ -> None

(* A constant's type: the type pass 4 resolved, or the type this pass takes
   from its value. *)
let constant_type env (d : decl) =
  match Verbs.constant_type env.verbs d.id with
  | Some ty -> ty
  | None -> (
      ignore (inferred env d);
      match Verbs.constant_type env.verbs d.id with Some ty -> ty | None -> Ty.Error)
