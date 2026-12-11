(* expect: does not allow tag(s) `Types *)
(* A speculative check gets the capabilities of its caller, no more. *)
let read (env : Tst__Exits.reads Tst__Env.t) = Tst__Env.quietly env (fun quiet -> Tst__Env.types quiet)
