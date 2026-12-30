(* A loop's check of a value it carries round, made once on the way in when
   every way back round the loop brings the value into range by checks the
   loop already makes.

   A worker that keeps a stack in lists pops at the top of each step:
   `sx[t]` with `t` the stack's height, a value the loop carries in a phi
   of its header. LLVM checks `t - 1` against the lists' count there on
   every step, since nothing it can see bounds `t` on the way back round:
   each push raised it by one past a check of its own, and each pop
   lowered it, an argument by induction over the steps that LLVM does not
   make.

   The pass makes it. The header check is a conditional branch on `t - 1 <u
   bound` ([Merged_checks.check]), with `t` a phi of the header and
   [bound] defined outside the loop. For each edge back round the loop, it
   shows that the value `v` the edge carries into the phi is in [1, bound]:

   - `v` is at most [bound] when a check `y <u bound` that passed on the way
     to the edge has `y = v` or `y = v - 1` (the same base plus constants one
     apart, so `v` is `y + 1` exactly and does not wrap, `y` being below a
     bound). The header check itself is one, for `v = t` and `v = t - 1`; a
     push's check of the old height is one for the new height `t + 1`. A
     value that is a phi in the loop is at most [bound] when every value it
     takes on its incoming edges is.
   - `v` is at least 1 when every such check has `y = v - 1`, or when the edge
     is taken only when `v > 0` (signed or unsigned) or `v ~= 0`, as the
     worker's `return this.t > 0` makes it.

   A check passed on the way to an edge when its block dominates the edge's
   source (it cannot be the stop block, which leads nowhere), or is the
   source and the edge leaves by the way the check passes. A failed check
   stops the program, so the dominating check's last run passed, on the
   values the edge sees: each is defined in a block that dominates the check,
   or is [bound], defined outside the loop.

   Then `t - 1 <u bound` holds on every step after the first, by induction.
   The pass moves the check to the end of each block that enters the loop,
   on the value that block brings in, and makes the header's branch pass.
   The first step is checked as before, on the same values, and a program
   that enters with an out-of-range height stops where it stopped.

   The proof compares values, never memory: [bound] is one LLVM value, and
   every check the proof uses compares with that same value. A loop that
   shrinks or replaces a list it checks against, with `remove`,
   `swapRemove` or a new list written to the list's field, reads the list's
   size again inside the loop, so its checks compare with a size defined in
   the loop, and the pass leaves that loop alone (tests/codegen's
   stackShrink). *)

let is_phi v =
  match Llvm.classify_value v with Llvm.ValueKind.Instruction Llvm.Opcode.PHI -> true | _ -> false

(* Whether the branch [t] leads to [into] only when [v] is above zero:
   `v > 0`, `v >u 0` or `v ~= 0` on the edge to [into], or the inverse
   compare on the other edge. *)
let positive t into v =
  Llvm.num_operands t = 3
  &&
  let c = Llvm.operand t 0 in
  let on_true = Llvm.block_of_value (Llvm.operand t 2) == into
  and on_false = Llvm.block_of_value (Llvm.operand t 1) == into in
  match Llvm.classify_value c with
  | Llvm.ValueKind.Instruction Llvm.Opcode.ICmp -> (
      let a = Llvm.operand c 0 and b = Llvm.operand c 1 in
      let zero x = Llvm.int64_of_const x = Some 0L in
      match Llvm.icmp_predicate c with
      | Some (Llvm.Icmp.Sgt | Llvm.Icmp.Ugt | Llvm.Icmp.Ne) -> on_true && a == v && zero b
      | Some (Llvm.Icmp.Slt | Llvm.Icmp.Ult) -> on_true && b == v && zero a
      | Some (Llvm.Icmp.Sle | Llvm.Icmp.Eq) -> on_false && a == v && zero b
      | _ -> false)
  | _ -> false

let func ctx f =
  let dom = lazy (Frame_shadow.dominators f) in
  let dominates a b = (Lazy.force dom) a b in
  let checks =
    lazy
      (Llvm.fold_left_blocks
         (fun acc b -> match Option.bind (Llvm.block_terminator b) Merged_checks.check with Some c -> (b, c) :: acc | None -> acc)
         [] f)
  in
  (* Whether a check of `y <u bound` passed on the way along the edge from
     [src] to [dst], and how [v] stands to its [y]: [Some true] for `y = v - 1`,
     [Some false] for `y = v`. The tighter is taken when several have. *)
  let passed bound v src dst =
    let vb, vk = Range_checks.split v in
    List.fold_left
      (fun found (b, (_, y, bound', pass, _)) ->
        if bound' != bound || not (if b == src then dst == pass else dominates b src) then found
        else
          let yb, yk = Range_checks.split y in
          if yb != vb then found
          else if Int64.sub vk yk = 1L then Some true
          else if vk = yk && found = None then Some false
          else found)
      None (Lazy.force checks)
  in
  (* Whether [v], carried along the edge from [src] to [dst], is at most
     [bound], and whether it is also at least 1, for a loop with header [h].
     [seen] holds the phis already followed, so a cycle of them proves
     nothing. *)
  let rec bounded h bound seen v src dst =
    if is_phi v && Llvm.instr_parent v != h && dominates h (Llvm.instr_parent v) then
      if List.memq v seen || List.length seen > 16 then None
      else
        let into = Llvm.instr_parent v in
        let rec all low = function
          | [] -> Some low
          | (x, from) :: rest -> (
              match bounded h bound (v :: seen) x from into with Some low' -> all (low && low') rest | None -> None)
        in
        all true (Llvm.incoming v)
    else passed bound v src dst
  in
  Llvm.iter_blocks
    (fun h ->
      let t = Option.get (Llvm.block_terminator h) in
      match Merged_checks.check t with
      | None -> ()
      | Some (c, index, bound, _, passes) ->
          let height, k = Range_checks.split index in
          let only_branch = match Llvm.use_begin c with Some u -> Llvm.use_succ u = None | None -> false in
          let outside = function
            | v when Llvm.is_constant v -> true
            | v -> (
                match Llvm.classify_value v with
                | Llvm.ValueKind.Instruction _ -> Llvm.instr_parent v != h && dominates (Llvm.instr_parent v) h
                | Llvm.ValueKind.Argument -> true
                | _ -> false)
          in
          if k = -1L && is_phi height && Llvm.instr_parent height == h && only_branch && outside bound then
            let edges = Llvm.incoming height in
            let back, into = List.partition (fun (_, from) -> dominates h from) edges in
            let round (v, from) =
              match bounded h bound [] v from h with
              | Some true -> true
              | Some false -> positive (Option.get (Llvm.block_terminator from)) h v
              | None -> false
            in
            (* Each edge into the loop leaves a block that ends in a jump
               to the header, where the check can be made instead; and the
               header does nothing before its check that the program could
               see were it to stop at the check first ([Merged_checks.quiet]). *)
            let jumps (_, from) =
              let tf = Option.get (Llvm.block_terminator from) in
              Llvm.instr_opcode tf = Llvm.Opcode.Br && Llvm.num_operands tf = 1
            in
            let fail = Llvm.block_of_value (Llvm.operand t (if passes then 1 else 2)) in
            let plain = match Llvm.instr_begin fail with Llvm.Before i -> not (is_phi i) | Llvm.At_end _ -> false in
            if back <> [] && into <> [] && List.for_all jumps into && plain && Merged_checks.quiet h
               && List.for_all round back
            then begin
              (* The check of [v] on the way in, made where [from] ends. *)
              let on_entry (v, from) =
                let tf = Option.get (Llvm.block_terminator from) in
                let at = Llvm.builder_before ctx tf in
                let i = Llvm.build_add v (Llvm.const_of_int64 (Llvm.type_of v) (-1L) true) "" at in
                let pred = Option.get (Llvm.icmp_predicate c) in
                let l, r = if Llvm.operand c 0 == index then (i, bound) else (bound, i) in
                let ok = Llvm.build_icmp pred l r "" at in
                let pass_to, fail_to = if passes then (h, fail) else (fail, h) in
                ignore (Llvm.build_cond_br ok pass_to fail_to at);
                Llvm.delete_instruction tf
              in
              List.iter on_entry into;
              Llvm.set_operand t 0 (Llvm.const_int (Llvm.i1_type ctx) (if passes then 1 else 0))
            end)
    f

let run m =
  let ctx = Llvm.module_context m in
  Llvm.iter_functions (fun f -> if not (Llvm.is_declaration f) then func ctx f) m

(* The header's check, now passing, is folded away. *)
let again = "function(simplifycfg)"
