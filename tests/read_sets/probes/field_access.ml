(* expect: Unbound record field *)
(* A pass reads a field of the environment directly, around its accessor. *)
let read (env : Tst__Context.reads Tst__Env.t) = env.Tst__Env.per_check
