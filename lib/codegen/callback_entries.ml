(* How a call into C finds the C entry of a function value on WebAssembly
   (docs/design/lowering.md §7). Elsewhere the function carries the entry in the
   32 bits before its code (docs/design/ffi.md ffi-F11), but a WebAssembly
   function is an index into a table, with nothing before it. So each
   module lists its functions C can call in the section `zane_entries`, a
   pair of the function and its C entry each, and the runtime's
   `zane_callback_entry` looks a function up among the pairs of every module
   the linker joined there. *)

let wasm triple = String.starts_with ~prefix:"wasm" triple

(* Whether the module [m] finds entries so. *)
let listed m = wasm (Llvm.target_triple m)

(* The list [name] of globals that LLVM keeps in [m], `llvm.used` or
   `llvm.compiler.used`, replaced by [changed] of it, or left out when that is
   empty. *)
let relist m name changed =
  let before =
    match Llvm.lookup_global name m with
    | None -> [||]
    | Some g ->
        let all = Option.get (Llvm.global_initializer g) in
        let kept = Array.init (Llvm.num_operands all) (Llvm.operand all) in
        Llvm.delete_global g;
        kept
  in
  match changed before with
  | [||] -> ()
  | after ->
      let all = Llvm.define_global name (Llvm.const_array (Llvm.pointer_type (Llvm.module_context m)) after) m in
      Llvm.set_linkage Llvm.Linkage.Appending all;
      Llvm.set_section "llvm.metadata" all

(* Lists that C calls [value] through [entry]. *)
let list m ~value ~entry =
  let pair = Llvm.const_struct (Llvm.module_context m) [| value; entry |] in
  let held = Llvm.define_global (Llvm.value_name entry ^ ".listed") pair m in
  Llvm.set_linkage Llvm.Linkage.Internal held;
  Llvm.set_global_constant true held;
  Llvm.set_section "zane_entries" held;
  (* Only the section's bounds name the pair, so LLVM is told to keep it. *)
  relist m "llvm.compiler.used" (fun before -> Array.append before [| held |])

(* The C entry of the function value [v]. *)
let find m b v =
  let ptr = Llvm.pointer_type (Llvm.module_context m) in
  let t = Llvm.function_type ptr [| ptr |] in
  let f = Llvm.declare_function "zane_callback_entry" t m in
  Llvm.build_call t f [| v |] "" b
