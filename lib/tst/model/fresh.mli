(* The interface of [Fresh] (lib/tst/model/fresh.ml): a counter of fresh
   ids. The counter is abstract, so only [next] moves it. Each value is
   described where fresh.ml defines it. *)

type t

val start : ?after:int -> unit -> t
val next : t -> int
val peek : t -> int
val last : t -> int
