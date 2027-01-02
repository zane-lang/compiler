(* What the server knows about the files an editor works on: the open
   documents, the builds of each project, and each build's last analysis
   (docs/design/language-server.md). *)

module Assembly = Tst.Assembly
module Span = Source.Span

(* A file the editor has open. [parsed] is its last text that parsed, which
   the build reads while the current text does not parse (lsp-D7), and
   [parse_errors] every syntax error in the current text, in source order.
   [unpublished] holds from an edit that adds, changes or removes syntax
   errors until the server publishes them (lsp-D19). *)
type document = {
  path : string;
  mutable text : string;
  mutable version : int;
  mutable parsed : string option;
  mutable parse_errors : Diagnostic.t list;
  mutable unpublished : bool;
}

(* One build of a project, as `zane builds` lists it. *)
type build = {
  label : string;
  flags : Driver.Build_flags.t;
  (* The directory of each package, as an absolute path without symbolic
     links: what a document's path is compared with. *)
  dirs : string list;
  (* The interfaces of the packages' C code, compiled when the build loads
     and again when a C file of the build is saved (lsp-D12). *)
  mutable c : c_code;
  mutable c_problems : Diagnostic.t list;
  mutable analysis : analysis option;
  mutable stale : bool;
  (* Whether the last check of the current inputs failed, so [analysis] is
     an earlier one: answers may read it, a rename may not. *)
  mutable failed : bool;
}

(* A build's C code: not compiled yet, compiled, or refused, which is not
   tried again until a C file changes. Each result is that of the packages in
   the directories it names, so an import that reaches another package
   compiles the C again. *)
and c_code = Not_compiled | Compiled of string list * Foreign.package list | Refused of string list

and analysis = {
  packages : Assembly.package list;
  (* The text each file had when the build read it. *)
  texts : (string, string) Hashtbl.t;
  result : Driver.analysis option;
  (* Every problem, by the path it points into; a problem with no file under
     the empty path. *)
  problems : Diagnostic.t list;
}

type project = {
  root : string;
  mutable builds : build list;
  (* Where the builds came from: `zane builds` in [root], or the client's
     initialization options. *)
  listed_by_zane : bool;
  (* What `zane builds` reported when it failed. *)
  mutable listing_error : string option;
  (* What the last `zane builds` read, also when it failed. *)
  mutable listing : Listing.t;
}

type t = {
  documents : (string, document) Hashtbl.t;
  mutable projects : project list;
  (* The `zane` that lists a project's builds. *)
  zane : string option;
  (* Builds the client gave, which serve every file in their packages. *)
  mutable given : project option;
  (* The trees of the files read so far, which every check shares. *)
  trees : Assembly.trees;
  log : string -> unit;
}

let create ~zane ~log = { documents = Hashtbl.create 16; projects = []; zane; given = None; trees = Hashtbl.create 64; log }

let absolute path = if Filename.is_relative path then Filename.concat (Sys.getcwd ()) path else path

(* A directory as the server compares directories: absolute, and without
   symbolic links when it exists. *)
let canonical_dir path =
  let path = absolute path in
  match Unix.realpath path with real -> real | exception Unix.Unix_error _ -> path

(* A file as the server compares files: its name, in its directory's
   canonical path, joined as a build joins a package directory and a file's
   name. The file's own name stays, so a link `main.zn` to `main.src` is the
   file `main.zn` that its package reads, and on Windows the separator is the
   separator the build writes. *)
let canonical path =
  let path = absolute path in
  Source.Files.in_directory (canonical_dir (Filename.dirname path)) (Filename.basename path)

(* ---------------------------------------------------------------------- *)
(* Documents                                                              *)
(* ---------------------------------------------------------------------- *)

let reparse (d : document) =
  let before = d.parse_errors in
  (match Cst.parse_recovering d.path d.text with
  | _, [] ->
      d.parsed <- Some d.text;
      d.parse_errors <- []
  | _, errors -> d.parse_errors <- errors
  | exception _ -> ());
  if before <> [] || d.parse_errors <> [] then d.unpublished <- true

let open_document t ~path ~text ~version =
  let d = { path; text; version; parsed = None; parse_errors = []; unpublished = true } in
  reparse d;
  Hashtbl.replace t.documents path d;
  d

(* The text of a file: the editor's, when it holds the file open. *)
let text_of t path =
  match Hashtbl.find_opt t.documents path with
  | Some d -> Some d.text
  | None -> ( try Some (In_channel.with_open_bin path In_channel.input_all) with Sys_error _ -> None)

(* ---------------------------------------------------------------------- *)
(* Builds                                                                 *)
(* ---------------------------------------------------------------------- *)

let make_build label flags =
  match Driver.Build_flags.parse flags with
  | exception Driver.Build_flags.Usage _ -> None
  | flags ->
      let dirs = List.map (fun (r : Assembly.request) -> canonical_dir r.Assembly.directory) flags.Driver.Build_flags.packages in
      let packages = List.map2 (fun (r : Assembly.request) dir -> { r with Assembly.directory = dir }) flags.packages dirs in
      Some { label; flags = { flags with packages }; dirs; c = Not_compiled; c_problems = []; analysis = None; stale = true; failed = false }

(* Builds as JSON gives them: [{"label": ..., "flags": [...]}, ...]. *)
let builds_of_json (json : Yojson.Safe.t) =
  let one = function
    | `Assoc fields -> (
        let label = match List.assoc_opt "label" fields with Some (`String s) -> s | _ -> "build" in
        match List.assoc_opt "flags" fields with
        | Some (`List flags) ->
            make_build label (List.filter_map (function `String s -> Some s | _ -> None) flags)
        | _ -> None)
    | _ -> None
  in
  match json with
  | `Assoc fields -> (
      match List.assoc_opt "builds" fields with Some (`List l) -> List.filter_map one l | _ -> [])
  | `List l -> List.filter_map one l
  | _ -> []

(* Runs `zane builds` in [root] and reads what it prints. Its progress and
   problems go to standard error, which the editor keeps as the server's
   log. Its standard input is empty: the server's own carries the editor's
   messages, which `zane` must not read. *)
let list_builds ~zane root =
  let nothing = Unix.openfile (if Sys.win32 then "NUL" else "/dev/null") [ Unix.O_RDONLY; Unix.O_CLOEXEC ] 0 in
  let out_read, out_write =
    try Unix.pipe ~cloexec:true ()
    with e ->
      Unix.close nothing;
      raise e
  in
  let previous = Sys.getcwd () in
  match
    Fun.protect
      ~finally:(fun () -> Sys.chdir previous)
      (fun () ->
        Sys.chdir root;
        Unix.create_process zane [| zane; "builds" |] nothing out_write Unix.stderr)
  with
  | exception Unix.Unix_error (e, _, _) ->
      Unix.close nothing;
      Unix.close out_read;
      Unix.close out_write;
      Error (Printf.sprintf "`%s builds` could not be started: %s" zane (Unix.error_message e))
  | exception Sys_error message ->
      Unix.close nothing;
      Unix.close out_read;
      Unix.close out_write;
      Error message
  | pid -> (
      Unix.close nothing;
      Unix.close out_write;
      let ic = Unix.in_channel_of_descr out_read in
      let output =
        Fun.protect ~finally:(fun () -> In_channel.close ic) (fun () -> try Ok (In_channel.input_all ic) with Sys_error m -> Error m)
      in
      match (Unix.waitpid [] pid, output) with
      | _, Error message -> Error (Printf.sprintf "`zane builds` could not be read: %s" message)
      | (_, Unix.WEXITED 0), Ok output -> (
          match Yojson.Safe.from_string output with
          | json -> Ok (builds_of_json json)
          | exception Yojson.Json_error message -> Error ("`zane builds` printed no list of builds: " ^ message))
      | _ -> Error (Printf.sprintf "`zane builds` failed in %s; run `zane check` there for the reason" root))

(* The nearest directory, the file's own or one above it, that holds a
   project's manifest. *)
let project_root path =
  let rec up dir =
    if Sys.file_exists (Filename.concat dir "zane.coda") then Some dir
    else
      let parent = Filename.dirname dir in
      if String.equal parent dir then None else up parent
  in
  up (Filename.dirname path)

(* Lists the builds of [p] with `zane builds`, and records what the list was
   made from. The project and the dependencies known so far are read before
   the command runs, so a change made while it runs shows as a change later.
   A dependency that the command names for the first time is read after it.
   When the command fails, [p] keeps its previous builds. *)
let list_project t (p : project) zane =
  let known = Listing.read (List.sort_uniq String.compare (p.root :: List.map fst p.listing)) in
  (match list_builds ~zane p.root with
  | Ok builds ->
      p.builds <- builds;
      p.listing_error <- None
  | Error message ->
      t.log message;
      p.listing_error <- Some message);
  let roots =
    List.concat_map (fun b -> List.filter_map project_root b.dirs) p.builds
    |> List.map canonical_dir
    |> List.cons p.root
    |> List.sort_uniq String.compare
  in
  let known, added =
    List.partition_map
      (fun root -> match List.assoc_opt root known with Some entries -> Either.Left (root, entries) | None -> Either.Right root)
      roots
  in
  p.listing <- known @ Listing.read added

let load_project t root =
  let p = { root; builds = []; listed_by_zane = Option.is_some t.zane; listing_error = None; listing = [] } in
  (match t.zane with
  | None -> p.listing_error <- Some "no `zane` to list the project's builds"
  | Some zane -> list_project t p zane);
  t.projects <- p :: t.projects;
  p

let reload_project t (p : project) = if p.listed_by_zane then Option.iter (list_project t p) t.zane

(* Lists again the builds of each project whose manifests or package
   directories changed since its last list, and returns whether any did. *)
let relist t =
  let changed = List.filter (fun p -> p.listed_by_zane && not (Listing.current p.listing)) t.projects in
  List.iter (reload_project t) changed;
  changed <> []

let holds (b : build) path =
  let dir = canonical_dir (Filename.dirname path) in
  List.exists (String.equal dir) b.dirs

(* The project a file belongs to: the client's builds when one of them holds
   it, and otherwise the project of its nearest manifest. *)
let project_of t path =
  match t.given with
  | Some p when List.exists (fun b -> holds b path) p.builds -> Some p
  | _ -> (
      match project_root path with
      | None -> None
      | Some root -> (
          let root = canonical_dir root in
          match List.find_opt (fun p -> String.equal p.root root) t.projects with
          | Some p -> Some p
          | None -> Some (load_project t root)))

(* The build a file is checked in: the first that holds it (lsp-D4). *)
let build_of t path =
  match project_of t path with
  | None -> None
  | Some p -> Option.map (fun b -> (p, b)) (List.find_opt (fun b -> holds b path) p.builds)

(* The packages that the package of the file at [path] may import in [b],
   each as the import path that names it (packages.md §3.1) and its identity,
   read from the build's flags as [Env.resolve_key] reads a path: by the
   package's import keys when the build gives any, and by name otherwise. The
   first package of a build with a root is the root, which no package imports. *)
let importable (b : build) path =
  let { Driver.Build_flags.packages; stamps; imports; root; _ } = b.flags in
  let id (r : Assembly.request) =
    match r.Assembly.stamp with
    | Some _ -> Assembly.id_of r
    | None -> Assembly.id_of { r with Assembly.stamp = List.assoc_opt (Assembly.path_of r) stamps }
  in
  let dir = canonical_dir (Filename.dirname path) in
  match List.find_opt (fun (r : Assembly.request) -> String.equal r.Assembly.directory dir) packages with
  | None -> []
  | Some own when imports <> [] ->
      List.filter_map (fun (from, key, target) -> if from = id own && target <> from then Some (key, target) else None) imports
  | Some own ->
      let named name = List.filter (fun r -> String.equal (Assembly.name_of r) name) packages in
      (* A name that two packages share imports neither of them. *)
      let unique r = List.length (named (Assembly.name_of r)) = 1 in
      List.filteri (fun i _ -> i > 0 || root = Some false) packages
      |> List.filter_map (fun r -> if id r = id own || not (unique r) then None else Some (Assembly.name_of r, id r))

(* ---------------------------------------------------------------------- *)
(* Analysis                                                               *)
(* ---------------------------------------------------------------------- *)

(* The text a build reads for an open document: its current text when that
   parses, and otherwise the last text that did. *)
let build_text (d : document) = match (d.parse_errors, d.parsed) with _ :: _, Some good -> good | _ -> d.text

let buffers ?(override = []) t =
  Hashtbl.fold
    (fun path (d : document) acc ->
      if List.mem_assoc path override then acc
      else (path, build_text d) :: acc)
    t.documents override

let c_code t (b : build) packages =
  let dirs = List.map (fun (p : Assembly.package) -> p.Assembly.dir) packages in
  match b.c with
  | Compiled (of_, c) when of_ = dirs -> Some c
  | Refused of_ when of_ = dirs -> None
  | Not_compiled | Compiled _ | Refused _ -> (
      match Driver.c_code ?target:b.flags.target ?archives:b.flags.archives packages with
      | Ok c ->
          b.c <- Compiled (dirs, c);
          b.c_problems <- [];
          Some c
      | Error { Driver.diagnostics; _ } ->
          t.log "the build's C code did not compile";
          b.c <- Refused dirs;
          b.c_problems <- diagnostics;
          None
      | exception e ->
          t.log ("compiling the build's C code failed: " ^ Printexc.to_string e);
          b.c <- Refused dirs;
          b.c_problems <- [];
          None)

(* The C compiled for exactly [packages], if any was. *)
let compiled_c (b : build) packages =
  match b.c with
  | Compiled (of_, c) when of_ = List.map (fun (p : Assembly.package) -> p.Assembly.dir) packages -> Some c
  | Not_compiled | Compiled _ | Refused _ -> None

(* The directories of the open documents, whose paths are canonical already
   ([canonical]). *)
let open_directories t =
  Hashtbl.fold (fun path _ acc -> Filename.dirname path :: acc) t.documents [] |> List.sort_uniq String.compare

(* Runs the build over the current buffers. `zane builds` lists every package
   that a build may import, and the check takes the packages the build
   reaches and those with an open file (lsp-D19). [override] replaces the text of
   files for this run alone, as a completion's placeholder does. *)
let analyze ?override ?placeholder t (b : build) =
  let flags = b.flags in
  let root = Option.value flags.Driver.Build_flags.root ~default:true in
  let buffers = buffers ?override t in
  match Driver.assemble ~buffers ~trees:t.trees ~root ~reached:true ~also:(open_directories t) ~imports:flags.imports ~stamps:flags.stamps flags.packages with
  | Error { Driver.diagnostics; sources } ->
      let texts = Hashtbl.create 16 in
      List.iter (fun (p, s) -> Hashtbl.replace texts p s) sources;
      { packages = []; texts; result = None; problems = diagnostics }
  | Ok packages ->
      let texts = Hashtbl.create 64 in
      List.iter (fun (p, s) -> Hashtbl.replace texts p s) (Assembly.sources packages);
      let c = if placeholder = None then c_code t b packages else compiled_c b packages in
      let result = Driver.analyze ?c ?placeholder packages in
      { packages; texts; result = Some result; problems = b.c_problems @ result.Driver.diagnostics }

let ensure t (b : build) =
  match (b.analysis, b.stale) with
  | a, false -> a
  | _ ->
      let a =
        try Some (analyze t b) with
        | Diagnostic.Internal { span; message } ->
            t.log (Diagnostic.render_internal ?span message);
            None
        | Stack_overflow ->
            t.log (Diagnostic.headline Diagnostic.stack_overflow);
            None
      in
      (* A failed check is not retried until the inputs change again, since
         it would fail the same way; until then answers read the last
         analysis that succeeded. *)
      (match a with Some a -> b.analysis <- Some a | None -> ());
      b.stale <- false;
      b.failed <- Option.is_none a;
      b.analysis

(* Marks every build that holds [path] as needing a new check. *)
let touch t path =
  let mark (p : project) = List.iter (fun b -> if holds b path then b.stale <- true) p.builds in
  List.iter mark t.projects;
  Option.iter mark t.given

(* Marks every build that holds [d] and last read another text for it than it
   would read now. A build that read the same text would give the same result
   (lsp-D19). *)
let touch_document t (d : document) =
  let read_now b =
    match b.analysis with
    | Some a -> (not b.failed) && Hashtbl.find_opt a.texts d.path = Some (build_text d)
    | None -> false
  in
  let mark (p : project) = List.iter (fun b -> if holds b d.path && not (read_now b) then b.stale <- true) p.builds in
  List.iter mark t.projects;
  Option.iter mark t.given

let all_projects t = Option.to_list t.given @ t.projects
