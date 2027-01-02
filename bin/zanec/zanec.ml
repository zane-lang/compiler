(* Which tree to print. The CST stays the default because it matches the source
   as written, and a reader checking the parser wants that tree; `--sst` is for
   checking the desugaring, where the interesting part is the syntax that is no
   longer there. *)
type stage = Cst | Sst

open Driver.Build_flags

(* The request the binary was asked to carry out. One file is enough for the
   first two stages, which never look past that file. Semantics takes
   packages instead, which `Driver.Build_flags` reads from the flags of a
   package build. `--lsp` serves the language server over standard input and
   output (docs/design/language-server.md); `--zane PATH` names the `zane`
   that lists a project's builds.

   `--rewrite STAMP INPUT OUTPUT` is a step of fetching, not of a build: it
   writes out a library's object, built under the `!` placeholder, with the
   placeholder turned into the stamp (docs/design/separate-compilation.md
   sep-C9), and rewrites the file of C module hashes beside the object the same
   way (docs/design/ffi.md ffi-F15). `--remap FROM TO INPUT OUTPUT` is the step of remapping: it
   writes out an object with its references to one version of a package
   moved to another version (sep-C11). `--bundle-runtime DIR --target TRIPLE
   [--optimize]` is a step of a release: it compiles the runtime for a target
   into the toolchain's directory of runtimes (docs/design/lowering.md §7).
   `--switches` prints every `ZANE_*` variable the compiler reads, with its
   value in this process and its default ([Switches.report]). *)
type request =
  | File of stage * (string * string)
  | Packages of Driver.Build_flags.t
  | Lsp of string option
  | Rewrite of { stamp : string; input : string; output : string }
  | Remap of { from : string; to_ : string; input : string; output : string }
  | Bundle_runtime of { dir : string; target : string; optimize : bool }
  | Switches

(* A command the binary cannot run: the arguments form no [request], or a
   source file they name cannot be read. Exits with status 2. *)
exception Usage of string option

let read_file path =
  try In_channel.with_open_text path In_channel.input_all
  with Sys_error message -> raise (Usage (Some message))

let usage () = raise (Usage None)

(* A value never starts with `-`, so a value left out cannot swallow the
   next flag. *)
let is_value v = not (String.starts_with ~prefix:"-" v)

let print_usage () =
  prerr_endline "usage: zanec [--cst|--sst] (SOURCE|-)";
  prerr_endline
    "       zanec [--check|--decls|--tst|--cgt|--ll|--build OUT [--tiered]|--library OUT|--object OUT|--tier-up OUT";
  prerr_endline "              |--compile-commands OUT|--url-archives OUT|--reached OUT|--root-kind OUT|--targets OUT|--write-backs OUT]";
  prerr_endline "             [--root|--no-root] [--program-write-backs FILE] [--for-library] [--comptime-readings FILE]";
  prerr_endline
    "             [--target TRIPLE] [--optimize] [--stamp PATH=STAMP ...] [--link FILE ...] [--c-hashes FILE ...]";
  prerr_endline "             [--link-after FILE] [--inputs FILE]";
  prerr_endline "             [--fixed-region BYTES] [--spawned-fixed-region BYTES] [--pack-aggregates] [--no-memoize]";
  prerr_endline "             [--import PACKAGE:PATH=PACKAGE ...] [--build-argument ARGUMENT ...] [--archives DIR]";
  prerr_endline "             --package [[STAMP]PATH=]DIR [--package [[STAMP]PATH=]DIR ...]";
  prerr_endline "       zanec --lsp [--zane PATH]";
  prerr_endline "       zanec --rewrite STAMP INPUT OUTPUT";
  prerr_endline "       zanec --remap FROM TO INPUT OUTPUT";
  prerr_endline "       zanec --bundle-runtime DIR --target TRIPLE [--optimize]";
  prerr_endline "       zanec --switches";
  prerr_endline "       zanec @FILE"

(* The name reported in parse errors travels with the text, so reading from
   standard input still produces a located message. *)
let read = function
  | "-" -> ("<stdin>", In_channel.input_all In_channel.stdin)
  | path -> (path, read_file path)

(* The arguments of the command. `zanec @FILE` takes them all from [FILE], each
   ended by a NUL, for a build whose flags are longer than the system allows
   a command to be: 32,767 characters on Windows. `@FILE` counts only as the
   whole command, and no argument in the file is read as another one, so a value
   that starts with `@` is always itself. *)
let command_line () =
  match List.tl (Array.to_list Sys.argv) with
  | [ file ] when String.starts_with ~prefix:"@" file -> (
      let path = String.sub file 1 (String.length file - 1) in
      try Array.to_list (Arg.read_arg0 path) with Sys_error message -> raise (Usage (Some message)))
  | arguments -> arguments

let arguments () =
  let rec go stage rest =
    match rest with
    | "--cst" :: rest -> go Cst rest
    | "--sst" :: rest -> go Sst rest
    (* `-` is the stdin source, not an option, so it is taken before the guard
       below rejects everything else that starts with a dash. Without that
       guard a mistyped `--ss` reads as a path, and the error names a file the
       author never meant to open rather than the mistyped option. *)
    | [ "-" ] -> File (stage, read "-")
    | [ source ] when not (String.starts_with ~prefix:"-" source) ->
        File (stage, read source)
    | _ -> usage ()
  in
  let compiled_target target =
    try Driver.Build_flags.compiled_target target with Driver.Build_flags.Usage why -> raise (Usage why)
  in
  match command_line () with
  | [ "--rewrite"; stamp; input; output ] when List.for_all is_value [ stamp; input; output ] ->
      Rewrite { stamp; input; output }
  | [ "--remap"; from; to_; input; output ]
    when List.for_all is_value [ from; to_; input; output ] ->
      Remap { from; to_; input; output }
  | [ "--bundle-runtime"; dir; "--target"; target ] when List.for_all is_value [ dir; target ] ->
      Bundle_runtime { dir; target = compiled_target target; optimize = false }
  | [ "--bundle-runtime"; dir; "--target"; target; "--optimize" ] when List.for_all is_value [ dir; target ] ->
      Bundle_runtime { dir; target = compiled_target target; optimize = true }
  | [ "--switches" ] -> Switches
  | [ "--lsp" ] -> Lsp None
  | [ "--lsp"; "--zane"; zane ] when is_value zane -> Lsp (Some zane)
  | flag :: _ as rest when Driver.Build_flags.starts flag -> (
      try Packages (Driver.Build_flags.parse rest) with Driver.Build_flags.Usage why -> raise (Usage why))
  | rest -> go Cst rest

let run_file stage (filename, input) =
  match Cst.parse_recovering filename input with
  | _, (_ :: _ as diagnostics) -> Driver.fail ~sources:[ (filename, input) ] diagnostics
  | cst, [] ->
      let output =
        match stage with
        | Cst -> Cst.to_node cst
        | Sst -> Sst.to_node (Sst.of_cst cst)
      in
      print_string (Tree_graph.render output);
      Ok ()

let ( let* ) = Result.bind

(* Lowering and codegen, once semantics has accepted the program. With
   [alone], the object holds the first package of [packages] and no other
   of its project (docs/design/separate-compilation.md sep-C3). *)
let generate ?(alone = false) ?(settle = fun () -> Ok ()) ~plugin ?link packages c_code build program =
  (* The objects to link, read when they are first needed. A failure to read
     them is reported where the build links them. *)
  let linked = match link with Some link -> link | None -> lazy (Ok build.link) in
  let link = lazy (Result.value (Lazy.force linked) ~default:[]) in
  let* () = match build.view with Object output -> Driver.check_object_output output | _ -> Ok () in
  let root = Option.value build.root ~default:true in
  let target = build.target and optimize = build.optimize and pack = build.pack and memoize = build.memoize in
  (* Only an optimized build retains a dependency's C (docs/design/ffi.md
     ffi-F13), so only an optimized build given the dependency's hashes writes
     the glue again to compare it. *)
  let compare_glue = optimize && build.c_hashes <> [] in
  let* cgt =
    Driver.lower ~regions:build.regions ~compare_glue ?program_write_backs:build.program_write_backs ~plugin ~alone ~root packages
      program
  in
  (* The C is made from the lowered tree, whose thunks and function values
     stage 5 keeps. An optimized build makes the C before stage 5, since
     stage 5 folds calls into the C (docs/design/ffi.md ffi-F16). *)
  let c_of cgt =
    let* hashes = Driver.read_hashes build.c_hashes in
    let hashes = if compare_glue then hashes else [] in
    Driver.c_modules ?target ~link ~hashes ~plugin ~alone ~root packages c_code program cgt
  in
  (* A call marked `comptime` runs in every build, and may call into C, so
     a build with one makes the C before evaluating it. *)
  let marked = cgt.Cgt.Nodes.Program.comptime <> [] in
  let* made = if optimize || marked then Result.map Option.some (c_of cgt) else Ok None in
  let readings =
    Option.map
      (fun file -> match build.view with Tier_up _ -> Driver.Replay file | _ -> Driver.Record file)
      build.comptime_readings
  in
  let* () = if marked then settle () else Ok () in
  let* cgt, read_arguments =
    Driver.comptime ?target ?c:made ?readings ~arguments:build.build_arguments packages cgt
  in
  let* cgt = Driver.kernels cgt in
  let* cgt = Driver.optimize ?target ?c:(if optimize then made else None) ~optimize cgt in
  let c () = match made with Some c -> Ok c | None -> c_of cgt in
  match build.view with
  | Cgt ->
      print_string (Tree_graph.render (Cgt.to_node cgt));
      Ok ()
  | Ir ->
      let* c = c () in
      let* ir = Driver.ir ?target ~pack ~memoize ~c ~regions:build.regions ~optimize cgt in
      print_string ir;
      Ok ()
  | Library output ->
      let* c = c () in
      let* objects = Lazy.force linked in
      let* offered = Driver.offered ~plugin ~link packages program c in
      Driver.library ?target ~pack ~memoize ~c ~regions:build.regions ~offered ~optimize ~link:objects cgt output
  | Build output ->
      let* c = c () in
      let* objects = Lazy.force linked in
      let* offered = Driver.offered ~plugin ~link packages program c in
      let* () = settle () in
      Driver.executable ?target ~pack ~memoize ~c ~regions:build.regions ~tiered:build.tiered ~offered ~optimize
        ~link:objects cgt output
  | Tier_up output ->
      let* c = c () in
      Driver.tier_up ?target ~pack ~memoize ~c ~regions:build.regions cgt output
  | Object output ->
      let* c = c () in
      let* () = Driver.object_file ?target ~pack ~memoize ~c ~regions:build.regions ~root ~packages ~optimize cgt output in
      let* () = Driver.write_hashes ~output (Driver.hashes_of ~alone packages c_code c) in
      Driver.write_arguments_marker ~output ~read:read_arguments
  | Assembled | Check | Declarations | Typed | Compile_commands _ | Url_archives _ | Reached _ | Root_kind _ | Targets _ | Write_backs _ -> Ok ()

(* A library's object file for each package of its project, the first at the
   path `--object` gives and each other beside it. A program's build then
   links only those of the packages it reaches (sep-C7), and a plugin's build
   those written with `--for-library` (sep-C3). *)
let generate_objects packages c_code build program output =
  let one (p : Tst.Assembly.package) output =
    let packages, c_code, program = Driver.led_by p packages c_code program in
    generate ~alone:true ~plugin:false packages c_code { build with Driver.Build_flags.view = Object output } program
  in
  List.fold_left
    (fun result (p, output) ->
      let* () = result in
      one p output)
    (Ok ())
    (Driver.library_objects packages output)

(* Without `--root` or `--no-root`, the root needs its `main`, or the
   exports of a plugin package, once the program is lowered, since lowering
   starts from them (packages.md §8.1). *)
let needs_entry build =
  match (build.root, build.view) with
  | Some true, _ | None, (Cgt | Ir | Build _ | Library _ | Object _ | Tier_up _ | Write_backs _) -> true
  | Some false, _ | None, (Assembled | Check | Declarations | Typed | Compile_commands _ | Url_archives _ | Reached _ | Root_kind _ | Targets _) -> false

(* What the view builds the root into. *)
let built_into = function
  | Build _ | Object _ | Tier_up _ -> `Executable
  | Library _ -> `Library
  | Assembled | Check | Declarations | Typed | Cgt | Ir | Compile_commands _ | Url_archives _ | Reached _ | Root_kind _ | Targets _ | Write_backs _ -> `Other

(* No tree is printed when semantics found a problem, since neither tree view
   can show a tree with holes in it. *)
let run_packages build =
  (* The memory layout depends on the target (Cgt.Ref32), which is known
     before anything is lowered. *)
  Cgt.Ref32.target := build.target;
  Cgt.Ref32.library := (match build.view with Library _ -> true | _ -> build.for_library);
  let* () = match build.view with Build _ | Library _ | Tier_up _ -> Driver.buildable build.root | _ -> Ok () in
  let root = Option.value build.root ~default:true in
  let assembled ?(reached = true) () = Driver.assemble ~root ~imports:build.imports ~reached ~stamps:build.stamps build.packages in
  match build.view with
  | Url_archives output -> Driver.url_archives ?target:build.target ~stamps:build.stamps build.packages output
  | Reached output ->
      let* packages = assembled () in
      Driver.reached_packages packages output
  | Root_kind output ->
      let* packages = assembled () in
      Driver.write_root_kind packages output
  | Targets output ->
      let* packages = assembled ~reached:root () in
      Driver.write_targets ?target:build.target ~root packages output
  | Assembled ->
      let* packages = assembled () in
      print_string (Tree_graph.render (Tst.Assembly.to_node packages));
      Ok ()
  (* An editor edits every package of the project, reached or not. *)
  | Compile_commands output ->
      let* packages = assembled ~reached:false () in
      Driver.compile_commands ?target:build.target packages output
  | Check | Declarations | Typed | Cgt | Ir | Build _ | Library _ | Object _ | Tier_up _ | Write_backs _ -> (
      let* packages = assembled () in
      let* c = Driver.c_code ?target:build.target ?archives:build.archives packages in
      let ahead = build.tiered in
      let* program, settle = Driver.check_ahead ~ahead ~c packages in
      (* An error raised before the check has settled may follow from a
         problem the check has yet to report, so that problem is reported
         instead. *)
      let settling run =
        match run () with
        | Ok _ as made -> made
        | Error _ as failed -> Result.bind (settle ()) (fun () -> failed)
        | exception e -> Result.bind (settle ()) (fun () -> raise e)
      in
      settling @@ fun () ->
      let* kind = if needs_entry build then Driver.root_kind program else Ok Driver.Program in
      let* () = Driver.built_as kind (built_into build.view) in
      let plugin = kind = Driver.Plugin in
      match build.view with
      | Check -> Ok ()
      | Write_backs output -> Driver.write_backs packages program ~output
      | Declarations | Typed ->
          print_string (Tree_graph.render (Tst.to_node ~bodies:(build.view = Typed) program));
          Ok ()
      | Object output when not root -> generate_objects packages c build program output
      | _ ->
          let* () =
            match build.link_after with
            | Some output ->
                let* () = Driver.reached_packages packages (output ^ ".reached") in
                Driver.write_backs packages program ~output
            | None -> Ok ()
          in
          let* link =
            match build.link_after with
            | Some _ -> Ok (lazy (Driver.reached_objects packages (In_channel.input_lines In_channel.stdin)))
            | None -> Result.map (fun link -> lazy (Ok link)) (Driver.reached_objects packages build.link)
          in
          let* () = generate ~settle ~plugin ~link packages c build program in
          match build.inputs with
          | Some output -> Driver.list_inputs packages c ~link:(Result.value (Lazy.force link) ~default:[]) ~output
          | None -> Ok ())

(* The only place the binary exits: 0 when the run did what it was asked,
   1 when the compiler refused the program, 2 for a command it cannot run,
   and 3 for a broken invariant, the compiler's own fault. Any other
   exception that escapes a stage also marks a broken invariant. The binary
   ends each line it writes with `\n` on every system, as the programs it
   builds do (docs/design/platforms.md): Windows's text mode would end each
   line with `\r\n`. *)
let () =
  set_binary_mode_out stdout true;
  set_binary_mode_out stderr true;
  let internal ?span message =
    prerr_string (Diagnostic.render_internal ?span message);
    3
  in
  let status =
    try
      let result =
        match arguments () with
        | File (stage, input) -> run_file stage input
        | Packages build -> run_packages build
        | Lsp zane ->
            Language_server.Server.run ?zane ();
            Ok ()
        | Rewrite { stamp; input; output } ->
            Driver.rewrite_object ~random:(Random.State.make_self_init ()) ~stamps:[ stamp ]
              ~rewrite:(fun text ->
                if Foreign.Hashes.is text then Foreign.Hashes.rewrite ~stamp text else Rewrite.rewrite ~stamp text)
              ~input ~output
        | Remap { from; to_; input; output } ->
            Driver.rewrite_object ~random:(Random.State.make_self_init ()) ~stamps:[ from; to_ ]
              ~rewrite:(Rewrite.remap ~from ~to_) ~input ~output
        | Bundle_runtime { dir; target; optimize } ->
            Cgt.Ref32.target := Some target;
            Driver.bundle_runtime ~target ~optimize dir
        | Switches ->
            List.iter print_endline (Switches.report ());
            Ok ()
      in
      match result with
      | Ok () -> 0
      | Error failure ->
          List.iter prerr_string (Driver.render failure);
          1
    with
    | Usage message ->
        (match message with Some m -> prerr_endline m | None -> print_usage ());
        2
    | Diagnostic.Internal { span; message } -> internal ?span message
    | Stack_overflow -> internal Diagnostic.stack_overflow
    | e ->
        (* With OCAMLRUNPARAM=b, the backtrace of where the exception was raised. *)
        let backtrace = Printexc.get_backtrace () in
        internal
          (if backtrace = "" then Printexc.to_string e else Printexc.to_string e ^ "\n" ^ backtrace)
  in
  exit status
