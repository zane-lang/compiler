(* Where a scope's blocks go, decided once every function is lowered
   (docs/design/lowering.md low-L8, §9). Lowering gives a block an arena when the
   block holds a value, and notes each fresh owner a block moves into a
   callee's `^T` parameter. This pass sees every function at once, and so
   knows which callees keep the values they are given:

   - A `^T` parameter is kept when every way out of its function has moved
     it on: into the result, into a place the caller lent, or into a callee
     that keeps it in turn.
   - A value parameter that the body moves into what it keeps is taken
     instead: a fresh argument, or a local the caller does not read again, is
     moved in, and any other is copied where the call is.
   - A value local moves, rather than being copied, where the function reads
     it for the last time (Last_reads).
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

(* A value parameter the body moves into what it keeps by a copy that is the
   body's last read of it, on every way out. Such a parameter takes its
   argument, so a fresh one is moved in rather than held by the caller and
   copied.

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
  (* Each copy in [f]'s body that is the last read of a parameter, with the
     parameter: found once, since [take] asks again as it finds more. *)
  let last_copies =
    let found = Hashtbl.create 64 in
    fun (f : Func.t) ->
      match Hashtbl.find_opt found f.Func.symbol with
      | Some copies -> copies
      | None ->
          let copies = ref [] in
          let copied (p : Last_reads.place) ~address:_ e =
            if p.Last_reads.path = [] then copies := (p.Last_reads.local, e) :: !copies;
            None
          in
          ignore (Last_reads.rewrite ~candidates:f.Func.params ~copied f.Func.body);
          Hashtbl.replace found f.Func.symbol !copies;
          !copies
  in
  let rec take (f : Func.t) held j (p, t) =
    if t <> Ty.Ptr && not (List.mem j held) then
      match List.filter_map (fun (q, e) -> if q = p then Some e else None) (last_copies f) with
      | { Expr.node = Expr.Copy { layout; _ }; _ } :: _ as copies ->
          if
            followed f ~entry:true
              ~start:(fun _ -> false)
              ~event:(fun e -> List.memq e copies)
              ~refills:(fun _ -> false)
              ~keeps:taken_keeps
          then Hashtbl.replace table (f.Func.symbol, j) (copies, layout)
      (* Default: a parameter with no copy as its last read is not taken. *)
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

(* The value an argument gives its callee, when the callee may take it: a fresh
   value its caller held to lend it (Lower.borrow), or a local moved at its
   last read (last_moves). *)
let given_up (e : Expr.t) =
  match e.Expr.node with
  | Expr.Held { value; _ } -> Some value
  | Expr.Take _ -> Some e
  (* Default: any other argument is a place the caller still reads, or a value that owns nothing. *)
  | _ -> None

let take_params funcs (table, cloned) =
  if Hashtbl.length table = 0 then (funcs, fun s -> s)
  else
    let copies = Hashtbl.fold (fun _ (copies, _) acc -> copies @ acc) table [] in
    (* In a function that takes its parameters, each taken parameter's copy
       is the parameter itself. *)
    let fe (e : Expr.t) =
      if List.memq e copies then
        (* Default: only a taken parameter's copy is replaced by the parameter itself; any other
           expression keeps its form. *)
        match e.Expr.node with Expr.Copy { value; _ } -> Some value | _ -> None
      else None
    in
    let used = Hashtbl.create 16 in
    (* A call to [fn], each argument passed as its parameter takes it. A
       function rewritten in place takes a value given up (given_up) as the
       value itself and copies any other argument in. A cloned function is called
       unchanged unless a value is given up to a taken parameter; then
       its copy is called, and takes the arguments as a function rewritten
       in place does. *)
    let rec call_site ~own (e : Expr.t) =
      match e.Expr.node with
      | Expr.Call { fn; args } ->
          let args = List.map (map_expr (call_site ~own) (fun _ -> None)) args in
          let taken j = Hashtbl.find_opt table (fn, j) in
          let fresh =
            List.mapi (fun j x -> Option.is_some (taken j) && Option.is_some (given_up x)) args
          in
          let pass j (x : Expr.t) =
            match (taken j, given_up x) with
            | None, _ -> x
            | Some _, Some v -> v
            | Some (_, layout), None -> { x with Expr.node = Expr.Copy { value = x; layout } }
          in
          if not (Hashtbl.mem cloned fn) then
            Some { e with Expr.node = Expr.Call { fn; args = List.mapi pass args } }
          else if List.mem true fresh then begin
            Hashtbl.replace used fn ();
            Some { e with Expr.node = Expr.Call { fn = taking fn; args = List.mapi pass args } }
          end
          else Some { e with Expr.node = Expr.Call { fn; args } }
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
          | Expr.Call { fn; args } ->
              let rec go = function
                | ({ Expr.node = Expr.Local x; ty } : Expr.t) :: rest when x = h ->
                    Some ({ Expr.node = Expr.Held { id = h; scope; value = held; layout }; ty } :: rest)
                | a :: rest when simple (mentions held) a -> Option.map (fun rest -> a :: rest) (go rest)
                (* Default: an argument list whose head is neither the held local nor simple keeps
                   the hold where it is. *)
                | _ -> None
              in
              Option.map (fun args -> { call with Expr.node = Expr.Call { fn; args } }) (go args)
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

(* A value local moved, rather than copied, where it is read for the last time
   (Last_reads, memory.md §2.3): out of its slot into the place its copy was
   going to, or, for an argument the callee stores ([given]), into the callee.
   [given fn j] is the layout of parameter [j] of [fn] when [fn] takes it.
   Each local moved whole is added to [moved], under its function's symbol. *)
let last_moves ~moved ?(given = fun _ _ -> None) (f : Func.t) =
  let candidates = ref [] in
  walk_stats
    (fun _ -> ())
    (function
      | Stat.Hold { id; value; _ } when List.mem id f.Func.values -> candidates := (id, value.Expr.ty) :: !candidates
      (* Default: only a hold fills a slot that a move can leave vacant. *)
      | _ -> ())
    f.Func.body;
  let take ~address layout (e : Expr.t) =
    (* Default: a member's address leaves the rest of its local in the slot. *)
    (match address.Expr.node with Expr.Address h -> Hashtbl.replace moved (f.Func.symbol, h) () | _ -> ());
    Some { e with Expr.node = Expr.Take { address; layout } }
  in
  let copied _ ~address (e : Expr.t) =
    (* Default: [copied] is asked about copies alone. *)
    match e.Expr.node with Expr.Copy { layout; _ } -> take ~address layout e | _ -> None
  in
  let lent fn j ~address e = Option.bind (given fn j) (fun layout -> take ~address layout e) in
  { f with Func.body = Last_reads.rewrite ~candidates:!candidates ~copied ~lent f.Func.body }

(* A hold that [last_moves] moved on is a `let` when the value is moved once,
   on every path, and the slot's address is otherwise not used: no path leaves
   the value in the slot for the scope to drain. *)
let unheld ~moved (f : Func.t) =
  let takes h (e : Expr.t) =
    match e.Expr.node with
    | Expr.Take { address = { Expr.node = Expr.Address x; _ }; _ } -> x = h
    (* Default: only a take from [h] moves the value out. *)
    | _ -> false
  in
  let moved_once h after =
    let taken = ref 0 and addressed = ref 0 in
    walk_stats
      (fun e ->
        if takes h e then incr taken;
        (* Default: only [Address] names the slot rather than the value. *)
        match e.Expr.node with Expr.Address x when x = h -> incr addressed | _ -> ())
      (fun _ -> ())
      after;
    !taken = 1 && !addressed = 1
  in
  (* The code that runs on every path, and once: without the bodies of
     branches and loops, those inside a condition included. *)
  let rec bare = function
    | Stat.If { cond = e; _ } | Stat.While { cond = e; _ } | Stat.Repeat { count = e; _ } | Stat.Switch { value = e; _ } ->
        Some [ Stat.Eval (map_expr (fun _ -> None) bare e) ]
    (* Default: any other statement runs its parts each time it runs. *)
    | _ -> None
  in
  let certain = map_stats (fun _ -> None) bare in
  (* Whether every way through [after] passes the take from [h]: no statement
     before the statement that holds the take may leave. *)
  let rec reached h = function
    | [] -> false
    | s :: rest ->
        if exists_in (certain [ s ]) ~expr:(takes h) ~stat:(fun _ -> false) then reaches h s
        else (not (leaves [ s ])) && reached h rest
  and reaches h (s : Stat.t) =
    match s with
    | Stat.Scope { body; _ } | Stat.Eval { Expr.node = Expr.Expand { body; _ }; _ } -> reached h body
    (* Default: any other statement reaches the take unless it can return or leave first. *)
    | _ ->
        not
          (exists_in [ s ] ~expr:(fun _ -> false) ~stat:(function
            | Stat.Return _ | Stat.Leave _ -> true
            (* Default: only a return and a leave end the path early. *)
            | _ -> false))
  in
  let read_for h (e : Expr.t) = if takes h e then Some { e with Expr.node = Expr.Local h } else None in
  let rec stats = function
    | Stat.Hold { id = h; value; _ } :: after
      when Hashtbl.mem moved (f.Func.symbol, h) && moved_once h after && reached h after ->
        Stat.Let { id = h; value = expr value } :: stats (map_stats (read_for h) (fun _ -> None) after)
    (* Default: any other statement is walked part by part, which reaches a new node's parts. *)
    | s :: rest -> map_stat_parts expr stats s :: stats rest
    | [] -> []
  and expr e = map_expr_parts expr stats e in
  if Switches.get Switches.assign_let then { f with Func.body = stats f.Func.body } else f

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
  let moved = Hashtbl.create 64 in
  let funcs = List.map (fun f -> last_moves ~moved (sink_holds f)) p.Nodes.Program.funcs in
  let keeps = keeping funcs in
  let ((table, _) as taken) = taken_params funcs ~keeps in
  let given fn j = Option.map snd (Hashtbl.find_opt table (fn, j)) in
  let funcs = if Hashtbl.length table = 0 then funcs else List.map (last_moves ~moved ~given) funcs in
  let funcs, origin = take_params funcs taken in
  (* A function's taking copy moves the locals its function does. *)
  let funcs =
    List.map
      (fun (f : Func.t) ->
        let symbol = f.Func.symbol in
        { (unheld ~moved { f with Func.symbol = origin symbol }) with Func.symbol })
      funcs
  in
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
