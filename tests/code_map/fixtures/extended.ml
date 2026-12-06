(* `include` brings Shapes' names in under fresh identifiers, so [doubled]'s
   unqualified [area] has to reach Shapes.area through the include. *)

include Shapes

let doubled s = 2.0 *. area s
