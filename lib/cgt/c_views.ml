(* Values whose lists C reads as views (spec ffi.md §3.3, §3.4;
   docs/design/ffi.md ffi-F10): a list of C-compatible structs, and a
   C-compatible value type that holds a list. C lays such a value out with
   each struct's fields in declaration order and each list as a
   `zane_span`, so the glue converts it between that layout and Zane's by
   the plan this module computes (Nodes.Plan). A list whose elements C lays
   out as Zane does is lent in place and needs no plan. *)

module Tty = Tst.Ty
open Nodes
open State
open Type_layout

(* A type that is no C-compatible element type, value type or list of one,
   which a lambda's type may hold: C cannot call such a lambda
   (Lower_foreign.c_signature), and semantics lets no such value cross. *)
exception Not_c

(* The members of [t] when it is a value type declared with `struct` that
   none of the structs [path] it is reached through inline: a struct that
   holds itself inline, which Zane boxes, is no C-compatible type. *)
let members ?(path = []) st t =
  match Types.definition st.types t with
  | Some (Types.Struct ms) when (not (Types.is_reference st.types t)) && not (List.mem t path) -> ms
  (* Default: any other type, a new one included, is no struct C lays out. *)
  | _ -> raise Not_c

(* A walk that ran out of [fuel]: a type it cannot plan, which is no
   type C lays out as it is. A crossing that semantics accepted stops the
   build on it (Lower_foreign.crossing); a lambda's type that holds such a
   type gives the lambda no C entry. *)
exception Exhausted

(* A walk of a type: the [fuel] it spends at each type it reaches, so that
   a type no struct of finite size holds, as `N[T]` holding a list of
   `N[Wrap[T]]`, ends it, and the C [sizes] of the types it has laid out,
   so that a type a struct holds many times is laid out once. *)
type walk = { fuel : int ref; sizes : (Tty.t, int * int) Hashtbl.t }

let spend w =
  decr w.fuel;
  if !(w.fuel) < 0 then raise Exhausted

(* Enough for any value type semantics lets cross, whose expansion
   Foreign_decls.value_struct bounds. *)
let walk () = { fuel = ref 10_000_000; sizes = Hashtbl.create 16 }

(* The size and alignment C gives a C-compatible element type, an array of
   one, or a list, which is a `zane_span`: each struct's fields in
   declaration order, each at the next offset its alignment allows, and
   the struct rounded up to its largest alignment. *)
let rec c_layout ?(path = []) w st span (t : Tty.t) =
  let t = Tty.strip_mode t in
  spend w;
  match Hashtbl.find_opt w.sizes t with
  | Some l when not (List.mem t path) -> l
  | _ ->
      let l =
        if Types.scalar t then Ty.size_align (ty st span t)
        else
          match Types.array_of t with
          | Some (e, n) ->
              let size, align = c_layout ~path w st span e in
              (size * n, align)
          | None when Types.is_list t -> (16, 8)
          | None ->
              let _, size, align = c_offsets ~path:(t :: path) w st span (members ~path st t) in
              (size, align)
      in
      Hashtbl.replace w.sizes t l;
      l

(* The offsets C gives the declared members [ms], the struct's size and
   its alignment. *)
and c_offsets ?(path = []) w st span ms =
  let offsets, next, align =
    List.fold_left
      (fun (offsets, next, align) (_, m) ->
        let size, a = c_layout ~path w st span m in
        let at = Ty.round_up next a in
        (at :: offsets, at + size, max align a))
      ([], 0, 1) ms
  in
  (List.rev offsets, Ty.round_up next align, align)

(* The offsets Zane gives the declared members [ms] of the struct [t]:
   where Ty.order places each, and a struct of one member laid out as that
   member. *)
let zane_offsets st span t ms =
  match ms with
  | [] -> []
  | [ _ ] when Types.collapsed st.types t -> [ 0 ]
  | _ ->
      let offsets = Array.of_list (Ty.member_offsets (ty st span t)) in
      let order = member_order st t in
      List.mapi (fun i _ -> offsets.(order.(i))) ms

(* The structs a plan converts the elements of, as they are found: each
   element type with its index, and each index's layout once known; and
   the stride of each element type C reads in place, so that a struct with
   many lists of one such type walks it once. *)
type builder = {
  in_place : (Tty.t, int) Hashtbl.t;
  mutable indexes : (Tty.t * int) list;
  mutable layouts : (int * Plan.layout) list;
  mutable next : int;
  walk : walk;
}

(* Whether [pieces], a struct of [zane] bytes in Zane's layout and [c] in
   C's, copy every byte to the same offset: C reads such elements where
   they are. *)
let identity pieces ~zane ~c =
  let sorted = List.sort compare (List.map (function Plan.Bytes { zane; c; size } -> Some (zane, c, size) | Plan.Span _ -> None) pieces) in
  let rec covers at = function
    | [] -> at = c
    | Some (z, c', size) :: rest -> z = at && c' = at && covers (at + size) rest
    | None :: _ -> false
  in
  zane = c && covers 0 sorted

(* The pieces of a value of [t] at [zane] in Zane's layout and [c] in C's.
   A list's handle is 32 bits wide in its count and room when [narrow]:
   a member's or an element's handle is whenever frame references are on
   (Ref32.frames), and the value's own handle as its slot holds it. *)
let rec pieces ?(path = []) b st span ~narrow (t : Tty.t) zane c : Plan.piece list =
  let t = Tty.strip_mode t in
  spend b.walk;
  if Types.scalar t then [ Plan.Bytes { zane; c; size = fst (Ty.size_align (ty st span t)) } ]
  else
    match Types.array_of t with
    | Some (_, 0) -> []
    | Some (e, n) -> [ Plan.Bytes { zane; c; size = n * fst (c_layout b.walk st span e) } ]
    | None when Types.is_list t -> (
        match Types.element t with
        | Some e -> [ Plan.Span { zane; c; narrow; element = element b st span e } ]
        | None -> [])
    | None ->
        let ms = members ~path st t in
        let path = t :: path in
        (* A struct of one member is that member, its handle where the
           struct's would be. *)
        let narrow = if Types.collapsed st.types t then narrow else Ref32.frames () in
        let cs, _, _ = c_offsets ~path b.walk st span ms in
        List.concat
          (List.map2
             (fun ((_, m), z) c' -> pieces ~path b st span ~narrow m (zane + z) (c + c'))
             (List.combine ms (zane_offsets st span t ms))
             cs)

(* How a list's elements of type [e] reach C: in place, or converted as a
   struct of the plan. A struct is given its index before its pieces are
   found, since a list among its members may hold it again; a struct C
   reads in place holds no list, so nothing found its index, and the index
   is given back. *)
and element b st span (e : Tty.t) : Plan.element =
  let e = Tty.strip_mode e in
  let stride = stride st span e in
  if Types.scalar e || Hashtbl.mem b.in_place e then Plan.In_place { stride }
  else
    match List.assoc_opt e b.indexes with
    | Some n -> Plan.Struct n
    | None ->
        let n = b.next in
        b.next <- n + 1;
        b.indexes <- (e, n) :: b.indexes;
        let ps = pieces b st span ~narrow:(Ref32.frames ()) e 0 0 in
        let c_size = max 1 (fst (c_layout b.walk st span e)) in
        if identity ps ~zane:stride ~c:c_size then begin
          b.next <- n;
          b.indexes <- List.remove_assoc e b.indexes;
          Hashtbl.replace b.in_place e stride;
          Plan.In_place { stride }
        end
        else begin
          b.layouts <- (n, { Plan.zane_size = stride; c_size; pieces = ps }) :: b.layouts;
          Plan.Struct n
        end

(* Whether a value of [t] holds a list inline: [t] is one, or a struct
   with one among its members at any depth. [seen] keeps each type's
   answer, so a struct held many times is examined once, and a struct that
   holds itself inline, which is examined when reached again, holds none
   by that path. *)
let holds_list st (t : Tty.t) =
  let seen = Hashtbl.create 16 in
  let rec holds t =
    let t = Tty.strip_mode t in
    match Hashtbl.find_opt seen t with
    | Some r -> r
    | None ->
        Hashtbl.replace seen t false;
        let r =
          Types.is_list t
          ||
          match (Types.array_of t, Types.definition st.types t) with
          | Some (e, _), _ -> holds e
          | None, Some (Types.Struct ms) when not (Types.is_reference st.types t) -> List.exists (fun (_, m) -> holds m) ms
          (* Default: any other type, a new one included, holds no list C reads as a view. *)
          | _ -> false
        in
        Hashtbl.replace seen t r;
        r
  in
  holds t

(* The plan that converts a value of [t], or none when C reads it as it
   is: a list whose elements C reads in place, or a value with no list. It
   raises Exhausted when the walk runs out of fuel, which is no answer:
   a value whose layout is unknown is never lent as it is. A value that
   holds no list needs no plan, so it is not walked.
   [narrow] is whether the value's own handle, if it is a list, is 32 bits
   wide in its count and room as its slot holds it. *)
let plan st span ~narrow (t : Tty.t) : Plan.t option =
  let t = Tty.strip_mode t in
  if not (holds_list st t) then None
  else
  let b = { in_place = Hashtbl.create 4; indexes = []; layouts = []; next = 0; walk = walk () } in
  match pieces b st span ~narrow t 0 0 with
  | exception Not_c -> None
  | [ Plan.Span { element = Plan.In_place _; _ } ] when Types.is_list t -> None
  | ps when not (List.exists (function Plan.Span _ -> true | Plan.Bytes _ -> false) ps) -> None
  | ps ->
      let top = { Plan.zane_size = fst (Ty.size_align (ty st span t)); c_size = fst (c_layout b.walk st span t); pieces = ps } in
      Some { Plan.top; structs = List.init b.next (fun n -> List.assoc n b.layouts) }

(* The C type of a value whose lists C reads as views, as a function
   value's C entry declares it (Callback.Converted): a list as a
   `zane_span`, a struct as a record of its members' C types, a scalar as
   itself and an array of scalars with its length. *)
let rec c_type st span (t : Tty.t) : Callback.shape =
  let t = Tty.strip_mode t in
  if Types.scalar t then Callback.Scalar (ty st span t)
  else if Types.is_list t then Callback.Span
  else
    Callback.Record
      (List.map
         (fun (_, m) ->
           match Types.array_of m with
           | Some (e, n) -> (c_type st span e, Some n)
           | None -> (c_type st span m, None))
         (members st t))
