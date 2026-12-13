(* The runtime's functions as the emitted code declares and calls them, the
   alias tags its accesses carry, `@math$`'s functions and string literals
   (docs/design/lowering.md low-L2, §9): the second part of Emit, which includes
   it after Emit_types. *)

open Cgt.Nodes
open Loop_shapes
open Call_pieces
open Llvm_extra
open Emit_types
open Loop_copies


(* The runtime's functions, declared the first time a call needs one, with
   the signature [Cgt.Runtime] gives each. *)
let runtime env fn =
  let name = Cgt.Runtime.name fn in
  match Hashtbl.find_opt env.funcs name with
  | Some f -> f
  | None ->
      let abi = function
        | Cgt.Runtime.Void -> Llvm.void_type env.ctx
        | Cgt.Runtime.I32 -> Llvm.i32_type env.ctx
        | Cgt.Runtime.I64 -> env.i64
        | Cgt.Runtime.F32 -> Llvm.float_type env.ctx
        | Cgt.Runtime.F64 -> Llvm.double_type env.ctx
        | Cgt.Runtime.Ptr -> env.ptr
      in
      let ret, params = Cgt.Runtime.signature fn in
      let fty = Llvm.function_type (abi ret) (Array.of_list (List.map abi params)) in
      let f = Llvm.declare_function name fty env.m in
      (* The known facts of the runtime's body (Runtime_facts). *)
      Runtime_facts.apply f fn;
      Hashtbl.replace env.funcs name (f, fty);
      (f, fty)

let walks env = Option.get env.walks

(* Type-based alias information (LLVM's `!tbaa`), from which LLVM concludes
   that a write of an element's field leaves the list's header as it was. A
   handle, the header of a list or a string, is never a member or an element
   of a scalar's place, nor one inside it, since a path through a place's
   members stops at a handle (Cgt.Nodes.Expr.Offset), so a handle's fields and
   a place of a scalar type are disjoint storage. An access made here as one
   of the two is marked so by its tag: a handle's fields read and written
   where an element is located, pushed or removed, and a handle loaded or
   stored whole, as the first; a scalar loaded or stored through an address,
   and the elements a removal moves when no handle is among their bytes
   ([remove]), as the second. A scalar's tag is one for every scalar type,
   since storage the program reads as one type it may have written as another
   the same size, as a snapshot does. Everything else, a frame's or a walk's
   access, a copy of an aggregate and the runtime's own, carries no tag, which
   LLVM takes as one that may touch both. *)
let tags ctx =
  let root = Llvm.mdnode ctx [| Llvm.mdstring ctx "zane" |] in
  let tag name =
    let zero = Llvm.const_int (Llvm.i64_type ctx) 0 in
    let node = Llvm.mdnode ctx [| Llvm.mdstring ctx name; root; zero |] in
    Llvm.mdnode ctx [| node; node; zero |]
  in
  (tag "zane handle", tag "zane scalar")

(* The most passes of a constant-count loop unrolled whole. *)
let unrolled_whole = 8

(* A scalar's tag by its size, a child of the scalar tag: one byte (Bool,
   U8), four and eight apart, since a place is only read back as a type of
   the size it was written as. A one-byte store then leaves the wider
   scalars read around it in place. *)
let sized_tag ctx name =
  let zero = Llvm.const_int (Llvm.i64_type ctx) 0 in
  let root = Llvm.mdnode ctx [| Llvm.mdstring ctx "zane" |] in
  let scalar = Llvm.mdnode ctx [| Llvm.mdstring ctx "zane scalar"; root; zero |] in
  let node = Llvm.mdnode ctx [| Llvm.mdstring ctx name; scalar; zero |] in
  Llvm.mdnode ctx [| node; node; zero |]

let access env (t : Ty.t) instr =
  let tag =
    match t with
    | Ty.Handle | Ty.Handle16 -> Some env.handle_tag
    | Ty.I1 | Ty.I8 -> Some (sized_tag env.ctx "zane byte")
    | Ty.I32 | Ty.F32 -> Some (sized_tag env.ctx "zane word4")
    | Ty.I64 | Ty.F64 | Ty.Ptr -> Some (sized_tag env.ctx "zane word8")
    | Ty.Ref | Ty.Box32 -> Some env.value_tag
    | Ty.Void | Ty.Struct _ | Ty.Sum _ | Ty.Array _ | Ty.Packed _ -> None
  in
  Option.iter (Llvm.set_metadata instr (Llvm.mdkind_id env.ctx "tbaa")) tag;
  instr

(* A handle's field: what [element], [push] and [remove] read and write. *)
let handle_field env instr =
  Llvm.set_metadata instr (Llvm.mdkind_id env.ctx "tbaa") env.handle_tag;
  instr

(* A list's count or room read from its header, which is never negative. *)
let count_field env instr =
  let range =
    Llvm.mdnode env.ctx [| Llvm.const_int env.i64 0; Llvm.const_of_int64 env.i64 Int64.min_int false |]
  in
  Llvm.set_metadata instr (Llvm.mdkind_id env.ctx "range") range;
  handle_field env instr

(* LLVM's intrinsic `llvm.BASE` for operands of type [t], called on
   [args], which gives a value of [t]. *)
let llvm_intrinsic env b (t : Ty.t) base args =
  let lt = lltype env t in
  let suffix =
    match t with
    | Ty.I32 -> "i32"
    | Ty.I64 -> "i64"
    | Ty.F32 -> "f32"
    | Ty.F64 -> "f64"
    (* Default: LLVM's math intrinsics exist only for these four types; any other type here is a
       compiler bug, reported as one. *)
    | _ -> Diagnostic.bug ("codegen: a math function on " ^ Ty.to_string t)
  in
  let name = "llvm." ^ base ^ "." ^ suffix in
  let params = Array.of_list (List.map Llvm.type_of args) in
  let fty = Llvm.function_type lt params in
  let f = match Llvm.lookup_function name env.m with Some f -> f | None -> Llvm.declare_function name fty env.m in
  Llvm.build_call fty f (Array.of_list args) "" b

(* A call to the C math library's function [name], `f`-suffixed for an
   `F32`, marked `nobuiltin` so that LLVM neither computes it nor rewrites
   it: its result is the library's where the program runs (math.md §2.6). *)
let library_call env b (t : Ty.t) name args =
  let lt = lltype env t in
  let name = if t = Ty.F32 then name ^ "f" else name in
  let params = Array.of_list (List.map Llvm.type_of args) in
  let fty = Llvm.function_type lt params in
  let f = match Llvm.lookup_function name env.m with Some f -> f | None -> Llvm.declare_function name fty env.m in
  let call = Llvm.build_call fty f (Array.of_list args) "" b in
  Llvm.add_call_site_attr call (Llvm.create_enum_attr env.ctx "nobuiltin" 0L) Llvm.AttrIndex.Function;
  call

(* A layout's table of walks, or none when it lists nothing. *)
let layout env (l : Layout.t) = Walks.table (walks env) l
let listed env (l : Layout.t) = Walks.listed (walks env) l

(* A string literal is constant bytes the module owns, with no terminator,
   and owns no block. *)
let text env s =
  let bytes = Llvm.const_string env.ctx s in
  let g = Llvm.define_global "zane.text" bytes env.m in
  Llvm.set_linkage Llvm.Linkage.Private g;
  Llvm.set_global_constant true g;
  Llvm.set_unnamed_addr true g;
  let n = Llvm.const_int env.i64 in
  Llvm.const_struct env.ctx [| g; n (String.length s); n 0 |]
