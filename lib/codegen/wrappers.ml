(* The functions an unoptimized build inlines into every caller
   (docs/design/optimization.md opt-O12).

   `core` writes even `Int +` as a one-line wrapper over an intrinsic, and a
   program that calls each one runs several times slower than one that has
   them inlined. LLVM's own inliner weighs a call by the code the passes
   after it in an optimized build will make of the result. Without those passes a
   callee's locals stay the caller's for good, so inlining functions that
   hold large value arrays into one caller can make its frame overflow the
   stack. An unoptimized build therefore inlines only what [mark] picks, by
   LLVM's always-inliner: a function whose locals each take at most
   [largest] bytes, which is not [shared], whose every callee with a body
   in the module is picked too, and which is at most [most] instructions
   long once they are inlined into it. Measuring a function with its
   callees inlined keeps a chain of functions that each call the function below
   twice from doubling at every step: no call site grows its caller by more
   than [most]. A function that can reach itself is never picked, since
   nothing on the cycle is picked first. *)

(* The type an `alloca` makes room for (llvm_stubs.c). *)
external allocated_type : Llvm.llvalue -> Llvm.lltype = "zane_allocated_type"

let most = 24
let largest = 64L

let fold_instrs g init f = Llvm.fold_left_blocks (fun acc b -> Llvm.fold_left_instrs g acc b) init f

(* The functions with a body in the module that [f] calls by name, once
   for each call. *)
let callees f =
  fold_instrs
    (fun acc i ->
      match Llvm.instr_opcode i with
      | Llvm.Opcode.Call | Llvm.Opcode.Invoke ->
          let callee = Llvm.operand i (Llvm.num_operands i - 1) in
          if Llvm.classify_value callee = Llvm.ValueKind.Function && not (Llvm.is_declaration callee)
          then callee :: acc
          else acc
      | _ -> acc)
    [] f

(* Whether every local [f] holds is one value of at most [largest] bytes. *)
let small_locals data_layout f =
  fold_instrs
    (fun ok i ->
      ok
      && (Llvm.instr_opcode i <> Llvm.Opcode.Alloca
         || Llvm.int64_of_const (Llvm.operand i 0) = Some 1L
            && Llvm_target.DataLayout.abi_size (allocated_type i) data_layout <= largest))
    true f

(* A generic instance or a package constant, which an object defines for
   every object that links with it (docs/design/separate-compilation.md
   sep-C4), and which LLVM would drop once inlined into every caller here. *)
let shared f =
  List.mem (Llvm.linkage f) Llvm.Linkage.[ Link_once; Link_once_odr; Weak; Weak_odr ]

let never_inlined f =
  let noinline = Llvm.enum_attr_kind "noinline" in
  Array.exists
    (fun a -> match Llvm.repr_of_attr a with Llvm.AttrRepr.Enum (k, _) -> k = noinline | _ -> false)
    (Llvm_extra.function_attrs f Llvm.AttrIndex.Function)

(* Every function [m] has that the rule above picks, marked
   `alwaysinline`. *)
let mark data_layout m =
  let candidates =
    Llvm.fold_left_functions
      (fun acc f ->
        let own = fold_instrs (fun n _ -> n + 1) 0 f in
        if
          (not (Llvm.is_declaration f))
          && not (shared f)
          && own <= most
          && small_locals data_layout f
          && not (never_inlined f)
        then (f, own, callees f) :: acc
        else acc)
      [] m
  in
  (* Each picked function, with its length once its callees are inlined. *)
  let picked = Hashtbl.create 64 in
  let rec grow () =
    let added =
      List.fold_left
        (fun added (f, own, calls) ->
          if Hashtbl.mem picked f || not (List.for_all (Hashtbl.mem picked) calls) then added
          else
            let length = List.fold_left (fun n g -> n + Hashtbl.find picked g) own calls in
            if length > most then added
            else begin
              Hashtbl.replace picked f length;
              true
            end)
        false candidates
    in
    if added then grow ()
  in
  grow ();
  let always = Llvm.create_enum_attr (Llvm.module_context m) "alwaysinline" 0L in
  Hashtbl.iter (fun f _ -> Llvm.add_function_attr f always Llvm.AttrIndex.Function) picked
