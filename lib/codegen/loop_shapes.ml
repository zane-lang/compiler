(* Experimental (docs/experiments/goose-comparison): the shapes of loop
   and scope bodies that Emit lays out differently: scopes it opens without
   an arena, lists whose handles a loop holds in registers, and the pushes
   whose room is made once. Each reads the CGT only. *)

open Cgt.Nodes


(* Whether [s] names the local [id] anywhere in it, a spawned call's result
   copied back to it included. *)
let names id s =
  Cgt.Traverse.exists_in [ s ]
    (* Default: only a local, an address and [Held] name a local directly; [exists_in] reaches the
       parts of any other expression, a new node included. *)
    ~expr:(fun e -> match e.Expr.node with Expr.Local l | Expr.Address l | Expr.Held { id = l; _ } -> l = id | _ -> false)
    ~stat:(function
      | Stat.Assign { place; _ } -> place.Expr.local = id
      | Stat.Let { id = l; _ } | Stat.Hold { id = l; _ } | Stat.Reserve { id = l; _ } -> l = id
      | Stat.Spawn { dest; _ } -> dest = Some id
      (* Default: only an assignment, a let, a hold, a reservation and a spawn name a local
         directly; the expressions in any other statement are checked one by one. *)
      | _ -> false)

(* Whether [e] makes a new, empty list: the runtime's call, or a new list
   with no pushes, as a folded empty list is (Expr.Make_list). *)
let fresh_list (e : Expr.t) =
  match e.Expr.node with
  | Expr.Runtime { fn = Cgt.Runtime.List_new; args = [] } | Expr.Make_list { body = []; _ } -> true
  (* Default: only the runtime's new-list call and a new list with no pushes make an empty list; any
     other expression is not one. *)
  | _ -> false

(* Experimental (docs/experiments/goose-comparison): unless
   ZANE_LIGHT_SCOPES=0, a scope nothing can put a block in -- every slot it
   places holds scalars, and nothing in its body boxes, copies, makes a list
   or a string, spawns, or makes a call to a function or the runtime that
   could leave a block in the innermost region, or, with frame references,
   gives a call an address -- opens no region: its frame, when it is no
   larger than 4 KiB, is a slot on the machine stack. *)
let light id body =
  Switches.get Switches.light_scopes
  &&
  let scalar = Cgt.List_pure.scalar in
  let quiet fn = (Cgt.Runtime.facts fn).Cgt.Runtime.quiet in
  (* With frame references, an address a call is given may be stored as a
     32-bit offset from the image (Build.stored_ref), which a slot on the
     machine stack is out of reach of, whether the call is given it alone
     or inside a value; the body may itself store one, which is a
     conversion to a reference. Only a pointer can name the slot
     ([Ty.holds_pointer]): a list's handle or a box names a block the
     runtime allocated, and the slot's address cannot reach one, since
     this scope's body makes no list and boxes nothing (above). *)
  let addressed (a : Expr.t) = Ty.holds_pointer a.Expr.ty in
  not
    (Cgt.Traverse.exists_in body
       ~expr:(fun e ->
         match e.Expr.node with
         | Expr.Box _ | Expr.Text _ -> true
         | Expr.Runtime { fn; _ } -> not (quiet fn)
         | Expr.Make_list _ | Expr.Push _ -> Option.fold ~none:false ~some:(fun fn -> not (quiet fn)) (Expr.runtime_call e)
         | Expr.Call { args; _ } | Expr.Call_value { args; _ } ->
             (not (scalar e.Expr.ty)) || (Cgt.Ref32.frames () && List.exists addressed args)
         | Expr.Copy _ | Expr.Take _ | Expr.Escape _ -> not (scalar e.Expr.ty)
         | Expr.Convert _ -> Cgt.Ref32.frames () && e.Expr.ty = Ty.Ref
         | Expr.Held { scope; value; _ } -> scope = id && not (scalar value.Expr.ty)
         | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Unit | Expr.Local _ | Expr.Address _
         | Expr.Deref _ | Expr.Foreign_call _ | Expr.Math _ | Expr.Binary _ | Expr.Flip _
         | Expr.Expand _ | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _
         | Expr.Offset _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ | Expr.Snapshot _ ->
             false)
       ~stat:(function
         | Stat.Spawn _ | Stat.Join _ -> true
         | Stat.Hold { scope; value; _ } -> scope = id && not (scalar value.Expr.ty)
         | Stat.Reserve { scope; ty; _ } -> scope = id && not (scalar ty)
         | Stat.Let _ | Stat.Scope _ | Stat.Assign _ | Stat.Eval _ | Stat.Return _ | Stat.If _
         | Stat.Repeat _ | Stat.While _ | Stat.Switch _ | Stat.Leave _ | Stat.Store _
         | Stat.Overwrite _ | Stat.Place _ ->
             false))

(* The local whose slot [e], an address made of offsets into a slot, is in. *)
let rec slot_of (e : Expr.t) =
  match e.Expr.node with
  | Expr.Address x -> Some x
  | Expr.Offset { base; _ } -> slot_of base
  (* Default: only an address and an offset from one are made of a slot; any other address is not,
     so its list is not held in a register. *)
  | _ -> None

(* The locals of [body], a function's, that are lists only it reaches: no
   parameter's, and their address is never given a call, bound, stored,
   converted, spawned or returned, only read through, indexed, or pushed
   to, made room in or removed from. So no address but one made from the
   local's own reaches its slot, and changing it changes no other list
   (Loop_shapes.invariant_lists). [list_facts] holds the program's list facts
   (Cgt.List_pure). *)
let own_lists ~(list_facts : Cgt.List_pure.t) params body =
  let escaped = Hashtbl.create 8 and seen = Hashtbl.create 8 and lists = Hashtbl.create 8 in
  List.iter (fun (id, _) -> Hashtbl.replace escaped id ()) params;
  (* Only a slot a scope holds a list's handle in itself: a reference
     reaches a list other references may reach too. *)
  Cgt.Traverse.walk_stats
    (fun e ->
      match e.Expr.node with
      | Expr.Held { id; value = { Expr.ty = Ty.Handle | Ty.Handle16; _ }; _ } -> Hashtbl.replace lists id ()
      (* Default: only [Held] holds a list's handle; any other expression holds none. *)
      | _ -> ())
    (function
      | Stat.Hold { id; value = { Expr.ty = Ty.Handle | Ty.Handle16; _ }; _ } | Stat.Reserve { id; ty = Ty.Handle | Ty.Handle16; _ } ->
          Hashtbl.replace lists id ()
      (* Default: only a hold and a reservation of a handle hold a list's handle; any other
         statement holds none. *)
      | _ -> ())
    body;
  (* A local bound once to the address of a slot or of a member in it, as
     an inlined verb binds its subject: each use of it is a use of the
     slot's address. *)
  let assigned = Hashtbl.create 8 and aliases = Hashtbl.create 8 in
  Cgt.Traverse.walk_stats ignore
    (* Default: only [Assign] assigns a local; any other statement assigns none. *)
    (function Stat.Assign { place; _ } -> Hashtbl.replace assigned place.Expr.local () | _ -> ())
    body;
  Cgt.Traverse.walk_stats ignore
    (function
      | Stat.Let { id; value } when not (Hashtbl.mem assigned id) ->
          Option.iter (Hashtbl.replace aliases id) (slot_of value)
      (* Default: only a let of a local assigned nowhere can alias a slot; any other statement
         aliases none. *)
      | _ -> ())
    body;
  let rec expr ~safe (e : Expr.t) =
    match e.Expr.node with
    | Expr.Address x ->
        Hashtbl.replace seen x ();
        if not safe then Hashtbl.replace escaped x ()
    | Expr.Local a when Hashtbl.mem aliases a ->
        let x = Hashtbl.find aliases a in
        Hashtbl.replace seen x ();
        if not safe then Hashtbl.replace escaped x ()
    | Expr.Offset { base; _ } -> expr ~safe base
    | Expr.Deref a -> expr ~safe:true a
    | Expr.Call { fn; args = list :: rest } when Cgt.List_pure.pusher list_facts fn ->
        expr ~safe:true list;
        List.iter (expr ~safe:false) rest
    | Expr.Runtime
        {
          fn =
            ( Cgt.Runtime.List_at | List_push | List_room | List_reserve | List_remove _ | List_swap_remove _ ) as fn;
          args = list :: rest;
        } ->
        ignore fn;
        expr ~safe:true list;
        List.iter (expr ~safe:false) rest
    | Expr.Push { list; value; _ } ->
        expr ~safe:false value;
        expr ~safe:true list
    (* Default: any other expression hands its parts on as unsafe uses, which keeps a slot a new
       node reaches out of a register. *)
    | _ ->
        let es, bodies = Cgt.Traverse.expr_parts e in
        List.iter (expr ~safe:false) es;
        List.iter (List.iter stat) bodies
  and stat (s : Stat.t) =
    let es, bodies = Cgt.Traverse.stat_parts s in
    (match s with
    | Stat.Store { address; value } | Stat.Place { address; value; _ } | Stat.Overwrite { address; value; _ } ->
        expr ~safe:true address;
        expr ~safe:false value
    | Stat.Let { id; value } when Hashtbl.mem aliases id -> expr ~safe:true value
    (* Default: any other statement hands its expressions on as unsafe uses. *)
    | _ -> List.iter (expr ~safe:false) es);
    List.iter (List.iter stat) bodies
  in
  List.iter stat body;
  fun x -> Hashtbl.mem lists x && Hashtbl.mem seen x && not (Hashtbl.mem escaped x)

(* How many elements deep the address [e] is: 0 for one made only of
   addresses and offsets of slots. *)
let rec depth (e : Expr.t) =
  match e.Expr.node with
  | Expr.Runtime { fn = Cgt.Runtime.List_at; args = l :: _ } -> 1 + depth l
  | Expr.Offset { base; _ } -> depth base
  (* Default: only an element read and an offset add depth; any other address is depth 0. *)
  | _ -> 0

(* Whether the address [e] is reached through an element of a list. *)
let through_element e = depth e > 0

(* Default: only a runtime call reads an element; any other address is not one. *)
let element (a : Expr.t) = match a.Expr.node with Expr.Runtime _ -> true | _ -> false

(* Whether the address [a] reaches no variant's payload: each offset in it
   goes through struct members only. A payload of a case that is not the
   variant's holds other bytes, so an element read through it before the
   loop would follow a pointer that is not one. *)
let rec members_only (a : Expr.t) =
  let rec path (t : Ty.t) = function
    | [] -> true
    | i :: rest -> (
        match t with
        | Ty.Struct ts | Ty.Packed (Ty.Struct ts) -> ( match List.nth_opt ts i with Some t -> path t rest | None -> false)
        (* Default: only a struct, bare or packed, has members to follow; a path into any other type
           reaches a payload or nothing, so the address is not hoisted. *)
        | _ -> false)
  in
  match a.Expr.node with
  | Expr.Offset { base; within; path = p } -> path within p && members_only base
  | Expr.Runtime { fn = Cgt.Runtime.List_at; args = l :: _ } -> members_only l
  (* Default: only an offset and an element read go further; any other address ends the path. *)
  | _ -> true

(* Whether [e] calls a function. In a loop whose passes are independent
   (Stat.Repeat's [independent]) such a call runs a `map` or `each` callback,
   which captures nothing and changes at most its own element, so it changes
   neither the handle of a list the loop reads nor a list the loop pushes to. *)
let calls (e : Expr.t) =
  (* Default: only a call by name and a call of a function value run a function. *)
  match e.Expr.node with Expr.Call _ | Expr.Call_value _ -> true | _ -> false

(* Experimental (docs/experiments/goose-comparison): unless
   ZANE_HOIST_HANDLES=0, the lists a loop's [body] indexes when nothing in
   it can change their handles, each by the expression of its address,
   with the locals the body binds to such an expression. Nothing in the
   body changes a handle (Cgt.List_pure.changes): it calls only functions
   that cannot, calls into C only where C cannot call back, spawns
   nothing, writes only scalars through addresses, and calls the runtime
   only to index, or to push to, make room in or remove from a list of
   [own]'s, which reaches no other list's slot; such a list is not among
   those read. Each address is made of addresses and offsets of slots made
   before the loop, or, where the body pushes or calls, is an element of
   such a list at an index the loop does not change, so it can be computed,
   and the list's items and count read, before the loop: its checks then compare with a count the loop
   does not change, which IRCE needs. *)
let invariant_lists ~(list_facts : Cgt.List_pure.t) ?(own = fun _ -> false) ?(independent = false) body =
  if not (Switches.get Switches.hoist_handles) then ([], Hashtbl.create 1)
  else
    let bound = Hashtbl.create 16 in
    Cgt.Traverse.walk_stats
      (fun e ->
        match e.Expr.node with
        | Expr.Make_list { list = id; _ } | Expr.Held { id; _ } -> Hashtbl.replace bound id ()
        (* Default: only a new list and [Held] bind a local; any other expression binds none. *)
        | _ -> ())
      (function
        | Stat.Let { id; _ } | Stat.Hold { id; _ } | Stat.Reserve { id; _ } | Stat.Repeat { pass = Some id; _ } ->
            Hashtbl.replace bound id ()
        | Stat.Assign { place; _ } -> Hashtbl.replace bound place.Expr.local ()
        (* Default: only a let, a hold, a reservation, a pass counter and an assignment bind a
           local; any other statement binds none. *)
        | _ -> ())
      body;
    (* The locals whose slot's address the body uses other than to read
       it, as a call of a verb that changes its subject does: the body may
       change them, so an index they hold may change too. *)
    let addressed = Hashtbl.create 8 in
    let rec expr ~read (e : Expr.t) =
      match e.Expr.node with
      | Expr.Address x -> if not read then Hashtbl.replace addressed x ()
      | Expr.Deref a -> expr ~read:true a
      (* Default: any other expression takes the address of what its parts name, which keeps a new
         node's addressed locals from being fixed. *)
      | _ ->
          let es, bodies = Cgt.Traverse.expr_parts e in
          List.iter (expr ~read:false) es;
          List.iter (List.iter stat) bodies
    and stat (s : Stat.t) =
      let es, bodies = Cgt.Traverse.stat_parts s in
      List.iter (expr ~read:false) es;
      List.iter (List.iter stat) bodies
    in
    List.iter stat body;
    let fixed x = not (Hashtbl.mem bound x || Hashtbl.mem addressed x) in
    let names = Hashtbl.create 8 in
    let rec address (e : Expr.t) =
      match e.Expr.node with
      | Expr.Address x -> if Hashtbl.mem bound x then None else Some e
      | Expr.Local x -> (
          match Hashtbl.find_opt names x with
          | Some a -> Some a
          | None -> if Hashtbl.mem bound x then None else Some e)
      | Expr.Offset ({ base; _ } as o) ->
          Option.map (fun base -> { e with Expr.node = Expr.Offset { o with base } }) (address base)
      | Expr.Runtime { fn = Cgt.Runtime.List_at; args = [ list; index; ({ Expr.node = Expr.Int _; _ } as stride) ] } -> (
          let invariant =
            match index.Expr.node with
            | Expr.Int _ -> Some index
            | Expr.Local x -> (
                match Hashtbl.find_opt names x with
                | Some ({ Expr.node = Expr.Local y; _ } as a) when fixed y -> Some a
                (* Default: only a constant and a fixed local are an invariant index; any other
                   index, a new node included, is not, so the element is not hoisted. *)
                | Some _ -> None
                | None -> if fixed x then Some index else None)
            (* Default: only a constant and a fixed local are an invariant index; any other index, a
               new node included, is not, so the element is not hoisted. *)
            | _ -> None
          in
          match (address list, invariant) with
          | Some list, Some index -> Some { e with Expr.node = Expr.Runtime { fn = Cgt.Runtime.List_at; args = [ list; index; stride ] } }
          | _ -> None)
      (* An expansion that computes an address, as an inlined indexing
         verb does, and assigns it to its result. *)
      | Expr.Expand { body; result = Some r; _ } ->
          List.find_map
            (function
              | Stat.Assign { place; value } when place.Expr.local = r && not place.Expr.deref -> Some value
              (* Default: only an assignment to the expansion's result gives its address. *)
              | _ -> None)
            body
          |> Fun.flip Option.bind address
      (* Default: only an address, a local, an offset, an invariant element read and an expansion's
         result have an address computed before the loop; any other expression, a new node included,
         has none, so it is not hoisted. *)
      | _ -> None
    in
    let assigned = Hashtbl.create 8 in
    Cgt.Traverse.walk_stats ignore
      (* Default: only [Assign] assigns a local; any other statement assigns none. *)
      (function Stat.Assign { place; _ } -> Hashtbl.replace assigned place.Expr.local () | _ -> ())
      body;
    (* A local can name an address made from locals bound inside its own
       value, so the names are gathered until none is added. *)
    let rec gather () =
      let before = Hashtbl.length names in
      Cgt.Traverse.walk_stats ignore
        (function
          | Stat.Let { id; value } when not (Hashtbl.mem assigned id || Hashtbl.mem names id) ->
              Option.iter (Hashtbl.replace names id) (address value)
          (* Default: only a let of a local assigned nowhere names an address; any other statement
             names none. *)
          | _ -> ())
        body;
      if Hashtbl.length names > before then gather ()
    in
    gather ();
    let changed = Hashtbl.create 4 in
    let slot_of (e : Expr.t) =
      match e.Expr.node with
      | Expr.Local x -> Option.bind (Hashtbl.find_opt names x) slot_of
      (* Default: only a local names the address of another local; [slot_of] looks up any other
         expression directly. *)
      | _ -> slot_of e
    in
    let allowed fn (args : Expr.t list) =
      match (fn, args) with
      | (Cgt.Runtime.List_push | List_room | List_reserve | List_remove { scalars = true } | List_swap_remove { scalars = true }), list :: _ -> (
          match slot_of list with
          | Some x when own x ->
              Hashtbl.replace changed x ();
              true
          | _ -> false)
      | _ -> false
    in
    let pushes_own (e : Expr.t) =
      match e.Expr.node with
      | Expr.Call { fn; args = list :: _ } when Cgt.List_pure.pusher list_facts fn -> (
          match slot_of list with
          | Some x when own x ->
              Hashtbl.replace changed x ();
              true
          | _ -> false)
      (* Default: only a call of a function that pushes onto a list of the loop's own is that push;
         any other expression is checked by [changes_expr]. *)
      | _ -> false
    in
    let changes =
      Cgt.Traverse.exists_in body
        ~expr:(fun e -> (not (pushes_own e || (independent && calls e))) && Cgt.List_pure.changes_expr ~allowed list_facts e)
        ~stat:Cgt.List_pure.changes_stat
    in
    (* Whether the body pushes or calls at all: where it does not, LLVM sees
       for itself that an element's handle stays, and reads it once. *)
    let acts =
      Cgt.Traverse.exists_in body
        ~expr:(fun e ->
          match e.Expr.node with
          | Expr.Call _ | Expr.Foreign_call _ -> true
          | Expr.Runtime _ | Expr.Make_list _ | Expr.Push _ ->
              not (Option.fold ~none:false ~some:(fun fn -> (Cgt.Runtime.facts fn).Cgt.Runtime.inert) (Expr.runtime_call e))
          (* Default: only a call, a call into C and a runtime call that is not inert act; any other
             expression does not, which keeps an element read through the runtime inside the loop.
             *)
          | _ -> false)
        ~stat:(fun _ -> false)
    in
    if changes then ([], names)
    else begin
      let rec root (e : Expr.t) =
        match e.Expr.node with
        | Expr.Address x | Expr.Local x -> Some x
        | Expr.Offset { base; _ } -> root base
        | Expr.Runtime { fn = Cgt.Runtime.List_at; args = list :: _ } -> root list
        (* Default: only an address, a local, an offset and an element read have a root slot; any
           other expression has none, so its list counts as changed. *)
        | _ -> None
      in
      let lists = ref [] in
      Cgt.Traverse.walk_stats
        (fun e ->
          match e.Expr.node with
          | Expr.Runtime { fn = Cgt.Runtime.List_at; args = l :: _ } -> (
              match address l with
              | Some a when not (List.mem a !lists || match root a with Some x -> Hashtbl.mem changed x | None -> true) ->
                  lists := a :: !lists
              | _ -> ())
          (* Default: only an element read names a list to hoist; any other expression names none.
             *)
          | _ -> ())
        ignore body;
      (* A list before the elements of it that are read, and an element
         before the members and elements of it; emitted before the loop
         without a check (an index out of range gives an empty element). *)
      let lists = List.rev !lists in
      let plain = List.filter (fun a -> depth a = 0) lists in
      let elements =
        List.filter (fun a -> depth a > 0 && members_only a && (acts || not (element a))) lists
        |> List.stable_sort (fun a b -> compare (depth a) (depth b))
      in
      (plain @ elements, names)
    end

(* What a loop's [body] binds, which an index is read through: each
   local's [let] value, every assignment to each local, each local the body
   defines, and an expansion's result assigned once among the first
   statements of its body, with that value. *)
type facts = {
  lets : (int, Expr.t) Hashtbl.t;
  assigns : (int, Expr.place * Expr.t) Hashtbl.t;
  defined : (int, unit) Hashtbl.t;
  results : (int, Expr.t) Hashtbl.t;
}

let facts body =
  let lets = Hashtbl.create 16 and assigns = Hashtbl.create 16 and defined = Hashtbl.create 16 in
  Cgt.Traverse.walk_stats ignore
    (function
      | Stat.Let { id; value } ->
          Hashtbl.replace lets id value;
          Hashtbl.replace defined id ()
      | Stat.Hold { id; _ } | Stat.Reserve { id; _ } -> Hashtbl.replace defined id ()
      | Stat.Assign { place; value } -> Hashtbl.add assigns place.Expr.local (place, value)
      (* An inner loop's pass counter, as written out (Stat.explicit): a
         [let] of 1 and a step its loop's body makes. *)
      | Stat.Repeat { pass = Some id; _ } as s -> (
          Hashtbl.replace defined id ();
          match Stat.explicit s with
          | [ Stat.Let { value; _ }; Stat.Repeat { body = stepped; _ } ] -> (
              Hashtbl.replace lets id value;
              match List.rev stepped with
              | Stat.Assign { place; value } :: _ -> Hashtbl.add assigns id (place, value)
              (* Default: only a step that assigns gives the counter a value; any other last
                 statement gives none. *)
              | _ -> ())
          (* Default: only a let then a step is a written-out counter. *)
          | _ -> ())
      (* Default: only a pass counter is a written-out counter; any other statement defines nothing
         more. *)
      | _ -> ())
    body;
  Cgt.Traverse.walk_stats
    (fun e ->
      match e.Expr.node with
      | Expr.Make_list { list; _ } ->
          Hashtbl.replace lets list { Expr.node = Expr.Runtime { fn = Cgt.Runtime.List_new; args = [] }; ty = e.Expr.ty };
          Hashtbl.replace defined list ()
      | Expr.Held { id; _ } -> Hashtbl.replace defined id ()
      (* Default: only a new list and [Held] define a local; any other expression defines none. *)
      | _ -> ())
    ignore body;
  let results = Hashtbl.create 16 in
  Cgt.Traverse.walk_stats
    (fun e ->
      match e.Expr.node with
      | Expr.Expand { body = eb; result = Some r; _ } ->
          let rec first = function
            | Stat.Let _ :: rest -> first rest
            | Stat.Assign { place = { Expr.local; path = []; deref = false; _ }; value } :: _ when local = r ->
                Hashtbl.replace results r value
            (* Default: only an assignment to the result among the first statements gives the
               result; any other statement ends the search. *)
            | _ -> ()
          in
          first eb
      (* Default: only an expansion with a result has one to record. *)
      | _ -> ())
    ignore body;
  { lets; assigns; defined; results }

(* [e] as a constant times the counter's step count plus an expression of
   what is known before the loop, when it is one: the constant, and the
   expression, which names the counter [x] itself where [e] does. *)
let rec affine f counter (e : Expr.t) =
  let i64 node = { Expr.node; ty = Ty.I64 } in
  match e.Expr.node with
  | Expr.Int _ -> Some (0, e)
  | Expr.Local y -> (
      match counter with
      | Some (x, step) when x = y -> Some (step, e)
      | _ -> (
          match (Hashtbl.find_all f.assigns y, Hashtbl.find_opt f.lets y) with
          | [], None -> if Hashtbl.mem f.defined y then None else Some (0, e)
          | [], Some v -> affine f counter v
          | [ _ ], None when Hashtbl.mem f.results y -> affine f counter (Hashtbl.find f.results y)
          | _ -> None))
  | Expr.Expand { result = Some r; _ } -> affine f counter (i64 (Expr.Local r))
  | Expr.Binary { op = Expr.Add; left; right } -> (
      match (affine f counter left, affine f counter right) with
      | Some (a, l), Some (c, r) -> Some (a + c, i64 (Expr.Binary { op = Expr.Add; left = l; right = r }))
      | _ -> None)
  | Expr.Binary { op = Expr.Mul; left; right } -> (
      match (affine f counter left, affine f counter right) with
      (* Default: the factor beside the constant may be any affine form. *)
      | Some (a, l), Some (0, ({ Expr.node = Expr.Int k; _ } as r))
      | Some (0, ({ Expr.node = Expr.Int k; _ } as r)), Some (a, l) ->
          Some (a * Int64.to_int k, i64 (Expr.Binary { op = Expr.Mul; left = l; right = r }))
      (* Default: only a product by a constant on either side is affine. *)
      | _ -> None)
  | Expr.Flip v -> Option.map (fun (a, base) -> (-a, i64 (Expr.Flip base))) (affine f counter v)
  (* Default: only an integer, a local, an expansion's result, a sum, a product by a constant and a
     negation are affine; any other node, a new one included, gives [None], so the caller treats
     [e] as not affine in the counter. *)
  | _ -> None

(* The loop's counter and how far it moves each time round: the local its
   [body]'s last statement assigns its own value plus a constant ([Repeat]
   of `to`), assigned nowhere else in the body. *)
let counter f body =
  match List.rev body with
  | Stat.Assign { place = { Expr.local = x; path = []; deref = false; _ }; value } :: _
    when List.length (Hashtbl.find_all f.assigns x) = 1 && not (Hashtbl.mem f.defined x) -> (
      match affine f (Some (x, 0)) value with
      | Some (0, { Expr.node = Expr.Binary { op = Expr.Add; left = { Expr.node = Expr.Local y; _ }; right = { Expr.node = Expr.Int c; _ } }; _ })
        when y = x ->
          Some (x, Int64.to_int c)
      (* Default: only a step by a constant makes a counter. *)
      | _ -> None)
  (* Default: only a body whose last statement assigns the counter has one. *)
  | _ -> None

(* Experimental (docs/experiments/goose-comparison): with
   ZANE_LOOP_RANGES=1 as well, the element reads and writes of a loop's
   [body] whose list [invariant_lists] found and whose index moves by a
   constant -1, 0 or 1 each time round: each with that step and its index's
   value on the first time round, as an expression of what is known before
   the loop. The index's last value is then its first plus the step times
   one less than the count, and between them it passes through every value
   once, so the loop checks the two ends before it starts and, when both are
   in range, runs a copy of itself that checks none of these. The step is
   found from the loop's [counter]. *)
let ranged_accesses body lists names =
  let f = facts body in
  let counter = counter f body in
  match counter with
  | Some (_, step) when abs step <= 1 ->
      let found = ref [] in
      Cgt.Traverse.walk_stats
        (fun e ->
          match e.Expr.node with
          | Expr.Runtime { fn = Cgt.Runtime.List_at; args = [ l; index; _ ] } -> (
              (* Default: only a local names another address; any other list expression is its own
                 key. *)
              let key = match l.Expr.node with Expr.Local x -> Option.value ~default:l (Hashtbl.find_opt names x) | _ -> l in
              match affine f counter index with
              | Some (a, first) when abs a <= 1 && List.mem key lists -> found := (e, key, a, first) :: !found
              | _ -> ())
          (* Default: only an element read is a candidate; any other expression is not. *)
          | _ -> ())
        ignore body;
      !found
  | _ -> []

let ranged body lists names =
  if (not (Switches.get Switches.loop_ranges)) || lists = [] then [] else ranged_accesses body lists names

(* [e] followed through the locals a loop's body binds ([facts]): one bound once by a [let],
   or an expansion's result, stands for its value. Each step follows one
   local, never both sides of a sum, so this takes time in proportion to
   the chain; and it stops after [16] steps. *)
let rec atom ?(depth = 0) f (e : Expr.t) =
  if depth = 16 then e
  else
    match e.Expr.node with
    | Expr.Local y -> (
        match (Hashtbl.find_all f.assigns y, Hashtbl.find_opt f.lets y) with
        | [], Some v -> atom ~depth:(depth + 1) f v
        | [ _ ], None when Hashtbl.mem f.results y -> atom ~depth:(depth + 1) f (Hashtbl.find f.results y)
        | _ -> e)
    | Expr.Expand { result = Some r; _ } -> atom ~depth:(depth + 1) f { e with Expr.node = Expr.Local r }
    (* Default: only a local and an expansion's result stand for another value; any other
       expression is itself. *)
    | _ -> e

(* Whether [e] is a constant, bare or negated. *)
let constant f (e : Expr.t) =
  match (atom f e).Expr.node with
  | Expr.Int _ -> true
  (* Default: only a constant, bare or negated, is constant; any other expression is not. *)
  | Expr.Flip v -> ( match (atom f v).Expr.node with Expr.Int _ -> true | _ -> false)
  (* Default: only a constant, bare or negated, is constant; any other expression, a new node
     included, is not. *)
  | _ -> false

(* [e] with a constant added on either side, as the other side. *)
let past f (e : Expr.t) =
  match (atom f e).Expr.node with
  | Expr.Binary { op = Expr.Add; left; right } when constant f right -> Some (atom f left)
  | Expr.Binary { op = Expr.Add; left; right } when constant f left -> Some (atom f right)
  (* Default: only a sum with a constant side has a past value; any other expression has none. *)
  | _ -> None

(* Whether a loop's [body] reads or writes an element at an index it steps
   itself, apart from the loop's counter: a local the body assigns once, to
   itself plus a constant, with a constant added or not. Such an index
   moves by a constant each time round, which IRCE needs to take a check
   out of a loop, while the counter only bounds the loop, the shape a scan
   whose real stop is a test has ([searches]). An index that halves or
   jumps, as a heap's sift moves, IRCE cannot use; one that is the counter
   walks the range the count names, where IRCE's split pays when the loop
   runs long. *)
let scans body =
  let f = facts body in
  let counter = Option.map fst (counter f body) in
  let steps y =
    Some y <> counter
    &&
    match Hashtbl.find_all f.assigns y with
    | [ ({ Expr.path = []; deref = false; _ }, value) ] when not (Hashtbl.mem f.defined y) -> (
        (* Default: only a step from the local's own past value steps the local; any other value
           does not. *)
        match past f value with Some { Expr.node = Expr.Local x; _ } -> x = y | _ -> false)
    | _ -> false
  in
  (* The index, a constant added to it or not, is a local [steps] holds. *)
  let index (e : Expr.t) =
    let e = atom f e in
    match e.Expr.node with
    | Expr.Local y -> steps y
    (* Default: only a local, or a sum of one and a constant, steps; any other index does not. *)
    | _ -> ( match past f e with Some { Expr.node = Expr.Local y; _ } -> steps y | _ -> false)
  in
  Cgt.Traverse.exists_in body
    ~expr:(fun e ->
      match e.Expr.node with
      | Expr.Runtime { fn = Cgt.Runtime.List_at | Cgt.Runtime.Array_at; args = _ :: i :: _ } -> index i
      (* Default: only an element read has an index; any other expression has none. *)
      | _ -> false)
    ~stat:(fun _ -> false)

(* Whether computing [e] does nothing but give its value: arithmetic that
   cannot stop the program, over constants, locals and members of them, and
   a verb of such arithmetic expanded in place. *)
let rec inert (e : Expr.t) =
  match e.Expr.node with
  | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Unit | Expr.Local _ -> true
  | Expr.Binary { op = Expr.Add | Expr.Mul | Expr.Eq | Expr.Less; left; right } -> inert left && inert right
  | Expr.Flip v | Expr.Convert v | Expr.Member { value = v; _ } -> inert v
  | Expr.Record members -> List.for_all (fun (_, v) -> inert v) members
  | Expr.Expand { label; body; result = Some r } -> List.for_all (settles label r) body
  (* Default: any other expression, a new node included, may do more than give its value. *)
  | _ -> false

(* Whether a statement of the expansion [label] only works toward its result [r]. *)
and settles label r = function
  | Stat.Let { value; _ } -> inert value
  | Stat.Assign { place = { Expr.local; deref = false; _ }; value } -> local = r && inert value
  | Stat.Leave l -> l = label
  (* Default: any other statement, a new one included, may do more. *)
  | _ -> false

(* The number of live reads of the local [x] in [body]. A read inside a [let]
   of an [inert] value is live when a live read of that [let]'s local
   exists, and any other read is live. `core`'s `loop` binds the
   block's parameter this way, to the counter or to a sum of it, whether or
   not the block reads its parameter. *)
let live_reads x body =
  (* Each read as its local with the [let] it goes into, if any. *)
  let reads = ref [] in
  let rec expr into (e : Expr.t) =
    (match e.Expr.node with
    | Expr.Local y | Expr.Address y -> reads := (y, into) :: !reads
    (* Default: only a local and its address read a local directly; [expr_parts] reaches the
       parts of any other expression. *)
    | _ -> ());
    let es, bodies = Cgt.Traverse.expr_parts e in
    List.iter (expr into) es;
    List.iter (List.iter (stat into)) bodies
  and stat into s =
    let into =
      match (into, s) with
      | None, Stat.Let { id; value } when inert value -> Some id
      (* Default: only a [let] of an inert value outside another one starts a value that may go
         unread. *)
      | _ -> into
    in
    (match s with
    | Stat.Assign { place = { Expr.local; deref = true; _ }; _ } -> reads := (local, into) :: !reads
    (* Default: only an assignment through a local's address reads a local outside its expressions. *)
    | _ -> ());
    let es, bodies = Cgt.Traverse.stat_parts s in
    List.iter (expr into) es;
    List.iter (List.iter (stat into)) bodies
  in
  List.iter (stat None) body;
  let into_of = Hashtbl.create 16 in
  List.iter (fun (y, into) -> Hashtbl.add into_of y into) !reads;
  (* Each [let] is settled once, so a chain of them takes linear time. *)
  let known = Hashtbl.create 16 in
  let rec live = function
    | None -> true
    | Some id -> (
        match Hashtbl.find_opt known id with
        | Some answer -> answer
        | None ->
            Hashtbl.replace known id false;
            let answer = List.exists live (Hashtbl.find_all into_of id) in
            Hashtbl.replace known id answer;
            answer)
  in
  List.length (List.filter live (Hashtbl.find_all into_of x))

(* Whether [e] reads or writes a list's or an array's element, whose
   check IRCE may take out of a loop. *)
let indexes (e : Expr.t) =
  match e.Expr.node with
  | Expr.Runtime { fn = Cgt.Runtime.List_at | Cgt.Runtime.Array_at; _ } -> true
  (* Default: only a read of a list's or an array's element has a check IRCE can take out of a loop;
     any other node, a new one included, has none. *)
  | _ -> false

(* Whether [body] reads or writes an element at an index it loads from a
   field, with a constant added or not. An index loaded from another
   element, as `nodes[queue[mid]]`'s is, moves as that list's values do. *)
let loads_index f body =
  let rec loaded (e : Expr.t) =
    match e.Expr.node with
    | Expr.Deref p ->
        not (Cgt.Traverse.exists_in [ Stat.Eval (atom f p) ] ~expr:indexes ~stat:(fun _ -> false))
    | Expr.Convert v -> loaded (atom f v)
    (* Default: only a [Deref], converted or not, loads a field; any other expression does not. *)
    | _ -> false
  in
  Cgt.Traverse.exists_in body
    ~expr:(fun e ->
      match e.Expr.node with
      | Expr.Runtime { fn = Cgt.Runtime.List_at | Cgt.Runtime.Array_at; args = _ :: i :: _ } ->
          loaded (atom f i) || Option.fold ~none:false ~some:loaded (past f i)
      (* Default: only an element read has an index; any other expression has none. *)
      | _ -> false)
    ~stat:(fun _ -> false)

(* Whether the counter's own step is the only live read ([live_reads]) of
   the loop's counter in [body], and [body] reads or writes an
   element at an index it loads from a field: a `loop` that stands for a
   `while`, as `loop(bound) { (i); ... }` whose exit is a `return` on what
   it reads and whose `i` nothing reads. A method the
   loop calls steps the index, as a tokenizer's `advance()` does, which [scans]
   cannot see, and the count is only a ceiling: IRCE's split of the loop
   costs its setup on every entry for a loop that usually runs once or
   twice, and makes a small function that holds the loop too large for LLVM
   to inline. An index the loop keeps in a local is [scans]' to judge: a
   binary search's middle, a heap's sift and a hash probe that wraps round
   do not move by a constant, so IRCE leaves their loops whole, and a
   weight only changes how LLVM lays them out (LangArena's
   Compress::ArithDecode, whose binary search takes 8 of its 9 passes, was
   11% slower weighted). *)
let idle_counter body =
  let f = facts body in
  match counter f body with
  | Some (x, _) -> live_reads x body <= 1 && loads_index f body
  | None -> false

(* Whether a loop with [body] is a search, which an optimized build weights
   as going round 4 times (Emit.short_trips) so IRCE leaves it whole: it
   can leave early, holds no loop, and reads or writes an element at an
   index it steps by a constant itself, apart from its counter ([scans]), or
   at one a method it calls steps ([idle_counter]).
   Its count is then only a ceiling, as `core`'s `to` with a `return` or
   `guard` in it has (spec control-flow.md §3.5), and it usually stops long
   before. Unweighted, IRCE split it on LLVM's guess, and the split's
   setup, about 25 instructions on each entry, cost LangArena's
   Sort::Quick, whose partition scans stop after an element or two, 27%
   more instructions. Every other loop keeps its old shape. Weighting a
   loop IRCE cannot split only changes how LLVM lays it out: `tests/perf`
   `floats`' escape test, arithmetic alone, took 10.5% more estimated
   cycles, and LangArena's Graph::AStar, whose heap sift halves its index,
   4.3% more instructions. A loop indexed by its counter walks the range
   its count names, and IRCE's split pays when it runs long: weighted,
   Distance::Jaro's match-window search ran 2% more instructions. A loop
   around another may go round many times between the inner loop's exits.
   Unlike a versioned loop's short copy, a search still reads ahead
   (Lookahead). *)
let searches body =
  Cgt.Traverse.leaves body
  (* Default: only [Repeat] and [While] are loops; any other statement is not. *)
  && (not (Cgt.Traverse.exists_in body ~expr:(fun _ -> false) ~stat:(function Stat.Repeat _ | Stat.While _ -> true | _ -> false)))
  && (scans body || idle_counter body)

(* Whether statements can end other than after their last, an expansion's
   own [Leave] inside them not counting (Cgt.Traverse.leaves). *)
let leaving = Cgt.Traverse.leaves

(* The stride of [s] when it is one push onto the list in [id] (Expr.Push)
   whose value cannot leave it and names the list nowhere. *)
let push_of id (s : Stat.t) =
  match s with
  | Stat.Eval { Expr.node = Expr.Push { list = { Expr.node = Expr.Address l; _ }; value; stride; _ }; _ }
    when l = id && not (names id (Stat.Eval value) || leaving [ Stat.Eval value ]) ->
      Some (Int64.of_int stride)
  (* Default: only a push onto [id] whose value cannot leave and names [id] nowhere is a push of the
     run. *)
  | _ -> None

(* The runs of pushes in [body], each as the list's local and the pushes in
   it, when they are two or more: a new list's statement, then the pushes
   onto it that follow in [body] up to the first other statement that names
   it or may leave. Nothing else can reach a new list, so only those pushes add to it
   in the run, each at most once, and the run's first push, which comes
   before every other, can make room for all of them. *)
let runs body =
  let rec length id n = function
    | s :: rest -> (
        match push_of id s with
        | Some _ -> length id (n + 1) rest
        | None -> if names id s || leaving [ s ] then n else length id n rest)
    | [] -> n
  in
  let rec scan acc = function
    | (Stat.Hold { id; value; _ } | Stat.Let { id; value }) :: rest when fresh_list value ->
        let n = length id 0 rest in
        scan (if n >= 2 then (id, n) :: acc else acc) rest
    (* Default: any other statement does not start a run. *)
    | _ :: rest -> scan acc rest
    | [] -> acc
  in
  scan [] body

(* Experimental (Loop_pushes, unless ZANE_LOOP_PUSHES=0): the lists a loop's
   [body] pushes onto once each time round, each with its stride: a push
   among [body]'s statements, unconditional, onto a list no other
   statement of [body] names. Room for every time round is made before the
   loop, and each push is then a plain store. *)
(* Whether [s] may change some list's count other than through its own
   local: a call of a function that may (Cgt.List_pure), which may be handed
   a reference to it, a spawned call, or the runtime pushing, making room in
   or removing from a list, which may be the same list reached through a
   reference. Room made for a loop's pushes would be taken by any of them. *)
let may_grow ~(list_facts : Cgt.List_pure.t) ?(independent = false) s =
  Cgt.Traverse.exists_in [ s ]
    ~expr:(fun e ->
      match e.Expr.node with
      | Expr.Call _ | Expr.Call_value _ when independent -> false
      | Expr.Call { fn; _ } -> not (Cgt.List_pure.pure list_facts fn)
      | Expr.Call_value _ -> true
      | Expr.Foreign_call _ -> not list_facts.Cgt.List_pure.c_stays
      (* Default: any other node grows a list only through the runtime function that
         [Expr.runtime_call] names, which lists every node that calls the runtime. *)
      | _ -> ( match Expr.runtime_call e with Some fn -> (Cgt.Runtime.facts fn).Cgt.Runtime.grows | None -> false))
    (* Default: only a spawn, a join and an overwrite can grow a list as a statement; the
       expressions in any other statement are checked one by one. *)
    ~stat:(function Stat.Spawn _ | Stat.Join _ | Stat.Overwrite _ -> true | _ -> false)

(* What [s], a push onto [id], runs besides making room in the list: where
   the pushed value is made and moved in, which may grow the list through a
   reference as any other statement may. *)
let around id (s : Stat.t) =
  match s with
  | Stat.Eval { Expr.node = Expr.Push { list = { Expr.node = Expr.Address l; _ }; value; _ }; _ } when l = id ->
      [ Stat.Eval value ]
  (* Default: only a push onto [id] runs anything besides making room. *)
  | _ -> []

let looped_pushes ~(list_facts : Cgt.List_pure.t) ?(independent = false) body =
  if not (Switches.get Switches.loop_pushes) then []
  else
    let lists =
      List.sort_uniq compare
        (List.filter_map
           (function
             | Stat.Eval { Expr.node = Expr.Push { list = { Expr.node = Expr.Address l; _ }; _ }; _ } -> Some l
             (* Default: only a push names a list the loop pushes onto; any other statement names
                none. *)
             | _ -> None)
           body)
    in
    List.filter_map
      (fun id ->
        match List.partition (fun s -> Option.is_some (push_of id s)) body with
        (* A loop that may leave early may push far fewer times than it
           could run, so room is made only for one that runs to the end. *)
        | [ s ], rest
          when not (List.exists (names id) rest || List.exists (may_grow ~list_facts ~independent) (rest @ around id s) || leaving body) ->
            Option.map (fun stride -> (id, stride)) (push_of id s)
        | _ -> None)
      lists

