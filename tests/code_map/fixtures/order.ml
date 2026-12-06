(* Lookup order: a later include shadows an earlier declaration, a chain of
   includes reaches a nested module, a second definition is its own node, and
   `let*` uses its operator. *)

module Base = struct
  module Inner = struct
    let deep = 1
  end

  let value = 2
end

let value = 0
let before = value

include Base
include Inner

let chained = deep + value
let twice = before
let twice = twice + 1
let ( let* ) option f = Option.bind option f

let bound =
  let* v = Some twice in
  Some v
