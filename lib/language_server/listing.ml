(* What `zane builds` reads to list a project's builds: the project's
   manifests and package directories, and those of the projects it depends
   on. The server compares two readings to see whether a list of builds is
   still current (lsp-D3). *)

(* A directory that may hold packages, or a file whose text the list depends
   on. *)
type entry = Directory of { path : string; has_sources : bool } | File of { path : string; digest : Digest.t option }

(* The entries of each project, by its root. *)
type t = (string * entry list) list

let file path = File { path; digest = (try Some (Digest.file path) with Sys_error _ -> None) }

(* `zane` follows no symbolic link to a directory, so neither does this. *)
let is_directory path =
  match Unix.lstat path with { Unix.st_kind = S_DIR; _ } -> true | _ -> false | exception Unix.Unix_error _ -> false

(* Whether [path] is a file, or a link to one. *)
let is_file path =
  match Unix.stat path with { Unix.st_kind = S_REG; _ } -> true | _ -> false | exception Unix.Unix_error _ -> false

(* The directory [path] and those below it, each with whether a source file
   is in it, and the `package.coda` files, which name the C archives to download. *)
let rec directories path =
  match Sys.readdir path with
  | exception Sys_error _ -> []
  | names ->
      let names = List.sort String.compare (Array.to_list names) in
      let below = List.map (Filename.concat path) names in
      let directories_below = List.filter is_directory below in
      let has_sources = List.exists (fun p -> Filename.check_suffix p ".zn" && is_file p) below in
      let manifests = if List.mem "package.coda" names then [ file (Filename.concat path "package.coda") ] else [] in
      (Directory { path; has_sources } :: manifests) @ List.concat_map directories directories_below

let project root =
  let within name = Filename.concat root name in
  [ file (within "zane.coda"); file (within "zane-lock.coda") ]
  @ List.concat_map (fun name -> directories (within name)) [ "lib"; "bin"; "test" ]

let read roots : t = List.map (fun root -> (root, project root)) roots

(* Whether reading the projects of [t] again gives the same entries. *)
let current (t : t) = t = read (List.map fst t)
