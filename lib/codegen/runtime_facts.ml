(* The runtime functions' behaviour, as LLVM attributes on their
   declarations (docs/design/lowering.md §9, "What LLVM is told"). Each
   function's attributes are the [attributes] field of its row of
   [Cgt.Runtime.facts]. An attribute is a contract on the C body, not a hint: one the body breaks is
   a miscompile, so each below is one the body in runtime/*.c is known to
   keep. Only those that change what LLVM makes of a program are given;
   docs/experiments/runtime-attrs/ records the attributes measured and left out.

   How each attribute is spelled inside LLVM changes between releases, so
   LLVM's parser makes them, from a declaration written as text ([text]).

   A body the program takes from the runtime's bitcode to inline
   ([Runtime_bodies]) replaces the declaration, and with it the
   declaration's attributes, so [mark] puts them back on whatever the
   module holds under each name once the bodies are linked: on a call LLVM
   does not inline they are all LLVM has about the callee. *)

module R = Cgt.Runtime

let ir_type = function
  | R.Void -> "void"
  | R.I32 -> "i32"
  | R.I64 -> "i64"
  | R.F32 -> "float"
  | R.F64 -> "double"
  | R.Ptr -> "ptr"

(* [fn]'s declaration as LLVM's text, with its attributes. *)
let text fn =
  let f = (R.facts fn).R.attributes in
  let ret, params = R.signature fn in
  let attr i = match List.nth_opt f.R.on_params i with Some a -> " " ^ a | None -> "" in
  let params = List.mapi (fun i t -> ir_type t ^ attr i) params in
  Printf.sprintf "declare %s%s @f(%s) %s" (if f.R.on_ret = "" then "" else f.R.on_ret ^ " ") (ir_type ret)
    (String.concat ", " params) f.R.on_fn

(* The attributes [text] gives [fn], parsed in [ctx]: the function's, the
   result's and each parameter's. *)
let parsed ctx fn =
  let m = Llvm_irreader.parse_ir ctx (Llvm.MemoryBuffer.of_string (text fn)) in
  let f = Option.get (Llvm.lookup_function "f" m) in
  let at i = Llvm_extra.function_attrs f i in
  let n = List.length (snd (R.signature fn)) in
  let attrs =
    (Llvm.AttrIndex.Function, at Llvm.AttrIndex.Function)
    :: (Llvm.AttrIndex.Return, at Llvm.AttrIndex.Return)
    :: List.init n (fun i -> (Llvm.AttrIndex.Param i, at (Llvm.AttrIndex.Param i)))
  in
  Llvm.dispose_module m;
  attrs

(* [fn]'s attributes added to [f], the runtime's function in some module. *)
let apply f fn =
  List.iter
    (fun (index, attrs) -> Array.iter (fun a -> Llvm.add_function_attr f a index) attrs)
    (parsed (Llvm.module_context (Llvm.global_parent f)) fn)

(* Every runtime function [m] declares or holds a body of given its
   attributes, as after the runtime's bodies are linked into it. *)
let mark m =
  List.iter (fun fn -> Option.iter (fun f -> apply f fn) (Llvm.lookup_function (R.name fn) m)) R.all
