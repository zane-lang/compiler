(* One step into a literal, toward its entries: an array literal's
   elements, or a map literal's keys or values. A [Coerce_elements] node
   converts the entries a path of parts reaches ([Nodes.Part]), and a
   literal's concept type lists its entry types by part ([Ty.literal]), so
   the parts live below both. *)

type t = Elements | Keys | Values

let to_string = function Elements -> "elements" | Keys -> "keys" | Values -> "values"
let path_to_string path = String.concat "." (List.map to_string path)
