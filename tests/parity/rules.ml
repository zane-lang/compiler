(* Rule parity: one rule of the language, broken by every kind of
   declaration it covers, must draw one diagnostic with one wording. The
   checker reaches locals, parameters, type parameters, fields and imports
   from different passes, so this test holds them to one message: no declaration reuses an identifier in scope
   (lexical.md §4.5), a list declares each identifier once, and a concept
   type is never storage (syntax.md §2.8).

   Each fixture in rules/ holds a prelude, then cases. A case starts with a
   line `// --- case: KIND | ROLE`, or `// --- case: KIND | ROLE | NAME`,
   where KIND names the declaration, such as "local" or "type header", ROLE is the phrase the message
   uses for it, such as "a local" or "the result of `wrap`", and NAME is
   the identifier the case declares when it differs between cases, such as
   a type parameter `Clash` beside a local `clash`. The runner checks the
   prelude followed by each case, alone, as a package of its own, and fails
   when a case reports anything but exactly one diagnostic, or when two
   cases' messages differ once each case's ROLE reads "<role>", its NAME
   reads "<name>", every position reads "<where>" and a closing note
   "(in ...)", which names the instance a diagnostic came from, is left
   out. For each fixture it prints the shared message, then each case's
   KIND and the line and column of its diagnostic,
   counted from the case's first line, and its note when it has one. *)

let package = "rules"
let case_marker = "// --- case:"
let case_file = "main.zn"

let read path = In_channel.with_open_bin path In_channel.input_all
let lines text = String.split_on_char '\n' text
let write path text = Out_channel.with_open_bin path (fun oc -> output_string oc text)

let rec mkdir_p dir =
  if not (Sys.file_exists dir) then begin
    mkdir_p (Filename.dirname dir);
    Sys.mkdir dir 0o755
  end

let rec remove path =
  if Sys.is_directory path then begin
    Array.iter (fun entry -> remove (Filename.concat path entry)) (Sys.readdir path);
    Sys.rmdir path
  end
  else Sys.remove path

let starts_with ~prefix s =
  String.length s >= String.length prefix && String.equal (String.sub s 0 (String.length prefix)) prefix

type case = { kind : string; role : string; name : string option; body : string list }

(* The prelude, and the cases in written order. *)
let split path =
  let parse_header l =
    let rest = String.sub l (String.length case_marker) (String.length l - String.length case_marker) in
    match List.map String.trim (String.split_on_char '|' rest) with
    | [ kind; role ] -> (kind, role, None)
    | [ kind; role; name ] -> (kind, role, Some name)
    | _ -> failwith (Printf.sprintf "%s: a case line names KIND | ROLE, or KIND | ROLE | NAME: %s" path l)
  in
  let rec go prelude cases = function
    | [] -> (List.rev prelude, List.rev_map (fun c -> { c with body = List.rev c.body }) cases)
    | l :: rest when starts_with ~prefix:case_marker (String.trim l) ->
        let kind, role, name = parse_header (String.trim l) in
        go prelude ({ kind; role; name; body = [] } :: cases) rest
    | l :: rest -> (
        match cases with
        | [] -> go (l :: prelude) cases rest
        | c :: others -> go prelude ({ c with body = l :: c.body } :: others) rest)
  in
  go [] [] (lines (read path))

(* Replaces every occurrence of [from] in [s]. *)
let swap ~from ~into s =
  let n = String.length from in
  if n = 0 then s
  else begin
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
  end

(* [message] with every position in a case's file, `.../main.zn:LINE`,
   written as "<where>". The position is matched by the file's name and
   the digits after it, back to the space before it, rather than by the
   whole path: Windows spells the temporary directory differently in a
   diagnostic, with a short name and mixed separators. *)
let unwhere message =
  let marker = Filename.basename case_file ^ ":" in
  let m = String.length marker and n = String.length message in
  let b = Buffer.create n in
  let rec go from i =
    if i + m > n then Buffer.add_string b (String.sub message from (n - from))
    else if String.equal (String.sub message i m) marker then begin
      let start = match String.rindex_from_opt message (max 0 (i - 1)) ' ' with Some s -> s + 1 | None -> 0 in
      let start = max start from in
      let stop = ref (i + m) in
      while !stop < n && message.[!stop] >= '0' && message.[!stop] <= '9' do incr stop done;
      Buffer.add_string b (String.sub message from (start - from));
      Buffer.add_string b "<where>";
      go !stop !stop
    end
    else go from (i + 1)
  in
  go 0 0;
  Buffer.contents b

(* [message] without a closing note "(in ...)", and the note. *)
let split_note message =
  let marker = " (in " in
  let rec find i =
    if i < 0 then None
    else if i + String.length marker <= String.length message && String.equal (String.sub message i (String.length marker)) marker
    then Some i
    else find (i - 1)
  in
  match find (String.length message - String.length marker) with
  | Some i when message.[String.length message - 1] = ')' ->
      (String.sub message 0 i, Some (String.sub message (i + 1) (String.length message - i - 1)))
  | _ -> (message, None)

type result = { case : case; reported : (int * int * string) list }

let check_case ~work ~prelude index (c : case) =
  let dir = Filename.concat work (Printf.sprintf "case%d" index) in
  mkdir_p dir;
  let file = Filename.concat dir case_file in
  write file (String.concat "\n" (prelude @ c.body) ^ "\n");
  let request = { Tst.Assembly.manifest_name = Some package; directory = dir; stamp = None } in
  let reported =
    match Tst.Assembly.assemble_requests [ request ] with
    | Error { diagnostics; _ } -> diagnostics
    | Ok packages -> (Tst.check packages).Tst.Semantics.diagnostics
  in
  let first = List.length prelude + 1 in
  {
    case = c;
    reported =
      List.map
        (fun (d : Diagnostic.t) ->
          let line, col =
            match d.location with
            | Diagnostic.Location.Span s ->
                let p = s.Source.Span.start_ in
                (p.Lexing.pos_lnum - first + 1, p.Lexing.pos_cnum - p.Lexing.pos_bol + 1)
            | _ -> (0, 0)
          in
          (line, col, unwhere d.message))
        reported;
  }

let run_fixture ~work path =
  let prelude, cases = split path in
  let work = Filename.concat work (Filename.remove_extension (Filename.basename path)) in
  let results = List.mapi (check_case ~work ~prelude) cases in
  Printf.printf "%s\n" (Filename.basename path);
  let shared r =
    match r.reported with
    | [ (_, _, message) ] ->
        let message = swap ~from:r.case.role ~into:"<role>" (fst (split_note message)) in
        Some
          (match r.case.name with
          | Some name -> swap ~from:("`" ^ name ^ "`") ~into:"`<name>`" message
          | None -> message)
    | _ -> None
  in
  let wrong = List.filter (fun r -> Option.is_none (shared r)) results in
  List.iter
    (fun r ->
      Printf.eprintf "%s: the case %s reports %d diagnostics, not one\n" path r.case.kind (List.length r.reported);
      List.iter (fun (l, c, m) -> Printf.eprintf "  %d:%d: %s\n" l c m) r.reported)
    wrong;
  let messages = List.sort_uniq String.compare (List.filter_map shared results) in
  (match messages with
  | [ m ] -> Printf.printf "  %s\n" m
  | ms ->
      Printf.eprintf "%s: the cases report %d different messages\n" path (List.length ms);
      List.iter
        (fun r -> Option.iter (fun m -> Printf.eprintf "  %s: %s\n" r.case.kind m) (shared r))
        results);
  List.iter
    (fun r ->
      match r.reported with
      | [ (l, c, m) ] ->
          Printf.printf "  %s at %d:%d%s\n" r.case.kind l c
            (match snd (split_note m) with Some n -> " " ^ n | None -> "")
      | _ -> ())
    results;
  wrong = [] && List.length messages = 1

let () =
  let dir =
    match Sys.argv with
    | [| _; dir |] -> dir
    | _ ->
        prerr_endline "usage: rules.exe FIXTURE_DIRECTORY";
        exit 2
  in
  let fixtures =
    Sys.readdir dir |> Array.to_list
    |> List.filter (fun f -> Filename.check_suffix f ".zn")
    |> List.sort String.compare
  in
  let work = Filename.temp_dir "zane-rules" "" in
  let agree =
    Fun.protect
      ~finally:(fun () -> remove work)
      (fun () -> List.for_all Fun.id (List.map (fun f -> run_fixture ~work (Filename.concat dir f)) fixtures))
  in
  if not agree then exit 1
