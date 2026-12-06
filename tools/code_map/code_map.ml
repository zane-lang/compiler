(* Writes a map of how the compiler's code fits together.

   code_map [--root DIR] [--build DIR] [--include-tests] [--json]
            [--repo-url URL] [--rev REV] [-o FILE] [DIR...]

   It reads the directories named (by default lib/, bin/ and runtime/, plus
   tests/ with --include-tests): the `.cmt` file dune writes for every OCaml
   module, which `dune build @check` brings up to date, and the C files, which
   it reads with clang and llvm-nm. --root is the repository and --build dune's
   build tree for it, `_build/default`. Without --json it writes the HTML page;
   with it, the graph alone. --repo-url and --rev make each node on the page
   link to its line on GitHub at that commit.

   It runs on Linux only, the system CI writes the map on; anywhere else it
   stops with a message rather than write a map with parts missing. *)

let usage =
  "code_map [--root DIR] [--build DIR] [--include-tests] [--json] [--repo-url URL] [--rev REV] [-o FILE] [DIR...]"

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

(* Builds the graph from [scan] and writes the page, or the graph as JSON. *)
let write ~root ~build ~scan ~json ~repo_url ~rev ~output =
  let graph = Graph.create () in
  let units = Units.find ~build ~root scan in
  let ocaml = Ocaml_items.extract graph units in
  let c = C_items.extract graph ~root ~build scan in
  C_items.connect graph c ocaml;
  let data = Graph.to_json graph in
  let text = if json then data else Page.html ~data ~repo_url ~rev in
  match output with
  | "" -> print_string text
  | path ->
      make_dir (Filename.dirname path);
      Out_channel.with_open_bin path (fun channel -> Out_channel.output_string channel text)

let () =
  let root = ref "." and build = ref "_build/default" and include_tests = ref false in
  let json = ref false and repo_url = ref "" and rev = ref "" and output = ref "" in
  let dirs = ref [] in
  Arg.parse
    [
      ("--root", Arg.Set_string root, "DIR the repository (default .)");
      ("--build", Arg.Set_string build, "DIR dune's build tree (default _build/default)");
      ("--include-tests", Arg.Set include_tests, " also read tests/");
      ("--json", Arg.Set json, " write the graph as JSON instead of the page");
      ("--repo-url", Arg.Set_string repo_url, "URL the repository's GitHub address, for source links");
      ("--rev", Arg.Set_string rev, "REV the commit the source links point at");
      ("-o", Arg.Set_string output, "FILE where to write (default standard output)");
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
    write ~root:!root ~build:!build ~scan ~json:!json ~repo_url:!repo_url ~rev:!rev
      ~output:!output
  with Failure message | Sys_error message ->
    prerr_endline ("code_map: " ^ message);
    exit 1
