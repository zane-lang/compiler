(* The C runtime's functions that emitted code calls (docs/design/lowering.md
   low-L17), as runtime/zane.h declares them. A call names a runtime function by
   this variant, so a misspelled function is a compile error, and the unit tests check
   every [signature] against the prototype in zane.h, so the two
   declarations cannot drift apart. [Region_at] to [Defer_return], and
   [Handle_end] and [Handle_set], are called only by the walks codegen
   emits for each type (lib/codegen/walks.ml). [Callback_attach] and
   [Callback_detach] are called only by a lambda's adapter, on a thread
   without a context (docs/design/ffi.md ffi-F11), and [C_held_new] to
   [C_held_end] only by an exported lambda's adapter (ffi-F22). A removal records
   whether the list's elements are scalars only, with no handle among their
   bytes (Ty.holds_handle): codegen makes the removal in line, and its tag for
   the elements it moves depends on that flag (Emit.remove). *)

type fn =
  | Print
  | Text_join
  | Text_expect
  | Text_taken
  | Text_equal
  | Text_i32
  | Text_i64
  | Text_f32
  | Text_f64
  (* A String made from a List[U8]'s bytes (generics.md §8.6). *)
  | Text_bytes
  (* The String `@primitives$toBytes` gives, made from a table of pieces,
     each an address and a 64-bit size (Lower_data.to_bytes). *)
  | Text_pieces
  (* Writes zeros over bytes of the string `toBytes` makes. *)
  | Clear
  (* A range of a list's elements
     copied onto the end of a list. *)
  | List_append
  (* A range of a list's elements
     copied over a range of a list. *)
  | List_copy
  | List_same
  | List_hash
  (* A list of integers sorted in place. *)
  | List_sort
  (* A list of indices sorted
     stably by the keys they name. *)
  | List_sort_by
  (* A byte set for [Text_find_any] and [Text_find_pair]. *)
  | Byte_set
  (* `findPair` and `findAny` over a string's bytes. *)
  | Text_find_pair
  | Text_find_any
  | Text_hash
  | Scope_enter
  | Hold
  | Too_deep
  | Promote
  | Arrive
  | Copy
  | Overwrite
  | Box
  | List_new
  | List_push
  | List_reserve
  | List_room
  | List_at
  | List_remove of { scalars : bool }
  | List_swap_remove of { scalars : bool }
  | Array_at
  | Out_of_range
  (* Stops the program at bytes that hold no value. *)
  | Bad_bytes
  | Main_aborted
  (* Experimental (docs/design/interleaving.md): a hint that the element at
     an index of a list will be read soon, made only when the index is
     inside the list. Emit makes the hint in line; there is no runtime
     function. *)
  | Prefetch
  | Scope_drain
  | Spawn
  | Join
  | Set_threads
  | Set_threads_auto
  (* A `@controlflow$register` on a timer (control-flow.md §4.1):
     [Tick_start] gives the first deadline from the interval, and [Tick]
     waits from one step to the next until the deadline, giving the next. *)
  | Tick_start
  | Tick
  | Snapshot
  | Constant_begin
  | Constant_end
  | Writeback
  | Arguments
  (* The monotonic clock, in nanoseconds (`@capabilities$Clock`'s `monotonicNanoseconds`). *)
  | Monotonic_ns
  (* The program's files (effects.md §6.7, runtime/files.c): a file read,
     written or appended to, the file kind of a path, a file or directory removed, a
     directory made or listed, and a rename. *)
  | File_read
  | File_write
  | File_kind
  | File_remove
  | Dir_make
  | Dir_list
  | File_rename
  | Parse_i64
  | Parse_f64
  | Parse_f64_at
  | Region_at
  | Alloc
  | Alloc_held
  (* A moved list's or string's block past a chunk, with its growable span
     handed over to the new region when the block has one
     (runtime/arena.c). *)
  | Relocate
  (* A box's payload (runtime/arena.c, `zane_box_held`), held and checked. *)
  | Box_held
  | Box_in
  | Free
  | Leaves
  | Defer
  | Defer_return
  (* Experimental pooled variants (runtime/list.c). *)
  | Pool_new
  | Pool_push
  | Pool_append
  | Pool_root
  | Pool_copy
  | Link
  | Pool_reserve
  | Pool_new_unbounded
  | Overwrite_handles
  | Overwrite_settled
  | Handle_made
  | No_object
  | Handle_end
  | Handle_set
  | Callback_attach
  | Callback_detach
  (* A C-held object's top-level scope (packages.md §8.5, runtime/held.c):
     made for an owner an exported lambda returns, the owner's blocks
     settled in it, a value a `this T mut` subject's lambda returns kept
     in it for C's views, those values ended as the next such call begins,
     and the scope drained once a lambda that takes the owner has run. A
     call that borrows a shared object read-only enters and leaves its
     epoch, and one that borrows it mutably writes its copy back
     (concurrency.md §4.7). *)
  | C_held_new
  | C_held_settle
  | C_held_lend
  | C_held_renew
  | C_held_enter
  | C_held_leave
  | C_held_write
  (* Shared objects that own foreign handles: their locks, taken around a
     call, each by a reader or the writer, in the objects' address order,
     and given back. *)
  | C_held_lock
  | C_held_unlock
  | C_held_end
  (* A spawned call's subject into a region of its own (runtime/spawn.c). *)
  | Island
  (* A worker pool's runtime (concurrency.md §6, runtime/workers.c): a new
     pool, a worker started, an event published, and the reads of the state
     and of the elements, and a pool finished. *)
  | Workers_new
  | Workers_start
  | Workers_publish
  | Workers_state
  | Workers_elements
  | Workers_finish

(* A value as the C ABI passes it: [I32] a `uint32_t`, [I64] an `int64_t`,
   and [Ptr] any pointer, a function's included. *)
type ty = Void | I32 | I64 | F32 | F64 | Ptr

(* How a fold treats a call (docs/design/optimization.md opt-O3, read by
   Optimize.Intrinsics). [Computed] runs at compile time. [Output] runs too,
   and its output is replayed where the folded code was. [Input] gives a
   value only the running program has, such as its arguments, or one the
   evaluator does not model, and stops a fold. *)
type fold = Computed | Output | Input

(* The capability-backed state a call writes (spec effects.md §5.6), which
   a call marked `comptime` must not write (Optimize.Comptime_writes). *)
type write = Prints | Sets_threads | Writes_files

(* The capability-backed state a call reads (spec effects.md §5.3), which
   no implicit fold may read and which a call marked `comptime` reads from
   the build machine (docs/design/comptime.md ct-K6): the program's arguments,
   the monotonic clock, and the program's files. *)
type read = Reads_arguments | Reads_clock | Reads_files

(* Where an interleaved loop may call a function (Codegen.Interleave): an
   element's address [Anywhere] in the copies, a push, its room and the
   range check only on the path that retires an element ([Retiring]), and
   no other function at all ([Never]). *)
type interleave = Anywhere | Retiring | Never

(* The LLVM attributes on a function's declaration, as LLVM's text spells
   them (Codegen.Runtime_facts): of the function, of its result, and of each
   parameter in order; a shorter list leaves the rest bare. *)
type attributes = { on_fn : string; on_ret : string; on_params : string list }

(* What the compiler knows about one runtime function. Each field keeps the
   meaning of the pass that reads it, so two fields can differ for one
   function: [Writeback] folds as [Computed], since the evaluator models
   it, but is not [memoizable], since it writes a shared object's copy
   back. *)
type facts = {
  (* The C function, as runtime/zane.h declares it. *)
  name : string;
  (* The return type, then the parameters. *)
  signature : ty * ty list;
  (* Whether runtime/*.c defines the function. [Prefetch] has no body:
     Emit makes the hint in line. *)
  c_body : bool;
  (* Whether a call may change some list's count: a push, room made or
     taken, a removal, a range copy onto a list, or a copy, overwrite,
     promotion or arrival, which may move a list into another region.
     Room made ahead of a loop's pushes (Optimize.Loop_pushes,
     Codegen.Loop_shapes) is taken by any of them. A [Push] or
     [Make_list] node has the effect of the call [Expr.runtime_call] names
     for it. *)
  grows : bool;
  (* Whether a call only finds an element's address or stops the program,
     and so changes no list's handle and calls nothing
     (Cgt.List_pure.changes_expr, Codegen.Loop_shapes, Codegen.Loop_copies). *)
  inert : bool;
  (* Whether a scope stays light around a call: the call cannot leave a
     block in the innermost region (Codegen.Loop_shapes.light). A removal
     is quiet only when the list's elements are scalars. *)
  quiet : bool;
  interleave : interleave;
  (* Whether a call is one of the pooled reads that change nothing, which
     the kept part of a peeled copy may call (Optimize.Peel). *)
  peel_read : bool;
  fold : fold;
  (* Whether a memoized body may call the function (Cgt.Memo): it computes
     or makes a package constant, and neither outputs, reads the program's
     arguments, the clock or its files, writes its files, spawns, nor ends
     the program. A constant is made by its first read, so the miss that
     computes a result has made every constant the result depends on. *)
  memoizable : bool;
  writes : write option;
  (* The capability-backed state a call reads. Every function that reads
     some is [Input], since only the running program has it. *)
  reads : read option;
  attributes : attributes;
}

let bare = { on_fn = ""; on_ret = ""; on_params = [] }

(* An index out of range and a nest of scopes too deep stop the program
   (list.c, region.c), and an abort of `main` ends it (main.c), so the path
   to any of them is cold and nothing follows it. *)
let stops = { bare with on_fn = "noreturn cold nounwind" }

(* Comparing two strings only reads them, and what their handles point to
   (block.c). *)
let compares =
  let reads = "readonly captures(none)" in
  { on_fn = "memory(read) nounwind willreturn nosync nofree"; on_ret = ""; on_params = [ reads; reads ] }

(* A push, a reserve and a room look the handle's address up to find its
   region (list.c, arena.c), which reveals part of the address to the
   caller, but keep no pointer to the handle: a handle in a slot of the
   caller's own stays the caller's across other calls. *)
let finds_region = { bare with on_params = [ "captures(address)" ] }

let fn name signature =
  {
    name;
    signature;
    c_body = true;
    grows = false;
    inert = false;
    quiet = false;
    interleave = Never;
    peel_read = false;
    fold = Computed;
    memoizable = true;
    writes = None;
    reads = None;
    attributes = bare;
  }

(* Every runtime function's facts. The match is exhaustive on purpose: a
   function added to [fn] does not compile until it has its facts. *)
let facts = function
  | Print -> { (fn "zane_print" (Void, [ Ptr ])) with fold = Output; memoizable = false; writes = Some Prints }
  | Text_join -> fn "zane_text_join" (Void, [ Ptr; Ptr; Ptr ])
  | Text_expect -> fn "zane_text_expect" (I64, [])
  | Text_taken -> fn "zane_text_taken" (Void, [ Ptr; Ptr; I64 ])
  | Text_equal -> { (fn "zane_text_equal" (I64, [ Ptr; Ptr ])) with quiet = true; attributes = compares }
  | Text_i32 -> fn "zane_text_i32" (Void, [ Ptr; I32 ])
  | Text_i64 -> fn "zane_text_i64" (Void, [ Ptr; I64 ])
  | Text_f32 -> fn "zane_text_f32" (Void, [ Ptr; F32 ])
  | Text_f64 -> fn "zane_text_f64" (Void, [ Ptr; F64 ])
  | Text_bytes -> { (fn "zane_text_bytes" (Void, [ Ptr; Ptr ])) with fold = Input }
  | Text_pieces -> { (fn "zane_text_pieces" (Void, [ Ptr; Ptr; I64 ])) with fold = Input }
  | Clear -> { (fn "zane_clear" (Void, [ Ptr; I64 ])) with quiet = true; fold = Input }
  | List_append -> { (fn "zane_list_append" (Void, [ Ptr; Ptr; I64; I64; I64 ])) with grows = true; fold = Input }
  | List_copy -> { (fn "zane_list_copy" (Void, [ Ptr; I64; Ptr; I64; I64; I64 ])) with grows = true; fold = Input }
  | List_same -> { (fn "zane_list_same" (I64, [ Ptr; I64; Ptr; I64; I64; I64 ])) with fold = Input }
  | List_hash -> { (fn "zane_list_hash" (I64, [ Ptr; I64; I64; I64 ])) with fold = Input }
  | List_sort -> { (fn "zane_list_sort" (Void, [ Ptr; I64 ])) with fold = Input }
  | List_sort_by -> { (fn "zane_list_sort_by" (Void, [ Ptr; Ptr ])) with fold = Input }
  | Byte_set -> { (fn "zane_byte_set" (Void, [ Ptr; Ptr ])) with fold = Input }
  | Text_find_pair -> { (fn "zane_text_find_pair" (I64, [ Ptr; I64; I64; Ptr; I64; Ptr ])) with fold = Input }
  | Text_find_any -> { (fn "zane_text_find_any" (I64, [ Ptr; I64; I64; Ptr ])) with fold = Input }
  | Text_hash -> { (fn "zane_text_hash" (I64, [ Ptr ])) with fold = Input }
  | Scope_enter -> fn "zane_scope_enter" (Ptr, [ I64 ])
  | Hold -> fn "zane_hold" (Void, [ Ptr; Ptr ])
  | Too_deep -> { (fn "zane_too_deep" (Void, [])) with attributes = stops }
  | Promote -> { (fn "zane_promote" (Void, [ Ptr; Ptr; Ptr ])) with grows = true }
  | Arrive -> { (fn "zane_arrive" (Void, [ Ptr; Ptr ])) with grows = true }
  | Copy -> { (fn "zane_copy" (Void, [ Ptr; Ptr ])) with grows = true }
  | Overwrite -> { (fn "zane_overwrite" (Void, [ Ptr; Ptr; I64; Ptr ])) with grows = true }
  | Box -> fn "zane_box" (Ptr, [ I64; I64 ])
  | List_new -> fn "zane_list_new" (Void, [ Ptr ])
  | List_push -> { (fn "zane_list_push" (Ptr, [ Ptr; I64 ])) with grows = true; quiet = true; interleave = Retiring; attributes = finds_region }
  | List_reserve -> { (fn "zane_list_reserve" (Ptr, [ Ptr; I64; I64 ])) with grows = true; quiet = true; interleave = Retiring; attributes = finds_region }
  | List_room -> { (fn "zane_list_room" (Void, [ Ptr; I64; I64 ])) with grows = true; quiet = true; interleave = Retiring; attributes = finds_region }
  | List_at -> { (fn "zane_list_at" (Ptr, [ Ptr; I64; I64 ])) with inert = true; quiet = true; interleave = Anywhere }
  | List_remove { scalars } -> { (fn "zane_list_remove" (Void, [ Ptr; I64; I64 ])) with grows = true; quiet = scalars }
  | List_swap_remove { scalars } -> { (fn "zane_list_swap_remove" (Void, [ Ptr; I64; I64 ])) with grows = true; quiet = scalars }
  | Array_at -> { (fn "zane_array_at" (Ptr, [ Ptr; I64; I64; I64 ])) with inert = true; quiet = true; interleave = Anywhere }
  | Out_of_range -> { (fn "zane_out_of_range" (Void, [])) with inert = true; quiet = true; interleave = Retiring; attributes = stops }
  | Bad_bytes -> { (fn "zane_bad_bytes" (Void, [])) with fold = Input; attributes = stops }
  | Main_aborted -> { (fn "zane_main_aborted" (Void, [ Ptr ])) with fold = Input; memoizable = false; attributes = stops }
  | Prefetch -> { (fn "zane_prefetch" (Void, [ Ptr; I64; I64 ])) with c_body = false }
  | Scope_drain -> fn "zane_scope_drain" (Void, [ Ptr ])
  | Spawn -> { (fn "zane_spawn" (Void, [ Ptr; Ptr; Ptr; Ptr; I64 ])) with memoizable = false }
  | Join -> { (fn "zane_join" (Void, [ Ptr ])) with memoizable = false }
  | Set_threads -> { (fn "zane_set_threads" (I64, [ I64 ])) with fold = Output; memoizable = false; writes = Some Sets_threads }
  | Set_threads_auto -> { (fn "zane_set_threads_auto" (Void, [])) with fold = Output; memoizable = false; writes = Some Sets_threads }
  | Tick_start -> { (fn "zane_tick_start" (I64, [ I64 ])) with fold = Input; memoizable = false }
  | Tick -> { (fn "zane_tick" (I64, [ I64; I64 ])) with fold = Input; memoizable = false }
  | Snapshot -> fn "zane_snapshot" (Void, [ Ptr; Ptr; I64 ])
  | Constant_begin -> fn "zane_constant_begin" (I64, [ Ptr ])
  | Constant_end -> fn "zane_constant_end" (Void, [ Ptr; Ptr; Ptr ])
  | Writeback -> { (fn "zane_writeback" (Void, [ Ptr; Ptr; I64; Ptr ])) with memoizable = false }
  | Arguments -> { (fn "zane_arguments" (Void, [ Ptr ])) with fold = Input; memoizable = false; reads = Some Reads_arguments }
  | Monotonic_ns -> { (fn "zane_monotonic_ns" (I64, [])) with fold = Input; memoizable = false; reads = Some Reads_clock }
  | File_read -> { (fn "zane_file_read" (Void, [ Ptr; Ptr; Ptr ])) with fold = Input; memoizable = false; reads = Some Reads_files }
  | File_write -> { (fn "zane_file_write" (I64, [ Ptr; Ptr; I64 ])) with fold = Input; memoizable = false; writes = Some Writes_files }
  | File_kind -> { (fn "zane_file_kind" (I64, [ Ptr ])) with fold = Input; memoizable = false; reads = Some Reads_files }
  | File_remove -> { (fn "zane_file_remove" (I64, [ Ptr; I64 ])) with fold = Input; memoizable = false; writes = Some Writes_files }
  | Dir_make -> { (fn "zane_dir_make" (I64, [ Ptr ])) with fold = Input; memoizable = false; writes = Some Writes_files }
  | Dir_list -> { (fn "zane_dir_list" (Void, [ Ptr; Ptr; Ptr ])) with fold = Input; memoizable = false; reads = Some Reads_files }
  | File_rename -> { (fn "zane_file_rename" (I64, [ Ptr; Ptr ])) with fold = Input; memoizable = false; writes = Some Writes_files }
  | Parse_i64 -> { (fn "zane_parse_i64" (I64, [ Ptr; Ptr ])) with quiet = true }
  | Parse_f64 -> { (fn "zane_parse_f64" (I64, [ Ptr; Ptr ])) with quiet = true }
  | Parse_f64_at -> { (fn "zane_parse_f64_at" (I64, [ Ptr; Ptr; I64; I64 ])) with quiet = true }
  | Region_at -> fn "zane_region_at" (Ptr, [ Ptr ])
  | Alloc -> fn "zane_alloc" (Ptr, [ Ptr; I64; I64 ])
  | Alloc_held -> fn "zane_alloc_held" (Ptr, [ Ptr; I64; I64 ])
  | Relocate -> fn "zane_relocate" (Ptr, [ Ptr; Ptr; I64; I64; I64 ])
  | Box_held -> fn "zane_box_held" (Ptr, [ Ptr; I64; I64 ])
  | Box_in -> fn "zane_box_in" (Ptr, [ Ptr; I64; I64 ])
  | Free -> fn "zane_free" (Void, [ Ptr; I64; I64 ])
  | Leaves -> fn "zane_leaves" (I64, [ Ptr; Ptr; I64 ])
  | Defer -> { (fn "zane_defer" (Void, [ Ptr; Ptr; Ptr; Ptr; I64 ])) with memoizable = false }
  | Defer_return -> { (fn "zane_defer_return" (Void, [ Ptr; Ptr; I64; I64 ])) with memoizable = false }
  | Pool_new -> { (fn "zane_pool_new" (Void, [ Ptr ])) with fold = Input }
  | Pool_push -> { (fn "zane_pool_push" (I64, [ Ptr; Ptr; I64; I64; I64; I64; I64; I64; I64; I64; I64; I64 ])) with fold = Input }
  | Pool_append -> { (fn "zane_pool_append" (I64, [ Ptr; Ptr; I64 ])) with fold = Input }
  | Pool_root -> { (fn "zane_pool_root" (Ptr, [ Ptr; I64 ])) with peel_read = true; fold = Input }
  | Pool_copy -> { (fn "zane_pool_copy" (Void, [ Ptr; Ptr; I64; I64; I64; I64; I64 ])) with fold = Input }
  | Link -> { (fn "zane_link" (Ptr, [ Ptr ])) with peel_read = true; fold = Input }
  | Pool_reserve -> { (fn "zane_pool_reserve" (Void, [ Ptr; I64 ])) with fold = Input }
  | Pool_new_unbounded -> { (fn "zane_pool_new_unbounded" (Void, [ Ptr ])) with fold = Input }
  | Overwrite_handles -> fn "zane_overwrite_handles" (Void, [ Ptr; Ptr; I64; Ptr ])
  | Overwrite_settled -> fn "zane_overwrite_settled" (Void, [ Ptr; Ptr; I64; Ptr ])
  | Handle_made -> fn "zane_handle_made" (I64, [ Ptr ])
  | No_object -> { (fn "zane_no_object" (Void, [])) with fold = Input }
  | Handle_end -> fn "zane_handle_end" (Void, [ Ptr; Ptr ])
  | Handle_set -> fn "zane_handle_set" (Void, [ Ptr; Ptr; Ptr ])
  | Callback_attach -> { (fn "zane_callback_attach" (Void, [])) with fold = Input }
  | Callback_detach -> { (fn "zane_callback_detach" (Void, [])) with fold = Input }
  | C_held_new -> { (fn "zane_c_held_new" (Ptr, [ I64; I64 ])) with fold = Input; memoizable = false }
  | C_held_settle -> { (fn "zane_c_held_settle" (Void, [ Ptr; Ptr ])) with fold = Input; memoizable = false }
  | C_held_lend -> { (fn "zane_c_held_lend" (Void, [ Ptr; Ptr; I64; Ptr ])) with fold = Input; memoizable = false }
  | C_held_renew -> { (fn "zane_c_held_renew" (Void, [ Ptr ])) with fold = Input; memoizable = false }
  | C_held_enter -> { (fn "zane_c_held_enter" (I64, [ Ptr ])) with fold = Input; memoizable = false }
  | C_held_leave -> { (fn "zane_c_held_leave" (Void, [ Ptr; I64 ])) with fold = Input; memoizable = false }
  | C_held_write -> { (fn "zane_c_held_write" (Void, [ Ptr; Ptr; I64; Ptr ])) with fold = Input; memoizable = false }
  | C_held_lock -> { (fn "zane_c_held_lock" (Void, [ Ptr; I64 ])) with fold = Input; memoizable = false }
  | C_held_unlock -> { (fn "zane_c_held_unlock" (Void, [ Ptr; I64 ])) with fold = Input; memoizable = false }
  | C_held_end -> { (fn "zane_c_held_end" (Void, [ Ptr ])) with fold = Input; memoizable = false }
  | Island -> { (fn "zane_island_make" (Void, [ Ptr; I64; Ptr; I64 ])) with memoizable = false }
  | Workers_new -> { (fn "zane_workers_new" (Ptr, [ I64; Ptr; I64; Ptr; Ptr; Ptr; I64; Ptr; I64 ])) with fold = Input; memoizable = false }
  | Workers_start -> { (fn "zane_workers_start" (Void, [ Ptr; Ptr; I64; Ptr; Ptr; Ptr; Ptr; Ptr; I64; Ptr; I64 ])) with fold = Input; memoizable = false }
  | Workers_publish -> { (fn "zane_workers_publish" (Void, [ Ptr; I64; I64 ])) with fold = Input; memoizable = false }
  | Workers_state -> { (fn "zane_workers_state" (Ptr, [ Ptr ])) with fold = Input; memoizable = false }
  | Workers_elements -> { (fn "zane_workers_elements" (Void, [ Ptr; Ptr; I64; Ptr ])) with fold = Input; memoizable = false }
  | Workers_finish -> { (fn "zane_workers_finish" (Ptr, [ Ptr ])) with fold = Input; memoizable = false }

let name f = (facts f).name
let signature f = (facts f).signature

(* The words a frame leaves for the runtime's record of an access
   (ZANE_ACCESS_WORDS, runtime/zane_abi.h, which the unit tests hold this
   to), which an exported lambda's adapter passes [C_held_lock]. *)
let access_words = 12

(* Every function, each payload in one form: [facts] above is the place
   that names every constructor, and a unit test checks this list against
   [type fn]. *)
let all = [ Print; Text_join; Text_expect; Text_taken; Text_equal; Text_i32; Text_i64; Text_f32; Text_f64; Text_bytes; Text_pieces; Clear; List_append; List_copy; List_same; List_hash; List_sort; List_sort_by; Byte_set; Text_find_pair; Text_find_any; Text_hash; Scope_enter; Hold; Too_deep; Promote; Arrive; Copy; Overwrite; Box; List_new; List_push; List_reserve; List_room; List_at; List_remove { scalars = false }; List_swap_remove { scalars = false }; Array_at; Out_of_range; Bad_bytes; Main_aborted; Prefetch; Scope_drain; Spawn; Join; Set_threads; Set_threads_auto; Tick_start; Tick; Snapshot; Constant_begin; Constant_end; Writeback; Arguments; Monotonic_ns; File_read; File_write; File_kind; File_remove; Dir_make; Dir_list; File_rename; Parse_i64; Parse_f64; Parse_f64_at; Region_at; Alloc; Alloc_held; Relocate; Box_held; Box_in; Free; Leaves; Defer; Defer_return; Pool_new; Pool_push; Pool_append; Pool_root; Pool_copy; Link; Pool_reserve; Pool_new_unbounded; Overwrite_handles; Overwrite_settled; Handle_made; No_object; Handle_end; Handle_set; Callback_attach; Callback_detach; C_held_new; C_held_settle; C_held_lend; C_held_renew; C_held_enter; C_held_leave; C_held_write; C_held_lock; C_held_unlock; C_held_end; Island; Workers_new; Workers_start; Workers_publish; Workers_state; Workers_elements; Workers_finish ]

(* A worker pool's free thunk (runtime/workers.c), which a pool's handle is
   ended through as a foreign handle is through its glue's. *)
let workers_free = "zane_workers_free"

(* The size of the range each context reserves for its frames, the main
   context's and each spawned call's, when the root manifest gives no size
   (memory.md §3.1, dependencies.md §2.1). Lowering refuses a type that the
   main context's range could not hold, and codegen writes both sizes into the
   program for the runtime to read. *)
let default_fixed_region = 256 lsl 20
let default_spawned_fixed_region = 8 lsl 20

(* The function a plugin's dynamic library defines and its runtime calls
   as the library is loaded (runtime/main.c), which calls the start-up
   functions of the foreign capabilities its exported lambdas receive
   (spec ffi.md §5.1). Codegen keeps its name whatever the build packs. *)
let capabilities_start = "zane_capabilities_start"
