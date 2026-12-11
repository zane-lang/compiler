(* expect: does not allow tag(s) `Types *)
(* An analysis whose list names no types reads the types group. *)
let read (env : Tst__Exits.reads Tst__Env.t) = Tst__Env.types env
