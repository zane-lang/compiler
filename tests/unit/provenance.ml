(* Provenance.report, which renders every diagnostic a check reports
   (docs/design/semantics.md sem-D12): outside every instance in place; in a
   generic declaration's own check in place, naming the declaration; in an
   instance with an origin at the origin, with the chain and the place in
   the body; and in an instance reported in place with the chain and the
   call that required its first link. A chain of more than four links shows
   its first three and its last. *)

module P = Tst.Provenance
module Ty = Tst.Ty
module Span = Source.Span

let run check =
  let span line =
    let p = { Lexing.pos_fname = "p.zn"; pos_lnum = line; pos_bol = 0; pos_cnum = 0 } in
    { Span.start_ = p; end_ = p }
  in
  let param = Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let int = Ty.Named ({ Ty.package = "p"; name = "Int" }, []) in
  let link name line = { P.decl = Some line; name; args = [ (param, Ty.Type int) ]; at = span line } in
  let line (d : Diagnostic.t) =
    match d.Diagnostic.location with
    | Diagnostic.Location.Span s -> s.Span.start_.Lexing.pos_lnum
    | _ -> -1
  in
  let report t at = P.report t (span at) "wrong" in
  let d, about = report P.Plain 7 in
  check "outside every instance, a diagnostic is reported in place, unchanged"
    (line d = 7 && d.Diagnostic.message = "wrong" && about = None);
  let d, _ = report (P.Declared { name = "f"; instantiated = true }) 7 in
  check "a declaration's own check names the declaration" (d.Diagnostic.message = "wrong (in `f`)");
  let d, _ = report (P.Declared { name = "f"; instantiated = false }) 7 in
  check "a declaration nothing instantiates is named so"
    (d.Diagnostic.message = "wrong (in `f`, which nothing instantiates)");
  let chain = [ link "f" 2; link "g" 3 ] in
  let d, about = report (P.Instance { origin = Some (span 1); chain }) 7 in
  check "an instance with an origin reports at the origin, about the place in the body"
    (line d = 1 && about = Some (span 7)
    && d.Diagnostic.message
       = "wrong (in `f` with T = p$Int; which calls `g` at p.zn:3, in `g` with T = p$Int, at p.zn:7)");
  let d, _ = report (P.Instance { origin = Some (span 7); chain = [ link "f" 2 ] }) 7 in
  check "an error at the origin itself does not name the place again"
    (d.Diagnostic.message = "wrong (in `f` with T = p$Int)");
  let d, about = report (P.Instance { origin = None; chain }) 7 in
  check "an instance reported in place names the call that required its first link"
    (line d = 7 && about = None
    && d.Diagnostic.message
       = "wrong (in `f` with T = p$Int, required at p.zn:2; which calls `g` at p.zn:3, in `g` with T = p$Int)");
  let long = List.map (fun (n, l) -> link n l) [ ("a", 1); ("b", 2); ("c", 3); ("d", 4); ("e", 5) ] in
  let note = P.describe_chain ~required:false long in
  let has s =
    let n = String.length s and m = String.length note in
    let rec go i = i + n <= m && (String.sub note i n = s || go (i + 1)) in
    go 0
  in
  check "a chain of more than four links shows its first three, then its last"
    (has "`a`" && has "`b`" && has "`c`" && has "; ...; " && (not (has "`d`")) && has "`e`");
  check "Provenance.enter starts a chain at its origin outside every instance"
    (P.enter P.Plain (link "f" 2) ~origin:(span 1) = P.Instance { origin = Some (span 1); chain = [ link "f" 2 ] });
  check "Provenance.enter extends a chain and keeps its origin"
    (P.enter (P.Instance { origin = Some (span 1); chain = [ link "f" 2 ] }) (link "g" 3) ~origin:(span 9)
    = P.Instance { origin = Some (span 1); chain = [ link "f" 2; link "g" 3 ] });
  check "Provenance.decls lists the chain's declarations, outermost first"
    (P.decls (P.Instance { origin = None; chain }) = [ 2; 3 ])
