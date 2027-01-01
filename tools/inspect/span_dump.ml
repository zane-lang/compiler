(* Print every node in a parsed file with the source text its span covers.

   A span is only ever wrong by pointing at the wrong text, and the cheapest
   way to see where is to read it back out of the source. Each line is one node: its
   variant label, and the text between its span's two positions.

   The walk itself is not here. Rendering a stage's nodes is that stage's
   business, so it lives in [Cst.To_span_text] and [Sst.To_span_text], the
   span-side counterparts of [Cst.To_tree_graph] and [Sst.To_tree_graph]. This
   file is the frontend: it reads the source, parses it, picks the stage, and
   prints what the adapter returns. The stage is selected the same way the
   compiler frontend selects it, with `--cst` or `--sst`, or `--tst` for the
   typed tree [Tst.To_span_text] walks. The TST is built from packages, not a
   file, so `--tst` takes `--package DIR` flags the way the compiler's own
   `--tst` does. It takes no `--archives`, so a package whose `package.coda`
   names an archive by URL is an error.

   The output is checked in under `tests/parser/golden/` and compared on every
   run, so a grammar change that moves a span shows the move as a diff rather
   than as nothing at all. *)

(* The CST is the default for the same reason it is the compiler's: it is the
   source as written, and a reader checking the parser wants the CST. *)
type stage = Cst | Sst

type request = File of stage * string | Packages of string list

let usage () =
  prerr_endline "usage: span_dump [--cst|--sst] SOURCE";
  prerr_endline "       span_dump --tst --package DIR [--package DIR ...]";
  exit 2

let arguments () =
  let rec go stage rest =
    match rest with
    | "--cst" :: rest -> go Cst rest
    | "--sst" :: rest -> go Sst rest
    | [ source ] when not (String.starts_with ~prefix:"-" source) ->
        File (stage, source)
    | _ -> usage ()
  in
  let rec packages dirs = function
    | [] -> if dirs = [] then usage () else Packages (List.rev dirs)
    | "--package" :: dir :: rest -> packages (dir :: dirs) rest
    | _ -> usage ()
  in
  match List.tl (Array.to_list Sys.argv) with
  | "--tst" :: rest -> packages [] rest
  | rest -> go Cst rest

(* A build that does not check prints its diagnostics and no spans, as the
   compiler's `--tst` prints no tree. *)
let run_packages dirs =
  let requests =
    List.map
      (fun directory -> { Tst.Assembly.manifest_name = None; directory; stamp = None })
      dirs
  in
  let checked packages =
    Result.bind (Driver.c_code packages) (fun c ->
        Result.map (fun program -> (packages, program)) (Driver.check ~c packages))
  in
  match Result.bind (Driver.assemble requests) checked with
  | Ok (packages, program) -> print_string (Tst.to_span_text packages program)
  | Error failure ->
      List.iter prerr_string (Driver.render failure);
      exit 1

let run_file stage path =
  let input = In_channel.with_open_text path In_channel.input_all in
  match Cst.parse path input with
  | Error diagnostic ->
      prerr_string (Diagnostic.render ~source:input diagnostic);
      exit 1
  | Ok package ->
      print_string
        (match stage with
        | Cst -> Cst.to_span_text ~source:input package
        | Sst -> Sst.to_span_text ~source:input (Sst.of_cst package))

let () =
  match arguments () with
  | File (stage, path) -> run_file stage path
  | Packages dirs -> run_packages dirs
