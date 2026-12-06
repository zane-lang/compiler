(* Pass 5: an argument as a call site wrote it, typed before the call's
   overloads resolve (functions.md §5), and the tests a call makes of its
   typed arguments: whether one failed to type, or holds a veiled value. *)

module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Overloads
open Walk

(* A block argument captures the scope it is written in (control-flow.md
   §2.2) and yields nothing: a `return`, `resolve` or `abort` in it acts on
   the verb or handler that encloses the call (control-flow.md §2.3,
   §2.4). *)
let block_argument env ctx (b : N.Block.t) =
  let finish binder = block_in env ~binder (push ctx) b in
  (defer_block env b.N.Block.span finish, Ty.Concept Ty.Block_arg)

let actual_of env ctx (a : N.Call_arg.t) =
  match a.N.Call_arg.node with
  | N.Call_arg.Value e ->
      let v = expr env ctx e in
      { arg = T.Arg.Value v; aty = v.T.Expr.ty; aspan = v.T.Expr.span; subject = false }
  | N.Call_arg.Block b ->
      let typed, ty = block_argument env ctx b in
      { arg = T.Arg.Block typed; aty = ty; aspan = a.N.Call_arg.span; subject = false }

let any_error actuals = List.exists (fun a -> Ty.contains_error a.aty) actuals

let any_failed actuals = List.exists (fun a -> Ty.contains_failure a.aty) actuals

(* A call with a veiled argument but no failed one still resolves, quietly. *)
let any_veiled actuals = any_error actuals && not (any_failed actuals)
