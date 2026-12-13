(* The interface of [Traverse] (lib/tst/model/traverse.ml): the values the other modules of
   the compiler use. Each is described where traverse.ml defines it. *)

module T = Nodes

type part =
  | Same of T.Expr.t
  | Arm of T.Block.t
  | Handler of T.Block.t
  | Block of T.Block.t
  | Lambda of T.Block.t

val interpolations : T.Expr.piece list -> T.Expr.t list
val parts : T.Expr.t -> part list
val handler : T.Expr.t -> Nodes.Handler.t option
val projected : T.Expr.t -> T.Expr.t option
val stat_exprs : T.Stat.t -> Nodes.Expr.t list

val iter :
  ?lambdas:bool ->
  ?stat:(T.Stat.t -> unit) ->
  ?expr:(T.Expr.t -> unit) ->
  [< `Block of T.Block.t | `Expr of T.Expr.t ] ->
  unit
