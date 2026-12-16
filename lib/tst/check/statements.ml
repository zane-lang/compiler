(* Pass 5: blocks, statements, local declarations and assignments. [Check]
   puts [block_in] in the [Context.walk] record that [Walk.block_in] calls. *)

module Cite = Diagnostic.Cite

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
  let not_a_place (member : N.Name.t) =
    error env t.T.Expr.span
      (Cite.spec "types.md" [ "3.4" ] @@ Printf.sprintf
         "%s is written after a type, and no member written after a type is a place: a type's \
          members are fixed where its home package declares them"
         (quote member.N.Name.text))
  in
  (match (place_root t, target.N.Expr.node) with
  | (`Not_place | `Global), N.Expr.TypeMember { member; _ } -> not_a_place member
  (* `T.pitch` in a generic body reads a required constant as a placeholder
     of the type the requirement writes; one whose read failed was reported. *)
  | `Invalid, N.Expr.TypeMember { member; _ } when not (Ty.contains_failure t.T.Expr.ty) -> not_a_place member
  (* Default: any other expression that is no place is reported plainly. *)
  | `Not_place, _ -> error env t.T.Expr.span "only a symbol, a field or a subscript can be assigned"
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
  | Ty.Concept (Ty.Block _) ->
      error env v.T.Expr.span
        "a block cannot be returned or aborted with: it never escapes the call it is written at"
  (* Default: only a block may not escape; any other type, a new one included, may be returned or
     aborted with. *)
  | _ -> ()

(* A local follows the rule a package constant follows ([Declarations]),
   and may hold a roaming owner. *)
let local_declaration env ctx (d : N.Decl.t) =
  match d.N.Decl.node with
  | N.Decl.Var { name; type_; value } ->
      let s = Declarations.symbol env ctx ~what:"a local" ~roaming:true name type_ value in
      let local = declare env ctx Symbol name s.declared in
      if s.foreign then Env.set_foreign_local env local.T.Local.id;
      T.Stat.Let { local; value = s.value }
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
    | N.Stat.VerbCall call -> T.Stat.Expr (verb_call env ~flow:false ctx call)
    | N.Stat.Spawn call -> T.Stat.Spawn (spawn env ctx call)
    | N.Stat.Comptime call -> T.Stat.Expr (comptime env ctx span call)
    | N.Stat.Decl d -> local_declaration env ctx d
    | N.Stat.Assign { target; value } -> assign env ctx span target value
    | N.Stat.Abort value -> (
        let v = expr env ctx value in
        escapes env v;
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

(* A block argument's binder is declared before its statements, at
   [binder], the type its callee passes (control-flow.md §2.5). *)
let block_in env ?(binder = Ty.Error) ctx (b : N.Block.t) : T.Block.t =
  let binder = Option.map (fun name -> declare env ctx Block_binder name binder) b.N.Block.binder in
  { T.Block.binder; stats = List.map (stat env ctx) b.N.Block.stats; span = b.N.Block.span }
