(* expect: does not allow tag(s) *)
(* Pass 1 installs a group in its own environment, which would give it the
   capability to read that group. *)
let grow (env : Tst__Collect.reads Tst__Env.t) =
  Tst__Env.with_types env (Tst__Env.Type_table.view (Tst__Env.empty_types ()))
