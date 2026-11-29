(* Pass 5: blocks, statements, local declarations and assignments. [Check]
   installs [block_in] as [Walk.block_in]. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Places
open Calls
open Expressions

(* functions.md §2.3, §2.7; packages.md §5.1. *)
let assign env ctx span target value =
  let t = expr env ctx target in
  let v = expr env ctx value in
  (match place_root t with
  | `Not_place -> error env t.T.Expr.span "only a symbol, a field or a subscript can be assigned"
  | _ -> check_writable env ctx t ~bang:false);
  if not (Ty.assignable ~dst:t.T.Expr.ty ~src:v.T.Expr.ty) then
    error env v.T.Expr.span
      (Printf.sprintf
         "this assigns %s to %s; an assignment is not a coercion site, so a conversion \
          is written out"
         (quote (Ty.to_string v.T.Expr.ty)) (quote (Ty.to_string t.T.Expr.ty)));
  ignore span;
  T.Stat.Assign { target = t; value = v }

(* A block never escapes the call it is written at (control-flow.md §2.2). *)
let escapes env (v : T.Expr.t) =
  match v.T.Expr.ty with
  | Ty.Concept Ty.Block ->
      error env v.T.Expr.span "a block cannot be returned: it never escapes the call it is written at"
  | _ -> ()

(* `p Pair(Int(1), Int(2))` declares `p` as the bare `Pair`, since the
   shorthand writes the constructor's name and a call carries no `< >`
   (docs/design/desugaring.md §2.7). A generic type named with no arguments
   takes its arguments from the value it is declared with. *)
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

(* A declaration is not a coercion site (types.md §4.2): the value has the
   declared type already. *)
let local_declaration env ctx (d : N.Decl.t) =
  match d.N.Decl.node with
  (* A foreign variable: its value is the C global, and its type is the type
     it declares (ffi.md §5.1). *)
  | N.Decl.Var { name; type_; value = { N.Expr.node = N.Expr.Foreign_global symbol; span } } ->
      let declared = Type_decls.resolve env (type_scope ctx) type_ in
      let v = Foreign_decls.global env ~root:ctx.is_root ~span ~declared symbol in
      let local = declare env ctx Symbol name declared in
      Hashtbl.replace env.foreign_locals local.T.Local.id ();
      T.Stat.Let { local; value = v }
  | N.Decl.Var { name; type_; value } ->
      let v = expr env ctx value in
      let declared = declared_type env ctx type_ v.T.Expr.ty in
      Type_decls.check_storage env ~roaming:true type_.N.Type_expr.span "a local" declared;
      Type_decls.check_function_types env type_.N.Type_expr.span declared;
      if not (Ty.assignable ~dst:declared ~src:v.T.Expr.ty) then
        error env v.T.Expr.span
          (Printf.sprintf
             "%s is declared %s, and its value is %s; a declaration is not a coercion \
              site, so a conversion is written out"
             (quote name.N.Name.text) (quote (Ty.to_string declared))
             (quote (Ty.to_string v.T.Expr.ty)));
      let local = declare env ctx Symbol name declared in
      T.Stat.Let { local; value = v }
  | (N.Decl.ExportedVar _ | N.Decl.ExportLine _) as kind ->
      Exports.in_body env d.N.Decl.span kind;
      T.Stat.Expr (invalid d.N.Decl.span)
  | _ ->
      error env d.N.Decl.span "only a symbol is declared in a body; every other declaration is at package scope";
      T.Stat.Expr (invalid d.N.Decl.span)

let stat env ctx (s : N.Stat.t) : T.Stat.t =
  let span = s.N.Stat.span in
  let node =
    match s.N.Stat.node with
    | N.Stat.VerbCall call -> T.Stat.Expr (fst (verb_call env ~flow:false ctx call))
    | N.Stat.Spawn call -> T.Stat.Spawn (spawn env ctx call)
    | N.Stat.Comptime call -> T.Stat.Expr (comptime env ctx span call)
    | N.Stat.Decl d -> local_declaration env ctx d
    | N.Stat.Assign { target; value } -> assign env ctx span target value
    | N.Stat.Abort value -> (
        let v = expr env ctx value in
        match ctx.ret_target with
        | To_verb { abort = None; _ } ->
            error env span "`abort` leaves by the abort path, and this verb declares no abort type";
            T.Stat.Abort v
        | To_verb { abort = Some a; _ } ->
            if not (Ty.assignable ~dst:a ~src:v.T.Expr.ty) then
              error env v.T.Expr.span
                (Printf.sprintf "this aborts with %s, and the verb's abort type is %s"
                   (quote (Ty.to_string v.T.Expr.ty)) (quote (Ty.to_string a)));
            T.Stat.Abort v
        | To_arm r ->
            r.aborts <- r.aborts @ [ (v.T.Expr.ty, v.T.Expr.span) ];
            T.Stat.Abort v
        | No_return ->
            error env span "`abort` leaves a verb, and this is not in one";
            T.Stat.Abort v)
    | N.Stat.Ret value -> (
        match ctx.ret_target with
        | To_arm r ->
            let v = expr env ~flow:true ctx value in
            escapes env v;
            r.results <- r.results @ [ (v.T.Expr.ty, v.T.Expr.span) ];
            T.Stat.Return v
        | To_verb { ret; _ } ->
            let v = expr env ctx value in
            escapes env v;
            if not (Ty.assignable ~dst:ret ~src:v.T.Expr.ty) then
              error env v.T.Expr.span
                (Printf.sprintf
                   "this returns %s, and the verb returns %s; `return` is not a coercion \
                    site, so a conversion is written out"
                   (quote (Ty.to_string v.T.Expr.ty)) (quote (Ty.to_string ret)));
            T.Stat.Return v
        | No_return ->
            let v = expr env ctx value in
            error env span "`return` leaves a verb, and this is not in one";
            T.Stat.Return v)
    | N.Stat.Resolve value -> (
        let v = expr env ctx value in
        match ctx.resolve_target with
        | To_handler ok ->
            if not (Ty.assignable ~dst:ok ~src:v.T.Expr.ty) then
              error env v.T.Expr.span
                (Printf.sprintf
                   "this resolves %s, and the handled operation yields %s; `resolve` is \
                    not a coercion site"
                   (quote (Ty.to_string v.T.Expr.ty)) (quote (Ty.to_string ok)));
            T.Stat.Resolve v
        | No_resolve ->
            error env span
              "`resolve` finishes a handler, and this is in none: a block yields nothing, so \
               it is not one";
            T.Stat.Resolve v)
  in
  { T.Stat.node; span }

let block_in env ctx (b : N.Block.t) : T.Block.t =
  { T.Block.stats = List.map (stat env ctx) b.N.Block.stats; span = b.N.Block.span }
