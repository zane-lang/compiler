(* The report of `ZANE_SIMD_REPORT=1` (docs/experiments/simd-map, step 9): the
   loops the program wrote, and for each whether several of its passes run at
   once, and otherwise why not. simd_sites_stubs.cpp collects the verdicts. *)

let on () = Switches.get Switches.simd_report

(* The note that carries a loop's site (Cgt.Sites) through LLVM's passes. *)
let note ctx = function
  | Some site when on () -> [ Llvm.mdnode ctx [| Llvm.mdstring ctx "zane.at"; Llvm.mdstring ctx site |] ]
  | _ -> []

(* The mark that carries a call's site to [watch]. *)
let mark_call ctx call = function
  | Some site when on () -> Llvm.set_metadata call (Llvm.mdkind_id ctx "zane.from") (Llvm.mdnode ctx [| Llvm.mdstring ctx site |])
  | _ -> ()

external watch : Llvm.llmodule -> unit = "zane_simd_watch"
external verdicts : Llvm.llmodule -> (string * string * string) list = "zane_simd_verdicts"

(* The reasons of widen_stubs.cpp and of LLVM's loop vectorizer, in the words
   of a Zane program, the one to report first when a loop has several. *)
let reasons =
  [
    ("a loop that can end early", "it, or a loop in it, can end early, as a bounds check or a `return` makes it");
    ("an exit of its own", "it, or a loop in it, can end early, as a bounds check or a `return` makes it");
    ("a loop that is not counted", "it, or a loop in it, can end early or has a count not known when it starts");
    ("a value carried from pass to pass", "a pass uses a value the pass before it made, such as a running total");
    ("a write that another pass may reach", "a pass may read or write what another pass writes");
    ("a store to a place every pass shares", "every pass writes the same place");
    ("a value read after the loop", "code after the loop reads a value of its last pass");
    ("a call", "it calls a function that is not written out in it");
    ("an address that is not a sum of steps", "it reads or writes elements at places that do not advance evenly");
    ("LLVM refused it", "LLVM cannot widen it, as when a branch or the count of a loop in it differs between passes");
    ("nothing expected to gain", "no gain is expected");
    ("an integer multiplication that costs more in lanes", "its integer multiplications cost more on this processor when made together");
    ("the cost-model indicates that vectorization is not beneficial", "no gain is expected");
    ("the cost-model indicates that interleaving is not beneficial", "no gain is expected");
    ("could not determine number of loop iterations", "it can end early or has a count not known when it starts");
    ("Cannot vectorize uncountable loop", "it can end early or has a count not known when it starts");
    ("Cannot vectorize early exit loop", "it can end early, as a bounds check or a `return` makes it");
    ("value that could not be identified as reduction is used outside the loop", "a pass uses a value the pass before it made, such as a running total");
    ("call instruction cannot be vectorized", "it calls a function that is not written out in it");
    ("cannot prove it is safe to reorder floating-point operations", "it adds floats into one total, whose order SIMD would change");
    ("runtime pointer checks needed", "a pass may read or write what another pass writes");
    ("cannot identify array bounds", "a pass may read or write what another pass writes");
  ]

let starts prefix s = String.starts_with ~prefix s

let without prefix s = if starts prefix s then String.sub s (String.length prefix) (String.length s - String.length prefix) else s

(* The first of [reasons] that one of [details] gives, or one of LLVM's own
   messages. LLVM goes on after the first obstacle it meets and gives several,
   the later ones often a result of the first. *)
let reason details =
  let details = List.filter (( <> ) "loop not vectorized") (List.map (without "loop not vectorized: ") details) in
  match List.find_opt (fun (from, _) -> List.exists (starts from) details) reasons with
  | Some (_, plain) -> Some plain
  | None -> List.nth_opt details 0

(* The passes run at once, from LLVM's "vectorized loop (vectorization width:
   4, interleaved count: 2)". *)
let width detail = try Scanf.sscanf detail "vectorized loop (vectorization width: %d" (fun n -> Some n) with _ -> None

let shown site = match String.split_on_char '\t' site with
  | [ path; line; name ] -> (path, int_of_string line, name)
  | _ -> (site, 0, "")

(* The report's line for a loop of the file [path], from its verdicts. *)
let verdict path rows =
  let details kind = List.sort_uniq compare (List.filter_map (fun (k, d) -> if k = kind then Some d else None) rows) in
  let has kind = details kind <> [] in
  if has "simd" then
    match List.filter_map width (details "simd") with
    | [] -> "SIMD"
    | ns -> Printf.sprintf "SIMD, %d passes at once" (List.fold_left max 0 ns)
  else if has "inside" then
    let outer = List.sort_uniq compare (List.map shown (List.concat_map Cgt.Sites.callers (details "inside"))) in
    "inside the SIMD loop at "
    ^ String.concat ", "
        (List.map (fun (p, l, _) -> if p = path then Printf.sprintf "line %d" l else Printf.sprintf "%s:%d" p l) outer)
  else
    let scalar why =
      "scalar: " ^ why ^ if has "part" then " (within a pass, some operations run together)" else ""
    in
    match reason (details "scalar") with
    | Some why -> scalar why
    | None ->
        if has "nest" then
          scalar (if Switches.get Switches.simd_loops then "no reason known" else "it holds a loop, and the switch for such loops is off")
        else if has "left" then scalar "no reason known"
        else "no loop is left: the compiler unrolled or removed it"

(* A verdict on a function that several calls share counts for a call only
   when LLVM wrote out no copy of the function for that call. *)
let print rows =
  let table = Hashtbl.create 16 in
  let add (site, kind, detail) =
    List.iter
      (fun at ->
        let key = shown at in
        Hashtbl.replace table key ((kind, detail) :: Option.value ~default:[] (Hashtbl.find_opt table key)))
      (Cgt.Sites.callers site)
  in
  let shared, own = List.partition (fun (site, _, _) -> String.starts_with ~prefix:"@" site) rows in
  List.iter add own;
  let known = Hashtbl.copy table in
  List.iter
    (fun (site, kind, detail) ->
      List.iter (fun at -> if not (Hashtbl.mem known (shown at)) then add (at, kind, detail)) (Cgt.Sites.callers site))
    shared;
  Hashtbl.fold (fun key rows all -> (key, rows) :: all) table []
  |> List.sort (fun (a, _) (b, _) -> compare a b)
  |> List.iter (fun ((path, line, name), rows) -> Printf.eprintf "%s:%d: `%s`: %s\n" path line name (verdict path rows));
  flush stderr

(* Runs [passes] over [m] and prints the report when it is asked for. *)
let over m passes =
  if not (on ()) then passes ()
  else begin
    watch m;
    let result = passes () in
    print (verdicts m);
    result
  end
