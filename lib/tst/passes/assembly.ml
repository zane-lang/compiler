(* The input to semantics: every package in the build, each one the files of
   its directory, parsed and desugared.

   Stages 1 and 2 never look past a file, so the binary could hand them one
   file. Stage 3 cannot work that way. A package is "one order-independent
   compilation unit" made of every file in its directory (packages.md §2.3), an
   identifier in one file resolves to a declaration in another, and `Int` is a
   declaration in `core`, which is a package like any other. So this is the
   first place files are grouped: by directory, into packages. A package's name
   is the `name` its manifest gives it (§2.1), which the driver passes along;
   when it passes none, the directory's basename stands in, which is how the
   test fixtures name their packages. See docs/design/semantics.md §2.

   The driver decides where the directories come from. Fetching and the
   manifest (dependencies.md) are not modelled; a build is the list of
   directories it was given, and the first of them is the root (packages.md
   §6.1). A package given a stamp is one version of a published package
   (dependencies.md §6.1), and its identity is its stamped name, so two
   versions of one package, or two packages of one name, are two packages of
   the build (§11, docs/design/separate-compilation.md sep-C10). *)

module Span = Source.Span

type file = {
  path : string;
  (* Kept for rendering a diagnostic against this file later:
     [Diagnostic.render] needs the text a span points into. *)
  source : string;
  sst : Sst.Nodes.Package.t;
}

type package = {
  (* The package's identity in the build: its name, after its stamp when it
     has one. The identity is unique within a build, and the package's
     symbols are named by it. *)
  id : string;
  (* The name the package's manifest gives it, which its files declare. *)
  name : string;
  dir : string;
  is_root : bool;
  files : file list;
  (* A parameterized package's parameters (packages.md §2.6), as its files'
     package lines write them; empty for any other package. *)
  params : Sst.Nodes.Generic_param.t list;
  (* The packages that this package's imports name, each as the import key
     and the imported package's [id], when the driver gives them. *)
  imports : (string * string) list;
  (* Whether the driver gave the build's imports at all. If it did, a package
     imports through its keys alone, and a package given no keys imports
     nothing; otherwise an import names a package by its name. *)
  keyed : bool;
}

(* A problem, with the text of the file it points into when there is such a
   file: a package that failed to load is not part of the build, so its
   files' text travels with the problem for the caret to be drawn under. *)
type problem = Diagnostic.t * Source.Files.t

(* Every problem a build ran into, and the text the problems point into. *)
type failure = { diagnostics : Diagnostic.t list; sources : Source.Files.t }

let in_directory dir message = (Diagnostic.in_directory dir message, [])

(* The file system's error message, without the path it starts with:
   [Sys_error] messages read "PATH: reason", and a problem already names its
   path. *)
let reason ~path message =
  let prefix = path ^ ": " in
  if String.starts_with ~prefix message then
    String.sub message (String.length prefix)
      (String.length message - String.length prefix)
  else message

let source_extension = ".zn"

(* The home package of a package identity: the identity itself, but for an
   instance of a parameterized package, whose identity carries its
   arguments in `[ ]` after its home's (packages.md §2.6). No package's own
   identity holds a `[`. *)
let home_of = Env.home_of

(* An empty span at the start of the file, for a report about a declaration
   that was not written at all. *)
let file_start path =
  let position =
    { Lexing.pos_fname = path; pos_lnum = 1; pos_bol = 0; pos_cnum = 0 }
  in
  Span.of_loc (position, position)

(* The files that make up the package: those "directly in" its directory
   (§2.3), so a subdirectory is some other package and not part of this one.
   Sorted because a golden file should not depend on the order the file
   system lists them in -- and file order is "semantically irrelevant"
   anyway, so no order is more correct than another. *)
(* [buffers] is the text an editor holds for a file, by path, which the
   language server reads instead of the file (docs/design/language-server.md).
   A buffer whose file was never saved is still a file of its
   directory. *)
let source_files ?(buffers = []) dir =
  (* An entry that cannot be examined, such as a dangling link, is kept as a
     file: reading it is what fails, and that failure is reported against its
     path like any other file's. *)
  let is_directory path = try Sys.is_directory path with Sys_error _ -> false in
  let on_disk =
    Sys.readdir dir |> Array.to_list
    |> List.filter (fun entry ->
           Filename.check_suffix entry source_extension
           && not (is_directory (Filename.concat dir entry)))
  in
  let unsaved =
    List.filter_map
      (fun (path, _) ->
        let entry = Filename.basename path in
        if Filename.check_suffix entry source_extension
           && String.equal (Source.Files.in_directory dir entry) path
           && not (List.mem entry on_disk)
        then Some entry
        else None)
      buffers
  in
  on_disk @ unsaved
  |> List.sort String.compare
  |> List.map (Source.Files.in_directory dir)

(* Every result, if every part succeeded; otherwise every problem, from every
   part that failed. One pass over the results splits them as it goes. *)
let all_or_problems results =
  match
    List.partition_map
      (function Ok value -> Either.Left value | Error problems -> Right problems)
      results
  with
  | values, [] -> Ok values
  | _, problems -> Error (List.concat problems)

let read_file path = In_channel.with_open_bin path In_channel.input_all

(* §2.2: every file "**MUST** begin with a `package packageName` declaration
   whose name exactly matches" the package's name. The grammar accepts a
   `package` line anywhere at package scope, so "begin with" and "exactly one"
   are both checked here. *)
let check_package_line ~name ~given ~path ~source (cst : Cst.Nodes.Package.t) =
  let problem span message =
    (Diagnostic.error span message, [ (path, source) ])
  in
  let package_lines =
    List.filter_map
      (fun (decl : Cst.Nodes.Decl.t) ->
        match decl.Cst.Nodes.Decl.node with
        | Cst.Nodes.Decl.Package { name = declared; _ } -> Some (decl, declared)
        | _ -> None)
      cst.Cst.Nodes.Package.decls
  in
  let first_is_package =
    match cst.Cst.Nodes.Package.decls with
    | { Cst.Nodes.Decl.node = Cst.Nodes.Decl.Package _; _ } :: _ -> true
    | _ -> false
  in
  match package_lines with
  | [] ->
      [
        problem (file_start path)
          (if given then
             Printf.sprintf "a source file must begin with `package %s;`, the name of its package"
               name
           else
             Printf.sprintf
               "a source file must begin with `package %s;`, the name of its \
                directory"
               name);
      ]
  | (first, declared) :: rest ->
      let placement =
        if first_is_package then []
        else
          [
            problem first.Cst.Nodes.Decl.span
              "the `package` declaration must be the first declaration in the \
               file";
          ]
      in
      let mismatch =
        if String.equal declared.Cst.Nodes.Name.text name then []
        else
          [
            problem declared.Cst.Nodes.Name.span
              (Printf.sprintf
                 (if given then
                    "this file is in the package `%s`, so it must declare `package %s;`"
                  else
                    "this file is in the directory `%s`, so it must declare \
                     `package %s;`")
                 name name);
          ]
      in
      let repeated =
        List.map
          (fun ((decl : Cst.Nodes.Decl.t), _) ->
            problem decl.Cst.Nodes.Decl.span
              "a file declares its package once")
          rest
      in
      placement @ mismatch @ repeated

(* The parameter list a file's package line writes (packages.md §2.6). *)
let params_of (f : file) =
  List.find_map
    (fun (d : Sst.Nodes.Decl.t) ->
      match d.Sst.Nodes.Decl.node with
      | Sst.Nodes.Decl.Package { params; _ } -> Some params
      (* Default: only a package line carries the package's parameters. *)
      | _ -> None)
    f.sst.Sst.Nodes.Package.decls
  |> Option.value ~default:[]

(* A parameter as the parser read it, `App AppKind` or `n @concepts$Int`,
   whatever spacing or comments the file writes in it: what two files'
   lists are compared by. `and` and `or` are parenthesized, so two lists
   that group a kind differently differ. *)
let param_text (p : Sst.Nodes.Generic_param.t) =
  let module N = Sst.Nodes in
  let rec name (n : N.Name_type.t) =
    match n.N.Name_type.node with
    | N.Name_type.Ident i -> i.N.Name.text
    | N.Name_type.Qualified { package; args; ident } -> package.N.Name.text ^ instance_args args ^ "$" ^ ident.N.Name.text
    | N.Name_type.Intrinsic { package; ident } -> "@" ^ package.N.Name.text ^ "$" ^ ident.N.Name.text
    | N.Name_type.Member { owner; member } -> name owner ^ "." ^ member.N.Name.text
  and instance_args = function
    | [] -> ""
    | args -> "[" ^ String.concat ", " (List.map instance_arg args) ^ "]"
  and instance_arg (a : N.Name_type.instance_arg) =
    match a.N.Name_type.arg with
    | N.Name_type.Arg_type (t, args) -> name t ^ instance_args args
    | N.Name_type.Arg_number n -> n
    | N.Name_type.Arg_number_ref n -> n.N.Name.text
  in
  let rec kind (k : N.Kind.t) =
    match k.N.Kind.node with
    | N.Kind.Value -> "Type"
    | N.Kind.Reference -> "#Type"
    | N.Kind.Named n -> name n
    | N.Kind.And (a, b) -> "(" ^ kind a ^ " and " ^ kind b ^ ")"
    | N.Kind.Or (a, b) -> "(" ^ kind a ^ " or " ^ kind b ^ ")"
  in
  let concept =
    match p.N.Generic_param.type_.N.Concept.node with
    | N.Concept.Kind k -> kind k
    | N.Concept.Named n -> name n
  in
  p.N.Generic_param.name.N.Name.text ^ " " ^ concept

(* Every file of a parameterized package repeats its parameter list, with
   the same names, kinds and order, since each file's imports may use the
   parameters (§2.4); a program, plugin or test package takes none (§2.6). *)
let package_params ~is_root files =
  match files with
  | [] -> Ok []
  | first :: rest -> (
      let params = params_of first in
      let texts f = List.map param_text (params_of f) in
      let expected = texts first in
      let differing =
        List.filter_map
          (fun f ->
            if texts f = expected then None
            else
              Some
                ( Diagnostic.in_file f.path
                    (Diagnostic.Cite.spec "packages.md" [ "2.4" ] @@ Printf.sprintf
                       "this file's package line writes the parameter list `[%s]`, and `%s` writes `[%s]`; every \
                        file of a parameterized package repeats one list, with the same names, kinds and order"
                       (String.concat ", " (texts f)) first.path (String.concat ", " expected)),
                  [ (f.path, f.source) ] ))
          rest
      in
      (* A root takes no parameters at all, so that error stands for every
         file's list, even where two files write different lists. *)
      let parameterized = List.find_opt (fun f -> params_of f <> []) files in
      match (parameterized, differing) with
      | Some f, _ when is_root ->
          Error
            [
              ( Diagnostic.error (List.hd (params_of f)).Sst.Nodes.Generic_param.span
                  (Diagnostic.Cite.spec "packages.md" [ "2.6" ]
                     "a program, plugin or test package takes no parameters; only a library package is \
                      parameterized"),
                [ (f.path, f.source) ] );
            ]
      | _, [] -> (
          let rec repeated seen = function
            | [] -> None
            | (p : Sst.Nodes.Generic_param.t) :: rest ->
                let text = p.Sst.Nodes.Generic_param.name.Sst.Nodes.Name.text in
                if List.mem text seen then Some p else repeated (text :: seen) rest
          in
          match repeated [] params with
          | None -> Ok params
          | Some p ->
              Error
                [
                  ( Diagnostic.error p.Sst.Nodes.Generic_param.name.Sst.Nodes.Name.span
                      (Printf.sprintf "the parameter `%s` is already declared in this package's parameter list"
                         p.Sst.Nodes.Generic_param.name.Sst.Nodes.Name.text),
                    [ (first.path, first.source) ] );
                ])
      | _, problems -> Error problems)

(* The tree of each file a process has read, by path, with what the tree was
   made from. The language server hands one table to every check, so a check
   after an edit parses the edited file alone. *)
type trees = (string, (string * bool * string) * Sst.Nodes.Package.t) Hashtbl.t

let load_file ?(buffers = []) ?trees ~name ~given path =
  match match List.assoc_opt path buffers with Some text -> text | None -> read_file path with
  | exception Sys_error message ->
      Error [ (Diagnostic.in_file path (reason ~path message), []) ]
  | source -> (
      let failed = ref [] in
      let failing problems =
        failed := problems;
        None
      in
      let parsed () =
        match Cst.parse_recovering path source with
        | _, (_ :: _ as diagnostics) -> failing (List.map (fun d -> (d, [ (path, source) ])) diagnostics)
        | cst, [] -> (
            match check_package_line ~name ~given ~path ~source cst with
            | [] -> Some (Sst.of_cst cst)
            | problems -> failing problems)
      in
      (* An editor's buffer changes with each key, so its tree is not kept. *)
      let on_disk () =
        if List.mem_assoc path buffers then parsed ()
        else Cache.Values.slot ~kind:"parsed" ~slot:path ~input:(name, given, source) parsed
      in
      let kept =
        match trees with
        | None -> on_disk ()
        | Some trees -> (
            match Hashtbl.find_opt trees path with
            | Some (input, sst) when input = (name, given, source) -> Some sst
            | _ ->
                let made = on_disk () in
                Option.iter (fun sst -> Hashtbl.replace trees path ((name, given, source), sst)) made;
                made)
      in
      match kept with
      | Some sst -> Ok { path; source; sst }
      | None -> Error !failed)

(* The name of the directory a path leads to, which is the package's name.

   Not the path's last component as written: `.` and `..` name a directory
   without spelling its name, so `--package .` run inside `app` is the package
   `app`. The path is made absolute and those components are resolved first.
   A trailing separator is not part of the name either: `app/` is `app`. On
   Windows `\` separates components as `/` does.
   Symbolic links are not followed; a link to `app` named `lib` is `lib`, the
   same as the directory the link appears to be. *)
let package_name dir =
  let absolute =
    if Filename.is_relative dir then Filename.concat (Sys.getcwd ()) dir
    else dir
  in
  let components =
    List.fold_left
      (fun resolved component ->
        match component with
        | "" | "." -> resolved
        | ".." -> ( match resolved with [] -> [] | _ :: parent -> parent)
        | name -> name :: resolved)
      []
      (String.split_on_char '/' absolute
      |> List.concat_map (if Sys.win32 then String.split_on_char '\\' else fun c -> [ c ]))
  in
  match components with [] -> "" | last :: _ -> last

(* A package the build asks for: its directory, its path within its
   project's `lib/` if the driver passed one, and its stamp, if the package
   is a version of a published package. *)
type request = { manifest_name : string option; directory : string; stamp : string option }

(* The package's path: `gui.opengl` for a subpackage (dependencies.md
   §6.1). *)
let path_of request =
  match request.manifest_name with Some path -> path | None -> package_name request.directory

(* The name the package's files declare: the last part of its path
   (packages.md §2.2). *)
let name_of request =
  let path = path_of request in
  match String.rindex_opt path '.' with
  | Some i -> String.sub path (i + 1) (String.length path - i - 1)
  | None -> path

let id_of request = Option.value ~default:"" request.stamp ^ path_of request

let load_package ?buffers ?trees ~is_root request =
  let name = name_of request and id = id_of request and dir = request.directory in
  let given = Option.is_some request.manifest_name in
  if not (Sys.file_exists dir && Sys.is_directory dir) then
    Error [ in_directory dir "no such directory" ]
  else
    match source_files ?buffers dir with
    | exception Sys_error message ->
        Error [ in_directory dir (reason ~path:dir message) ]
    | [] ->
        Error
          [
            in_directory dir
              (Printf.sprintf "no `%s` files directly in the directory" source_extension);
          ]
    | paths ->
        (* Every file is loaded, whichever fail, and a file that does not
           parse reports each of its syntax errors: every mistake is reported
           in one run (docs/design/semantics.md sem-D4). *)
        List.map (load_file ?buffers ?trees ~name ~given) paths
        |> all_or_problems
        |> Fun.flip Result.bind (fun files ->
               match package_params ~is_root files with
               | Ok params -> Ok { id; name; dir; is_root; files; params; imports = []; keyed = false }
               | Error problems -> Error problems)

(* An identity names one package. Two directories with the same identity
   would both be that package, and nothing in the source would determine
   which of them a `name$member` meant. Two versions of one package have two
   stamps, and so two identities. The first directory keeps the identity;
   each later directory with that identity is reported and not loaded. *)
let claimed_by earlier request =
  let id = id_of request in
  List.find_opt (fun other -> String.equal (id_of other) id) earlier

(* Each key goes to the package that imports by it. Both ends must be
   among [ids], the packages the driver gave, and a package imports by each
   key once. A key may name a package the build does not reach, which no
   import then names. *)
let attach_imports ~ids packages imports =
  let known id = List.mem id ids in
  let problem message = in_directory "." message in
  let unknown (from, key, target) =
    List.filter_map
      (fun id ->
        if known id then None
        else
          Some
            (problem
               (Printf.sprintf "`--import %s:%s=%s` names `%s`, which is no package of the build"
                  from key target id)))
      [ from; target ]
  in
  let twice =
    List.sort_uniq compare (List.map (fun (f, k, _) -> (f, k)) imports)
    |> List.filter_map (fun (from, key) ->
           if List.length (List.filter (fun (f, k, _) -> f = from && k = key) imports) > 1 then
             Some (problem (Printf.sprintf "`%s` is given the key `%s` more than once" from key))
           else None)
  in
  match List.concat_map unknown imports @ twice with
  | [] ->
      Ok
        (List.map
           (fun p ->
             {
               p with
               keyed = imports <> [];
               imports =
                 List.filter_map
                   (fun (from, key, target) ->
                     if String.equal from p.id then Some (key, target) else None)
                   imports;
             })
           packages)
  | problems -> Error problems

(* A package's stamp: its identity up to and including the last `%`. The
   stamp of an instance of a parameterized package is its home's, whose
   identity its own starts with; its arguments may hold a `%` of their
   own. *)
let stamp_of id =
  let home = home_of id in
  match String.rindex_opt home '%' with Some i -> String.sub home 0 (i + 1) | None -> ""

(* The import paths that the files of [p] write in their imports, when
   [imports], and in their export lines (packages.md §3.1, §8.3). *)
let paths ~imports (p : package) =
  let path library (package : Sst.Nodes.Name.t) =
    match library with
    | Some (l : Sst.Nodes.Name.t) -> l.Sst.Nodes.Name.text ^ "." ^ package.Sst.Nodes.Name.text
    | None -> package.Sst.Nodes.Name.text
  in
  let of_decl (d : Sst.Nodes.Decl.t) =
    match d.Sst.Nodes.Decl.node with
    | Sst.Nodes.Decl.Import { import; _ } when imports ->
        let library, package = Cst.Nodes.Import.path import.Cst.Nodes.Import.node in
        Some (path library package)
    | Sst.Nodes.Decl.ExportLine { library; package; _ } -> Some (path library package)
    (* Default: only an import and an export line name another package. *)
    | _ -> None
  in
  List.concat_map (fun f -> List.filter_map of_decl f.sst.Sst.Nodes.Package.decls) p.files

let import_paths = paths ~imports:true

(* The import paths of [p]'s export lines alone. *)
let export_paths = paths ~imports:false

(* The import paths of [p] that name none of [packages], the packages of the
   build. *)
let unresolved_paths packages (p : package) =
  let resolves path =
    if p.keyed then List.mem_assoc path p.imports
    else List.exists (fun (other : package) -> String.equal other.name path) packages
  in
  List.sort_uniq String.compare (List.filter (fun path -> not (resolves path)) (import_paths p))

(* The packages of [requests] that the build reaches, each loaded once by
   [load]: the first package, or in a build without a root every package of
   its project, every package whose directory is in [also], and every package
   that a reached one's imports name. An
   import that names no package, or that several could be, is semantics'
   to report, so it reaches each package it could name. *)
let load_reached ~root ~imports ~also ~load requests =
  let loaded = Hashtbl.create 16 in
  let targets from path =
    if imports <> [] then
      List.filter_map (fun (f, key, target) -> if String.equal f from && String.equal key path then Some target else None) imports
    else List.filter_map (fun r -> if String.equal (name_of r) path then Some (id_of r) else None) requests
  in
  let rec reach index request =
    let id = id_of request in
    if not (Hashtbl.mem loaded id) then begin
      let result = load index request in
      Hashtbl.replace loaded id result;
      match result with
      | Error _ -> ()
      | Ok p -> List.iter (fun path -> List.iter reach_id (targets id path)) (import_paths p)
    end
  and reach_id id =
    List.iteri (fun i r -> if String.equal (id_of r) id then reach i r) requests
  in
  (match requests with
  | [] -> ()
  | first :: _ when root -> reach 0 first
  | first :: _ ->
      let project = stamp_of (id_of first) in
      List.iteri (fun i r -> if String.equal (stamp_of (id_of r)) project then reach i r) requests);
  List.iteri (fun i r -> if List.mem r.directory also then reach i r) requests;
  List.filter_map (fun r -> Hashtbl.find_opt loaded (id_of r)) requests

(* Problems come out in the order the directories were given, and within a
   directory in file order, so a run reads top to bottom like the command
   that started it. [imports] gives each package's keys, as the importing
   package's identity, the key and the imported package's identity. The
   first package is the root unless [root] is false, as in a library build,
   which has no root (packages.md §6.1). With [reached], a package the
   build does not reach is no part of it, and its files are not read, unless
   its directory is in [also]. *)
let assemble_requests ?buffers ?trees ?(root = true) ?(imports = []) ?(reached = false) ?(also = []) requests =
  let load index request = load_package ?buffers ?trees ~is_root:(root && index = 0) request in
  let rec go earlier index = function
    | [] -> []
    | request :: rest ->
        let claimant = claimed_by earlier request in
        let loaded =
          match claimant with
          | Some first ->
              Error
                [
                  in_directory request.directory
                    (Printf.sprintf "the package `%s` is already the directory `%s`" (id_of request)
                       first.directory);
                ]
          | None -> load index request
        in
        (* Only a directory that got the identity holds it, so a third
           duplicate is reported against the first directory, not the
           second. *)
        let earlier = if claimant = None then request :: earlier else earlier in
        loaded :: go earlier (index + 1) rest
  in
  let failure problems =
    Error { diagnostics = List.map fst problems; sources = List.concat_map snd problems }
  in
  let ids = List.map id_of requests in
  let unique = List.length (List.sort_uniq String.compare ids) = List.length ids in
  let loaded = if reached && unique then load_reached ~root ~imports ~also ~load requests else go [] 0 requests in
  match all_or_problems loaded with
  | Error problems -> failure problems
  | Ok packages -> (
      match attach_imports ~ids packages imports with
      | Ok packages -> Ok packages
      | Error problems -> failure problems)

(* Each directory named after itself. *)
let assemble dirs =
  assemble_requests
    (List.map (fun directory -> { manifest_name = None; directory; stamp = None }) dirs)

(* The text of every file of the build. *)
let sources packages : Source.Files.t =
  List.concat_map (fun p -> List.map (fun (f : file) -> (f.path, f.source)) p.files) packages

let to_node packages =
  let open Tree_graph in
  group "packages"
  @@ map_seq
    (fun package ->
      group "package"
        (fields
           ((if String.equal package.id package.name then [] else [ ("id", Leaf package.id) ])
           @ [
             ("name", Leaf package.name);
             ("root", Leaf (string_of_bool package.is_root));
             ("dir", Leaf package.dir);
             ("files", map_seq (fun file -> Leaf file.path) package.files);
           ])))
    packages
