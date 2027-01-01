(* The pipeline as a front end runs it (docs/design/stages.md). Each step
   returns a result whose failure holds every problem the step found, with
   the text of the files the problems point into, so every front end prints
   them the same way. The rules about the build rather than about any one
   stage live here too: which package a `--stamp` names, and whether the
   root needs a `main`. Rewriting an object also lives here, although it is
   a step of fetching rather than of a build
   (docs/design/separate-compilation.md sep-C9, sep-C11). *)

module Cite = Diagnostic.Cite

module Assembly = Tst.Assembly

type failure = { diagnostics : Diagnostic.t list; sources : Source.Files.t }

let fail ?(sources = []) diagnostics = Error { diagnostics; sources }
let render failure = List.map (Diagnostic.render_in failure.sources) failure.diagnostics

let not_stamp stamp =
  Printf.sprintf
    "`%s` is not a stamp: a version tag of letters, digits, `.`, `_`, `+` and `-`, then `%%`, 16 lowercase hexadecimal digits and `%%`"
    stamp

(* `--stamp NAME=STAMP` gives its stamp to the single package named NAME,
   and each other case is an error. A stamp for a package the build does
   not have would otherwise be dropped silently, and the intended package
   compiled into the root's object instead of linked from its own object. A
   stamp for a name that two packages share would have to pick one of them.
   A value that is not a stamp would be put into the package's symbols,
   while lowering, which recognizes a stamp by its form, would treat the
   package as unstamped. *)
let with_stamps stamps requests =
  let problems = ref [] in
  let requests =
    List.fold_left
      (fun requests (name, stamp) ->
        let named (r : Assembly.request) =
          r.Assembly.stamp = None && String.equal (Assembly.path_of r) name
        in
        match List.filter named requests with
        | _ when not (Rewrite.is_stamp stamp) ->
            problems := Diagnostic.about_invocation (not_stamp stamp) :: !problems;
            requests
        | [ _ ] -> List.map (fun r -> if named r then { r with Assembly.stamp = Some stamp } else r) requests
        | [] ->
            problems :=
              Diagnostic.about_invocation
                (Printf.sprintf "`--stamp %s=...` names no package given with `--package`" name)
              :: !problems;
            requests
        | _ ->
            problems :=
              Diagnostic.about_invocation
                (Printf.sprintf
                   "`--stamp %s=...` names more than one package; give each its stamp with `--package STAMP%s=DIR`"
                   name name)
              :: !problems;
            requests)
      requests stamps
  in
  match !problems with [] -> Ok requests | problems -> fail (List.rev problems)

(* The packages of the build, read from their directories. When [root] is
   true, the first package is the root; a library build has no root
   (packages.md §6.1). With [reached], only the packages the build reaches
   through imports are read, and those whose directory is in [also]. *)
let assemble ?buffers ?trees ?(root = true) ?(imports = []) ?(reached = false) ?also ?(stamps = []) requests =
  match with_stamps stamps requests with
  | Error _ as e -> e
  | Ok requests -> (
      match Assembly.assemble_requests ?buffers ?trees ~root ~imports ~reached ?also requests with
      | Ok packages -> Ok packages
      | Error { Assembly.diagnostics; sources } -> fail ~sources diagnostics)

(* Prints the warnings the C compiler gave about a package's own C files.
   A warning stops no build. Only a package being worked on gets its
   warnings printed: a dependency's id carries its stamp, and the warnings
   in a dependency's files are for its author to fix. *)
let show_warnings (p : Assembly.package) f =
  if not (String.contains p.Assembly.id '%') then
    let warnings, sources = Foreign.warnings f in
    List.iter (fun d -> prerr_string (Diagnostic.render_in sources d)) warnings

(* Each package's C (spec ffi.md §2), compiled for [target] by the linked
   clang, with its `c.coda` read and checked (docs/design/ffi.md §1).
   [archives] is the directory of the downloaded archives. *)
let c_code ?target ?archives packages =
  let dirs = List.map (fun (p : Assembly.package) -> p.Assembly.dir) packages in
  match (Targets.check ?target packages, Codegen.target_cpu ?target ()) with
  | Error { Foreign.diagnostics; sources }, _ -> fail ~sources diagnostics
  | _, Error message -> fail [ Diagnostic.about_invocation message ]
  | Ok (), Ok _ when String.starts_with ~prefix:"wasm" (Foreign.triple target) && Sys.getenv_opt "ZANE_CC" = None ->
      fail
        [
          Diagnostic.about_invocation
            "a build for WebAssembly needs a C compiler, a linker and a C library for it, and this release has none; \
             `docs/experiments/wasm/README.md` in the compiler's repository lists the tools, and `ZANE_CC` names its `wasm-cc`";
        ]
  | Ok (), Ok cpu -> (
      match Foreign.compile_packages ?archives ~cc:(Codegen.c_compiler ()) ~cpu ~target dirs with
      | Ok c ->
          List.iter2 show_warnings packages c;
          Ok c
      | Error { Foreign.diagnostics; sources } -> fail ~sources diagnostics)

(* A temporary file name beside [output], drawn from [random]: the contents
   are written under this name first and then renamed to [output]. *)
let temporary_name random output =
  Filename.concat (Filename.dirname output)
    (Printf.sprintf ".%s.%08x" (Filename.basename output) (Random.State.bits random))

(* How many temporary names [write_replacing] draws before it gives up. Each
   name that is already taken belongs to a file someone else made. *)
let temporary_attempts = 8

(* Writes [contents] to a temporary file beside [output] and renames it into
   place, so a failed write leaves an existing [output] unchanged, even when
   [output] is also the input. The temporary file is created exclusively, so
   a name that already exists belongs to another file: that file is left
   alone and a new name is drawn. Any failure to create the temporary file
   draws a new name, since [Sys_error] does not show whether the name was
   taken, and a lookup afterwards would miss a dangling symlink or a file
   removed in between. On Windows an exclusive create through a dangling
   symlink creates the symlink's target, so there any existing entry with
   the drawn name, symlinks included, makes the function draw again first.
   When a later step fails, only a temporary file this call created is
   removed. *)
let write_replacing ~random ~output contents =
  let taken name = Sys.win32 && match Unix.lstat name with _ -> true | exception Unix.Unix_error _ -> false in
  let rec attempt drawn =
    let temporary = temporary_name random output in
    let created = ref false in
    if taken temporary then
      if drawn < temporary_attempts then attempt (drawn + 1) else Error (temporary ^ ": the name is taken")
    else
    match
      Out_channel.with_open_gen
        [ Open_wronly; Open_creat; Open_excl; Open_binary ]
        0o666 temporary
        (fun oc ->
          created := true;
          output_string oc contents);
      Sys.rename temporary output
    with
    | () -> Ok ()
    | exception Sys_error message ->
        if !created then begin
          (try Sys.remove temporary with Sys_error _ -> ());
          Error message
        end
        else if drawn < temporary_attempts then attempt (drawn + 1)
        else Error message
  in
  attempt 1

(* Writes to [output] the compilation database of the C sources of the
   [packages] being worked on, which are those without a stamp
   (docs/design/ffi.md ffi-F2). *)
let compile_commands ?target packages output =
  let dirs =
    List.filter_map
      (fun (p : Assembly.package) -> if String.contains p.Assembly.id '%' then None else Some p.Assembly.dir)
      packages
  in
  match
    Result.bind
      (Result.map_error (fun message -> { Foreign.diagnostics = [ Diagnostic.about_invocation message ]; sources = [] })
         (Codegen.target_cpu ?target ()))
      (fun cpu -> Foreign.compile_commands ~cc:(Codegen.c_compiler ()) ~cpu ~target dirs)
  with
  | Error { Foreign.diagnostics; sources } -> fail ~sources diagnostics
  | Ok text -> (
      (* Renamed into place, so an editor never reads half a database and a
         failed write keeps the previous database. *)
      match write_replacing ~random:(Random.State.make_self_init ()) ~output text with
      | Ok () -> Ok ()
      | Error message -> fail [ Diagnostic.about_invocation ("the compilation database could not be written: " ^ message) ])

(* Writes the list [text] to [output], which an error names as [what]. *)
let write_list ~what ~output text =
  match write_replacing ~random:(Random.State.make_self_init ()) ~output text with
  | Ok () -> Ok ()
  | Error message -> fail [ Diagnostic.about_invocation (Printf.sprintf "%s could not be written: %s" what message) ]

(* Writes to [output] the identity of each of [packages], a line each. An
   import path that names no package is an error, since a list without that
   package would hide the mistake from the build `zane` runs with the list. *)
let reached_packages packages output =
  let unresolved (p : Assembly.package) =
    List.map
      (fun path ->
        Diagnostic.about_invocation
          (Printf.sprintf "the package `%s` imports `%s`, which names no package of the build" p.Assembly.id path))
      (Assembly.unresolved_paths packages p)
  in
  match List.concat_map unresolved packages with
  | [] ->
      write_list ~what:"the list of reached packages" ~output
        (String.concat "" (List.map (fun (p : Assembly.package) -> p.Assembly.id ^ "\n") packages))
  | problems -> fail problems

(* Writes to [output] the target and the file extension of each build that
   `zane` may make of [packages] ([Targets.lines]). *)
let write_targets ?target ~root packages output =
  match Targets.lines ?target ~root packages with
  | Error { Foreign.diagnostics; sources } -> fail ~sources diagnostics
  | Ok text -> write_list ~what:"the list of targets" ~output text

(* Writes to [output] the archives that the packages of [requests] have
   downloaded for a build for [target] (docs/design/ffi.md ffi-F4), each
   package named by its path after its stamp, or by its directory's name.
   This reads each package's `c.coda` and nothing else, so it checks itself
   that each directory is there: one without a `c.coda` has no rows. *)
let url_archives ?target ?(stamps = []) requests output =
  let missing (r : Assembly.request) = not (Sys.file_exists r.directory && Sys.is_directory r.directory) in
  match with_stamps stamps requests with
  | Error _ as e -> e
  | Ok requests when List.exists missing requests ->
      let named r = Diagnostic.about_invocation (Printf.sprintf "the package directory `%s` does not exist" r.Assembly.directory) in
      fail (List.map named (List.filter missing requests))
  | Ok requests -> (
      match Foreign.url_archives ~target (List.map (fun r -> (Assembly.id_of r, r.Assembly.directory)) requests) with
      | Error { Foreign.diagnostics; sources } -> fail ~sources diagnostics
      | Ok text -> write_list ~what:"the list of downloaded archives" ~output text)

(* Semantics, which reports every problem it finds (docs/design/semantics.md
   sem-D4) and returns no tree when it finds any problem. *)
let check_ahead ?(ahead = true) ?(c = []) packages =
  (* [c] is the result of [c_code] for these packages, in the same order; a
     caller that compiled no C passes no [c]. *)
  let interfaces =
    if c = [] then []
    else List.map2 (fun (p : Assembly.package) (f : Foreign.package) -> (p.Assembly.id, f.Foreign.interface)) packages c
  in
  let problems diagnostics = fail ~sources:(Assembly.sources packages) diagnostics in
  match Tst.check ~interfaces ~ahead packages with
  | { Tst.Semantics.diagnostics = []; program; settle; _ } ->
      let settled = lazy (match settle () with [] -> Ok () | diagnostics -> problems diagnostics) in
      Ok (program, fun () -> Lazy.force settled)
  | { Tst.Semantics.diagnostics; _ } -> problems diagnostics

let check ?c packages = Result.map fst (check_ahead ~ahead:false ?c packages)

(* Semantics as the language server runs it (docs/design/language-server.md):
   the tree, whatever problems it has, with every problem and every name
   the check resolved. [placeholder] is the identifier a completion wrote at
   the cursor. *)
type analysis = {
  program : Tst.Nodes.Program.t;
  diagnostics : Diagnostic.t list;
  index : Tst.Index.t Lazy.t;
}

let analyze ?(c = []) ?placeholder packages =
  let interfaces =
    if c = [] then []
    else List.map2 (fun (p : Assembly.package) (f : Foreign.package) -> (p.Assembly.id, f.Foreign.interface)) packages c
  in
  let { Tst.Semantics.program; diagnostics; index; _ } = Tst.check ~interfaces ~record:true ?placeholder packages in
  { program; diagnostics; index }

(* What a build's root is (packages.md §2.1, §8.1): a program, which
   declares `main` and starts from it (§6.2), or a plugin, which declares
   none and is built into a dynamic library that a host calls through its
   exports. *)
type root_kind = Program | Plugin

(* A root that declares a function `main` is a program's; one that declares none is a
   plugin's when it carries an export line or declares an exported lambda,
   and an error otherwise, however far the build goes. This is the only
   check for `main`: lowering assumes it. *)
let root_kind (program : Tst.Nodes.Program.t) =
  match program.Tst.Nodes.Program.packages with
  | root :: _ ->
      let declares_main =
        List.exists
          (fun (d : Tst.Nodes.Decl.t) ->
            match d.Tst.Nodes.Decl.node with
            | Tst.Nodes.Decl.Verb { signature = { Tst.Signature.kind = Tst.Signature.Function; name = "main"; _ }; _ } -> true
            | _ -> false)
          root.Tst.Nodes.Package.decls
      in
      let exports =
        program.Tst.Nodes.Program.export_lines <> []
        || List.exists
             (fun (d : Tst.Nodes.Decl.t) ->
               match d.Tst.Nodes.Decl.node with Tst.Nodes.Decl.Constant { export = Some _; _ } -> true | _ -> false)
             root.Tst.Nodes.Package.decls
      in
      if declares_main then Ok Program
      else if exports then Ok Plugin
      else
        fail
          [
            Diagnostic.about_invocation
              (Cite.spec "packages.md" [ "8.1" ] @@ Printf.sprintf
                 "the root package `%s` declares no `main` to start from, and no exported lambda or export line for a host to call"
                 root.Tst.Nodes.Package.name);
          ]
  | [] -> Ok Program

(* Whether the root package among [packages] declares `main`, read from its
   files before semantics checks them. For every root that [root_kind]
   accepts, the answer is the one [root_kind] gives. *)
let declares_main (root : Assembly.package) =
  let module D = Sst.Nodes.Decl in
  let module V = Sst.Nodes.Verb_decl in
  let is_main (d : D.t) =
    match d.D.node with
    | D.Verb { V.node = V.Func { name; _ }; _ } -> name.Sst.Nodes.Name.text = "main"
    (* Default: only a function is the program's `main`; a method may have the name too. *)
    | _ -> false
  in
  List.exists (fun (f : Assembly.file) -> List.exists is_main f.Assembly.sst.Sst.Nodes.Package.decls) root.Assembly.files

(* Writes to [output] whether the build's root, the first of [packages], is
   a program or a plugin; [Build_flags] refuses a build without a root. A
   root with neither `main` nor an export is written as a plugin, since only
   semantics finds the exports, and the build that follows reports it
   ([root_kind]). *)
let write_root_kind packages output =
  write_list ~what:"the root's kind" ~output (if declares_main (List.hd packages) then "program\n" else "plugin\n")

(* A program's root builds into an executable or an object, and a plugin's
   into a dynamic library (packages.md §8.1). *)
let built_as kind view =
  let name = function Program -> "a program package, which declares `main`" | Plugin -> "a plugin package, which declares no `main`" in
  match (kind, view) with
  | Program, `Library -> fail [ Diagnostic.about_invocation ("the root is " ^ name kind ^ ", so it builds into an executable with `--build`, not into a dynamic library") ]
  | Plugin, `Executable -> fail [ Diagnostic.about_invocation ("the root is " ^ name kind ^ ", so it builds into a dynamic library with `--library`, not into an executable or an object") ]
  | _ -> Ok ()

(* Lowering refuses what it cannot handle yet with a diagnostic rather than
   lowering it wrongly (docs/design/lowering.md). A build without a root
   lowers from every function the build declares. *)
(* The sizes of each context's range of frames, from `--fixed-region` and
   `--spawned-fixed-region`; [None] takes the default size. *)
type regions = Build_flags.regions = { fixed : int option; spawned : int option }

let no_regions = { fixed = None; spawned = None }

(* Every build takes in the function bodies of its stamped dependencies.
   LLVM inlines these bodies and defines them in no object
   (docs/design/separate-compilation.md sep-C12), and an unoptimized build's
   inlining needs them as much as an optimized build's does. *)
let lower ?(regions = no_regions) ?(compare_glue = false) ?program_write_backs ?(plugin = false) ?(alone = false) ~root packages program =
  let read path =
    match In_channel.with_open_bin path In_channel.input_all with
    | exception Sys_error why -> fail [ Diagnostic.about_invocation why ]
    | text -> (
        match Cgt.read_write_backs text with
        | Some ws -> Ok ws
        | None -> fail [ Diagnostic.about_invocation (Printf.sprintf "`%s` is not a file of a program's write-backs" path) ])
  in
  let ( let* ) = Result.bind in
  let* program_write_backs =
    match program_write_backs with Some path -> Result.map Option.some (read path) | None -> Ok None
  in
  match
    Cgt.lower ~library:(not root) ~plugin ~alone ~import_bodies:true ~foreign_roots:compare_glue ?fixed_region:regions.fixed
      ?program_write_backs program
  with
  | Ok cgt -> Ok cgt
  | Error d -> fail ~sources:(Assembly.sources packages) [ d ]

(* The file is written whole or not at all, since `zane` keys a
   dependency's object on its bytes. *)
let write_backs packages program ~output =
  match Cgt.write_backs program with
  | Error d -> fail ~sources:(Assembly.sources packages) [ d ]
  | Ok text -> (
      let random = Random.State.make_self_init () in
      match write_replacing ~random ~output text with
      | Ok () -> Ok ()
      | Error why -> fail [ Diagnostic.about_invocation ("cannot write the program's write-backs: " ^ why) ])

(* Writes to [output] the paths that the program in [packages] was made from, a
   line for each: the Zane sources, the C [c] with its headers and archives, the
   paths where a header added since would be read (Foreign.watched), the objects
   in [link] and this compiler. [output] is removed instead when the program also
   depends on the C a `comptime` evaluation called, or on the clock, a file or a
   directory it read, or when a C source holds a test or a time that
   `Foreign.watched` cannot follow, or a file read is gone. *)
let list_inputs packages (c : Foreign.package list) ~link ~output =
  let sources = List.concat_map (fun (p : Assembly.package) -> List.map (fun (f : Assembly.file) -> f.path) p.files) packages in
  let foreign (f : Foreign.package) =
    let ( let* ) = Option.bind in
    let coda = Source.Files.in_directory f.dir Foreign.Settings.file_name in
    let settings = if Sys.file_exists coda then [ coda ] else [] in
    if f.read = [] then Some settings
    else
      let* files, others = Foreign.watched ~flags:f.flags f in
      if List.for_all Sys.file_exists files then Some (settings @ files @ others) else None
  in
  let foreign = List.map foreign c in
  if Optimize.read_outside () || List.mem None foreign || not (List.for_all Sys.file_exists sources) then begin
    (* A list an earlier build wrote is not this program's. *)
    (try Sys.remove output with Sys_error _ -> ());
    Ok ()
  end
  else
    let files = (Sys.executable_name :: link) @ sources @ List.concat_map (Option.value ~default:[]) foreign in
    let text = String.concat "" (List.map (fun f -> f ^ "\n") (List.sort_uniq compare files)) in
    match write_replacing ~random:(Random.State.make_self_init ()) ~output text with
    | Ok () -> Ok ()
    | Error why -> fail [ Diagnostic.about_invocation ("cannot write the files the build read: " ^ why) ]

let stamp = Assembly.stamp_of

(* The stamp of the first of [packages], which the packages of one project
   share. *)
let project_stamp packages = match packages with (r : Assembly.package) :: _ -> stamp r.Assembly.id | [] -> ""

(* Whether a build of [packages] leaves [p] to another object than it
   writes: it leaves each dependency, and each package of the project but
   the first when its object holds the first package [alone]
   (docs/design/separate-compilation.md sep-C3). *)
let is_elsewhere ~alone packages (p : Assembly.package) =
  let own = stamp p.Assembly.id and project = project_stamp packages in
  if own = project then
    alone && match packages with (r : Assembly.package) :: _ -> r.Assembly.id <> p.Assembly.id | [] -> false
  else own <> ""

(* The modules of [f], the C of the stamped dependency [p], that an
   build retains (docs/design/ffi.md ffi-F13). These are the modules of
   its C sources and of its glue whose hashes match the hashes its release
   published, [hashes]. The glue is written again from the dependency's
   thunks, [entries], under the labels that the publisher's glue used.
   [None] when the release published no hashes for [p], or when no hash
   matches. A [sibling], a package of the project whose object this run
   writes too, publishes none and always matches. *)
let retained_c ~hashes ~sibling ~(entry : ?label:(Cgt.Nodes.Foreign.t -> string) -> Cgt.Nodes.Foreign.t -> Foreign.Glue.entry) (p : Assembly.package) (f : Foreign.package) (entries : Cgt.Nodes.Foreign.t list) =
  let module H = Foreign.Hashes in
  let id = if sibling && stamp p.Assembly.id = "" then "!" ^ p.Assembly.id else p.Assembly.id in
  let rows = List.filter (fun (r : H.row) -> r.H.package = id) hashes in
  let agreed kind key = sibling || List.exists (fun (r : H.row) -> r.H.kind = kind && r.H.hash = key) rows in
  let own (t : Cgt.Nodes.Foreign.t) = String.starts_with ~prefix:(id ^ "$") t.Cgt.Nodes.Foreign.thunk in
  match rows with
  | [] when not sibling -> Ok None
  | _ when (entries = [] && not sibling) || not (List.for_all own entries) -> Ok None
  | rows ->
      let labels = match rows with first :: _ -> first.H.labels | [] -> id in
      (* A thunk's symbol names the package in several places: before the
         verb, and in each of the package's own types that the verb names,
         as in `this lib$State`. *)
      let label (t : Cgt.Nodes.Foreign.t) = Rewrite.respell ~from:(id ^ "$") ~into:(labels ^ "$") t.Cgt.Nodes.Foreign.thunk in
      Result.map
        (fun glue ->
          let glue =
            List.filter_map
              (fun (header, (s : Foreign.Compile.source)) ->
                if agreed H.Glue s.key then Some { Codegen.key = s.key; bitcode = s.bitcode; files = [ header ] } else None)
              glue
          in
          let sources =
            List.filter_map
              (fun (s : Foreign.Compile.source) ->
                if agreed H.Source s.key then Some { Codegen.key = s.key; bitcode = s.bitcode; files = s.includes }
                else None)
              f.Foreign.sources
          in
          if glue = [] && (sources = [] || not sibling) then None else Some (labels, sources, glue))
        (Foreign.glue f (List.map (fun t -> entry ~label t) entries))

(* The rows of each file in [paths]. `--object` wrote these files beside a
   dependency's object (Foreign.Hashes). *)
let read_hashes paths =
  let one path =
    match In_channel.with_open_bin path In_channel.input_all with
    | exception Sys_error why -> Error why
    | text -> Result.map_error (Printf.sprintf "`%s` is not a file of C module hashes: %s" path) (Foreign.Hashes.read text)
  in
  match Foreign.combine (List.map (fun p -> Result.map_error (fun m -> { Foreign.diagnostics = [ Diagnostic.about_invocation m ]; sources = [] }) (one p)) paths) with
  | Ok rows -> Ok (List.concat rows)
  | Error { Foreign.diagnostics; sources } -> fail ~sources diagnostics

(* The rows of the [Foreign.Hashes] file for the packages this object holds,
   whose C [c_modules] made as [cs]. There is a row for the hash of each C
   source, taken from [c], and for the hash of each glue module. Each row
   names the package and its labels as the package's symbols spell them, and
   the file relative to the package's directory. A dependency's glue that
   this build wrote for an instance gets none. *)
let hashes_of ?(alone = false) packages (c : Foreign.package list) (cs : Codegen.c_package list) =
  let module H = Foreign.Hashes in
  let relative dir file =
    let dir = if Filename.is_relative dir then Filename.concat (Sys.getcwd ()) dir else dir in
    let dir = Foreign.Compile.real dir ^ Filename.dir_sep in
    let file = Foreign.Compile.real file in
    if String.starts_with ~prefix:dir file then String.sub file (String.length dir) (String.length file - String.length dir)
    else Filename.basename file
  in
  let rows (p : Assembly.package) (f : Foreign.package) =
    let own = p.Assembly.id ^ "$%c$" in
    let mine (k : Codegen.c_package) =
      k.Codegen.labels = None && (k.Codegen.prefix = own || k.Codegen.prefix = "!" ^ own)
    in
    match List.filter mine cs with
    | [] -> []
    | k :: _ as ks ->
        let name = String.sub k.Codegen.prefix 0 (String.length k.Codegen.prefix - 4) in
        let row kind file hash = { H.package = name; labels = name; kind; file = relative p.Assembly.dir file; hash } in
        let glue =
          List.concat_map
            (fun (k : Codegen.c_package) ->
              List.filter_map
                (fun (m : Codegen.c_module) ->
                  match m.Codegen.files with [ header ] -> Some (row H.Glue header m.Codegen.key) | _ -> None)
                k.Codegen.glue)
            ks
        in
        let sources = if k.Codegen.sources = [] then [] else f.Foreign.sources in
        List.map (fun (s : Foreign.Compile.source) -> row H.Source s.path s.key) sources @ glue
  in
  if c = [] then [] else List.concat (List.map2 (fun p f -> if is_elsewhere ~alone packages p then [] else rows p f) packages c)

(* Writes [rows] beside the object [output], as `STEM.c.hashes`, after
   removing any such file an earlier build wrote there. No file is written
   when the object holds no C module. *)
let write_hashes ~output rows =
  let path = Filename.remove_extension output ^ ".c.hashes" in
  match
    if Sys.file_exists path then Sys.remove path;
    if rows <> [] then Out_channel.with_open_bin path (fun oc -> output_string oc (Foreign.Hashes.write rows))
  with
  | () -> Ok ()
  | exception Sys_error why -> fail [ Diagnostic.about_invocation ("cannot write the C modules' hashes: " ^ why) ]

(* Each package of the project that a library's build of [packages] writes an
   object for, with that object's path: [output] for the first, and
   `STEM.PATH.o` for each other, PATH being the package's path within
   `lib/`, `gui.opengl` for a subpackage (sep-C3). *)
let library_objects packages output =
  let project = project_stamp packages in
  let path (p : Assembly.package) =
    let n = String.length (stamp p.Assembly.id) in
    String.sub p.Assembly.id n (String.length p.Assembly.id - n)
  in
  List.filter (fun (p : Assembly.package) -> stamp p.Assembly.id = project) packages
  |> List.mapi (fun i p ->
         (p, if i = 0 then output else Printf.sprintf "%s.%s.o" (Filename.remove_extension output) (path p)))

(* [packages], the C of each and the checked program, with [p] first, as the
   build of [p]'s own object reads them. *)
let led_by (p : Assembly.package) packages (c : Foreign.package list) (program : Tst.Nodes.Program.t) =
  let first is xs =
    let led, rest = List.partition is xs in
    led @ rest
  in
  let named = first (fun ((q : Assembly.package), _) -> q.Assembly.id = p.Assembly.id) (List.combine packages c) in
  ( List.map fst named,
    List.map snd named,
    {
      program with
      Tst.Nodes.Program.packages =
        first (fun (q : Tst.Nodes.Package.t) -> q.Tst.Nodes.Package.name = p.Assembly.id) program.Tst.Nodes.Program.packages;
    } )

(* The symbol that a library's object for the package [id] defines to name
   that package, which no name of a Zane or a C declaration spells. An
   object laid out for a dynamic library ([library], Cgt.Ref32.library)
   defines another symbol, so the marker records the layout. *)
let object_marker ~library id = id ^ if library then "$%library" else "$%object"

(* The packages that an object of [contents] holds, and whether it was laid
   out for a dynamic library, when a marker records it: the package whose marker it
   defines, or in an object without a marker, which holds an assembled C
   source, those that its C names are prefixed with. The names it uses
   count too: a source may define only functions local to it, and a
   package's C uses no other package's. *)
let packages_held (contents : Foreign.Objects.contents) =
  let prefix_before mark name =
    let n = String.length mark in
    let rec from i =
      if i + n > String.length name then None
      else if String.sub name i n = mark then Some (String.sub name 0 i)
      else from (i + 1)
    in
    from 0
  in
  let marked library = List.filter_map (prefix_before (object_marker ~library "")) contents.defined in
  match (marked false, marked true) with
  | [], [] -> (List.filter_map (prefix_before "$%c$") (contents.defined @ contents.used), None)
  | held, [] -> (held, Some false)
  | _, held -> (held, Some true)

(* The files of [link] that hold the objects of [packages], which are those
   the build reaches: an object of any other package is left out, since what
   it refers to is no part of the build (sep-C7). An object laid out for
   the other kind of build is refused: its lists and references have other
   sizes, so the two would read each other's memory wrong. *)
let reached_objects packages link =
  let ( let* ) = Result.bind in
  let reached id = List.exists (fun (p : Assembly.package) -> p.Assembly.id = id) packages in
  let kept file =
    match In_channel.with_open_bin file In_channel.input_all with
    | exception Sys_error why -> fail [ Diagnostic.about_invocation why ]
    | bytes -> (
        match Foreign.Objects.read bytes with
        | Error why -> fail [ Diagnostic.about_invocation (Printf.sprintf "`%s` is not an object file: %s" file why) ]
        | Ok c ->
            let held, laid_out = packages_held c in
            let keep = held = [] || List.exists reached held in
            let library = !Cgt.Ref32.library in
            if keep && Option.fold ~none:false ~some:(( <> ) library) laid_out then
              fail
                [
                  Diagnostic.about_invocation
                    (Printf.sprintf
                       (if library then
                          "`%s` was compiled for a program, and a dynamic library links objects compiled with `--for-library`"
                        else "`%s` was compiled with `--for-library`, for a dynamic library, and this build is a program")
                       file);
                ]
            else Ok keep)
  in
  List.fold_right
    (fun file rest ->
      let* rest = rest in
      let* keep = kept file in
      Ok (if keep then file :: rest else rest))
    link (Ok [])

(* The path of the marker beside the object [output]: `STEM.arguments`. *)
let arguments_marker output = Filename.remove_extension output ^ ".arguments"

(* An object path that is its own marker's path would be removed or emptied
   by [write_arguments_marker], so `--object` refuses it before it builds.
   The comparison ignores letter case, since on a file system that ignores
   case, `app.ARGUMENTS` and `app.arguments` are one file. *)
let check_object_output output =
  if String.lowercase_ascii (arguments_marker output) = String.lowercase_ascii output then
    fail
      [
        Diagnostic.about_invocation
          (Printf.sprintf
             "the object `%s` is the path of the marker zanec writes beside it; give the object \
              another extension than `.arguments`, in any letter case"
             output);
      ]
  else Ok ()

(* Writes an empty `STEM.arguments` beside the object [output] when [read],
   after removing any such file an earlier build wrote there. *)
let write_arguments_marker ~output ~read =
  let path = arguments_marker output in
  match
    if Sys.file_exists path then Sys.remove path;
    if read then Out_channel.with_open_bin path ignore
  with
  | () -> Ok ()
  | exception Sys_error why ->
      fail [ Diagnostic.about_invocation ("cannot write the marker of the build's arguments: " ^ why) ]

(* Whether the package [p]'s C globals keep their C names, so that a host
   finds a symbol its C defines by the name it looks it up by, such as
   CLAP's `clap_entry` (packages.md §8.3, docs/design/ffi.md ffi-F9): the
   root of a dynamic-library build or of a test build, and each package
   that root's export lines name. Every other package's are renamed after
   it. *)
let keeps_c_names ~plugin (program : Tst.Nodes.Program.t) packages (p : Assembly.package) =
  match packages with
  | (root : Assembly.package) :: _ when root.is_root && (plugin || root.name = "test") ->
      p.id = root.id || List.exists (fun id -> Assembly.home_of id = p.id) program.Tst.Nodes.Program.export_lines
  | _ -> false

(* What a package's C globals are renamed to start with, in a build with a
   root: the package's symbol, `$%c$` and the C name follow. *)
let c_prefix id = id ^ "$%c$"

(* Each of [names] that starts with [prefix], without it. *)
let after prefix names =
  let n = String.length prefix in
  List.filter_map
    (fun name -> if String.starts_with ~prefix name then Some (String.sub name n (String.length name - n)) else None)
    names

(* The names that the objects in [link] define (Foreign.Objects.read). *)
let published link =
  let one path =
    match In_channel.with_open_bin path In_channel.input_all with
    | exception Sys_error why -> Error why
    | bytes ->
        Result.map (fun (c : Foreign.Objects.contents) -> c.Foreign.Objects.defined) (Foreign.Objects.read bytes)
        |> Result.map_error (Printf.sprintf "`%s` is not an object file: %s" path)
  in
  List.fold_left
    (fun names path -> Result.bind names (fun names -> Result.map (fun more -> more :: names) (one path)))
    (Ok []) link
  |> Result.map List.concat

(* The C prefixes of the packages that keep their C names, for the link of
   the C [cs] and the objects [link] to give those names back (Codegen). Each
   C name occurs once among those packages' C definitions and the exported
   lambdas' names (packages.md §8.2), so a second one is an error that
   names the packages of both. *)
let offered ~plugin ~(link : string list Lazy.t) packages (program : Tst.Nodes.Program.t) (cs : Codegen.c_package list) =
  match List.filter (keeps_c_names ~plugin program packages) packages with
  | [] -> Ok []
  | keeping -> (
      match published (Lazy.force link) with
      | Error message -> fail [ Diagnostic.about_invocation message ]
      | Ok published ->
          let seen = Hashtbl.create 64 in
          (* A package's name without its stamp. *)
          let shown id =
            let n = String.length (stamp id) in
            String.sub id n (String.length id - n)
          in
          (* [name] taken by [owner], described by [what]: an error when
             another definition has it. *)
          let take what owner name =
            match Hashtbl.find_opt seen name with
            | None ->
                Hashtbl.replace seen name (what, owner);
                None
            | Some (earlier, other) when earlier = what && other = owner -> None
            | Some (earlier, other) ->
                Some
                  (Diagnostic.about_invocation
                     (Cite.spec "packages.md" [ "8.2" ] @@ Printf.sprintf
                        "`%s` is the C name of %s of the package `%s` and of %s of the package `%s`; each C name occurs once among the exported lambdas and the C of the packages this build exports"
                        name earlier (shown other) what (shown owner)))
          in
          let exported =
            List.filter_map
              (fun (e : Tst.Nodes.Export.t) -> take "an exported lambda" e.package e.symbol)
              program.Tst.Nodes.Program.exports
          in
          let defined (p : Assembly.package) =
            let prefix = c_prefix p.id in
            let own (c : Codegen.c_package) =
              if c.prefix <> prefix then []
              else if c.labels <> None then c.defined
              else
                let module_ (m : Codegen.c_module) = fst (Foreign.Clang.definitions m.bitcode) in
                List.filter (fun n -> not (List.mem n c.thunks)) (List.concat_map module_ (c.sources @ c.glue)) @ c.defined
            in
            List.sort_uniq compare (after prefix published @ List.concat_map own cs)
          in
          let c = List.concat_map (fun (p : Assembly.package) -> List.filter_map (take "a C definition" p.id) (defined p)) keeping in
          match exported @ c with
          | [] -> Ok (List.map (fun (p : Assembly.package) -> c_prefix p.id) keeping)
          | diagnostics -> fail diagnostics)

(* The C code each package of the build compiles into this object, for
   codegen to link (docs/design/ffi.md ffi-F8, ffi-F9): the modules of the package's
   C sources, and of its glue, made for the thunks that [cgt]'s foreign
   calls go through. A stamped dependency's C is in its own objects, and
   only its archives and `system` libraries reach this link. The C globals
   are renamed after the package's symbols: with `!` before the package
   name in a library's object, which fetching stamps, and with no prefix in
   a program's object. *)
let c_modules ?target ?(link = lazy []) ?(hashes = []) ?(plugin = false) ?(alone = false) ~root packages (c : Foreign.package list) program (cgt : Cgt.Nodes.Program.t) =
  let module F = Cgt.Nodes.Foreign in
  (* The packages with the first package's stamp are the project this object
     holds, and an unstamped dependency of a stamped package is compiled in
     with them. Only a library's own unstamped packages are named with the
     `!` placeholder (separate-compilation.md sep-C1, sep-C6), as Cgt names them. *)
  let project = project_stamp packages in
  let prefix id = (if (not root) && project = "" && stamp id = "" then "!" else "") ^ c_prefix id in
  match Codegen.global_prefix ?target () with
  | Error message -> fail [ Diagnostic.about_invocation message ]
  | Ok global_prefix -> (
      let module P = Cgt.Nodes.Plan in
      let plan (p : P.t) =
        let piece = function
          | P.Bytes { zane; c; size } -> Foreign.Glue.Bytes { zane; c; size }
          | P.Span { zane; c; narrow; element } ->
              Foreign.Glue.Span
                {
                  zane;
                  c;
                  narrow;
                  element = (match element with P.In_place { stride } -> Foreign.Glue.In_place stride | P.Struct n -> Foreign.Glue.Struct n);
                }
        in
        let layout (l : P.layout) = { Foreign.Glue.zane_size = l.P.zane_size; c_size = l.P.c_size; pieces = List.map piece l.P.pieces } in
        { Foreign.Glue.top = layout p.P.top; structs = List.map layout p.P.structs }
      in
      let kind = function
        | F.Scalar Cgt.Nodes.Ty.I32 -> Foreign.Glue.Scalar "int32_t"
        | F.Scalar Cgt.Nodes.Ty.I64 -> Foreign.Glue.Scalar "int64_t"
        | F.Scalar Cgt.Nodes.Ty.I8 -> Foreign.Glue.Scalar "uint8_t"
        | F.Scalar Cgt.Nodes.Ty.F32 -> Foreign.Glue.Scalar "float"
        | F.Scalar Cgt.Nodes.Ty.F64 -> Foreign.Glue.Scalar "double"
        (* Default: the C glue takes only these scalar types; any other, a new one included, is a
           compiler bug and stops the build. *)
        | F.Scalar _ -> Diagnostic.bug "codegen: a foreign verb passes C a scalar of a type it does not take"
        | F.Bool -> Foreign.Glue.Bool
        | F.Unit -> Foreign.Glue.Unit
        | F.Terminated -> Foreign.Glue.Terminated
        | F.Converted p -> Foreign.Glue.Converted (plan p)
        | F.Elements { size; align } -> Foreign.Glue.Elements { size; align }
        | F.View | F.Address | F.Value | F.Handle | F.Function -> Foreign.Glue.Same
      in
      let entry ?(label = fun (t : F.t) -> t.F.thunk) (t : F.t) =
        {
          Foreign.Glue.label = global_prefix ^ label t;
          c_function = t.F.c_function;
          params = List.map kind t.F.params;
          (* Only a string result is returned as a view. *)
          result = (match t.F.result with F.View -> Foreign.Glue.Text | r -> kind r);
          states =
            List.map
              (function
                | F.Of_handle slot -> Foreign.Glue.Of_handle slot
                | F.Of_capability identity -> Foreign.Glue.Of_capability identity)
              t.F.states;
          writes = t.F.writes;
          calls_back = List.mem F.Function t.F.params;
        }
      in
      (* A package's C outside its module: the objects assembled from its
         sources that hold assembly, its archives, and its `system`
         libraries, each library named by its row in `c.coda`. *)
      let apart (f : Foreign.package) =
        let coda = Source.Files.in_directory f.Foreign.dir Foreign.Settings.file_name in
        ( List.map
            (fun (a : Foreign.assembled) ->
              ({ Codegen.key = a.source.key; bitcode = a.source.bitcode; files = a.source.includes }, a.object_))
            f.Foreign.assembled,
          List.map
            (fun (a : Foreign.archive) -> { Codegen.digest = a.digest; members = a.members })
            f.Foreign.archives,
          List.map
            (fun (l : Foreign.library) ->
              { Codegen.name = l.name; framework = l.framework; row = Printf.sprintf "row %d of `%s`" l.number coda })
            f.Foreign.libraries )
      in
      (* The C names that the `--link` objects define (Foreign.Objects.read),
         read the first time a stamped dependency's archives need them. *)
      let published = lazy (published (Lazy.force link)) in
      let one (p : Assembly.package) (f : Foreign.package) =
        (* An instance's foreign verbs call its home package's C (packages.md §2.6). *)
        let entries =
          List.filter (fun (t : F.t) -> Assembly.home_of t.F.package = p.Assembly.id) cgt.Cgt.Nodes.Program.foreign
        in
        (* The thunks of a generic verb's instances and of an instance of the
           package itself. *)
        let instances = List.filter (fun (t : F.t) -> t.F.instance || t.F.package <> p.Assembly.id) in
        let objects, archives, libraries = apart f in
        let package ?(sources = []) ?(glue = []) ?(thunks = []) ?(objects = []) ?(archives = []) ?(defined = []) ?labels
            ?(shared = []) () =
          {
            Codegen.prefix = prefix p.Assembly.id;
            sources;
            glue;
            thunks;
            objects;
            archives;
            defined;
            libraries;
            labels;
            keeps_names = keeps_c_names ~plugin program packages p;
            shared_thunks = List.map (fun (t : F.t) -> t.F.thunk) shared;
          }
        in
        (* A stamped dependency's C is in its objects, which link with its
           `system` libraries and its archives. The archives are renamed
           after the C names that those objects define with the package's
           prefix, which are the names the dependency's own build renamed
           (docs/design/ffi.md ffi-F15). *)
        let elsewhere = is_elsewhere ~alone packages p in
        let sibling = elsewhere && stamp p.Assembly.id = project in
        let ( let* ) = Result.bind in
        if elsewhere then
          let* defined =
            if archives = [] then Ok []
            else
              match Lazy.force published with
              | Error message ->
                  Error { Foreign.Compile.diagnostics = [ Diagnostic.about_invocation message ]; sources = [] }
              | Ok names -> Ok (Foreign.object_defined f @ after (prefix p.Assembly.id) names)
          in
          (* The dependency's objects may lack the glue of an instance this
             build uses, since they were built before it: its glue is
             written here, against the C names those objects define under
             the package's prefix. *)
          let fresh = instances entries in
          let* fresh_glue =
            if fresh = [] then Ok []
            else
              Result.map
                (List.map (fun (header, (s : Foreign.Compile.source)) ->
                     { Codegen.key = s.key; bitcode = s.bitcode; files = [ header ] }))
                (Result.bind (Foreign.glue f (List.map entry fresh)) (Foreign.instance_glue f))
          in
          let fresh_thunks = List.map (fun (t : F.t) -> t.F.thunk) fresh in
          let sources_define () =
            List.concat_map (fun (s : Foreign.Compile.source) -> fst (Foreign.Clang.definitions s.bitcode)) f.Foreign.sources
          in
          let kept = List.filter (fun t -> not (List.memq t fresh)) entries in
          let* retained =
            if fresh = [] || sibling then retained_c ~hashes ~sibling ~entry p f kept
            else Ok None
          in
          (* The glue written here and the retained modules are two packages,
             since the object holds the first and never the second. *)
          let written =
            if fresh = [] then []
            else
              let defined = (if archives = [] then Foreign.object_defined f else defined) @ sources_define () in
              [ package ~glue:fresh_glue ~thunks:fresh_thunks ~archives ~defined ~shared:fresh () ]
          in
          match retained with
          | Some (labels, sources, glue) ->
              (* Every C name that the package's sources define, including
                 the sources assembled separately, belongs to the object and
                 is renamed the same way, declarations included: a retained
                 module calls into a source by the name the dependency's
                 objects define it under. *)
              let defined = (if archives = [] then Foreign.object_defined f else defined) @ sources_define () in
              let archives = if fresh = [] then archives else [] in
              Ok
                (written
                @ [ package ~sources ~glue ~thunks:(List.map (fun (t : F.t) -> t.F.thunk) kept) ~archives ~defined
                      ~labels () ])
          | None when fresh <> [] -> Ok written
          | None when archives <> [] -> Ok [ package ~archives ~defined () ]
          | None -> Ok (if libraries = [] then [] else [ package () ])
        else if f.Foreign.sources = [] && objects = [] && archives = [] && entries = [] then
          Ok (if libraries = [] then [] else [ package () ])
        else
          Result.map
            (fun glue ->
              let c_module files (s : Foreign.Compile.source) = { Codegen.key = s.key; bitcode = s.bitcode; files } in
              [
                package
                   ~sources:(List.map (fun (s : Foreign.Compile.source) -> c_module s.includes s) f.Foreign.sources)
                   ~glue:(List.map (fun (header, s) -> c_module [ header ] s) glue)
                   ~thunks:(List.map (fun (t : F.t) -> t.F.thunk) entries)
                   ~shared:(if root then [] else instances entries)
                   ~objects ~archives ~defined:(Foreign.object_defined f) ();
              ])
            (Foreign.glue f (List.map entry entries))
      in
      (* The object's function values that C can call (docs/design/ffi.md
         ffi-F11): the C entries of its lambdas, in one module of their own,
         named after the lambdas' symbols. *)
      let module C = Cgt.Nodes.Callback in
      let rec shape (s : C.shape) =
        match s with
        | C.Truth -> Foreign.Glue.Truth
        | C.Nothing -> Foreign.Glue.Nothing
        | C.Scalar Cgt.Nodes.Ty.I8 -> Foreign.Glue.Value "unsigned char"
        | C.Scalar Cgt.Nodes.Ty.I32 -> Foreign.Glue.Value "int"
        | C.Scalar Cgt.Nodes.Ty.I64 -> Foreign.Glue.Value "long long"
        | C.Scalar Cgt.Nodes.Ty.F32 -> Foreign.Glue.Value "float"
        | C.Scalar Cgt.Nodes.Ty.F64 -> Foreign.Glue.Value "double"
        | C.Record fs -> Foreign.Glue.Record (List.map (fun (f, n) -> (shape f, n)) fs)
        (* With frame references, a list's room counts its elements, and
           frame references also narrow the list's count and room to 32
           bits (Codegen.List_handle). *)
        | C.View { text = true; _ } -> Foreign.Glue.View { unit = 1; narrow = false }
        | C.View { stride; _ } ->
            if Cgt.Ref32.frames () then Foreign.Glue.View { unit = 1; narrow = true }
            else Foreign.Glue.View { unit = stride; narrow = false }
        | C.Elements _ | C.Object _ | C.Held _ -> Foreign.Glue.Pointer
        | C.Context -> Foreign.Glue.Context
        (* A lent list's handle, which the glue gives C as its view. *)
        | C.Lent { convert = None; _ } -> Foreign.Glue.View { unit = 1; narrow = Cgt.Ref32.frames () }
        | C.Lent { convert = Some (c, p); _ } | C.Converted { c; plan = p; _ } ->
            Foreign.Glue.Converted { c = shape c; plan = plan p }
        | C.Span -> Foreign.Glue.Span
        (* Default: a scalar here is never passed to a function value C calls; any scalar, a new
           type included, is a compiler bug and stops the build. *)
        | C.Scalar _ -> Diagnostic.bug "codegen: a function value C calls with a type it does not take"
      in
      let callbacks () =
        let here = List.filter (fun (c : C.t) -> c.C.here) cgt.Cgt.Nodes.Program.callbacks in
        (* An export record's C function has only its export's name. *)
        let p = List.filter (fun (c : C.t) -> not c.C.export) here in
        (* An exported lambda's C function, under its C name, which calls
           the lambda's adapter, whichever object defines the lambda
           (packages.md §8.2). *)
        let exports =
          List.map
            (fun (symbol, name) ->
              let callbacks = cgt.Cgt.Nodes.Program.callbacks in
              let find export = List.find_opt (fun (c : C.t) -> c.C.symbol = symbol && c.C.export = export) callbacks in
              match (find true, find false) with
              | Some c, _ | None, Some c -> (c, name)
              | None, None -> Diagnostic.bug ("codegen: the exported lambda `" ^ name ^ "` has no C entry"))
            cgt.Cgt.Nodes.Program.exports
        in
        if p = [] && exports = [] then Ok []
        else
          let entry ?export (c : C.t) =
            {
              Foreign.Glue.label = global_prefix ^ Option.value ~default:c.C.entry export;
              adapter = global_prefix ^ C.adapter_of c;
              params = List.map shape c.C.takes;
              result = shape c.C.gives;
              export = export <> None;
            }
          in
          Result.map
            (fun (s : Foreign.Compile.source) ->
              let id = match packages with (r : Assembly.package) :: _ -> r.Assembly.id | [] -> "" in
              [
                {
                  Codegen.prefix = prefix id;
                  sources = [];
                  glue = [ { Codegen.key = s.key; bitcode = s.bitcode; files = [] } ];
                  (* An exported lambda's C function keeps its C name. *)
                  thunks = List.map (fun (c : C.t) -> c.C.entry) p @ List.map snd exports;
                  objects = [];
                  archives = [];
                  defined = [];
                  libraries = [];
                  labels = None;
                  keeps_names = false;
                  shared_thunks = [];
                };
              ])
            (Result.bind
               (Result.map_error
                  (fun message -> { Foreign.diagnostics = [ Diagnostic.about_invocation message ]; sources = [] })
                  (Codegen.target_cpu ?target ()))
               (fun cpu ->
                 Foreign.callbacks ~cpu ~target
                   (List.map (fun c -> entry c) p @ List.map (fun (c, name) -> entry ~export:name c) exports)))
      in
      match Foreign.combine ((if c = [] then [] else List.map2 one packages c) @ [ callbacks () ]) with
      | Ok cs -> Ok (List.concat cs)
      | Error { Foreign.diagnostics; sources } -> fail ~sources diagnostics)

(* The handling of the clock readings that a tiered build's `comptime`
   calls make (docs/design/tiers.md tier-T12): tier 0 records them in a file,
   and tier 1 replays that file. *)
type readings = Record of string | Replay of string

(* [readings] in the file, whole: tier 0 writes a file it creates afresh
   beside [file], never one already there, and renames it into place, so
   tier 1 never reads half of it. *)
let write_readings file readings =
  match
    let partial, oc =
      Filename.open_temp_file ~temp_dir:(Filename.dirname file) (Filename.basename file) ".partial"
    in
    let renamed = ref false in
    Fun.protect
      ~finally:(fun () ->
        close_out_noerr oc;
        if not !renamed then try Sys.remove partial with Sys_error _ -> ())
      (fun () ->
        List.iter (fun r -> Printf.fprintf oc "%Ld\n" r) readings;
        close_out oc;
        Sys.rename partial file;
        renamed := true)
  with
  | () -> Ok ()
  | exception Sys_error message -> Error (Printf.sprintf "cannot write the clock readings to %s: %s" file message)

(* The readings in [file], in order, given one at a time. Tier 1 is built
   while tier 0 is, so the first reading waits until tier 0 has put the
   file in place; a program whose `comptime` calls never read the clock
   never waits. A line that is not a reading ends them. A file that cannot
   be read raises [Unreadable], which [comptime] reports. *)
exception Unreadable of string

let replayed file =
  let left = ref None in
  let[@tail_mod_cons] rec parsed = function
    | line :: rest -> (match Int64.of_string_opt line with Some r -> r :: parsed rest | None -> [])
    | [] -> []
  in
  let unreadable message = raise (Unreadable (Printf.sprintf "cannot read the clock readings in %s: %s" file message)) in
  (* Only a file that does not exist yet is waited for: one that [stat]
     cannot reach for another reason is reported at once. *)
  let rec arrived () =
    match Unix.stat file with
    | exception Unix.Unix_error (Unix.ENOENT, _, _) ->
        Unix.sleepf 0.01;
        arrived ()
    | exception Unix.Unix_error (error, _, _) -> unreadable (Unix.error_message error)
    | _ -> (
        match In_channel.with_open_text file In_channel.input_lines with
        | lines -> parsed lines
        | exception Sys_error message -> unreadable message)
  in
  fun () ->
    let readings = match !left with Some r -> r | None -> arrived () in
    match readings with
    | [] ->
        left := Some [];
        None
    | r :: rest ->
        left := Some rest;
        Some r

(* The calls marked `comptime` (docs/design/comptime.md), which every build
   evaluates. Tier 0 writes its readings even when a call fails, so tier 1
   reaches the same failure instead of waiting. *)
let comptime ?target ?(c = []) ?readings ~arguments packages cgt =
  let kept = ref [] in
  let clock =
    match readings with
    | None -> Optimize.Live
    | Some (Record _) -> Optimize.Recorded kept
    | Some (Replay file) -> Optimize.Replayed (replayed file)
  in
  let evaluated modules =
    match Optimize.comptime ~c:modules ~clock ~arguments cgt with
    | Ok cgt -> Ok cgt
    | Error ds -> fail ~sources:(Assembly.sources packages) ds
  in
  let result =
    try
      if cgt.Cgt.Nodes.Program.comptime = [] then Ok (cgt, false)
      else if c = [] then evaluated []
      else
        match Codegen.with_c_modules ?target c evaluated with
        | Ok result -> result
        | Error message -> fail [ Diagnostic.about_invocation message ]
    with Unreadable message -> fail [ Diagnostic.about_invocation message ]
  in
  match readings with
  | Some (Record file) -> (
      match write_readings file (List.rev !kept) with
      | Ok () -> result
      | Error message -> fail [ Diagnostic.about_invocation message ])
  | None | Some (Replay _) -> result

(* The text of each GPU kernel (docs/experiments/gpu-kernels), which every
   build needs, so an unoptimized one makes it too. *)
let kernels cgt = match Kernel.Program.run cgt with Ok cgt -> Ok cgt | Error d -> fail [ d ]

(* Stage 5 (docs/design/optimization.md), which only an optimized build
   runs. A call into C is folded by running [c], the packages' C code
   (docs/design/ffi.md ffi-F16). *)
let optimize ?target ?(c = []) ~optimize cgt =
  if not optimize then Ok cgt
  else if c = [] then Ok (Optimize.run cgt)
  else
    match Codegen.with_c_modules ?target c (fun modules -> Optimize.run ~c:modules cgt) with
    | Ok cgt -> Ok cgt
    | Error message -> fail [ Diagnostic.about_invocation message ]

(* Codegen's own failures -- an unknown target, a link that failed -- are
   about the build, not about any of its files. *)
let built = function Ok v -> Ok v | Error message -> fail [ Diagnostic.about_invocation message ]

(* The program's LLVM module exists only inside [f] (Codegen.with_program).
   When [version] is true, the module is emitted for the optimized passes. *)
let emitted ?target ?pack ?memoize ?c ?tiered ~version regions cgt f =
  Codegen.with_program ?target ?pack ?memoize ~version ?tiered ?fixed_region:regions.fixed
    ?spawned_fixed_region:regions.spawned ?c cgt f

let ir ?target ?pack ?memoize ?c ?(regions = no_regions) ~optimize cgt =
  built
    (emitted ?target ?pack ?memoize ?c ~version:optimize regions cgt (fun m ->
         Result.map (fun () -> Codegen.ir m) (Codegen.prepare ?target ~optimize m)))

(* A plugin's dynamic library (packages.md §8.1). *)
let library ?target ?pack ?memoize ?c ?(regions = no_regions) ?offered ~optimize ~link cgt output =
  built
    (emitted ?target ?pack ?memoize ?c ~tiered:false ~version:optimize regions cgt (fun m ->
         Codegen.dynamic_library ?target ~optimize ~link ?offered m output))

(* A [tiered] build is tier 0 (docs/design/tiers.md). Every build plans its
   memoization the same way, so tier 0 and tier 1 emit the same module. *)
let executable ?target ?pack ?memoize ?c ?(regions = no_regions) ?(tiered = false) ?offered ~optimize ~link cgt output =
  let tier = if tiered then Codegen.Tier0 else Codegen.Plain in
  built
    (emitted ?target ?pack ?memoize ?c ~tiered ~version:(optimize || tiered) regions cgt (fun m ->
         Codegen.executable ?target ~optimize ~tier ~link ?offered m output))

(* Tier 1 of a tiered build, built from the tree that lowering made, without
   stage 5, so tier 1 emits the same module as tier 0. *)
let tier_up ?target ?pack ?memoize ?c ?(regions = no_regions) cgt output =
  built (emitted ?target ?pack ?memoize ?c ~tiered:true ~version:true regions cgt (fun m -> Codegen.shared_library ?target m output))

(* A library's object holds the first of [packages], and also defines that
   package's marker. *)
let object_file ?target ?pack ?memoize ?c ?(regions = no_regions) ?(root = true) ?(packages = []) ~optimize cgt output =
  let marker =
    match packages with
    | (p : Assembly.package) :: _ when not root ->
        Some (object_marker ~library:!Cgt.Ref32.library ((if stamp p.Assembly.id = "" then "!" else "") ^ p.Assembly.id))
    | _ -> None
  in
  built (emitted ?target ?pack ?memoize ?c ~version:optimize regions cgt (fun m -> Codegen.object_file ?target ?marker ~optimize m output))

let bundle_runtime ~target ~optimize dir = built (Codegen.bundle_runtime ~target ~optimize dir)

(* A build without a root is checked and built into an object, never into
   an executable. *)
let buildable = function
  | Some false ->
      fail [ Diagnostic.about_invocation "a build without a root is not built into an executable or a dynamic library; check it with `--check`" ]
  | _ -> Ok ()

(* The output is written only once the whole object has been rewritten, so a
   malformed input leaves nothing behind. *)
let rewrite_object ~random ~stamps ~rewrite ~input ~output =
  let ( let* ) = Result.bind in
  let rewritten =
    let* () =
      match List.find_opt (fun stamp -> not (Rewrite.is_stamp stamp)) stamps with
      | Some stamp -> Error (not_stamp stamp)
      | None -> Ok ()
    in
    let* () =
      match stamps with
      | [ from; to_ ] when not (Rewrite.same_package from to_) ->
          Error (Rewrite.two_packages from to_)
      | _ -> Ok ()
    in
    let* contents =
      match In_channel.with_open_bin input In_channel.input_all with
      | exception Sys_error message -> Error message
      | contents -> Ok contents
    in
    let* rewritten, _ =
      Result.map_error (fun message -> input ^ ": " ^ message) (rewrite contents)
    in
    Result.map_error
      (fun message -> Printf.sprintf "cannot write `%s`: %s" output message)
      (write_replacing ~random ~output rewritten)
  in
  match rewritten with
  | Ok () -> Ok ()
  | Error message -> fail [ Diagnostic.about_invocation message ]

module Build_flags = Build_flags
