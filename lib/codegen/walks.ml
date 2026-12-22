(* Each type's walks over the blocks its values own (docs/design/lowering.md
   §9): a copy, an end, a move, an overwrite and a settled overwrite,
   emitted for each type whose layout lists a position once the program
   needs them, and the type's table of them, which the runtime is handed
   wherever it is to walk a value of the type. Emitted code also vacates a
   value of the type itself. A walk is built with its type's positions,
   their offsets and the tags each is under, so it reads each handle and
   box in place and calls the walks of what they hold directly. Past
   [deepest] calls it hands a nested
   walk to the runtime's work instead, which runs it from the top, so a
   value nested any number of boxes deep is walked without the machine
   stack growing with it. *)

open Cgt.Nodes

type env = {
  ctx : Llvm.llcontext;
  m : Llvm.llmodule;
  ptr : Llvm.lltype;
  i64 : Llvm.lltype;
  runtime : Cgt.Runtime.fn -> Llvm.llvalue * Llvm.lltype;
}

type walks = {
  copy : Llvm.llvalue;
  end_ : Llvm.llvalue;
  move : Llvm.llvalue;
  overwrite : Llvm.llvalue;
  set : Llvm.llvalue;
  table : Llvm.llvalue;
}

(* How many walks deep a walk calls the next itself. *)
let deepest = 256

(* A region's heap (runtime/zane_abi.h): a stack of returned blocks for
   each size class of 1 to [classes] words, then its frontier, the
   frontier's end, and its count of blocks out. *)
let classes = Abi.classes
let frontier = Abi.heap_bump
let frontier_end = Abi.heap_end
let live = Abi.heap_live

(* A string's or a list's handle: its bytes or elements, its length or
   count, and its room; and the alignment of the block of a list's
   elements. *)
let length = Abi.handle_length
let room = Abi.handle_room
let list_align = Abi.list_align

(* A walk takes the place, what it works with, a number, the work it hands
   walks on to, and its depth (runtime/zane.h). *)
let walk_type env =
  Llvm.function_type (Llvm.void_type env.ctx) [| env.ptr; env.ptr; env.i64; env.ptr; env.i64 |]

(* One walk being built: its builder and its parameters. *)
type fn = {
  env : env;
  f : Llvm.llvalue;
  b : Llvm.llbuilder;
  at : Llvm.llvalue;
  with_ : Llvm.llvalue;
  extra : Llvm.llvalue;
  work : Llvm.llvalue;
  depth : Llvm.llvalue;
}

let int env n = Llvm.const_int env.i64 n

(* The global prefix of the target a module's data layout describes: `_`
   for Mach-O and 32-bit Windows, none for the rest. *)
let global_prefix data_layout =
  let parts = String.split_on_char '-' data_layout in
  if List.mem "m:o" parts || List.mem "m:x" parts then "_" else ""

(* The IR name of a glue entry whose label is [symbol] after the target's
   global prefix (docs/design/ffi.md ffi-F8): clang names a function with an
   `__asm__` label `\001` and the label when the target has a prefix, and
   by the label alone when it has none. *)
let foreign_name m symbol =
  match global_prefix (Llvm.data_layout m) with "" -> symbol | prefix -> "\001" ^ prefix ^ symbol

(* The glue's thunk [symbol], declared with a thunk's pointer ABI: the
   address of a table of its arguments' slots, and of its result's. *)
let thunk_type ctx = Llvm.function_type (Llvm.void_type ctx) [| Llvm.pointer_type ctx; Llvm.pointer_type ctx |]

let thunk ctx m symbol =
  let name = foreign_name m symbol in
  match Llvm.lookup_function name m with Some f -> f | None -> Llvm.declare_function name (thunk_type ctx) m

(* A handle's free thunk: a worker pool's is the runtime's own
   (Cgt.Runtime.workers_free), named as the runtime defines it, since an
   optimized build links the runtime into the program and resolves it there;
   any other is the glue's ([thunk]). *)
let free_thunk ctx m symbol =
  if symbol = Cgt.Runtime.workers_free then
    match Llvm.lookup_function symbol m with Some f -> f | None -> Llvm.declare_function symbol (thunk_type ctx) m
  else thunk ctx m symbol

let offset c base n =
  if n = 0 then base
  else Llvm.build_in_bounds_gep (Llvm.i8_type c.env.ctx) base [| int c.env n |] "" c.b

let load c t p = Llvm.build_load t p "" c.b
let store c v p = ignore (Llvm.build_store v p c.b)

let runtime c fn args =
  let f, t = c.env.runtime fn in
  Llvm.build_call t f args "" c.b

let nonzero c v = Llvm.build_icmp Llvm.Icmp.Ne v (Llvm.const_null (Llvm.type_of v)) "" c.b

let memcpy c dst src size =
  let env = c.env in
  let name = "llvm.memcpy.p0.p0.i64" in
  let t =
    Llvm.function_type (Llvm.void_type env.ctx)
      [| env.ptr; env.ptr; env.i64; Llvm.i1_type env.ctx |]
  in
  let f =
    match Llvm.lookup_function name env.m with
    | Some f -> f
    | None -> Llvm.declare_function name t env.m
  in
  ignore (Llvm.build_call t f [| dst; src; size; Llvm.const_int (Llvm.i1_type env.ctx) 0 |] "" c.b)

let block c = Llvm.append_block c.env.ctx "" c.f

(* [body] runs when [cond] holds. *)
let when_ c cond body =
  let yes = block c and after = block c in
  ignore (Llvm.build_cond_br cond yes after c.b);
  Llvm.position_at_end yes c.b;
  body ();
  ignore (Llvm.build_br after c.b);
  Llvm.position_at_end after c.b

let either c cond yes no =
  let y = block c and n = block c and after = block c in
  ignore (Llvm.build_cond_br cond y n c.b);
  Llvm.position_at_end y c.b;
  yes ();
  ignore (Llvm.build_br after c.b);
  Llvm.position_at_end n c.b;
  no ();
  ignore (Llvm.build_br after c.b);
  Llvm.position_at_end after c.b

(* [body] for each index from 0 below [count]. *)
let each c count body =
  let entry = Llvm.builder_at c.env.ctx (Llvm.instr_begin (Llvm.entry_block c.f)) in
  let i = Llvm.build_alloca c.env.i64 "" entry in
  store c (int c.env 0) i;
  let head = block c and step = block c and after = block c in
  ignore (Llvm.build_br head c.b);
  Llvm.position_at_end head c.b;
  let current = load c c.env.i64 i in
  ignore (Llvm.build_cond_br (Llvm.build_icmp Llvm.Icmp.Slt current count "" c.b) step after c.b);
  Llvm.position_at_end step c.b;
  body current;
  store c (Llvm.build_add current (int c.env 1) "" c.b) i;
  ignore (Llvm.build_br head c.b);
  Llvm.position_at_end after c.b

(* Whether a position is there in the value at [base]: every variant tag
   it lies under is live. *)
let present c base (p : Layout.position) =
  let i32 = Llvm.i32_type c.env.ctx and i8 = Llvm.i8_type c.env.ctx in
  List.fold_left
    (fun cond (o, tag) ->
      let live =
        match (Layout.byte_niche tag, Layout.packed_case tag) with
        | Some (_, at, first, count), _ ->
            let byte = load c i8 (offset c base (o + at)) in
            Llvm.build_icmp Llvm.Icmp.Uge (Llvm.build_sub byte (Llvm.const_int i8 first) "" c.b) (Llvm.const_int i8 count) "" c.b
        | None, Some case -> Llvm.build_icmp Llvm.Icmp.Eq (load c i8 (offset c base o)) (Llvm.const_int i8 case) "" c.b
        | None, None when tag < 0 -> Llvm.build_icmp Llvm.Icmp.Ne (load c i32 (offset c base o)) (Llvm.const_int i32 0) "" c.b
        | None, None -> Llvm.build_icmp Llvm.Icmp.Eq (load c i32 (offset c base o)) (Llvm.const_int i32 tag) "" c.b
      in
      match cond with None -> Some live | Some cond -> Some (Llvm.build_and cond live "" c.b))
    None p.tags

let where_present c base p body =
  match present c base p with None -> body () | Some cond -> when_ c cond body

(* A nested value's walk: called here, one deeper, or past [deepest]
   handed on to the work. *)
let visit c walk at with_ extra =
  either c
    (Llvm.build_icmp Llvm.Icmp.Slt c.depth (int c.env deepest) "" c.b)
    (fun () ->
      let next = Llvm.build_add c.depth (int c.env 1) "" c.b in
      ignore (Llvm.build_call (walk_type c.env) walk [| at; with_; extra; c.work; next |] "" c.b))
    (fun () -> ignore (runtime c Cgt.Runtime.Defer [| c.work; walk; at; with_; extra |]))

(* A box's payload of [size] bytes, aligned to a word, in the region a copy
   works with, whose lock the copy holds: the top of its size class's
   stack, or the next bytes at its frontier, or what the runtime finds when
   neither has one, which past 1 MiB is whole chunks of its own and never a
   list's span (runtime/arena.c, `zane_box_held`). *)
let take ?(bump_only = false) c region size =
  let env = c.env in
  let words = max 1 ((size + 7) / 8) in
  if words > classes then runtime c Cgt.Runtime.Box_held [| region; int env size; int env 8 |]
  else if bump_only then begin
    let at = List_handle.aligned env.ctx 8 (load c env.ptr (offset c region frontier)) in
    let ends = load c env.ptr (offset c region frontier_end) in
    let next = offset c at (8 * words) in
    let fits = block c and slow = block c and done_ = block c in
    ignore
      (Llvm.build_cond_br
         (Llvm.build_icmp Llvm.Icmp.Ule (Llvm.build_ptrtoint next env.i64 "" c.b) (Llvm.build_ptrtoint ends env.i64 "" c.b) "" c.b)
         fits slow c.b);
    Llvm.position_at_end fits c.b;
    store c next (offset c region frontier);
    ignore (Llvm.build_br done_ c.b);
    Llvm.position_at_end slow c.b;
    let found = runtime c Cgt.Runtime.Box_held [| region; int env size; int env 8 |] in
    let slow_end = Llvm.insertion_block c.b in
    ignore (Llvm.build_br done_ c.b);
    Llvm.position_at_end done_ c.b;
    Llvm.build_phi [ (at, fits); (found, slow_end) ] "" c.b
  end
  else begin
    let counted () =
      let count = offset c region live in
      store c (Llvm.build_add (load c env.i64 count) (int env 1) "" c.b) count
    in
    let stack = offset c region (8 * (words - 1)) in
    let top = List_handle.aligned env.ctx 8 (load c env.ptr stack) in
    let pop = block c
    and bump = block c
    and fits = block c
    and slow = block c
    and done_ = block c in
    ignore (Llvm.build_cond_br (nonzero c top) pop bump c.b);
    Llvm.position_at_end pop c.b;
    store c (List_handle.aligned env.ctx 8 (load c env.ptr top)) stack;
    counted ();
    ignore (Llvm.build_br done_ c.b);
    Llvm.position_at_end bump c.b;
    let at = List_handle.aligned env.ctx 8 (load c env.ptr (offset c region frontier)) in
    let ends = load c env.ptr (offset c region frontier_end) in
    let left =
      Llvm.build_sub
        (Llvm.build_ptrtoint ends env.i64 "" c.b)
        (Llvm.build_ptrtoint at env.i64 "" c.b)
        "" c.b
    in
    ignore
      (Llvm.build_cond_br
         (Llvm.build_icmp Llvm.Icmp.Sge left (int env (8 * words)) "" c.b)
         fits slow c.b);
    Llvm.position_at_end fits c.b;
    store c (offset c at (8 * words)) (offset c region frontier);
    counted ();
    ignore (Llvm.build_br done_ c.b);
    Llvm.position_at_end slow c.b;
    let found = runtime c Cgt.Runtime.Box_held [| region; int env size; int env 8 |] in
    let slow_end = Llvm.insertion_block c.b in
    ignore (Llvm.build_br done_ c.b);
    Llvm.position_at_end done_ c.b;
    Llvm.build_phi [ (top, pop); (at, fits); (found, slow_end) ] "" c.b
  end

(* How code reads [g], a variable of the runtime of which each thread has its
   own. A program and its runtime are linked into one executable, so it is
   read at a fixed offset from the thread's pointer rather than through a
   call. On ELF a plugin's dynamic library (Cgt.Ref32.library) looks the
   offset up through the C library instead, as C compiled for a shared
   library does: a fixed one comes out of a small reserve that all libraries
   a process loads share (docs/design/ffi.md ffi-F21). The library defines the variable
   itself and offers it to nobody, so [g] is hidden, and LLVM looks up the
   library's block once for several reads. For Mach-O and
   COFF, LLVM makes the same code of every model. *)
let runtime_thread_variable g =
  if !Cgt.Ref32.library then begin
    Llvm.set_thread_local_mode Llvm.ThreadLocalMode.GeneralDynamic g;
    Llvm.set_visibility Llvm.Visibility.Hidden g
  end
  else Llvm.set_thread_local_mode Llvm.ThreadLocalMode.InitialExec g

(* The runtime's `zane_open`, the innermost scope's record while no other
   thread can reach this thread's context, else null (runtime/arena.c). *)
let zane_open m ptr =
  match Llvm.lookup_global "zane_open" m with
  | Some g -> g
  | None ->
      let g = Llvm.declare_global ptr "zane_open" m in
      runtime_thread_variable g;
      g

(* A box's block (memory.md §3.6), in the innermost region, the runtime's
   [zane_open], which no other thread reaches (runtime/zane_internal.h,
   [zane_island]). Emitted code takes it itself, as [take] does; for a
   payload no size class holds, the runtime finds it. *)
let box env f b size align =
  let n = int env in
  let slow () =
    let f, t = env.runtime Cgt.Runtime.Box in
    Llvm.build_call t f [| n size; n align |] "" b
  in
  if align > 8 || (size + 7) / 8 > classes then slow ()
  else begin
    let c =
      let none = Llvm.const_null env.ptr in
      { env; f; b; at = none; with_ = none; extra = n 0; work = none; depth = n 0 }
    in
    let region = List_handle.aligned env.ctx 8 (load c env.ptr (zane_open env.m env.ptr)) in
    take ~bump_only:(Cgt.Ref32.bump ()) c region size
  end

(* A list's handle's fields (List_handle), whose count and room take 32 bits
   with frame references. *)
let list_items c h = List_handle.items c.env.ctx c.b h
let list_count c h = List_handle.count c.env.ctx c.b h
(* The bytes of a list's block, whose room may count its elements. *)
let list_room c h stride = List_handle.room_bytes c.env.ctx c.b h (int c.env stride)
let set_list_items c v h = List_handle.set_items c.env.ctx c.b v h

let zero_list c h =
  set_list_items c (Llvm.const_null c.env.ptr) h;
  List_handle.set_count c.env.ctx c.b (int c.env 0) h;
  List_handle.set_room c.env.ctx c.b (int c.env 0) h

(* A boxed member's block (Layout.Box), stored in 32 bits with image boxes. *)
let load_box c h =
  if Cgt.Ref32.image_boxes () then
    List_handle.decode_box ~nullable:true c.env.ctx c.b (load c (Llvm.i32_type c.env.ctx) h)
  else List_handle.aligned c.env.ctx 8 (load c c.env.ptr h)

let store_box c v h =
  store c
    (if Cgt.Ref32.image_boxes () then List_handle.encode_box c.env.ctx c.b v else v)
    h

let zero_handle c h =
  store c (Llvm.const_null c.env.ptr) h;
  store c (int c.env 0) (offset c h length);
  store c (int c.env 0) (offset c h room)

(* ---------------------------------------------------------------------- *)
(* The walks                                                              *)
(* ---------------------------------------------------------------------- *)

(* The program's layouts that list a position, and the walks made of them
   so far: each layout's walks are made the first time a caller needs
   them, a call or another walk, and built once the program's functions
   are, since a walk may need another, or itself. *)
type known = {
  emitting : env;
  positions : (Layout.t, Layout.position list) Hashtbl.t;
  alike : (Layout.t, Layout.t) Hashtbl.t;
  made : (Layout.t, walks) Hashtbl.t;
  vacates : (Layout.t, Llvm.llvalue) Hashtbl.t;
  mutable unbuilt : (Layout.t * walks) list;
}

let define env name t =
  let f = Llvm.define_function name t env.m in
  Llvm.set_linkage Llvm.Linkage.Internal f;
  f

(* Whether a value of layout [l] holds a foreign handle, anywhere or, with
   [settled], where a settled overwrite sets it (Layout.holds_handle). *)
let holds_handle ?settled known l = Layout.holds_handle ?settled (Hashtbl.find_opt known.positions) l

let sets known l = holds_handle ~settled:true known l

(* The layout whose walks [l] shares (see [alike]). *)
let shared known l = Option.value ~default:l (Hashtbl.find_opt known.alike l)

(* A layout's walks and their table, named for the type it describes
   (docs/design/symbols.md), or for the first of the layouts that share
   them. *)
let walks known l =
  let l = shared known l in
  match Hashtbl.find_opt known.made l with
  | Some w -> w
  | None ->
      let env = known.emitting in
      let walk what = define env (l ^ "." ^ what) (walk_type env) in
      let copy = walk "copy"
      and end_ = walk "end"
      and move = walk "move"
      and overwrite = walk "overwrite" in
      (* A layout whose settled overwrite replaces no handle through its
         setter has the one overwrite. *)
      let set = if sets known l then walk "set" else overwrite in
      let table =
        Llvm.define_global l (Llvm.const_struct env.ctx [| copy; end_; move; overwrite; set |]) env.m
      in
      Llvm.set_linkage Llvm.Linkage.Private table;
      Llvm.set_global_constant true table;
      let w = { copy; end_; move; overwrite; set; table } in
      Hashtbl.replace known.made l w;
      known.unbuilt <- (l, w) :: known.unbuilt;
      w

(* The walks of what a list's elements or a box's payload hold, or none
   when they own no blocks. *)
let inner known l = if Hashtbl.mem known.positions l then Some (walks known l) else None

(* The [i]th of the elements [stride] bytes apart from [base]. *)
let element_at c base stride i =
  Llvm.build_in_bounds_gep (Llvm.i8_type c.env.ctx) base [| Llvm.build_mul i (int c.env stride) "" c.b |] "" c.b

(* An array's elements (Layout.Array) are walked by a loop over its count,
   each by its element's walk, called one deeper and never handed on to the
   work: an element is inline in the value, so a job handed on could find
   its bytes replaced by the time it ran. How deep arrays nest is bounded by
   the type, and the boxes and lists inside them still hand on past
   [deepest]. *)
let each_element c base ~count ~stride walk with_ extra =
  let next = Llvm.build_add c.depth (int c.env 1) "" c.b in
  each c (int c.env count) (fun i ->
      ignore
        (Llvm.build_call (walk_type c.env) walk
           [| element_at c base stride i; with_; extra; c.work; next |]
           "" c.b))

(* Copy: each block the value names is still the original's, so it gets a
   copy of its own in the region the copy works with. *)
let copy known c (p : Layout.position) =
  let env = c.env in
  let h = offset c c.at p.offset in
  match p.kind with
  | Layout.Text ->
      let r = load c env.i64 (offset c h room) in
      when_ c (nonzero c r) (fun () ->
          let n = load c env.i64 (offset c h length) in
          let bytes = runtime c Cgt.Runtime.Alloc_held [| c.with_; n; int env 8 |] in
          memcpy c bytes (load c env.ptr h) n;
          store c bytes h;
          store c n (offset c h room))
  | Layout.List { stride; elements } ->
      let r = list_room c h stride in
      when_ c (nonzero c r) (fun () ->
          let count = list_count c h in
          let items = runtime c Cgt.Runtime.Alloc_held [| c.with_; r; int env list_align |] in
          memcpy c items (list_items c h) (Llvm.build_mul count (int env stride) "" c.b);
          set_list_items c items h;
          Option.iter
            (fun w ->
              each c count (fun i ->
                  let e =
                    Llvm.build_in_bounds_gep (Llvm.i8_type env.ctx) items
                      [| Llvm.build_mul i (int env stride) "" c.b |]
                      "" c.b
                  in
                  visit c w.copy e c.with_ (int env 0)))
            (inner known elements))
  | Layout.Box { size; payload } ->
      let old = load_box c h in
      when_ c (nonzero c old) (fun () ->
          let fresh = take c c.with_ size in
          memcpy c fresh old (int env size);
          store_box c fresh h;
          Option.iter (fun w -> visit c w.copy fresh c.with_ (int env 0)) (inner known payload))
  | Layout.Array { count; stride; elements } ->
      each_element c h ~count ~stride (walks known elements).copy c.with_ (int env 0)
  (* A handle is a reference type's, and is never copied. *)
  | Layout.Foreign _ -> ()

(* End: each block the value owns is returned once what lives in it has
   died, and its handle or box names none. A block whose contents are
   handed on is returned by a job handed on before them, so after them. *)
let end_at known c base (p : Layout.position) =
  let env = c.env in
  let h = offset c base p.offset in
  let shallow = Llvm.build_icmp Llvm.Icmp.Slt c.depth (int env deepest) "" c.b in
  let return block size align =
    ignore (runtime c Cgt.Runtime.Free [| block; size; int env align |])
  in
  let defer_return block size align =
    ignore (runtime c Cgt.Runtime.Defer_return [| c.work; block; size; int env align |])
  in
  let next () = Llvm.build_add c.depth (int env 1) "" c.b in
  let call w at =
    ignore
      (Llvm.build_call (walk_type env) w.end_
         [| at; Llvm.const_null env.ptr; int env 0; c.work; next () |]
         "" c.b)
  in
  let defer w at =
    ignore
      (runtime c Cgt.Runtime.Defer [| c.work; w.end_; at; Llvm.const_null env.ptr; int env 0 |])
  in
  (match p.kind with
  | Layout.Text ->
      let r = load c env.i64 (offset c h room) in
      when_ c (nonzero c r) (fun () -> return (load c env.ptr h) r 8);
      zero_handle c h
  | Layout.List { stride; elements } ->
      let r = list_room c h stride in
      let items = list_items c h in
      (match inner known elements with
      | None -> when_ c (nonzero c r) (fun () -> return items r list_align)
      | Some w ->
          let count = list_count c h in
          let element i =
            Llvm.build_in_bounds_gep (Llvm.i8_type env.ctx) items
              [| Llvm.build_mul i (int env stride) "" c.b |]
              "" c.b
          in
          either c shallow
            (fun () ->
              each c count (fun i -> call w (element i));
              when_ c (nonzero c r) (fun () -> return items r list_align))
            (fun () ->
              when_ c (nonzero c r) (fun () -> defer_return items r list_align);
              each c count (fun i -> defer w (element i))));
      zero_list c h
  | Layout.Box { size; payload } ->
      let old = load_box c h in
      when_ c (nonzero c old) (fun () ->
          match inner known payload with
          | None -> return old (int env size) 8
          | Some w ->
              either c shallow
                (fun () ->
                  call w old;
                  return old (int env size) 8)
                (fun () ->
                  defer_return old (int env size) 8;
                  defer w old));
      store_box c (Llvm.const_null env.ptr) h
  | Layout.Array { count; stride; elements } ->
      each_element c h ~count ~stride (walks known elements).end_ (Llvm.const_null env.ptr) (int env 0)
  (* The runtime calls the free thunk, or collects it to call in the
     order of the handles' stamps (runtime/handle.c). *)
  | Layout.Foreign { free; _ } ->
      ignore (runtime c Cgt.Runtime.Handle_end [| h; free_thunk env.ctx env.m free |]));
  ()

(* Move: each block the value owns that must move into the region the move
   works with goes into an equal block there, and the old block is returned
   (runtime/value.c, `zane_leaves`); what lives in it moves in turn. *)
let move known c (p : Layout.position) =
  let env = c.env in
  let h = offset c c.at p.offset in
  let leaves block = nonzero c (runtime c Cgt.Runtime.Leaves [| block; c.with_; c.extra |]) in
  let copied_into alloc old size align copied =
    let fresh = runtime c alloc [| c.with_; size; int env align |] in
    memcpy c fresh old copied;
    ignore (runtime c Cgt.Runtime.Free [| old; size; int env align |]);
    fresh
  in
  (* A list's or string's block past a chunk is handed to the runtime,
     which gives a growable span to the new region whole rather than
     copying it (runtime/arena.c, `zane_relocate`); a smaller one is copied
     here, as a box's payload always is. *)
  let relocate ?(alloc = Cgt.Runtime.Alloc) ?(set = fun v -> store c v h) old size align copied =
    let fresh =
      if alloc <> Cgt.Runtime.Alloc then copied_into alloc old size align copied
      else begin
        let big = Llvm.build_icmp Llvm.Icmp.Ugt size (int env (Abi.chunk - Abi.line)) "" c.b in
        let span = block c and small = block c and after = block c in
        ignore (Llvm.build_cond_br big span small c.b);
        Llvm.position_at_end span c.b;
        let handed = runtime c Cgt.Runtime.Relocate [| c.with_; old; size; int env align; copied |] in
        let from_span = Llvm.insertion_block c.b in
        ignore (Llvm.build_br after c.b);
        Llvm.position_at_end small c.b;
        let moved = copied_into alloc old size align copied in
        let from_small = Llvm.insertion_block c.b in
        ignore (Llvm.build_br after c.b);
        Llvm.position_at_end after c.b;
        Llvm.build_phi [ (handed, from_span); (moved, from_small) ] "" c.b
      end
    in
    set fresh;
    fresh
  in
  (* Each of the [count] elements [stride] bytes apart at [items], moved by
     the walk [w]. *)
  let move_elements ~stride items count w =
    each c count (fun i ->
        let e =
          Llvm.build_in_bounds_gep (Llvm.i8_type env.ctx) items
            [| Llvm.build_mul i (int env stride) "" c.b |]
            "" c.b
        in
        visit c w.move e c.with_ c.extra)
  in
  match p.kind with
  | Layout.Text ->
      let r = load c env.i64 (offset c h room) in
      when_ c (nonzero c r) (fun () ->
          let old = load c env.ptr h in
          when_ c (leaves old) (fun () ->
              ignore (relocate old r 8 (load c env.i64 (offset c h length)))))
  | Layout.List { stride; elements } ->
      let r = list_room c h stride in
      when_ c (nonzero c r) (fun () ->
          let old = list_items c h in
          when_ c (leaves old) (fun () ->
              let count = list_count c h in
              let items =
                relocate ~set:(fun v -> set_list_items c v h) old r list_align
                  (Llvm.build_mul count (int env stride) "" c.b)
              in
              Option.iter (move_elements ~stride items count) (inner known elements)))
  | Layout.Box { size; payload } ->
      let old = load_box c h in
      when_ c (nonzero c old) (fun () ->
          when_ c (leaves old) (fun () ->
              let fresh = relocate ~alloc:Cgt.Runtime.Box_in ~set:(fun v -> store_box c v h) old (int env size) 8 (int env size) in
              Option.iter (fun w -> visit c w.move fresh c.with_ c.extra) (inner known payload)))
  | Layout.Array { count; stride; elements } ->
      each_element c h ~count ~stride (walks known elements).move c.with_ c.extra
  (* A C object never moves (spec ffi.md §4.2): its handle's words move
     with the value. *)
  | Layout.Foreign _ -> ()

(* Overwrite (runtime/value.c, `zane_overwrite`): the place hands on its
   arrival first, so it arrives after everything below it. A box present
   in both the occupant and the replacement keeps its block, and the
   replacement's payload is written into it, recursively; everything else
   the occupant owns ends. Then the replacement's bytes are written.

   A [settled] overwrite is of a settled or lent place (spec ffi.md §4.3):
   a foreign handle there that is no variant's payload is replaced through
   its set thunk instead, and the place keeps its pointer and stamp, which
   the runtime writes over the replacement's before its bytes are written
   (runtime/handle.c). A handle it reaches through a box or an array that
   is no payload is overwritten as settled too. *)
let overwrite known self ~settled c (ps : Layout.position list) =
  let env = c.env in
  let replace (p : Layout.position) w = if settled && p.tags = [] then w.set else w.overwrite in
  let region = runtime c Cgt.Runtime.Region_at [| c.at |] in
  ignore (runtime c Cgt.Runtime.Defer [| c.work; self.move; c.at; region; int env 0 |]);
  let entry = Llvm.builder_at env.ctx (Llvm.instr_begin (Llvm.entry_block c.f)) in
  let kept =
    List.map
      (fun (p : Layout.position) ->
        match p.kind with
        | Layout.Box _ ->
            let k = Llvm.build_alloca env.ptr "" entry in
            store c (Llvm.const_null env.ptr) k;
            Some k
        | _ -> None)
      ps
  in
  List.iter2
    (fun (p : Layout.position) k ->
      where_present c c.at p (fun () ->
          match (p.kind, k) with
          | Layout.Array { count; stride; elements }, _ ->
              (* Present in both, each element overwrites its own, and the
                 result is written back over the replacement so that the
                 copy of its bytes below keeps it; present in the occupant
                 alone, the occupant's elements end. *)
              let w = walks known elements in
              let at = offset c c.at p.offset and with_ = offset c c.with_ p.offset in
              let both () =
                each c (int env count) (fun i ->
                    let next = Llvm.build_add c.depth (int env 1) "" c.b in
                    ignore
                      (Llvm.build_call (walk_type env) (replace p w)
                         [| element_at c at stride i; element_at c with_ stride i; int env stride; c.work; next |]
                         "" c.b));
                memcpy c with_ at (int env (count * stride))
              in
              (match present c c.with_ p with
              | None -> both ()
              | Some there -> either c there both (fun () -> end_at known c c.at p))
          | Layout.Foreign { set = Some set; _ }, _ when settled && p.tags = [] ->
              let at = offset c c.at p.offset and with_ = offset c c.with_ p.offset in
              ignore (runtime c Cgt.Runtime.Handle_set [| at; with_; thunk env.ctx env.m set |])
          | _, None -> end_at known c c.at p
          | _, Some k ->
              let old = load_box c (offset c c.at p.offset) in
              let both =
                match present c c.with_ p with
                | None -> nonzero c (load_box c (offset c c.with_ p.offset))
                | Some there ->
                    (* The replacement's box is read only where it is there. *)
                    let check = block c and after = block c in
                    let from = Llvm.insertion_block c.b in
                    ignore (Llvm.build_cond_br there check after c.b);
                    Llvm.position_at_end check c.b;
                    let named = nonzero c (load_box c (offset c c.with_ p.offset)) in
                    let checked = Llvm.insertion_block c.b in
                    ignore (Llvm.build_br after c.b);
                    Llvm.position_at_end after c.b;
                    Llvm.build_phi
                      [ (Llvm.const_int (Llvm.i1_type env.ctx) 0, from); (named, checked) ]
                      "" c.b
              in
              either c
                (Llvm.build_and (nonzero c old) both "" c.b)
                (fun () -> store c old k)
                (fun () -> end_at known c c.at p)))
    ps kept;
  memcpy c c.at c.with_ c.extra;
  List.iter2
    (fun (p : Layout.position) k ->
      match (p.kind, k) with
      | Layout.Box { size; payload }, Some k ->
          let old = load c env.ptr k in
          when_ c (nonzero c old) (fun () ->
              let h = offset c c.at p.offset in
              let incoming = load_box c h in
              store_box c old h;
              let n = int env size in
              let return () = ignore (runtime c Cgt.Runtime.Free [| incoming; n; int env 8 |]) in
              match inner known payload with
              | None ->
                  memcpy c old incoming n;
                  return ()
              | Some w ->
                  either c
                    (Llvm.build_icmp Llvm.Icmp.Slt c.depth (int env deepest) "" c.b)
                    (fun () ->
                      let next = Llvm.build_add c.depth (int env 1) "" c.b in
                      ignore
                        (Llvm.build_call (walk_type env) (replace p w)
                           [| old; incoming; n; c.work; next |]
                           "" c.b);
                      return ())
                    (fun () ->
                      ignore
                        (runtime c Cgt.Runtime.Defer_return [| c.work; incoming; n; int env 8 |]);
                      ignore
                        (runtime c Cgt.Runtime.Defer [| c.work; replace p w; old; incoming; n |])))
      | _ -> ())
    ps kept

(* Vacate: an owner moved out of its slot, and its blocks left with it
   (lifetimes.md §1.6), so the slot names none. An array's elements are
   vacated by [element]'s function for their layout. *)
let vacate element c (p : Layout.position) =
  let h = offset c c.at p.offset in
  match p.kind with
  | Layout.Text -> zero_handle c h
  | Layout.List _ -> zero_list c h
  | Layout.Box _ -> store_box c (Llvm.const_null c.env.ptr) h
  | Layout.Foreign _ -> store c (Llvm.const_null c.env.ptr) h
  | Layout.Array { count; stride; elements } ->
      let f = element elements in
      each c (int c.env count) (fun i ->
          ignore
            (Llvm.build_call
               (Llvm.function_type (Llvm.void_type c.env.ctx) [| c.env.ptr |])
               f
               [| element_at c h stride i |]
               "" c.b))

(* ---------------------------------------------------------------------- *)
(* Emitting them                                                          *)
(* ---------------------------------------------------------------------- *)

let body env f build =
  let b = Llvm.builder_at_end env.ctx (Llvm.entry_block f) in
  let c =
    {
      env;
      f;
      b;
      at = Llvm.param f 0;
      with_ = Llvm.param f 1;
      extra = Llvm.param f 2;
      work = Llvm.param f 3;
      depth = Llvm.param f 4;
    }
  in
  build c;
  ignore (Llvm.build_ret_void b)

(* Layouts that walk alike share one set of walks: two do when their
   positions are alike and what each position nests is walked alike in
   turn, as two types of different names with the same members are. The
   classes are found as a minimal automaton's states are: every layout
   starts in one class, which is split by the classes so far of what its
   positions nest, until no split is left. Each layout is mapped to the
   first, by name, of its class. *)
let alike positions =
  let names = List.sort compare (Hashtbl.fold (fun l _ ls -> l :: ls) positions []) in
  let split class_of =
    let nested l = Option.value ~default:(-1) (Hashtbl.find_opt class_of l) in
    let shape (p : Layout.position) =
      let kind =
        match p.kind with
        | Layout.Text -> (0, 0, 0, 0, [])
        | Layout.List { stride; elements } -> (1, stride, 0, nested elements, [])
        | Layout.Array { count; stride; elements } -> (2, stride, count, nested elements, [])
        | Layout.Box { size; payload } -> (3, size, 0, nested payload, [])
        | Layout.Foreign { free; set } -> (4, 0, 0, 0, free :: Option.to_list set)
      in
      (kind, p.offset, p.size, p.tags)
    in
    let classes = Hashtbl.create 16 and next = Hashtbl.create 16 in
    List.iter
      (fun l ->
        let key = (Hashtbl.find class_of l, List.map shape (Hashtbl.find positions l)) in
        let c =
          match Hashtbl.find_opt classes key with
          | Some c -> c
          | None ->
              let c = Hashtbl.length classes in
              Hashtbl.replace classes key c;
              c
        in
        Hashtbl.replace next l c)
      names;
    (Hashtbl.length classes, next)
  in
  let rec settle count class_of =
    let count', class_of' = split class_of in
    if count' = count then class_of else settle count' class_of'
  in
  let one = Hashtbl.create 16 in
  List.iter (fun l -> Hashtbl.replace one l 0) names;
  let class_of = settle 1 one in
  let first = Hashtbl.create 16 and shared = Hashtbl.create 16 in
  List.iter
    (fun l ->
      let c = Hashtbl.find class_of l in
      if not (Hashtbl.mem first c) then Hashtbl.replace first c l;
      Hashtbl.replace shared l (Hashtbl.find first c))
    names;
  shared

let create env (named : (Layout.t * Layout.position list) list) =
  let positions = Hashtbl.create 16 in
  List.iter (fun (l, ps) -> if ps <> [] then Hashtbl.replace positions l ps) named;
  {
    emitting = env;
    positions;
    alike = alike positions;
    made = Hashtbl.create 16;
    vacates = Hashtbl.create 8;
    unbuilt = [];
  }

(* Whether a layout lists a position, and so has walks. *)
let listed known l = Hashtbl.mem known.positions l

(* A layout's table of walks, or none when it lists nothing. *)
let table known l =
  if listed known l then (walks known l).table else Llvm.const_null known.emitting.ptr

(* The function that vacates a value of the layout, if it lists anything. *)
let rec vacater known l =
  let l = shared known l in
  match (Hashtbl.find_opt known.vacates l, Hashtbl.find_opt known.positions l) with
  | Some f, _ -> Some f
  | None, None -> None
  | None, Some ps ->
      let env = known.emitting in
      let f =
        define env (l ^ ".vacate") (Llvm.function_type (Llvm.void_type env.ctx) [| env.ptr |])
      in
      let b = Llvm.builder_at_end env.ctx (Llvm.entry_block f) in
      let c =
        {
          env;
          f;
          b;
          at = Llvm.param f 0;
          with_ = Llvm.const_null env.ptr;
          extra = int env 0;
          work = Llvm.const_null env.ptr;
          depth = int env 0;
        }
      in
      let element l = Option.get (vacater known l) in
      List.iter (fun p -> where_present c c.at p (fun () -> vacate element c p)) ps;
      ignore (Llvm.build_ret_void b);
      Hashtbl.replace known.vacates l f;
      Some f

(* Every walk made and not yet built, built, with the walks they make. *)
let rec finish known =
  match known.unbuilt with
  | [] -> ()
  | (l, w) :: rest ->
      known.unbuilt <- rest;
      let env = known.emitting in
      let ps = Hashtbl.find known.positions l in
      let all build c = List.iter (fun p -> where_present c c.at p (fun () -> build c p)) ps in
      body env w.copy (all (copy known));
      body env w.end_ (all (fun c p -> end_at known c c.at p));
      body env w.move (all (move known));
      body env w.overwrite (fun c -> overwrite known w ~settled:false c ps);
      if w.set != w.overwrite then body env w.set (fun c -> overwrite known w ~settled:true c ps);
      finish known
