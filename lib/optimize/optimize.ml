(* Stage 5 (docs/design/optimization.md): every value the program can
   compute at compile time, computed then. The package constants that
   fold are found first, so that a read of one folds wherever it is; then
   each function is folded from the leaves up. A call into C runs on the C modules [c]
   (docs/design/ffi.md ffi-F16), which live while [run] does. *)

open Cgt.Nodes

let run ?(c = []) (p : Program.t) =
  let p = Peel.program p in
  let prog = Eval.program_of ~c p in
  Constants.find prog p;
  let failed = Value.Key.create 64 in
  (* Callees first, a spawned call's thunk and a function named as a value
     among them, each folded body replacing its original, so that a
     caller's evaluation runs what its callees folded to (opt-O6). A call back
     into a function still being folded runs its original body. *)
  let calls (f : Func.t) =
    let found = ref [] in
    Cgt.Traverse.walk_stats
      (fun e ->
        match e.Expr.node with
        | Expr.Call { fn; _ } | Expr.Function fn -> found := fn :: !found
        (* Default: only a direct call and a function's value name a function; any other node, a new
           one included, names none. A callee missed here is folded later, and its caller runs its
           original body, which gives the same value. *)
        | _ -> ())
      (* Default: only a spawn names a function among the statements; any other statement, a new one
         included, names none. *)
      (function Stat.Spawn { thunk; _ } -> found := thunk :: !found | _ -> ())
      f.Func.body;
    !found
  in
  let folded = Hashtbl.create 64 and visiting = Hashtbl.create 64 in
  let rec visit (f : Func.t) =
    if not (Hashtbl.mem folded f.Func.symbol || Hashtbl.mem visiting f.Func.symbol) then begin
      Hashtbl.replace visiting f.Func.symbol ();
      List.iter
        (fun fn -> Option.iter (fun (e : Eval.entry) -> visit e.Eval.func) (Eval.Funcs.find_opt prog.Eval.funcs fn))
        (calls f);
      let g = Fold.func prog failed f in
      Eval.Funcs.replace prog.Eval.funcs g.Func.symbol (Eval.entry g);
      Hashtbl.replace folded f.Func.symbol g
    end
  in
  List.iter visit p.Program.funcs;
  Literal_locals.program @@ Strip.program @@ Loop_pushes.program
    { p with Program.funcs = List.map (fun (f : Func.t) -> Hashtbl.find folded f.Func.symbol) p.Program.funcs }

let read_outside () = !Eval.read_outside

type clock = Eval.clock = Live | Recorded of int64 list ref | Replayed of (unit -> int64 option)

let comptime = Comptime.run

module Value = Value

let constants (p : Program.t) =
  let prog = Eval.program_of p in
  Constants.find prog p;
  let types = Hashtbl.create 16 and found = Hashtbl.create 16 in
  List.iter (fun (g : Global.t) -> Hashtbl.replace types g.Global.symbol g.Global.ty) p.Program.globals;
  List.iter
    (fun (k : Constant.t) ->
      match (Hashtbl.find_opt prog.Eval.constants k.Constant.state, Hashtbl.find_opt types k.Constant.value) with
      | Some { Eval.known = Some c; _ }, Some ty -> Hashtbl.replace found k.Constant.maker (ty, c)
      | _ -> ())
    p.Program.constants;
  found
