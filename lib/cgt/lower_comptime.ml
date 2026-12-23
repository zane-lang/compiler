(* Lowering's `comptime` calls (spec effects.md §5.6, docs/design/comptime.md).
   A marked call is lifted out as a lambda of no parameters whose body
   computes the locals the call names, from the verb's own statements
   (Tst.Comptime_locals), and returns the marked expression, handler
   included; the call is lowered as a call of that lambda. Lowering makes
   it a function like any lambda (low-L14); Optimize.Comptime then runs the function and writes the value it gives in
   place of the call, in every build. *)

module T = Tst.Nodes
module Tty = Tst.Ty
open State

(* The lambda [inner] is lifted into, and its body, by which lowering names
   it (Program.name_lambdas). The body runs [computes] first: the statements
   of the verb that compute the locals [inner] names
   (Tst.Comptime_locals), where an assignment to a whole local is a
   declaration when the local's own is not among them. *)
let lambda ~computes (inner : T.Expr.t) =
  let span = inner.T.Expr.span in
  let body = { T.Block.binder = None; stats = computes @ [ { T.Stat.node = T.Stat.Return inner; span } ]; span } in
  let ty =
    Tty.Verb { Tty.this_ = None; params = []; ret = inner.T.Expr.ty; abort = None; is_mut = false }
  in
  ({ T.Expr.node = T.Expr.Lambda { T.Lambda.params = []; body }; ty; span }, body)

(* The marked call [inner], at [span]: a call of its lambda. *)
let site w st ctx span (inner : T.Expr.t) =
  match List.assq_opt inner st.marked with
  | None -> Diagnostic.bug ~span "lowering: a `comptime` call it gave no lambda"
  | Some (lambda, _) ->
      w.expr st ctx
        {
          T.Expr.node = T.Expr.Call_value { callee = lambda; args = []; handler = None };
          ty = inner.T.Expr.ty;
          span;
        }
