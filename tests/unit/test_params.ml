(* The counter the unit tests number their own type parameters by: after
   the intrinsic namespaces' parameters, as a check numbers its own. *)
let counter = Tst.Fresh.start ~after:(Tst.Fresh.last Tst.Intrinsics.params) ()
