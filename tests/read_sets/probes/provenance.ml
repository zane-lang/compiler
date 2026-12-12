(* expect: does not allow tag(s) `Provenance *)
(* An analysis whose list names no provenance enters no generic instance. *)
let enter (env : Tst__Exits.reads Tst__Env.t) = Tst__Env.within env Tst__Provenance.Plain
