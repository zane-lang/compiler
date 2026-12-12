(* Lowering's intrinsics (docs/design/lowering.md): the operations the
   runtime performs for a program, a list's own operations, `@operators$`
   operations and `@math$` functions. The walk in [Lower] is [w]. *)

module T = Tst.Nodes
module S = Tst.Signature
module Tty = Tst.Ty
module Ti = Tst.Intrinsic
open Nodes
open State
open Type_layout
open Build

(* An `@operators$` operation (syntax.md §2.7). Its operands run in the order
   written, and are read in place: an operation keeps none of them. *)
let operation w st ctx span spelling (op : Ti.operation) args (t : Tty.t) : Expr.t =
  let t = ty st span t in
  let value = function
    | T.Arg.Value v -> w.borrow st ctx span v
    | T.Arg.Block _ -> Diagnostic.bug ~span "lowering: a block passed to an operation"
  in
  let binary (o : Sst.Nodes.Operator.node) =
    match args with
    | [ l; r ] ->
        let l = value l in
        let r = value r in
        primitive_op span o t l r
    | _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" spelling)
  in
  match (op, args) with
  | (Ti.Negate | Ti.Not), [ v ] -> { Expr.node = Expr.Flip (value v); ty = t }
  | (Ti.Negate | Ti.Not), _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" spelling)
  | (Ti.Add | Ti.Disjoin | Ti.Concat), _ -> binary Add
  | (Ti.Multiply | Ti.Conjoin), _ -> binary Mul
  | Ti.Divide, _ -> binary Div
  | Ti.Equal, _ -> binary Eq
  | Ti.Less_than, _ -> binary Less

(* A math function of `@math$` (math.md §2). Its operands run in the order
   written, and are read in place, as an operation's operands are. *)
let math w st ctx span (fn : Math.fn) args (t : Tty.t) : Expr.t =
  let value = function
    | T.Arg.Value v -> w.borrow st ctx span v
    | T.Arg.Block _ -> Diagnostic.bug ~span "lowering: a block passed to a math function"
  in
  { Expr.node = Expr.Math { fn; args = List.map value args }; ty = ty st span t }

(* The program's filesystem (effects.md §6.7). The program has one
   filesystem, so the runtime needs nothing from the subject. The paths and the
   bytes are borrowed values, which the runtime reads in place (L6). An
   operation that fails gives the failure's code, which is not 0, and the
   call aborts with it: an operation with no result returns the code, and
   one with a string or a list writes the code to [status] and gives an
   empty string or list. *)
let files w st ctx span spelling (f : Ti.file) args handler : Expr.t =
  let operands =
    match args with
    | T.Arg.Value _files :: rest ->
        List.map
          (function
            | T.Arg.Value v -> w.borrow st ctx span v
            | T.Arg.Block _ -> Diagnostic.bug ~span "lowering: a block passed to a file operation")
          rest
    | _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" spelling)
  in
  let int n = { Expr.node = Expr.Int n; ty = Nodes.Ty.I64 } in
  let label = fresh st in
  let on_abort result =
    match handler with Some h -> Lower_match.handle w st ctx h label result | None -> ctx.abort
  in
  let failed code =
    let same = { Expr.node = Expr.Binary { op = Expr.Eq; left = code; right = int 0L }; ty = Nodes.Ty.I1 } in
    { Expr.node = Expr.Flip same; ty = Nodes.Ty.I1 }
  in
  (* An operation with no result: its code, checked. *)
  let checked fn args =
    let code = fresh st in
    let local = { Expr.node = Expr.Local code; ty = Nodes.Ty.I64 } in
    let body =
      [
        Stat.Let { id = code; value = { Expr.node = Expr.Runtime { fn; args }; ty = Nodes.Ty.I64 } };
        Stat.If { cond = failed local; body = on_abort None span local };
      ]
    in
    { Expr.node = Expr.Expand { label; body; result = None }; ty = Nodes.Ty.Void }
  in
  (* An operation that gives a string or a list, and writes its code. *)
  let made fn t args =
    let status = fresh st and made = fresh st and result = fresh st in
    let code = { Expr.node = Expr.Local status; ty = Nodes.Ty.I64 } in
    let call = Expr.Runtime { fn; args = args @ [ ptr (Expr.Address status) ] } in
    let body =
      [
        Stat.Let { id = status; value = int 0L };
        Stat.Let { id = made; value = { Expr.node = call; ty = t } };
        Stat.If { cond = failed code; body = on_abort (Some result) span code };
        Stat.assign result { Expr.node = Expr.Local made; ty = t };
      ]
    in
    { Expr.node = Expr.Expand { label; body; result = Some result }; ty = t }
  in
  match (f, operands) with
  | Ti.Read_file, [ path ] -> made Runtime.File_read Nodes.Ty.Handle [ path ]
  | Ti.List_directory, [ path ] -> made Runtime.Dir_list (Nodes.Ty.list_handle ()) [ path ]
  | Ti.Write_file, [ path; bytes ] -> checked Runtime.File_write [ path; bytes; int 0L ]
  | Ti.Append_file, [ path; bytes ] -> checked Runtime.File_write [ path; bytes; int 1L ]
  | Ti.Remove_file, [ path ] -> checked Runtime.File_remove [ path; int 0L ]
  | Ti.Remove_directory, [ path ] -> checked Runtime.File_remove [ path; int 1L ]
  | Ti.Make_directory, [ path ] -> checked Runtime.Dir_make [ path ]
  | Ti.Rename, [ from; to_ ] -> checked Runtime.File_rename [ from; to_ ]
  | Ti.File_kind, [ path ] -> { Expr.node = Expr.Runtime { fn = Runtime.File_kind; args = [ path ] }; ty = Nodes.Ty.I64 }
  | ( ( Ti.Read_file | Ti.List_directory | Ti.Write_file | Ti.Append_file | Ti.Remove_file | Ti.Remove_directory
      | Ti.Make_directory | Ti.Rename | Ti.File_kind ),
      _ ) ->
      Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" spelling)

(* A call to an operation the runtime performs for the program, or to a
   list's own operation. *)
(* Whether an element type is a byte, `U8`, or with [flags] also a
   `Bool`, or a struct of one such field, as `core`'s own types are. *)
let rec one_byte ?(flags = false) (t : Nodes.Ty.t) =
  match t with
  | Nodes.Ty.I8 -> true
  | Nodes.Ty.I1 -> flags
  | Nodes.Ty.Struct [ t ] | Nodes.Ty.Packed (Nodes.Ty.Struct [ t ]) -> one_byte ~flags t
  (* Default: only a byte, a flag and a struct of one of them is one byte; any other type, a new one
     included, is not, and the caller refuses it. *)
  | _ -> false

(* A list operand lent to the runtime, as a local: returns the pins of its
   own operands, the statements that run now, and the statements that run
   last. A list that is an element has its operands run first and is
   located only after the call's other operands, so an operand that grows
   the list holding it moves it before the call finds it. *)
let placed w st ctx span e =
  let id = fresh st in
  if Lower_calls.subscripted e then
    let pins, e = Lower_calls.pinned w st ctx span e in
    (id, pins, [], [ Stat.Let { id; value = w.lend st ctx span e } ])
  else (id, [], [ Stat.Let { id; value = w.lend st ctx span e } ], [])

(* The runtime functions that [call] lowers a call of [rt] to, as [call]
   writes them. The match is exhaustive, so a new intrinsic does not compile
   until it has its list. A unit test reads it: an intrinsic method on a
   capability is `mut` exactly when one of its functions writes
   (Runtime.facts's [writes]). *)
let runtime_fns : Ti.runtime -> Runtime.fn list = function
  | Ti.Print -> [ Runtime.Print ]
  | Ti.Set_threads -> [ Runtime.Set_threads ]
  | Ti.Set_threads_auto -> [ Runtime.Set_threads_auto ]
  | Ti.Arguments -> [ Runtime.Arguments ]
  | Ti.Monotonic_nanoseconds -> [ Runtime.Monotonic_ns ]
  | Ti.File Ti.Read_file -> [ Runtime.File_read ]
  | Ti.File Ti.List_directory -> [ Runtime.Dir_list ]
  | Ti.File (Ti.Write_file | Ti.Append_file) -> [ Runtime.File_write ]
  | Ti.File (Ti.Remove_file | Ti.Remove_directory) -> [ Runtime.File_remove ]
  | Ti.File Ti.Make_directory -> [ Runtime.Dir_make ]
  | Ti.File Ti.Rename -> [ Runtime.File_rename ]
  | Ti.File Ti.File_kind -> [ Runtime.File_kind ]
  | Ti.Parse_i64 -> [ Runtime.Parse_i64 ]
  | Ti.Parse_f64 -> [ Runtime.Parse_f64 ]
  | Ti.Parse_f64_at -> [ Runtime.Parse_f64_at ]
  | Ti.Byte_count | Ti.Size -> []
  | Ti.Byte_at -> [ Runtime.Array_at ]
  | Ti.Text -> [ Runtime.Text_bytes ]
  | Ti.Byte_set_of -> [ Runtime.Byte_set ]
  | Ti.Find_pair -> [ Runtime.Text_find_pair ]
  | Ti.Find_any -> [ Runtime.Text_find_any ]
  | Ti.Append_range | Ti.Append_own | Ti.Copy_range -> [ Runtime.List_append; Runtime.List_copy ]
  | Ti.Same_range -> [ Runtime.List_same ]
  | Ti.Hash_range -> [ Runtime.List_hash ]
  | Ti.Hash_bytes -> [ Runtime.Text_hash ]
  | Ti.Sort_by -> [ Runtime.List_sort_by ]
  | Ti.Sort -> [ Runtime.List_sort ]
  | Ti.Push -> [ Runtime.List_push ]
  | Ti.Remove ->
      [ Runtime.List_at; Runtime.List_remove { scalars = true }; Runtime.List_remove { scalars = false } ]
  | Ti.Swap_remove ->
      [ Runtime.List_at; Runtime.List_swap_remove { scalars = true }; Runtime.List_swap_remove { scalars = false } ]

let call w st ctx span (r : Ti.t) (rt : Ti.runtime) args handler : Expr.t =
  let spelling = r.Ti.spelling in
  match (rt, args, handler) with
  | Ti.File f, args, handler -> files w st ctx span spelling f args handler
  | Ti.Print, args, None -> (
      (* The program has one console (effects.md §6.6), so the runtime needs
         nothing from the subject. The text is a borrowed value, which the
         runtime reads in place (L6). *)
      match args with
      | [ T.Arg.Value _console; T.Arg.Value text ] ->
          {
            Expr.node = Expr.Runtime { fn = Runtime.Print; args = [ w.borrow st ctx span text ] };
            ty = Nodes.Ty.Void;
          }
      | _ -> Diagnostic.bug ~span "lowering: `print` with the wrong arguments")
  | Ti.Set_threads, args, handler -> (
      (* The pool is resized (concurrency.md §2.4), or, for a count below
         one, left as it was, and the call aborts with `Unit`. The program
         has one runtime, so the runtime needs nothing from the subject. *)
      match args with
      | [ T.Arg.Value _runtime; T.Arg.Value count ] ->
          let count = w.borrow st ctx span count in
          let label = fresh st in
          let id = fresh st in
          let set = Expr.Runtime { fn = Runtime.Set_threads; args = [ count ] } in
          let set = { Expr.node = set; ty = Nodes.Ty.I64 } in
          let zero = { Expr.node = Expr.Int 0L; ty = Nodes.Ty.I64 } in
          let local = { Expr.node = Expr.Local id; ty = Nodes.Ty.I64 } in
          let failed = Expr.Binary { op = Expr.Eq; left = local; right = zero } in
          let failed = { Expr.node = failed; ty = Nodes.Ty.I1 } in
          let on_abort =
            match handler with
            | Some h -> Lower_match.handle w st ctx h label None
            | None -> ctx.abort
          in
          let body =
            [ Stat.Let { id; value = set }; Stat.If { cond = failed; body = on_abort span unit_ } ]
          in
          { Expr.node = Expr.Expand { label; body; result = None }; ty = Nodes.Ty.Void }
      | _ -> Diagnostic.bug ~span "lowering: `setThreads` with the wrong arguments")
  | Ti.Set_threads_auto, [ _ ], None ->
      { Expr.node = Expr.Runtime { fn = Runtime.Set_threads_auto; args = [] }; ty = Nodes.Ty.Void }
  (* A new list of the program's arguments, each a string that owns its
     bytes (effects.md §6.6). The program has one runtime, so the runtime
     needs nothing from the subject. *)
  | Ti.Arguments, [ _ ], None ->
      { Expr.node = Expr.Runtime { fn = Runtime.Arguments; args = [] }; ty = Nodes.Ty.list_handle () }
  (* A reading of the monotonic clock, in nanoseconds. The program has one
     clock, so the runtime needs nothing from the subject. *)
  | Ti.Monotonic_nanoseconds, [ _ ], None ->
      { Expr.node = Expr.Runtime { fn = Runtime.Monotonic_ns; args = [] }; ty = Nodes.Ty.I64 }
  (* A number read from a string's text (types.md §2.10). The runtime writes
     the number to [value]'s slot and returns whether the text spelled a
     number that fits; when it did not, the call aborts with `Unit`. *)
  | (Ti.Parse_i64 | Ti.Parse_f64 | Ti.Parse_f64_at), args, handler -> (
      let range =
        match args with
        | [] -> []
        | _ :: rest -> List.filter_map (function T.Arg.Value a -> Some a | _ -> None) rest
      in
      match (args, range) with
      | T.Arg.Value text :: _, range
        when List.length range = List.length args - 1
             && List.length range = if rt = Ti.Parse_f64_at then 2 else 0 ->
          let fn, t, zero =
            match rt with
            | Ti.Parse_i64 -> (Runtime.Parse_i64, Nodes.Ty.I64, Expr.Int 0L)
            | Ti.Parse_f64 -> (Runtime.Parse_f64, Nodes.Ty.F64, Expr.Float 0.)
            | _ -> (Runtime.Parse_f64_at, Nodes.Ty.F64, Expr.Float 0.)
          in
          let text = w.borrow st ctx span text in
          let range = List.map (w.borrow st ctx span) range in
          let label = fresh st in
          let value = fresh st in
          let parsed = fresh st in
          let result = fresh st in
          let read = Expr.Runtime { fn; args = [ text; ptr (Expr.Address value) ] @ range } in
          let i64 node = { Expr.node; ty = Nodes.Ty.I64 } in
          let failed =
            Expr.Binary { op = Expr.Eq; left = i64 (Expr.Local parsed); right = i64 (Expr.Int 0L) }
          in
          let on_abort =
            match handler with
            | Some h -> Lower_match.handle w st ctx h label (Some result)
            | None -> ctx.abort
          in
          let body =
            [
              Stat.Let { id = value; value = { Expr.node = zero; ty = t } };
              Stat.Let { id = parsed; value = i64 read };
              Stat.If
                { cond = { Expr.node = failed; ty = Nodes.Ty.I1 }; body = on_abort span unit_ };
              Stat.assign result { Expr.node = Expr.Local value; ty = t };
            ]
          in
          { Expr.node = Expr.Expand { label; body; result = Some result }; ty = t }
      | _ ->
          Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" spelling))
  | Ti.Push, args, None -> (
      (* The value is taken first, then the list makes room for it, which may
         move its elements' bytes, and the value moves into the new last
         element. *)
      match args with
      | [ T.Arg.Value list; T.Arg.Value value ] ->
          let t =
            match Types.element (Tty.strip_mode list.T.Expr.ty) with
            | Some t -> t
            | None -> Diagnostic.bug ~span "lowering: `push` onto something not a list"
          in
          let taken = stored_ref ~slot:(ref_slot t) (w.moved st ctx span t value) in
          let layout = Some (layout st span t) in
          let list = w.lend st ctx span list in
          { Expr.node = Expr.Push { list; value = taken; stride = stride st span t; layout }; ty = Nodes.Ty.Void }
      | _ -> Diagnostic.bug ~span "lowering: `push` with the wrong arguments")
  (* A string's length in bytes, and the byte at an index counted from 1
     (types.md §2.12). *)
  | Ti.Byte_count, [ T.Arg.Value text ], None ->
      { Expr.node = Expr.Member { value = w.borrow st ctx span text; index = 1 }; ty = Nodes.Ty.I64 }
  | Ti.Byte_at, [ T.Arg.Value text; T.Arg.Value index ], None ->
      let s = fresh st and i = fresh st and v = fresh st and label = fresh st in
      let the_text = { Expr.node = Expr.Local s; ty = Nodes.Ty.Handle } in
      let at =
        ptr
          (Expr.Runtime
             {
               fn = Runtime.Array_at;
               args =
                 [
                   { Expr.node = Expr.Member { value = the_text; index = 0 }; ty = Nodes.Ty.Ptr };
                   { Expr.node = Expr.Local i; ty = Nodes.Ty.I64 };
                   { Expr.node = Expr.Member { value = the_text; index = 1 }; ty = Nodes.Ty.I64 };
                   { Expr.node = Expr.Int 1L; ty = Nodes.Ty.I64 };
                 ];
             })
      in
      let body =
        [
          Stat.Let { id = s; value = w.borrow st ctx span text };
          Stat.Let { id = i; value = w.borrow st ctx span index };
          Stat.Let { id = v; value = { Expr.node = Expr.Deref at; ty = Nodes.Ty.I8 } };
        ]
      in
      { Expr.node = Expr.Expand { label; body; result = Some v }; ty = Nodes.Ty.I8 }
  | Ti.Text, [ T.Arg.Value bytes ], None ->
      (* The runtime copies the list's storage as the text's bytes, so its
         elements must each be one byte: `U8`, or a struct of one `U8`. *)
      (match Types.element (Tty.strip_mode bytes.T.Expr.ty) with
      | Some t when one_byte (ty st span t) -> ()
      | _ -> refuse span "`@primitives$text` makes a string only from a list of bytes");
      { Expr.node = Expr.Runtime { fn = Runtime.Text_bytes; args = [ w.borrow st ctx span bytes ] }; ty = Nodes.Ty.Handle }
  | (Ti.Append_range | Ti.Append_own | Ti.Copy_range), args, None -> (
      let name = spelling in
      (* The runtime copies the
         range's bytes, so the elements must own no blocks. *)
      let rec plain (t : Nodes.Ty.t) =
        match t with
        | Nodes.Ty.Void | Nodes.Ty.I1 | Nodes.Ty.I8 | Nodes.Ty.I32 | Nodes.Ty.I64 | Nodes.Ty.F32 | Nodes.Ty.F64 -> true
        | Nodes.Ty.Struct ts | Nodes.Ty.Sum ts -> List.for_all plain ts
        | Nodes.Ty.Array (t, _) | Nodes.Ty.Packed t -> plain t
        (* Default: any other type, a handle or a new type included, may own a block, so [append]
           refuses it. *)
        | _ -> false
      in
      let append ?at list from start count =
        let t =
          match Types.element (Tty.strip_mode list.T.Expr.ty) with
          | Some t when plain (ty st span t) -> t
          | _ -> refuse span (Printf.sprintf "`%s` copies only elements that own no blocks" name)
        in
        (* Each operand runs once, in written order, as for `remove`: a
           list that is an element has its own operands run first and is
           located only after the range's start and count, so an operand
           that grows the list holding it moves it before the call finds
           it. *)
        let int n = { Expr.node = Expr.Int (Int64.of_int n); ty = Nodes.Ty.I64 } in
        let place = placed w st ctx span in
        let l, l_pins, l_now, l_last = place list in
        let f, f_pins, f_now, f_last =
          match from with Some e -> place e | None -> (l, [], [], [])
        in
        let s = fresh st and c = fresh st and a = fresh st in
        (* `copyRange` names its position between the two lists. *)
        let position = match at with Some at -> [ Stat.Let { id = a; value = w.borrow st ctx span at } ] | None -> [] in
        let range = [ Stat.Let { id = s; value = w.borrow st ctx span start }; Stat.Let { id = c; value = w.borrow st ctx span count } ] in
        let local i = { Expr.node = Expr.Local i; ty = Nodes.Ty.I64 } in
        let call =
          match at with
          | Some _ ->
              Expr.Runtime
                { fn = Runtime.List_copy; args = [ local_ptr l; local a; local_ptr f; local s; local c; int (stride st span t) ] }
          | None ->
              Expr.Runtime { fn = Runtime.List_append; args = [ local_ptr l; local_ptr f; local s; local c; int (stride st span t) ] }
        in
        let body =
          l_pins @ l_now @ position @ f_pins @ f_now @ range @ f_last @ l_last @ [ Stat.Eval { Expr.node = call; ty = Nodes.Ty.Void } ]
        in
        { Expr.node = Expr.Expand { label = fresh st; body; result = None }; ty = Nodes.Ty.Void }
      in
      match args with
      | [ T.Arg.Value list; T.Arg.Value at; T.Arg.Value from; T.Arg.Value start; T.Arg.Value count ]
        when rt = Ti.Copy_range ->
          append ~at list (Some from) start count
      | [ T.Arg.Value list; T.Arg.Value from; T.Arg.Value start; T.Arg.Value count ] -> append list (Some from) start count
      | [ T.Arg.Value list; T.Arg.Value start; T.Arg.Value count ] -> append list None start count
      | _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" name))
  | (Ti.Same_range | Ti.Hash_range), args, None -> (
      let name = spelling in
      (* The runtime reads the
         ranges' bytes, so the elements must own no blocks, and equal
         elements must be equal bytes: no floats, whose zeros differ. *)
      let rec plain (t : Nodes.Ty.t) =
        match t with
        | Nodes.Ty.I1 | Nodes.Ty.I8 | Nodes.Ty.I32 | Nodes.Ty.I64 -> true
        | Nodes.Ty.Struct [ t ] | Nodes.Ty.Packed (Nodes.Ty.Struct [ t ]) -> plain t
        (* Default: any other type, a float, a handle or a new type included, is not an integer, so
           [stride_of] refuses it. *)
        | _ -> false
      in
      let stride_of list =
        match Types.element (Tty.strip_mode list.T.Expr.ty) with
        | Some t when plain (ty st span t) -> stride st span t
        | _ -> refuse span (Printf.sprintf "`%s` reads only lists of integers" name)
      in
      let int n = { Expr.node = Expr.Int (Int64.of_int n); ty = Nodes.Ty.I64 } in
      let b = w.borrow st ctx span in
      match args with
      | [ T.Arg.Value list; T.Arg.Value start; T.Arg.Value other; T.Arg.Value other_start; T.Arg.Value count ] ->
          let s = stride_of list in
          (* The runtime gives 1 when the ranges are the same, else 0. *)
          let same =
            Expr.Runtime
              {
                fn = Runtime.List_same;
                args = [ w.lend st ctx span list; b start; w.lend st ctx span other; b other_start; b count; int s ];
              }
          in
          {
            Expr.node = Expr.Binary { op = Expr.Eq; left = { Expr.node = same; ty = Nodes.Ty.I64 }; right = int 1 };
            ty = Nodes.Ty.I1;
          }
      | [ T.Arg.Value list; T.Arg.Value start; T.Arg.Value count ] ->
          let s = stride_of list in
          {
            Expr.node = Expr.Runtime { fn = Runtime.List_hash; args = [ w.lend st ctx span list; b start; b count; int s ] };
            ty = Nodes.Ty.I64;
          }
      | _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" name))
  | Ti.Byte_set_of, [ T.Arg.Value members ], None ->
      (* The runtime reads each of the 256 flags as a byte. *)
      (match Types.array_of (Tty.strip_mode members.T.Expr.ty) with
      | Some (t, 256) when one_byte ~flags:true (ty st span t) -> ()
      | _ -> refuse span "`@primitives$byteSet` makes a set from 256 one-byte flags");
      { Expr.node = Expr.Runtime { fn = Runtime.Byte_set; args = [ w.lend st ctx span members ] }; ty = Nodes.Ty.list_handle () }
  | (Ti.Find_pair | Ti.Find_any), T.Arg.Value text :: T.Arg.Value from :: T.Arg.Value count :: sets, None -> (
      let name = spelling in
      let b = w.borrow st ctx span in
      let set = w.lend st ctx span in
      match sets with
      | [ T.Arg.Value first; T.Arg.Value gap; T.Arg.Value second ] when rt = Ti.Find_pair ->
          let first = set first and second = set second in
          {
            Expr.node = Expr.Runtime { fn = Runtime.Text_find_pair; args = [ b text; b from; b count; first; b gap; second ] };
            ty = Nodes.Ty.I64;
          }
      | [ T.Arg.Value one ] when rt = Ti.Find_any ->
          let one = set one in
          { Expr.node = Expr.Runtime { fn = Runtime.Text_find_any; args = [ b text; b from; b count; one ] }; ty = Nodes.Ty.I64 }
      | _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" name))
  | Ti.Hash_bytes, [ T.Arg.Value text ], None ->
      { Expr.node = Expr.Runtime { fn = Runtime.Text_hash; args = [ w.borrow st ctx span text ] }; ty = Nodes.Ty.I64 }
  | Ti.Sort_by, [ T.Arg.Value list; T.Arg.Value keys ], None ->
      (* The runtime sorts a list of
         `I32` indices stably by the `I64` keys they name. *)
      let rec width (t : Nodes.Ty.t) =
        match t with
        | Nodes.Ty.I32 -> Some 32
        | Nodes.Ty.I64 -> Some 64
        | Nodes.Ty.Struct [ t ] | Nodes.Ty.Packed (Nodes.Ty.Struct [ t ]) -> width t
        (* Default: any other type, a new one included, has no width the runtime sorts by, so the
           compiler refuses the call. *)
        | _ -> None
      in
      let of_list (l : T.Expr.t) = Option.bind (Types.element (Tty.strip_mode l.T.Expr.ty)) (fun t -> width (ty st span t)) in
      if of_list list <> Some 32 || of_list keys <> Some 64 then
        refuse span "`@primitives$sortBy` sorts a list of `I32` by a list of `I64` keys";
      (* Both lists in written order, each located after the other's
         operands have run, as `copyRange` places its lists. *)
      let l, l_pins, l_now, l_last = placed w st ctx span list in
      let k, k_pins, k_now, k_last = placed w st ctx span keys in
      let sort = Expr.Runtime { fn = Runtime.List_sort_by; args = [ local_ptr l; local_ptr k ] } in
      let body = l_pins @ l_now @ k_pins @ k_now @ k_last @ l_last @ [ Stat.Eval { Expr.node = sort; ty = Nodes.Ty.Void } ] in
      { Expr.node = Expr.Expand { label = fresh st; body; result = None }; ty = Nodes.Ty.Void }
  | Ti.Sort, [ T.Arg.Value list ], None ->
      (* The runtime sorts the
         elements as integers of their width: `I32`, `I64` and `U8`, or a
         struct of one such field. *)
      let rec kind (t : Nodes.Ty.t) =
        match t with
        | Nodes.Ty.I32 -> Some 0L
        | Nodes.Ty.I64 -> Some 1L
        | Nodes.Ty.I8 -> Some 2L
        | Nodes.Ty.Struct [ t ] | Nodes.Ty.Packed (Nodes.Ty.Struct [ t ]) -> kind t
        (* Default: any other type, a new one included, has no kind the runtime sorts, so the
           compiler refuses the call. *)
        | _ -> None
      in
      let k =
        match Option.bind (Types.element (Tty.strip_mode list.T.Expr.ty)) (fun t -> kind (ty st span t)) with
        | Some k -> k
        | None -> refuse span "`@primitives$sort` sorts only a list of integers"
      in
      {
        Expr.node = Expr.Runtime { fn = Runtime.List_sort; args = [ w.lend st ctx span list; { Expr.node = Expr.Int k; ty = Nodes.Ty.I64 } ] };
        ty = Nodes.Ty.Void;
      }
  | Ti.Size, args, None -> (
      match args with
      | [ T.Arg.Value list ] ->
          let value = w.borrow st ctx span list in
          if value.Expr.ty = Nodes.Ty.Handle16 then
            let count = { Expr.node = Expr.Member { value; index = 1 }; ty = Nodes.Ty.I32 } in
            { Expr.node = Expr.Convert count; ty = Nodes.Ty.I64 }
          else { Expr.node = Expr.Member { value; index = 1 }; ty = Nodes.Ty.I64 }
      | _ -> Diagnostic.bug ~span "lowering: `size` with the wrong arguments")
  | (Ti.Remove | Ti.Swap_remove), args, None -> (
      (* The list runs before the index, as a subject runs before its
         arguments. A list that is an element is the exception, as for any
         `!` call on an element ([located_last]): its own operands run first,
         then the index, and only then is the list located, so an index that
         grows the list holding it moves it before the call finds it. The
         element's place is checked against the count as a subscript's is,
         and the element moves out of it; then the list closes over the place.
         An element with no storage has nothing to move, so only the check
         and the closing run. *)
      match args with
      | [ T.Arg.Value list; T.Arg.Value index ] ->
          let element_of = Lower_calls.subscripted list in
          let pins, list =
            if element_of then Lower_calls.pinned w st ctx span list else ([], list)
          in
          let t =
            match Types.element (Tty.strip_mode list.T.Expr.ty) with
            | Some t -> t
            | None -> Diagnostic.bug ~span "lowering: a removal from something not a list"
          in
          let lt = ty st span t in
          let scalars = not (Nodes.Ty.holds_handle lt) in
          let fn =
            if rt = Ti.Remove then Runtime.List_remove { scalars }
            else Runtime.List_swap_remove { scalars }
          in
          let int n = { Expr.node = Expr.Int (Int64.of_int n); ty = Nodes.Ty.I64 } in
          let l = fresh st in
          let i = fresh st in
          let v = fresh st in
          let label = fresh st in
          let s = int (stride st span t) in
          let the_list = local_ptr l in
          let the_index = { Expr.node = Expr.Local i; ty = Nodes.Ty.I64 } in
          let at = ptr (Expr.Runtime { fn = Runtime.List_at; args = [ the_list; the_index; s ] }) in
          let closed = Expr.Runtime { fn; args = [ the_list; the_index; s ] } in
          let the_index_runs = Stat.Let { id = i; value = w.borrow st ctx span index } in
          let the_list_runs = Stat.Let { id = l; value = w.lend st ctx span list } in
          let operands =
            if element_of then pins @ [ the_index_runs; the_list_runs ]
            else [ the_list_runs; the_index_runs ]
          in
          let moved, result =
            if lt = Nodes.Ty.Void then ([ Stat.Eval at ], None)
            else
              (* An `&` element is stored in a reference's own slot, and
                 converted on the way out, as a read of one is. *)
              let slot = ref_slot t in
              let taken = Expr.Take { address = at; layout = layout st span t } in
              let taken = { Expr.node = taken; ty = (if slot then Nodes.Ty.Ref else lt) } in
              ([ Stat.Let { id = v; value = loaded_ref ~slot taken } ], Some v)
          in
          let body = operands @ moved @ [ Stat.Eval { Expr.node = closed; ty = Nodes.Ty.Void } ] in
          { Expr.node = Expr.Expand { label; body; result }; ty = lt }
      | _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" spelling))
  (* A call of the right intrinsic with the wrong arguments or a handler it
     takes none of, which the checker never builds. *)
  | ( ( Ti.Print | Ti.Set_threads_auto | Ti.Arguments | Ti.Monotonic_nanoseconds | Ti.Push | Ti.Byte_count | Ti.Byte_at
      | Ti.Text | Ti.Append_range | Ti.Append_own | Ti.Copy_range | Ti.Same_range | Ti.Hash_range | Ti.Byte_set_of
      | Ti.Find_pair | Ti.Find_any | Ti.Hash_bytes | Ti.Sort_by | Ti.Sort | Ti.Size | Ti.Remove | Ti.Swap_remove ),
      _,
      _ ) ->
      Diagnostic.bug ~span "lowering: an expression of a form it has no case for"
