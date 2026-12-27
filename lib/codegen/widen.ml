(* Loops whose passes are independent (Stat.Repeat's [independent]) run
   several passes at once (docs/experiments/simd-map; `ZANE_SIMD_MAP=1`). *)

(* The `llvm.loop` node codegen puts on such a loop. *)
let mark ctx = Llvm_extra.loop_id ctx [| Llvm.mdnode ctx [| Llvm.mdstring ctx "zane.independent" |] |]
