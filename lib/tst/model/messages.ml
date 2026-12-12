(* The diagnostic messages that more than one module reports, each written
   once so every site words it the same way. A message that one site reports
   stays at that site. [Scope.report_duplicate] and [Scope.report_reuse] word
   the messages about a declaration, and [Type_decls.storage] the message
   about a type that cannot be stored; each of those messages lives with the
   check that reports it, and the templates here follow their phrasing: the
   subject first, each identifier and type in backquotes. *)

module S = Signature

(* An identifier, a type or a spelling as a message shows it. *)
let quote s = "`" ^ s ^ "`"

(* The file and line of a second location, for a message that points at
   two places. *)
let where (span : Source.Span.t) =
  Printf.sprintf "%s:%d" span.Source.Span.start_.Lexing.pos_fname span.Source.Span.start_.Lexing.pos_lnum

(* Several implicit constructors convert [src] to [dst] (types.md §4),
   and the message lists [candidates]. [each] names what is converted
   element by element, as in "each entry". *)
let ambiguous_conversion ?each ~src ~dst (candidates : (S.t * _) list) =
  let what =
    match each with
    | Some e -> Printf.sprintf "each %s %s" e (quote (Ty.to_string src))
    | None -> quote (Ty.to_string src)
  in
  Printf.sprintf "more than one implicit constructor converts %s to %s: %s" what
    (quote (Ty.to_string dst))
    (String.concat ", " (List.map (fun ((s : S.t), _) -> quote (S.to_string s)) candidates))

(* A site requires one type and has another. [lead] names both, and the
   message adds that no implicit constructor converts between them. *)
let no_conversion lead = lead ^ ", with no implicit constructor between them"

(* [name] starts with `_`, so a file of another package cannot name it: a
   declaration of the package [package] (packages.md §4.1), or with [~field]
   a field of a type [package] declares (types.md §2.3). *)
let private_to ?(field = false) ~package name =
  let message = Printf.sprintf "%s is private to the package %s" (quote name) (quote package) in
  if field then Diagnostic.Cite.spec "types.md" [ "2.3" ] message else Diagnostic.Cite.spec "packages.md" [ "4.1" ] message

(* A qualified name or an import names a member [name] that the package
   [package] does not declare. *)
let no_package_member ~package name = Printf.sprintf "the package %s has no member %s" (quote package) (quote name)

(* A member read, a match case or a signature names a member [name] that the
   type [owner] does not have. *)
let no_member ~owner name = Printf.sprintf "%s has no member %s" (quote owner) (quote name)

(* A call marks a method with the wrong marker: a `mut` method takes `!`,
   any other method `:`. *)
let mut_marker ~is_mut name =
  if is_mut then Printf.sprintf "%s is a `mut` method, so it is called with `!`" (quote name)
  else Printf.sprintf "%s is not a `mut` method, so it is called with `:`" (quote name)

(* A literal's value does not fit the type its constructor [spelling]
   builds. The analysis [Literal_ranges] reports a literal whose type is
   fixed where it is written, and lowering reports a literal whose type an
   instance fixes. *)
let out_of_range ~literal spelling = Printf.sprintf "`%s` is out of range for `%s`" literal spelling
