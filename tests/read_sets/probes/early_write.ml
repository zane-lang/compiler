(* expect: does not allow tag(s) `Set_constant_types *)
(* A constant's type is written into pass 4's table, which exists only once
   with_verbs has installed it, so an environment of an earlier stage cannot
   write one. *)
let write (env : Tst__Env.typed Tst__Env.t) = Tst__Env.set_constant_type env 1 Tst__Ty.Error
