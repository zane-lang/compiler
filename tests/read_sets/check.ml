(* Checks the read set of each checker pass (docs/design/semantics.md §3).

   The table in §3 lists, for each pass, the module whose [reads] type closes
   the pass's capabilities and the tags that type holds. This program turns
   each row into a type-equality witness and compiles the witnesses against
   the interfaces of the `tst` library, so a row that names a tag its type
   lacks, or lacks a tag its type names, fails to compile. Then it compiles
   each probe in the probes directory, which must fail: a probe's first line
   is a comment `(* expect: <text> *)`, and the compiler's message must
   contain <text>.

   The table must have a row for every module of the `tst` library that
   declares a [reads] type, so a pass whose row is deleted, or whose row loses
   its `Module.reads` cell, fails the check instead of going unchecked.

   Usage: check OCAMLC ENV_CMO SEMANTICS_MD PROBES_DIR TST_DIR. The
   interfaces are found beside ENV_CMO, which dune names with %{cmo:...}, and
   the sources of the `tst` library under TST_DIR. *)

let failures = ref 0

let fail fmt =
  Printf.ksprintf
    (fun s ->
      incr failures;
      prerr_endline s)
    fmt

let read_file path = In_channel.with_open_bin path In_channel.input_all

(* Every match of [re] in [s], as the text of group [g]. *)
let all_matches re g s =
  let rec go pos acc =
    match Str.search_forward re s pos with
    | exception Not_found -> List.rev acc
    | _ -> go (Str.match_end ()) (Str.matched_group g s :: acc)
  in
  go 0 []

(* The rows of the read-set table: each row's modules, from the cells
   written `Module.reads`, and its tags, from the cells written `Tag`. A row
   of the table is a line that starts with `|` and names at least one
   [reads] type. *)
let rows doc =
  let reads = Str.regexp "`\\([A-Z][A-Za-z_]*\\)\\.reads`" in
  let tag = Str.regexp "`\\([A-Z][A-Za-z_]*\\)`" in
  String.split_on_char '\n' doc
  |> List.filter_map (fun line ->
         let line = String.trim line in
         if String.length line = 0 || line.[0] <> '|' then None
         else
           match all_matches reads 1 line with
           | [] -> None
           | modules ->
               let cells = String.split_on_char '|' line in
               let last = List.nth cells (List.length cells - 2) in
               Some (modules, List.sort_uniq compare (all_matches tag 1 last)))

(* Writes [text] to [source] in the current directory, compiles it, and
   returns the compiler's exit code and output. The source and every file the
   compiler wrote are removed afterwards, whether the compile succeeds or
   raises. *)
let compile ~ocamlc ~include_dir ~source text =
  let base = Filename.remove_extension source in
  let out = base ^ ".log" in
  Fun.protect
    ~finally:(fun () ->
      List.iter
        (fun f -> try Sys.remove f with Sys_error _ -> ())
        [ source; out; base ^ ".cmo"; base ^ ".cmi" ])
    (fun () ->
      Out_channel.with_open_bin source (fun oc -> output_string oc text);
      let command =
        Filename.quote_command ocamlc ~stdout:out ~stderr:out
          [ "-c"; "-I"; include_dir; "-o"; base ^ ".cmo"; source ]
      in
      let code = Sys.command command in
      (code, read_file out))

let contains s sub =
  match Str.search_forward (Str.regexp_string sub) s 0 with _ -> true | exception Not_found -> false

(* The modules under [dir] whose source declares a [reads] type at the top
   level, by name. *)
let rec reads_modules dir =
  Sys.readdir dir |> Array.to_list
  |> List.concat_map (fun f ->
         let path = Filename.concat dir f in
         if f.[0] = '.' then []
         else if Sys.is_directory path then reads_modules path
         else if Filename.check_suffix f ".ml" && contains (read_file path) "\ntype reads =" then [ String.capitalize_ascii (Filename.remove_extension f) ]
         else [])

let () =
  match Sys.argv with
  | [| _; ocamlc; env_cmo; semantics; probe_dir; tst_dir |] ->
      let include_dir = Filename.dirname env_cmo in
      (* The table's rows, as witnesses that must compile. *)
      let rows = rows (read_file semantics) in
      let listed = List.sort_uniq compare (List.concat_map fst rows) in
      let declared = List.sort_uniq compare (reads_modules tst_dir) in
      if declared = [] then fail "%s: no module declares a [reads] type" tst_dir;
      List.iter
        (fun m -> if not (List.mem m listed) then fail "%s: the read-set table has no row for %s.reads" semantics m)
        declared;
      List.iter
        (fun m -> if not (List.mem m declared) then fail "%s: the read-set table names %s.reads, which no module declares" semantics m)
        listed;
      let witnesses =
        "type (_, _) eq = Refl : ('a, 'a) eq\n"
        ^ String.concat ""
            (List.concat_map
               (fun (modules, tags) ->
                 List.map
                   (fun m ->
                     Printf.sprintf "let _ : (Tst__%s.reads, [ %s ]) eq = Refl\n" m
                       (String.concat " | " (List.map (fun t -> "`" ^ t) tags)))
                   modules)
               rows)
      in
      (match compile ~ocamlc ~include_dir ~source:"table.ml" witnesses with
      | 0, _ -> ()
      | _, log -> fail "the read-set table in %s does not match the [reads] types:\n%s\n%s" semantics witnesses log);
      (* Each probe must fail with the message its first line names. *)
      let probes = Sys.readdir probe_dir |> Array.to_list |> List.filter (fun f -> Filename.check_suffix f ".ml") |> List.sort compare in
      if probes = [] then fail "no probes found";
      List.iter
        (fun name ->
          let text = read_file (Filename.concat probe_dir name) in
          let first = List.hd (String.split_on_char '\n' text) in
          let expect = Str.regexp "(\\* expect: \\(.*\\) \\*)" in
          if not (Str.string_match expect first 0) then fail "%s: the first line names no expected message" name
          else
            let expected = Str.matched_group 1 first in
            match compile ~ocamlc ~include_dir ~source:name text with
            | 0, _ -> fail "%s compiled, and it must not: %s" name expected
            | _, log when contains log expected -> ()
            | _, log -> fail "%s failed without the expected message %S:\n%s" name expected log)
        probes;
      if !failures > 0 then exit 1
  | _ ->
      prerr_endline "usage: check OCAMLC ENV_CMO SEMANTICS_MD PROBES_DIR TST_DIR";
      exit 2
