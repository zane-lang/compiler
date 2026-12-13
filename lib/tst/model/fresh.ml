(* A counter that hands out fresh ids, carried in the state of the pass that
   numbers with it: the checker's environment holds one each for
   declarations, type parameters, locals and deferred blocks (Env), and the
   intrinsic namespaces number their own type parameters with a counter
   whose last id they publish (Intrinsics.last_param). An id is then fixed
   by the pass and its input alone, not by what the process numbered
   before. *)
type t = { mutable last : int }

(* A counter whose first id is [after] + 1. *)
let start ?(after = 0) () = { last = after }

(* The next id. *)
let next t =
  t.last <- t.last + 1;
  t.last

(* The id [next] will give, without taking it. *)
let peek t = t.last + 1

(* The last id handed out, or the [after] the counter started from. *)
let last t = t.last
