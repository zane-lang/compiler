(* The directory where builds keep compiled files, and how a file is
   written there. Codegen keeps the runtime and links there
   (docs/design/lowering.md §7), and the C front end keeps include
   directories, headers and modules (docs/design/ffi.md ffi-F1, ffi-F3). The cache
   is an optimization, so every write here may fail, and the build then
   compiles the file again. *)

(* The directory that keeps compiled files between builds: `ZANE_CACHE_DIR` if
   set, else the platform's cache directory, or [None] when the platform has
   none. *)
let dir () =
  let set name = match Sys.getenv_opt name with Some "" | None -> None | Some dir -> Some dir in
  match Switches.get Switches.cache_dir with
  | Some dir -> Some dir
  | None -> (
      let zane base = Some (Filename.concat base "zane") in
      if Sys.win32 then Option.bind (set "LOCALAPPDATA") zane
      else
        match set "XDG_CACHE_HOME" with
        | Some base when not (Filename.is_relative base) -> zane base
        | _ -> Option.bind (set "HOME") (fun home -> zane (Filename.concat home ".cache")))

(* A root directory that does not exist, such as an unmounted drive, is its own
   parent, so the mkdir below fails there instead of climbing forever. *)
let rec make_dirs dir =
  if not (Sys.file_exists dir) then begin
    let parent = Filename.dirname dir in
    if parent <> dir then make_dirs parent;
    try Sys.mkdir dir 0o755 with Sys_error _ when Sys.file_exists dir -> ()
  end

(* Copies [object_] into the cache as [kept]. The copy is written to a temporary
   file beside [kept] and renamed into place, so a build reading the cache never
   sees half an object. The cache is an optimization: any failure leaves the
   cache unchanged and the build goes on. *)
let keep ~random ~object_ ~kept =
  let temporary =
    Filename.concat (Filename.dirname kept)
      (Printf.sprintf ".%s.%08x" (Filename.basename kept) (Random.State.bits random))
  in
  try
    make_dirs (Filename.dirname kept);
    let contents = In_channel.with_open_bin object_ In_channel.input_all in
    Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_excl; Open_binary ] 0o644 temporary
      (fun oc -> output_string oc contents);
    Sys.rename temporary kept
  with Sys_error _ -> ( try Sys.remove temporary with Sys_error _ -> ())

(* The executable that the command *cc* runs. When *cc* contains a directory,
   it is *cc* itself. Otherwise it is the first executable file named *cc* in a
   directory on `PATH`, where an empty entry is the current directory, and
   [None] when no directory has one. On Windows the command search also checks
   the current directory and each extension in `PATHEXT`, so this function
   returns [None] there, and the compiler's version is asked every time. *)
let located cc =
  if Sys.win32 then None
  else if Filename.basename cc <> cc then Some cc
  else
    let dirs =
      match Sys.getenv_opt "PATH" with Some path -> String.split_on_char ':' path | None -> []
    in
    let runs path =
      match Unix.access path [ Unix.X_OK ] with () -> true | exception Unix.Unix_error _ -> false
    in
    List.find_map
      (fun dir ->
        let path = Filename.concat (if dir = "" then Filename.current_dir_name else dir) cc in
        if Sys.file_exists path && (not (Sys.is_directory path)) && runs path then Some path
        else None)
      dirs

(* The version string that *cc* reports, written to a file in [dir], or [None]
   when *cc* reports none; then nothing *cc* compiles is kept. Asking costs a
   run of the C compiler, about as long as the rest of a small unoptimized
   build, so the answer is kept in [cache]. Its key is the executable *cc* runs,
   with that file's size, modification time, inode and device, and this
   function runs the compiler again only when one of those changes. *)
let identity ~cache cc dir =
  let file = Filename.concat dir "cc-version" in
  let read path = try Some (In_channel.with_open_bin path In_channel.input_all) with Sys_error _ -> None in
  let asked () =
    match Sys.command (Filename.quote_command cc ~stdout:file ~stderr:file [ "--version" ]) with
    | 0 -> read file
    | _ -> None
  in
  match Option.bind (located cc) (fun path -> try Some (path, Unix.stat path) with Unix.Unix_error _ -> None) with
  | None -> asked ()
  | Some (path, stat) -> (
      let stamp =
        [
          path;
          string_of_int stat.Unix.st_size;
          Printf.sprintf "%h" stat.Unix.st_mtime;
          string_of_int stat.Unix.st_ino;
          string_of_int stat.Unix.st_dev;
        ]
      in
      let kept =
        Filename.concat (Filename.concat cache "cc") (Digest.to_hex (Digest.string (String.concat "\000" stamp)))
      in
      match read kept with
      | Some answer -> Some answer
      | None ->
          let answer = asked () in
          if Option.is_some answer then keep ~random:(Random.State.make_self_init ()) ~object_:file ~kept;
          answer)

(* Keeps [text] in the cache as [kept], by first writing it to a file in
   [dir]. *)
let keep_string ~dir ~kept text =
  let random = Random.State.make_self_init () in
  let file = Filename.concat dir (Printf.sprintf "kept-%08x" (Random.State.bits random)) in
  try
    make_dirs dir;
    Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_excl; Open_binary ] 0o644 file (fun oc ->
        output_string oc text);
    keep ~random ~object_:file ~kept;
    Sys.remove file
  with Sys_error _ -> ( try Sys.remove file with Sys_error _ -> ())

(* The contents of [path], or [None] when it cannot be read. *)
let read path = try Some (In_channel.with_open_bin path In_channel.input_all) with Sys_error _ -> None

(* The oldest of [dir]'s files removed until [keep] are left, but none used in
   the last [unused_for] seconds, which another build may be about to read. A
   file's modification time is when a build last used it ([mark_used]). *)
let trim ?(unused_for = 0.) dir keep =
  let before = Unix.time () -. unused_for in
  match Sys.readdir dir with
  | exception Sys_error _ -> ()
  | names ->
      let files =
        Array.to_list names
        |> List.filter (fun n -> not (String.starts_with ~prefix:"." n))
        |> List.filter_map (fun n ->
               let path = Filename.concat dir n in
               match Unix.stat path with
               | stat -> Some (stat.Unix.st_mtime, path)
               | exception Unix.Unix_error _ -> None)
        |> List.sort (fun (a, _) (b, _) -> compare b a)
      in
      (* Looked at again, as a build may have marked it since. *)
      let unused path =
        match Unix.stat path with stat -> stat.Unix.st_mtime <= before | exception Unix.Unix_error _ -> false
      in
      List.iteri (fun i (_, path) -> if i >= keep && unused path then try Sys.remove path with Sys_error _ -> ()) files

(* [trim] in one of 16 builds that add to [dir], so the others need not
   list it. *)
let trim_sometimes dir keep =
  if Random.State.int (Random.State.make_self_init ()) 16 = 0 then trim ~unused_for:3600. dir keep

(* Marks [path] as used now, and gives whether it is still there. *)
let mark_used path = match Unix.utimes path 0. 0. with () -> true | exception Unix.Unix_error _ -> false

(* Values a compiler run worked out, read back by a later run of the same
   compiler (docs/design/lowering.md §7). Each is written with OCaml's `Marshal`, which records no type, so a file is named after the
   compiler that wrote it, and holds a digest of its bytes, so a damaged one is
   never read. *)
module Values = struct
  (* A file as a build found it, or [None] when there was none. The change
     time shows an edit that kept the size and the modification time. *)
  type state = { size : int; modified : float; changed : float; inode : int }

  let state path =
    match Unix.stat path with
    | s -> Some { size = s.Unix.st_size; modified = s.Unix.st_mtime; changed = s.Unix.st_ctime; inode = s.Unix.st_ino }
    | exception Unix.Unix_error _ -> None

  (* The compiler that runs. A released one runs through the toolchain's own
     loader, which `Sys.executable_name` then names, so the path it was
     started by is looked at too. *)
  let compiler =
    lazy (Digest.string (Marshal.to_string (List.map (fun p -> (p, state p)) [ Sys.executable_name; Sys.argv.(0) ]) []))

  (* How many values of one kind the cache keeps. *)
  let kept_values = 2048

  let file cache ~kind key =
    let name = Digest.to_hex (Digest.string (Marshal.to_string (Lazy.force compiler, key) [])) in
    List.fold_left Filename.concat cache [ "values"; kind; name ]

  (* The value in [kept], when [current] accepts the evidence kept with it. *)
  let read_value kept ~current =
    match read kept with
    | Some text when String.length text > 16 && String.sub text 0 16 = Digest.substring text 16 (String.length text - 16) ->
        let evidence = Marshal.from_string text 16 in
        if current evidence then begin
          ignore (mark_used kept);
          Some (Marshal.from_string text (16 + Marshal.total_size (Bytes.unsafe_of_string text) 16))
        end
        else None
    | Some _ | None -> None

  let write_value kept ~evidence value =
    let text = Marshal.to_string evidence [] ^ Marshal.to_string value [] in
    let dir = Filename.dirname kept in
    keep_string ~dir ~kept (Digest.string text ^ text);
    trim_sometimes dir kept_values

  (* The value [make ()] gives for [slot] from [input], or the value an earlier
     run kept for [slot] when it was made from the same [input]. A slot holds
     one value, so a new [input] replaces it. [make] gives [None] when
     nothing is to be kept. *)
  let slot ?(cache = dir ()) ~kind ~slot ~input make =
    match cache with
    | None -> make ()
    | Some cache -> (
        let kept = file cache ~kind slot in
        let digest = Digest.string (Marshal.to_string input []) in
        match read_value kept ~current:(String.equal digest) with
        | Some _ as value -> value
        | None ->
            let made = make () in
            Option.iter (write_value kept ~evidence:digest) made;
            made)

  (* Whether a file in state [s] was last changed so long before [started]
     that a change since would show. A system stamps a file with the time of its
     last clock tick, and some file systems keep whole seconds, or every other
     one. *)
  let settled ~started s =
    let grain = if Float.is_integer s.modified then 2. else 0.01 in
    Float.max s.modified s.changed < started -. grain

  (* The result of [make ()] for [key], or the result an earlier run kept when
     every path [paths] gave of it is as it was then: the same file, or still
     no file. [paths] gives the files [make] read and the other paths it depends
     on. An [Error] is not kept, nor a result [paths] gives [None] of, nor one
     made from a file modified since [make] started, which may have changed
     after it was read, or from a file that is gone. *)
  let from_files ?cache ~kind ~key ~paths make =
    match cache with
    | None -> make ()
    | Some cache -> (
        let kept = file cache ~kind key in
        let current = List.for_all (fun (path, (was : state option)) -> state path = was) in
        match read_value kept ~current with
        | Some value -> Ok value
        | None ->
            let started = Unix.gettimeofday () in
            let made = make () in
            (match made with
            | Error _ -> ()
            | Ok value ->
                Option.iter
                  (fun (files, others) ->
                    let states = List.map (fun p -> (p, state p)) (List.sort_uniq String.compare (files @ others)) in
                    let settled = function _, None -> true | _, Some s -> settled ~started s in
                    let gone = List.exists (fun f -> List.assoc f states = None) (List.sort_uniq String.compare files) in
                    if (not gone) && List.for_all settled states then write_value kept ~evidence:states value)
                  (paths value));
            made)
end
