(* A citation that a diagnostic carries: the section of the language
   specification, or the label in this repository's design notes, that
   states the rule the diagnostic enforces. Every citation in a diagnostic
   goes through one of these functions, so each has one form, and
   `.github/scripts/citations` (`just check-citations`) checks that each section
   exists.

   Each function but [ref] takes the message and returns it with the citation at its
   end, so a call site reads `Cite.spec "types.md" [ "2.3" ] @@ message`:
   [spec "types.md" [ "2.3" ] "a field is private"] is
   "a field is private (types.md §2.3)". *)

(* A document of the specification and its sections, as "types.md §2.3,
   §2.4". *)
let sections doc numbers = doc ^ " " ^ String.concat ", " (List.map (fun n -> "§" ^ n) numbers)

(* The citation of [numbers] of the specification document [doc] on its
   own, "(ffi.md §3.3)", for a message that cites a rule in its middle,
   beside the clause the rule states. *)
let ref doc numbers = Printf.sprintf "(%s)" (sections doc numbers)

(* [message] citing [numbers] of the specification document [doc]. *)
let spec doc numbers message = Printf.sprintf "%s %s" message (ref doc numbers)

(* [message] citing sections of several documents, in the order given:
   "(packages.md §8.2, §8.5, ffi.md §3.6)". *)
let specs docs message =
  Printf.sprintf "%s (%s)" message (String.concat ", " (List.map (fun (doc, numbers) -> sections doc numbers) docs))

(* [message] citing the label [label] of the design note
   `docs/design/<doc>`: "(docs/design/ffi.md ffi-F9)". *)
let design doc label message = Printf.sprintf "%s (docs/design/%s %s)" message doc label
