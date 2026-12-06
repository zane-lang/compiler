(* The C side of the map: the runtime's functions and structs, and the symbols
   each C or C++ stub file defines.

   A C file under a scanned directory is a stub file when dune built an object
   for it beside the OCaml library (`_build/default/lib/codegen/body_stubs.o`
   for `lib/codegen/body_stubs.cpp`). The tool reads the object's global text
   symbols with `llvm-nm`: an OCaml `external` names one of them, and the file
   that defines it often has another name. Recompiling a stub to read its
   calls would need the LLVM and clang flags dune passes it, and its calls go
   into those libraries, not into this project.

   Any other `.c` file is a part of the runtime, which dune joins into one
   source rather than compiling it alone. The tool compiles each part to LLVM
   IR (`clang -S -emit-llvm -g`) and reads from it every function the part
   defines, with its source line from the debug info; every function it calls
   or takes the address of; and every struct its code uses. A static inline
   function from a header is defined in each part that includes it, and is one
   node, placed in the header. *)

type func = {
  id : string;
  name : string;
  file : string;
  line : int;
  internal : bool;
  refs : string list;
  structs : string list;
}

type part = {
  functions : func list;
  struct_sites : (string, string * int) Hashtbl.t;
}

(* Runs [program] and returns its standard output, failing with its standard
   error when it exits non-zero: a map silently missing the runtime would hide
   the break CI is there to catch. *)
let run program args =
  let stdout_path = Filename.temp_file "code_map" ".out" in
  let stderr_path = Filename.temp_file "code_map" ".err" in
  let command =
    Filename.quote_command program args ~stdout:stdout_path ~stderr:stderr_path
  in
  let status = Sys.command command in
  let read path = Option.value (Units.read_file path) ~default:"" in
  let output = read stdout_path and errors = read stderr_path in
  Sys.remove stdout_path;
  Sys.remove stderr_path;
  if status <> 0 then failwith (Printf.sprintf "%s failed on %s:\n%s" program (String.concat " " args) errors);
  output

let is_ident_char = function
  | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' | '_' | '.' | '$' -> true
  | _ -> false

let ident_from s i =
  let j = ref i in
  while !j < String.length s && is_ident_char s.[!j] do incr j done;
  String.sub s i (!j - i)

(* Every identifier in [s] that follows [marker]: `@` names a function, and
   `%struct.` or `%union.` a struct. *)
let after_marker marker s =
  let n = String.length marker in
  let rec scan i acc =
    match String.index_from_opt s i marker.[0] with
    | Some k when k + n <= String.length s && String.sub s k n = marker ->
        scan (k + n) (ident_from s (k + n) :: acc)
    | Some k -> scan (k + 1) acc
    | None -> acc
  in
  scan 0 [] |> List.filter (fun name -> name <> "")

(* The text of the field [key] in a metadata line, `name: "zane_list"` or
   `file: !26`, without its quotes. *)
let field key line =
  let marker = key ^ ": " in
  let n = String.length marker in
  let rec find i =
    if i + n > String.length line then None
    else if String.sub line i n = marker then Some (i + n)
    else find (i + 1)
  in
  Option.map
    (fun start ->
      if line.[start] = '"' then
        String.sub line (start + 1) (String.index_from line (start + 1) '"' - start - 1)
      else
        let stop = ref start in
        while !stop < String.length line && line.[!stop] <> ',' && line.[!stop] <> ')' do incr stop done;
        String.sub line start (!stop - start))
    (find 0)

let metadata lines =
  let table = Hashtbl.create 512 in
  List.iter
    (fun line ->
      match String.index_opt line '=' with
      | Some k when String.length line > 1 && line.[0] = '!' && line.[1] <> '{' ->
          Hashtbl.replace table (String.trim (String.sub line 0 k)) line
      | _ -> ())
    lines;
  table

(* [path] without `.` segments and with each `..` applied, so the file a
   debug-info entry names compares equal to the repository path. *)
let normalize path =
  let step acc segment =
    match (segment, acc) with
    | ".", _ -> acc
    | "..", _ :: rest when rest <> [] -> rest
    | _ -> segment :: acc
  in
  String.split_on_char '/' path |> List.fold_left step [] |> List.rev |> String.concat "/"

let in_scan scan file =
  List.exists (fun dir -> String.starts_with ~prefix:(dir ^ "/") file) scan

(* The repository path of [path], when it is a file under a scanned
   directory; a system header, or one in the pixi environment, is not. *)
let relative ~root_abs ~scan path =
  let prefix = root_abs ^ "/" in
  let path = normalize path in
  let n = String.length prefix in
  if String.length path >= n && String.sub path 0 n = prefix then
    let file = String.sub path n (String.length path - n) in
    if in_scan scan file then Some file else None
  else None

(* The repository path of the file a `file: !N` field points to, or [None]
   for a system header. *)
let file_of ~root_abs ~scan meta line =
  let ( let* ) = Option.bind in
  let* file_ref = field "file" line in
  let* file_line = Hashtbl.find_opt meta file_ref in
  let* filename = field "filename" file_line in
  let directory = Option.value (field "directory" file_line) ~default:root_abs in
  let path = if Filename.is_relative filename then Units.join directory filename else filename in
  relative ~root_abs ~scan path

let site ~root_abs ~scan meta line =
  let lnum = Option.fold (field "line" line) ~none:0 ~some:int_of_string in
  Option.map (fun file -> (file, lnum)) (file_of ~root_abs ~scan meta line)

(* Where each struct is defined. A typedef names a struct as well (an
   anonymous `typedef struct { ... } zane_list` shows in IR as
   `%struct.zane_list`), but where a struct has both a typedef and a full
   definition, the definition is the site: `zane.h` declares `typedef struct
   zane_mark zane_mark;` and `zane_internal.h` defines its fields. *)
let struct_sites ~root_abs ~scan meta =
  let sites = Hashtbl.create 64 in
  let has tag line = Units.contains ~sub:tag line in
  let record ~definition line =
    let declared = not (has "DIFlagFwdDecl" line) in
    match field "name" line with
    | Some name when declared && (definition || not (Hashtbl.mem sites name)) ->
        Option.iter (fun s -> Hashtbl.replace sites name s) (site ~root_abs ~scan meta line)
    | _ -> ()
  in
  let entries = Hashtbl.fold (fun _ line acc -> line :: acc) meta [] in
  List.iter (fun line -> if has "DW_TAG_typedef" line then record ~definition:false line) entries;
  List.iter
    (fun line ->
      if has "DW_TAG_structure_type" line || has "DW_TAG_union_type" line then
        record ~definition:true line)
    entries;
  sites

let define_name line =
  match String.index_opt line '@' with
  | Some k -> ident_from line (k + 1)
  | None -> ""

let dbg_ref line =
  match String.rindex_opt line '!' with
  | Some k when Units.contains ~sub:"!dbg" line -> Some (String.sub line k (String.length line - k - 2))
  | _ -> None

(* One function: its `define` line, then its body up to the closing `}`. *)
let read_function ~root_abs ~scan meta define body =
  let name = define_name define in
  let ( let* ) = Option.bind in
  let* dbg = dbg_ref define in
  let* sub_line = Hashtbl.find_opt meta (String.trim dbg) in
  let* file, line = site ~root_abs ~scan meta sub_line in
  let text = String.concat "\n" body in
  Some
    {
      id = file ^ "#f:" ^ name;
      name;
      file;
      line;
      internal = Units.contains ~sub:" internal " define;
      refs = after_marker "@" text;
      structs = after_marker "%struct." text @ after_marker "%union." text;
    }

let starts_with prefix s =
  String.length s >= String.length prefix && String.sub s 0 (String.length prefix) = prefix

let rec functions ~root_abs ~scan meta acc = function
  | [] -> List.rev acc
  | line :: rest when starts_with "define " line ->
      let rec body acc = function
        | "}" :: rest -> (List.rev acc, rest)
        | l :: rest -> body (l :: acc) rest
        | [] -> (List.rev acc, [])
      in
      let lines, rest = body [] rest in
      let found = read_function ~root_abs ~scan meta line lines in
      functions ~root_abs ~scan meta (Option.fold found ~none:acc ~some:(fun f -> f :: acc)) rest
  | _ :: rest -> functions ~root_abs ~scan meta acc rest

let read_part ~root ~root_abs ~scan file =
  let path = if root = "." then file else Units.join root file in
  (* The runtime's tests include its headers, which their dune rules find
     with `-I runtime`; the runtime parts find them beside themselves. *)
  let runtime = Units.join root "runtime" in
  let ir =
    run "clang"
      [ "-S"; "-emit-llvm"; "-g"; "-O0"; "-w"; "-I"; Filename.dirname path; "-I"; runtime; "-o"; "-"; path ]
  in
  let lines = String.split_on_char '\n' ir in
  let meta = metadata lines in
  { functions = functions ~root_abs ~scan meta [] lines; struct_sites = struct_sites ~root_abs ~scan meta }

(* The fields of an `llvm-nm -P` line, split on any run of spaces or tabs. *)
let fields line =
  String.map (function '\t' -> ' ' | c -> c) line
  |> String.split_on_char ' '
  |> List.filter (fun field -> field <> "")

let stub_symbols object_path =
  run "llvm-nm" [ "-P"; "--defined-only"; object_path ]
  |> String.split_on_char '\n'
  |> List.filter_map (fun line ->
         match fields line with
         | name :: "T" :: _ when not (starts_with "_Z" name) -> Some name
         | _ -> None)

(* Whether [line] names [name] as a whole identifier followed by `(`, so
   `twice_fixture_add(` does not count as naming `fixture_add`. *)
let names_call line name =
  let sub = name ^ "(" in
  let n = String.length sub in
  let rec from i =
    i + n <= String.length line
    && ((String.sub line i n = sub && (i = 0 || not (is_ident_char line.[i - 1]))) || from (i + 1))
  in
  from 0

(* nm gives no line, so the stub's node points at the first line of its file
   that starts in the first column, names the stub followed by `(`, and does
   not end in `;`: its definition in the stub files' style. A call is
   indented, and a declaration ends in `;`. *)
let definition_line text name =
  let lines = String.split_on_char '\n' text in
  let defines line =
    line <> ""
    && line.[0] <> ' '
    && line.[0] <> '\t'
    && names_call line name
    && not (String.ends_with ~suffix:";" (String.trim line))
  in
  let rec find i = function
    | [] -> 0
    | line :: rest -> if defines line then i else find (i + 1) rest
  in
  find 1 lines

let c_source file =
  Filename.check_suffix file ".c" || Filename.check_suffix file ".cpp"

(* Skips `fixtures` directories as Units.walk does: an FFI fixture's C needs
   its package's headers, and a rejection fixture does not compile at all. *)
let rec c_files ~root relative =
  let dir = Units.join root relative in
  Units.sorted_entries dir
  |> List.concat_map (fun entry ->
         let path = Units.join relative entry in
         if entry.[0] = '.' || entry = "_build" || entry = "fixtures" then []
         else if Sys.is_directory (Units.join root path) then c_files ~root path
         else if c_source entry && not (Units.generated_header (Units.join root path)) then [ path ]
         else [])

type found = {
  stubs : (string, string) Hashtbl.t;
  exports : (string, string) Hashtbl.t;
}

let file_node graph file ~kind =
  let library = Filename.dirname file in
  Graph.add_node graph
    { id = library; kind = "library"; name = library; parent = None; file = Some library; line = 0 };
  Graph.add_node graph
    { id = file; kind; name = Filename.basename file; parent = Some library; file = Some file; line = 1 }

let add_stub graph ~root found file symbols =
  file_node graph file ~kind:"stubs";
  let text = Option.value (Units.read_file (Units.join root file)) ~default:"" in
  List.iter
    (fun name ->
      let id = file ^ "#f:" ^ name in
      Graph.add_node graph
        { id; kind = "stub"; name; parent = Some file; file = Some file; line = definition_line text name };
      Hashtbl.replace found.stubs name id)
    symbols

let add_function graph found f =
  file_node graph f.file ~kind:"c-file";
  Graph.add_node graph
    { id = f.id; kind = "c-function"; name = f.name; parent = Some f.file; file = Some f.file; line = f.line };
  if not f.internal then Hashtbl.replace found.exports f.name f.id

let add_struct graph name (file, line) =
  file_node graph file ~kind:"c-file";
  Graph.add_node graph
    { id = file ^ "#s:" ^ name; kind = "struct"; name; parent = Some file; file = Some file; line }

(* A referenced symbol resolves first to a function of the same part, which is
   how a part calls its static functions, and then to an exported function of
   any part. *)
let add_part_edges graph found part =
  let own = Hashtbl.create 64 in
  List.iter (fun f -> Hashtbl.replace own f.name f.id) part.functions;
  let callee name =
    match Hashtbl.find_opt own name with Some id -> Some id | None -> Hashtbl.find_opt found.exports name
  in
  let struct_id name =
    Option.map (fun (file, _) -> file ^ "#s:" ^ name) (Hashtbl.find_opt part.struct_sites name)
  in
  List.iter
    (fun f ->
      let edge kind target = Option.iter (fun into -> Graph.add_edge graph ~kind ~from:f.id ~into) target in
      List.iter (fun name -> edge "calls" (callee name)) f.refs;
      List.iter (fun name -> edge "struct" (struct_id name)) f.structs)
    part.functions

let extract graph ~root ~build scan =
  let root_abs = if Filename.is_relative root then Units.join (Sys.getcwd ()) root else root in
  let root_abs = Unix.realpath root_abs in
  let found = { stubs = Hashtbl.create 64; exports = Hashtbl.create 256 } in
  let files =
    List.concat_map
      (fun dir -> if Sys.file_exists (Units.join root dir) then c_files ~root dir else [])
      scan
  in
  let object_of file = Units.join build (Filename.remove_extension file ^ ".o") in
  let stubs, parts = List.partition (fun file -> Sys.file_exists (object_of file)) files in
  List.iter (fun file -> add_stub graph ~root found file (stub_symbols (object_of file))) stubs;
  let parts =
    List.filter (fun file -> Filename.check_suffix file ".c") parts
    |> List.map (read_part ~root ~root_abs ~scan)
  in
  List.iter
    (fun part ->
      List.iter (add_function graph found) part.functions;
      Hashtbl.iter
        (fun name s -> if List.exists (fun f -> List.mem name f.structs) part.functions then add_struct graph name s)
        part.struct_sites)
    parts;
  List.iter (add_part_edges graph found) parts;
  found

(* Connects the two sides: an `external` to the stub that defines one of its
   symbols, and a string literal to the runtime function it names. *)
let connect graph found (ocaml : Ocaml_items.found) =
  List.iter
    (fun (owner, symbols) ->
      List.iter
        (fun symbol ->
          Option.iter
            (fun into -> Graph.add_edge graph ~kind:"external" ~from:owner ~into)
            (Hashtbl.find_opt found.stubs symbol))
        symbols)
    ocaml.externals;
  List.iter
    (fun (owner, literal) ->
      Option.iter
        (fun into -> Graph.add_edge graph ~kind:"emits" ~from:owner ~into)
        (Hashtbl.find_opt found.exports literal))
    ocaml.literals
