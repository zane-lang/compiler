(* Loops whose passes are independent (Stat.Repeat's [independent]) run
   several passes at once (docs/experiments/simd-map; `ZANE_SIMD_MAP=1`), and
   with `ZANE_SIMD_LOOPS=1` so do other loops that widen_stubs.cpp proves
   independent. *)

(* The notes of the `llvm.loop` node codegen puts on such a loop. LLVM must not unroll it
   before it is widened; widen_stubs.cpp takes the node off again. *)
let mark ctx =
  let note name = Llvm.mdnode ctx [| Llvm.mdstring ctx name |] in
  [ note "zane.independent"; note "llvm.loop.unroll.disable" ]

(* The mark on the branch that picks between the two copies codegen makes of a
   loop no other loop holds, one for a long count and one for a short. When
   LLVM has since inlined that loop into a loop that may be widened,
   widen_stubs.cpp keeps the short copy alone. *)
let copies ctx branch = Llvm.set_metadata branch (Llvm.mdkind_id ctx "zane.copies") (Llvm.mdnode ctx [||])

(* [pipeline] cut before the function passes that hold LLVM's loop
   vectorizer: every function is inlined and simplified by then, and no
   loop is vectorized or partly unrolled yet. *)
let cut pipeline =
  let start = ",function<eager-inv>(float2int" in
  let n = String.length start in
  let rec find i =
    if i + n > String.length pipeline then None
    else if String.sub pipeline i n = start then
      Some (String.sub pipeline 0 i, String.sub pipeline (i + 1) (String.length pipeline - i - 1))
    else find (i + 1)
  in
  find 0

external widen : Llvm.llmodule -> Llvm_target.TargetMachine.t -> bool -> bool -> int = "zane_widen"

(* Runs [pipeline] over [m], reporting on its loops ([Simd_report]) and widening the marked loops at the cut. *)
let run_passes m pipeline tm =
  let run passes = Llvm_passbuilder.run_passes m passes tm (Llvm_passbuilder.create_passbuilder_options ()) in
  Simd_report.over m @@ fun () ->
  match if Switches.get Switches.simd_map || Switches.get Switches.simd_loops then cut pipeline else None with
  | None -> run pipeline
  | Some (before, after) ->
      Result.bind (run before) (fun () ->
          Option.iter (fun path -> Llvm.print_module (path ^ ".before") m) (Switches.get Switches.dump_opt);
          ignore (widen m tm (Switches.get Switches.verbose) (Switches.get Switches.simd_loops));
          Option.iter (fun path -> Llvm.print_module (path ^ ".widened") m) (Switches.get Switches.dump_opt);
          run after)
