(* The package constants that fold (docs/design/optimization.md opt-O9). A
   constant's maker (docs/design/lowering.md low-L16) is run as the program would
   run it the first time the constant is read. A constant whose maker
   finishes with a value that can be written as code, and makes no output,
   folds: a read of the constant anywhere folds to that value. Making one
   constant may read another, so the search repeats until a pass finds no
   new constant that folds. *)

open Cgt.Nodes
module V = Value

(* Every constant of [p] whose maker [p] has a body for, by its two
   variables, none of them computed yet. *)
let register (prog : Eval.program) (p : Program.t) =
  let bodies = Hashtbl.create 64 in
  List.iter
    (fun (f : Func.t) -> if f.Func.linkage <> Linkage.Imported then Hashtbl.replace bodies f.Func.symbol ())
    p.Program.funcs;
  let all =
    List.filter_map
      (fun (c : Constant.t) ->
        if Hashtbl.mem bodies c.Constant.maker then
          Some { Eval.maker = c.Constant.maker; state = c.Constant.state; value = c.Constant.value; known = None }
        else None)
      p.Program.constants
  in
  List.iter
    (fun (k : Eval.constant) ->
      Hashtbl.replace prog.Eval.constants k.Eval.state k;
      Hashtbl.replace prog.Eval.constants k.Eval.value k)
    all;
  all

let find (prog : Eval.program) (p : Program.t) =
  let all = register prog p in
  let made (k : Eval.constant) =
    let run = Eval.start ~making:k.Eval.state prog in
    match
      let p = Eval.ptr_of (Eval.call run k.Eval.maker []) in
      (V.load p, run.Eval.outputs)
    with
    | value, [] -> (
        match V.export value with
        | Some c when V.size c <= Materialize.max_size -> Some c
        | _ -> None)
    | _, _ :: _ -> None
    | exception (V.Stop _ | Eval.Left _ | Eval.Returned _) -> None
  in
  let rec pass () =
    let found =
      List.fold_left
        (fun found (k : Eval.constant) ->
          if k.Eval.known <> None then found
          else
            match made k with
            | Some c ->
                k.Eval.known <- Some c;
                true
            | None -> found)
        false all
    in
    if found then pass ()
  in
  pass ()
