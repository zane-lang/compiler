(* A package's `package.coda` (spec packages.md §2.8): the targets the package
   runs on, in its `targets` list, and its build settings, one per row of its
   tables `package`, `link` and `c`, each for the targets a pattern matches.
   The file lives in the package's directory, so `zanec` reads it from each
   `--package` directory itself (docs/design/ffi.md ffi-F5).

   Every path a row names stays inside the package's directory, and a
   `source` pattern that applies to the build matches some file. A problem
   with a row is reported against the file, naming the row by its table and
   its number, counted from one below the header. *)

type setting = Source | Include | Define | Archive | System | Extension

type row = { number : int; setting : setting; value : string }

let file_name = "package.coda"

let setting_names =
  [ ("source", Source); ("include", Include); ("define", Define); ("archive", Archive); ("system", System);
    ("extension", Extension) ]

(* Whether [text] matches [pattern], in which `*` matches any run of
   characters and every other character itself. *)
let glob_matches pattern text =
  let np = String.length pattern and nt = String.length text in
  (* The classic two-pointer match, backtracking to the last `*`. *)
  let rec go p t star mark =
    if t < nt then
      if p < np && pattern.[p] = '*' then go (p + 1) t (Some p) t
      else if p < np && pattern.[p] = text.[t] then go (p + 1) (t + 1) star mark
      else match star with Some s -> go (s + 1) (mark + 1) star (mark + 1) | None -> false
    else
      let rec rest p = p = np || (pattern.[p] = '*' && rest (p + 1)) in
      rest p
  in
  go 0 0 None 0

(* The macros the fixed flags of every C compilation set or rely on (spec
   ffi.md §2.2, docs/design/ffi.md ffi-F2): a `define` of one would undo them. *)
let fixed_macros =
  [ "__FAST_MATH__"; "__FINITE_MATH_ONLY__"; "__STDC__"; "__STDC_VERSION__"; "__STDC_HOSTED__"; "__NO_MATH_ERRNO__"; "__ROUNDING_MATH__" ]

let is_identifier name =
  name <> ""
  && (match name.[0] with 'a' .. 'z' | 'A' .. 'Z' | '_' -> true | _ -> false)
  && String.for_all (function 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' -> true | _ -> false) name

(* The sections a COFF compiler, linker and C library group themselves:
   `.text$name` for a function of its own, `.CRT$XCU` for a constructor,
   `.idata$N` for an import library's tables, `.debug$S` for CodeView, and
   the control-flow guard's tables. *)
let coff_standard =
  [ ".text"; ".data"; ".rdata"; ".bss"; ".xdata"; ".pdata"; ".tls"; ".CRT"; ".idata"; ".debug"; ".gfids"; ".giats"; ".gljmp"; ".gehcont" ]

(* Whether the section [name], as C's `section` attribute names it, is a
   linker set, which the linker gathers by its name from every object
   into one range C can reach (spec ffi.md §2.5), in the form of the build's
   object format, COFF when [coff]:
   - a Mach-O section, `SEGMENT,section`, either of whose names lacks the
     `__` Apple's own segments and sections take, since the linker gathers
     any section by name and names its range
     `section$start$SEGMENT$section`;
   - a COFF grouped section, `name$suffix`, which the linker gathers under
     `name`, ordered by suffix, unless `name` is a section the compiler or
     the C library groups itself ([coff_standard]). C reaches no range of a
     section without a `$`, so none is a linker set;
   - an ELF section named as a C identifier, whose range the linker names
     `__start_` and `__stop_` it. A `$` in an ELF name groups nothing: Rust
     writes it in a section named after a mangled function. *)
let is_linker_set ~coff name =
  match String.index_opt name ',' with
  | Some i ->
      let segment = String.sub name 0 i and section = String.sub name (i + 1) (String.length name - i - 1) in
      not (String.starts_with ~prefix:"__" segment && String.starts_with ~prefix:"__" section)
  | None -> (
      match String.index_opt name '$' with
      | Some i when coff -> not (List.mem (String.sub name 0 i) coff_standard)
      | Some _ -> false
      | None -> (not coff) && is_identifier name)

(* A `define` row's value: `NAME` or `NAME=VALUE`. *)
let define_problem value =
  let name = match String.index_opt value '=' with Some i -> String.sub value 0 i | None -> value in
  if not (is_identifier name) then
    Some (Printf.sprintf "`%s` is not a macro definition: write `NAME` or `NAME=VALUE`" value)
  else if List.mem name fixed_macros then
    Some (Printf.sprintf "`%s` is set by the flags every C source is compiled with, and cannot be defined" name)
  else None

(* A path relative to the package's directory, as its parts, or why it is
   not one: an absolute path, or one whose `..` leaves the directory. *)
let relative_parts path =
  if path = "" then Error "an empty path names nothing"
  else if (not (Filename.is_relative path)) || (String.length path >= 2 && path.[1] = ':') then
    Error (Printf.sprintf "`%s` is absolute; a path stays inside the package's directory" path)
  else
    let parts = String.split_on_char '/' path |> List.concat_map (String.split_on_char '\\') in
    let rec walk depth kept = function
      | [] -> Ok (List.rev kept)
      | ("" | ".") :: rest -> walk depth kept rest
      | ".." :: rest ->
          if depth = 0 then Error (Printf.sprintf "`%s` leaves the package's directory" path)
          else walk (depth - 1) (List.tl kept) rest
      | part :: rest -> walk (depth + 1) (part :: kept) rest
    in
    walk 0 [] parts

(* An `archive` row's archive that is downloaded (spec ffi.md §2.4): its URL
   without the fragment, and the SHA-256 the fragment gives, in lower case. *)
type download = { url : string; sha256 : string }

(* The download that [value], an `archive` row's value, names, or why it
   names none; [None] when it is a path. A value holding `://` is a URL,
   whatever its scheme. *)
let download value =
  let scheme = "https://" and marker = "#sha256=" in
  let holds part =
    let n = String.length part in
    let rec from i = i + n <= String.length value && (String.sub value i n = part || from (i + 1)) in
    from 0
  in
  let refused why = Some (Error (Printf.sprintf "`%s` %s" value why)) in
  let after n = String.sub value n (String.length value - n) in
  if not (holds "://") then None
  else if not (String.starts_with ~prefix:scheme value) then
    refused "is not an HTTPS URL; an archive is downloaded from a URL that starts with `https://`"
  else if String.exists (function '\000' .. ' ' | '\127' -> true | _ -> false) value then
    refused "holds a space or a control character, which a URL writes as `%` and two hexadecimal digits"
  else if (match after (String.length scheme) with "" -> true | rest -> List.mem rest.[0] [ '/'; '?'; '#'; ':'; '@' ]) then
    refused "names no host"
  else
    let hex = function '0' .. '9' | 'a' .. 'f' | 'A' .. 'F' -> true | _ -> false in
    let start = Option.value ~default:(String.length value) (String.index_opt value '#') in
    let fragment = after start in
    let digits = String.length marker in
    (* Coda reads an unquoted `#` as the start of a comment, so a URL written
       without quotes arrives here without its fragment. *)
    if fragment = "" then
      refused
        "gives no SHA-256: write `#sha256=` and the archive's 64 hexadecimal digits after the URL, and quote the whole value, since an unquoted `#` starts a comment"
    else if
      String.starts_with ~prefix:marker fragment
      && String.length fragment = digits + 64
      && String.for_all hex (after (start + digits))
    then Some (Ok { url = String.sub value 0 start; sha256 = String.lowercase_ascii (after (start + digits)) })
    else refused "does not end in the archive's SHA-256, which is `#sha256=` and 64 hexadecimal digits"

(* The target of a WebAssembly app (spec packages.md §2.7), a component with a
   32-bit memory, and the triple that LLVM compiles it for, whose pointers
   have the 8 bytes that every layout gives them (docs/design/lowering.md §7).
   Only the compiler uses the triple: no command or `package.coda` may. *)
let wasm32 = "wasm32"

let wasm32_triple = "wasm64-unknown-emscripten"

(* The triple that LLVM compiles [target] for. *)
let compiled_triple target = if target = wasm32 then wasm32_triple else target

(* The spelling of [triple] that a command and a `package.coda` use. *)
let shown_target triple = if triple = wasm32_triple then wasm32 else triple

(* Why [target], as a command or a `targets` list writes it, names no target:
   `wasm32` is the one WebAssembly target. Any other unknown name is left for
   LLVM to refuse. *)
let target_problem target =
  if String.starts_with ~prefix:"wasm" target && target <> wasm32 then
    Some (Printf.sprintf "`%s` is not a target; the target of a WebAssembly app is `%s`" target wasm32)
  else None

(* The table of the file that holds the rows of a setting. *)
let table_of = function Extension -> "package" | Archive | System -> "link" | Source | Include | Define -> "c"

let tables = [ "package"; "link"; "c" ]

let problem path ~table number message = Diagnostic.in_file path (Printf.sprintf "row %d of `%s`: %s" number table message)

(* A row as the file holds it, under the name of its table. *)
type written = { table : string; number : int; name : string; value : string; target : string }

(* The rows of the file's tables, each table's in the order they are
   written, or the problems with the file as a whole. *)
let rows_of doc path =
  let root = Coda.root doc in
  let parts = List.init (Coda.map_len doc root) (Coda.map_key_at doc root) in
  let in_file message = Diagnostic.in_file path message in
  let unknown =
    List.filter (fun k -> k <> "targets" && not (List.mem k tables)) parts
    |> List.map (fun k ->
           in_file
             (Printf.sprintf "`%s` is not a part of `package.coda`, which holds the list `targets` and the tables `package`, `link` and `c`" k))
  in
  let rows name =
    match Coda.map_get doc root name with
    | None -> Ok []
    | Some table when Coda.node_kind doc table <> Coda.NodeTable ->
        Error (in_file (Printf.sprintf "`%s` is a table whose header is `setting value target`" name))
    | Some table ->
        let columns = List.init (Coda.table_col_count doc table) (Coda.table_col_name doc table) in
        if columns <> [ "setting"; "value"; "target" ] then
          Error
            (in_file (Printf.sprintf "the `%s` table's header is `%s`; it is `setting value target`" name (String.concat " " columns)))
        else
          Ok
            (List.init (Coda.table_row_count doc table) (fun i ->
                 let get = Coda.row_get doc (Coda.table_row_at doc table i) in
                 { table = name; number = i + 1; name = get "setting"; value = get "value"; target = get "target" }))
  in
  let results = List.map rows tables in
  let problems = List.filter_map (function Error p -> Some p | Ok _ -> None) results @ unknown in
  if parts = [] then Error [ in_file "`package.coda` holds neither the list `targets` nor a table of settings" ]
  else if problems <> [] then Error problems
  else Ok (List.concat_map (function Ok rows -> rows | Error _ -> []) results)

(* A row checked on its own, before its target is considered. *)
let checked path { table; number; name; value; target } =
  let problem = problem path ~table number in
  let listed table = List.filter_map (fun (n, s) -> if table_of s = table then Some (Printf.sprintf "`%s`" n) else None) setting_names in
  match List.assoc_opt name setting_names with
  | Some setting when table_of setting <> table ->
      Error (problem (Printf.sprintf "`%s` is a setting of the table `%s`; write the row there" name (table_of setting)))
  | None ->
      Error
        (problem
           (match listed table with
           | [ one ] -> Printf.sprintf "`%s` is not a setting; the setting of `%s` is %s" name table one
           | several -> Printf.sprintf "`%s` is not a setting; the settings of `%s` are %s" name table (String.concat ", " several)))
  | Some setting -> (
      let check =
        match setting with
        | Source | Include -> Result.map (fun _ -> ()) (relative_parts value)
        | Archive -> (
            match download value with
            | Some download -> Result.map (fun _ -> ()) download
            | None -> Result.map (fun _ -> ()) (relative_parts value))
        | Define -> ( match define_problem value with Some why -> Error why | None -> Ok ())
        | System ->
            if value <> "" && String.for_all (function ' ' | '\t' | '/' | '\\' -> false | _ -> true) value then Ok ()
            else Error (Printf.sprintf "`%s` is not a library name" value)
        | Extension ->
            if
              value <> ""
              && value.[0] <> '.'
              && String.for_all (function 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '.' | '_' | '-' -> true | _ -> false) value
            then Ok ()
            else
              Error
                (Printf.sprintf
                   "`%s` is not a file extension: write letters, digits, `.`, `_` and `-`, without a dot at the start, as in `clap`" value)
      in
      match check with Ok () -> Ok (target, { number; setting; value }) | Error why -> Error (problem why))

(* The error Coda reported for the file, under the place the error points
   at. Its message starts with the file and position and goes on to draw
   the line, which the diagnostic draws itself. *)
let parse_problem path (e : Coda.error) =
  let first = match String.index_opt e.message '\n' with Some i -> String.sub e.message 0 i | None -> e.message in
  let marker = " error: " in
  let message =
    let n = String.length marker in
    let rec find i =
      if i + n > String.length first then first
      else if String.sub first i n = marker then String.sub first (i + n) (String.length first - i - n)
      else find (i + 1)
    in
    find 0
  in
  match Option.bind (Cache.read path) (fun text -> Location.position ~path text ~line:e.line ~column:e.col) with
  | Some p -> Diagnostic.error (Source.Span.of_loc (p, p)) message
  | None -> Diagnostic.in_file path message

(* What [read] makes of [dir]'s `package.coda`, or [none] when there is no such
   file. A `c.coda`, the file's earlier name, is an error: a build that passed
   over it would leave its settings out without a word. *)
let parsed_file dir ~none read =
  let path = Source.Files.in_directory dir file_name and earlier = Source.Files.in_directory dir "c.coda" in
  if Sys.file_exists earlier then
    Error
      [
        Diagnostic.in_file earlier
          "a package's settings are in `package.coda`: rename the file, and move its `extension` rows to a table `package` and its \
           `archive` and `system` rows to a table `link`";
      ]
  else if not (Sys.file_exists path) then Ok none
  else
    match Coda.parse_file path with
    | Error e -> Error [ parse_problem path e ]
    | Ok doc ->
        Fun.protect ~finally:(fun () -> Coda.free doc) (fun () -> read doc path)

(* Whether an entry of `targets` is a pattern over a triple. *)
let is_pattern entry = String.contains entry '*'

(* The targets that the package in [dir] runs on, as its `package.coda` lists them:
   each a target's name, or a pattern over a triple, which holds a `*`. A
   package that lists none runs on every target. *)
let targets dir =
  parsed_file dir ~none:[] @@ fun doc path ->
  match Coda.map_get doc (Coda.root doc) "targets" with
  | None -> Ok []
  | Some list when Coda.node_kind doc list <> Coda.NodeArray ->
      Error [ Diagnostic.in_file path "`targets` is a list of targets, one on each line" ]
  | Some list ->
      let nodes = List.init (Coda.array_len doc list) (Coda.array_get doc list) in
      if nodes = [] then Error [ Diagnostic.in_file path "`targets` lists no target; leave it out for a package that runs on every target" ]
      else if List.exists (fun n -> Coda.node_kind doc n <> Coda.NodeString || Coda.string_get doc n = "") nodes then
        Error [ Diagnostic.in_file path "each entry of `targets` is a target's name, such as `wasm32`, or a pattern, such as `*-linux-*`" ]
      else
        let entries = List.map (Coda.string_get doc) nodes in
        match List.filter_map (fun e -> if is_pattern e then None else target_problem e) entries with
        | [] -> Ok entries
        | problems -> Error (List.map (Diagnostic.in_file path) problems)

(* The rows of [dir]'s `package.coda` that apply to a build for [triple], in the
   order they are written: none when the package has no `package.coda`. *)
let read ~triple dir =
  let path = Source.Files.in_directory dir file_name and target_name = shown_target triple in
  let applying rows =
    let results = List.map (checked path) rows in
    match List.filter_map (function Error p -> Some p | Ok _ -> None) results with
    | [] ->
        Ok (List.filter_map (function Ok (target, row) when glob_matches target target_name -> Some row | _ -> None) results)
    | problems -> Error problems
  in
  parsed_file dir ~none:[] (fun doc path -> Result.bind (rows_of doc path) applying)

(* Whether [path] is a directory, or a file, as far as it can be read: an
   entry that cannot be, such as a dangling symlink, is neither. A file is
   one that opens, since Windows reads a dangling symlink as a file. *)
let is_dir path = try Sys.is_directory path with Sys_error _ -> false

let is_file path =
  try
    (not (Sys.is_directory path))
    &&
    (close_in (open_in_bin path);
     true)
  with Sys_error _ -> false

(* Every file of [dir] matching [pattern], each part of which is a `*`
   pattern over one directory's entries, as paths relative to [dir]. *)
let expand dir parts =
  let entries d = try Array.to_list (Sys.readdir d) |> List.sort compare with Sys_error _ -> [] in
  let rec go prefix = function
    | [] -> []
    | [ last ] ->
        entries (Source.Files.in_directory dir prefix)
        |> List.filter (glob_matches last)
        |> List.map (fun e -> if prefix = "" then e else Source.Files.in_directory prefix e)
        |> List.filter (fun p -> is_file (Source.Files.in_directory dir p))
    | part :: rest ->
        entries (Source.Files.in_directory dir prefix)
        |> List.filter (glob_matches part)
        |> List.map (fun e -> if prefix = "" then e else Source.Files.in_directory prefix e)
        |> List.filter (fun p -> is_dir (Source.Files.in_directory dir p))
        |> List.concat_map (fun p -> go p rest)
  in
  go "" parts

(* The package's C sources (spec ffi.md §2.1): the `.c` files directly in
   [dir], then those each `source` row's pattern matches, in the order the
   rows are written, each once. A file a pattern matches that is not a
   `.c` file is not a C source, and is skipped. A pattern that matches
   nothing is an error. *)
let sources dir rows =
  let path = Source.Files.in_directory dir file_name in
  let direct =
    (try Array.to_list (Sys.readdir dir) with Sys_error _ -> [])
    |> List.filter (fun f -> Filename.check_suffix f ".c" && is_file (Source.Files.in_directory dir f))
    |> List.sort compare
  in
  let listed row =
    match (row.setting, relative_parts row.value) with
    | Source, Ok parts -> (
        match expand dir parts with
        | [] -> Error (problem path ~table:(table_of row.setting) row.number (Printf.sprintf "`%s` matches no file" row.value))
        | found -> Ok (List.filter (fun f -> Filename.check_suffix f ".c") found))
    | _ -> Ok []
  in
  let results = List.map listed rows in
  let rec unique acc = function
    | [] -> List.rev acc
    | f :: rest -> unique (if List.mem f acc then acc else f :: acc) rest
  in
  match List.filter_map (function Error p -> Some p | Ok _ -> None) results with
  | [] -> Ok (unique [] (direct @ List.concat_map (function Ok fs -> fs | Error _ -> []) results))
  | problems -> Error problems

(* The package's interface headers (spec ffi.md §2.1): the `.h` files
   directly in [dir]. *)
let interface_headers dir =
  (try Array.to_list (Sys.readdir dir) with Sys_error _ -> [])
  |> List.filter (fun f -> Filename.check_suffix f ".h" && is_file (Source.Files.in_directory dir f))
  |> List.sort compare
