(* Which reads of a value local are its last (docs/design/lowering.md §9).

   A value is copied where it is stored, so that two places never share a
   block. When nothing reads the source again, moving it there gives the same
   program without the copy (memory.md §2.3). This module finds those reads
   with one walk over a function, from its end to its start, in which it keeps
   the places that code further on may still read. [Regions] turns the reads
   found here into moves.

   A place is a local, or a member of one. A place is read by an
   expression that names it, and also in three other ways:

   - A local that holds the place's address, or a handle read out of it: a
     read of that local reads the place ([names]).
   - The value of an operand that has run already, while the operands after it
     run: `f(xs, xs)` must not move the second `xs` away from under the first
     ([in_order]).
   - Whatever keeps the place's address or handle beyond the expression, such
     as a spawned call given it. Such a local is never moved ([kept]). *)

open Nodes
open Traverse

type place = { local : int; path : int list }

(* When code further on reads a place: on every run, or only on a run in which
   the [I1] local holds the given value there. An `else` is lowered to a test
   of what its `if` left in a local, so the condition is what shows that a
   place that only the `else` reads is not read after the `then`. *)
type condition = Always | If of int * bool

(* The places read further on, each once. *)
type live = (place * condition) list

let rec prefix a b =
  match (a, b) with
  | [], _ -> true
  | x :: a, y :: b -> x = y && prefix a b
  | _ :: _, [] -> false

let overlap p q = p.local = q.local && (prefix p.path q.path || prefix q.path p.path)
let read_later p (live : live) = List.exists (fun (q, _) -> overlap p q) live
let read p (live : live) : live = (p, Always) :: List.remove_assoc p live
let read_all ps live = List.fold_left (fun live p -> read p live) live ps

(* The places read on either of two ways on. *)
let join (a : live) (b : live) : live =
  let merged =
    List.map
      (fun (p, c) -> match List.assoc_opt p b with Some d when d <> c -> (p, Always) | _ -> (p, c))
      a
  in
  merged @ List.filter (fun (p, _) -> not (List.mem_assoc p a)) b

let same (a : live) (b : live) = List.sort compare a = List.sort compare b

(* The places still read when the local [c] is known to hold [b]. *)
let known c b (live : live) : live =
  List.filter_map
    (function p, If (c', b') when c' = c -> if b = b' then Some (p, Always) else None | q -> Some q)
    live

(* [live] before the local [id] is given [value]: a condition on [id] becomes
   the condition on what [value] reads. *)
let given id (value : Expr.t) ~testable (live : live) : live =
  let rec source (e : Expr.t) b =
    match e.Expr.node with
    | Expr.Bool k -> `Known (k = b)
    | Expr.Local c when testable c -> `If (c, b)
    | Expr.Expand { result = Some r; _ } when testable r -> `If (r, b)
    | Expr.Flip x when x.Expr.ty = Ty.I1 -> source x (not b)
    (* Default: any other value is not followed, so the place counts as read whatever the value. *)
    | _ -> `Unknown
  in
  List.filter_map
    (function
      | p, If (c, b) when c = id -> (
          match source value b with
          | `Known true | `Unknown -> Some (p, Always)
          | `Known false -> None
          | `If (c, b) -> Some (p, If (c, b)))
      | q -> Some q)
    live

(* What a local that is no candidate itself stands for, when a `let` binds it
   to a place: the place's value, read in place, or the place's address. *)
type bound = Value of place | At of place

(* [candidates] gives each local that may be moved, with its type. *)
type t = {
  candidates : (int, Ty.t) Hashtbl.t;
  bound : (int, bound) Hashtbl.t;
  (* The places whose address or handle a local holds in part. *)
  names : (int, place list) Hashtbl.t;
  (* The locals whose slot is written through its address or member by
     member, so that no `let` or assignment shows all of its values. *)
  untestable : (int, unit) Hashtbl.t;
  labels : (int, live) Hashtbl.t;
  copied : place -> address:Expr.t -> Expr.t -> Expr.t option;
  lent : string -> int -> address:Expr.t -> Expr.t -> Expr.t option;
}

(* ---------------------------------------------------------------------- *)
(* What an expression names                                               *)
(* ---------------------------------------------------------------------- *)

let below path = Option.map (fun p -> { p with path = p.path @ path })

(* The place whose value [e] reads, and the place whose address [e] is. *)
let rec value_place t (e : Expr.t) =
  match e.Expr.node with
  | Expr.Local x when Hashtbl.mem t.candidates x -> Some { local = x; path = [] }
  | Expr.Local x -> ( match Hashtbl.find_opt t.bound x with Some (Value p) -> Some p | Some (At _) | None -> None)
  | Expr.Member { value; index } -> below [ index ] (value_place t value)
  | Expr.Deref address -> address_place t address
  (* Default: any other expression computes a value rather than reading one from a place. *)
  | _ -> None

and address_place t (e : Expr.t) =
  match e.Expr.node with
  | Expr.Address x when Hashtbl.mem t.candidates x -> Some { local = x; path = [] }
  | Expr.Address x -> ( match Hashtbl.find_opt t.bound x with Some (Value p) -> Some p | Some (At _) | None -> None)
  | Expr.Local x -> ( match Hashtbl.find_opt t.bound x with Some (At p) -> Some p | Some (Value _) | None -> None)
  | Expr.Offset { base; path; _ } -> below path (address_place t base)
  (* Default: any other address is not a member's or a local's, as far as this walk follows. *)
  | _ -> None

(* The address of [p], through struct members alone: a member of anything
   else, such as a list's count, is no place a value can move out of. A binder
   can still name a local that [resolve] took out of the candidates, and
   nothing moves out of that local either. *)
let address t p =
  let base = { Expr.node = Expr.Address p.local; ty = Ty.Ptr } in
  let rec inside ty = function
    | [] -> true
    | i :: path -> ( match List.nth_opt (Ty.members ty) i with Some ty -> inside ty path | None -> false)
  in
  match (Hashtbl.find_opt t.candidates p.local, p.path) with
  | None, _ -> None
  | Some _, [] -> Some base
  | Some within, path when inside within path -> Some { Expr.node = Expr.Offset { base; within; path }; ty = Ty.Ptr }
  | Some _, _ :: _ -> None

let names t x = Option.value ~default:[] (Hashtbl.find_opt t.names x)

(* The places that the value of [e] still reads once [e] has run: those whose
   address or handle is in it. A copy, a move and a call's result own their
   blocks, and a scalar names no memory. *)
let rec still_names t (e : Expr.t) =
  if not (Ty.holds_address e.Expr.ty) then []
  else
    match value_place t e with
    | Some p -> [ p ]
    | None -> (
        match address_place t e with
        | Some p -> [ p ]
        | None -> (
            match e.Expr.node with
            | Expr.Local x | Expr.Address x -> names t x
            | Expr.Copy _ | Expr.Take _ -> []
            | (Expr.Call _ | Expr.Call_value _ | Expr.Runtime _) when not (Ty.holds_pointer e.Expr.ty) -> []
            | Expr.Expand { result; _ } -> Option.fold ~none:[] ~some:(names t) result
            | Expr.Make_list { list; _ } -> names t list
            (* Default: any other value may hold what its parts hold. *)
            | _ -> List.concat_map (still_names t) (fst (expr_parts e))))

(* ---------------------------------------------------------------------- *)
(* What each local names                                                  *)
(* ---------------------------------------------------------------------- *)

(* Fills in what each local of [body] names, and takes out each candidate
   whose address or handle a statement keeps. *)
let resolve t body =
  let assigned = Hashtbl.create 16 and kept = Hashtbl.create 16 and made = Hashtbl.create 16 in
  walk_stats
    (* Default: only [Address] lets a slot be written other than by name. *)
    (fun e -> match e.Expr.node with Expr.Address x -> Hashtbl.replace t.untestable x () | _ -> ())
    (function
      | Stat.Assign { place = { Expr.local; path; _ }; _ } ->
          Hashtbl.replace assigned local ();
          if path <> [] then Hashtbl.replace t.untestable local ()
      | Stat.Let { id; _ } -> if Hashtbl.mem made id then Hashtbl.replace assigned id () else Hashtbl.replace made id ()
      | Stat.Spawn { dest = Some d; _ } -> Hashtbl.replace t.untestable d ()
      (* Default: only an assignment, a second `let` and a spawned call's result write a local after
         the statement that makes it. *)
      | _ -> ())
    body;
  let changed = ref true in
  let name x ps =
    let before = names t x in
    match List.filter (fun p -> not (List.mem p before)) ps with
    | [] -> ()
    | fresh ->
        Hashtbl.replace t.names x (List.sort_uniq compare (fresh @ before));
        changed := true
  in
  let keep e = List.iter (fun p -> Hashtbl.replace kept p.local ()) (still_names t e) in
  let bind x (value : Expr.t) =
    let as_place =
      if Hashtbl.mem assigned x then None
      else
        match value_place t value with
        | Some p -> Some (Value p)
        | None -> Option.map (fun p -> At p) (address_place t value)
    in
    match as_place with
    | Some _ when Hashtbl.mem t.bound x -> ()
    | Some b ->
        Hashtbl.replace t.bound x b;
        changed := true
    | None -> name x (still_names t value)
  in
  let expr (e : Expr.t) =
    match e.Expr.node with
    | Expr.Held { id; value; _ } ->
        name id (still_names t value);
        keep value
    | Expr.Push { value; _ } -> keep value
    (* Default: any other expression only reads its operands, a call its arguments included: a value
       is borrowed for the call and no reference names it (memory.md §2.4, §2.9). *)
    | _ -> ()
  in
  let stat (s : Stat.t) =
    match s with
    | Stat.Let { id; value } -> bind id value
    | Stat.Assign { place = { Expr.local; deref = false; _ }; value } -> name local (still_names t value)
    | Stat.Assign { value; _ } | Stat.Hold { value; _ } | Stat.Store { value; _ } | Stat.Place { value; _ }
    | Stat.Overwrite { value; _ } ->
        keep value
    (* A spawned call reads what it was given, and writes its result, until it
       is joined. *)
    | Stat.Spawn { args; dest; _ } ->
        List.iter keep args;
        Option.iter (fun d -> Hashtbl.replace kept d ()) dest
    | Stat.Scope _ | Stat.Eval _ | Stat.Return _ | Stat.If _ | Stat.Repeat _ | Stat.While _ | Stat.Switch _
    | Stat.Leave _ | Stat.Reserve _ | Stat.Join _ ->
        ()
  in
  while !changed do
    changed := false;
    walk_stats expr stat body
  done;
  Hashtbl.iter (fun x () -> Hashtbl.remove t.candidates x) kept

(* ---------------------------------------------------------------------- *)
(* The walk                                                               *)
(* ---------------------------------------------------------------------- *)

let testable t c = not (Hashtbl.mem t.untestable c)

(* The same walk, changing nothing: what a loop's body reads on the next
   round is needed before the body is rewritten. *)
let quiet t = { t with copied = (fun _ ~address:_ _ -> None); lent = (fun _ _ ~address:_ _ -> None) }

let writes c body =
  exists_in body ~expr:(fun _ -> false)
    (* Default: only an assignment writes a local whose address nothing takes. *)
    ~stat:(function Stat.Assign { place; _ } -> place.Expr.local = c | _ -> false)

(* Each function takes the places read after the code and gives the code
   rewritten, with the places read from its start on. *)
let rec expr t live (e : Expr.t) : Expr.t * live =
  match (value_place t e, address_place t e) with
  | Some p, _ | None, Some p -> (e, read p live)
  | None, None -> (
      match e.Expr.node with
      | Expr.Copy { value; _ } when Option.is_some (value_place t value) ->
          let p = Option.get (value_place t value) in
          (last t live p e (fun ~address e -> t.copied p ~address e), read p live)
      | Expr.Local x | Expr.Address x -> (e, read_all (names t x) live)
      | Expr.Expand ({ label; body; result } as x) ->
          let live = read_all (Option.fold ~none:[] ~some:(names t) result) live in
          Hashtbl.replace t.labels label live;
          let body, live = stats t live body in
          ({ e with Expr.node = Expr.Expand { x with body } }, live)
      | Expr.Make_list ({ list; body } as m) ->
          let body, live = stats t (read_all (names t list) live) body in
          ({ e with Expr.node = Expr.Make_list { m with body } }, live)
      | Expr.Call ({ fn; args } as c) ->
          let argument live j a =
            match value_place t a with
            | Some p -> (last t live p a (t.lent fn j), read p live)
            | None -> expr t live a
          in
          let args, live = in_order t live argument args in
          ({ e with Expr.node = Expr.Call { c with args } }, live)
      (* Default: any other expression runs its parts in the order [expr_parts] lists them. *)
      | _ ->
          let before = fst (expr_parts e) in
          let parts, live = in_order t live (fun live _ e -> expr t live e) before in
          ((if List.for_all2 ( == ) before parts then e else map_expr_parts (from parts) Fun.id e), live))

(* [e], which reads [p], as [move] gives it when this is the last read. *)
and last t live p e move =
  match address t p with
  | Some address when not (read_later p live) -> Option.value (move ~address e) ~default:e
  | Some _ | None -> e

(* The operands [es] of one node, which run in order: while one runs, the
   values of those before it wait to be used. *)
and in_order t live each es =
  let rec go j waiting = function
    | [] -> ([], live)
    | e :: rest ->
        let rest, live = go (j + 1) (still_names t e @ waiting) rest in
        let e, live = each (read_all waiting live) j e in
        (e :: rest, live)
  in
  go 0 [] es

(* The function that gives [parts] back one by one, for a [map_*_parts],
   which visits a node's parts in the order they run. *)
and from parts =
  let left = ref parts in
  fun _ ->
    match !left with
    | e :: rest ->
        left := rest;
        e
    | [] -> Diagnostic.bug "last reads: a node has more parts than it lists"

and stats t live = function
  | [] -> ([], live)
  | s :: rest ->
      let rest, live = stats t live rest in
      let s, live = stat t live s in
      (s :: rest, live)

and stat t live (s : Stat.t) : Stat.t * live =
  let parts live =
    let parts, live = in_order t live (fun live _ e -> expr t live e) (fst (stat_parts s)) in
    (map_stat_parts (from parts) Fun.id s, live)
  in
  match s with
  | Stat.Let { id; value } -> parts (given id value ~testable:(testable t) live)
  | Stat.Hold { id; _ } -> parts (List.filter (fun (p, _) -> p.local <> id) live)
  | Stat.Assign { place = { Expr.local; deref; path; _ }; value } ->
      if deref || path <> [] || Hashtbl.mem t.candidates local then
        (* The rest of the local is still read, and an address in it is used. *)
        let named = { Expr.node = Expr.Local local; ty = Ty.Ptr } in
        parts (snd (expr (quiet t) live named))
      else parts (given local value ~testable:(testable t) live)
  | Stat.Overwrite ({ address; value; _ } as o) -> (
      match address.Expr.node with
      (* The old value ends here, so code further on reads the new value. *)
      | Expr.Address h when whole t h ->
          let value, live = expr t (List.filter (fun (p, _) -> p.local <> h) live) value in
          (Stat.Overwrite { o with value }, live)
      (* Default: an overwrite at any other address may leave some of its local as it was. *)
      | _ -> parts live)
  | Stat.Return _ -> parts []
  | Stat.Leave l -> (
      match Hashtbl.find_opt t.labels l with
      | Some live -> (s, live)
      | None -> Diagnostic.bug (Printf.sprintf "last reads: @%d is left outside its expansion" l))
  | Stat.Scope { id; body } ->
      let body, live = stats t live body in
      (Stat.Scope { id; body }, live)
  | Stat.If { cond; body } -> if_ t live cond body
  | Stat.Repeat { count; pass; body } ->
      let body, live = loop t live body ~head:(fun _ live -> live) in
      let count, live = expr t live count in
      (Stat.Repeat { count; pass; body }, live)
  | Stat.While { cond; body } ->
      let body, live = loop t live body ~head:(fun t live -> snd (expr t live cond)) in
      let cond, live = expr t live cond in
      (Stat.While { cond; body }, live)
  | Stat.Switch { value; cases } ->
      let cases, live =
        List.fold_right
          (fun (i, body) (cases, before) ->
            let body, live = stats t live body in
            ((i, body) :: cases, join live before))
          cases ([], live)
      in
      let value, live = expr t live value in
      (Stat.Switch { value; cases }, live)
  | Stat.Eval _ | Stat.Store _ | Stat.Place _ | Stat.Spawn _ -> parts live
  | Stat.Reserve _ | Stat.Join _ -> (s, live)

(* Whether an overwrite of the candidate [h] ends every way to its old value:
   no other local names a part of it. *)
and whole t h =
  let of_h p = p.local = h in
  Hashtbl.mem t.candidates h
  && (not (Hashtbl.fold (fun _ b any -> any || match b with Value p | At p -> of_h p) t.bound false))
  && not (Hashtbl.fold (fun _ ps any -> any || List.exists of_h ps) t.names false)

(* An `if`, whose body runs only when its condition holds: a place that is read
   further on only when the condition was false is not read after the body. *)
and if_ t live cond body =
  let tested =
    match cond.Expr.node with
    | Expr.Local c when testable t c -> Some (c, true)
    | Expr.Flip { Expr.node = Expr.Local c; _ } when testable t c -> Some (c, false)
    (* Default: any other condition is not a read of one local, so no place depends on it. *)
    | _ -> None
  in
  let body, live =
    match tested with
    | None ->
        let body, inside = stats t live body in
        (body, join inside live)
    | Some (c, b) ->
        let body, inside = stats t (if writes c body then live else known c b live) body in
        let inside = List.map (function p, Always -> (p, If (c, b)) | q -> q) (known c b inside) in
        let skipped = List.filter (fun (_, r) -> r <> If (c, b)) live in
        (body, join inside skipped)
  in
  let cond, live = expr t live cond in
  (Stat.If { cond; body }, live)

(* A loop's body, whose end is followed by the next round or by [live]; [head]
   gives what a round reads from its test on. The places given are read from
   the last test on. *)
and loop t live body ~head =
  let t' = quiet t in
  let rec settle ahead =
    let next = join ahead (snd (stats t' (head t' ahead) body)) in
    if same next ahead then ahead else settle next
  in
  let ahead = settle live in
  (fst (stats t (head t' ahead) body), ahead)

(* [body] with [copied p ~address e] in the place of each copy [e] that is the
   last read of the place [p], and [lent fn j ~address e] in the place of each
   argument [e] that lends a place to parameter [j] of [fn] and is the last read
   of the place; [address] is the place's, and either may keep the expression by
   giving [None]. [candidates] is each local that may be moved, with its type. An expression in which nothing moved
   stays the same node, so a pass can still find a copy by its identity. *)
let rewrite ~candidates ?(copied = fun _ ~address:_ _ -> None) ?(lent = fun _ _ ~address:_ _ -> None) body =
  match candidates with
  | [] -> body
  | _ ->
      let table n = Hashtbl.create n in
      let t =
        {
          candidates = table 16;
          bound = table 16;
          names = table 16;
          untestable = table 16;
          labels = table 16;
          copied;
          lent;
        }
      in
      List.iter (fun (x, ty) -> Hashtbl.replace t.candidates x ty) candidates;
      resolve t body;
      if Hashtbl.length t.candidates = 0 then body else fst (stats t [] body)
