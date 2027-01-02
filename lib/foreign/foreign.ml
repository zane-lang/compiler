(* The C interface's front half (docs/design/ffi.md §1): each package's
   `package.coda`, and its C sources compiled for the build's target by the
   linked clang. *)

module Cite = Diagnostic.Cite

module Settings = Settings
module Probe = Probe
module Clang = Clang
module Compile = Compile
module Interface = C_interface
module Glue = Glue
module Objects = Objects
module Hashes = Hashes

(* A C source whose module holds assembly, emitted as an object of its own
   (docs/design/ffi.md ffi-F9): its module, the object, and what the object
   holds. *)
type assembled = { source : Compile.source; object_ : string; contents : Objects.contents }

(* An `archive` row's static library (docs/design/ffi.md ffi-F4): its path, a
   hash of its bytes, its members, each its name and its bytes, what they
   hold between them, and the names each member's linker directives name. *)
type archive = {
  path : string;
  digest : string;
  members : (string * string) list Lazy.t;
  held : Objects.contents;
  directed : (string * string list) list;
}

(* A `system` row's library: the row's number, the name it gives, and
   whether that is one of the target's frameworks (spec ffi.md §2.4). *)
type library = { number : int; name : string; framework : bool }

(* The libraries the `system` rows of [rows] name, in the order they are
   written, [frameworks] being the target's. *)
let libraries ~frameworks rows =
  List.filter_map
    (fun (row : Settings.row) ->
      if row.setting = Settings.System then
        Some { number = row.number; name = row.value; framework = List.mem row.value frameworks }
      else None)
    rows

(* What a package's C build is: the rows of its `package.coda` that apply to the
   build, its interface headers and what they declare, its C sources
   compiled, those holding assembly apart, its archives read, and the system
   libraries it links. *)
type package = {
  dir : string;
  rows : Settings.row list;
  headers : string list;
  interface : C_interface.t;
  sources : Compile.source list;
  assembled : assembled list;
  archives : archive list;
  libraries : library list;
  (* What each interface header declares, in the order they are read, and
     what compiling the package's glue needs: the build's target, the flags its sources were
     compiled with, the directories they map, and the cache. *)
  tables : (string * C_interface.t) list;
  (* The warnings compiling the interface headers alone gave, which a
     header no source includes gives nowhere else. *)
  header_warnings : Clang.problem list;
  triple : string;
  flags : string list;
  maps : (string * string) list;
  cache : string option;
  (* The headers, sources and archives the C was read from. *)
  read : string list;
}

type failure = Compile.failure = { diagnostics : Diagnostic.t list; sources : Source.Files.t }

(* The triple a build for [target] compiles C for, as LLVM normalizes it:
   the host's when [None], as a host build's is (Codegen's
   Build.host_triple): MinGW's on Windows, not clang's default MSVC one, and
   elsewhere clang's default as a build naming the target spells it, read
   as Build.spelled_as_target reads it: conda-forge's `conda` vendor as
   `unknown`, and its `arm64-apple-darwin20.0.0` as `aarch64-macos`. An
   Apple system's vendor is `apple` even where the target leaves it out, as
   `aarch64-macos` does, so a `package.coda` row for `*-apple-*` applies to it. *)
let triple target =
  let host () =
    if Sys.win32 then "x86_64-windows-gnu"
    else
      let default = Clang.host_triple () in
      match String.split_on_char '-' default with
      | arch :: "conda" :: rest -> String.concat "-" (arch :: "unknown" :: rest)
      | arch :: "apple" :: os :: _ when String.starts_with ~prefix:"darwin" os || String.starts_with ~prefix:"macos" os ->
          (if arch = "arm64" then "aarch64" else arch) ^ "-macos"
      | _ -> default
  in
  let normal = Clang.normalize (match target with Some t -> Settings.compiled_triple t | None -> host ()) in
  match String.split_on_char '-' normal with
  | arch :: "unknown" :: system when Clang.is_apple normal -> String.concat "-" (arch :: "apple" :: system)
  | _ -> normal

let rec remove path =
  if Sys.is_directory path then begin
    Array.iter (fun e -> remove (Filename.concat path e)) (Sys.readdir path);
    Sys.rmdir path
  end
  else Sys.remove path

(* A directory of its own for a build's probe and, without a cache, its
   headers, which compiling the glue reads after the sources are compiled:
   removed when the process exits. *)
let work_dir () =
  let dir = Filename.temp_dir "zane-c-" "" in
  at_exit (fun () -> try remove dir with Sys_error _ -> ());
  dir

let combine results =
  let failures = List.filter_map (function Error f -> Some f | Ok _ -> None) results in
  if failures = [] then Ok (List.filter_map (function Ok v -> Some v | Error _ -> None) results)
  else
    Error
      {
        diagnostics = List.concat_map (fun (f : failure) -> f.diagnostics) failures;
        sources = List.concat_map (fun (f : failure) -> f.sources) failures;
      }

(* Both results as one: the second's value, or every problem either had. *)
let both a b =
  match (a, b) with
  | Ok a, Ok b -> Ok (a, b)
  | Error e, Ok _ | Ok _, Error e -> Error e
  | Error a, Error b -> Error { diagnostics = a.diagnostics @ b.diagnostics; sources = a.sources @ b.sources }

(* [dir]'s `package.coda`, the rows that apply to a build for [triple]. *)
let read_settings ~triple dir =
  let coda = Source.Files.in_directory dir Settings.file_name in
  let sources () = match Cache.read coda with Some text -> [ (coda, text) ] | None -> [] in
  Settings.read ~triple dir
  |> Result.map_error (fun diagnostics -> { diagnostics; sources = sources () })
  |> Result.map (fun rows -> (dir, rows))

let with_sources (dir, rows) =
  Settings.sources dir rows
  |> Result.map_error (fun diagnostics -> { diagnostics; sources = [] })
  |> Result.map (fun sources -> (dir, rows, sources))

(* A section the linker gathers by its name into a range that C reaches,
   a linker set in its object format's form (Settings.is_linker_set, spec
   ffi.md §2.5). Its name is not renamed, so two versions
   of a package would share it, and the compiler rejects a module that
   places a global in one (docs/design/ffi.md ffi-F9). [file] is what the diagnostic
   names: the source, or the interface header a glue file includes. *)
let linker_sets ~triple ~file (source : Compile.source) =
  let coff = Clang.is_coff triple in
  match
    List.filter (fun (_, section) -> Settings.is_linker_set ~coff section) (Clang.sections source.Compile.bitcode)
  with
  | [] -> Ok source
  | placed ->
      Error
        {
          diagnostics =
            List.map
              (fun (global, section) ->
                Diagnostic.in_file file
                  (Cite.spec "ffi.md" [ "2.5" ] @@ Printf.sprintf
                     "`%s` is placed in the section `%s`, a linker set, which the package would share with every other version of it, since a section is gathered by its name"
                     global section))
              placed;
          sources = [];
        }

(* A glue module holding assembly, which can name a symbol no global value
   stands for (docs/design/ffi.md ffi-F9). The glue's module is linked into the
   package's, which is renamed by its global values, so assembly that
   reaches it through an interface header would keep a symbol name another
   version of the package shares. *)
let assembly ~header (source : Compile.source) =
  if Clang.has_assembly source.Compile.bitcode then
    Error
      {
        diagnostics =
          [
            Diagnostic.in_file header
              (Cite.design "ffi.md" "ffi-F9" "this interface header holds assembly, which the glue that includes it cannot rename, \
               since the glue is linked into the package's C module; move the assembly into a C \
               source, which is assembled as an object of its own");
          ];
        sources = [];
      }
  else Ok source

(* The sections of an object whose names are linker sets, each rejected as
   a module's are ([linker_sets]): [what] names the construct that places
   a section in the object, and [file] is the file the diagnostic names. *)
let object_linker_sets ~triple ~file ~what (contents : Objects.contents) =
  let coff = Clang.is_coff triple in
  match List.sort_uniq compare (List.filter (Settings.is_linker_set ~coff) contents.Objects.sections) with
  | [] -> Ok contents
  | placed ->
      Error
        {
          diagnostics =
            List.map
              (fun section ->
                Diagnostic.in_file file
                  (Cite.spec "ffi.md" [ "2.5" ] @@ Printf.sprintf
                     "%s places something in the section `%s`, a linker set, which the package would share with every other version of it, since a section is gathered by its name"
                     what section))
              placed;
          sources = [];
        }

(* An object holding a symbol renaming cannot reach, refused, [what]
   describing the object: a Mach-O global without the `_` every C name
   takes there, which has no C name to rename it by, so two versions of the
   package would define it twice. *)
let unreachable_symbols ~file ~what (contents : Objects.contents) =
  match List.sort_uniq compare contents.Objects.unprefixed with
  | [] -> Ok contents
  | unprefixed ->
      Error
        {
          diagnostics =
            List.map
              (fun name ->
                Diagnostic.in_file file
                  (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
                     "%s defines the global symbol `%s` without the `_` a C name takes on this target, as an `__asm__` label or assembly can, which renaming the package's symbols cannot reach, so two versions of the package would both define it"
                     what name))
              unprefixed;
          sources = [];
        }

(* [compiled], C sources or glue modules, [assembled] and [archives] refused
   when a linker directive one of them holds names a symbol of [renamed], the C names the package renames,
   whichever of its modules or objects defines it: renaming rewrites an
   object's symbol table, not its directives, so a directive would still
   request the old name from the link. *)
let directed_renamed ~renamed compiled assembled archives =
  let table = Hashtbl.create 64 in
  List.iter (fun n -> Hashtbl.replace table n ()) renamed;
  let problem file what name =
    Diagnostic.in_file file
      (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
         "%s names `%s` in a linker directive, such as the export `__declspec(dllexport)` writes, which renaming the package's symbols cannot reach, so the link would ask for the old name"
         what name)
  in
  let check file what directed =
    List.map (problem file what) (List.sort_uniq compare (List.filter (Hashtbl.mem table) directed))
  in
  match
    List.concat_map
      (fun (file, (s : Compile.source)) ->
        check file "this C" (Objects.directive_names (Clang.directives s.bitcode)))
      compiled
    @ List.concat_map
      (fun a -> check a.source.Compile.path "the object this C is assembled into" a.contents.Objects.directed)
      assembled
    @ List.concat_map
        (fun a ->
          List.concat_map
            (fun (name, directed) -> check a.path (Printf.sprintf "the member `%s`" name) directed)
            a.directed)
        archives
  with
  | [] -> Ok ()
  | diagnostics -> Error { diagnostics; sources = [] }

(* The C names [sources], [assembled] and [archives] define, each of which
   the package renames. *)
let defined_names (sources : Compile.source list) assembled archives =
  List.concat_map (fun (s : Compile.source) -> fst (Clang.definitions s.bitcode)) sources
  @ List.concat_map (fun a -> a.contents.Objects.defined) assembled
  @ List.concat_map (fun a -> a.held.Objects.defined) archives

let refused file message = Error { diagnostics = [ Diagnostic.in_file file message ]; sources = [] }

(* [source], whose module holds assembly, emitted for [triple] and [cpu] as
   an object of its own and read (docs/design/ffi.md ffi-F9), from [cache]'s
   when it holds it. *)
let assemble ?cache ~triple ~cpu (source : Compile.source) =
  let ( let* ) = Result.bind in
  let file = source.Compile.path in
  let* object_ =
    match Objects.emit ?cache ~triple ~cpu ~key:source.Compile.key source.Compile.bitcode with
    | Ok object_ -> Ok object_
    | Error why -> refused file ("this C holds assembly, which could not be assembled: " ^ why)
  in
  let* contents =
    match Objects.read object_ with
    | Ok contents -> Ok contents
    | Error why ->
        Diagnostic.bug (Printf.sprintf "the object %s was assembled into does not read back: %s" file why)
  in
  let what = "the object this C is assembled into" in
  let* contents = object_linker_sets ~triple ~file ~what contents in
  let* contents = unreachable_symbols ~file ~what contents in
  Ok { source; object_; contents }

(* The file an `archive` row of [dir]'s names and its bytes. A downloaded
   archive's file is in [archives], the directory where `zane` keeps each
   under its SHA-256, and its bytes must have that hash (spec ffi.md
   §2.4). *)
let archive_file ?archives dir (row : Settings.row) =
  let read path =
    match Cache.read path with
    | Some bytes -> Ok (path, bytes)
    | None -> Error (Printf.sprintf "`%s` cannot be read" path)
  in
  match (Settings.download row.value, archives) with
  | None, _ ->
      let path = Source.Files.in_directory dir row.value in
      Result.map_error (fun _ -> Printf.sprintf "`%s` cannot be read" row.value) (read path)
  | Some (Error why), _ -> Error why
  | Some (Ok d), None ->
      Error
        (Printf.sprintf "`%s` is a downloaded archive, and `--archives` gives no directory that holds it" d.Settings.url)
  | Some (Ok d), Some archives -> (
      match read (Source.Files.in_directory archives d.Settings.sha256) with
      | Error why -> Error (Printf.sprintf "`%s` is not downloaded: %s" d.Settings.url why)
      | Ok (path, bytes) ->
          let found = Objects.sha256 bytes in
          if found = d.Settings.sha256 then Ok (path, bytes)
          else
            Error
              (Cite.spec "ffi.md" [ "2.4" ]
              @@ Printf.sprintf
                   "security error: the SHA-256 of `%s`, the archive downloaded from `%s`, is `%s` and not the row's; the file \
                    does not hold what the row names, so nothing links it"
                   path d.Settings.url found))

(* The static library an `archive` row of [dir]'s names, read member by
   member, each member's sections held to the linker-set test, its
   symbols to [unreachable_symbols] and its architecture to [triple]'s,
   so this check rejects exactly the archives the build's link would. *)
let archive ?archives ~triple dir (row : Settings.row) =
  let ( let* ) = Result.bind in
  let coda = Source.Files.in_directory dir Settings.file_name in
  let at_row message = Error { diagnostics = [ Settings.problem coda ~table:(Settings.table_of row.setting) row.number message ]; sources = [] } in
  let* path, bytes = match archive_file ?archives dir row with Ok file -> Ok file | Error why -> at_row why in
  let* members =
    match Objects.members bytes with
    | Ok members -> Ok members
    | Error why -> at_row (Printf.sprintf "`%s` is not a static library: %s" row.value why)
  in
  let target = Objects.triple_arch triple in
  let member (name, member_bytes) =
    match Objects.read member_bytes with
    | Error why -> refused path (Printf.sprintf "the member `%s` is not an object file: %s" name why)
    | Ok contents when contents.Objects.arch <> target && target <> "unknown" ->
        refused path
          (Printf.sprintf "the member `%s` is for %s, and the build's target is for %s" name contents.Objects.arch
             target)
    | Ok contents ->
        let what = Printf.sprintf "the member `%s`" name in
        Result.bind (object_linker_sets ~triple ~file:path ~what contents) (unreachable_symbols ~file:path ~what)
  in
  let* held = combine (List.map member members) in
  let union f = List.concat_map f held in
  Ok
    {
      path;
      digest = Digest.to_hex (Digest.string bytes);
      members = Lazy.from_val members;
      held =
        {
          Objects.defined = union (fun c -> c.Objects.defined);
          data = union (fun c -> c.Objects.data);
          used = union (fun c -> c.Objects.used);
          locals = union (fun c -> c.Objects.locals);
          sections = union (fun c -> c.Objects.sections);
          arch = target;
          directed = union (fun c -> c.Objects.directed);
          unprefixed = union (fun c -> c.Objects.unprefixed);
        };
      directed = List.map2 (fun (name, _) c -> (name, c.Objects.directed)) members held;
    }

(* One package's C: its interface headers read, its sources compiled, with
   the [fixed] flags and its own, those holding assembly emitted as objects
   for [triple] and [cpu], and its archives read. *)
(* The variables a package defines, each with the object it is
   (C_interface.t's [defined]), from what each source defines, by its
   path, and the data symbols its object files define. An internal target
   is an object of its source alone, so its name is qualified by the
   source's path. A weak definition gives way to a strong one of its name,
   as linking the package's modules makes it. An object file's symbols are
   compared by name, since an object file keeps no record of aliases. *)
let defined_objects (sources : (string * Clang.defined_variable list) list) object_data =
  let entries =
    List.concat_map
      (fun (path, vars) ->
        List.map
          (fun (v : Clang.defined_variable) ->
            (v.name, ((if v.internal then path ^ ":" ^ v.target else v.target), v.weak)))
          vars)
      sources
    @ List.map (fun n -> (n, (n, false))) object_data
  in
  let kept = Hashtbl.create 64 in
  let order =
    List.filter_map
      (fun (n, (o, weak)) ->
        match Hashtbl.find_opt kept n with
        | None ->
            Hashtbl.replace kept n (o, weak);
            Some n
        | Some (_, true) when not weak ->
            Hashtbl.replace kept n (o, weak);
            None
        | Some _ -> None)
      entries
  in
  List.map (fun n -> (n, fst (Hashtbl.find kept n))) order

let compile_package_read ?cache ?archives ~frameworks ~fixed ~headers ~triple ~cpu (dir, rows, sources) =
  let maps = Compile.prefix_maps ~dir ~headers in
  (* `-Wall` before the package's own settings: [warnings] shows what it
     finds in the package's own files alone. *)
  let flags = fixed @ Compile.map_flags ~dir:headers.Compile.root maps @ [ "-Wall" ] @ Compile.package_flags dir rows in
  let interface_headers = Settings.interface_headers dir in
  let tables =
    combine
      (List.map
         (fun h -> Result.map (fun (t, w) -> ((h, t), w)) (Compile.interface flags (Source.Files.in_directory dir h)))
         interface_headers)
  in
  (* A source holding assembly is never linked into the package's module:
     it is an object of its own. *)
  let compiled_source s =
    let path = Source.Files.in_directory dir s in
    let ( let* ) = Result.bind in
    let* source = Compile.compile_source ?cache ~maps flags path in
    let* source = linker_sets ~triple ~file:path source in
    if Clang.has_assembly source.Compile.bitcode then
      Result.map Either.right (assemble ?cache ~triple ~cpu source)
    else Ok (Either.Left source)
  in
  let compiled = Result.map (List.partition_map Fun.id) (combine (List.map compiled_source sources)) in
  let archive_row (row : Settings.row) = if row.setting = Settings.Archive then Some (archive ?archives ~triple dir row) else None in
  let archives = combine (List.filter_map archive_row rows) in
  let defined (sources : Compile.source list) assembled archives =
    defined_objects
      (List.map (fun (s : Compile.source) -> (s.path, Clang.defined_variables s.bitcode)) sources)
      (List.concat_map (fun a -> a.contents.Objects.data) assembled @ List.concat_map (fun a -> a.held.Objects.data) archives)
  in
  let directed (((sources : Compile.source list), assembled), archives) =
    let renamed = defined_names sources assembled archives in
    let compiled = List.map (fun (s : Compile.source) -> (s.path, s)) sources in
    Result.map (fun () -> ((sources, assembled), archives)) (directed_renamed ~renamed compiled assembled archives)
  in
  both tables (Result.bind (both compiled archives) directed)
  |> Result.map (fun (tables, ((sources, assembled), archives)) ->
         let header_warnings = List.concat_map snd tables in
         let tables = List.map fst tables in
         let interface = List.fold_left C_interface.merge C_interface.empty (List.map snd tables) in
         {
           dir;
           rows;
           headers = interface_headers;
           interface = { interface with defined = defined sources assembled archives };
           sources;
           assembled;
           archives;
           libraries = libraries ~frameworks rows;
           tables;
           header_warnings;
           triple;
           flags;
           maps;
           cache;
           read = [];
         })

(* The paths a build looks at again to take what it kept of [p]'s C, compiled
   with [flags] (Compile.watched): its headers and sources, and its archives. *)
let watched ~flags (p : package) =
  let archives = List.map (fun a -> a.path) p.archives in
  Compile.watched ~flags (List.filter (fun f -> not (List.mem f archives)) p.read)
  |> Option.map (fun (files, others) -> (archives @ files, others))

(* [compile_package_read], or what it gave an earlier build that read the
   same files ([Cache.Values]). An archive's members are read again only when
   a link needs their bytes. *)
let compile_package ?cache ?archives ~frameworks ~fixed ~headers ~triple ~cpu ((dir, rows, sources) as package) =
  let read () = compile_package_read ?cache ?archives ~frameworks ~fixed ~headers ~triple ~cpu package in
  let interface_headers = List.map (Source.Files.in_directory dir) (Settings.interface_headers dir) in
  if not (sources <> [] || interface_headers <> [] || List.exists (fun (r : Settings.row) -> r.setting = Settings.Archive) rows)
  then read ()
  else
    let flags () =
      let maps = Compile.prefix_maps ~dir ~headers in
      fixed @ Compile.map_flags ~dir:headers.Compile.root maps @ [ "-Wall" ] @ Compile.package_flags dir rows
    in
    let files (p : package) =
      (* The files each interface header reads, itself included. *)
      let of_header h =
        let text = Clang.preprocess (flags () @ [ "-x"; "c"; h ]) in
        Compile.included text.output
      in
      List.concat_map of_header interface_headers
      @ List.concat_map (fun (s : Compile.source) -> s.includes) (p.sources @ List.map (fun a -> a.source) p.assembled)
      @ List.map (fun a -> a.path) p.archives
      |> List.filter (fun f -> not (String.starts_with ~prefix:"<" f))
    in
    let without_members (p : package) = { p with archives = List.map (fun a -> { a with members = Lazy.from_val [] }) p.archives } in
    let members path digest =
      let unchanged bytes = Digest.to_hex (Digest.string bytes) = digest in
      lazy
        (match Option.map Objects.members (Option.bind (Cache.read path) (fun b -> if unchanged b then Some b else None)) with
        | Some (Ok members) -> members
        | Some (Error _) | None -> Diagnostic.bug (Printf.sprintf "the archive `%s` changed during the build" path))
    in
    let key = (Compile.real dir, package, interface_headers, archives, frameworks, fixed, headers, triple, cpu) in
    Cache.Values.from_files ?cache ~kind:"package" ~key ~paths:(watched ~flags:(flags ())) (fun () ->
        Result.map (fun p -> without_members { p with read = files p }) (read ()))
    |> Result.map (fun (p : package) -> { p with archives = List.map (fun a -> { a with members = members a.path a.digest }) p.archives })

(* What the C compiler warned of in [p]'s own files: the `.c` and `.h`
   files directly in its directory, which its author wrote, and not a
   vendored tree's (ffi.md §2.1), each once, however many of its sources
   include it, as diagnostics against those files. *)
let warnings p =
  let dir = Compile.real p.dir in
  let own (w : Clang.problem) = w.file <> "" && Filename.dirname (Compile.real w.file) = dir in
  let all =
    p.header_warnings
    @ List.concat_map (fun (s : Compile.source) -> s.warnings) (p.sources @ List.map (fun a -> a.source) p.assembled)
  in
  let kept = List.sort_uniq compare (List.filter own all) in
  let diagnostics, sources = Compile.diagnostics kept in
  (List.map Diagnostic.as_warning diagnostics, sources)

(* The C names every object of [p]'s defines: its assembled sources' and
   its archives' members'. *)
let object_defined p =
  List.concat_map (fun a -> a.contents.Objects.defined) p.assembled
  @ List.concat_map (fun a -> a.held.Objects.defined) p.archives

(* Every package's C, once the target's include directories are known
   from [cc]. *)
let compile_all ?cache ?archives ?system_headers ~work ~cc ~cpu ~triple ~target packages =
  (* A cache that cannot be written is no cache: the headers go in the
     build's own directory, and nothing is kept. *)
  let headers, cache =
    match cache with
    | Some c -> ( try (Compile.headers (Filename.concat c "foreign"), Some c) with Sys_error _ -> (Compile.headers work, None))
    | None -> (Compile.headers work, None)
  in
  match Probe.include_dirs ?cache ?headers:system_headers ~dir:work ~cc ~triple target with
  | Error message -> Error { diagnostics = [ Diagnostic.about_invocation message ]; sources = [] }
  | Ok include_dirs ->
      let fixed = Compile.fixed_flags ~triple ~cpu ~headers ~include_dirs in
      let frameworks = if Clang.is_apple triple then Probe.frameworks include_dirs else [] in
      combine (List.map (compile_package ?cache ?archives ~frameworks ~fixed ~headers ~triple ~cpu) packages)

let no_c ~triple (dir, rows, _) =
  {
    dir;
    rows;
    headers = [];
    interface = C_interface.empty;
    sources = [];
    assembled = [];
    archives = [];
    libraries = libraries ~frameworks:[] rows;
    tables = [];
    header_warnings = [];
    triple;
    flags = [];
    maps = [];
    cache = None;
    read = [];
  }

let has_c (dir, rows, sources) =
  sources <> [] || Settings.interface_headers dir <> []
  || List.exists (fun (row : Settings.row) -> row.setting = Settings.Archive) rows

(* Whether a package may name a framework, which only the search list of
   the C compiler for the target shows. *)
let has_framework ~triple (_, rows, _) =
  Clang.is_apple triple && List.exists (fun (row : Settings.row) -> row.setting = Settings.System) rows

(* Each of [dirs]' C build, for a build for [target], its C compiled by the
   linked clang with the include directories [cc] searches for that
   target, and a source holding assembly emitted for [cpu], the processor
   the build tunes for. A package with no C needs nothing of [cc], but
   for an Apple target's frameworks, so a build with neither never runs it. [archives] is the directory of
   the downloaded archives. *)
let compile_packages ?(cache = Cache.dir ()) ?archives ?system_headers ~cc ~cpu ~target dirs =
  let triple = triple target in
  let ( let* ) = Result.bind in
  let* packages = combine (List.map (read_settings ~triple) dirs) in
  let* packages = combine (List.map with_sources packages) in
  if List.exists (fun p -> has_c p || has_framework ~triple p) packages then
    compile_all ?cache ?archives ?system_headers ~work:(work_dir ()) ~cc ~cpu ~triple ~target packages
  else Ok (List.map (no_c ~triple) packages)

(* The downloads that the [packages]' `archive` rows name for a build for
   [target], for `zane` to fetch (docs/design/ffi.md ffi-F4): a line
   `SHA256 URL PACKAGE` for each, [packages] giving each package's name and
   directory, and a line that repeats an earlier one left out. *)
let url_archives ~target packages =
  let triple = triple target in
  let line name (row : Settings.row) =
    match (row.setting, Settings.download row.value) with
    | Settings.Archive, Some (Ok d) -> Some (Printf.sprintf "%s %s %s\n" d.Settings.sha256 d.Settings.url name)
    | _ -> None
  in
  let add lines l = if List.mem l lines then lines else l :: lines in
  combine (List.map (fun (name, dir) -> Result.map (fun (_, rows) -> (name, rows)) (read_settings ~triple dir)) packages)
  |> Result.map (fun packages ->
         let lines = List.concat_map (fun (name, rows) -> List.filter_map (line name) rows) packages in
         String.concat "" (List.rev (List.fold_left add [] lines)))

(* A compilation database (docs/design/ffi.md ffi-F2) for each C source of
   [dirs], as `compile_commands.json` holds one, for an editor's C
   language server: the flags a build compiles the source with, the
   package's directory spelled as it is rather than mapped, and none of
   the flags that only shape the module made of it. The headers it names
   are the cache's, where a build writes them. *)
let compile_commands ?(cache = Cache.dir ()) ?system_headers ~cc ~cpu ~target dirs =
  let triple = triple target in
  (* The database's paths are read against each entry's directory, the
     package's, so a relative cache is made absolute against this one. *)
  let cache = Option.map (fun c -> if Filename.is_relative c then Filename.concat (Sys.getcwd ()) c else c) cache in
  let ( let* ) = Result.bind in
  let* packages = combine (List.map (read_settings ~triple) dirs) in
  let* packages = combine (List.map with_sources packages) in
  let refused message = Error { diagnostics = [ Diagnostic.about_invocation message ]; sources = [] } in
  (* With no C, the database is empty, and no C compiler runs. *)
  if List.for_all (fun (_, _, sources) -> sources = []) packages then Ok "[]\n"
  else
  let work = work_dir () in
  (* The database names the headers zanec writes, so they are kept where
     an editor finds them later: in the cache, and nowhere else. *)
  let* headers =
    let unkept why =
      refused
        (Printf.sprintf
           "the compilation database names the headers zanec writes, such as `zane_ffi.h`, and %s; set \
            `ZANE_CACHE_DIR` to a directory zanec can write"
           why)
    in
    match cache with
    | Some c -> ( try Ok (Compile.headers (Filename.concat c "foreign")) with Sys_error m -> unkept ("the cache cannot keep them: " ^ m))
    | None -> unkept "there is no cache directory to keep them in"
  in
  match Probe.include_dirs ?cache ?headers:system_headers ~dir:work ~cc ~triple target with
  | Error message -> refused message
  | Ok include_dirs ->
      let rec editable = function
        | "-O2" :: rest -> editable rest
        | "-Xclang" :: "-disable-llvm-passes" :: rest -> editable rest
        | flag :: rest -> flag :: editable rest
        | [] -> []
      in
      let fixed = editable (Compile.fixed_flags ~triple ~cpu ~headers ~include_dirs) in
      let absolute d = if Filename.is_relative d then Filename.concat (Sys.getcwd ()) d else d in
      let entry dir rows source =
        let path = Source.Files.in_directory dir source in
        let arguments = ("clang" :: fixed) @ [ "-Wall" ] @ Compile.package_flags dir rows @ [ "-c"; path ] in
        Printf.sprintf "  {\"directory\": %s, \"file\": %s, \"arguments\": [%s]}" (Compile.json_string dir)
          (Compile.json_string path)
          (String.concat ", " (List.map Compile.json_string arguments))
      in
      let entries =
        List.concat_map (fun (dir, rows, sources) -> List.map (entry (absolute dir) rows) sources) packages
      in
      Ok (if entries = [] then "[]\n" else "[\n" ^ String.concat ",\n" entries ^ "\n]\n")

(* A glue file rejected, or not written, as a diagnostic. *)
let glue_refused message = Error { diagnostics = [ Diagnostic.about_invocation message ]; sources = [] }
let glue_unwritten message = glue_refused (Printf.sprintf "the glue could not be written: %s" message)

(* One glue file, [text] for [header], written into [work] and compiled
   with [maps] and [flags], with the real path of [header]. A refusal
   names the header by the path the package's directory was given as,
   [dir] being where the header lies. *)
let glue_file p ~dir ~work ~maps ~flags (header, text) =
  let path = Filename.concat work (Filename.remove_extension (Filename.basename header) ^ ".glue.c") in
  match Out_channel.with_open_bin path (fun oc -> output_string oc text) with
  | exception Sys_error message -> glue_unwritten message
  | () ->
      let ( let* ) = Result.bind in
      let shown =
        match List.find_opt (fun (h, _) -> Source.Files.in_directory dir h = header) p.tables with
        | Some (h, _) -> Source.Files.in_directory p.dir h
        | None -> header
      in
      let* source = Compile.compile_source ?cache:p.cache ~maps flags path in
      let* source = linker_sets ~triple:p.triple ~file:shown source in
      Result.map (fun source -> (Compile.real header, source)) (assembly ~header:shown source)

(* [files] written into a directory of their own and compiled. *)
let glue_files p ~dir files =
  match Filename.temp_dir "zane-glue-" "" with
  | exception Sys_error message -> glue_unwritten message
  | work ->
      Fun.protect
        ~finally:(fun () -> try remove work with Sys_error _ -> ())
        (fun () ->
          let added = Compile.with_real_paths [ (dir, "/zane/pkg"); (work, "/zane/glue") ] in
          let maps = p.maps @ added and flags = p.flags @ Compile.map_flags ~dir:work added in
          combine (List.map (glue_file p ~dir ~work ~maps ~flags) files))

(* The glue [compiled], each module beside the real path of its header,
   unless several of [p]'s sources that include one header define private
   state its glue module does: the glue's copy of that state is the one
   source's including the header (Foreign_c), and C itself gives each
   including source a copy of its own, so no single copy belongs to the
   header (docs/design/ffi.md ffi-F9). One source assembled apart that defines
   that state, or a private constant or function of the header's whose
   address the program can see, is rejected too, since its copy is in an
   object the glue's module cannot share, and so is an archive one of whose
   members holds a variable or function of its own of such a name, which
   an archive's object holds for a header it includes. *)
let shared_state (p : package) compiled =
  let listed paths =
    match List.rev_map (fun path -> "`" ^ path ^ "`") paths with
    | last :: (_ :: _ as rest) -> String.concat ", " (List.rev rest) ^ " and " ^ last
    | [ only ] -> only
    | [] -> ""
  in
  let refused (header, (glue : Compile.source)) =
    let state = Clang.private_state glue.bitcode in
    (* An object's copy of a private constant or function whose address
       the program can see is told apart from the glue's, which the glue
       cannot share either; two linked sources each keep their own, as in
       C. *)
    let seen = state @ Clang.private_identities glue.bitcode in
    let holds among (s : Compile.source) =
      List.mem header s.includes && List.exists (fun v -> List.mem v among) (Clang.private_state s.bitcode)
    in
    let defines = holds state in
    let assembles (s : Compile.source) =
      holds seen s
      || (List.mem header s.includes && List.exists (fun v -> List.mem v seen) (Clang.private_identities s.bitcode))
    in
    let file () =
      List.find_opt (fun h -> Compile.real (Source.Files.in_directory p.dir h) = header) p.headers
      |> Option.fold ~none:header ~some:(Source.Files.in_directory p.dir)
    in
    let path (s : Compile.source) = s.path in
    match (List.filter defines p.sources, List.filter assembles (List.map (fun a -> a.source) p.assembled)) with
    | ([] | [ _ ]), [] -> (
        (* An optimized member's copy may have been split or specialized
           into variables and functions LLVM names after it with a suffix:
           `state.0` for a field of `state`. *)
        let copy v n = v = n || String.starts_with ~prefix:(n ^ ".") v in
        let named a = List.exists (fun v -> List.exists (copy v) seen) a.held.Objects.locals in
        (* A member that defines the header's external definitions, whose
           copies the glue drops for its, compiled the header, so it holds
           a copy of the state whatever its symbols show: stripping an
           archive takes its local symbols' names away. *)
        let defined = fst (Clang.definitions glue.bitcode) in
        let shares a = seen <> [] && List.exists (fun n -> List.mem n a.held.Objects.defined) defined in
        match List.find_opt (fun a -> named a || shares a) p.archives with
        | None -> None
        | Some a ->
            Some
              (Diagnostic.in_file (file ())
                 (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
                    "this interface header defines private state, or a private constant or function whose address the program can see, that `%s` holds a copy of, since a member of it includes it, so the glue, which calls the header's functions, cannot share it"
                    a.path)))
    | defining, [] ->
        Some
          (Diagnostic.in_file (file ())
             (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
                "this interface header defines private state that %s each define, since each includes it, so the glue, which calls the header's functions, cannot share the state of any one of them"
                (listed (List.map path defining))))
    | _, assembled ->
        Some
          (Diagnostic.in_file (file ())
             (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
                "this interface header defines private state, or a private constant or function whose address the program can see, that %s, assembled apart since it holds assembly, defines too, since it includes it, so the glue, which calls the header's functions, cannot share it"
                (listed (List.map path assembled))))
  in
  match List.filter_map refused compiled with
  | [] -> Ok compiled
  | diagnostics -> Error { diagnostics; sources = [] }

(* The glue [compiled], unless an interface header whose glue module runs
   a constructor or destructor of the header's own could have been
   compiled into one of [p]'s archives too: one defining what the glue
   defines or uses, or one whose members run constructors or destructors
   of their own (Objects.runs_code). A header of declarations, inline
   functions and a static constructor shares no definition with a member
   that includes it, and the member's copy of the constructor may be
   folded into the initial value of a variable it sets, which the glue's
   copy uses. The glue's copies of what the archive defines
   are dropped for the archive's (Foreign_c), but which of the header's
   constructors a member runs, and whether that member is linked at all,
   the archive does not record, so the glue's could run beside them or in
   their place (docs/design/ffi.md ffi-F9). *)
let archived_constructors (p : package) compiled =
  let refused (header, (glue : Compile.source)) =
    match Clang.definitions glue.bitcode with
    | _, false -> None
    | defined, true -> (
        let reached = defined @ Clang.declarations glue.bitcode in
        let shares a = List.exists (fun n -> List.mem n a.held.Objects.defined) reached in
        let runs a = List.exists Objects.runs_code a.held.Objects.sections in
        let file () =
          List.find_opt (fun h -> Compile.real (Source.Files.in_directory p.dir h) = header) p.headers
          |> Option.fold ~none:header ~some:(Source.Files.in_directory p.dir)
        in
        match (List.find_opt shares p.archives, List.find_opt runs p.archives) with
        | Some a, _ ->
            Some
              (Diagnostic.in_file (file ())
                 (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
                    "this interface header runs constructors or destructors of its own, and `%s` defines what it defines or uses, as a member including it would, so the glue, which calls the header's functions, cannot tell which of them the archive runs"
                    a.path))
        | None, Some a ->
            Some
              (Diagnostic.in_file (file ())
                 (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
                    "this interface header runs constructors or destructors of its own, and a member of `%s` runs some too, which may be the header's, since an archive does not say which headers its members include, so the glue, which calls the header's functions, cannot tell whether they would run twice"
                    a.path))
        | None, None -> None)
  in
  match List.filter_map refused compiled with
  | [] -> Ok compiled
  | diagnostics -> Error { diagnostics; sources = [] }

(* The glue [compiled], unless a linker directive of [p]'s sources or
   objects names what the glue defines and renames, an interface header's
   own definition no source compiles, or one of the glue's names what the
   glue or [p] defines ([directed_renamed]). *)
let directed_glue (p : package) compiled =
  let glue = List.concat_map (fun (_, (g : Compile.source)) -> fst (Clang.definitions g.bitcode)) compiled in
  let sources = List.map (fun (s : Compile.source) -> (s.path, s)) p.sources in
  let named =
    List.map
      (fun (header, g) ->
        let spelled = List.map (Source.Files.in_directory p.dir) p.headers in
        (Option.value ~default:header (List.find_opt (fun h -> Compile.real h = header) spelled), g))
      compiled
  in
  both
    (directed_renamed ~renamed:glue sources p.assembled p.archives)
    (directed_renamed ~renamed:(glue @ defined_names p.sources p.assembled p.archives) named [] [])
  |> Result.map (fun _ -> compiled)

(* [p]'s glue for [entries] (Glue), each file compiled as its sources
   were, from the cache when it holds it, beside the real path of the
   interface header it compiles. The files are written to a directory of
   their own, named `/zane/glue` in the module and the hash as the
   package's directory is named `/zane/pkg`, and each includes its header
   by the absolute path the package's directory map names; a path holding
   a double quote or a line break cannot be a quoted header name, so this
   function rejects it. *)
let glue p (entries : Glue.entry list) =
  let dir = if Filename.is_relative p.dir then Source.Files.in_directory (Sys.getcwd ()) p.dir else p.dir in
  let files = Glue.files (List.map (fun (h, t) -> (Source.Files.in_directory dir h, t)) p.tables) entries in
  let quoted = String.exists (fun c -> c = '"' || c = '\n') in
  match List.find_opt (fun (header, _) -> quoted header) files with
  | _ when entries = [] -> Ok []
  | Some (header, _) ->
      glue_refused
        (Printf.sprintf "the interface header `%s` cannot be included by its path, which holds a `\"` or a line break"
           header)
  | None ->
      let made () =
        Result.bind
          (Result.bind (Result.bind (glue_files p ~dir files) (shared_state p)) (archived_constructors p))
          (directed_glue p)
      in
      if p.read = [] then made ()
      else
        let bare = { p with sources = []; assembled = []; archives = []; interface = C_interface.empty; tables = [] } in
        Cache.Values.from_files ?cache:p.cache ~kind:"glue" ~key:(dir, bare, files) ~paths:(fun _ -> watched ~flags:p.flags p) made

(* The glue [compiled] for instances that a build of [p]'s dependents
   makes, after [p]'s own object was built (docs/design/semantics.md
   sem-D15), unless an interface header's glue module defines private
   state, or a private constant or function whose address the program can
   see, that a source including the header defines too, or runs a
   constructor or destructor of the header's own: that source is in the
   object, assembled apart or not, so the glue's copy could share none of
   it (docs/design/ffi.md ffi-F9). *)
let instance_glue (p : package) compiled =
  let refused (header, (glue : Compile.source)) =
    let seen = Clang.private_state glue.bitcode @ Clang.private_identities glue.bitcode in
    let runs = snd (Clang.definitions glue.bitcode) in
    let holds (s : Compile.source) =
      List.mem header s.includes
      && (runs
         || List.exists (fun v -> List.mem v seen) (Clang.private_state s.bitcode @ Clang.private_identities s.bitcode))
    in
    match List.filter holds (p.sources @ List.map (fun a -> a.source) p.assembled) with
    | [] -> None
    | s :: _ ->
        let file =
          List.find_opt (fun h -> Compile.real (Source.Files.in_directory p.dir h) = header) p.headers
          |> Option.fold ~none:header ~some:(Source.Files.in_directory p.dir)
        in
        Some
          (Diagnostic.in_file file
             (Cite.design "ffi.md" "ffi-F9" @@ Printf.sprintf
                "this interface header defines private state, a private constant or function whose address the program can see, or a constructor or destructor of its own, that `%s` holds too, since it includes it, and that source was built into its package's object before this build made an instance of the package or of its generic foreign verb, so the instance's glue, which calls the header's functions, cannot share it"
                s.path))
  in
  match List.filter_map refused compiled with
  | [] -> Ok compiled
  | diagnostics -> Error { diagnostics; sources = [] }

(* The C entries of the function values C can call
   (docs/design/ffi.md ffi-F11, Glue.callbacks_file), compiled for [target] and
   [cpu] by the linked clang, from the cache when it holds them. The file
   includes nothing, so it needs no C library's headers. *)
let callbacks ?(cache = Cache.dir ()) ~cpu ~target (entries : Glue.callback list) =
  let triple = triple target in
  match Filename.temp_dir "zane-callbacks-" "" with
  | exception Sys_error message -> glue_unwritten message
  | work ->
      Fun.protect
        ~finally:(fun () -> try remove work with Sys_error _ -> ())
        (fun () ->
          let headers, cache =
            match cache with
            | Some c -> ( try (Compile.headers (Filename.concat c "foreign"), Some c) with Sys_error _ -> (Compile.headers work, None))
            | None -> (Compile.headers work, None)
          in
          let maps = Compile.with_real_paths [ (work, "/zane/glue") ] in
          let flags = Compile.fixed_flags ~triple ~cpu ~headers ~include_dirs:[] @ Compile.map_flags ~dir:work maps in
          let path = Filename.concat work "callbacks.c" in
          match Out_channel.with_open_bin path (fun oc -> output_string oc (Glue.callbacks_file entries)) with
          | exception Sys_error message -> glue_unwritten message
          | () -> Compile.compile_source ?cache ~maps flags path)
