(* Lowering's values built from their parts (docs/design/lowering.md): a
   storage primitive's constructor, arrays, structs, a sum's payload, and a
   field-constructor call with the defaults it leaves out. The walk in
   [Lower] is [w]. *)

module T = Tst.Nodes
module S = Tst.Signature
module Tty = Tst.Ty
module Ti = Tst.Intrinsic
open Nodes
open State
open Type_layout
open Literals
open Verbs
open Build

(* A member's value on its way into the type [holder] being built: moved
   there, and placed in a block of its own when the member is boxed. *)
let member w st ctx span holder t (e : T.Expr.t) =
  let value = w.moved st ctx span t e in
  if Types.boxed st.types holder t && not (Types.pooled st.types t) then boxed_value (ptr (Expr.Box { value; layout = layout st span t }))
  else stored_ref ~slot:(ref_slot t) value

(* A new list held in a slot of its own, as a local of type [t], for a
   constructor to push its elements onto; and the statement that pushes
   [item] onto it, moving the item in as `push` does. *)
let new_list w st ctx span name (t : Tty.t) =
  let made = fresh st in
  let l = { T.Local.id = -made; name; ty = t; span } in
  Hashtbl.replace ctx.env l.T.Local.id (Type_layout.slot st t made);
  let list = { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = t; span } in
  let push item =
    let callee =
      Tst.Call.intrinsic_ref (Tst.Intrinsic.Runtime_call Tst.Intrinsic.Push) ~name:"push" ~where:(fun s ->
          match Tst.Call.takes s with Some t -> Tst.Ty.is_prim Tst.Intrinsic.List t | None -> false)
    in
    Stat.Eval
      (w.expr st ctx
         {
           T.Expr.node = T.Expr.Call { callee; args = [ T.Arg.Value list; T.Arg.Value item ]; handler = None };
           ty = Tst.Intrinsics.prim Tst.Intrinsic.Unit;
           span;
         })
  in
  (made, push)

(* `List`, `ListRef`, `ListRef.refs` or `ListRef.roaming` of an array
   literal (generics.md §8.5, §8.6): a new list, and one `push` per element,
   in written order, each passed in the mode its constructor's parameter
   writes; then the list moves out into wherever the call's value goes. *)
let listed w st ctx span spelling (v : T.Expr.t) (t : Tty.t) : Expr.t =
  let lit = literal_of ctx v in
  let no_array () = Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` of something not an array literal" spelling) in
  match lit.T.Expr.node with
  | T.Expr.Array_lit _ ->
      let values = List.map snd (Tst.Entries.entries lit) in
      let made, push = new_list w st ctx span "elements" t in
      { Expr.node = Expr.Make_list { list = made; body = List.map push values }; ty = ty st span t }
  (* A literal that an expanded verb or a spawned call made into its array
     where it was written (Lower_calls.held_argument, Lower_spawn.specialized): each element is
     pushed from that array in turn, through a local. *)
  | T.Expr.Var (T.Name_ref.Local held) -> (
      match (Tst.Entries.ty T.Part.Elements lit.T.Expr.ty, Tst.Entries.count lit.T.Expr.ty) with
      | Some e, Some (Tty.Known n) ->
          let made, push = new_list w st ctx span "elements" t in
          let base =
            match lookup ctx span held with
            | Slot id -> ptr (Expr.Address id)
            | Pointer id -> { Expr.node = Expr.Local id; ty = Nodes.Ty.Ptr }
            | _ -> expected span "an array literal"
          in
          let int k = { Expr.node = Expr.Int (Int64.of_int k); ty = Nodes.Ty.I64 } in
          (* Each element is copied once, and the list owns the copy. The push copies a value it reads from
             a place, so a value's local names the element where the array holds it. The push moves an
             owner instead, so an owner's local holds a copy: the array keeps its own elements, which the
             body may read again and which a spawned call only borrows. Reading an owner that owns no
             block already copies all of it. *)
          let element k =
            let at = ptr (Expr.Runtime { fn = Runtime.Array_at; args = [ base; int k; int n; int (stride st span e) ] }) in
            let id = fresh st in
            let binding, value =
              if owned st e then
                let read = { Expr.node = Expr.Deref at; ty = ty st span e } in
                let value =
                  if owns st span e then { read with Expr.node = Expr.Copy { value = read; layout = layout st span e } }
                  else read
                in
                (Type_layout.slot st e id, value)
              else ((if ref_slot e then Ref_slot id else Pointer id), at)
            in
            let l = { T.Local.id = -id; name = "element"; ty = e; span } in
            Hashtbl.replace ctx.env l.T.Local.id binding;
            [ Stat.Let { id; value }; push { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = e; span } ]
          in
          let body = List.concat_map element (List.init n (fun k -> k + 1)) in
          { Expr.node = Expr.Make_list { list = made; body }; ty = ty st span t }
      | _ -> no_array ())
  (* Default: the checker gives this constructor only an array literal, so any other argument is a
     compiler bug and stops the build. *)
  | _ -> no_array ()

(* `List.keys`, `List.values`, `ListRef.values` or `ListRef.refValues` of a
   map literal (generics.md §8.7): a new list, and one `push` per entry
   written, in written order, of the entry's key or value, a value pushed
   onto a `ListRef[&V]` as a reference; then the list moves out into
   wherever the call's value goes. The literal's entries were held in slots
   where it is written (Capture.walk), so reading the keys and the
   values of one literal evaluates no entry twice. A literal written
   straight into the call still runs the side it does not read: each entry's
   other half is evaluated in its place and held in a slot of this scope,
   which drops it. *)
let rec entries w st ctx span (v : T.Expr.t) ~(read : T.Part.t) (t : Tty.t) : Expr.t =
  let lit = literal_of ctx v in
  (* The leaves of an entry not read (Capture.walk), each held in a slot of
     this scope, which drops it: a leaf held in a slot already has run, and
     an entry that is a literal itself is no storage, so only what it holds
     runs, an interpolated value or a stored element. *)
  let run part (e : T.Expr.t) =
    fst (Capture.entry ctx span ~store:(Lower_calls.hold w st ctx span ~into:(Hashtbl.create 4)) lit.T.Expr.ty part e)
  in
  match (lit.T.Expr.node, Tst.Entries.grouping lit) with
  (* Grouped where its entries were held: the kept entries, in place. *)
  | T.Expr.Map_lit _, T.Expr.Grouped rows ->
      let made, push = new_list w st ctx span "entries" t in
      let local (l : T.Local.t) = w.expr st ctx { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = l.T.Local.ty; span } in
      let pairs = Tst.Entries.pairs lit in
      let values = List.map snd pairs in
      (* A kept entry pushes its key, or the value of the entry its source
         names: its own, or a later one's that replaced it. *)
      let kept i (k, _) { T.Expr.kept; source } =
        let flag = local kept in
        match read with
        | T.Part.Keys -> [ Stat.If { cond = flag; body = [ push k ] } ]
        (* Default: the values, of a later entry when one replaced it. *)
        | _ ->
            List.filteri (fun m _ -> m >= i) values
            |> List.mapi (fun d v ->
                   let at = { Expr.node = Expr.Int (Int64.of_int (i + d)); ty = Nodes.Ty.I64 } in
                   let named = { Expr.node = Expr.Binary { op = Expr.Eq; left = local source; right = at }; ty = Nodes.Ty.I1 } in
                   let cond = { Expr.node = Expr.Binary { op = Expr.Mul; left = flag; right = named }; ty = Nodes.Ty.I1 } in
                   Stat.If { cond; body = [ push v ] })
      in
      { Expr.node = Expr.Make_list { list = made; body = List.concat (List.mapi (fun i (p, r) -> kept i p r) (List.combine pairs rows)) }; ty = ty st span t }
  (* Written straight into the call, or grouped again here as its keys
     convert: every entry is held and grouped here, and then only its kept
     entries are pushed. *)
  | T.Expr.Map_lit _, (T.Expr.By _ | T.Expr.Again _) -> (
      let lets, grouped = Lower_calls.captured w st ctx span ~into:(Hashtbl.create 4) lit in
      let read = entries w st ctx span grouped ~read t in
      match (Tst.Entries.grouping grouped, read.Expr.node) with
      | T.Expr.Grouped _, Expr.Make_list { list; body } -> { read with Expr.node = Expr.Make_list { list; body = lets @ body } }
      (* Default: a literal the checker groups is held and grouped by [Lower_calls.captured]. *)
      | _ -> Diagnostic.bug ~span "lowering could not group a map literal a reader takes")
  | T.Expr.Map_lit _, T.Expr.Ungrouped ->
      let made, push = new_list w st ctx span "entries" t in
      let entry part e = ((if part = read then [ push e ] else run part e), e) in
      let pushes = match Tst.Entries.fold_map entry lit with Some (stats, _) -> stats | None -> [] in
      { Expr.node = Expr.Make_list { list = made; body = pushes }; ty = ty st span t }
  (* Default: the checker gives this constructor only a map literal, so any other argument is a
     compiler bug and stops the build. *)
  | _ -> expected span "a map literal"

(* `==` over two literals of one concept type (operators.md §2.7), as
   lowering reads them through the parameters that name them: two numbers
   by value, folded; two strings by their text as written, folded when
   neither interpolates a value, and otherwise each joined in this scope
   from its fragments and the values it borrows, and compared in the
   runtime. *)
let equal_literal w st ctx span args : Expr.t =
  let bool b = { Expr.node = Expr.Bool b; ty = Nodes.Ty.I1 } in
  let handle node = { Expr.node; ty = Nodes.Ty.Handle } in
  let prim = Tst.Intrinsics.prim Tst.Intrinsic.String in
  let held value =
    let id = fresh st and label = fresh st and result = fresh st in
    let body = [ bind st ctx.scope span prim id value; Stat.assign result (handle (Expr.Local id)) ] in
    handle (Expr.Expand { label; body; result = Some result })
  in
  let joined pieces =
    let part = function
      | T.Expr.Fragment s -> handle (Expr.Text s)
      | T.Expr.Interpolation v -> w.borrow st ctx span v
    in
    match List.map part (List.filter (function T.Expr.Fragment "" -> false | _ -> true) pieces) with
    | [] -> handle (Expr.Text "")
    | first :: rest ->
        List.fold_left (fun l r -> held (handle (Expr.Runtime { fn = Runtime.Text_join; args = [ l; r ] }))) first rest
  in
  let values = List.filter_map (function T.Arg.Value v -> Some (literal_of ctx v) | T.Arg.Block _ -> None) args in
  match List.map (fun (v : T.Expr.t) -> v.T.Expr.node) values with
  | [ T.Expr.Integer_lit a; T.Expr.Integer_lit b ] | [ T.Expr.Decimal_lit a; T.Expr.Decimal_lit b ] ->
      bool (Tst.Intrinsics.canonical_digits a = Tst.Intrinsics.canonical_digits b)
  | [ T.Expr.Text_lit a; T.Expr.Text_lit b ] -> (
      match (text_of a, text_of b) with
      | Some a, Some b -> bool (String.equal a b)
      | _ -> primitive_op span Sst.Nodes.Operator.Eq Nodes.Ty.I1 (joined a) (joined b))
  (* Default: the checker calls `@concepts$equal` only on two literals of one concept type. *)
  | _ -> expected span "two literals of one concept type"

(* A local of type [ty] that names the slot [id]. *)
let slot_local st ctx span name ty id =
  let l = { T.Local.id = -id; name; ty; span } in
  Hashtbl.replace ctx.env l.T.Local.id (Type_layout.slot st ty id);
  { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty; span }

(* [index], the checker's conversion of a position to the type `make` takes
   it as (Supplied.position_index), applied to the position in the slot [i].
   The checker writes [index] as a lambda returning its parameter converted,
   so its body is expanded in place with the position as that parameter, and
   no function is lifted for it. *)
let position_as st ctx span (index : T.Expr.t) i =
  match index.T.Expr.node with
  | T.Expr.Lambda { params = [ p ]; body = { stats = [ { node = T.Stat.Return e; _ } ]; _ } } ->
      Hashtbl.replace ctx.env p.T.Local.id (Type_layout.slot st p.T.Local.ty i);
      e
  (* Default: only a lambda that returns its converted parameter is expanded in place; any
     other index is called. *)
  | _ ->
      (* Default: the index function checked as a verb, and any other type checked with an error,
         which lowering reads as [Error]. *)
      let ty = match Tty.strip_mode index.T.Expr.ty with Tty.Verb iv -> iv.Tty.ret | _ -> Tty.Error in
      let position = slot_local st ctx span "position" Tty.i64_primitive i in
      { T.Expr.node = T.Expr.Call_value { callee = index; args = [ T.Arg.Value position ]; handler = None }; ty; span }

(* An array of type [t] made by calling [make] once per position, in order
   (generics.md §8.4), each element moved into its place as [make] returns
   it. An array whose elements own nothing is built in the expansion's result
   slot, where the call's value is read. Any other is built in a slot this
   scope holds, which is zeroed so that its unfilled places own nothing; then
   the whole array moves out of the slot, which is spent. [args] gives [make]'s
   arguments for the position in the slot it is given, counted from 1, and
   [before] runs once, ahead of [make]. A [make] that is neither a variable
   nor a lambda written in place is run once too, before the first element.
   [constructor] names the caller for a diagnostic. *)
let made_in_order w st ctx span ~constructor ?(before = []) (make : T.Expr.t) ~args (t : Tty.t) : Expr.t =
  match (Types.array_of (Tty.strip_mode t), make.T.Expr.ty) with
  | Some (e, n), Tty.Verb fv ->
      let arr = ty st span t in
      let int k = { Expr.node = Expr.Int (Int64.of_int k); ty = Nodes.Ty.I64 } in
      let i = fresh st and made = fresh st in
      let label = fresh st and result = fresh st in
      let whole = layout st span t in
      let slot, reserve, finish =
        if owns st span t then
          let slot = fresh st in
          ( slot,
            [ Stat.Reserve { id = slot; scope = arena st ctx.scope; ty = arr; layout = whole } ],
            [ Stat.assign result { Expr.node = Expr.Take { address = ptr (Expr.Address slot); layout = whole }; ty = arr } ] )
        else (result, [], [])
      in
      let held, make =
        match make.T.Expr.node with
        | T.Expr.Var _ | T.Expr.Lambda _ -> ([], make)
        (* Default: only a variable and a written lambda stay in place; any other [make] is
           evaluated once into a local. *)
        | _ ->
            let f = fresh st in
            ([ Stat.Let { id = f; value = w.value_of st ctx make } ], slot_local st ctx span "make" make.T.Expr.ty f)
      in
      let call =
        w.expr st ctx
          {
            T.Expr.node =
              T.Expr.Call_value { callee = make; args = List.map (fun a -> T.Arg.Value a) (args i); handler = None };
            ty = fv.Tty.ret;
            span;
          }
      in
      let index = { Expr.node = Expr.Local i; ty = Nodes.Ty.I64 } in
      let at =
        ptr
          (Expr.Runtime
             {
               fn = Runtime.Array_at;
               args = [ ptr (Expr.Address slot); index; int n; int (stride st span e) ];
             })
      in
      let body =
        before @ held @ reserve
        @ [
          Stat.Repeat
            {
              count = int n;
              pass = Some i;
              body =
                [
                  Stat.Let { id = made; value = stored_ref ~slot:(ref_slot e) call };
                  Stat.Place
                    {
                      address = at;
                      value = { Expr.node = Expr.Local made; ty = (if ref_slot e then Nodes.Ty.Ref else call.Expr.ty) };
                      layout = layout st span e;
                    };
                ];
            };
        ]
        @ finish
      in
      { Expr.node = Expr.Expand { label; body; result = Some result }; ty = arr }
  (* Default: the checker gives these constructors only an array type and a function, so anything
     else is a compiler bug and stops the build. *)
  | _ -> wrong_arguments span constructor

(* `ArrayRef.fill(n, make, index)`: [make] takes each position. *)
let fill w st ctx span ~constructor make index t =
  made_in_order w st ctx span ~constructor make ~args:(fun i -> [ position_as st ctx span index i ]) t

(* `map(values, state, make, index)` of both arrays (generics.md §8.8): [make]
   takes each element of [values], its position when [index] converts one,
   and [state] when there is one. [values] and [state] are borrowed once,
   before the first element, as a call borrows its arguments, and each
   element is read as `values[position]`, so [make] borrows it in place. *)
let map w st ctx span ~constructor (values : T.Expr.t) state make index t =
  let borrowed name (a : T.Expr.t) =
    let l = { T.Local.id = -fresh st; name; ty = Tty.strip_mode a.T.Expr.ty; span } in
    let binds =
      Lower_calls.bind_value w st ctx span ~is_mut:false ~viewed:false
        (fun (p : T.Local.t) b -> Hashtbl.replace ctx.env p.T.Local.id b)
        l a
    in
    (binds, { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = l.T.Local.ty; span })
  in
  let lend_values, values = borrowed "values" values in
  let lend_state, state =
    match Option.map (borrowed "state") state with Some (binds, s) -> (binds, [ s ]) | None -> ([], [])
  in
  match Types.array_of values.T.Expr.ty with
  | Some (element, _) ->
      let args i =
        let position = slot_local st ctx span "position" Tty.i64_primitive i in
        let read =
          T.Expr.Subscript { target = values; impl = Lower_calls.(intrinsic_ref (Lazy.force array_subscript)); args = [ position ] }
        in
        ({ T.Expr.node = read; ty = element; span } :: Option.to_list (Option.map (fun x -> position_as st ctx span x i) index))
        @ state
      in
      made_in_order w st ctx span ~constructor ~before:(lend_values @ lend_state) make ~args t
  | None -> wrong_arguments span constructor

(* A string concept's text with values interpolated into it (types.md §2.7,
   §2.8): its fragments and values joined in written order, into a new
   string that owns its bytes. *)
let text w st ctx span (lit : T.Expr.t) : Expr.t =
  let prim = Tst.Intrinsics.prim Tst.Intrinsic.String in
  let handle node = { Expr.node; ty = Nodes.Ty.Handle } in
  match lit.T.Expr.node with
  | T.Expr.Text_lit pieces -> (
      match List.filter (function T.Expr.Fragment "" -> false | _ -> true) pieces with
      | [ T.Expr.Interpolation v ] -> w.moved st ctx span prim v
      | pieces ->
          let part = function
            | T.Expr.Fragment s -> handle (Expr.Text s)
            | T.Expr.Interpolation v -> w.borrow st ctx span v
          in
          let parts = List.map part pieces in
          (* Each join but the last makes a string that only the next join
             reads, so this scope holds the string, and the scope's drain
             returns its bytes. *)
          let held value =
            let id = fresh st and label = fresh st and result = fresh st in
            let body = [ bind st ctx.scope span prim id value; Stat.assign result (handle (Expr.Local id)) ] in
            handle (Expr.Expand { label; body; result = Some result })
          in
          let rec join l = function
            | [] -> l
            | r :: rest ->
                let joined = handle (Expr.Runtime { fn = Runtime.Text_join; args = [ l; r ] }) in
                join (if rest = [] then joined else held joined) rest
          in
          join (List.hd parts) (List.tl parts))
  (* Default: the checker gives this constructor only a string literal, so any other argument is a
     compiler bug and stops the build. *)
  | _ -> expected span "a string literal"

(* What [spelling] moves as
   bytes: a value that names no memory outside its own bytes; a list of such
   values, of whatever type its package wraps the list in; or a struct of
   both. A string, a list inside an element, a reference or a box is an
   address, which is not valid in another buffer. *)
type part =
  | Plain
  (* A list, with the bytes from one element to the next and an element's
     layout. *)
  | Listed of int * Nodes.Ty.t
  (* A struct that holds a list: its members in its layout's order. *)
  | Members of part list

type stored = Whole of int | Elements of int * Nodes.Ty.t | Several of part list

let stored st span spelling (t : Tty.t) =
  let plain t = not (Nodes.Ty.holds_address (ty st span t)) in
  let rec part t =
    let t = Tty.strip_mode t in
    match Types.element t with
    (* A byte set and a `ListRef` are laid out as a list too, but the runtime
       builds the tables in a byte set, and a `ListRef` is a reference (spec
       kernels.md §4.1). *)
    | Some _ when not (Tst.Ty.is_prim Ti.List t) -> None
    | Some e -> if plain e then Some (Listed (max 1 (stride st span e), ty st span e)) else None
    | None when plain t -> Some Plain
    | None -> (
        match Types.definition st.types t with
        | Some (Types.Struct ms) when not (Types.is_reference st.types t) -> (
            let parts = List.map (fun (_, m) -> if Types.boxed st.types t m then None else part m) (placed_members st t ms) in
            match parts with
            | [ only ] when Types.collapsed st.types t -> only
            | _ -> if List.mem None parts then None else Some (Members (List.map Option.get parts)))
        | Some (Types.Distinct u) -> part u
        (* Default: a type of any other definition that holds an address holds no list that a
           member names. *)
        | _ -> None)
  in
  match part t with
  | Some Plain -> Whole (fst (Nodes.Ty.size_align (ty st span (Tty.strip_mode t))))
  | Some (Listed (size, element)) -> Elements (size, element)
  | Some (Members parts) -> Several parts
  | None ->
      refuse span
        (Printf.sprintf
           "`%s` moves only a value that holds no address, a list of such values, or a struct of these, and `%s` holds a string, a byte set, \
            a list inside a list or a variant, a reference or a boxed member"
           spelling (Tty.to_string t))

let int64 node = { Expr.node; ty = Nodes.Ty.I64 }
let int_ k = int64 (Expr.Int (Int64.of_int k))

(* A list's handle over [count] elements that begin at [items], which owns
   nothing: another value's storage holds them. *)
let view items (count : Expr.t) =
  let handle = Nodes.Ty.list_handle () in
  (* Default: only [Handle16] counts in 32 bits; the other handle holds the count as it is. *)
  let word = match handle with Nodes.Ty.Handle16 -> { Expr.node = Expr.Convert count; ty = Nodes.Ty.I32 } | _ -> count in
  { Expr.node = Expr.Record [ (0, items); (1, word); (2, word) ]; ty = handle }

(* The count of the handle [h], as an `i64`. *)
let count_of (h : Expr.t) =
  match h.Expr.ty with
  | Nodes.Ty.Handle16 ->
      int64 (Expr.Convert { Expr.node = Expr.Member { value = h; index = 1 }; ty = Nodes.Ty.I32 })
  (* Default: only [Handle16] counts in 32 bits; the other handle holds the count as it is. *)
  | _ -> int64 (Expr.Member { value = h; index = 1 })

let items_of h = ptr (Expr.Member { value = h; index = 0 })

(* `@primitives$String.kernel(make)`, and `mapKernel(make)` with [each]: the
   call that [Kernel.Program] replaces by the shader's text. Its arguments
   are whether [make] takes a position (1) or not (0), [make], the conversion
   of a position when it takes one, and the bytes from one result to the
   next. Two numbers follow for each other argument of [make], a code and a
   size: a value (0) and its size, a list (1) and the bytes from one element
   to the next, a struct that holds lists (2) and 0, or the element that
   `mapKernel` passes (3) and the bytes to the next. *)
let kernel w st ctx span spelling ~each (make : T.Expr.t) (index : T.Expr.t option) : Expr.t =
  match Tty.strip_mode make.T.Expr.ty with
  | Tty.Verb { params; ret; _ } ->
      let single what t =
        match stored st span spelling t with
        | Whole _ -> max 1 (stride st span t)
        | Elements _ | Several _ -> refuse span (Printf.sprintf "`%s` %s, and `%s` holds a list" spelling what (Tty.to_string t))
      in
      let result = single "makes one value without lists for each call" ret in
      let element, params =
        match params with
        | t :: rest when each -> ([ int_ 3; int_ (single "passes one element without lists to each call" t) ], rest)
        | _ -> ([], params)
      in
      let given = if index = None then params else List.tl params in
      let input t =
        match stored st span spelling t with
        | Whole size -> [ int_ 0; int_ size ]
        | Elements (size, _) -> [ int_ 1; int_ size ]
        | Several _ -> [ int_ 2; int_ 0 ]
      in
      let make = w.value_of st ctx make in
      let functions = match index with None -> [ int_ 0; make ] | Some i -> [ int_ 1; make; w.value_of st ctx i ] in
      let args = functions @ (int_ result :: element) @ List.concat_map input given in
      { Expr.node = Expr.Call { fn = Nodes.kernel_call; args }; ty = Nodes.Ty.Handle }
  (* Default: the signature takes a function there, so any other type is a compiler bug and stops the build. *)
  | _ -> expected span "a function value"

let arithmetic op left right = int64 (Expr.Binary { op; left; right })
let plus = arithmetic Expr.Add
let times = arithmetic Expr.Mul

(* [n] bytes and the rest of their last word of 4. *)
let whole_words n = times (arithmetic Expr.Div (plus n (int_ 3)) (int_ 4)) (int_ 4)

(* [count] elements of [stride] bytes, from the address [items], added to the
   list [list]. The room is made first, since it stops the program at more
   elements than a list's handle counts, before [view] narrows [count]. *)
let append st ~list items ~count ~stride =
  let from = fresh st in
  let run fn args = Stat.Eval { Expr.node = Expr.Runtime { fn; args }; ty = Nodes.Ty.Void } in
  [
    run Runtime.List_room [ ptr (Expr.Address list); int_ stride; count ];
    Stat.Let { id = from; value = view items count };
    run Runtime.List_append [ ptr (Expr.Address list); ptr (Expr.Address from); int_ 1; count; int_ stride ];
  ]

(* The pieces of the bytes of [held], a struct that holds lists: its header
   ([Nodes.crossing_header]), then each list's elements, and a last word of
   zeros, so that an empty list too starts inside the bytes. Each piece is the
   address of its first byte and its size, and starts at a multiple of 4 bytes
   ([Runtime.Text_pieces]). Gives the statements to run first, the pieces, the
   header's layout, and each list's first byte, count, stride and element. *)
let several_pieces st parts (held : Expr.t) =
  let local id = int64 (Expr.Local id) in
  let lists = ref [] in
  let rec members part (e : Expr.t) =
    match part with
    | Plain -> [ e ]
    | Listed (size, element) ->
        let at = fresh st and n = fresh st in
        lists := (at, n, size, element, e) :: !lists;
        [ local at; local n ]
    | Members parts ->
        let member i part ty = members part { Expr.node = Expr.Member { value = e; index = i }; ty } in
        List.concat (List.mapi (fun i (p, t) -> member i p t) (List.combine parts (Nodes.Ty.members e.Expr.ty)))
  in
  let header_ty = Nodes.crossing_header held.Expr.ty in
  let header = { Expr.node = Expr.Record (List.mapi (fun i e -> (i, e)) (members (Members parts) held)); ty = header_ty } in
  let size = fst (Nodes.Ty.size_align header_ty) in
  let lists = List.rev !lists in
  let elements n size = times (local n) (int_ size) in
  let place (next, lets) (at, n, size, _, e) =
    let lets = Stat.Let { id = n; value = count_of e } :: Stat.Let { id = at; value = next } :: lets in
    (plus (local at) (whole_words (elements n size)), lets)
  in
  let _, lets = List.fold_left place (int_ ((size + 3) / 4 * 4), []) lists in
  let first = fresh st and zeros = fresh st in
  ( List.rev lets @ [ Stat.Let { id = first; value = header }; Stat.Let { id = zeros; value = int_ 0 } ],
    ((ptr (Expr.Address first), int_ size) :: List.map (fun (_, n, size, _, e) -> (items_of e, elements n size)) lists)
    @ [ (ptr (Expr.Address zeros), int_ 4) ],
    header_ty,
    List.map (fun (at, n, size, element, _) -> (local at, local n, size, element)) lists )

(* Stops the program at bytes that hold no value (spec kernels.md §4.2). *)
let bad_bytes = Stat.Eval { Expr.node = Expr.Runtime { fn = Runtime.Bad_bytes; args = [] }; ty = Nodes.Ty.Void }

(* Whether [n] is less than [low] or more than [high]. *)
let outside n low high =
  let flag op left right = { Expr.node = Expr.Binary { op; left; right }; ty = Nodes.Ty.I1 } in
  flag Expr.Add (flag Expr.Less n low) (flag Expr.Less high n)

(* The statements [step] gives for each of [count] values, [stride] bytes apart
   from the byte [start], or none when [step] gives none. The loop is a
   [While], because codegen marks a [Repeat] of a small constant count for
   LLVM to unroll whole, and LLVM warns when it cannot unroll the loop, as it
   cannot here. *)
let each_value st start ~count ~stride step =
  let passed = fresh st in
  let before = int64 (Expr.Local passed) in
  match step (plus start (times before (int_ stride))) with
  | [] -> []
  | body ->
      let cond = { Expr.node = Expr.Binary { op = Expr.Less; left = before; right = count }; ty = Nodes.Ty.I1 } in
      [ Stat.Let { id = passed; value = int_ 0 }; Stat.While { cond; body = body @ [ Stat.assign passed (plus before (int_ 1)) ] } ]

(* The byte [k] bytes after the byte [start]. *)
let after start k = if k = 0 then start else plus start (int_ k)

let equal left right = { Expr.node = Expr.Binary { op = Expr.Eq; left; right }; ty = Nodes.Ty.I1 }

(* The statements that stop the program unless a value of the layout [t]
   starts at the byte [start] of those [byte_at] gives the addresses of (spec
   kernels.md §4.2). A flag is 0 or 1. A sum's tag names one of its cases, and
   only that case's payload is checked. A sum whose cases but one are unused
   values of a byte of that one's payload has no tag, so any other value of
   the byte is that payload's to check. *)
let rec checked st byte_at start (t : Nodes.Ty.t) =
  let module Ty = Nodes.Ty in
  let from = after start in
  let number k ty = int64 (Expr.Convert { Expr.node = Expr.Deref (byte_at (from k)); ty }) in
  (* The tag or flag [ty] at [start], one of [count] numbers from 0. *)
  let counted ty count =
    let id = fresh st in
    let n = int64 (Expr.Local id) in
    (n, [ Stat.Let { id; value = number 0 ty }; Stat.If { cond = outside n (int_ 0) (int_ (count - 1)); body = [ bad_bytes ] } ])
  in
  let tagged ty ts =
    let tag, first = counted ty (List.length ts) in
    let payload i p =
      match checked st byte_at (from (Ty.payload_at t)) p with
      | [] -> []
      | body -> [ Stat.If { cond = equal tag (int_ i); body } ]
    in
    first @ List.concat (List.mapi payload ts)
  in
  match t with
  | Ty.I1 -> snd (counted Ty.I8 2)
  | Ty.Struct ts | Ty.Packed (Ty.Struct ts) -> List.concat (List.map2 (fun k m -> checked st byte_at (from k) m) (Ty.member_offsets t) ts)
  | Ty.Array (e, n) ->
      let size, align = Ty.size_align e in
      each_checked st byte_at start e ~count:(int_ n) ~stride:(Ty.round_up size align)
  | Ty.Packed (Ty.Sum ts) -> tagged Ty.I8 ts
  | Ty.Sum ts -> (
      match Ty.byte_niche ts with
      | None -> tagged Ty.I32 ts
      | Some { Ty.case; at; first; count; _ } ->
          let id = fresh st in
          let body = checked st byte_at start (List.nth ts case) in
          let own = outside (int64 (Expr.Local id)) (int_ first) (int_ (first + count - 1)) in
          [ Stat.Let { id; value = number at Ty.I8 }; Stat.If { cond = own; body } ])
  | Ty.Packed t -> checked st byte_at start t
  | Ty.Void | Ty.I8 | Ty.I32 | Ty.I64 | Ty.F32 | Ty.F64 -> []
  | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32 -> Diagnostic.bug "lowering: an address among a value's bytes"

(* [checked] for each of [count] values of [t], [stride] bytes apart. *)
and each_checked st byte_at start t ~count ~stride = each_value st start ~count ~stride (fun at -> checked st byte_at at t)

(* The statements that write zeros over the bytes of a value of the layout
   [t] that hold no part of it: those beside a sum's shorter payload, and
   those that align a member. The value starts at the byte [start] of those
   [byte_at] gives the addresses of. Such a byte holds whatever was in memory
   before, which a program must not hand on with the value. *)
let rec cleared st byte_at start (t : Nodes.Ty.t) =
  let module Ty = Nodes.Ty in
  let from = after start in
  (* The bytes from [first] up to [last]. *)
  let zeros first last =
    if last <= first then []
    else [ Stat.Eval { Expr.node = Expr.Runtime { fn = Runtime.Clear; args = [ byte_at (from first); int_ (last - first) ] }; ty = Ty.Void } ]
  in
  let size t = fst (Ty.size_align t) in
  let number k ty = int64 (Expr.Convert { Expr.node = Expr.Deref (byte_at (from k)); ty }) in
  let tagged ty ts =
    let tag = fresh st and payload = Ty.payload_at t in
    let case i p =
      match zeros (payload + size p) (size t) @ cleared st byte_at (from payload) p with
      | [] -> []
      | body -> [ Stat.If { cond = equal (int64 (Expr.Local tag)) (int_ i); body } ]
    in
    let cases = List.concat (List.mapi case ts) in
    zeros (size ty) (min payload (size t)) @ if cases = [] then [] else Stat.Let { id = tag; value = number 0 ty } :: cases
  in
  match t with
  | Ty.Struct ts | Ty.Packed (Ty.Struct ts) ->
      let member (last, body) k m = (k + size m, body @ zeros last k @ cleared st byte_at (from k) m) in
      let last, body = List.fold_left2 member (0, []) (Ty.member_offsets t) ts in
      body @ zeros last (size t)
  | Ty.Array (e, n) ->
      let size, align = Ty.size_align e in
      each_cleared st byte_at start e ~count:(int_ n) ~stride:(Ty.round_up size align)
  | Ty.Packed (Ty.Sum ts) -> tagged Ty.I8 ts
  | Ty.Sum ts -> (
      match Ty.byte_niche ts with
      | None -> tagged Ty.I32 ts
      (* Another case than the payload's is one value of the byte [at], and no
         other byte holds a part of it. *)
      | Some { Ty.case; at; first; count; _ } -> (
          let id = fresh st in
          let held = int64 (Expr.Local id) in
          let own = outside held (int_ first) (int_ (first + count - 1)) in
          let less left right = { Expr.node = Expr.Binary { op = Expr.Less; left; right }; ty = Ty.I1 } in
          let only cond = function [] -> [] | body -> [ Stat.If { cond; body } ] in
          let unused body = only (less (int_ (first - 1)) held) (only (less held (int_ (first + count))) body) in
          match only own (cleared st byte_at start (List.nth ts case)) @ unused (zeros 0 at @ zeros (at + 1) (size t)) with [] -> [] | body -> Stat.Let { id; value = number at Ty.I8 } :: body))
  | Ty.Packed t -> cleared st byte_at start t
  | Ty.Void | Ty.I1 | Ty.I8 | Ty.I32 | Ty.I64 | Ty.F32 | Ty.F64 -> []
  | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32 -> Diagnostic.bug "lowering: an address among a value's bytes"

(* [cleared] for each of [count] values of [t], [stride] bytes apart, and the
   bytes between them: an element without bytes still takes one. *)
and each_cleared st byte_at start t ~count ~stride =
  each_value st start ~count ~stride (fun at ->
      let size = fst (Nodes.Ty.size_align t) in
      let between =
        if stride <= size then []
        else [ Stat.Eval { Expr.node = Expr.Runtime { fn = Runtime.Clear; args = [ byte_at (after at size); int_ (stride - size) ] }; ty = Nodes.Ty.Void } ]
      in
      cleared st byte_at at t @ between)

(* `@primitives$toBytes(value)`: a string of the bytes the value, or each of
   the list's elements, is stored in, or of [several_pieces], with zeros in the
   bytes that hold no part of the value ([cleared]). The sizes are
   64 bits wide, as a string's length is: a list's handle, whose count is 32
   bits wide ([view]), cannot count the bytes of every list. *)
let to_bytes w st ctx span spelling (value : T.Expr.t) : Expr.t =
  let v = fresh st and table = fresh st and result = fresh st in
  let lent = w.borrow st ctx span value in
  let held = { Expr.node = Expr.Local v; ty = lent.Expr.ty } in
  let text = { Expr.node = Expr.Local result; ty = Nodes.Ty.Handle } in
  let byte_at start =
    ptr (Expr.Runtime { fn = Runtime.Array_at; args = [ items_of text; plus start (int_ 1); count_of text; int_ 1 ] })
  in
  let first, pieces, zeroed =
    match stored st span spelling value.T.Expr.ty with
    | Whole size -> ([], [ (ptr (Expr.Address v), int_ size) ], cleared st byte_at (int_ 0) held.Expr.ty)
    | Elements (size, element) ->
        let count = count_of held in
        ([], [ (items_of held, times count (int_ size)) ], each_cleared st byte_at (int_ 0) element ~count ~stride:size)
    | Several parts ->
        let first, pieces, header, lists = several_pieces st parts held in
        let list (at, count, stride, element) = each_cleared st byte_at at element ~count ~stride in
        (first, pieces, cleared st byte_at (int_ 0) header @ List.concat_map list lists)
  in
  let row = List.concat_map (fun (at, size) -> [ at; size ]) pieces in
  let listed = { Expr.node = Expr.Record (List.mapi (fun i e -> (i, e)) row); ty = Nodes.Ty.Struct (List.map (fun (e : Expr.t) -> e.Expr.ty) row) } in
  let args = [ ptr (Expr.Address table); int_ (List.length pieces) ] in
  let made = { Expr.node = Expr.Runtime { fn = Runtime.Text_pieces; args }; ty = Nodes.Ty.Handle } in
  let body = (Stat.Let { id = v; value = lent } :: first) @ [ Stat.Let { id = table; value = listed }; Stat.assign result made ] @ zeroed in
  { Expr.node = Expr.Expand { label = fresh st; body; result = Some result }; ty = Nodes.Ty.Handle }

(* `@primitives$fromBytes(T, bytes)`: the value, or the list, that the
   string's bytes hold. A list leaves out bytes past its last whole element,
   and a value reads the first element of the bytes, so too few of them stop
   the program as an index out of range does. That test runs first, then
   [checked], and only then does anything read the bytes as a value. *)
let from_bytes w st ctx span spelling (bytes : T.Expr.t) (t : Tty.t) : Expr.t =
  let text = w.borrow st ctx span bytes in
  let b = fresh st in
  let held = { Expr.node = Expr.Local b; ty = text.Expr.ty } in
  let hold = Stat.Let { id = b; value = text } in
  let whole size = arithmetic Expr.Div (count_of held) (int_ size) in
  let at index count stride = ptr (Expr.Runtime { fn = Runtime.Array_at; args = [ items_of held; index; count; int_ stride ] }) in
  let byte_at start = at (plus start (int_ 1)) (count_of held) 1 in
  let filled first (value : Expr.t) =
    let result = fresh st in
    { Expr.node = Expr.Expand { label = fresh st; body = first @ [ Stat.assign result value ]; result = Some result }; ty = value.Expr.ty }
  in
  match stored st span spelling t with
  (* A value without bytes is read from none, and `Unit` has no value to store. *)
  | Whole 0 when ty st span t = Nodes.Ty.Void ->
      { Expr.node = Expr.Expand { label = fresh st; body = [ hold ]; result = None }; ty = Nodes.Ty.Void }
  | Whole 0 -> filled [ hold ] { Expr.node = Expr.Deref (items_of held); ty = ty st span t }
  | Whole size ->
      let lowered = ty st span t and first = fresh st in
      filled
        (hold :: Stat.Let { id = first; value = at (int_ 1) (whole size) size } :: checked st byte_at (int_ 0) lowered)
        { Expr.node = Expr.Deref (ptr (Expr.Local first)); ty = lowered }
  | Elements (size, element) ->
      let n = fresh st and list = fresh st in
      let count = int64 (Expr.Local n) in
      let body =
        (hold :: Stat.Let { id = n; value = whole size } :: each_checked st byte_at (int_ 0) element ~count ~stride:size)
        @ append st ~list (items_of held) ~count ~stride:size
      in
      { Expr.node = Expr.Make_list { list; body }; ty = Nodes.Ty.list_handle () }
  | Several parts ->
      let lowered = ty st span t in
      let header = Nodes.crossing_header lowered in
      let size = fst (Nodes.Ty.size_align header) in
      let first = fresh st and left = ref (List.mapi (fun i k -> (i, k)) (Nodes.Ty.member_offsets header)) in
      (* The header's next member, and the byte it starts at. *)
      let next ty =
        match !left with
        | (i, start) :: rest ->
            left := rest;
            let base = ptr (Expr.Local first) in
            ({ Expr.node = Expr.Deref (ptr (Expr.Offset { base; within = header; path = [ i ] })); ty }, int_ start)
        | [] -> Diagnostic.bug ~span "lowering: a header without a member"
      in
      let member ty = fst (next ty) in
      let listed size element =
        let start = fresh st and n = fresh st and items = fresh st and list = fresh st in
        let start_value = member Nodes.Ty.I64 in
        let count_value = member Nodes.Ty.I64 in
        let start_ = int64 (Expr.Local start) and count = int64 (Expr.Local n) in
        let first_item = ptr (Expr.Local items) in
        (* The elements that fit after [start]. *)
        let most = arithmetic Expr.Div (plus (count_of held) (times start_ (int_ (-1)))) (int_ size) in
        let body =
          [
            Stat.Let { id = start; value = start_value };
            Stat.Let { id = n; value = count_value };
            Stat.Let { id = items; value = byte_at start_ };
            Stat.If { cond = outside count (int_ 0) most; body = [ bad_bytes ] };
          ]
          @ each_checked st byte_at start_ element ~count ~stride:size
          @ append st ~list first_item ~count ~stride:size
        in
        { Expr.node = Expr.Make_list { list; body }; ty = Nodes.Ty.list_handle () }
      in
      let rec value part ty =
        match part with
        | Plain -> (
            let read, start = next ty in
            match checked st byte_at start ty with [] -> read | checks -> filled checks read)
        | Listed (size, element) -> listed size element
        | Members parts ->
            let members = List.mapi (fun i (p, t) -> (i, value p t)) (List.combine parts (Nodes.Ty.members ty)) in
            { Expr.node = Expr.Record members; ty }
      in
      filled [ hold; Stat.Let { id = first; value = at (int_ 1) (whole size) size } ] (value (Members parts) lowered)

(* A storage primitive's constructor: `Unit` has no storage, a list starts
   empty, and the other primitives embed their literal. An array's literal
   is its elements, each a value moved into its place, in the order
   written. *)
let primitive w st ctx span (s : S.t) args (t : Tty.t) : Expr.t =
  let r =
    match s.S.owner with
    | S.Intrinsic r -> r
    | S.Declared _ -> Diagnostic.bug ~span "lowering: a declared verb built as a primitive"
  in
  let spelling = r.Ti.spelling in
  (* `ListRef.refs`, `ArrayRef.roaming` and the other named constructors of
     a literal. *)
  let named = match s.S.kind with S.Constructor { member = Some _; _ } -> true | _ -> false in
  let c =
    match r.Ti.lowering with
    | Ti.Construct c -> c
    | Ti.Operation _ | Ti.Math _ | Ti.Control _ | Ti.Runtime_call _ | Ti.Pool _ | Ti.Subscript | Ti.Negate_literal
    | Ti.Equal_literal
    | Ti.Stand_in ->
        Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` built as a primitive" spelling)
  in
  let literal_type (v : T.Expr.t) =
    (* Default: only an array or mixed literal concept is a literal type; any other type is not. *)
    match v.T.Expr.ty with Tty.Concept (Tty.Array_lit _ | Tty.Mixed_lit _) -> true | _ -> false
  in
  match (c, args) with
  | Ti.New_pool, _ -> (
      match Lower_workers.construct w st ctx span `New_pool args t with
      | Some e -> e
      | None -> wrong_arguments span spelling)
  | Ti.Every, _ -> (
      match Lower_workers.construct w st ctx span `Every args t with
      | Some e -> e
      | None -> wrong_arguments span spelling)
  | Ti.Unit_value, [] -> { Expr.node = Expr.Unit; ty = Nodes.Ty.Void }
  | Ti.List_literal, [ T.Arg.Value v ] when named || literal_type v -> listed w st ctx span spelling v t
  (* A new list is empty, and owns no block until its first `push`. A
     literal's list whose argument is no longer a literal's type, which
     lowering never builds, is one too. *)
  | (Ti.New_list | Ti.List_literal), [ _ ] ->
      { Expr.node = Expr.Runtime { fn = Runtime.List_new; args = [] }; ty = Nodes.Ty.list_handle () }
  | Ti.Fill, [ _; T.Arg.Value make; T.Arg.Value index ] -> fill w st ctx span ~constructor:spelling make index t
  | Ti.Map { indexed; stateful }, T.Arg.Value values :: rest -> (
      let map = map w st ctx span ~constructor:spelling values in
      match (stateful, indexed, rest) with
      | false, false, [ T.Arg.Value make ] -> map None make None t
      | false, true, [ T.Arg.Value make; T.Arg.Value index ] -> map None make (Some index) t
      | true, false, [ T.Arg.Value state; T.Arg.Value make ] -> map (Some state) make None t
      | true, true, [ T.Arg.Value state; T.Arg.Value make; T.Arg.Value index ] -> map (Some state) make (Some index) t
      (* Default: the row's flags fix the arguments the checker passes, so any others are a
         compiler bug and stop the build. *)
      | _ -> wrong_arguments span spelling)
  | Ti.Kernel, [ T.Arg.Value make; T.Arg.Value index ] -> kernel w st ctx span spelling ~each:false make (Some index)
  | Ti.Map_kernel { indexed; stateful }, _ -> (
      (* The state's type comes first and takes no part in the call. *)
      match (indexed, if stateful && args <> [] then List.tl args else args) with
      | false, [ T.Arg.Value make ] -> kernel w st ctx span spelling ~each:true make None
      | true, [ T.Arg.Value make; T.Arg.Value index ] -> kernel w st ctx span spelling ~each:true make (Some index)
      (* Default: the row's flags fix the arguments the checker passes, so any others are a
         compiler bug and stop the build. *)
      | _ -> wrong_arguments span spelling)
  | Ti.To_bytes, [ T.Arg.Value value ] -> to_bytes w st ctx span spelling value
  | Ti.From_bytes, [ _; T.Arg.Value bytes ] -> from_bytes w st ctx span spelling bytes t
  | Ti.Keys, [ T.Arg.Value v ] -> entries w st ctx span v ~read:T.Part.Keys t
  | Ti.Values, [ T.Arg.Value v ] -> entries w st ctx span v ~read:T.Part.Values t
  | Ti.Array_literal, [ T.Arg.Value v ] -> (
      let lit = literal_of ctx v in
      match (lit.T.Expr.node, Types.array_of (Tty.strip_mode t)) with
      | T.Expr.Array_lit _, Some (e, n) when List.length (Tst.Entries.entries lit) = n ->
          let values = List.map snd (Tst.Entries.entries lit) in
          let element i v = (i, stored_ref ~slot:(ref_slot e) (w.moved st ctx span e v)) in
          { Expr.node = Expr.Record (List.mapi element values); ty = ty st span t }
      (* A spawned call's literal, made into its array where it was spawned
         (specialized). *)
      | T.Expr.Var (T.Name_ref.Local l), Some _ -> (
          let lowered = ty st span t in
          let value =
            match lookup ctx span l with
            | Slot id -> { Expr.node = Expr.Local id; ty = lowered }
            | Pointer id -> deref id lowered
            | _ -> expected span "an array literal"
          in
          if owns st span t then
            { value with Expr.node = Expr.Copy { value; layout = layout st span t } }
          else value)
      (* Default: the checker gives this constructor an array literal of the array's length, so
         anything else is a compiler bug and stops the build. *)
      | _ -> expected span "an array literal of the array's length")
  (* A scalar formatted as text. The runtime returns a String handle that
     owns the bytes it formats. *)
  | Ti.Text_of_scalar, [ T.Arg.Value v ] when Types.scalar v.T.Expr.ty ->
      let value = w.expr st ctx v in
      let fn =
        match value.Expr.ty with
        | Nodes.Ty.I32 -> Runtime.Text_i32
        | Nodes.Ty.I64 -> Runtime.Text_i64
        | Nodes.Ty.F32 -> Runtime.Text_f32
        | Nodes.Ty.F64 -> Runtime.Text_f64
        (* Default: only a scalar reaches String's scalar constructor, so any other type is a
           compiler bug and stops the build. *)
        | _ -> Diagnostic.bug ~span "lowering: a non-scalar reached String's scalar constructor"
      in
      { Expr.node = Expr.Runtime { fn; args = [ value ] }; ty = Nodes.Ty.Handle }
  (* A scalar from another scalar (types.md §2.7): the plain constructors
     widen, and the named constructors wrap, truncate or round. *)
  | (Ti.Scalar _ | Ti.Convert | Ti.Text_literal _), [ T.Arg.Value v ] when Types.scalar v.T.Expr.ty ->
      { Expr.node = Expr.Convert (w.expr st ctx v); ty = ty st span t }
  | Ti.Text_literal { escaped = false }, [ T.Arg.Value v ] when interpolates (literal_of ctx v) ->
      text w st ctx span (literal_of ctx v)
  | Ti.Text_literal { escaped = true }, [ T.Arg.Value v ] when interpolates (literal_of ctx v) -> (
      let lit = literal_of ctx v in
      match lit.T.Expr.node with
      | T.Expr.Text_lit pieces ->
          text w st ctx span { lit with T.Expr.node = T.Expr.Text_lit (escape_pieces pieces) }
      (* Default: the checker gives this constructor only a string literal, so any other argument is
         a compiler bug and stops the build. *)
      | _ -> expected span "a string literal")
  | (Ti.Scalar _ | Ti.Text_literal _), [ T.Arg.Value v ] -> literal ctx span r c v
  | ( ( Ti.Unit_value | Ti.List_literal | Ti.New_list | Ti.Fill | Ti.Map _ | Ti.Kernel | Ti.To_bytes | Ti.From_bytes
      | Ti.Keys | Ti.Values | Ti.Array_literal
      | Ti.Text_of_scalar | Ti.Scalar _ | Ti.Convert | Ti.Text_literal _ ),
      _ ) ->
      wrong_arguments span spelling

(* A struct built member by member, in the order the members were written. A
   struct with a single member is that member, and an empty struct is no
   value (low-L5). *)
let record w st ctx span t (fields : T.Field_value.t list) =
  let lowered = ty st span t in
  let value (f : T.Field_value.t) =
    member w st ctx span t (field_type st span t f.T.Field_value.slot) f.T.Field_value.value
  in
  let members fields =
    List.map (fun (f : T.Field_value.t) -> (member_index st t f.T.Field_value.slot, value f)) fields
  in
  match (lowered, fields) with
  | Nodes.Ty.Void, [] -> { Expr.node = Expr.Unit; ty = Nodes.Ty.Void }
  | (Nodes.Ty.Struct ms | Nodes.Ty.Packed (Nodes.Ty.Struct ms)), _ when List.length ms = List.length fields ->
      { Expr.node = Expr.Record (members fields); ty = lowered }
  | _, [ f ] when Types.collapsed st.types t -> { (value f) with ty = lowered }
  (* Default: only a record type with a value for every member, or a collapsed one, is built here;
     anything else is a compiler bug and stops the build. *)
  | _ -> expected span "a value for every member"

(* One entry of a field constructor called out of slot order: the lets that
   hold the entry's value as it runs, and the value passed in its slot. A
   literal for a constructor expanded where it is called (low-L11) is passed
   unchanged, with its leaves captured in its turn (Capture.walk). *)
let store_entry w st ctx span v ~out (slot, (e : T.Expr.t)) =
  let p = param_at span v slot in
  match Capture.classify ctx span p (T.Arg.Value e) with
  (* An array literal of stored elements is captured as any other literal
     is: the expansion makes its array from the slots (Lower_calls.bind_argument). *)
  | Capture.Array _ | Capture.Held _ | Capture.Written _ | Capture.Block ->
      let lets, lit = Lower_calls.captured w st ctx span ~into:ctx.env (literal_of ctx e) in
      (slot, lets, `Arg (T.Arg.Value (if lets = [] then e else lit)))
  | Capture.Value _ ->
      let held, passed, read = Lower_calls.held_value w st ctx span v p e in
      (slot, [ held ], if out then `Arg (T.Arg.Value read) else `Value passed)

(* Each value is held as the constructor takes it, in the order it runs,
   and passed in its slot. A held value reaches an expanded constructor
   through a local of its own (Lower_calls.held_value). *)
let construct_reordered w st ctx span v given handler ret =
  let in_slots = List.sort (fun (a, _) (b, _) -> compare a b) given in
  let out =
    Lower_calls.writes_out w st ctx span v (List.map (fun (_, e) -> T.Arg.Value e) in_slots)
  in
  let stored = List.map (store_entry w st ctx span v ~out) given in
  let lets = List.concat_map (fun (_, l, _) -> l) stored in
  let in_slot slot = List.find_map (fun (s, _, a) -> if s = slot then Some a else None) stored in
  let slots =
    List.init (List.length given) (fun slot ->
        match in_slot slot with
        | Some a -> a
        | None -> Diagnostic.bug ~span (Printf.sprintf "lowering: argument slot %d is empty" slot))
  in
  let value =
    if out then
      let arg = function
        | `Arg a -> a
        | `Value _ -> Diagnostic.bug ~span "lowering expected an argument"
      in
      Lower_calls.expand w st ctx span v (List.map arg slots) handler ret
    else
      let value = function
        | `Value a -> a
        | `Arg _ -> Diagnostic.bug ~span "lowering expected a value"
      in
      Lower_calls.invoke w st ctx span v (List.map value slots) handler
  in
  let label = fresh st in
  if value.Expr.ty = Nodes.Ty.Void then
    let body = lets @ [ Stat.Eval value ] in
    { Expr.node = Expr.Expand { label; body; result = None }; ty = value.Expr.ty }
  else
    let result = fresh st in
    let body = lets @ [ Stat.assign result value ] in
    { Expr.node = Expr.Expand { label; body; result = Some result }; ty = value.Expr.ty }

(* types.md §3.3: a field-constructor call is a call to the constructor,
   with each entry's value in its slot and an entry left out given its
   default. The entries run in the order written, then the defaults in
   declaration order. *)
let construct_fields w st ctx span verb (fields : T.Field_value.t list) handler ret =
  match verb with
  | None -> no_body span
  | Some v ->
      let defaults = Option.value ~default:[] (Hashtbl.find_opt st.defaults v.key) in
      let slots = List.map (fun (f : T.Field_value.t) -> f.T.Field_value.slot) fields in
      let left_out = List.filter (fun (slot, _) -> not (List.mem slot slots)) defaults in
      let written =
        List.map (fun (f : T.Field_value.t) -> (f.T.Field_value.slot, f.value)) fields
      in
      let given = written @ left_out in
      if List.length given <> List.length v.params then
        Diagnostic.bug ~span "lowering expected every entry of a field constructor to be given or defaulted";
      if List.map fst given = List.init (List.length given) Fun.id then
        Lower_calls.call w st ctx span verb
          (List.map (fun (_, e) -> T.Arg.Value e) given)
          handler ret
      else construct_reordered w st ctx span v given handler ret
