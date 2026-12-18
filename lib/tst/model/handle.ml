(* A foreign handle's declaration (ffi.md §4.1): the C type of its objects,
   and the C functions that replace and release an object. A foreign
   capability (§5.1) is declared with the same entries' form, `#extern`,
   and carries [extern] instead: the C global that is its one instance,
   and the start-up function that sets the global up. A declared type's
   definition ([Types.definition]) and the typed tree ([Nodes.Handle]) both
   carry it, so it lives below both. *)

type extern = { global : string; init : string option }

type t = { c_type : string; set : string option; free : string option; extern : extern option }

(* Whether the declaration is a foreign capability's, `#extern{ ... }`. *)
let is_capability h = Option.is_some h.extern
