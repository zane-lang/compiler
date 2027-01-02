(* What every unit test file shares: [check] counts the failures [Unit]
   reports, and the helpers the tests of files use. *)

let failures = ref 0

let check name ok =
  if not ok then begin
    incr failures;
    Printf.printf "FAIL %s\n" name
  end

let raises_bug name f =
  check name (match f () with _ -> false | exception Diagnostic.Internal _ -> true)

(* What a file holds, or [None] when it is gone. *)
let read_all path =
  try Some (In_channel.with_open_bin path In_channel.input_all) with Sys_error _ -> None
let write_all path contents = Out_channel.with_open_bin path (fun oc -> output_string oc contents)

let rec remove_tree path =
  if Sys.is_directory path then begin
    Array.iter (fun name -> remove_tree (Filename.concat path name)) (Sys.readdir path);
    Sys.rmdir path
  end
  else Sys.remove path

(* [f] given a `zig cc` command, which carries the C library's headers for
   every target, as a C compiler with no SDK or sysroot for one beside it
   has none: Mach-O's on any machine, glibc's on a Mac. On Windows the
   compiler runs it through cmd.exe, so it is a batch file. *)
let with_zig_cc f =
  let zig =
    Filename.concat (Filename.get_temp_dir_name ())
      (Printf.sprintf "zane-zig-cc-%d%s" (Unix.getpid ()) (if Sys.win32 then ".cmd" else ""))
  in
  Out_channel.with_open_bin zig (fun oc ->
      output_string oc
        (if Sys.win32 then "@echo off\r\nif defined ZIG (\"%ZIG%\" cc %*) else (zig cc %*)\r\n"
         else "#!/bin/sh\nexec \"${ZIG:-zig}\" cc \"$@\"\n"));
  Unix.chmod zig 0o755;
  Fun.protect ~finally:(fun () -> Sys.remove zig) (fun () -> f zig)

(* A table of declared types, as pass 3 would leave it ([Tst.Types]), for
   the tests that lay out or walk types without checking a program: each
   entry is a type of package `app`, its parameters, its definition, and
   whether it is a reference type ([None] for a distinct type). *)
let types_table (entries : (string * Tst.Ty.param list * Tst.Types.definition * bool option) list) =
  let infos = Hashtbl.create 8 in
  List.iter
    (fun (name, params, definition, reference) ->
      let tid = { Tst.Ty.package = "app"; name } in
      Hashtbl.replace infos tid { Tst.Types.tid; decl = (); params; definition = Some definition; reference })
    entries;
  let t = Tst.Types.create infos in
  Tst.Types.freeze t;
  t

(* Whether [part] is in [text]. *)
let contains text part =
  let n = String.length part in
  let rec go i = i + n <= String.length text && (String.sub text i n = part || go (i + 1)) in
  go 0
