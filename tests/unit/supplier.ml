(* The one rule that finds the argument that supplied a type
   (Type_decls.supplier, generics.md §3.6), and Ty.mentions, the predicate
   a check of a wrong-kind type passes it. A wrong-kind type is supplied by the first
   argument whose type holds it at any depth outside a function type, the
   passing mode ignored; an argument whose type holds it only inside a
   function type supplies nothing, and with no supplier the caller reports
   at the call itself. *)

module Ty = Tst.Ty
module Span = Source.Span

let run check =
  let leaf name = Ty.Param (Ty.fresh_param Test_params.counter ~name ~kind:Ty.Type_kind ~of_kind:Ty.either_kind) in
  let bad = Ty.Named ({ Ty.package = "p"; name = "Ref" }, []) and other = leaf "U" in
  let box t = Ty.Named ({ Ty.package = "p"; name = "Box" }, [ Ty.Type t ]) in
  let fn t = Ty.Verb { this_ = None; params = [ t ]; ret = other; abort = None; is_mut = false } in
  check "Ty.mentions finds the type itself" (Ty.mentions bad bad);
  check "Ty.mentions ignores a passing mode on either side" (Ty.mentions (Ty.Reference bad) (Ty.Roaming bad));
  check "Ty.mentions finds a type nested in a type's arguments" (Ty.mentions bad (box (box bad)));
  check "Ty.mentions does not search a function type" (not (Ty.mentions bad (box (fn bad))));
  check "Ty.mentions does not find another type" (not (Ty.mentions bad (box other)));
  let span line =
    let p = { Lexing.pos_fname = "supplier.zn"; pos_lnum = line; pos_bol = 0; pos_cnum = 0 } in
    { Span.start_ = p; end_ = p }
  in
  let at = Tst__Type_decls.supplier ~holds:(Ty.mentions bad) in
  let line = Option.map (fun (s : Span.t) -> s.Span.start_.Lexing.pos_lnum) in
  check "the supplier is the first argument whose filled type mentions the type"
    (line (at [ (span 1, [ other ]); (span 2, [ box bad ]); (span 3, [ bad ]) ]) = Some 2);
  check "an argument that fills several parameters supplies the type through any of them"
    (line (at [ (span 1, [ other; Ty.Reference bad ]) ]) = Some 1);
  check "an argument whose type holds the type only inside a function type supplies nothing"
    (line (at [ (span 1, [ fn bad ]) ]) = None);
  check "an argument that fills no type parameter supplies nothing" (line (at [ (span 1, []) ]) = None)
