(* One reference of each kind, from inside the library, so every path goes
   through dune's alias module. *)

(* A call made in a local function belongs to [total]. *)
let total shapes =
  let add acc s = acc +. Shapes.area s in
  List.fold_left add 0.0 shapes

(* Matching a constructor, and raising an exception. *)
let first = function [] -> raise Shapes.Empty | Shapes.Circle r :: _ -> r | _ -> 0.0

(* A type annotation, and a record built from another. *)
let shift (p : Shapes.point) = { p with Shapes.x = p.Shapes.x +. 1.0 }

let square = Shapes.Square 2.0
let quad = Shapes.Nested.twice (fun x -> x * 2)
let sum = Shapes.fixture_add 1 2

(* A string naming a runtime function, as codegen names each runtime function
   it calls. *)
let entry = "fixture_part_entry"
