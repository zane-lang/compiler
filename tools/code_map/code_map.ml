(* Writes a map of how the compiler's code fits together.

   code_map [--root DIR] [--build DIR] [--include-tests] [--json]
            [--repo-url URL] [--rev REV] [-o FILE] [DIR...]
   code_map --matches [--check-defaults] [--exempt DIR ...]
            [--match-types ID=NAME,...] [--root DIR] [--build DIR] [-o FILE] [DIR...]

   It reads the directories named (by default lib/, bin/ and runtime/, plus
   tests/ with --include-tests): the `.cmt` file dune writes for every OCaml
   module, which `dune build @check` brings up to date, and the C files, which
   it reads with clang and llvm-nm. --root is the repository and --build dune's
   build tree for it, `_build/default`. Without --json it writes the HTML page;
   with it, the graph alone. --repo-url and --rev make each node on the page
   link to its line on GitHub at that commit.

   With --matches it writes the manifest of the matches over the compiler's
   tree types instead (Matches, docs/match-sites.md), and with
   --check-defaults it also lists each default arm over those types that has
   no `(* Default: ... *)` comment, outside the --exempt directories, and
   exits 1 if there is one. --match-types replaces the six types with others,
   for the tool's own tests.

   It runs on Linux only, the system CI writes the map on; anywhere else it
   stops with a message rather than write a map with parts missing. *)

let usage =
  "code_map [--root DIR] [--build DIR] [--include-tests] [--json] [--repo-url URL] [--rev REV] [-o FILE] [DIR...]\n\
   code_map --matches [--check-defaults] [--exempt DIR ...] [--match-types ID=NAME,...] [-o FILE] [DIR...]"

(* `./runtime/` and `runtime` name the same directory; the walks and the
   file ids use the second form. *)
let rec scan_dir dir =
  if String.starts_with ~prefix:"./" dir then scan_dir (String.sub dir 2 (String.length dir - 2))
  else if String.length dir > 1 && String.ends_with ~suffix:"/" dir then
    scan_dir (String.sub dir 0 (String.length dir - 1))
  else dir

let rec make_dir dir =
  if not (Sys.file_exists dir) then (
    make_dir (Filename.dirname dir);
    Sys.mkdir dir 0o755)

let output_text output text =
  match output with
  | "" -> print_string text
  | path ->
      make_dir (Filename.dirname path);
      Out_channel.with_open_bin path (fun channel -> Out_channel.output_string channel text)

(* Builds the graph from [scan] and writes the page, or the graph as JSON. *)
let write ~root ~build ~scan ~json ~repo_url ~rev ~output =
  let graph = Graph.create () in
  let units = Units.find ~build ~root scan in
  let ocaml = Ocaml_items.extract graph ~root ~targets:Matches.targets units in
  let c = C_items.extract graph ~root ~build scan in
  C_items.connect graph c ocaml;
  let data = Graph.to_json graph in
  output_text output (if json then data else Page.html ~data ~repo_url ~rev)

(* Writes the manifest of [targets]' match sites; with [check], reports the
   default arms that lack the comment and answers whether there were none. *)
let write_matches ~root ~build ~scan ~targets ~check ~exempt ~output =
  let units = Units.find ~build ~root scan in
  let ocaml = Ocaml_items.extract (Graph.create ()) ~root ~targets units in
  output_text output (Matches.manifest ~types:targets ocaml.sites);
  let missing = if check then Matches.unexplained ~types:targets ~exempt ocaml.sites else [] in
  List.iter prerr_endline missing;
  missing = []

(* `ID=NAME,ID=NAME`, as --match-types takes it. *)
let parse_types text =
  List.map
    (fun pair ->
      match String.index_opt pair '=' with
      | Some i -> (String.sub pair 0 i, String.sub pair (i + 1) (String.length pair - i - 1))
      | None -> (pair, pair))
    (String.split_on_char ',' text)

let () =
  let root = ref "." and build = ref "_build/default" and include_tests = ref false in
  let json = ref false and repo_url = ref "" and rev = ref "" and output = ref "" in
  let dirs = ref [] in
  let matches = ref false and check = ref false and exempt = ref [] and types = ref "" in
  Arg.parse
    [
      ("--root", Arg.Set_string root, "DIR the repository (default .)");
      ("--build", Arg.Set_string build, "DIR dune's build tree (default _build/default)");
      ("--include-tests", Arg.Set include_tests, " also read tests/");
      ("--json", Arg.Set json, " write the graph as JSON instead of the page");
      ("--repo-url", Arg.Set_string repo_url, "URL the repository's GitHub address, for source links");
      ("--rev", Arg.Set_string rev, "REV the commit the source links point at");
      ("-o", Arg.Set_string output, "FILE where to write (default standard output)");
      ("--matches", Arg.Set matches, " write the manifest of the match sites instead (docs/match-sites.md)");
      ("--check-defaults", Arg.Set check, " with --matches, fail on a default arm without its comment");
      ("--exempt", Arg.String (fun dir -> exempt := scan_dir dir :: !exempt), "DIR with --check-defaults, skip DIR");
      ("--match-types", Arg.Set_string types, "ID=NAME,... with --matches, the types to look for");
    ]
    (fun dir -> dirs := dir :: !dirs)
    usage;
  if Config.system <> "linux" then (
    prerr_endline "code_map runs on Linux only (docs/development.md, \"Code map\")";
    exit 2);
  let scan =
    match List.rev !dirs with
    | [] -> [ "lib"; "bin"; "runtime" ] @ if !include_tests then [ "tests" ] else []
    | dirs -> List.map scan_dir dirs
  in
  (* A failed clang or llvm-nm run, or an unreadable file, ends the run with
     its message rather than a backtrace. *)
  try
    if !matches then (
      let targets = if !types = "" then Matches.targets else parse_types !types in
      if
        not
          (write_matches ~root:!root ~build:!build ~scan ~targets ~check:!check ~exempt:!exempt
             ~output:!output)
      then exit 1)
    else
      write ~root:!root ~build:!build ~scan ~json:!json ~repo_url:!repo_url ~rev:!rev
        ~output:!output
  with Failure message | Sys_error message ->
    prerr_endline ("code_map: " ^ message);
    exit 1
