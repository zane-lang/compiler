(* How a TST type becomes a CGT layout (docs/design/lowering.md low-L5): its
   machine layout, the order and offsets of its members, and where its owned
   blocks are. What a type is -- its definition, whether it is a reference
   type, which storage primitive it is, whether a member is boxed, a variant
   pooled or a struct collapsed -- is [Tst.Types]' classification, over the
   table the checker filled ([st.types]), and nothing here classifies a
   type. *)

module T = Tst.Nodes
module Tty = Tst.Ty
module Ti = Tst.Intrinsic
module Types = Tst.Types
open Nodes
open State

let unhandled span t =
  Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` has no layout" (Tty.to_string t))

(* Whether a foreign handle type is a capability, outside state or data
   ([T.Decl.handle_kind], ffi.md §4.2). Pass 4 decides it, [Program]
   records it from each declaration, and [handle_thunks] reads it: an
   outside handle's thunks reach outside state. *)
let handle_kind st (t : Tty.t) =
  (* Default: only a declared type can be a handle; any other type has no handle kind. *)
  match t with Tty.Named (tid, _) -> Hashtbl.find_opt st.handle_kinds tid | _ -> None

(* The runtime's thunk that ends a worker pool's runtime object
   (runtime/workers.c): the scope that holds a pool calls it as it calls a
   foreign handle's free thunk. *)
let pool_free = Runtime.workers_free

(* A walk down a type's members, gone down to [t] (Tty.Growth). Semantics
   rejects a type that holds itself at a growing argument (generics.md §2.4),
   the only kind of type whose members lead to ever new types, so a walk that
   keeps growing shows semantics missed such a type: an internal error, not a
   hang or a stack overflow. *)
let down ?span st path t =
  match Types.grow st.types path t with
  | Some path -> path
  | None ->
      Diagnostic.bug ?span
        (Printf.sprintf "lowering: the members of `%s` grow without end" (Tty.to_string t))

(* low-L5: a storage primitive has a machine layout, a string or a list is a
   handle, and an array is its elements inline. A value struct has its
   members' layouts, in the order Nodes.Ty.order places them, except that a
   struct of a single member has that member's layout
   (concepts-vs-primitives.md) and an empty struct has no layout. A value
   variant is a sum of its payloads, and an enum a sum of cases with no
   payload. A reference type's instance has the
   same shape and nothing more (memory.md §3.3), a reference is the address
   of the owner it names (§4.1), and a boxed member a pointer (adt.md §4).
   A function value is the address of the function a lambda was lifted to
   (low-L14). A foreign handle is its C object's pointer and its stamp
   (docs/design/ffi.md ffi-F12). *)
(* A boxed member's type: the address of its block, in 32 bits with image
   boxes (experimental). *)
let box_type () = if Ref32.image_boxes () then Nodes.Ty.Box32 else Nodes.Ty.Ptr

(* Experimental (Ref32.frames): a reference stored as a member, an element
   or a payload, rather than in a local, takes its 32-bit form
   (Build.stored_ref, Build.loaded_ref). *)
let ref_slot (t : Tty.t) = Ref32.frames () && Tty.is_ref t

let rec shape st span (t : Tty.t) : Nodes.Ty.t =
  match t with
  | Tty.Named _ -> (
      match Hashtbl.find_opt st.shapes t with
      | Some lowered -> lowered
      | None ->
          let lowered = shape_of st span t in
          Hashtbl.replace st.shapes t lowered;
          lowered)
  (* Default: only a declared type's layout takes long enough to work out to keep it. *)
  | _ -> shape_of st span t

and shape_of st span (t : Tty.t) : Nodes.Ty.t =
  match t with
  | Tty.Roaming t -> shape st span t
  | _ when Types.is_text t -> Nodes.Ty.Handle
  | _ when Types.is_list t -> Nodes.Ty.list_handle ()
  | Tty.Named _ when Types.pooled st.types t -> Nodes.Ty.list_handle ()
  (* A primitive of `@primitives$` with no arguments; the capabilities'
     types are below. *)
  | Tty.Intrinsic _
    when match Tty.prim t with
         | Some ((Ti.Console | Ti.Arguments | Ti.Clock | Ti.Threads | Ti.Filesystem), _) | None -> false
         | Some (_, args) -> args = [] -> (
      match Tty.prim t with
      | Some (Ti.Unit, _) -> Nodes.Ty.Void
      | Some (Ti.Bool, _) -> Nodes.Ty.I1
      | Some (Ti.I64, _) -> Nodes.Ty.I64
      | Some (Ti.I32, _) -> Nodes.Ty.I32
      | Some (Ti.U8, _) -> Nodes.Ty.I8
      | Some (Ti.F64, _) -> Nodes.Ty.F64
      | Some (Ti.F32, _) -> Nodes.Ty.F32
      (* A timer's interval in nanoseconds (concurrency.md §6.3). *)
      | Some (Ti.Event_source, _) -> Nodes.Ty.I64
      | Some
          ( ( Ti.String | Ti.Array | Ti.Array_ref | Ti.List | Ti.List_ref | Ti.Worker_pool | Ti.Byte_set | Ti.Console
            | Ti.Arguments | Ti.Clock | Ti.Threads | Ti.Filesystem ),
            _ )
      | None ->
          unhandled span t)
  | _ when Types.is_pool t -> Nodes.Ty.Struct [ Nodes.Ty.Ptr; Nodes.Ty.I64 ]
  (* The console or the runtime: the word of the variable the program's
     instance lives in, which holds nothing a program reads (lower.ml). *)
  | _ when Types.is_runtime t -> Nodes.Ty.I64
  | Tty.Reference _ -> Nodes.Ty.Ptr
  | Tty.Verb _ -> Nodes.Ty.Ptr
  | Tty.Intrinsic _ when Option.is_some (Types.array_of t) -> (
      match Types.array_of t with
      (* An array of no elements holds nothing of its element type, which
         may be the type that holds the array ([inline]). *)
      | Some (_, 0) -> Nodes.Ty.Array (Nodes.Ty.Void, 0)
      | Some (e, n) -> Nodes.Ty.Array ((if ref_slot e then Nodes.Ty.Ref else shape st span e), n)
      | None -> unhandled span t)
  | Tty.Named _ -> (
      let member = member_shape st span t in
      let sum ts = Nodes.Ty.tight (Nodes.Ty.Sum ts) in
      let fields ms =
        let ts = List.map (fun (_, m) -> member m) ms in
        Nodes.Ty.tight (Nodes.Ty.Struct (Nodes.Ty.placed ts ts))
      in
      (* A reference type's instance has the same shape as a value's, except
         that an empty value struct has no layout and a value struct of one
         member is laid out as that member. *)
      match Types.definition st.types t with
      | Some (Types.Struct []) when not (Types.is_reference st.types t) -> Nodes.Ty.Void
      | Some (Types.Struct [ (_, m) ]) when Types.collapsed st.types t -> member m
      | Some (Types.Struct ms) -> fields ms
      | Some (Types.Variant cs) -> sum (List.map (fun (_, c) -> member c) cs)
      | Some (Types.Enum cs) -> sum (List.map (fun _ -> Nodes.Ty.Void) cs)
      (* The type a distinct type wraps is never boxed in it: a cycle back
         to the distinct type runs through a member of the wrapped type,
         which [boxed] boxes, since it compares members with [underlying].
         [positions] walks the wrapped type inline to match. *)
      | Some (Types.Distinct u) -> if ref_slot u then Nodes.Ty.Ref else shape st span u
      | Some (Types.Handle _) -> Nodes.Ty.Struct [ Nodes.Ty.Ptr; Nodes.Ty.I64 ]
      | None -> unhandled span t)
  (* Default: lowering has no layout for any other type, which [unhandled] reports as a compiler
     bug. *)
  | _ -> unhandled span t

(* The layout of the member [m] of [holder]: a pointer when the member is
   boxed, a reference's 32-bit form in a member (experimental), else the
   layout of the member's type. *)
and member_shape st span holder m =
  if Types.boxed st.types holder m then if Types.pooled st.types m then Nodes.Ty.list_handle () else box_type ()
  else if ref_slot m then Nodes.Ty.Ref
  else shape st span m

(* Where each declared member of the struct [t] goes in its layout
   (Nodes.Ty.order), computed from the layouts of its members, once for each
   type. A pooled variant's node lays out a struct it holds in the same
   order, so one index names a member in both layouts. *)
let member_order st t =
  let t = Types.underlying st.types (Types.unroamed (Tty.strip_mode t)) in
  match Hashtbl.find_opt st.orders t with
  | Some o -> o
  | None ->
      let o =
        match Types.definition st.types t with
        | Some (Types.Struct ms) -> Nodes.Ty.order (List.map (fun (_, m) -> member_shape st Source.Span.none t m) ms)
        | _ -> [||]
      in
      Hashtbl.replace st.orders t o;
      o

(* A member's index in its struct's layout (memory.md §3.3): where
   [member_order] places the [slot]th declared member. *)
let member_index st t slot =
  let o = member_order st t in
  if slot < Array.length o then o.(slot) else slot

(* The declared members [ms] of the struct [t], in its layout's order. *)
let placed_members st t ms =
  let o = member_order st t in
  if Array.length o <> List.length ms then ms
  else
    let out = Array.make (List.length ms) None in
    List.iteri (fun i m -> out.(o.(i)) <- Some m) ms;
    List.map Option.get (Array.to_list out)

(* A size in the unit that reads best: whole bytes, or KiB, MiB or GiB to a
   tenth. *)
let bytes n =
  let rec scaled = function
    | [] -> Printf.sprintf "%d bytes" n
    | (unit, size) :: rest ->
        if n < size then scaled rest
        else if n mod size = 0 then Printf.sprintf "%d %s" (n / size) unit
        else Printf.sprintf "%.1f %s" (float_of_int n /. float_of_int size) unit
  in
  scaled [ ("GiB", 1 lsl 30); ("MiB", 1 lsl 20); ("KiB", 1 lsl 10) ]

(* A type's layout, rejected where the type is named when its size is past the
   limit no value can reach (Nodes.Ty.limit), or past the main context's
   range of frames (`--fixed-region`), which could then never hold a value
   of the type (docs/design/lowering.md §9). Each layout is checked once. *)
let ty st span (t : Tty.t) : Nodes.Ty.t =
  match Hashtbl.find_opt st.lowered t with
  | Some lowered -> lowered
  | None ->
  let lowered = shape st span t in
  if not (Hashtbl.mem st.sized lowered) then begin
    (match Nodes.Ty.size_align lowered with
    | size, _ when size > st.region ->
        refuse span
          (Printf.sprintf "`%s` takes %s, which the `--fixed-region` of %s cannot hold" (Tty.to_string t)
             (bytes size) (bytes st.region))
    | _ -> ()
    | exception Nodes.Ty.Too_large ->
        refuse span
          (Printf.sprintf "`%s` takes 2^48 bytes or more, past the limit on any value's size"
             (Tty.to_string t)));
    Hashtbl.replace st.sized lowered ()
  end;
  Hashtbl.replace st.lowered t lowered;
  lowered

(* A list's elements lie this many bytes apart. *)
let stride st span t =
  let size, align = Nodes.Ty.size_align (if ref_slot t then Nodes.Ty.Ref else ty st span t) in
  max 1 (Nodes.Ty.round_up size align)

(* A foreign handle type's free and set thunks (docs/design/ffi.md ffi-F8),
   each recorded for the glue the first time a layout names the type. Each
   thunk is named after the type, with a suffix that no walk of the type has.
   An outside handle's thunks reach a capability (ffi-F17), since its object is
   outside state. A capability has neither thunk. *)
(* The identity of the state of the foreign capability [cap]
   (docs/design/ffi.md ffi-F23): a hash of its C global's name after its
   package's, with the top bit set, as no address of a handle's C object
   has it. A dependency's glue names a state as its own release did, before
   the package had a stamp, so the package is named without one. Two
   versions of a package so share an identity, and a call on one's
   capability only waits for the other's more often than it has to. *)
let capability_state st (cap : Tty.type_id) =
  let home = Tst.Assembly.home_of cap.Tty.package in
  let path =
    match String.rindex_opt home '%' with
    | Some i -> String.sub home (i + 1) (String.length home - i - 1)
    | None -> home
  in
  match Types.definition st.types (Tty.Named (cap, [])) with
  | Some (Types.Handle { T.Handle.extern = Some { T.Handle.global; _ }; _ }) ->
      Foreign.Of_capability (Int64.logor Int64.min_int (Symbol.identity (path ^ "$" ^ global)))
  | _ -> Diagnostic.bug "lowering: a foreign capability is no `#extern` type"

let handle_thunks st (t : Tty.t) ((h : T.Handle.t), kind) =
  match (t, h.T.Handle.free) with
  | Tty.Named ({ package; _ }, _), Some free ->
      (* An outside handle's end and its overwriting write its state and
         its capability's own (spec ffi.md §5.6). *)
      let capability, owner =
        match kind with
        | T.Decl.Outside cap -> (true, [ capability_state st cap ])
        | T.Decl.Capability | T.Decl.Data -> (false, [])
      in
      let symbol = Symbol.ty ~stamp:st.stamp t in
      let thunk suffix c_function params =
        let name = symbol ^ suffix in
        if not (List.exists (fun (f : Foreign.t) -> f.Foreign.thunk = name) st.thunks) then
          st.thunks <-
            {
              Foreign.thunk = name;
              package;
              c_function;
              params;
              result = Foreign.Unit;
              capability;
              writes = capability;
              states = (if capability then owner @ List.mapi (fun i _ -> Foreign.Of_handle i) params else []);
              instance = false;
            }
            :: st.thunks;
        name
      in
      let free = thunk ".free" free [ Foreign.Handle ] in
      let set = Option.map (fun set -> thunk ".setter" set [ Foreign.Handle; Foreign.Handle ]) h.T.Handle.set in
      Some (free, set)
  (* Default: only a handle type has thunks; any other definition has none. *)
  | _ -> None

(* The C global [symbol] of [package], a foreign capability's one instance,
   under the name its package's renaming gives it (docs/design/ffi.md
   ffi-F9), declared as a global another object defines. Its address is
   the capability's place (spec ffi.md §5.1). The C of a parameterized package
   is compiled once, so each of its instances reaches the global under the
   name of its home package. *)
let capability_global st ~package symbol =
  let global = Symbol.package st.stamp (Tst.Assembly.home_of package) ^ "$%c$" ^ symbol in
  if not (List.exists (fun (g : Global.t) -> g.Global.symbol = global) st.globals) then
    st.globals <-
      { Global.symbol = global; linkage = Linkage.Imported; ty = Nodes.Ty.I64; per_thread = false } :: st.globals;
  global

(* A call of a foreign capability's start-up function (spec ffi.md §5.1):
   the C function [init] of [package], through a thunk of its own, given the
   address of the capability's global [symbol]. The thunk is named after the
   global, with `.init` (Optimize.Eval calls it before a `comptime` call
   first reads through the capability). *)
let startup_call st ~package ~symbol ~init =
  let global = capability_global st ~package symbol in
  let thunk = global ^ ".init" in
  if not (List.exists (fun (f : Foreign.t) -> f.Foreign.thunk = thunk) st.thunks) then
    st.thunks <-
      {
        Foreign.thunk;
        package;
        c_function = init;
        params = [ Foreign.Address ];
        result = Foreign.Unit;
        capability = true;
        writes = true;
        (* Nothing runs beside it. *)
        states = [];
        instance = false;
      }
      :: st.thunks;
  let address = { Expr.node = Expr.Global global; ty = Nodes.Ty.Ptr } in
  Stat.Eval { Expr.node = Expr.Foreign_call { thunk; args = [ address ] }; ty = Nodes.Ty.Void }

(* The tag that a position under case [i] of the lowered sum [lowered] names,
   in whichever form the sum holds the case: its 4-byte tag, its packed tag's
   byte, its niche or its byte niche. *)
let case_tag lowered i =
  match lowered with
  | Nodes.Ty.Sum ts when Nodes.Ty.niche ts -> Layout.niche_tag i
  | Nodes.Ty.Sum ts -> (
      match Nodes.Ty.byte_niche ts with
      | Some n -> Layout.byte_niche_tag ~case:i ~at:n.at ~first:n.first ~count:n.count
      | None -> i)
  | Nodes.Ty.Packed (Nodes.Ty.Sum _) -> Layout.packed_tag i
  (* Default: only a sum with a niche maps a case to its tag, and only a packed sum stores it
     packed; any other type keeps the case index. *)
  | _ -> i

(* Where a type's owned blocks are (memory.md §3.6): each handle and each
   boxed member, down through variant payloads under the tag that makes each
   live, and each foreign handle that owns its C object. An array whose
   elements own blocks is one position, which names its element's layout,
   so that the array's positions do not grow with its length
   (docs/design/lowering.md §9). A reference is an address, and owns
   nothing. *)
let rec positions ?(path = Tty.Growth.start) st span (t : Tty.t) base tags : Layout.position list =
  let path = down ~span st path t in
  let positions = positions ~path and layout = layout ~path in
  let at kind size = { Layout.kind; offset = base; size; tags } in
  let handle = fst (Nodes.Ty.size_align Nodes.Ty.Handle) in
  let list_handle = fst (Nodes.Ty.size_align (Nodes.Ty.list_handle ())) in
  match (t, Types.element t) with
  | Tty.Reference _, _ -> []
  | Tty.Roaming t, _ -> positions st span t base tags
  (* Default: any other type with a layout is placed from its element layout. *)
  | _, Some e ->
      let elements = layout st span e in
      [ at (Layout.List { stride = stride st span e; elements }) list_handle ]
  | _ when Types.is_text t -> [ at Layout.Text handle ]
  | _ when Types.is_pool t -> [ at (Layout.Foreign { free = pool_free; set = None }) 16 ]
  | _ when Types.pooled st.types t -> [ at (Layout.List { stride = 1; elements = pool_bytes st }) list_handle ]
  | Tty.Intrinsic _, _ when Option.is_some (Types.array_of t) -> (
      let e, n = Option.get (Types.array_of t) in
      match if n = 0 then [] else positions st span e 0 [] with
      | [] -> []
      | ps ->
          (* The element's positions are its layout's, so they are kept as
             that layout rather than worked out again, which arrays nested
             in arrays would do once for each level above them. *)
          let elements = Symbol.ty e and s = stride st span e in
          if not (Hashtbl.mem st.layouts elements) then begin
            Hashtbl.replace st.layouts elements ps;
            st.named <- elements :: st.named
          end;
          [ at (Layout.Array { count = n; stride = s; elements }) (Nodes.Ty.times s n) ])
  (* Default: any other type is placed by its definition. *)
  | _ -> (
      match Types.definition st.types t with
      | Some (Types.Distinct u) -> positions st span u base tags
      | Some (Types.Struct [ (_, m) ]) when Types.collapsed st.types t -> positions st span m base tags
      | Some (Types.Handle h) -> (
          match Option.bind (handle_kind st t) (fun kind -> handle_thunks st t (h, kind)) with
          | Some (free, set) ->
              [ at (Layout.Foreign { free; set }) (fst (Nodes.Ty.size_align (ty st span t))) ]
          | None -> [])
      | Some ((Types.Struct _ | Types.Variant _ | Types.Enum _) as definition) -> (
          let lowered = ty st span t in
          let member m base tags =
            if Types.boxed st.types t m && Types.pooled st.types m then positions st span m base tags
            else if Types.boxed st.types t m then
              let size = fst (Nodes.Ty.size_align (ty st span m)) in
              let payload = layout st span m in
              [ { Layout.kind = Layout.Box { size; payload }; offset = base; size = fst (Nodes.Ty.size_align (box_type ())); tags } ]
            else positions st span m base tags
          in
          let variant cs sum =
            List.concat
              (List.mapi
                 (fun i (_, c) ->
                   member c (sum + Nodes.Ty.payload_at lowered) (tags @ [ (sum, case_tag lowered i) ]))
                 cs)
          in
          match (definition, lowered) with
          | Types.Struct ms, ((Nodes.Ty.Struct _ | Nodes.Ty.Packed (Nodes.Ty.Struct _)) as l) ->
              List.concat
                (List.map2 (fun (_, m) at -> member m (base + at) tags) (placed_members st t ms) (Nodes.Ty.member_offsets l))
          | Types.Variant cs, (Nodes.Ty.Sum _ | Nodes.Ty.Packed (Nodes.Ty.Sum _)) -> variant cs base
          (* Default: only a struct and a variant have members to place; any other pair of
             definition and type places nothing. *)
          | _ -> [])
      | None -> [])

(* The layout of a pool's bytes, which own nothing that a walk follows. *)
and pool_bytes st =
  let name = "zane.pool" in
  if not (Hashtbl.mem st.layouts name) then begin
    Hashtbl.replace st.layouts name [];
    st.named <- name :: st.named
  end;
  name

(* A type's layout, by the type's symbol (Symbol.ty), which is also the name
   of its table in the IR. A layout that names itself, through a box, finds
   its own name already taken before the layout is finished. *)
and layout ?path st span (t : Tty.t) : Layout.t =
  let name = Symbol.ty t in
  if not (Hashtbl.mem st.layouts name) then begin
    Hashtbl.replace st.layouts name [];
    Hashtbl.replace st.layouts name (positions ?path st span t 0 []);
    st.named <- name :: st.named
  end;
  name

(* Experimental packed nodes (`ZANE_PACKED_NODES=1`): a node's sum and the
   payload struct inside it with no padding, the tag one byte. *)
let packed_nodes () = Switches.get Switches.packed_nodes

let packing t = if packed_nodes () then Nodes.Ty.Packed t else t

(* A pooled variant [p]'s node: its sum, with each payload inline and each
   member of [p]'s type as a link. The prototype pools only a variant whose payloads are
   [p] itself, a struct whose members of a pooled type are [p], or a type
   that owns no block, so a node owns nothing outside its pool. *)
let node_shape st span p =
  let p = Types.underlying st.types (Types.unroamed p) in
  let plain m =
    if positions st span m 0 [] <> [] then
      refuse span
        (Printf.sprintf "pooled variants: `%s` holds `%s`, which owns a block" (Tty.to_string p) (Tty.to_string m));
    shape st span m
  in
  let link m =
    if not (Tty.same (Types.underlying st.types (Types.unroamed m)) p) then
      refuse span (Printf.sprintf "pooled variants: `%s` links to another pooled type" (Tty.to_string p));
    Nodes.Ty.I32
  in
  let payload c =
    if Types.pooled st.types c then link c
    else if Types.cycle_struct st.types c then
      match Types.definition st.types (Types.underlying st.types (Types.unroamed c)) with
      | Some (Types.Struct ms) ->
          packing (Nodes.Ty.Struct (List.map (fun (_, m) -> if Types.pooled st.types m then link m else plain m) (placed_members st c ms)))
      | _ -> unhandled span c
    else plain c
  in
  match Types.definition st.types p with
  | Some (Types.Variant cs) -> packing (Nodes.Ty.Sum (List.map (fun (_, c) -> payload c) cs))
  | _ -> unhandled span p

(* The node form of a payload or member type: a pooled variant's own node,
   a cycle struct's members with its links, or the type's own shape. *)
let node_ty st span t =
  if Types.pooled st.types t then node_shape st span t
  else if Types.cycle_struct st.types t then
    match Types.definition st.types (Types.underlying st.types (Types.unroamed t)) with
    | Some (Types.Struct ms) ->
        packing
          (Nodes.Ty.Struct
             (List.map (fun (_, m) -> if Types.pooled st.types m then Nodes.Ty.I32 else shape st span m) (placed_members st t ms)))
    | _ -> unhandled span t
  else ty st span t

(* Where a pooled variant's nodes keep their links, for the runtime's
   copy of a subtree: for each of the first four cases, a mask with a bit
   set for each byte of the node at which a link starts. *)
let node_masks st span p =
  let p = Types.underlying st.types (Types.unroamed p) in
  let node = node_shape st span p in
  let size = fst (Nodes.Ty.size_align node) in
  if size > 64 then refuse span "pooled variants: a node past 64 bytes";
  let word off = Int64.shift_left 1L (Nodes.Ty.payload_at node + off) in
  let mask c =
    if Types.pooled st.types c then word 0
    else if Types.cycle_struct st.types c then
      match (Types.definition st.types (Types.underlying st.types (Types.unroamed c)), node_ty st span c) with
      | Some (Types.Struct ms), inner ->
          List.fold_left2
            (fun acc (_, m) off -> if Types.pooled st.types m then Int64.logor acc (word off) else acc)
            0L (placed_members st c ms) (Nodes.Ty.member_offsets inner)
      | _ -> 0L
    else 0L
  in
  match Types.definition st.types p with
  | Some (Types.Variant cs) ->
      let masks = List.map (fun (_, c) -> mask c) cs in
      List.iteri (fun i m -> if i >= 4 && m <> 0L then refuse span "pooled variants: links past the fourth case") masks;
      List.init 4 (fun i -> match List.nth_opt masks i with Some m -> m | None -> 0L)
  | _ -> unhandled span p

(* Whether a local of this type is an owner: a reference type's instance
   lives in its scope's arena (memory.md §3.3). A reference is an address,
   not an owner. *)
let owned st t = (not (Tty.is_ref t)) && Types.is_reference st.types t

(* A slot for a local of this type, recorded in [Func.values] when the type
   is a value type. *)
let slot st t id =
  if not (Tty.is_ref t || Types.is_reference st.types t) then st.values <- id :: st.values;
  Slot id

(* Whether a local of this type is a roaming owner: an owner the body may
   move on, or that dies with the body (lifetimes.md §1.5). *)
let roaming st t = Tty.is_roaming t && Types.is_reference st.types t

(* Whether a place is reached through an owner: a member or a case of a
   reference-type instance, or of an instance a reference names, an element
   of a `ListRef` or an `ArrayRef`, and an element of an array or a value
   list reached through an owner. A spawned call may write back a value
   there while another thread reads it
   (concurrency.md §4.4). *)
let rec through_owner st (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } | T.Expr.Case_read { target; _ } ->
      Tty.is_ref target.T.Expr.ty || Types.is_reference st.types (Tty.strip_mode target.T.Expr.ty) || through_owner st target
  | T.Expr.Subscript { target; _ }
    when (let t = Tty.strip_mode target.T.Expr.ty in
          (Option.is_some (Types.array_of t) || Types.is_list t) && not (Types.is_reference st.types t)) ->
      through_owner st target
  | T.Expr.Subscript _ -> true
  (* Default: only a subscript, and a field or case read of an owner, reach through an owner; any
     other expression does not. *)
  | _ -> false

(* Whether a value of type [outer] holds a value of type [inner]: [outer] is
   [inner], or has [inner] among the members laid out inline in it
   ([Types.inline]), however deep. *)
let holds st outer inner =
  Types.exists st.types ~follow:Types.inline (Tty.same inner) (Tty.strip_mode outer)

(* An owner's type, with a distinct type looked through to the type it
   wraps. *)
let owner_type st t = Types.underlying st.types t

(* The location of a place reached through an owner: the type of the
   innermost owner, and the steps from it down to the place, or [None] when a
   declared subscript names the place, since the subscript's body may name
   any place inside its target. A value holds no owner (memory.md §2.10), so every byte of a
   value inside an owner is reached from that owner alone, by one path. *)
let rec owned_place st (e : T.Expr.t) =
  let owner (target : T.Expr.t) =
    Tty.is_ref target.T.Expr.ty || Types.is_reference st.types (Tty.strip_mode target.T.Expr.ty)
  in
  let down (target : T.Expr.t) step =
    if owner target then Some (owner_type st (Tty.strip_mode target.T.Expr.ty), [ step ])
    else Option.map (fun (o, steps) -> (o, steps @ [ step ])) (owned_place st target)
  in
  match e.T.Expr.node with
  | T.Expr.Field { target; field; _ } -> down target (Member field)
  | T.Expr.Case_read { target; _ } -> down target Case
  | T.Expr.Subscript { target; impl = { owner = Tst.Signature.Intrinsic { Tst.Intrinsic.lowering = Tst.Intrinsic.Subscript; _ }; _ }; _ } ->
      down target Elem
  (* Default: only a variable, a field and an element subscript name an owned place; any other
     expression names none. *)
  | _ -> None

(* Two places overlap when they are in owners of one type and one place's
   steps begin the other's. *)
let overlap (o, steps) (o', steps') =
  let rec prefix = function
    | [], _ | _, [] -> true
    | a :: rest, b :: rest' -> a = b && prefix (rest, rest')
  in
  Tty.same o o' && prefix (steps, steps')

(* The write-back a spawned call makes into the place [e], when [e] is
   reached through an owner. *)
let written_into st (e : T.Expr.t) =
  { of_type = Tty.strip_mode e.T.Expr.ty; place = owned_place st e }

(* Whether a read of the place [e], reached through an owner, takes a
   snapshot: a spawned call may write back into a place that overlaps it
   while the read takes its bytes (concurrency.md §4.4). Where either place
   is not known, the read takes a snapshot when its type holds the written
   value's type, or the written value's type holds its type. *)
let rec snapshots st (e : T.Expr.t) =
  match st.written_back with
  | None -> true
  | Some ws ->
      let t = Tty.strip_mode e.T.Expr.ty in
      let at = owned_place st e in
      List.exists
        (fun w ->
          match (at, w.place) with
          | Some a, Some b -> overlap a b
          | _ -> holds st t w.of_type || holds st w.of_type t)
        ws
      || program_overlaps st t at

(* The program that a library's object is built for names its places by
   spelling (Write_backs). Two places overlap as [overlap] determines,
   compared in their spelled-out form; otherwise [t] and the written value's
   type are taken as one holding the other when the types [t] holds, [t]
   included, meet the types the written value holds, the written value's
   type included, which is that relation or more. *)
and program_overlaps st t at =
  st.program_written <> []
  &&
  let held = lazy (List.map Tty.to_string (held_types st t)) in
  let prefix steps steps' =
    let rec go = function [], _ | _, [] -> true | a :: r, b :: r' -> a = b && go (r, r') in
    go (steps, steps')
  in
  List.exists
    (fun (w : named_written) ->
      match (at, w.owner_place) with
      | Some (o, steps), Some (o', steps') -> String.equal (Tty.to_string o) o' && prefix steps steps'
      | _ -> List.exists (fun h -> List.mem h w.holding) (Lazy.force held))
    st.program_written

(* Every type a value of type [t] holds, [t] itself first: the types [holds]
   walks, each with its mode looked through, which can only add types. *)
and held_types st t =
  List.map Tty.strip_mode (Types.reached st.types ~follow:Types.inline (Tty.strip_mode t))

(* Whether a value of this type owns a dynamic block (memory.md §3.6), which
   the value returns when it dies and copies when it is copied. *)
let owns st span t =
  (not (Tty.is_ref t))
  &&
  match Hashtbl.find_opt st.owning t with
  | Some owns -> owns
  | None ->
      let owns = positions st span t 0 [] <> [] in
      Hashtbl.replace st.owning t owns;
      owns

(* Whether a local of this type is held in its scope's arena: an owner, or a
   value that owns a block, whose blocks go when the scope drains (low-L8). *)
let held st span t = owned st t || owns st span t

(* Whether an overwrite of a settled place of this type replaces a foreign
   handle through its setter (spec ffi.md §4.3). *)
let through_setters st span t =
  (not (Tty.is_ref t)) && Layout.holds_handle ~settled:true (Hashtbl.find_opt st.layouts) (layout st span t)

(* The sum inside a variant or enum. *)
let sum_of _st _span _t (value : Expr.t) = value

(* A case of a variant or enum, built. *)
let case_of st span t index (payload : Expr.t) =
  { Expr.node = Expr.Case { index; payload }; ty = ty st span t }

(* The cases of a variant or enum, in declaration order. *)
let cases st span t =
  let t = Types.underlying st.types (Tty.strip_mode t) in
  match Types.definition st.types t with
  | Some (Types.Variant cs) -> List.map fst cs
  | Some (Types.Enum cs) -> cs
  | _ -> unhandled span t

let case_index st span t case =
  let rec find i = function
    | [] -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` has no case `%s`" (Tty.to_string t) case)
    | c :: _ when c = case -> i
    | _ :: rest -> find (i + 1) rest
  in
  find 0 (cases st span t)

(* The type a variant case carries, and a struct field. *)
let payload_type st span t case =
  match Types.definition st.types (Types.underlying st.types (Tty.strip_mode t)) with
  | Some (Types.Variant cs) -> (
      match List.assoc_opt case cs with Some c -> c | None -> unhandled span t)
  | _ -> unhandled span t

let field_type st span t slot =
  match Types.definition st.types (Types.underlying st.types (Tty.strip_mode t)) with
  | Some (Types.Struct ms) when slot < List.length ms -> snd (List.nth ms slot)
  | _ -> unhandled span t
