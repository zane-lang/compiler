(* Where the program wrote each loop, for the report of `ZANE_SIMD_REPORT=1`
   (docs/experiments/simd-map, step 9). With the switch off this module
   records nothing and every loop's [at] is [None].

   `loop`, `in`, `map` and `each` are verbs of `core`, so a loop's own
   position is a line of `core`. The report names the call that the program
   wrote instead: a loop's site is the call that entered `core`. A verb of
   `core` that is not written out where it is called becomes a function, which
   several calls can share. The site of a loop in it is the function's symbol
   after a `@`, and [callers] holds the calls of each such function. *)

let on () = Switches.get Switches.simd_report

(* A call at [span] of the verb spelled [name]. *)
let written span name =
  let p = span.Source.Span.start_ in
  Printf.sprintf "%s\t%d\t%s" p.Lexing.pos_fname p.Lexing.pos_lnum name

(* Whether [s] takes a block or a function, as every verb does whose loop
   runs code of the caller's. *)
let runs_code (s : Tst.Signature.t) =
  List.exists
    (fun (p : Tst.Signature.param) ->
      match p.Tst.Signature.ty with
      | Tst.Ty.Verb _ | Tst.Ty.Concept (Tst.Ty.Block _) -> true
      (* Default: any other argument is data. *)
      | _ -> false)
    s.Tst.Signature.params

(* The site of a loop inside `core` that runs none of the program's code, such
   as the one in `join`. The report leaves it out. *)
let hidden = "-"

let in_core (s : Tst.Signature.t) = s.Tst.Signature.home = Tst.Signature.Package "core"

(* The site of the code in the function [symbol], made for the verb [s]. *)
let of_function (s : Tst.Signature.t) symbol = if on () && in_core s then Some ("@" ^ symbol) else None

(* The site of the code written out for a call of [s] at [span], where the
   call's own site is [site]. *)
let of_call site span (s : Tst.Signature.t) =
  if not (on () && in_core s) then None
  else match site with Some _ -> site | None -> Some (if runs_code s then written span s.Tst.Signature.name else hidden)

let calls : (string, string) Hashtbl.t = Hashtbl.create 16

(* Records a call of [symbol], made for [s], in code whose site is [site]. *)
let called site span (s : Tst.Signature.t) symbol =
  Option.iter
    (fun from -> if not (List.mem from (Hashtbl.find_all calls symbol)) then Hashtbl.add calls symbol from)
    (of_call site span s)

(* The calls the program wrote that reach [site]. *)
let callers site =
  let rec go seen site =
    if site = hidden then []
    else if not (String.starts_with ~prefix:"@" site) then [ site ]
    else if List.mem site seen then []
    else
      let symbol = String.sub site 1 (String.length site - 1) in
      List.concat_map (go (site :: seen)) (Hashtbl.find_all calls symbol)
  in
  List.sort_uniq compare (go [] site)
