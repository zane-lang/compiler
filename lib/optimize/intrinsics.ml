(* How a fold treats each function of the runtime (docs/design/optimization.md
   O3). Every intrinsic reaches the CGT either as ordinary nodes -- an
   operator as a [Binary], `branch` as an [If], `push` as a [Push] -- or as
   a call into the runtime. Eval runs a [Push] or [Make_list] node as its
   expansion, which calls the function [Expr.runtime_call] names for the
   node, so the fold class on each function's row of [Cgt.Runtime.facts]
   covers every intrinsic. That match is exhaustive on
   purpose: a function added to the runtime does not compile until its row
   gives the function's class.

   [Computed] runs at compile time. [Output] runs too, and its output is
   replayed where the folded code was. [Input] gives a value only the
   running program has, such as its arguments, and stops a fold. *)

type t = Cgt.Runtime.fold = Computed | Output | Input

let classify (fn : Cgt.Runtime.fn) : t = (Cgt.Runtime.facts fn).Cgt.Runtime.fold

(* How a fold treats a math function of `@math$` on operands of type [t].
   An exact one is [Computed]. An approximate one is [Input]: its result is
   the C math library's where the program runs (math.md §2.6), which the
   compiler's own may not match. So is an [F32] `fma`, which a double would
   compute rounded twice. *)
let math (fn : Cgt.Math.fn) (t : Cgt.Nodes.Ty.t) =
  match (fn, t) with
  | Cgt.Math.Fma, Cgt.Nodes.Ty.F32 -> Input
  | _ when Cgt.Math.exact fn -> Computed
  | _ -> Input
