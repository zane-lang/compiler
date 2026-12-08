(* A foreign handle's declaration (ffi.md §4.1): the C type of its objects,
   and the C functions that replace and release an object, when Zane owns
   the objects. A declared type's definition ([Types.definition]) and the
   typed tree ([Nodes.Handle]) both carry it, so it lives below both. *)

type t = { c_type : string; set : string option; free : string option }
