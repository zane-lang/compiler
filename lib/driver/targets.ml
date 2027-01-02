(* The targets a build may be for (spec packages.md §2.7), from the `targets`
   lists of the packages it holds (docs/design/ffi.md ffi-F5). *)

module Assembly = Tst.Assembly
module Cite = Diagnostic.Cite
module Settings = Foreign.Settings

let ( let* ) = Result.bind

let coda (p : Assembly.package) = Source.Files.in_directory p.dir Settings.file_name

(* [p] with the targets it lists. *)
let listed (p : Assembly.package) =
  match Settings.targets p.dir with
  | Ok targets -> Ok (p, targets)
  | Error diagnostics ->
      let sources = match Cache.read (coda p) with Some text -> [ (coda p, text) ] | None -> [] in
      Error { Foreign.diagnostics; sources }

(* Whether a package that lists [targets] runs on [triple]. *)
let runs_on triple targets =
  targets = []
  || List.exists
       (fun entry ->
         if Settings.is_pattern entry then Settings.glob_matches entry (Settings.shown_target triple) else String.equal (Foreign.triple (Some entry)) triple)
       targets

let quoted entries = String.concat ", " (List.map (Printf.sprintf "`%s`") entries)

(* The target that a build of [packages], each with the targets it lists, is
   for: [target] when it is given, otherwise the host ([None]) when they all
   run on it, and otherwise the one target that they name and all run on. *)
let chosen ?target packages =
  let all triple = List.for_all (fun (_, targets) -> runs_on triple targets) packages in
  let triple = Foreign.triple target in
  if all triple then Ok target
  else
    let named =
      List.concat_map snd packages
      |> List.filter (fun entry -> (not (Settings.is_pattern entry)) && all (Foreign.triple (Some entry)))
      |> List.sort_uniq (fun a b -> compare (Foreign.triple (Some a)) (Foreign.triple (Some b)))
    in
    match (target, named) with
    | None, [ name ] -> Ok (Some name)
    | _ ->
        let hint = match named with [ name ] -> Printf.sprintf "; build for it with `--target %s`" name | _ -> "" in
        let refused ((p : Assembly.package), targets) =
          if runs_on triple targets then None
          else
            Some
              (Diagnostic.in_file (coda p)
                 (Cite.spec "packages.md" [ "2.7" ]
                 @@ Printf.sprintf "the package `%s` runs only on %s, and this build is for `%s`%s" p.name (quoted targets) (Settings.shown_target triple) hint))
        in
        Error { Foreign.diagnostics = List.filter_map refused packages; sources = [] }

(* Refuses a build of [packages] for a target that one of them does not run on. *)
let check ?target packages =
  let* listed = Foreign.combine (List.map listed packages) in
  (* The build's target is fixed by now, so none is chosen for it. *)
  let target = Some (match target with Some t -> t | None -> Foreign.triple None) in
  Result.map ignore (chosen ?target listed)

(* The package that [path], an import path in a file of [p], names. *)
let named packages (p : Assembly.package) path =
  List.filter
    (fun (other : Assembly.package) ->
      if p.keyed then List.assoc_opt path p.imports = Some other.id else String.equal other.name path)
    packages

(* The errors for the import paths of [p] that name none of [packages]. *)
let unresolved packages (p : Assembly.package) =
  List.map
    (fun path ->
      Diagnostic.about_invocation (Printf.sprintf "the package `%s` imports `%s`, which names no package of the build" p.id path))
    (Assembly.unresolved_paths packages p)

(* [p] and every package it reaches. *)
let closure packages p =
  let rec reach found (p : Assembly.package) =
    if List.memq p found then found
    else List.fold_left reach (p :: found) (List.concat_map (named packages p) (Assembly.import_paths p))
  in
  List.rev (reach [] p)

(* The extension of the dynamic library that the plugin package [root] builds
   for [target]: the extension in the `extension` rows of [root] and of the
   libraries it exports, or else the system's own. *)
let extension ?target packages (root : Assembly.package) =
  let triple = Foreign.triple target in
  let exporting = root :: List.concat_map (named packages root) (Assembly.export_paths root) in
  let rows (p : Assembly.package) =
    match Settings.read ~triple p.dir with
    | Error diagnostics -> Error { Foreign.diagnostics; sources = [] }
    | Ok rows ->
        Ok (List.filter_map (fun (r : Settings.row) -> if r.setting = Settings.Extension then Some (p, r.value) else None) rows)
  in
  let* given = Result.map List.concat (Foreign.combine (List.map rows exporting)) in
  match List.sort_uniq compare (List.map snd given) with
  | [ one ] -> Ok ("." ^ one)
  | [] ->
      let parts = String.split_on_char '-' triple in
      Ok
        (if List.mem "windows" parts then ".dll"
         else if List.mem "apple" parts then ".dylib"
         else if String.starts_with ~prefix:"wasm" triple then ".wasm"
         else ".so")
  | several ->
      let diagnostic ((p : Assembly.package), value) =
        Diagnostic.in_file (coda p)
          (Cite.spec "packages.md" [ "2.8" ]
          @@ Printf.sprintf "the package `%s` gives the dynamic library the extension `%s`, and the packages it is built from give %s"
               p.name value (quoted several))
      in
      Error { Foreign.diagnostics = List.map diagnostic given; sources = [] }

(* A line `TARGET EXTENSION PACKAGE...` for each build that `zane` may make
   of [packages]: with [root], the build of the first package, and otherwise a
   line for each package, as a build that starts from it. TARGET is the target to
   build for, `host` for a build that names none, or `-` when the package does
   not run on [target]; EXTENSION is `-` for a library package. PACKAGE is the
   first package and each that it reaches. An import path that names no
   package is an error, since a line without that package could name a target
   it does not run on. *)
let lines ?target ~root packages =
  let one (p : Assembly.package) =
    let reached = closure packages p in
    let* () =
      match List.concat_map (unresolved packages) reached with
      | [] -> Ok ()
      | diagnostics -> Error { Foreign.diagnostics; sources = [] }
    in
    let* listed = Foreign.combine (List.map listed reached) in
    let ids = String.concat " " (List.map (fun (p : Assembly.package) -> p.id) reached) in
    let line target extension = Printf.sprintf "%s %s %s\n" (Option.fold ~none:"host" ~some:Settings.shown_target target) extension ids in
    match chosen ?target listed with
    | Ok chosen when root -> Result.map (line chosen) (extension ?target:chosen packages p)
    | Ok chosen -> Ok (line chosen "-")
    | Error _ when not root -> Ok (line (Some "-") "-")
    | Error _ as refused -> refused
  in
  let roots = match packages with first :: _ when root -> [ first ] | all -> all in
  Result.map (String.concat "") (Foreign.combine (List.map one roots))
