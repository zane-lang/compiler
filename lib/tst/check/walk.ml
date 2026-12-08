(* Pass 5's two recursive entry points, [expr] and [block_in]. Every module
   of the walk that types a subexpression or a nested block calls them here,
   so that module does not depend on [Expressions] or [Statements], which
   depend on it in turn. [Check] installs the real functions before pass 5
   runs, and a call made before then is a compiler bug. *)

open Env
module N = Sst.Nodes
module T = Nodes
open Context

type env = (Names.t, Type_table.t, Verbs.t, instances) Env.t

let expr_ref : (env -> ?flow:bool -> ctx -> N.Expr.t -> T.Expr.t) ref =
  ref (fun _ ?flow:_ _ _ -> failwith "Walk.expr called before Check installed it")

let block_in_ref : (env -> ?binder:Ty.t -> ctx -> N.Block.t -> T.Block.t) ref =
  ref (fun _ ?binder:_ _ _ -> failwith "Walk.block_in called before Check installed it")

let expr env ?flow ctx e = !expr_ref env ?flow ctx e
let block_in env ?binder ctx b = !block_in_ref env ?binder ctx b
