(* A branch on a negation made a branch on the value negated, its two ways
   swapped, ahead of the jump threading an optimized build runs at the end
   of LLVM's first function simplification ([Passes.halves]).

   `a <= b` is `~(b < a)` and `a ~= b` is `~(a == b)` in `core`, so an `if`
   on either branches on `xor c, true`, with `c` the compare. `core`'s `elif`
   after it branches on `~this and condition`, which the passes before have
   made `c and condition`; jump threading makes the two one chain only when
   LLVM's LazyValueInfo determines the value of `c` on each edge into the
   `elif`. LazyValueInfo derives facts about an edge only from the value its
   branch tests, here the `xor` rather than `c`, so LLVM derives no value of
   `c`, and the chain tests the `if`'s condition again after the `if`'s
   body. Instruction combining, which would
   make the same swap, runs only after this jump threading, and the jump
   threading after the inliner sees the `if`'s body inlined, where
   LazyValueInfo gives up on any loop in it (zane-lang/compiler#397).

   Each conditional branch on `xor v, true`, with [v] an `i1`, branches on [v]
   instead, to the block it went to when the negation was false, and the
   other way round. The pass leaves a branch with weights unchanged. The `xor` stays
   for its other users; one with none is removed by the passes after. *)

(* The value [x] negates, when [x] is `xor v, true` either way round. *)
let negated ctx x =
  match Llvm.classify_value x with
  | Llvm.ValueKind.Instruction Llvm.Opcode.Xor when Llvm.type_of x == Llvm.i1_type ctx ->
      let a = Llvm.operand x 0 and b = Llvm.operand x 1 in
      let all_ones v = Llvm.is_constant v && Llvm.int64_of_const v = Some (-1L) in
      if all_ones b then Some a else if all_ones a then Some b else None
  | _ -> None

let func ctx f =
  let prof = Llvm.mdkind_id ctx "prof" in
  Llvm.iter_blocks
    (fun b ->
      match Llvm.block_terminator b with
      | Some t when Llvm.instr_opcode t = Llvm.Opcode.Br && Llvm.num_operands t = 3 && Llvm.metadata t prof = None -> (
          (* Operands of a conditional `br`: the condition, then the false and
             the true target. *)
          match negated ctx (Llvm.operand t 0) with
          | Some v ->
              let if_false = Llvm.operand t 1 and if_true = Llvm.operand t 2 in
              Llvm.set_operand t 0 v;
              Llvm.set_operand t 1 if_true;
              Llvm.set_operand t 2 if_false
          | None -> ())
      | _ -> ())
    f

let run m =
  let ctx = Llvm.module_context m in
  Llvm.iter_functions (fun f -> if not (Llvm.is_declaration f) then func ctx f) m
