(* Placement parity: the language gives a declaration one meaning in a
   function body, where it declares a local, and at package scope, where it
   declares a package constant (docs/design/desugaring.md §2.7, and
   docs/design/semantics.md, "Bodies"). The checker reaches the two from
   different passes ([Statements] and [Constants]), so this test holds them
   to the same diagnostics.

   Each fixture file holds a prelude and a block of declarations, separated
   by a line that reads exactly [marker]. The runner writes the block twice:
   once indented inside a function body, and once at package scope after the
   prelude. It checks each placement as a package of its own, maps every
   diagnostic's position back to the fixture's line and column, and fails
   when the two placements report different diagnostics. The words "a local"
   and "a constant" name the placement in some messages, and the runner reads
   both as "a declaration". For each fixture it prints the diagnostics both
   placements share, which the golden file holds, so a fixture that stops
   producing its diagnostics in both placements shows up too.

   A fixture writes only declarations the language gives the same meaning in
   both placements. A `^` type is one it leaves out: a local may hold a
   roaming owner and a constant may not (syntax.md §2.3). A declaration names
   only the prelude and the declarations above it, since a local is in scope
   only after its declaration. *)

let marker = "// --- declarations ---"
let package = "parity"

(* The function the body placement declares its locals in. Its name and
   return type are not written anywhere else in a fixture. *)
let holder = "@primitives$Unit parityHolder() {"
let holder_end = [ "\treturn @primitives$Unit();"; "}" ]

let read path = In_channel.with_open_bin path In_channel.input_all
let lines text = String.split_on_char '\n' text

let split path =
  let rec go before = function
    | [] -> failwith (Printf.sprintf "%s has no line `%s`" path marker)
    | l :: rest when String.equal (String.trim l) marker -> (List.rev before, rest)
    | l :: rest -> go (l :: before) rest
  in
  go [] (lines (read path))

let rec mkdir_p dir =
  if not (Sys.file_exists dir) then begin
    mkdir_p (Filename.dirname dir);
    Sys.mkdir dir 0o755
  end

let write path text = Out_channel.with_open_bin path (fun oc -> output_string oc text)

(* A position in the fixture: the line counted from the fixture's first line,
   and the column. *)
type place = Prelude of int * int | Declaration of int * int | Elsewhere of int * int

(* The fixture's lines, placed in a body or at package scope, and the function
   that maps a written line and column back to [place]. Both placements keep
   the prelude's lines where they are, so prelude positions match. *)
let placed ~prelude ~decls = function
  | `Body ->
      let written = prelude @ [ holder ] @ List.map (fun l -> "\t" ^ l) decls @ holder_end in
      let first = List.length prelude + 2 in
      let at line col =
        if line < first - 1 then Prelude (line, col)
        else if line >= first && line < first + List.length decls then Declaration (line - first + 1, col - 1)
        else Elsewhere (line, col)
      in
      (written, at)
  | `Package ->
      let written = prelude @ decls in
      let first = List.length prelude + 1 in
      let at line col =
        if line < first then Prelude (line, col) else Declaration (line - first + 1, col)
      in
      (written, at)

(* Both placement words read as one. *)
let unplace message =
  let swap ~from ~into s =
    let n = String.length from in
    let b = Buffer.create (String.length s) in
    let i = ref 0 in
    while !i < String.length s do
      if !i + n <= String.length s && String.equal (String.sub s !i n) from then begin
        Buffer.add_string b into;
        i := !i + n
      end
      else begin
        Buffer.add_char b s.[!i];
        incr i
      end
    done;
    Buffer.contents b
  in
  message |> swap ~from:"a local" ~into:"a declaration" |> swap ~from:"a constant" ~into:"a declaration"

let describe = function
  | Prelude (l, c) -> Printf.sprintf "prelude %d:%d" l c
  | Declaration (l, c) -> Printf.sprintf "declaration %d:%d" l c
  | Elsewhere (l, c) -> Printf.sprintf "outside the fixture %d:%d" l c

(* The diagnostics one placement reports, each as a line naming its place in
   the fixture, in the order of their places. *)
let diagnostics ~work ~prelude ~decls placement =
  let written, at = placed ~prelude ~decls placement in
  let dir = Filename.concat work (match placement with `Body -> "body" | `Package -> "package") in
  mkdir_p dir;
  write (Filename.concat dir "main.zn") (String.concat "\n" written ^ "\n");
  let request = { Tst.Assembly.manifest_name = Some package; directory = dir; stamp = None } in
  let reported =
    match Tst.Assembly.assemble_requests [ request ] with
    | Error { diagnostics; _ } -> diagnostics
    | Ok packages -> (Tst.check packages).Tst.Semantics.diagnostics
  in
  List.map
    (fun (d : Diagnostic.t) ->
      let place =
        match d.location with
        | Diagnostic.Location.Span s ->
            let p = s.Source.Span.start_ in
            Some (at p.Lexing.pos_lnum (p.Lexing.pos_cnum - p.Lexing.pos_bol + 1))
        | _ -> None
      in
      (place, unplace d.message))
    reported
  |> List.sort compare
  |> List.map (fun (place, message) ->
         Printf.sprintf "%s: %s" (match place with Some p -> describe p | None -> "no position") message)

(* Prints the diagnostics both placements share, and returns whether both
   placements report the same diagnostics. *)
let run_fixture ~work path =
  let prelude, decls = split path in
  let decls = List.filter (fun l -> not (String.equal (String.trim l) "")) decls in
  let work = Filename.concat work (Filename.remove_extension (Filename.basename path)) in
  let body = diagnostics ~work ~prelude ~decls `Body in
  let package = diagnostics ~work ~prelude ~decls `Package in
  Printf.printf "%s\n" (Filename.basename path);
  if List.equal String.equal body package then begin
    List.iter (Printf.printf "  %s\n") body;
    true
  end
  else begin
    let only these those = List.filter (fun d -> not (List.exists (String.equal d) those)) these in
    Printf.eprintf "%s: the two placements report different diagnostics\n" path;
    List.iter (Printf.eprintf "  only in a body:       %s\n") (only body package);
    List.iter (Printf.eprintf "  only at package scope: %s\n") (only package body);
    false
  end

let rec remove path =
  if Sys.is_directory path then begin
    Array.iter (fun entry -> remove (Filename.concat path entry)) (Sys.readdir path);
    Sys.rmdir path
  end
  else Sys.remove path

let () =
  let dir =
    match Sys.argv with
    | [| _; dir |] -> dir
    | _ ->
        prerr_endline "usage: parity.exe FIXTURE_DIRECTORY";
        exit 2
  in
  let fixtures =
    Sys.readdir dir |> Array.to_list
    |> List.filter (fun f -> Filename.check_suffix f ".zn")
    |> List.sort String.compare
  in
  (* The placements are written to a temporary directory, so a run outside
     Dune leaves nothing in the source tree, and the runner removes it
     however the run ends. *)
  let work = Filename.temp_dir "zane-parity" "" in
  let agree =
    Fun.protect
      ~finally:(fun () -> remove work)
      (fun () -> List.for_all Fun.id (List.map (fun f -> run_fixture ~work (Filename.concat dir f)) fixtures))
  in
  if not agree then exit 1
