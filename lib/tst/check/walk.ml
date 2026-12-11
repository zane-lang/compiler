(* Pass 5's two recursive entry points, [expr] and [block_in]. Every module
   of the walk that types a subexpression or a nested block calls them here,
   so that module does not depend on [Expressions] or [Statements], which
   depend on it in turn. The functions travel in the context
   ([Context.walk]), which [Check] fills, so a body's walk is always the walk
   its first context was built with. *)

open Context

let expr env ?flow ctx e = ctx.walk.expr env ?flow ctx e
let block_in env ?binder ctx b = ctx.walk.block_in env ?binder ctx b
