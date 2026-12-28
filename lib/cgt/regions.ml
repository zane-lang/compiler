(* Where a scope's blocks go, decided once every function is lowered
   (docs/design/lowering.md low-L8, §9). Lowering gives a block an arena when the
   block holds a value, and notes each fresh owner a block moves into a
   callee's `^T` parameter. This pass sees every function at once, and so
   knows which callees keep the values they are given:

   - A `^T` parameter is kept when every way out of its function has moved
     it on: into the result, into a place the caller lent, or into a callee
     that keeps it in turn.
   - A value parameter that the body copies once into what it keeps is
     taken instead: a fresh argument is moved in, and any other is copied
     where the call is.
   - A block keeps the arena lowering noted for a fresh owner only when the
     callee can drop the owner, so the owner's blocks are freed when the
     block drains rather than piling up in an enclosing region. An arena in
     which nothing is held any more is removed.
   - A function whose arena holds only owners that every way out moves on
     needs no arena: it holds those owners in slots of its own, and the
     values it makes are made in its caller's innermost region, where its
     result goes anyway (memory.md §3.1, §3.5). *)

open Nodes
open Traverse

(* ---------------------------------------------------------------------- *)
(* Where an owner goes                                                    *)
(* ---------------------------------------------------------------------- *)

(* Whether one owner the function has, from the point where the function
   first has it, reaches on every way out a keeper: the
   function's result, a place the caller lent the function, or a callee that
   keeps what it is given. On its way there the owner may sit in locals of
   the function's own, its carriers. Any use this analysis does not follow,
   such as an owner dropped or given to a callee that may drop it, makes the
   answer no. *)

exception Unknown

type state = Dead | Live of { started : bool; consumed : bool; carriers : int list }

let merge a b =
  match (a, b) with
  | Dead, s | s, Dead -> s
  | Live a, Live b ->
      let done_ (started, consumed) = (not started) || consumed in
      Live
        {
          started = a.started || b.started;
          consumed = done_ (a.started, a.consumed) && done_ (b.started, b.consumed);
          carriers = List.sort_uniq compare (a.carriers @ b.carriers);
        }

(* Every way out must have moved the owner on, once it was had. *)
let check = function Live { started = true; consumed = false; _ } -> raise Unknown | _ -> ()

let consume = function Live l -> Live { l with consumed = true } | Dead -> Dead

let carry id = function
  | Live l -> Live { l with carriers = id :: l.carriers }
  | Dead -> Dead

let carried id = function Live l -> List.mem id l.carriers | Dead -> false

(* A place written whole with a new owner, which is followed from here on.
   The owner the place had must have moved on already: an owner still in the
   place is dropped by the write, and an owner in a carrier would be a second
   owner to follow at the same time. *)
let refill = function
  | Live { started = true; consumed = false; _ } -> raise Unknown
  | Live _ -> Live { started = true; consumed = false; carriers = [] }
  | Dead -> Dead

let drop id = function
  | Live l -> Live { l with carriers = List.filter (( <> ) id) l.carriers }
  | Dead -> Dead

type follow = {
  (* The statement where the function first has the owner, and the
     expression that first gives it up: its move out of its slot, or its
     copy. *)
  start : Stat.t -> bool;
  event : Expr.t -> bool;
  (* A place written whole with a new owner, which is then followed anew. *)
  refills : Expr.t -> bool;
  keeps : string -> int -> bool;
  (* Each local's value, where a `let` gave it one, and the parameters that
     are addresses the caller lent. *)
  defs : (int, Expr.t) Hashtbl.t;
  lent : int list;
  exits : (int, state) Hashtbl.t;
}

(* Ids for the expansion a node stands for while an analysis follows it,
   below 0, where no function's ids are. *)
let written =
  let next = ref 0 in
  fun () ->
    decr next;
    !next

(* Whether an address is inside a place the caller lent: a lent parameter,
   a member of one, or an element of a list or array reached through one. *)
let rec lent_place a (e : Expr.t) =
  match e.Expr.node with
  | Expr.Local x when List.mem x a.lent -> true
  | Expr.Local x -> (
      match Hashtbl.find_opt a.defs x with Some d -> lent_place a d | None -> false)
  | Expr.Offset { base; _ } -> lent_place a base
  | Expr.Runtime { fn = Runtime.List_push | Runtime.List_at | Runtime.Array_at; args = l :: _ }
    ->
      lent_place a l
  (* Default: only a lent parameter, a local defined from a lent place, and a member or element
     reached through one are lent places; any other address, a new node included, is not, which
     keeps the owner from being freed early. *)
  | _ -> false

(* An expression evaluated in [st]: the state after it, and whether its value
   is the owner, or holds it. [moving] is whether the value moves to another place,
   rather than being read in place. *)
let rec ex a st ~moving (e : Expr.t) =
  match st with
  | Dead -> (Dead, false)
  | Live _ when a.event e -> if moving then (st, true) else raise Unknown
  | Live _ -> (
      let read st x = fst (ex a st ~moving:false x) in
      match e.Expr.node with
      | Expr.Local c when carried c st -> if moving then (drop c st, true) else (st, false)
      | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _
      | Expr.Address _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ ->
          (st, false)
      | Expr.Take { address = { Expr.node = Expr.Address c; _ }; _ } when carried c st ->
          if moving then (drop c st, true) else raise Unknown
      (* Default: a take from any other address only reads that address and moves no owner. *)
      | Expr.Take { address; _ } -> (read st address, false)
      (* A box's block on its way into its slot in 32 bits (Ref32) carries
         the owner the block holds, as the box does. *)
      | Expr.Convert x when e.Expr.ty = Ty.Ref || e.Expr.ty = Ty.Box32 -> ex a st ~moving x
      | Expr.Deref x | Expr.Flip x | Expr.Convert x | Expr.Snapshot x
      | Expr.Offset { base = x; _ } | Expr.Member { value = x; _ } | Expr.Copy { value = x; _ } ->
          (read st x, false)
      | Expr.Binary { left; right; _ } -> (read (read st left) right, false)
      | Expr.Math { args; _ } | Expr.Foreign_call { args; _ } -> (List.fold_left read st args, false)
      | Expr.Record ms ->
          List.fold_left
            (fun (st, any) (_, x) ->
              let st, f = ex a st ~moving x in
              (st, any || f))
            (st, false) ms
      | Expr.Case { payload = x; _ } | Expr.Box { value = x; _ } | Expr.Escape { value = x; _ }
      | Expr.Payload { value = x; _ } ->
          ex a st ~moving x
      | Expr.Call { fn; args } ->
          let st, given =
            List.fold_left
              (fun (st, given) (j, x) ->
                let st, f = ex a st ~moving:true x in
                if f && not (a.keeps fn j) then raise Unknown;
                (st, given || f))
              (st, false)
              (List.mapi (fun j x -> (j, x)) args)
          in
          (* A callee that keeps the owner keeps it in its result, unless the
             callee has no result, or in a place its caller lent it, which
             must then be a place this function's caller lent in turn: an
             owner kept in a local of this function is freed with the
             local. *)
          if
            given
            && List.exists
                 (fun (x : Expr.t) -> x.Expr.ty = Ty.Ptr && not (lent_place a x))
                 args
          then raise Unknown;
          if not given then (st, false)
          else if e.Expr.ty = Ty.Void then (consume st, false)
          else if moving then (st, true)
          else raise Unknown
      | Expr.Call_value { fn; args } ->
          let st = read st fn in
          List.fold_left
            (fun st x ->
              let st, f = ex a st ~moving:true x in
              if f then raise Unknown;
              st)
            st args
          |> fun st -> (st, false)
      | Expr.Runtime { args; _ } ->
          ( List.fold_left
              (fun st x ->
                let st, f = ex a st ~moving:true x in
                if f then raise Unknown;
                st)
              st args,
            false )
      | Expr.Expand { label; body; result } -> (
          Hashtbl.remove a.exits label;
          let ended = run a st body in
          let st = merge ended (Option.value ~default:Dead (Hashtbl.find_opt a.exits label)) in
          match result with
          | Some r when carried r st -> if moving then (drop r st, true) else (st, false)
          | _ -> (st, false))
      (* The new list holds no owner until its body pushes one, which the
         push follows. *)
      | Expr.Make_list { list; body } ->
          Hashtbl.replace a.defs list { Expr.node = Expr.Runtime { fn = Runtime.List_new; args = [] }; ty = e.Expr.ty };
          (run a st body, false)
      (* A value pushed moves into an element of the list: a place the
         caller lent when the list is one. *)
      | Expr.Push { list; value; _ } ->
          let st, f = ex a st ~moving:true value in
          let st, given = ex a st ~moving:true list in
          if given then raise Unknown;
          ((if not f then st else if lent_place a list then consume st else raise Unknown), false)
      (* A borrowed value is followed as the hold it stands for. *)
      | Expr.Held { id; scope; value; layout } ->
          ex a st ~moving (Stat.held_expansion ~fresh:written ~id ~scope ~value ~layout))

and run a st ss = List.fold_left (stat a) st ss

and stat a st (s : Stat.t) =
  match st with
  | Dead -> Dead
  | Live _ -> (
      let read st x = fst (ex a st ~moving:false x) in
      let move st x = ex a st ~moving:true x in
      match s with
      | Stat.Let { id; value } ->
          let st, f = move st value in
          Hashtbl.replace a.defs id value;
          if f then carry id st else st
      | Stat.Hold { id; value; _ } -> (
          let st, f = move st value in
          let st = if f then carry id st else st in
          match st with
          | Live l when a.start s -> Live { l with started = true; consumed = false }
          | st -> st)
      | Stat.Assign { place; value } ->
          let st, f = move st value in
          if not f then st
          else if place.Expr.path = [] && not place.Expr.deref then carry place.Expr.local st
          else raise Unknown
      | Stat.Eval e ->
          let st, f = move st e in
          if f then raise Unknown;
          st
      | Stat.Return e ->
          let st, f = move st e in
          check (if f then consume st else st);
          Dead
      | Stat.If { cond; body } ->
          let st = read st cond in
          merge st (run a st body)
      | Stat.Repeat { count; body } | Stat.While { cond = count; body } ->
          let st = read st count in
          let ended = run a st body in
          if exists_in body ~expr:(fun _ -> false) ~stat:a.start then check ended;
          merge st ended
      | Stat.Switch { value; cases } ->
          let st = read st value in
          List.fold_left (fun acc (_, b) -> merge acc (run a st b)) Dead cases
      | Stat.Leave l ->
          let prior = Option.value ~default:Dead (Hashtbl.find_opt a.exits l) in
          Hashtbl.replace a.exits l (merge prior st);
          Dead
      | Stat.Scope { body; _ } -> run a st body
      | Stat.Store { address; value }
      | Stat.Place { address; value; _ }
      | Stat.Overwrite { address; value; _ } ->
          let st = read st address in
          let st, f = move st value in
          if a.refills address then if f then raise Unknown else refill st
          else if not f then st
          else if lent_place a address then consume st
          else raise Unknown
      | Stat.Reserve _ | Stat.Join _ -> st
      | Stat.Spawn { args; _ } ->
          List.fold_left
            (fun st x ->
              let st, f = move st x in
              if f then raise Unknown;
              st)
            st args)

(* Whether the owner [follow] describes is moved on, on every way out of
   [f]. [entry] is whether [f] has the owner from its start. *)
let followed (f : Func.t) ~entry ~start ~event ~refills ~keeps =
  let a =
    {
      start;
      event;
      refills;
      keeps;
      defs = Hashtbl.create 16;
      lent = List.filter_map (fun (id, t) -> if t = Ty.Ptr then Some id else None) f.Func.params;
      exits = Hashtbl.create 16;
    }
  in
  try
    let st = run a (Live { started = entry; consumed = false; carriers = [] }) f.Func.body in
    check st;
    true
  with Unknown -> false

(* Tests whether the function moves the owner held in slot [h] on. *)
let moved_on f h ~keeps =
  (* Default: only the address of slot [h] names the slot; any other expression does not. *)
  let is_h (e : Expr.t) = match e.Expr.node with Expr.Address x -> x = h | _ -> false in
  followed f ~entry:false
    (* Default: only the statement that holds slot [h] starts the walk. *)
    ~start:(function Stat.Hold { id; _ } -> id = h | _ -> false)
    (* Default: only a take from slot [h] moves the owner on; any other expression is not the event.
       *)
    ~event:(function { Expr.node = Expr.Take { address; _ }; _ } -> is_h address | _ -> false)
    ~refills:is_h ~keeps

(* ---------------------------------------------------------------------- *)
(* The pass                                                               *)
(* ---------------------------------------------------------------------- *)

let has_body (f : Func.t) = f.Func.linkage <> Linkage.Imported

(* Each `^T` parameter's slot: the parameter's position, and the slot the
   body holds it in. *)
let held_params (f : Func.t) =
  let found = ref [] in
  let hold id (value : Expr.t) =
    match value.Expr.node with
    | Expr.Local p -> (
        match List.find_index (fun (q, _) -> q = p) f.Func.params with
        | Some j -> found := (j, id) :: !found
        | None -> ())
    (* Default: only a parameter read is recorded; a held value of any other node is not a
       parameter. *)
    | _ -> ()
  in
  walk_stats
    (* Default: only [Held] holds a value; any other expression, a new node included, holds none,
       and [walk_stats] reaches its parts. *)
    (fun e -> match e.Expr.node with Expr.Held { id; value; _ } -> hold id value | _ -> ())
    (* Default: only [Hold] holds a value; any other statement holds none. *)
    (function Stat.Hold { id; value; _ } -> hold id value | _ -> ())
    f.Func.body;
  List.rev !found

let holds_in body =
  let found = ref [] in
  walk_stats
    (* Default: only [Held] holds a slot; any other expression, a new node included, holds none. *)
    (fun e -> match e.Expr.node with Expr.Held { id; _ } -> found := id :: !found | _ -> ())
    (* Default: only [Hold] holds a slot; any other statement holds none. *)
    (function Stat.Hold { id; _ } -> found := id :: !found | _ -> ())
    body;
  List.rev !found

(* Which callees keep which `^T` parameters: the greatest answer that holds
   for every function, so that a recursive call keeps what it is given when
   nothing else drops it. A callee without a body here can drop any
   argument. *)
let keeping funcs =
  let table = Hashtbl.create 64 in
  List.iter
    (fun f ->
      if has_body f then
        List.iter (fun (j, _) -> Hashtbl.replace table (f.Func.symbol, j) true) (held_params f))
    funcs;
  let keeps fn j = Option.value ~default:false (Hashtbl.find_opt table (fn, j)) in
  let changed = ref true in
  (* [f]'s parameter [j] stops being kept once its body can drop it. *)
  let settle f (j, h) =
    if keeps f.Func.symbol j && not (moved_on f h ~keeps) then begin
      Hashtbl.replace table (f.Func.symbol, j) false;
      changed := true
    end
  in
  while !changed do
    changed := false;
    List.iter (fun f -> if has_body f then List.iter (settle f) (held_params f)) funcs
  done;
  keeps

(* A value parameter the body only copies, once, into what it keeps: the
   copy is the body's only read of it. Such a parameter takes its argument,
   so a fresh one is moved in rather than held by the caller and copied.

   A local function nothing takes the address of is rewritten in place, and
   every call copies a place it passes there instead. Any other function
   with a body keeps the calls it was compiled for: a function other objects
   call, a function whose body is only available here, or a function called
   through its address. Such a function gets a local copy that takes the parameter
   ([taking]), and a call that passes a fresh argument there calls the copy
   instead. *)
let taken_params funcs ~keeps =
  let addressed = Hashtbl.create 16 in
  List.iter
    (fun (f : Func.t) ->
      walk_stats
        (fun e ->
          (* Default: only a function's address lets an unknown caller reach the function; any other
             expression does not. *)
          match e.Expr.node with Expr.Function s -> Hashtbl.replace addressed s () | _ -> ())
        (fun _ -> ())
        f.Func.body)
    funcs;
  let table = Hashtbl.create 16 in
  (* Every read of [p] in [f]'s body, in order. *)
  let reads_of (f : Func.t) p =
    let reads = ref [] in
    walk_stats
      (fun e ->
        match e.Expr.node with
        | Expr.Local x when x = p -> reads := e :: !reads
        | Expr.Copy { value = { Expr.node = Expr.Local x; _ }; _ } when x = p ->
            reads := e :: !reads
        (* Default: only a read of [p], bare or copied, counts as a read of the parameter; any other
           expression does not. *)
        | _ -> ())
      (fun _ -> ())
      f.Func.body;
    List.rev !reads
  in
  let rec take (f : Func.t) held j (p, t) =
    if t <> Ty.Ptr then
      (* The copy is found before the read inside it. *)
      match reads_of f p with
      | [ ({ Expr.node = Expr.Copy { layout; _ }; _ } as copy); _ ] when not (List.mem j held) ->
          if
            followed f ~entry:true
              ~start:(fun _ -> false)
              ~event:(fun e -> e == copy)
              ~refills:(fun _ -> false)
              ~keeps:taken_keeps
          then Hashtbl.replace table (f.Func.symbol, j) (copy, layout)
      (* Default: a parameter read other than once through a single copy is not taken, which keeps
         the copy. *)
      | _ -> ()
  (* A taken parameter keeps a fresh argument too: the callee, or its
     taking copy, is given the value itself. *)
  and taken_keeps fn j = keeps fn j || Hashtbl.mem table (fn, j) in
  (* Each parameter found to be taken can let its callers' parameters be
     taken too, so the search runs until it finds no more. *)
  let rec search () =
    let before = Hashtbl.length table in
    List.iter
      (fun (f : Func.t) -> if has_body f then List.iteri (take f (List.map fst (held_params f))) f.Func.params)
      funcs;
    if Hashtbl.length table > before then search ()
  in
  search ();
  let cloned = Hashtbl.create 16 in
  List.iter
    (fun (f : Func.t) ->
      if
        has_body f
        && (f.Func.linkage <> Linkage.Local || Hashtbl.mem addressed f.Func.symbol)
        && List.exists (fun j -> Hashtbl.mem table (f.Func.symbol, j)) (List.mapi (fun j _ -> j) f.Func.params)
      then Hashtbl.replace cloned f.Func.symbol ())
    funcs;
  (table, cloned)

(* The symbol of the local copy of [symbol] that takes its taken
   parameters. *)
let taking symbol = symbol ^ ".taken"

(* For an argument that its caller held a borrowed fresh value in before the
   call read it (Lower.borrow): the value itself. *)
(* Default: only [Held] marks a borrowed fresh value; the call gets any other argument unchanged. *)
let borrowed (e : Expr.t) = match e.Expr.node with Expr.Held { value; _ } -> Some value | _ -> None

let take_params funcs (table, cloned) =
  if Hashtbl.length table = 0 then (funcs, fun s -> s)
  else
    let copies = Hashtbl.fold (fun _ (copy, _) acc -> copy :: acc) table [] in
    (* In a function that takes its parameters, each taken parameter's copy
       is the parameter itself. *)
    let fe (e : Expr.t) =
      if List.exists (fun c -> c == e) copies then
        (* Default: only a taken parameter's copy is replaced by the parameter itself; any other
           expression keeps its form. *)
        match e.Expr.node with Expr.Copy { value; _ } -> Some value | _ -> None
      else None
    in
    let used = Hashtbl.create 16 in
    (* A call to [fn], each argument passed as its parameter takes it. A
       function rewritten in place takes a borrowed fresh value as the value
       itself and copies any other argument in. A cloned function is called
       unchanged unless a fresh value is passed to a taken parameter; then
       its copy is called, and takes the arguments as a function rewritten
       in place does. *)
    let rec call_site ~own (e : Expr.t) =
      match e.Expr.node with
      | Expr.Call { fn; args; from } ->
          let args = List.map (map_expr (call_site ~own) (fun _ -> None)) args in
          let taken j = Hashtbl.find_opt table (fn, j) in
          let fresh =
            List.mapi (fun j x -> Option.is_some (taken j) && Option.is_some (borrowed x)) args
          in
          let pass j (x : Expr.t) =
            match (taken j, borrowed x) with
            | None, _ -> x
            | Some _, Some v -> v
            | Some (_, layout), None -> { x with Expr.node = Expr.Copy { value = x; layout } }
          in
          if not (Hashtbl.mem cloned fn) then
            Some { e with Expr.node = Expr.Call { fn; args = List.mapi pass args; from } }
          else if List.mem true fresh then begin
            Hashtbl.replace used fn ();
            Some { e with Expr.node = Expr.Call { fn = taking fn; args = List.mapi pass args; from } }
          end
          else Some { e with Expr.node = Expr.Call { fn; args; from } }
      (* Default: only a call passes arguments to parameters; any other expression is rewritten by
         [fe] in a function rewritten in place, and left alone otherwise. *)
      | _ -> if own then fe e else None
    in
    let rewrite ~own (f : Func.t) =
      { f with Func.body = map_stats (call_site ~own) (fun _ -> None) f.Func.body }
    in
    (* A copy is made from the body as it was, whose taken copies are those
       the table names: a rewrite builds every node anew. *)
    let by_symbol = Hashtbl.create 64 in
    List.iter (fun (f : Func.t) -> Hashtbl.replace by_symbol f.Func.symbol f) funcs;
    let funcs =
      List.map (fun (f : Func.t) -> rewrite ~own:(not (Hashtbl.mem cloned f.Func.symbol)) f) funcs
    in
    (* Each copy a call reaches, itself rewritten, which may reach more
     copies. *)
    let made = Hashtbl.create 16 in
    let rec copies_of acc =
      let next =
        Hashtbl.fold (fun s () acc -> if Hashtbl.mem made s then acc else s :: acc) used []
        |> List.sort compare
      in
      match next with
      | [] -> List.rev acc
      | _ ->
          let fresh =
            List.map
              (fun s ->
                Hashtbl.replace made s ();
                let f = Hashtbl.find by_symbol s in
                rewrite ~own:true { f with Func.symbol = taking s; linkage = Linkage.Local })
              next
          in
          copies_of (List.rev_append fresh acc)
    in
    let funcs = funcs @ copies_of [] in
    (* Each copy keeps the same arenas as its function does. *)
    let origin = Hashtbl.create 16 in
    Hashtbl.iter (fun s () -> Hashtbl.replace origin (taking s) s) made;
    (funcs, fun s -> Option.value ~default:s (Hashtbl.find_opt origin s))

(* An arena is needed while it holds a value, reserves a slot or hosts a
   spawned call, or while a fresh owner moved into a callee that can drop it
   would otherwise go to an enclosing region. *)
let needed ~wants ~keeps symbol id body =
  let wanted =
    match Hashtbl.find_opt wants (symbol, id) with
    | Some ws -> List.exists (fun (g, j) -> not (keeps g j)) ws
    | None -> false
  in
  wanted
  || exists_in body
       (* Default: only [Held] can name the arena; any other expression, a new node included, names
          none. *)
       ~expr:(fun e -> match e.Expr.node with Expr.Held { scope; _ } -> scope = id | _ -> false)
       ~stat:(function
       | Stat.Hold { scope; _ } | Stat.Reserve { scope; _ } | Stat.Spawn { scope; _ } -> scope = id
       (* Default: only a hold, a reservation and a spawn name an arena; any other statement names
          none. *)
       | _ -> false)

let prune ~wants ~keeps (f : Func.t) =
  let rec fs (s : Stat.t) =
    match s with
    | Stat.Scope { id; body } when not (needed ~wants ~keeps f.Func.symbol id body) ->
        Some (map_stats (fun _ -> None) fs body)
    (* Default: only a scope nothing needs is dropped; any other statement is kept. *)
    | _ -> None
  in
  { f with Func.body = map_stats (fun _ -> None) fs f.Func.body }

(* A function whose whole body is one arena, which holds only owners that
   every way out moves on, needs no arena when nothing else needs one: no
   spawn, no reservation, no arena nested in it, no fresh owner it must keep
   for a callee, and no callee that is lent one of its slots and opens an
   arena of its own, since a slot outside every arena is taken to be in the
   innermost arena's region (runtime/arena.c). *)
let foldable ~wants ~keeps ~arenaless (f : Func.t) =
  match f.Func.body with
  | [ Stat.Scope { id; body } ] when has_body f ->
      let holds = holds_in body in
      let nested =
        exists_in body ~expr:(fun _ -> false) ~stat:(function
          | Stat.Scope _ | Stat.Spawn _ | Stat.Reserve _ | Stat.Join _ -> true
          (* Default: only a scope, a spawn, a reservation and a join nest arenas; any other
             statement nests none. *)
          | _ -> false)
      in
      let wanted =
        match Hashtbl.find_opt wants (f.Func.symbol, id) with
        | Some ws -> List.exists (fun (g, j) -> not (keeps g j)) ws
        | None -> false
      in
      (* The slots whose address a callee must not be lent, the locals
         that hold such an address, and whether a callee is lent such an
         address. A value moved out of a slot is not the slot's address. *)
      let slots = ref holds and pointers = ref [] in
      let rec names (e : Expr.t) =
        match e.Expr.node with
        | Expr.Take _ -> false
        | Expr.Address v -> List.mem v !slots || List.mem v !pointers
        | Expr.Local v -> List.mem v !pointers
        (* Default: any other expression names a slot when one of its parts does, which reaches a
           new node's parts. *)
        | _ ->
            let es, bodies = expr_parts e in
            List.exists names es || List.exists (List.exists stat_names) bodies
      and stat_names s =
        let es, bodies = stat_parts s in
        List.exists names es || List.exists (List.exists stat_names) bodies
      in
      walk_stats
        (fun e ->
          (* Default: only [Held] holds a slot; any other expression holds none. *)
          match e.Expr.node with Expr.Held { id; value; _ } -> if names value then slots := id :: !slots | _ -> ())
        (function
          | Stat.Let { id; value } | Stat.Assign { place = { Expr.local = id; _ }; value } ->
              if names value then pointers := id :: !pointers
          | Stat.Hold { id; value; _ } -> if names value then slots := id :: !slots
          (* Default: only a let, an assignment and a hold store an address; any other statement
             stores none. *)
          | _ -> ())
        body;
      let lent_out = ref false in
      walk_stats
        (fun e ->
          match e.Expr.node with
          | Expr.Call { fn; args } ->
              if List.exists names args && not (arenaless fn) then lent_out := true
          | Expr.Call_value { args; _ } -> if List.exists names args then lent_out := true
          (* Default: only a call and a call through a value lend a callee an address; any other
             expression lends none. *)
          | _ -> ())
        (fun _ -> ())
        body;
      (not nested) && (not wanted) && (not !lent_out)
      && List.for_all (fun h -> moved_on f h ~keeps) holds
  (* Default: only a function whose body is one scope can have the scope folded away. *)
  | _ -> false

(* The function's owners held in slots of its own: a hold becomes a `let`,
   and a move out of the hold becomes a read of it. *)
let fold (f : Func.t) =
  match f.Func.body with
  | [ Stat.Scope { body; _ } ] ->
      let holds = holds_in body in
      let top = ref (List.fold_left (fun m (i, _) -> max m i) (largest_id f.Func.body) f.Func.params) in
      let fresh () =
        incr top;
        !top
      in
      let rec fe (e : Expr.t) =
        match e.Expr.node with
        | Expr.Take { address = { Expr.node = Expr.Address h; _ }; _ } when List.mem h holds ->
            Some { e with Expr.node = Expr.Local h }
        (* A borrowed value's hold becomes a `let` in the expansion it
           stands for. *)
        | Expr.Held { id; scope; value; layout } ->
            Some (map_expr fe fs (Stat.held_expansion ~fresh ~id ~scope ~value ~layout))
        (* Default: only a take from a held slot and [Held] change when the arena goes; any other
           expression keeps its form, and its parts are still rewritten. *)
        | _ -> None
      and fs (s : Stat.t) =
        match s with
        | Stat.Hold { id; value; _ } -> Some [ Stat.Let { id; value = map_expr fe fs value } ]
        (* Default: only [Hold] changes when the arena goes; any other statement keeps its form. *)
        | _ -> None
      in
      { f with Func.body = map_stats fe fs body }
  (* Default: only a function whose body is one scope is folded. *)
  | _ -> f

(* Whether a function, and every function it calls, opens no arena: the
   greatest such answer, so that functions that call one another and open no
   arena are arenaless together. *)
let arenaless_of funcs =
  let table = Hashtbl.create 64 in
  List.iter
    (fun (f : Func.t) ->
      let opens =
        exists_in f.Func.body
          (* Default: only a call through a value can open an arena in an unknown callee; any other
             expression opens none. *)
          ~expr:(fun e -> match e.Expr.node with Expr.Call_value _ -> true | _ -> false)
          (* Default: only a scope and a spawn open an arena; any other statement opens none. *)
          ~stat:(function Stat.Scope _ | Stat.Spawn _ -> true | _ -> false)
      in
      Hashtbl.replace table f.Func.symbol (has_body f && not opens))
    funcs;
  let get s = Option.value ~default:false (Hashtbl.find_opt table s) in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (f : Func.t) ->
        if get f.Func.symbol
           && exists_in f.Func.body
                ~expr:(fun e ->
                  (* Default: only a direct call names a callee; any other expression names none. *)
                  match e.Expr.node with Expr.Call { fn; _ } -> not (get fn) | _ -> false)
                ~stat:(fun _ -> false)
        then begin
          Hashtbl.replace table f.Func.symbol false;
          changed := true
        end)
      funcs
  done;
  get

(* A value a `return` copies out of a slot of the function's own is moved
   out instead, since the return ends the slot and nothing reads it again
   (memory.md §2.3): out of any held slot for a return from the function,
   and out of a slot held in an arena the expansion opens for a return to
   the expansion.
   A function that spawns keeps its copies, since a spawned call may still
   read the slot until the drain joins it. *)
let returned_moves (f : Func.t) =
  let spawns =
    (* Default: only [Spawn] spawns; any other statement spawns nothing. *)
    exists_in f.Func.body ~expr:(fun _ -> false) ~stat:(function Stat.Spawn _ -> true | _ -> false)
  in
  if spawns then f
  else
    (* The slots held in an arena opened inside [body]. *)
    let holds_inside body =
      let scopes = ref [] and holds = ref [] in
      walk_stats
        (* Default: only [Held] holds a slot; any other expression holds none. *)
        (fun e -> match e.Expr.node with Expr.Held { id; scope; _ } -> holds := (id, scope) :: !holds | _ -> ())
        (function
          | Stat.Scope { id; _ } -> scopes := id :: !scopes
          | Stat.Hold { id; scope; _ } -> holds := (id, scope) :: !holds
          (* Default: only a scope and a hold are recorded; any other statement records nothing. *)
          | _ -> ())
        body;
      List.filter_map (fun (h, scope) -> if List.mem scope !scopes then Some h else None) !holds
    in
    let all = holds_in f.Func.body in
    (* [value], an escape of a copy out of one of [holds], as a move. *)
    let rec moved holds (value : Expr.t) =
      let rebuilt node = { value with Expr.node } in
      match value.Expr.node with
      | Expr.Escape
          ({
             value =
               { Expr.node = Expr.Copy { value = { Expr.node = Expr.Local h; _ }; layout }; ty };
             _;
           } as x)
        when List.mem h holds ->
          let address = { Expr.node = Expr.Address h; ty = Ty.Ptr } in
          let take = { Expr.node = Expr.Take { address; layout }; ty } in
          Some (rebuilt (Expr.Escape { x with value = take }))
      (* An abort's value escapes twice: once as the `abort` hands it on,
         once as the function's outcome. *)
      | Expr.Escape ({ value = { Expr.node = Expr.Escape _; _ } as inner; _ } as x) ->
          moved holds inner
          |> Option.map (fun inner -> rebuilt (Expr.Escape { x with value = inner }))
      | Expr.Case { index; payload } ->
          Option.map (fun payload -> rebuilt (Expr.Case { index; payload })) (moved holds payload)
      (* Default: only a copy from a held slot, an abort's double escape, and a case over one can
         move out of the slot; any other expression keeps its copy. *)
      | _ -> None
    in
    (* [exits] is each expansion the code is in: its label, the local its
       result is stored in, and the slots held in arenas the expansion
       opens. *)
    let rec stats exits = function
      | Stat.Assign ({ place = { Expr.local; deref = false; path = []; _ }; value } as a)
        :: (Stat.Leave l :: _ as rest) ->
          let value = expr exits value in
          let value =
            match List.assoc_opt l exits with
            | Some (result, holds) when result = Some local ->
                Option.value ~default:value (moved holds value)
            | _ -> value
          in
          Stat.Assign { a with value } :: stats exits rest
      (* Default: only an assignment followed by a [Leave] stores an expansion's result; any other
         list of statements is walked on. *)
      | Stat.Return value :: rest ->
          let value = expr exits value in
          Stat.Return (Option.value ~default:value (moved all value)) :: stats exits rest
      (* Default: any other statement is walked part by part, which reaches a new node's parts. *)
      | s :: rest -> map_stat_parts (expr exits) (stats exits) s :: stats exits rest
      | [] -> []
    and expr exits (e : Expr.t) =
      match e.Expr.node with
      | Expr.Expand { label; body; result } ->
          let exits = (label, (result, holds_inside body)) :: exits in
          { e with Expr.node = Expr.Expand { label; body = stats exits body; result } }
      (* Default: only an expansion adds an exit; any other expression is walked part by part. *)
      | _ -> map_expr_parts (expr exits) (stats exits) e
    in
    { f with Func.body = stats [] f.Func.body }

(* A held local whose last read in its scope copies it into another place
   is moved there instead, as a return
   moves it (returned_moves): nothing reads the slot again before the scope
   drains it, and the move leaves it vacant. Only straight-line code, `if`
   bodies and expansions are looked into; a copy inside a loop is left. *)
(* A hold read once, as an argument of the call the next statement makes,
   held in that argument instead, as lowering holds a fresh argument
   (Lower.borrow): then a callee that takes the parameter is given the value
   itself. Only arguments that read no memory, no local the hold's value
   mentions and no local whose address the function takes may run before the
   held argument, so the copy, which now runs later, sees the same values:
   an initializer can write any memory, and a local through any pointer to
   it. *)
let sink_holds (f : Func.t) =
  let mentions (e : Expr.t) =
    let seen = ref [] in
    walk_stats
      (* Default: only a local and an address name a local; any other expression names none. *)
      (fun e -> match e.Expr.node with Expr.Local x | Expr.Address x -> seen := x :: !seen | _ -> ())
      (fun _ -> ())
      [ Stat.Eval e ];
    !seen
  in
  let addressed = Hashtbl.create 16 in
  walk_stats
    (* Default: only [Address] takes a local's address; any other expression takes none. *)
    (fun e -> match e.Expr.node with Expr.Address x -> Hashtbl.replace addressed x () | _ -> ())
    (fun _ -> ())
    f.Func.body;
  let rec simple held (e : Expr.t) =
    match e.Expr.node with
    | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Unit | Expr.Address _ -> true
    | Expr.Local x -> not (List.mem x held || Hashtbl.mem addressed x)
    | Expr.Offset { base; _ } -> simple held base
    (* Default: only a constant, an address, an unheld local and an offset from one are simple; any
       other argument, a new node included, could read the held value, so the hold is not sunk past
       it. *)
    | _ -> false
  in
  let count h stats =
    let n = ref 0 in
    walk_stats
      (* Default: only a local and an address of [h] count as uses; any other expression counts
         none. *)
      (fun e -> match e.Expr.node with Expr.Local x | Expr.Address x when x = h -> incr n | _ -> ())
      (* Default: only an assignment to [h] counts as a write; any other statement counts none. *)
      (function Stat.Assign { place; _ } when place.Expr.local = h -> n := !n + 2 | _ -> ())
      stats;
    !n
  in
  let sink (hold : Stat.t) (s : Stat.t) =
    match hold with
    | Stat.Hold { id = h; scope; value = held; layout } -> (
        let into (call : Expr.t) =
          match call.Expr.node with
          | Expr.Call { fn; args; from } ->
              let rec go = function
                | ({ Expr.node = Expr.Local x; ty } : Expr.t) :: rest when x = h ->
                    Some ({ Expr.node = Expr.Held { id = h; scope; value = held; layout }; ty } :: rest)
                | a :: rest when simple (mentions held) a -> Option.map (fun rest -> a :: rest) (go rest)
                (* Default: an argument list whose head is neither the held local nor simple keeps
                   the hold where it is. *)
                | _ -> None
              in
              Option.map (fun args -> { call with Expr.node = Expr.Call { fn; args; from } }) (go args)
          (* Default: only a direct call takes the held value as an argument. *)
          | _ -> None
        in
        match s with
        | Stat.Eval c -> Option.map (fun c -> Stat.Eval c) (into c)
        | Stat.Let ({ value; _ } as l) -> Option.map (fun value -> Stat.Let { l with value }) (into value)
        | Stat.Return c -> Option.map (fun c -> Stat.Return c) (into c)
        (* Default: only an evaluation, a let and a return can take the held value into a call; any
           other statement keeps the hold where it is. *)
        | _ -> None)
    (* Default: only a hold can be sunk. *)
    | _ -> None
  in
  let rec stats = function
    | Stat.Scope ({ id; body } as sc) :: rest ->
        let rec within = function
          | (Stat.Hold { id = h; scope; _ } as hold) :: s :: after
            when scope = id && count h [ s ] = 1 && count h after = 0 -> (
              match sink hold s with
              | Some s -> within (s :: after)
              | None -> hold :: within (s :: after))
          (* Default: any other statement inside the scope is walked part by part. *)
          | s :: after -> map_stat_parts expr stats s :: within after
          | [] -> []
        in
        Stat.Scope { sc with body = within body } :: stats rest
    (* Default: any other statement is walked part by part, which reaches a new node's parts. *)
    | s :: rest -> map_stat_parts expr stats s :: stats rest
    | [] -> []
  and expr e = map_expr_parts expr stats e in
  { f with Func.body = stats f.Func.body }

let assigned_moves ?(owned = fun _ _ -> false) (f : Func.t) =
  let spawns =
    (* Default: only [Spawn] spawns; any other statement spawns nothing. *)
    exists_in f.Func.body ~expr:(fun _ -> false) ~stat:(function Stat.Spawn _ -> true | _ -> false)
  in
  if spawns then f
  else
    let mentions h stats =
      exists_in stats
        (* Default: only a local and an address name [h]; any other expression does not. *)
        ~expr:(fun e -> match e.Expr.node with Expr.Local x | Expr.Address x -> x = h | _ -> false)
        (* Default: only an assignment to [h] mentions it as a statement; the expressions in any
           other statement are checked one by one. *)
        ~stat:(function Stat.Assign { place = { Expr.local; _ }; _ } -> local = h | _ -> false)
    in
    let take_whole h (value : Expr.t) =
      match value.Expr.node with
      | Expr.Copy { value = { Expr.node = Expr.Local x; _ }; layout } when x = h ->
          Some { value with Expr.node = Expr.Take { address = { Expr.node = Expr.Address h; ty = Ty.Ptr }; layout } }
      (* Default: only a copy of [h] becomes a move; any other value keeps its form. *)
      | _ -> None
    in
    let take h (value : Expr.t) =
      match value.Expr.node with
      | Expr.Copy _ -> take_whole h value
      | Expr.Call ({ fn; args } as c) -> (
          (* A copy passed to a parameter its callee owns is a fresh owner
             the callee receives, so a last read passed to such a parameter
             moves, when no other argument reads it. *)
          let reads a = mentions h [ Stat.Eval a ] in
          match List.partition reads args with
          | [ _ ], _ -> (
              let moved = List.mapi (fun j a -> if reads a && owned fn j then take_whole h a else None) args in
              match List.exists Option.is_some moved with
              | true ->
                  Some
                    { value with Expr.node = Expr.Call { c with args = List.map2 (fun a m -> Option.value m ~default:a) args moved } }
              | false -> None)
          | _ -> None)
      (* Default: a last read that is not the only argument reading [h] keeps its copy. *)
      | _ -> None
    in
    (* [stats], after which nothing reads [h], with the last read of [h]
       in them a move when it is a copy. *)
    let rec last h stats =
      (* Searching from the end: the first statement found that mentions [h]
       holds its last read. *)
      let rec split after = function
        | [] -> None
        | s :: earlier -> if mentions h [ s ] then Some (List.rev earlier, s, after) else split (s :: after) earlier
      in
      let split before stats = split before (List.rev stats) in
      match split [] stats with
      | None -> stats
      | Some (before, s, rest) -> exclusive h before s @ (stat h s :: rest)
    (* [before] with the `then` branch of [s]'s `if` moving [h] too, when
       [s] is the `else` of a flag: `let f = { …; if(c) { T }; f := c }`
       at some point in [before], nothing after it mentions [h] but [s], and [s]
       is `{ if(~f) { E }; … }`. `else` runs only when `then` did not, so a
       copy that is last in T is the last read on its path. *)
    and exclusive h before (s : Stat.t) =
      let flag =
        match s with
        | Stat.Eval
            {
              Expr.node =
                Expr.Expand
                  { body = Stat.If { cond = { Expr.node = Expr.Flip { Expr.node = Expr.Local f; _ }; _ }; _ } :: _; _ };
              _;
            } ->
            Some f
        (* Default: only a call whose arguments read [h] or a copy can move; any other value keeps
           its copy. *)
        | _ -> None
      in
      match flag with
      | None -> before
      | Some f ->
          let rec then_ r = function
            | Stat.If { cond = { Expr.node = Expr.Local c; _ } as cond; body = t }
              :: (Stat.Assign { place = { Expr.local = r'; _ }; value = { Expr.node = Expr.Local c'; _ } } :: _ as tail)
              when r' = r && c' = c && not (mentions h tail) ->
                Some (Stat.If { cond; body = last h t } :: tail)
            (* Reads of [h] before the `if`, such as its condition's, come
               before the move. *)
            (* Default: only an [if] that assigns the flag after it ends the search; any other
               statement is kept before it. *)
            | s :: tail -> Option.map (fun tail -> s :: tail) (then_ r tail)
            (* Default: only a statement list ending at the flag's [if] has a [then] branch to move
               in. *)
            | _ -> None
          in
          let rec back after = function
            | [] -> None
            | Stat.Let { id; value = { Expr.node = Expr.Expand ({ body; result = Some r; _ } as x); _ } as v } :: earlier
              when id = f ->
                (* A write to the flag between the two branches could run
                   both. *)
                let flag_written =
                  exists_in after ~expr:(fun _ -> false)
                    (* Default: only an assignment to the flag writes the flag; any other statement
                       does not. *)
                    ~stat:(function Stat.Assign { place = { Expr.local; _ }; _ } -> local = f | _ -> false)
                in
                if mentions h after || flag_written then None
                else
                  Option.map
                    (fun body ->
                      List.rev_append earlier
                        (Stat.Let { id; value = { v with Expr.node = Expr.Expand { x with body } } } :: after))
                    (then_ r body)
            (* Default: any other statement before the flag is kept as it is. *)
            | s :: earlier -> back (s :: after) earlier
          in
          Option.value (back [] (List.rev before)) ~default:before
    and stat h (s : Stat.t) =
      match s with
      | Stat.Overwrite ({ address; value; _ } as o) when not (mentions h [ Stat.Eval address ]) -> (
          match take h value with Some value -> Stat.Overwrite { o with value } | None -> s)
      | Stat.Assign ({ place; value } as a) when place.Expr.local <> h -> (
          match take h value with Some value -> Stat.Assign { a with value } | None -> s)
      (* A copy bound to a fresh local, as a call's argument is before the
         callee places it, moves the same way. *)
      | Stat.Let ({ value; _ } as l) -> ( match take h value with Some value -> Stat.Let { l with value } | None -> s)
      | Stat.If { cond; body } when not (mentions h [ Stat.Eval cond ]) -> Stat.If { cond; body = last h body }
      | Stat.Scope ({ body; _ } as sc) -> Stat.Scope { sc with body = last h body }
      | Stat.Eval ({ Expr.node = Expr.Expand ({ body; _ } as x); _ } as e) ->
          Stat.Eval { e with Expr.node = Expr.Expand { x with body = last h body } }
      (* A push's value runs before its list makes room, so it is the last
         read when the list does not name [h]. *)
      | Stat.Eval ({ Expr.node = Expr.Push p; _ } as e) when not (mentions h [ Stat.Eval p.list ]) -> (
          match take h p.value with
          | Some value -> Stat.Eval { e with Expr.node = Expr.Push { p with value } }
          | None -> s)
      (* Default: an evaluation of any other expression, a new node included, may hold the last
         read of [h] too, which [take] finds. *)
      | Stat.Eval value -> ( match take h value with Some value -> Stat.Eval value | None -> s)
      | Stat.Return value -> ( match take h value with Some value -> Stat.Return value | None -> s)
      (* Default: only an evaluation, a push and a return can move the last read of [h]; any other
         statement keeps its copy. *)
      | _ -> s
    in
    let rec stats = function
      | Stat.Scope ({ id; body } as sc) :: rest ->
          let rec within = function
            | (Stat.Hold { id = h; scope; value; _ } as hold) :: after when scope = id ->
                let inner = within after in
                (* A local whose address is taken may be read through a
                   reference after its last read by name, so it keeps its
                   copies. *)
                let addressed_before =
                  (* Default: only [Address] takes the address of [h]; any other expression does
                     not. *)
                  exists_in inner ~expr:(fun e -> match e.Expr.node with Expr.Address x -> x = h | _ -> false) ~stat:(fun _ -> false)
                in
                let after = if addressed_before then inner else last h inner in
                (* Only a hold this pass gave its move: a hold a return
                   already moved is left to fold. *)
                let moved_here = after != inner && after <> inner in
                (* Taken once and otherwise only read: no slot is needed,
                   as fold finds for a returned owner. *)
                let takes = ref 0 and addressed = ref 0 in
                walk_stats
                  (fun e ->
                    match e.Expr.node with
                    | Expr.Take { address = { Expr.node = Expr.Address x; _ }; _ } when x = h -> incr takes
                    | Expr.Address x when x = h -> incr addressed
                    (* Default: only a take from [h] and the address of [h] are counted; any other
                       expression is neither. *)
                    | _ -> ())
                  (fun _ -> ())
                  after;
                (* The hold is removed only when the move happens on every
                   path: a take in an `if` body leaves the skipped path with
                   the block, which the hold drains. *)
                let unconditional =
                  let outside_ifs =
                    map_stats (fun _ -> None)
                      (* Default: only an [if] has its body dropped; any other statement is kept. *)
                      (function Stat.If { cond; _ } -> Some [ Stat.If { cond; body = [] } ] | _ -> None)
                  in
                  let takes_h stats =
                    exists_in (outside_ifs stats)
                      ~expr:(fun e ->
                        (* Default: only a take from [h] moves the owner out; any other expression
                           does not. *)
                        match e.Expr.node with Expr.Take { address = { Expr.node = Expr.Address x; _ }; _ } -> x = h | _ -> false)
                      ~stat:(fun _ -> false)
                  in
                  (* No statement before the statement that moves the hold
                     may leave: a return there would leave with the block
                     unmoved. *)
                  let rec reached = function
                    | [] -> false
                    | s :: rest -> if takes_h [ s ] then reaches s else (not (leaves [ s ])) && reached rest
                  (* The statement that moves the hold: a block's body is
                     followed inside, and any other statement has no way
                     out. *)
                  and reaches (s : Stat.t) =
                    match s with
                    | Stat.Scope { body; _ } | Stat.Eval { Expr.node = Expr.Expand { body; _ }; _ } -> reached body
                    (* Default: any other statement reaches its end unless it returns or leaves. *)
                    | _ ->
                        not
                          (exists_in [ s ] ~expr:(fun _ -> false) ~stat:(function
                            | Stat.Return _ | Stat.Leave _ -> true
                            (* Default: only a return and a leave end the path early; any other
                               statement does not. *)
                            | _ -> false))
                  in
                  reached after
                in
                if moved_here && unconditional && !takes = 1 && !addressed = 1 && Switches.get Switches.assign_let then
                  let fe (e : Expr.t) =
                    match e.Expr.node with
                    | Expr.Take { address = { Expr.node = Expr.Address x; _ }; _ } when x = h ->
                        Some { e with Expr.node = Expr.Local h }
                    (* Default: only a take from [h] becomes a read of the local; any other
                       expression keeps its form. *)
                    | _ -> None
                  in
                  Stat.Let { id = h; value } :: map_stats fe (fun _ -> None) after
                else hold :: after
            (* Default: any other statement inside the scope is walked part by part. *)
            | s :: after -> map_stat_parts expr stats s :: within after
            | [] -> []
          in
          Stat.Scope { sc with body = within body } :: stats rest
      (* Default: any other statement is walked part by part, which reaches a new node's parts. *)
      | s :: rest -> map_stat_parts expr stats s :: stats rest
      | [] -> []
    and expr e = map_expr_parts expr stats e in
    { f with Func.body = stats f.Func.body }

(* Every hold, reservation and spawn is inside the arena it names, which
   the pass relies on when it takes an arena away. *)
let checked (f : Func.t) =
  let rec stat opened (s : Stat.t) =
    (match s with
    | Stat.Hold { scope; _ } | Stat.Reserve { scope; _ } | Stat.Spawn { scope; _ }
      when not (List.mem scope opened) ->
        Diagnostic.bug
          (Printf.sprintf "regions: `%s` uses arena %%%d outside it" f.Func.symbol scope)
    (* Default: only a hold, a reservation and a spawn name an arena; any other statement names
       none. *)
    | _ -> ());
    (* Default: only a scope opens an arena; any other statement opens none. *)
    let opened = match s with Stat.Scope { id; _ } -> id :: opened | _ -> opened in
    let es, bodies = stat_parts s in
    List.iter (expr opened) es;
    List.iter (List.iter (stat opened)) bodies
  and expr opened (e : Expr.t) =
    (match e.Expr.node with
    | Expr.Held { scope; _ } when not (List.mem scope opened) ->
        Diagnostic.bug (Printf.sprintf "regions: `%s` uses arena %%%d outside it" f.Func.symbol scope)
    (* Default: only [Held] names an arena; any other expression names none. *)
    | _ -> ());
    let es, bodies = expr_parts e in
    List.iter (expr opened) es;
    List.iter (List.iter (stat opened)) bodies
  in
  List.iter (stat []) f.Func.body;
  f

let run ~wants (p : Nodes.Program.t) =
  let funcs = List.map (fun f -> assigned_moves (sink_holds (returned_moves f))) p.Nodes.Program.funcs in
  let keeps = keeping funcs in
  let ((table, cloned) as taken) = taken_params funcs ~keeps in
  let funcs, origin = take_params funcs taken in
  (* A parameter its callee owns: a parameter that a function rewritten in
     place takes, or that its taking copy takes. A cloned function, called
     unchanged, borrows. *)
  let owned fn j = (not (Hashtbl.mem cloned fn)) && Hashtbl.mem table (origin fn, j) in
  let funcs = List.map (assigned_moves ~owned) funcs in
  let keeps fn j = keeps (origin fn) j in
  List.iter
    (fun (f : Func.t) ->
      let s = f.Func.symbol in
      if origin s <> s then
        walk_stats
          (fun _ -> ())
          (function
            | Stat.Scope { id; _ } ->
                Option.iter (Hashtbl.replace wants (s, id)) (Hashtbl.find_opt wants (origin s, id))
            (* Default: only a scope can have an arena a caller wants; any other statement has none.
               *)
            | _ -> ())
          f.Func.body)
    funcs;
  let funcs = List.map (prune ~wants ~keeps) funcs in
  let rec folding funcs =
    let arenaless = arenaless_of funcs in
    let changed = ref false in
    let funcs =
      List.map
        (fun f ->
          if foldable ~wants ~keeps ~arenaless f then begin
            changed := true;
            fold f
          end
          else f)
        funcs
    in
    if !changed then folding funcs else funcs
  in
  { p with Nodes.Program.funcs = List.map checked (folding funcs) }
