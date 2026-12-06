(* The declarations the other fixtures refer to: a variant, a record, an
   exception, a nested module and an external. *)

type shape = Circle of float | Square of float

type point = { x : float; y : float }

exception Empty

let area = function Circle r -> 3.0 *. r *. r | Square s -> s *. s

let origin = { x = 0.0; y = 0.0 }

module Nested = struct
  let twice f x = f (f x)
end

external fixture_add : int -> int -> int = "fixture_add"
