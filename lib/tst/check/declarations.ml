(* Pass 5's one rule for declaring a symbol with a type and a value, which a
   local in a body and a package constant both follow: `name Type = value`,
   or the instantiation shorthand `name Type(args)` (docs/design/desugaring.md
   §2.7). [Statements] declares a local with it, and [Constants] a constant. *)

open Env
module N = Sst.Nodes
module T = Nodes

open Context

(* `p Pair(Int(1), Int(2))` declares `p` as the bare `Pair`, since the
   shorthand writes the constructor's name and a call carries no `< >`. A
   generic type named with no arguments takes its arguments from the value it
   is declared with. *)
let rec declared_type env ctx (te : N.Type_expr.t) (value_ty : Ty.t) =
  match te.N.Type_expr.node with
  | N.Type_expr.Path { name; generics = [] } -> (
      match Type_decls.resolve_head env (type_scope ctx) name with
      | Type_decls.Declared d as head -> (
          match (Type_table.type_info (Env.types env) d.id, Ty.strip_mode value_ty) with
          | Some info, Ty.Named (tid, _) when info.params <> [] && tid = info.tid -> Ty.strip_mode value_ty
          | Some info, ((Ty.Error | Ty.Veiled _) as t) when info.params <> [] -> t
          (* Default: any other value type, a new one included, leaves the declared type to be
             applied as written, which checks it. *)
          | _ -> Type_decls.apply env (type_scope ctx) te.N.Type_expr.span head name [])
      | Type_decls.Intrinsic_type info as head when info.params <> [] -> (
          match Ty.strip_mode value_ty with
          | Ty.Intrinsic { namespace; name = n; _ } when namespace = info.namespace && n = info.name ->
              Ty.strip_mode value_ty
          | (Ty.Error | Ty.Veiled _) as t -> t
          (* Default: any other value type, a new one included, leaves the declared type to be
             applied as written, which checks it. *)
          | _ -> Type_decls.apply env (type_scope ctx) te.N.Type_expr.span head name [])
      | Type_decls.Unknown -> Ty.Error
      | head -> Type_decls.apply env (type_scope ctx) te.N.Type_expr.span head name [])
  (* `b ^Box(Int(1))` and `b ^Box = Box(Int(1))` infer the same way, and keep
     the `^`. *)
  | N.Type_expr.Roaming ({ N.Type_expr.node = N.Type_expr.Path { generics = []; _ }; _ } as inner) ->
      Type_decls.roaming env (type_scope ctx) te.N.Type_expr.span inner
        (declared_type env ctx inner value_ty)
  | _ -> Type_decls.resolve env (type_scope ctx) te

(* Whether [te] names a generic type with no arguments, so that a declaration
   written with it takes the arguments from its value. A caller asks this
   before it resolves [te] itself, which records the name's uses and any
   error, so this lookup runs quietly and records neither ([Env.quietly]). *)
let bare_generic env ctx (te : N.Type_expr.t) =
  match te.N.Type_expr.node with
  | N.Type_expr.Path { name; generics = [] } -> (
      match Env.quietly env (fun quiet -> Type_decls.resolve_head quiet (type_scope ctx) name) with
      | Type_decls.Declared d -> (
          match Type_table.type_info (Env.types env) d.id with Some info -> info.params <> [] | None -> false)
      | Type_decls.Intrinsic_type info -> info.params <> []
      | _ -> false)
  | _ -> false

type symbol = {
  declared : Ty.t;
  value : T.Expr.t;
  (* A foreign variable: its value is the C global (ffi.md §5.1). *)
  foreign : bool;
}

(* Types [value] and settles the type the declaration declares. A caller that
   resolved the written type already passes it as [declared]; otherwise the
   type comes from [type_], with a bare generic type taking its arguments
   from the value. [what] names the declaration in an error, and [roaming]
   marks whether a `^` type may be declared: a local may, a constant may not
   (syntax.md §2.3). A declaration is not a coercion site (types.md §4.2):
   the value has the declared type already. *)
let symbol env ctx ~what ~roaming ?declared (name : N.Name.t) (type_ : N.Type_expr.t) (value : N.Expr.t) =
  let settle resolve = match declared with Some t -> t | None -> resolve () in
  let declared, v, foreign =
    match value.N.Expr.node with
    | N.Expr.Foreign_global symbol ->
        let declared = settle (fun () -> Type_decls.resolve env (type_scope ctx) type_) in
        (declared, Foreign_decls.global env ~root:ctx.is_root ~span:value.N.Expr.span ~declared symbol, true)
    | _ ->
        let v = Walk.expr env ctx value in
        (settle (fun () -> declared_type env ctx type_ v.T.Expr.ty), v, false)
  in
  let declared = Type_decls.storage env ~roaming type_.N.Type_expr.span (Type_decls.Stored what) declared in
  Type_decls.check_function_types env type_.N.Type_expr.span declared;
  if (not foreign) && not (Ty.assignable ~dst:declared ~src:v.T.Expr.ty) then
    error env v.T.Expr.span
      (Printf.sprintf
         "%s is declared %s, and its value is %s; a declaration is not a coercion \
          site, so a conversion is written out"
         (quote name.N.Name.text) (quote (Ty.to_string declared))
         (quote (Ty.to_string v.T.Expr.ty)));
  { declared; value = v; foreign }
