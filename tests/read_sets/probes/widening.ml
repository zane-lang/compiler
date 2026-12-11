(* expect: is not a subtype of *)
(* A pass coerces its environment to one with more capabilities. *)
let widen (env : Tst__Exits.reads Tst__Env.t) = (env :> Tst__Env.all Tst__Env.t)
