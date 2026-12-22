(* A library's object file with its `!` placeholder turned into a version
   stamp, as fetching does to a release's objects
   (docs/design/separate-compilation.md sep-C9, dependencies.md §6.1). ELF,
   Mach-O and COFF objects are read; each format's module describes how that
   format stores symbol names. *)

let is_stamp = Name.is_stamp

(* Whether two stamps belong to one package, which holds when their identity
   hashes are equal. *)
let same_package a b = Name.identity a = Name.identity b

(* The message for a remapping between the stamps [from] and [to_] of two
   packages, which [remap] and the driver both report. *)
let two_packages from to_ =
  Printf.sprintf
    "`%s` and `%s` are versions of two packages, since their identity hashes differ; remapping moves references \
     between versions of one package"
    from to_

(* The object [input] with each symbol renamed by [rename], and how many
   symbols were renamed. *)
let apply ~rename input =
  let format =
    if Elf.is input then Some Elf.rewrite
    else if Macho.is input then Some Macho.rewrite
    else if Coff.is input then Some Coff.rewrite
    else None
  in
  match format with
  | None -> Error "the file is not an object file this compiler rewrites"
  | Some rewrite -> (
      match rewrite ~rename input with
      | result -> Ok result
      | exception Field.Malformed what -> Error ("the object file is malformed: " ^ what))

(* The object [input] with every placeholder in its symbol names replaced by
   [stamp], and how many symbols were renamed. *)
let rewrite ~stamp input =
  if not (Name.is_stamp stamp) then Error (Printf.sprintf "`%s` is not a stamp" stamp)
  else apply ~rename:(Name.placeholder ~stamp) input

(* The object [input] with every reference to the package version stamped
   [from] moved to the version stamped [to_], as remapping does
   (docs/design/separate-compilation.md sep-C11, dependencies.md §15.6). Both
   are versions of one package, so the two stamps share their identity
   hash, and only the version tag changes. Remapping a stamp onto itself
   renames nothing, though the object is still read and checked. *)
let remap ~from ~to_ input =
  if not (Name.is_stamp from) then Error (Printf.sprintf "`%s` is not a stamp" from)
  else if not (Name.is_stamp to_) then Error (Printf.sprintf "`%s` is not a stamp" to_)
  else if not (same_package from to_) then
    Error (two_packages from to_)
  else if String.equal from to_ then apply ~rename:(fun _ -> None) input
  else apply ~rename:(Name.remap ~from ~to_) input

let rename = apply

let export ~exported input =
  if not (Coff.is input) then Ok input
  else
    match Coff.export ~exported input with
    | output -> Ok output
    | exception Field.Malformed what -> Error ("the object file is malformed: " ^ what)

let respell ~from ~into symbol =
  let b = Buffer.create (String.length symbol) and n = String.length from in
  let rec go i =
    if i >= String.length symbol then ()
    else if
      n > 0
      && i + n <= String.length symbol
      && String.sub symbol i n = from
      && (i = 0 || not (Name.is_tag_char symbol.[i - 1]))
    then begin
      Buffer.add_string b into;
      go (i + n)
    end
    else begin
      Buffer.add_char b symbol.[i];
      go (i + 1)
    end
  in
  go 0;
  Buffer.contents b
