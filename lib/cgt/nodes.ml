(* The code-generation tree (docs/design/lowering.md): the one input codegen reads.

   The tree describes the machine's operations. A call names one function,
   every type has a layout, and no node needs a declaration or an overload to
   be understood. The tree grows with each step of docs/design/lowering.md §8;
   the nodes here are those that lowering handles so far. *)

(* A CGT type is a machine layout (low-L5). [Handle] is `@primitives$String`
   (types.md §2.7), `@primitives$List[T]`, `@primitives$ListRef[T]` and `@primitives$ByteSet`, laid out as a list of bytes: a handle (memory.md §3.6), a
   pointer to the first byte or element, the length in bytes or elements,
   with no terminator, and the room in bytes of the block they are in, which
   is 0 when the handle owns no block: a literal's bytes belong to the module.
   [Void] is `Unit`, which has no storage. [Array] is
   `@primitives$Array[T, n]`: [n] elements inline, each at the element's
   stride, its size rounded up to its alignment (low-L5).
   [Struct] is a struct's members in the order [order] places them, [Sum] a variant's or
   enum's cases: a tag and room for the widest payload. [Ptr] is the address
   of a place, which is how a `mut` subject and a borrow are passed (low-L6),
   and what a reference holds: the address of the settled owner it names
   (memory.md §4.1). [I32] is `@primitives$I32`, [I64] `I64`, [F32] `F32`
   and [F64] `F64`. A boxed member is a [Ptr]
   to its payload's block (adt.md §4). [Packed] is a [Struct] or a [Sum]
   with no padding and alignment 1, a sum's tag one byte and its payload
   right after it: the experimental packed node of a pooled variant
   (docs/experiments/goose-comparison). Its members keep their own
   layouts.

   The questions a pass asks about a layout are answered here, under
   "Predicates over a layout", and nowhere else: whether a value names
   memory ([holds_address]), may name a slot ([holds_pointer]) or holds a
   list's handle ([holds_handle]), and whether it is scalars only
   ([scalars], [count_scalars]). *)
module Ty = struct
  type t =
    | Void
    | I1
    (* `@primitives$U8`, the byte primitive (spec syntax.md §2.7), an
       unsigned byte, widened by zero-extension. *)
    | I8
    | I32
    | I64
    | F32
    | F64
    | Handle
    (* Experimental (frame references): a list's handle with its items a
       pointer, and its count and its room in 32 bits each. *)
    | Handle16
    | Ptr
    (* Experimental (Ref32.frames): a reference, stored as its signed
       distance from the program's image in 32 bits, which a [Convert]
       turns into a [Ptr] and back. *)
    | Ref
    (* Experimental (Ref32.image_boxes): a boxed member's block, stored as its
       signed distance from the program's image in 8-byte units, in 32 bits,
       0 for none; a [Convert] turns it into a [Ptr] and back. *)
    | Box32
    | Struct of t list
    | Sum of t list
    | Array of t * int
    | Packed of t

  (* A value's spare byte ([spare]) and a sum's byte niche ([byte_niche]). *)
  type spare = { path : int list option; at : int; first : int; free : int }
  type byte_niche = { case : int; path : int list option; at : int; first : int; count : int; free : int }

  (* No type takes [limit] bytes or more: no such value can be placed, since
     the runtime's chunk map covers 48-bit addresses
     (docs/design/platforms.md, "Address range supported by the runtime").
     A size is built up by [add] and [times], which check each step against
     the limit before taking it, so none can overflow on the way, and raise
     [Too_large] when a step would pass the limit. *)
  let limit = 1 lsl 48

  exception Too_large

  let add a b = if a > limit - b then raise Too_large else a + b
  let times stride n = if n < 0 || (stride > 0 && n > limit / stride) then raise Too_large else stride * n
  let round_up size align = add size (align - 1) / align * align

  let below_limit size = if size >= limit then raise Too_large else size

  (* The limit below which a byte niche's spare byte offset must lie, since
     a layout's tag holds that offset in 24 bits (Layout.byte_niche_tag). *)
  let max_niche_at = 1 lsl 24

  (* Each sum's byte niche, found once, keyed by whether niches are on and
     by the sum's cases. *)
  let byte_niches : (bool * t list, byte_niche option) Hashtbl.t = Hashtbl.create 64

  (* Size and alignment in bytes on a 64-bit target. A bare [Struct] is laid
     out as C lays it out, and a bare [Sum] is its tag and then its payload
     room at offset 8, the form a runtime record such as an outcome keeps;
     lowering gives a value's type through [tight], which keeps a [Struct]
     only when it has no padding and a [Sum] only as a niche or byte niche,
     and packs the rest (docs/design/lowering.md low-L5). [Too_large] when the
     type takes [limit] bytes or more. *)
  let rec size_align = function
    | Void -> (0, 1)
    | I1 | I8 -> (1, 1)
    | I32 | F32 -> (4, 4)
    | I64 | F64 | Ptr -> (8, 8)
    | Handle -> (24, 8)
    | Handle16 -> (16, 8)
    | Ref | Box32 -> (4, 4)
    | Struct ts ->
        let size, align =
          List.fold_left
            (fun (size, align) t ->
              let s, a = size_align t in
              (below_limit (add (round_up size a) s), max align a))
            (0, 1) ts
        in
        (below_limit (round_up size align), align)
    | Sum ts when Option.is_some (byte_niche ts) -> (
        match byte_niche ts with Some { case; _ } -> size_align (List.nth ts case) | None -> (0, 1))
    | Sum ts when niche ts -> (4, 4)
    | Sum ts -> ( match words ts with 0 -> (4, 4) | n -> (below_limit (add 8 (times 8 n)), 8))
    | Array (t, n) ->
        let size, align = size_align t in
        (below_limit (times (round_up size align) n), align)
    | Packed (Struct ts) -> (List.fold_left (fun size t -> below_limit (add size (fst (size_align t)))) 0 ts, 1)
    | Packed (Sum ts) -> (below_limit (add 1 (room ts)), 1)
    (* Default: a packed form of any other type is laid out as that type is. *)
    | Packed t -> size_align t

  (* A packed sum's payload room in bytes: the size of its widest case. *)
  and room ts = List.fold_left (fun n t -> max n (fst (size_align t))) 0 ts

  (* A sum's payload room, in 8-byte words: enough for its widest case, and
     aligned for every case, since no layout here needs an alignment above
     8. *)
  and words ts = List.fold_left (fun n t -> max n ((fst (size_align t) + 7) / 8)) 0 ts

  (* Experimental (Ref32.niche): a sum of either no value or a box or
     reference is laid out as that one word, with 0 for no value. *)
  and niche ts = Ref32.niche () && (ts = [ Void; Ref ] || ts = [ Void; Box32 ])

  (* A sum of one case with a payload and other cases with none, whose
     payload has a byte with an unused value (a [spare] byte) for each of
     the other cases, is laid out as the payload's bytes alone. Each other
     case is one of those unused values at that byte: the first unused value
     for the first such case, the second for the second, through the last. *)
  and byte_niche ts =
    let key = (Ref32.niche (), ts) in
    match Hashtbl.find_opt byte_niches key with
    | Some n -> n
    | None ->
        let n = find_byte_niche ts in
        Hashtbl.replace byte_niches key n;
        n

  (* Found once for each sum (byte_niches): a sum nested in a member would
     otherwise be asked again for each layer above it, doubling the work at
     each layer. A spare byte beyond the offset [Layout.byte_niche_tag] can
     hold is not used. *)
  and find_byte_niche ts =
    if List.length ts < 2 then None
    else
      match List.filter (fun (_, t) -> t <> Void) (List.mapi (fun i t -> (i, t)) ts) with
      | [ (case, t) ] -> (
          let count = List.length ts - 1 in
          match spare t with
          | Some s when s.free >= count && s.at < max_niche_at ->
              Some { case; path = s.path; at = s.at; first = s.first; count; free = s.free }
          | _ -> None)
      | _ -> None

  (* A byte of a value of [t] that some values never occupy: at [at], where
     [free] values from [first] up are unused. A [Bool] holds 0 or 1, a
     packed sum's tag holds one value for each case, and a sum with a byte
     niche leaves free the values its own cases do not take. [path] leads
     through members and elements to the [Bool] that owns the byte, which a
     niche sum's own layout holds as a byte (Emit.lltype); [path] is empty
     for a tag. *)
  and spare t : spare option =
    let inside base i (s : spare) : spare = { s with at = base + s.at; path = Option.map (fun p -> i :: p) s.path } in
    match t with
    | I1 -> Some { path = Some []; at = 0; first = 2; free = 254 }
    | Struct ts | Packed (Struct ts) ->
        (* Default: only a packed type lays its members out packed; any other struct is aligned. *)
        let packed = match t with Packed _ -> true | _ -> false in
        let rec go i at = function
          | [] -> None
          | m :: rest -> (
              let s, a = size_align m in
              let at = if packed then at else round_up at a in
              match spare m with Some sp -> Some (inside at i sp) | None -> go (i + 1) (at + s) rest)
        in
        go 0 0 ts
    | Array (e, n) when n > 0 -> Option.map (inside 0 0) (spare e)
    | Packed (Sum ts) when List.length ts < 256 ->
        Some { path = None; at = 0; first = List.length ts; free = 256 - List.length ts }
    | Sum ts -> (
        match byte_niche ts with
        | Some n when n.first + n.count < 256 -> Some { path = None; at = n.at; first = n.first + n.count; free = n.free - n.count }
        | _ -> None)
    (* Default: only a boolean, a struct and a sum have spare values; any other type has none. *)
    | _ -> None

  (* Where a struct's members go, given their types in declaration order:
     the [i]th declared member is the [(order ts).(i)]th member of the
     struct's layout. Members are placed in decreasing order of alignment,
     those of one alignment in declaration order. Every layout's size is a
     multiple of its alignment, so no padding falls between members: only
     the tail is rounded up (docs/design/lowering.md low-L5). The order depends
     only on the member types, so every object that lays out a type lays it
     out the same way, and the order is the identity when the members are
     already sorted. *)
  let order ts =
    (* A member past the limit makes its struct a type that no value can
       have, which is refused where the type is named (Type_layout.ty), so
       the order the member gets until then does not matter; 8 is the
       largest alignment any layout here needs. *)
    let alignment t = match size_align t with _, a -> a | exception Too_large -> 8 in
    let indexed = List.mapi (fun i t -> (i, alignment t)) ts in
    let sorted = List.stable_sort (fun (_, a) (_, b) -> compare b a) indexed in
    let positions = Array.make (List.length ts) 0 in
    List.iteri (fun at (i, _) -> positions.(i) <- at) sorted;
    positions

  (* The layout lowering gives a struct or sum of already-laid-out members
     (docs/design/lowering.md low-L5). A struct that C's layout would pad is
     packed: no padding, its tail included, and alignment 1; a struct with
     no padding keeps its natural layout and alignment. A sum with a niche or
     a byte niche is laid out as that niche; any other sum of at most 256
     cases is packed, its tag one byte and its payload room right after it,
     and a sum of more cases keeps the 4-byte tag of a bare [Sum]. A type too
     large to measure is left for the size check to reject. *)
  let tight t =
    match t with
    | Struct _ when (try fst (size_align (Packed t)) < fst (size_align t) with Too_large -> false) -> Packed t
    | Sum ts when List.length ts <= 256 && not (niche ts) && (try Option.is_none (byte_niche ts) with Too_large -> false) ->
        Packed t
    (* Default: only a struct that C would pad and a small sum without a niche are packed; any
       other type keeps its form. *)
    | t -> t

  (* [xs], given one for each of the members [ts] in declaration order,
     reordered into the layout's order. *)
  let placed ts xs =
    let positions = order ts in
    let out = Array.make (List.length xs) None in
    List.iteri (fun i x -> out.(positions.(i)) <- Some x) xs;
    List.map Option.get (Array.to_list out)

  (* Whether [order ts] moves any member. *)
  let reordered ts =
    let positions = order ts in
    let moved = ref false in
    Array.iteri (fun i at -> if i <> at then moved := true) positions;
    !moved

  (* Where each member of a struct of [ts] starts. *)
  let offsets ts =
    let _, offsets =
      List.fold_left
        (fun (at, acc) t ->
          let s, a = size_align t in
          let start = (at + a - 1) / a * a in
          (start + s, start :: acc))
        (0, []) ts
    in
    List.rev offsets

  (* Where each member of a packed struct of [ts] starts. *)
  let packed_offsets ts =
    List.rev (snd (List.fold_left (fun (at, acc) t -> (at + fst (size_align t), at :: acc)) (0, []) ts))

  (* Where each member of the struct [t], packed or not, starts. *)
  let member_offsets = function
    | Struct ts -> offsets ts
    | Packed (Struct ts) -> packed_offsets ts
    (* Default: only a struct, packed or not, has member offsets; any other type has none. *)
    | _ -> []

  (* A struct's members, packed or not. *)
  (* Default: only a struct, packed or not, has members; any other type has none. *)
  let members = function Struct ts | Packed (Struct ts) -> ts | _ -> []

  (* A bare [Sum]'s payload starts after its tag (see [size_align]); a
     value's sum keeps its payload at [payload_at]. *)
  let payload_offset = 8

  (* A list's handle: [Handle16] with frame references, else [Handle]. *)
  let list_handle () = if Ref32.frames () then Handle16 else Handle

  (* Where the sum [t]'s payload starts, packed or not. *)
  let payload_at = function
    | Packed _ -> 1
    | Sum ts when niche ts || Option.is_some (byte_niche ts) -> 0
    (* Default: only a sum with a niche keeps its payload at offset 0; any other sum has it after
       the tag. *)
    | _ -> payload_offset

  (* ------------------------------------------------------------------ *)
  (* Predicates over a layout                                             *)
  (* ------------------------------------------------------------------ *)

  (* The layouts a value of the type holds among its bytes: a struct's
     members, a sum's cases, an array's element, a packed node's layout. *)
  let children = function
    | Struct ts | Sum ts -> ts
    | Array (t, _) | Packed t -> [ t ]
    | Void | I1 | I8 | I32 | I64 | F32 | F64 | Handle | Handle16 | Ptr | Ref | Box32 -> []

  (* Whether [p] holds for the type or for a layout among its bytes. *)
  let rec exists p t = p t || List.exists (exists p) (children t)

  (* What one layout is, apart from the layouts it holds. *)
  type leaf =
    | Scalar  (* a number, a flag or nothing *)
    | List_handle  (* a list's handle: its items' block, count and room *)
    | Pointer  (* the address of a place, as a [Ptr] or a 32-bit [Ref] *)
    | Box  (* a boxed member's block, as a 32-bit offset *)
    | Aggregate  (* a struct, a sum, an array or a packed node *)

  let leaf = function
    | Void | I1 | I8 | I32 | I64 | F32 | F64 -> Scalar
    | Handle | Handle16 -> List_handle
    | Ptr | Ref -> Pointer
    | Box32 -> Box
    | Struct _ | Sum _ | Array _ | Packed _ -> Aggregate

  let has leaves t = exists (fun t -> List.mem (leaf t) leaves) t

  (* Whether a value of the type names memory outside its own bytes: a
     list's handle, a place's address, or a box. A value that holds none is
     only numbers, so a function given only such values computes rather than
     walks, a constant can describe it whole, and a callee given it can take
     no owner from it. [holds_address t] is false exactly when every leaf
     of [t], inside any struct, sum, array or packed node, is a scalar,
     which is wider than [scalars]: a sum of numbers holds no address but
     is not [scalars]. *)
  let holds_address = has [ List_handle; Pointer; Box ]

  (* Whether a value of the type may hold the address of a place itself: a
     local's or a member's slot. Only a [Ptr] or a [Ref] does. A list's
     handle names its items' block and a box names its payload's block,
     which the runtime allocates, so neither ever names a slot; what such
     a block holds is a question for [holds_address]. *)
  let holds_pointer = has [ Pointer ]

  (* Whether a value of the type has a handle among its bytes: the value is a
     handle, or has a handle as a member, a case's payload or an element. A
     boxed member's payload and a reference's owner are in storage of their
     own, which a [Ptr] names. *)
  let holds_handle = has [ List_handle ]

  (* Whether a value of the type is scalars only, directly or as a struct's
     members at any depth, so that it is taken apart into one word for each
     scalar. A sum, an array and anything that names memory are not. *)
  let rec scalars = function
    | Void | I1 | I8 | I32 | I64 | F32 | F64 -> true
    | Struct ts | Packed (Struct ts) -> List.for_all scalars ts
    | Packed (Void | I1 | I8 | I32 | I64 | F32 | F64 | Handle | Handle16 | Ptr | Ref | Box32 | Sum _ | Array _ | Packed _)
    | Sum _ | Array _ | Handle | Handle16 | Ptr | Ref | Box32 ->
        false

  (* The number of scalars a type that is [scalars] holds, one word each:
     none for [Void]. *)
  let rec count_scalars = function
    | Void -> 0
    | I1 | I8 | I32 | I64 | F32 | F64 -> 1
    | Struct ts | Packed (Struct ts) -> List.fold_left (fun n t -> n + count_scalars t) 0 ts
    | Packed (Void | I1 | I8 | I32 | I64 | F32 | F64 | Handle | Handle16 | Ptr | Ref | Box32 | Sum _ | Array _ | Packed _)
    | Sum _ | Array _ | Handle | Handle16 | Ptr | Ref | Box32 ->
        invalid_arg "Ty.count_scalars: a type that is not scalars"

  let rec to_string = function
    | Void -> "void"
    | I1 -> "i1"
    | I8 -> "i8"
    | I32 -> "i32"
    | I64 -> "i64"
    | F32 -> "f32"
    | F64 -> "f64"
    | Handle -> "handle"
    | Handle16 -> "handle16"
    | Ptr -> "ptr"
    | Ref -> "ref"
    | Box32 -> "box32"
    | Struct ts -> "{" ^ String.concat ", " (List.map to_string ts) ^ "}"
    | Sum ts -> "<" ^ String.concat " | " (List.map to_string ts) ^ ">"
    | Array (t, n) -> Printf.sprintf "[%d x %s]" n (to_string t)
    | Packed t -> "packed " ^ to_string t
end

(* Where a type's owned blocks are (memory.md §3.6): every handle and boxed
   member, outermost first, each of which may own a dynamic block. A list's block holds elements laid out as
   [elements] says, [stride] bytes apart, and a box's holds one payload of
   [size] bytes laid out as [payload] says. A position inside a variant
   payload is there only while each of [tags] -- a tag's offset and the case
   it must hold -- is live. A layout is named by the type it describes, and
   the program lists each one once, so a layout may name itself. *)
module Layout = struct
  type kind =
    | Text
    | List of { stride : int; elements : string }
    (* An array's [count] elements inline, [stride] bytes apart from the
       position's offset: one position for all the elements, however many
       there are. *)
    | Array of { count : int; stride : int; elements : string }
    | Box of { size : int; payload : string }
    (* A foreign handle that owns its C object (docs/design/ffi.md ffi-F12):
       its pointer and its stamp, ended by the free thunk [free] and, in a
       settled place, overwritten through the set thunk [set]. *)
    | Foreign of { free : string; set : string option }

  type position = { kind : kind; offset : int; size : int; tags : (int * int) list }
  type t = string

  (* Experimental (Ty.niche): the tag a position under a niche sum's case
     [i] names, which a walk tests as a nonzero word, and the case a tag
     names either way. *)
  let niche_tag i = -i - 1

  (* The tag a position under a packed sum's case [i] names, which a walk
     tests as the byte at the sum's start; a bare sum's case [i] is [i]
     itself, tested as a 4-byte word. *)
  let packed_base = 1 lsl 48

  let packed_tag i = packed_base + i
  let packed_case t = if t >= packed_base then Some (t - packed_base) else None

  (* The tag a position under a byte-niche sum's case [case] names, which
     a walk tests as the byte at [at] past the sum holding none of the
     [count] values from [first] up. [at] is below Ty.max_niche_at. *)
  let byte_niche_base = 1 lsl 50

  let byte_niche_tag ~case ~at ~first ~count =
    -byte_niche_base - ((case lsl 40) lor (at lsl 16) lor (first lsl 8) lor count)

  let byte_niche t =
    if t > -byte_niche_base then None
    else
      let v = -t - byte_niche_base in
      Some (v lsr 40, (v lsr 16) land 0xffffff, (v lsr 8) land 0xff, v land 0xff)

  let tag_case t =
    match (byte_niche t, packed_case t) with
    | Some (case, _, _, _), _ -> case
    | None, Some case -> case
    | None, None -> if t < 0 then -t - 1 else t
  (* Whether a value of layout [l], whose positions [find] gives, holds a
     foreign handle: anywhere, or, with [settled], only where a settled
     overwrite replaces the handle through its setter, which is in no
     variant's payload and in no list (spec ffi.md §4.3). *)
  let holds_handle ?(settled = false) find l =
    let seen = Hashtbl.create 8 in
    let rec go l =
      (not (Hashtbl.mem seen l))
      &&
      (Hashtbl.replace seen l ();
       List.exists
         (fun p ->
           ((not settled) || p.tags = [])
           &&
           match p.kind with
           | Foreign _ -> true
           | Box { payload = l; _ } | Array { elements = l; _ } -> go l
           | List { elements = l; _ } -> (not settled) && go l
           | Text -> false)
         (Option.value ~default:[] (find l)))
    in
    go l
end

module Expr = struct
  (* A spawned call's subject that owns blocks goes into a region of its
     own before the call starts (runtime/spawn.c, docs/design/lowering.md
     §9). The frame's member [field] holds the subject's address, through
     which the call reads the subject; when the subject is copied into the
     frame, the copy is member [copy], and [field] is first set to point at
     the copy. *)
  type island = { field : int; copy : int option; size : int; value_layout : Layout.t }

  type t = { node : node; ty : Ty.t }

  and node =
    | Int of int64
    | Float of float
    | Bool of bool
    (* A view over constant bytes: a string literal the program embeds. *)
    | Text of string
    | Unit
    | Local of int
    (* The address of a local's slot, and the value at an address. *)
    | Address of int
    | Deref of t
    (* A call to a function of the program, by its symbol (low-L6). *)
    | Call of { fn : string; args : t list }
    (* A call through a function value: [fn] is the function's address, run
       before [args] (low-L14). *)
    | Call_value of { fn : t; args : t list }
    (* A call into the C runtime (low-L17), by the runtime's symbol. A string
       is passed to the runtime, and returned from it, through the address
       of a copy. *)
    | Runtime of { fn : Runtime.fn; args : t list }
    (* A call of a foreign verb's C function through the thunk the glue
       gives it (docs/design/ffi.md ffi-F8, ffi-F10): each argument, run in the
       order listed, is laid out as C lays out its type in a slot of its
       own, its padding bytes zeroed, and the thunk is handed the slots'
       addresses and the address of a zeroed slot for the result. A
       [Bool] goes as a byte that is 0 or 1. *)
    | Foreign_call of { thunk : string; args : t list }
    (* A math function of `@math$` (math.md §2) on operands of the node's
       type, run in the order listed. *)
    | Math of { fn : Math.fn; args : t list }
    (* An `@operators$` operation on two operands of one type: an integer or
       a float adds, multiplies, divides and compares; an [I1] adds as `or`,
       multiplies as `and` and compares. [Machine.binary] names the
       operation it computes. *)
    | Binary of { op : binop; left : t; right : t }
    (* An integer or a float negated, an [I1] inverted. *)
    | Flip of t
    (* A scalar converted to the node's type, the operation picked by the
       two types ([Machine.convert], types.md §2.9): an integer widened, by
       its sign or, a byte, by zeros, or wrapped to its low bits, a float
       widened or rounded, an integer rounded to the nearest float, and a
       float truncated toward zero to an integer, which saturates when the
       result does not fit and gives zero for a NaN. *)
    | Convert of t
    (* A verb expanded where it is called (low-L11): its body runs here, and a
       `return` in it stores [result] and leaves [label]. The expression's
       value is [result] once the body is left. *)
    | Expand of { label : int; body : stat list; result : int option }
    (* A struct built from its members, each given with its index and run in
       the order listed, which is the order they were written. *)
    | Record of (int * t) list
    | Member of { value : t; index : int }
    (* A sum with case [index] live, and the payload of case [index], read
       when that case is live. *)
    | Case of { index : int; payload : t }
    | Payload of { value : t; index : int }
    (* The address of a member inside the place an address names, down
       [path] through the struct type [within]. *)
    | Offset of { base : t; within : Ty.t; path : int list }
    (* A move out of the place an address names: the place's value, after
       which the place is spent (lifetimes.md §1.6). *)
    | Take of { address : t; layout : Layout.t }
    (* A value copied whole: every block it owns is copied too, so the copy
       owns blocks of its own (memory.md §2.3). *)
    | Copy of { value : t; layout : Layout.t }
    (* A boxed member's payload placed in a block of its own, and the address
       of the block (memory.md §3.6). *)
    | Box of { value : t; layout : Layout.t }
    (* A layout's table, for the runtime to read. *)
    | Layout of Layout.t
    (* The address of a function of the program, by its symbol. *)
    | Function of string
    (* The address of a variable of the program, by its symbol. *)
    | Global of string
    (* The value at an address reached through an owner, read as a coherent
       snapshot: retried while a spawned call writes back there
       (concurrency.md §4.4). *)
    | Snapshot of t
    (* A value on its way out of the arenas an exit drains: the function's,
       when [exit] is [None], or those opened inside the expansion [exit]
       names. Every block the value owns in those arenas first moves into
       the arena the exit returns to (memory.md §3.1, §3.5). *)
    | Escape of { value : t; layout : Layout.t; exit : int option }
    (* A new list (memory.md §3.6): an empty list in the local [list], then
       [body], whose pushes add its elements, in order. The node's value is
       the list. A list literal and a list folded at compile time are
       made this way. *)
    | Make_list of { list : int; body : stat list }
    (* A push onto a list (types.md §2.11), of type [Void]: [value] runs,
       the list at the address [list] makes room for one more element of
       [stride] bytes, which may move its elements' bytes, and the value
       moves into the new last element: placed as [layout] describes (a
       [Place]), or stored when there is none, as a folded list's plain
       values are. *)
    | Push of { list : t; value : t; stride : int; layout : Layout.t option }
    (* A fresh value borrowed where it is read (low-L6): [value] runs and is
       held in the local [id], in the arena [scope] as a [Hold] holds it,
       so that arena's drain ends the value and returns its blocks. The
       node's value is the local's, read in place. A value parameter or an
       operand given a fresh owner is lowered this way (Lower.borrow), and
       so is a value a fold makes again where such a borrow was. *)
    | Held of { id : int; scope : int; value : t; layout : Layout.t }

  and binop = Add | Mul | Div | Eq | Less

  (* Where an assignment stores: a local's slot, or the place the address in
     it names, then a member path through the struct of type [ty]. *)
  and place = { local : int; deref : bool; ty : Ty.t; path : int list }

  (* A local is a slot the function owns (low-L3): [Let] fills a new one,
     [Assign] a place in an existing one, and [Expr.Local] reads it. [If] and
     [Repeat] are `@controlflow$branch` and `@controlflow$repeat`, whose
     pass number is a counter local of its own; `@controlflow$run` binds
     its value and runs its block in place. [While] is
     `@controlflow$work` and `@controlflow$register`, [Switch]
     jumps on a sum's tag (low-L13), and [Leave] ends the [Expand] its label
     names. [Scope] is a block's arena (low-L8), entered before its body and
     drained on every way out of it, and [Hold] fills a new local whose slot
     is in that arena. *)
  and stat =
    | Let of { id : int; value : t }
    | Hold of { id : int; scope : int; value : t; layout : Layout.t }
    | Scope of { id : int; body : stat list }
    | Assign of { place : place; value : t }
    | Eval of t
    | Return of t
    | If of { cond : t; body : stat list }
    (* `@controlflow$repeat`: [count] is read once, and [body] runs that
       many times, none when it is below one. With a [pass], the local
       [pass] holds the pass's number, 1 on the first pass, as the block's
       binder reads it (control-flow.md §2.5); nothing in [body] assigns
       it. *)
    | Repeat of { count : t; pass : int option; body : stat list }
    (* A worker (control-flow.md §3.7): [cond] is read, and [body] runs
       each time [cond] is true: [cond] calls the step, and [body] runs
       between one step and the next. No counter limits the loop, so it
       ends only when [cond] is false, or when a [Leave] or a [Return] in
       [body] leaves it. *)
    | While of { cond : t; body : stat list }
    | Switch of { value : t; cases : (int * stat list) list }
    | Leave of int
    (* A store through an address, and a value replaced there in place
       (memory.md §2.2): written at the occupant's address, with each boxed
       member's block kept, the other blocks the old value owned returned,
       and the new value's blocks arriving in the place's region. *)
    | Store of { address : t; value : t }
    (* With [setters], the place is settled or lent (memory.md §2.2) and
       the value holds a foreign handle that is no variant's payload nor a
       list's element: each such handle is replaced through its setter,
       keeping its object's address (spec ffi.md §4.3). Without [setters],
       the handle ends as everything else the old value owns does. *)
    | Overwrite of { address : t; value : t; layout : Layout.t; setters : bool }
    (* A value moved into a fresh place at an address: the value is stored,
       and the blocks it owns that the place's region outlives move into that
       region, which is an escape (memory.md §3.5). *)
    | Place of { address : t; value : t; layout : Layout.t }
    (* A slot of type [ty] in a scope's arena, zeroed so that it holds
       nothing until a [Place] fills it, which the drain then ends. *)
    | Reserve of { id : int; scope : int; ty : Ty.t; layout : Layout.t }
    (* A spawned call (concurrency.md §3). [args] run here, in the order they
       were written, and are stored in a frame of type [frame] in a scope's
       arena, whose first member is room for the result; then the function
       [thunk] runs on a thread of the pool, reads the arguments, and makes
       the call. The result is copied back to the slot [dest], of that first
       member's type and laid out as [layout] describes, when the call is
       joined: at a read, or when the scope drains, which first waits for the
       call (§4.1). [task] holds the frame's address. *)
    | Spawn of {
        task : int;
        scope : int;
        thunk : string;
        frame : Ty.t;
        args : t list;
        dest : int option;
        layout : Layout.t;
        island : island option;
      }
    (* Waiting for the call [task] names, whose result is then copied
       back. *)
    | Join of int

  (* The runtime function a node calls itself, its parts aside: a call into
     the runtime, a push, which makes room by [List_push], and a new list,
     which [List_new] makes. A pass that reads a node's runtime facts
     ([Runtime.facts]) reads them for this function. *)
  let runtime_call (e : t) =
    match e.node with
    | Runtime { fn; _ } -> Some fn
    | Push _ -> Some Runtime.List_push
    | Make_list _ -> Some Runtime.List_new
    (* Default: only a runtime call, a push and a new list call the runtime; any other node does
       not, and a new node that calls it belongs here. *)
    | _ -> None

  (* A node's constructor, for a message about the node. *)
  let kind = function
    | Int _ -> "Int"
    | Float _ -> "Float"
    | Bool _ -> "Bool"
    | Text _ -> "Text"
    | Unit -> "Unit"
    | Local _ -> "Local"
    | Address _ -> "Address"
    | Deref _ -> "Deref"
    | Call _ -> "Call"
    | Call_value _ -> "Call_value"
    | Runtime _ -> "Runtime"
    | Foreign_call _ -> "Foreign_call"
    | Math _ -> "Math"
    | Binary _ -> "Binary"
    | Flip _ -> "Flip"
    | Convert _ -> "Convert"
    | Expand _ -> "Expand"
    | Record _ -> "Record"
    | Member _ -> "Member"
    | Case _ -> "Case"
    | Payload _ -> "Payload"
    | Offset _ -> "Offset"
    | Take _ -> "Take"
    | Copy _ -> "Copy"
    | Box _ -> "Box"
    | Layout _ -> "Layout"
    | Function _ -> "Function"
    | Global _ -> "Global"
    | Snapshot _ -> "Snapshot"
    | Escape _ -> "Escape"
    | Make_list _ -> "Make_list"
    | Push _ -> "Push"
    | Held _ -> "Held"

  let binop_to_string = function
    | Add -> "+"
    | Mul -> "*"
    | Div -> "/"
    | Eq -> "=="
    | Less -> "<"
end

module Stat = struct
  type t = Expr.stat =
    | Let of { id : int; value : Expr.t }
    | Hold of { id : int; scope : int; value : Expr.t; layout : Layout.t }
    | Scope of { id : int; body : t list }
    | Assign of { place : Expr.place; value : Expr.t }
    | Eval of Expr.t
    | Return of Expr.t
    | If of { cond : Expr.t; body : t list }
    | Repeat of { count : Expr.t; pass : int option; body : t list }
    | While of { cond : Expr.t; body : t list }
    | Switch of { value : Expr.t; cases : (int * t list) list }
    | Leave of int
    | Store of { address : Expr.t; value : Expr.t }
    | Overwrite of { address : Expr.t; value : Expr.t; layout : Layout.t; setters : bool }
    | Place of { address : Expr.t; value : Expr.t; layout : Layout.t }
    | Reserve of { id : int; scope : int; ty : Ty.t; layout : Layout.t }
    | Spawn of {
        task : int;
        scope : int;
        thunk : string;
        frame : Ty.t;
        args : Expr.t list;
        dest : int option;
        layout : Layout.t;
        island : Expr.island option;
      }
    | Join of int

  (* A store into a whole local. *)
  let assign id (value : Expr.t) =
    Assign { place = { local = id; deref = false; ty = value.Expr.ty; path = [] }; value }

  (* A loop's pass counter as statements of its own: the counter set to 1
     before the loop and stepped by one after [body]. A pass that copies a
     loop's body, or splits its passes between two loops, works on this
     form, whose counter each copy steps itself. *)
  let explicit (s : t) : t list =
    match s with
    | Repeat { count; pass = Some id; body } ->
        let i64 node = { Expr.node; ty = Ty.I64 } in
        let next = i64 (Expr.Binary { op = Expr.Add; left = i64 (Expr.Local id); right = i64 (Expr.Int 1L) }) in
        [ Let { id; value = i64 (Expr.Int 1L) }; Repeat { count; pass = None; body = body @ [ assign id next ] } ]
    (* Default: only a loop with a pass counter is written out; any other statement is already
       explicit. *)
    | s -> [ s ]

  (* The expansion a push, a borrowed value and a new list stand for: the
     statements lowering wrote before each was a node of its own. [fresh] gives ids nothing
     else in the function uses. Codegen emits each node as its expansion. *)
  let push_expansion ~fresh ~list ~(value : Expr.t) ~stride ~layout : Expr.t =
    let v = fresh () and at = fresh () and label = fresh () in
    let ptr node = { Expr.node; ty = Ty.Ptr } in
    let room =
      ptr (Expr.Runtime { fn = Runtime.List_push; args = [ list; { Expr.node = Expr.Int (Int64.of_int stride); ty = Ty.I64 } ] })
    in
    let address = ptr (Expr.Local at) and held = { Expr.node = Expr.Local v; ty = value.Expr.ty } in
    let body =
      [
        Let { id = v; value };
        Let { id = at; value = room };
        (match layout with
        | Some layout -> Place { address; value = held; layout }
        | None -> Store { address; value = held });
      ]
    in
    { Expr.node = Expr.Expand { label; body; result = None }; ty = Ty.Void }

  let held_expansion ~fresh ~id ~scope ~(value : Expr.t) ~layout : Expr.t =
    let label = fresh () and result = fresh () in
    let ty = value.Expr.ty in
    {
      Expr.node =
        Expr.Expand
          { label; body = [ Hold { id; scope; value; layout }; assign result { Expr.node = Expr.Local id; ty } ]; result = Some result };
      ty;
    }

  let list_expansion ~fresh ~list ~body (ty : Ty.t) : Expr.t =
    let label = fresh () and result = fresh () in
    let made = Let { id = list; value = { Expr.node = Expr.Runtime { fn = Runtime.List_new; args = [] }; ty } } in
    {
      Expr.node = Expr.Expand { label; body = (made :: body) @ [ assign result { Expr.node = Expr.Local list; ty } ]; result = Some result };
      ty;
    }
end

(* Which objects link against a function (docs/design/separate-compilation.md):
   only its own object, every object, or every object that also makes it, with
   the linker keeping one copy, as a generic instance is (sep-C4). An imported
   function is a stamped dependency's, defined in that dependency's objects,
   so this object declares it and has no body for it (sep-C1). *)
module Linkage = struct
  (* [Available] retains a dependency's body for optimization, but emits no
     definition in this object. Residual calls use the dependency's object. *)
  type t = Local | Exported | Shared | Imported | Available
end

(* A variable of the program, zeroed until it is stored to: a package
   constant's value, and how far its making has got (low-L16). *)
(* A variable of the program's. A [per_thread] variable has a copy on each
   thread, which starts out zero on that thread. *)
module Global = struct
  type t = { symbol : string; linkage : Linkage.t; ty : Ty.t; per_thread : bool }
end

(* [values] is each local that holds a value type. No reference names such a
   local (memory.md §2.4), so its slot is reached only through the addresses
   the function itself takes of it. [places] is each [Ptr] parameter that is
   the address of a slot that outlives the call, with the type that slot
   holds: a `mut` subject or an owned value passed by address, which is a
   slot of the caller's, and an `&T`, which is a settled owner's slot
   (memory.md §4.2). The whole slot can be read anywhere in the function. *)
module Func = struct
  type t = {
    symbol : string;
    linkage : Linkage.t;
    params : (int * Ty.t) list;
    places : (int * Ty.t) list;
    ret : Ty.t;
    body : Stat.t list;
    values : int list;
  }
end

(* A thunk for the glue to define (docs/design/ffi.md ffi-F8), a foreign
   verb's or a handle type's free or set thunk: its symbol, the package
   whose C code it calls, the C function, how each argument and the
   result are passed, as [Foreign_call] lays them out, and whether a call of
   it reads or writes capability-backed state, as a method on a foreign
   capability, on an outside handle or on a context that holds either, and
   an outside handle's free or set thunk do: stage 5 never
   folds such a call (ffi-F17). [writes] is whether it writes that state, as a
   `mut` one of those methods and an outside handle's thunks do: a call
   marked `comptime` may make a call that only reads it
   (docs/design/comptime.md). *)
(* How a value whose lists C reads as views moves between the layout Zane
   gives it and the one C gives it (spec ffi.md §3.3, §3.4;
   docs/design/ffi.md ffi-F10): Zane places a struct's fields by alignment
   and a list as its handle, C places the fields in declaration order and a
   list as a `zane_span`. The glue converts a value by its plan, in memory
   of its own, element by element. *)
module Plan = struct
  type piece =
    (* [size] bytes at [zane] in the Zane layout and at [c] in C's: a
       scalar or an array of scalars. *)
    | Bytes of { zane : int; c : int; size : int }
    (* A list: a handle at [zane], its count and room 32 bits wide when
       [narrow], and a `zane_span` at [c]. *)
    | Span of { zane : int; c : int; narrow : bool; element : element }

  and element =
    (* Elements C lays out as Zane does, [stride] bytes apart, with no
       padding: the view points into the list's own block. *)
    | In_place of { stride : int }
    (* Elements of the [n]th of the plan's [structs], each converted. *)
    | Struct of int

  (* One struct's conversion: its size in each layout, the stride of its
     elements in a list, and its pieces. *)
  type layout = { zane_size : int; c_size : int; pieces : piece list }

  (* [top] converts the value itself, [structs] the elements of its lists,
     a [Struct n] naming the [n]th. *)
  type t = { top : layout; structs : layout list }
end

module Foreign = struct
  type crossing =
    (* A scalar of the Zane type, which C converts to its own. *)
    | Scalar of Ty.t
    | Bool
    | Unit
    (* A string's or a list's handle, whose first two words are the
       `zane_bytes` or `zane_span` C reads. *)
    | View
    (* A string's handle, which C takes as a `const char *` to a copy of
       its bytes followed by a NUL, which the thunk makes. *)
    | Terminated
    (* The address of a place, passed as it is: a context's, a foreign
       capability's, or an array's whose elements may lie at any byte. *)
    | Address
    (* The address of an array of [size] bytes whose elements C reads at
       multiples of [align]. The array may lie at any byte (a packed
       struct's member, [Ty.tight]), and the thunk then gives C the address
       of an aligned copy, which it frees once the call returns. *)
    | Elements of { size : int; align : int }
    (* A C-compatible value type, in C's layout. *)
    | Value
    (* A foreign handle's pointer, the first word of its value. *)
    | Handle
    (* A function value: C takes its lambda's C entry, whose offset the
       word before the lambda's code holds (Callback). *)
    | Function
    (* A list of C-compatible structs that C lays out otherwise than Zane,
       or a C-compatible value type that holds a list (spec ffi.md §3.3):
       the slot holds the Zane value, a list as its `zane_span`, and the
       thunk converts it by the plan into memory of its own, which it frees
       once the call returns. *)
    | Converted of Plan.t

  (* A state outside the program that the call reaches, as its thunk names
     it (docs/design/ffi.md ffi-F23): that of the handle whose pointer the
     [n]th slot holds, or a foreign capability's own, by an identity that is
     the same in every object. *)
  type state = Of_handle of int | Of_capability of int64

  type t = {
    thunk : string;
    package : string;
    c_function : string;
    params : crossing list;
    result : crossing;
    capability : bool;
    writes : bool;
    (* The states the call reaches, all written or all read. A call passes
       a slot after those of [params] for each handle a context holds. *)
    states : state list;
    (* Whether the thunk is a generic verb's instance, which every build
       that uses the instance makes. *)
    instance : bool;
  }
end

(* A function value whose type C can call (docs/design/ffi.md ffi-F11; spec
   ffi.md §3.6), and the C types its parameters and result are passed as,
   read from its Zane type when it is lowered: a scalar, a `Bool` as
   [Truth], `Unit` as [Nothing], and a C-compatible value type as a [Record]
   of its fields, with an array field's length. The Zane type, not the CGT
   type, determines these, since a value type of one field has its field's
   CGT type and C passes the two differently. Such a lambda's value is its
   Zane function's address, as for any lambda, and the function carries the
   offset of its C entry in the word before its code. The entry, which the
   glue defines, calls the lambda's adapter, a function of the program that
   takes the addresses of slots holding its arguments and of a slot for its
   result. [symbol] is the lambda's symbol, [here] whether this object
   defines the lambda, and so its adapter and entry, and [entry] the
   symbol of the entry. A lambda that other objects define too, as each
   object that makes a generic instance holding the lambda does, has an
   entry in each object, named after that object's package, and their
   adapters merge into one. An [export] record is an exported lambda's C
   function (packages.md §8.2) when its shapes differ from those of the
   lambda's value, as a C-held subject's do from a context's: it has an
   adapter of its own, and C reaches it only by its export's name, while the
   lambda's value keeps the entry of the record that is no export. *)
module Callback = struct
  type shape =
    | Scalar of Ty.t
    | Truth
    | Nothing
    | Record of (shape * int option) list
    (* A string or a list C passes as a `zane_bytes` or a `zane_span`,
       which the adapter copies with the layout into a value of the
       program's own before the lambda runs. *)
    | View of { layout : Layout.t; text : bool; stride : int }
    (* An array C passes as a pointer to its elements, through which the
       adapter reads [n] elements of the shape. *)
    | Elements of shape * int
    (* A data handle's C object C passes as a pointer: a borrow, or, when
       [owned], a roaming owner the lambda's parameter takes. *)
    | Object of { owned : bool }
    (* A C-held object (packages.md §8.5), which C holds as a pointer to
       its bytes, of the layout [ty], in a top-level scope of its own, and
       whose walks are [layout]'s: one an exported lambda makes, borrows, or
       ends ([held]). When [shared], a call may write the object while
       others read it (concurrency.md §4.7): a reader counts itself in the
       object's epoch, and a writer works on a copy it writes back. When
       [serialized], the object owns a foreign handle, whose C object a
       copy would share, so a reader and a writer exclude each other
       through the object's lock instead, as reads and writes of an outside
       handle's state are serialized (§4.5), and the writer writes in
       place. *)
    | Held of { role : held; ty : Ty.t; layout : Layout.t; shared : bool; serialized : bool }
    (* A value whose lists C reads as views, which an exported lambda whose
       subject is `this T mut` returns, of the Zane layout [ty] and the
       walks [layout]: the adapter keeps it in the subject's scope, and C
       gets a list as its `zane_span` view (packages.md §8.2), which stays
       valid until the next call that borrows the subject mutably or ends
       it. A value that [convert] names is converted by the plan into C's
       type, in memory the subject's scope frees at that point. *)
    | Lent of { layout : Layout.t; ty : Ty.t; convert : (shape * Plan.t) option }
    (* A `zane_span` field of a [Record] that [Converted] gives C's type
       of. *)
    | Span
    (* A list of C-compatible structs that C lays out otherwise than Zane,
       or a C-compatible value type that holds a list (spec ffi.md §3.6), of
       the C type [c] and the Zane layout [ty] with the walks [layout]: C
       passes it in its own layout, the C entry converts it by [plan] into
       Zane's, in memory it frees once the adapter returns, and the adapter
       copies it, as it copies a [View]. *)
    | Converted of { c : shape; plan : Plan.t; ty : Ty.t; layout : Layout.t }
    (* The context of the foreign method the function value is passed to
       (spec ffi.md §3.8): the subject, a reference type, which C hands back
       as the `void *` it was given, the address of the subject's place.
       The adapter passes that address on as the lambda's subject, as a
       borrowed or `mut` subject of a reference type is passed
       (docs/design/lowering.md low-L6). *)
    | Context

  (* How an exported lambda uses a C-held object: a `^T` result makes one,
     a `T` parameter or a `this T` subject borrows one, a `this T mut`
     subject borrows one mutably, and a `^T` parameter ends one. *)
  and held = Made | Borrowed | Written | Ended

  type t = { symbol : string; takes : shape list; gives : shape; here : bool; entry : string; export : bool }

  let entry symbol = symbol ^ ".c"
  let shared_entry package symbol = Printf.sprintf "%s$entry %s" package symbol
  let adapter symbol = symbol ^ ".adapter"

  (* The adapter of [c]: an export record's is named apart from the
     lambda's value's. *)
  let adapter_of c = if c.export then c.symbol ^ ".export.adapter" else adapter c.symbol

  let rec spell = function
    | Scalar t -> Ty.to_string t
    | Truth -> "i1"
    | Nothing -> "void"
    | Record fs ->
        let field (f, n) = match n with Some n -> Printf.sprintf "[%d x %s]" n (spell f) | None -> spell f in
        "{" ^ String.concat ", " (List.map field fs) ^ "}"
    | View _ -> "view"
    | Elements (s, n) -> Printf.sprintf "*[%d x %s]" n (spell s)
    | Object { owned } -> if owned then "^object" else "object"
    | Held { role; _ } -> (
        match role with Made -> "^held result" | Borrowed -> "held" | Written -> "held mut" | Ended -> "^held")
    | Lent _ -> "lent view"
    | Span -> "span"
    | Converted { c; _ } -> "converted " ^ spell c
    | Context -> "context"

  (* A value of a C-compatible type is passed to C, and back, in C's layout:
     its fields in declaration order (docs/design/ffi.md ffi-F10). In Zane the
     fields are where Ty.order places them, a struct of one field is that
     field, and a struct of no fields is no value (docs/design/lowering.md
     low-L5). A struct is passed as a copy, so its fields are moved between the
     two orders as it is copied, and no struct lies in memory that both
     languages read. [zane] and [c] are the two layouts of a shape. *)
  let rec layout ~c = function
    | Scalar t -> t
    | Truth -> Ty.I1
    | Nothing -> Ty.Void
    | Record fs -> (
        match List.map (field ~c) fs with
        | [] -> Ty.Void
        | [ t ] -> t
        | ts -> if c then Ty.Struct ts else Ty.tight (Ty.Struct (Ty.placed ts ts)))
    (* A view, an array's pointer and a C object hold no struct that either
       language reorders, so the Zane and C layouts match. *)
    | View _ | Object _ | Held _ | Context -> Ty.Ptr
    | Span -> if c then Ty.Struct [ Ty.Ptr; Ty.I64 ] else Ty.list_handle ()
    | Converted { c = shape; ty; _ } -> if c then layout ~c shape else ty
    (* A lent value, a list's handle of which C reads the first two words. *)
    | Lent { ty; _ } -> ty
    | Elements (s, n) -> Ty.Array (layout ~c s, n)

  (* Zane lays out an array of no elements as holding nothing
     (Type_layout.shape), so with alignment 1, whereas C keeps its element's
     alignment. *)
  and field ~c (s, n) =
    match n with
    | Some 0 when not c -> Ty.Array (Ty.Void, 0)
    | Some n -> Ty.Array (layout ~c s, n)
    | None -> layout ~c s

  let zane = layout ~c:false
  let c = layout ~c:true

  (* Whether the two layouts of a shape differ: some struct in it, however
     deep, has its fields out of declaration order or holds an array of no
     elements. *)
  let moved shape = zane shape <> c shape

  (* The value [v] rebuilt member by member: from its Zane layout into its
     C one when [to_c], else back. [v] is read once for each member, so [v]
     must be a local or a load. *)
  let rec rebuild ~to_c shape (v : Expr.t) : Expr.t =
    match shape with
    | _ when not (moved shape) -> v
    | Record [ (s, None) ] -> rebuild ~to_c s v
    | Record [ (_, Some _) ] -> { Expr.node = Expr.Record []; ty = layout ~c:to_c shape }
    | Record fs ->
        let zs = List.map (field ~c:false) fs and cs = List.map (field ~c:true) fs in
        let positions = Ty.order zs and zs' = Array.of_list zs and cs' = Array.of_list cs in
        let member j (s, n) =
          let from, into, ty = if to_c then (positions.(j), j, zs'.(j)) else (j, positions.(j), cs'.(j)) in
          let read = { Expr.node = Expr.Member { value = v; index = from }; ty } in
          (* An array of no elements holds nothing, and its two layouts
             are of different types, so the other side's array is made
             empty. *)
          let into_ty = if to_c then cs'.(j) else zs'.(j) in
          match n with
          | None -> (into, rebuild ~to_c s read)
          | Some 0 -> (into, { Expr.node = Expr.Record []; ty = into_ty })
          | Some _ -> (into, read)
        in
        { Expr.node = Expr.Record (List.mapi member fs); ty = (if to_c then Ty.Struct cs else Ty.tight (Ty.Struct (Ty.placed zs zs))) }
    | _ -> v

  let to_c = rebuild ~to_c:true
  let of_c = rebuild ~to_c:false
end

(* One program is one module (low-L15). [entry] is the symbol of the function
   the runtime's C `main` calls (low-L16): always one that makes the package
   constants, if any, and then calls the root package's `main`. A library has
   no entry. [layouts] is each layout the program names, [globals] each of
   its variables, and [foreign] each thunk of the glue it calls.
   [exclusive] is whether the program runs on one thread: it is not a
   library, and no package of the build spawns. [comptime] is each function
   a call marked `comptime` was lifted into (Lower_comptime), with the
   call's span: each call of one is a call through its address with no
   arguments, which Optimize.Comptime replaces by the value it gives before
   codegen, which never sees one. [exports] is each exported lambda the
   build gives a C symbol (packages.md §8.3), as the symbol of its lifted
   function and the C name: a dynamic library has no entry, and a host
   calls these instead. *)
(* Experimental (docs/experiments/goose-comparison): what the optimizer
   determines about a program's functions and lists (Cgt.List_pure). Lowering
   gives a program [none], Optimize.Loop_pushes fills them in, and codegen
   reads them from the program it emits, so an unoptimized build has none. *)
module List_facts = struct
  module Symbols = Set.Make (String)

  type t = {
    (* The functions that cannot change any list's count, by symbol
       (Cgt.List_pure). *)
    functions : Symbols.t;
    (* The functions that cannot change any list's handle outside their own
       frame. *)
    handles : Symbols.t;
    (* The functions whose whole body is one push onto the list their first
       argument names. *)
    pushers : Symbols.t;
    (* Whether C cannot call into Zane. *)
    c_stays : bool;
  }

  let none = { functions = Symbols.empty; handles = Symbols.empty; pushers = Symbols.empty; c_stays = false }
end

(* A package constant (low-L16): [maker], the function that makes its value the
   first time a program reads it and gives the address of [value], the
   variable that holds the value; [state] is the variable that marks how far
   the making has got. *)
module Constant = struct
  type t = { maker : string; state : string; value : string }
end

(* Experimental (docs/experiments/gpu-kernels): the function that lowering
   names in the call it writes for `@primitives$String.kernel(make)` and
   `mapKernel` ([Lower_data.kernel] writes the arguments). No program defines
   it: [Kernel.Program] replaces every such call by the kernel's text before
   any later stage reads the program. *)
let kernel_call = "@gpu.kernel"

(* Experimental (docs/experiments/gpu-kernels): the first bytes of a struct
   of type [t] that holds lists, as `@primitives$toBytes` writes it. They are
   each member that holds no list, as it is stored, and for each list the
   offset of its first element from the start of the bytes and its count. A
   struct inside [t] that holds a list gives its members in its place. *)
let crossing_header t =
  let rec members (t : Ty.t) =
    match t with
    | Ty.Handle | Ty.Handle16 -> [ Ty.I64; Ty.I64 ]
    | (Ty.Struct ts | Ty.Packed (Ty.Struct ts)) when Ty.holds_address t -> List.concat_map members ts
    (* Default: a type of any other layout holds no list, so its bytes are the header's. *)
    | _ -> [ t ]
  in
  Ty.Packed (Ty.Struct (members t))

module Program = struct
  type t = {
    funcs : Func.t list;
    comptime : (string * Source.Span.t) list;
    entry : string option;
    layouts : (Layout.t * Layout.position list) list;
    globals : Global.t list;
    foreign : Foreign.t list;
    callbacks : Callback.t list;
    exclusive : bool;
    exports : (string * string) list;
    (* Whether the module is a plugin package's dynamic library, which has
       no entry and starts a runtime of its own (packages.md §8.1). *)
    plugin : bool;
    list_facts : List_facts.t;
    (* The package constants lowering made makers for, which compile-time
       evaluation makes as the program would (docs/design/optimization.md
       opt-O9). *)
    constants : Constant.t list;
  }
end
