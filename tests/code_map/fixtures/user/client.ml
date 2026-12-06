(* References from another library, through Code_map_fixture's main module. *)

let unit_area = Code_map_fixture.Shapes.area (Code_map_fixture.Shapes.Square 1.0)
let start : Code_map_fixture.Shapes.point = Code_map_fixture.Shapes.origin
let picked = Code_map_fixture.Order.value
