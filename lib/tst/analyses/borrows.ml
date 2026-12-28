(* Borrows that no other part of the call may disturb (memory.md §2.9.1, adt.md
   §5.1): an analysis over the finished TST (docs/design/semantics.md sem-D1).

   A call's borrows are its subject and every argument it passes to a borrow
   parameter: a bare parameter, or a `^T` filled with a value type. Each
   borrow lends its place for the whole call, so nothing else in the same call
   may write a place that overlaps a borrowed place: not the subject of a
   `mut` call, for a borrow argument;
   not a block argument, for the subject or a borrow argument; and not the
   evaluation of an argument written after a borrow argument. The subject is
   located after the arguments run (memory.md §2.12), so an argument that
   writes the subject's place is no conflict.

   A subscript borrows its indices as a call does its arguments: in
   `grid[row, col]`, evaluating `col` may not write the place `row` names.

   A `match` binder names its payload for the whole arm, so an arm with a
   binder may not write a place that overlaps its scrutinee, other than
   through the binder.

   A part of a call writes a place when it assigns to the place, makes the
   place the subject of a `!` call, or moves an owner out of it, anywhere
   inside that part except a lambda's body, which has a frame of its own. A
   `!` call also writes every place its subject reaches through `&` fields,
   and passing on a block parameter writes every place the caller's block
   writes.

   The checker locates a place reached through an `&` where it can follow the
   reference. An `&` symbol stands for every place it is initialized from or
   repointed to anywhere in the body. An `&T` parameter is a root of its own, apart
   from the subject and every block parameter: where the body relies on
   that, the verb's [summary] records the pair, and each call checks it with
   the arguments it passes, which may record it in the caller in turn. Any
   other place reached through an `&` -- an `&` field, a call's result -- may
   be any place of its type. *)

module Cite = Diagnostic.Cite

module T = Nodes
module S = Signature

(* A place, as [Spawns] has it. *)
type place = Spawns.place

(* A claim on storage: the places the claimed storage may be, when the checker
   can follow it ([None]: any place of its type), and the type of the value
   stored there. [runs] is [Some i] for running block parameter [i], which
   writes every place the caller's block writes, and [Some (-1)] for a block
   the checker cannot identify. *)
type claim = { expr : T.Expr.t; at : place list option; ty : Ty.t; runs : int option; behind : bool }

(* Each `&T` parameter that must not overlap the subject (index 0) or a
   block parameter, as the pair of their indices. *)
module Needs = Set.Make (struct
  type t = int * int

  let compare = compare
end)

let summary_of summaries (r : T.Verb_ref.t) =
  match r.T.Verb_ref.owner with
  | S.Declared id -> Fixpoint.read summaries id
  | S.Intrinsic _ -> Needs.empty

(* The role a parameter plays in the body being checked: the subject, an `&T`
   parameter, a block parameter, or any other parameter. *)
type role = Subject | Ref of int | Block_param of int | Other

let through_reference = Spawns.through_reference

let same_place (a : place) (b : place) =
  a.Spawns.local.T.Local.id = b.Spawns.local.T.Local.id && a.Spawns.path = b.Spawns.path

let union a b =
  match (a, b) with
  | Some xs, Some ys ->
      Some (xs @ List.filter (fun y -> not (List.exists (same_place y) xs)) ys)
  | _ -> None

let equal_places a b =
  match (a, b) with
  | Some xs, Some ys ->
      List.length xs = List.length ys && List.for_all (fun x -> List.exists (same_place x) ys) xs
  | None, None -> true
  | _ -> false

(* Every binding of an `&` local in [start], its declaration and each
   repointing, in any order. *)
let bindings start =
  let found = ref [] in
  Traverse.iter
    ~stat:(fun (s : T.Stat.t) ->
      match s.T.Stat.node with
      | T.Stat.Let { local = { T.Local.ty = Ty.Reference _; id; _ }; value } -> found := (id, value) :: !found
      | T.Stat.Assign { target = { T.Expr.ty = Ty.Reference _; node = T.Expr.Var (T.Name_ref.Local l); _ }; value }
        ->
          found := (l.T.Local.id, value) :: !found
      (* Default: only a binding or an assignment of an `&` local points it at a place; every other
         statement, a new one included, points none. *)
      | _ -> ())
    start;
  List.rev !found

let behind_references = Spawns.behind_references

(* The relation between two claims: apart, overlapping, or apart only if the
   caller keeps the listed parameter pairs apart. *)
type verdict = Apart | Clash of bool | Apart_if of (int * int) list

let walk env summaries ~report ~(params : (T.Local.t * role) list) start =
  let role_of (l : T.Local.t) =
    match List.find_opt (fun ((p : T.Local.t), _) -> p.T.Local.id = l.T.Local.id) params with
    | Some (_, r) -> r
    | None -> Other
  in
  let is_param (l : T.Local.t) =
    List.exists (fun ((p : T.Local.t), _) -> p.T.Local.id = l.T.Local.id) params
  in
  (* Where each `&` local may point: every place that any of its bindings
     names, computed to a fixed point, since one `&` local may be bound from
     another. *)
  let origins : (int, place list option) Hashtbl.t = Hashtbl.create 8 in
  let rec resolve (p : place) =
    let l = p.Spawns.local in
    match (l.T.Local.ty, role_of l) with
    | Ty.Reference _, Ref _ -> Some [ p ]
    | Ty.Reference _, _ -> (
        match Hashtbl.find_opt origins l.T.Local.id with
        | Some (Some os) ->
            Some (List.map (fun (o : place) -> { o with Spawns.path = o.Spawns.path @ p.Spawns.path }) os)
        | _ -> None)
    (* Default: only [Reference] marks a reference; every other type, a new one included, is held as
       an owner, so its place is its own. *)
    | _ -> Some [ p ]
  (* The places named by a value of reference type, or by a place that a
     value is taken from. *)
  and origin (e : T.Expr.t) =
    match (e.T.Expr.ty, e.T.Expr.node) with
    | Ty.Reference _, T.Expr.Var (T.Name_ref.Local l) -> resolve { Spawns.local = l; path = [] }
    (* Default: a reference read from a field, an element or any other node, a new one included,
       names places this check does not follow, so its place is unknown, as for any path through
       a reference. *)
    | Ty.Reference _, _ -> None
    (* Default: only [Reference] marks a reference; every other type, a new one included, is held as
       an owner, whose place is where it is taken from unless the path steps through a reference. *)
    | _ -> if through_reference e then None else Option.bind (Spawns.place_of e) resolve
  in
  let binds = bindings start in
  List.iter (fun (id, _) -> Hashtbl.replace origins id (Some [])) binds;
  (* A binding from a path through the bound local itself grows without end;
     after a few rounds, a local whose places still grow may point
     anywhere. *)
  let rec settle n =
    let grew = ref false in
    List.iter
      (fun (id, v) ->
        let old = match Hashtbl.find_opt origins id with Some o -> o | None -> Some [] in
        let now = if n = 0 then None else union old (origin v) in
        if not (equal_places old now) then begin
          Hashtbl.replace origins id now;
          grew := true
        end)
      binds;
    if !grew && n > 0 then settle (n - 1)
  in
  settle 8;
  (* A claim on the place [e] names, when [e] names a place. Writing or
     borrowing an `&` field claims the object the field refers to, wherever
     that object is. *)
  let claim (e : T.Expr.t) =
    match Spawns.place_of e with
    | None -> None
    | Some p ->
        let at =
          match (e.T.Expr.ty, e.T.Expr.node) with
          | Ty.Reference _, T.Expr.Var _ -> resolve p
          (* Default: a reference read from any node other than a variable, a new one included,
             names places this check does not follow. *)
          | Ty.Reference _, _ -> None
          (* Default: only [Reference] marks a reference; every other type, a new one included, is
             held as an owner, whose place is the path's own unless it steps through a reference. *)
          | _ -> if through_reference e then None else resolve p
        in
        Some { expr = e; at; ty = e.T.Expr.ty; runs = None; behind = false }
  in
  (* The object an argument passed to an `&T` parameter names. *)
  let named (e : T.Expr.t) = { expr = e; at = origin e; ty = e.T.Expr.ty; runs = None; behind = false } in
  let describe (c : claim) =
    match Spawns.place_of c.expr with
    | Some p when c.behind -> "what " ^ Spawns.describe p ^ " reaches through a reference it holds"
    | Some p -> Spawns.describe p
    | None -> "this place"
  in
  (* Where [p] may be part of a value the caller passed for [q]. *)
  let root_pair (x : place) (y : place) =
    match (role_of x.Spawns.local, role_of y.Spawns.local) with
    | Ref i, Subject -> Some (i, 0)
    | Subject, Ref i -> Some (i, 0)
    | _ -> None
  in
  (* The locals the body owns: the locals it declares, and its `^T`
     parameters. *)
  let owned = Hashtbl.create 16 in
  List.iter
    (fun ((l : T.Local.t), _) -> if Ty.is_roaming l.T.Local.ty then Hashtbl.replace owned l.T.Local.id ())
    params;
  Traverse.iter
    ~stat:(fun (s : T.Stat.t) ->
      match s.T.Stat.node with
      | T.Stat.Let { local = { T.Local.ty = Ty.Reference _; _ }; _ } -> ()
      (* Default: a binding of any type but a reference, a new one included, owns its local. *)
      | T.Stat.Let { local; _ } -> Hashtbl.replace owned local.T.Local.id ()
      (* Default: only a binding introduces a local; every other statement, a new one included,
         introduces none. *)
      | _ -> ())
    start;
  (* A place the body owns cannot sit inside an argument the caller passed,
     and the caller is responsible for keeping the subject and a borrowed
     parameter apart from the places the call writes. *)
  let covered (l : T.Local.t) =
    Hashtbl.mem owned l.T.Local.id
    || (is_param l && match role_of l with Subject | Other -> true | _ -> false)
  in
  (* Whether the known claim [c] may hold, or be part of, an object of type
     [r] that the checker cannot locate: when [r] is inside [c]'s type, when
     [r] is on [c]'s path, or, for a place the body does not own, when any
     type can hold [c]'s type. *)
  let meets (c : claim) r =
    let t = Ty.strip_mode c.ty in
    Spawns.contains env t r
    || List.exists (fun pt -> Ty.same pt r) (Spawns.chain c.expr)
    ||
    match c.at with
    | Some ps ->
        List.exists (fun (p : place) -> not (covered p.Spawns.local)) ps && Spawns.contains env r t
    | None -> true
  in
  let verdict (a : claim) (b : claim) =
    let by_type () =
      let a_ty = Ty.strip_mode a.ty and b_ty = Ty.strip_mode b.ty in
      match (a.at, b.at) with
      | Some _, None -> meets a b_ty
      | None, Some _ -> meets b a_ty
      | _ -> Spawns.contains env a_ty b_ty || Spawns.contains env b_ty a_ty
    in
    let running i (c : claim) =
      match c.at with
      | None -> Clash false
      | Some ps ->
          let needs =
            List.filter_map
              (fun (p : place) ->
                match role_of p.Spawns.local with Ref j -> Some (j, i) | _ -> None)
              ps
          in
          if needs = [] then Apart
          else if i < 0 || List.exists (fun (j, _) -> j < 0) needs then Clash false
          else Apart_if needs
    in
    (* Places that do not overlap but whose types may: apart when the
       callers keep their roots apart. *)
    let apart_by_roots pairs =
      match List.filter_map (fun (x, y) -> root_pair x y) pairs with
      | [] -> Apart
      | needs -> Apart_if needs
    in
    match (a.runs, b.runs) with
    | Some _, Some _ -> Apart
    | Some i, None -> running i b
    | None, Some i -> running i a
    | None, None -> (
        match (a.at, b.at) with
        | Some xs, Some ys ->
            let pairs = List.concat_map (fun x -> List.map (fun y -> (x, y)) ys) xs in
            if List.exists (fun (x, y) -> Spawns.overlap x y) pairs then Clash (List.length pairs = 1)
            else if not (by_type ()) then Apart
            else apart_by_roots pairs
        | _ -> if by_type () then Clash false else Apart)
  in
  let needs = ref Needs.empty in
  (* Acts on a verdict: a clash is reported, and each condition becomes a need
     of the body's own verb. *)
  let settle_verdict v on_clash =
    match v with
    | Apart -> ()
    | Clash sure -> if report then on_clash (if sure then "overlaps" else "may overlap")
    | Apart_if ps -> List.iter (fun p -> needs := Needs.add p !needs) ps
  in
  (* The arguments of a call, each with the index of the parameter it fills
     and that parameter's declared type, in the order they run, and the
     parameter pairs the callee needs kept apart. A type or a number that
     picks the instance passes nothing (Call.passed). A summary names a
     parameter by its index in the signature (roles), as a call places its
     arguments. *)
  let params_of (e : T.Expr.t) =
    let item (p : Call.pass) = (p.Call.index, p.Call.param.S.ty, p.Call.arg) in
    match e.T.Expr.node with
    | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } ->
        let sg = callee.T.Verb_ref.signature in
        (* A type parameter that a block parameter's type argument names is
           filled with an `&` argument's own type, so that parameter takes
           the reference (Overloads.held). *)
        let kept = S.block_params sg in
        let ty_of (i, ty, a) =
          match (ty, a) with
          | Ty.Param q, T.Arg.Value { T.Expr.ty = Ty.Reference _ as r; _ } when List.mem q.Ty.id kept -> (i, r, a)
          (* Default: only a block parameter filled with a reference keeps the argument's reference
             type; every other pairing keeps the parameter's type. *)
          | _ -> (i, ty, a)
        in
        Some
          ( S.is_method sg,
            sg.S.is_mut,
            List.map (fun p -> ty_of (item p)) (Call.passed (Call.of_ref callee args)),
            summary_of summaries callee )
    (* A subscript borrows its target as its subject, and its indices as a
       call's arguments. *)
    | T.Expr.Subscript { impl; _ } ->
        Some (true, false, List.map item (Option.value ~default:[] (Call.of_expr e)), summary_of summaries impl)
    (* The entries run in written order, each passed to the field it names. *)
    | T.Expr.Construct_fields { ctor; _ } ->
        Some (false, false, List.map item (Option.value ~default:[] (Call.of_expr e)), summary_of summaries ctor)
    | T.Expr.Call_value { callee = { T.Expr.ty = Ty.Verb v; _ }; args; _ } ->
        (* A function type carries no summary, so a call through a value
           keeps every `&T` argument apart from the `mut` subject and every
           block argument. *)
        let passes = Call.of_value v args in
        let at f = List.filter_map (fun (p : Call.pass) -> if f p.Call.ty then Some p.Call.index else None) passes in
        (* Default: only [Reference] marks a reference parameter; every other type, a new one
           included, is not one. *)
        let refs = at (function Ty.Reference _ -> true | _ -> false) in
        (* Default: only a block concept marks a block parameter; every other type, a new one
           included, is not one. *)
        let blocks = at (function Ty.Concept (Ty.Block _) -> true | _ -> false) in
        let others =
          (if Option.is_some v.Ty.this_ && v.Ty.is_mut then [ 0 ] else []) @ blocks
        in
        let needs =
          List.fold_left
            (fun acc p -> List.fold_left (fun acc o -> Needs.add (p, o) acc) acc others)
            Needs.empty refs
        in
        Some (Option.is_some v.Ty.this_, v.Ty.is_mut, List.map item passes, needs)
    | T.Expr.Op { impl = { owner = S.Declared _; _ } as impl; left; right; swapped; _ } ->
        (* The operands in written order, each with its parameter, counted in
           that order: an operator's summary keeps nothing apart. *)
        let passes = Call.of_ref impl (List.map (fun a -> T.Arg.Value a) (if swapped then [ right; left ] else [ left; right ])) in
        let written = if swapped then List.rev passes else passes in
        Some (false, false, List.mapi (fun i (p : Call.pass) -> (i, p.Call.param.S.ty, p.Call.arg)) written, Needs.empty)
    (* Default: only these call forms have arguments a summary describes; any other node, a new one
       included, passes none this check pairs. *)
    | _ -> None
  in
  (* Tests whether an argument of type [arg] passed to a parameter of type
     [param] is a borrow. An `&` argument to a bare parameter borrows the
     object the reference names (memory.md §2.9.1), and its claim is that
     object. *)
  let borrows (param : Ty.t) (arg : Ty.t) =
    match param with
    | Ty.Reference _ | Ty.Concept _ | Ty.Verb _ -> false
    | Ty.Roaming _ -> not (Type_decls.is_reference env (Ty.strip_mode arg))
    | Ty.Named _ | Ty.Intrinsic _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> true
  in
  (* Running a block parameter passed as an argument. *)
  let runs_of (a : T.Arg.t) =
    match a with
    | T.Arg.Value ({ T.Expr.node = T.Expr.Var (T.Name_ref.Local l); _ } as v) -> (
        match (l.T.Local.ty, role_of l) with
        (* Default: a block parameter runs its argument whatever its type. *)
        | _, Block_param i -> Some { expr = v; at = Some []; ty = l.T.Local.ty; runs = Some i; behind = false }
        (* A lambda's block parameter: no summary names it. *)
        | Ty.Concept (Ty.Block _), _ -> Some { expr = v; at = Some []; ty = l.T.Local.ty; runs = Some (-1); behind = false }
        (* Default: only a block parameter or a lambda's block parameter runs a block; any other
           local, a new type included, runs none. *)
        | _ -> None)
    (* Default: only a local can be a block that runs; any other argument, a new node included, is
       not one. *)
    | _ -> None
  in
  (* The places a `!` call on [subject] writes: the subject's place, and
     every place the subject reaches through `&` fields. *)
  let subject_writes (subject : T.Expr.t) =
    match claim subject with
    | None -> []
    | Some c ->
        (* Default: only [Reference] marks a reference; every other type is the owner itself,
           without its mode. *)
        let held = match c.ty with Ty.Reference r -> r | t -> Ty.strip_mode t in
        c
        :: List.map
             (fun ty -> { expr = subject; at = None; ty; runs = None; behind = true })
             (behind_references env held)
  in
  (* Every place a part of a call writes, anywhere inside it except in a
     lambda. *)
  let rec writes_expr acc (e : T.Expr.t) =
    let acc =
      match params_of e with
      | Some (_, true, (_, _, T.Arg.Value subject) :: _, _) -> subject_writes subject @ acc
      | _ -> acc
    in
    let acc =
      match (e.T.Expr.node, params_of e) with
      | (T.Expr.Call _ | T.Expr.Construct _ | T.Expr.Construct_fields _ | T.Expr.Call_value _),
          Some (_, _, items, _) ->
          List.fold_left
            (fun acc (_, ty, a) ->
              let acc = match runs_of a with Some r -> r :: acc | None -> acc in
              match (ty, a) with
              | Ty.Roaming _, T.Arg.Value v -> moved acc v
              (* Default: only a roaming parameter moves its argument; any other pairing, a new type
                 included, moves nothing. *)
              | _ -> acc)
            acc items
      (* Default: only a resolved call has items to move; any other node, a new one included, moves
         through its parts, which the walk visits. *)
      | _ -> acc
    in
    List.fold_left writes_part acc (Traverse.parts e)
  and writes_part acc = function
    | Traverse.Same x -> writes_expr acc x
    | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> writes_block acc b
    | Traverse.Lambda _ -> acc
  and writes_block acc (b : T.Block.t) = List.fold_left writes_stat acc b.T.Block.stats
  and writes_stat acc (s : T.Stat.t) =
    match s.T.Stat.node with
    | T.Stat.Assign { target; value } -> (
        let acc = writes_expr acc value in
        (* The expressions that locate the destination run too:
           `xs[ys!grow()] = v`. *)
        let acc = List.fold_left writes_part acc (Traverse.parts target) in
        (* Default: only [Reference] marks a reference; every other type, a new one included, is
           held as an owner, so assigning it moves the value. *)
        let acc = match target.T.Expr.ty with Ty.Reference _ -> acc | _ -> moved acc value in
        match (target.T.Expr.ty, target.T.Expr.node) with
        (* Repointing a reference writes no place it names. *)
        | Ty.Reference _, T.Expr.Var _ -> acc
        (* An `&` field repointed writes the field's own storage, inside
           the object that holds it. *)
        | Ty.Reference _, (T.Expr.Field { target = holder; _ } | T.Expr.Subscript { target = holder; _ }) -> (
            match Spawns.place_of target with
            | Some p ->
                let at = if through_reference target then None else resolve p in
                { expr = target; at; ty = holder.T.Expr.ty; runs = None; behind = false } :: acc
            | None -> acc)
        (* Default: an assignment to any other target, a new node included, records the target as
           a place written. *)
        | _ -> ( match claim target with Some c -> c :: acc | None -> acc))
    | T.Stat.Let { local = { T.Local.ty = Ty.Reference _; _ }; value } | T.Stat.Return value ->
        writes_expr acc value
    (* Default: a binding of a local of any type other than a reference, a new one included, moves
       its value and writes through it. *)
    | T.Stat.Let { value; _ } -> moved (writes_expr acc value) value
    (* Default: every other statement, a new one included, writes through each of its expressions in
       written order. *)
    | _ -> List.fold_left writes_expr acc (Traverse.stat_exprs s)
  (* An owner read from a place into owning storage moves out of it. *)
  and moved acc (v : T.Expr.t) =
    match v.T.Expr.ty with
    | Ty.Reference _ -> acc
    | t when Type_decls.is_reference env (Ty.strip_mode t) -> (
        match claim v with Some c -> c :: acc | None -> acc)
    (* Default: only an owner of a reference type is claimed when it moves; every other type, a new
       one included, moves nothing this check tracks. *)
    | _ -> acc
  in
  let report_write (w : claim) (b : claim) why overlaps =
    Env.error env w.expr.T.Expr.span
      (Cite.spec "memory.md" [ "2.9.1" ] @@ Printf.sprintf
         "this writes %s, which %s %s, %s: nothing else in a call writes what the call borrows"
         (if w.runs <> None then "whatever the block passed in writes" else describe w)
         overlaps (describe b) why)
  in
  (* A write [w] by the `mut` subject of what the call borrows as [b]. *)
  let report_subject_write b w =
    settle_verdict (verdict w b) (fun overlaps ->
        Env.error env b.expr.T.Expr.span
          (Cite.spec "memory.md" [ "2.9.1" ] @@ Printf.sprintf
             "%s is borrowed by this call, and its `mut` subject %s %s it: nothing else in a call \
              writes what the call borrows"
             (describe b)
             (describe { w with behind = false })
             (if w.behind then "reaches, through a reference it holds, what may hold" else overlaps)))
  in
  (* The places block argument [a] writes while it runs during the call. *)
  let block_writes a =
    match (a, runs_of a) with
    | T.Arg.Block blk, _ -> writes_block [] blk
    | _, Some r -> [ r ]
    | _ -> []
  in
  let report_block_writes lent (_, _, a) =
    let ws = block_writes a in
    List.iter
      (fun (_, b) ->
        List.iter
          (fun w -> settle_verdict (verdict w b) (report_write w b "which this call borrows"))
          ws)
      lent
  in
  (* Argument [j], written after the argument borrowed as [b], runs while [b] is
     already lent. [later j i] compares the written positions of the
     arguments for parameters [j] and [i]: the entries of a field constructor
     name their fields in any order. A take of the borrowed place itself is
     reported by the moves analysis instead (lifetimes.md §1.5). *)
  let check_later_argument ~later (i, b) (j, ty, a) =
    match a with
    | T.Arg.Value v when later j i ->
        let ws = writes_expr [] v in
        let ws =
          match ty with
          | Ty.Roaming _ ->
              List.filter
                (fun (w : claim) -> not (w.at <> None && equal_places w.at b.at))
                (moved [] v)
              @ ws
          (* Default: only a value binder moves its scrutinee; any other binder keeps the writes as
             they were. *)
          | _ -> ws
        in
        List.iter
          (fun w ->
            settle_verdict (verdict w b)
              (report_write w b "which an earlier argument of this call borrows"))
          ws
    | _ -> ()
  in
  (* The claims the callee keeps apart from the `&` argument [pv]: the writes
     of argument [o], which is the subject the callee writes or a block the
     callee runs. The callee's own writes through the subject's `&` fields
     were checked in the callee's body. *)
  let apart_writes ~is_method ~arg (pv : T.Expr.t) o =
    match arg o with
    | T.Arg.Value s when o = 0 && is_method -> Option.to_list (claim s)
    | T.Arg.Block blk -> writes_block [] blk
    | a -> (
        match runs_of a with
        | Some r -> [ r ]
        | None -> [ { expr = pv; at = None; ty = pv.T.Expr.ty; runs = Some (-1); behind = false } ])
  in
  let report_apart ~is_method (pv : T.Expr.t) o n w =
    settle_verdict (verdict w n) (fun overlaps ->
        Env.error env pv.T.Expr.span
          (Cite.spec "memory.md" [ "2.9.1" ] @@ Printf.sprintf
             "%s is passed to an `&` parameter this call reads through while %s, and the two may \
              overlap: nothing else in a call writes what the call borrows"
             (match Spawns.place_of pv with
             | Some pl -> Spawns.describe pl
             | None -> "this reference")
             (if o = 0 && is_method then "it writes its subject"
              else "it runs a block that writes it")))
  in
  let check_apart ~is_method ~arg (p, o) =
    match arg p with
    | T.Arg.Value pv ->
        let n = named pv in
        List.iter (report_apart ~is_method pv o n) (apart_writes ~is_method ~arg pv o)
    | T.Arg.Block _ -> ()
  in
  let check_call (e : T.Expr.t) =
    match params_of e with
    | Some (is_method, is_mut, indexed, apart) ->
        let subject =
          match (is_method, indexed) with
          | true, (0, _, T.Arg.Value s) :: _ -> Option.map (fun c -> (0, c)) (claim s)
          | _ -> None
        in
        let borrowed =
          List.filter_map
            (fun (i, ty, a) ->
              match a with
              | T.Arg.Value v when i > 0 || not is_method ->
                  if borrows ty v.T.Expr.ty then Option.map (fun c -> (i, c)) (claim v) else None
              | _ -> None)
            indexed
        in
        (* The `mut` subject writes its place for the whole call. *)
        (match (subject, indexed) with
        | Some _, (_, _, T.Arg.Value s) :: _ when is_mut ->
            let ws = subject_writes s in
            List.iter (fun (_, b) -> List.iter (report_subject_write b) ws) borrowed
        | _ -> ());
        (* A block argument runs during the call. *)
        List.iter (report_block_writes (Option.to_list subject @ borrowed)) indexed;
        (* An argument written later runs while the borrow is already lent. *)
        let positions = Hashtbl.create 8 in
        List.iteri
          (fun pos (j, _, _) -> if not (Hashtbl.mem positions j) then Hashtbl.add positions j pos)
          indexed;
        let later j i =
          Option.compare Int.compare (Hashtbl.find_opt positions j) (Hashtbl.find_opt positions i) > 0
        in
        List.iter (fun borrow -> List.iter (check_later_argument ~later borrow) indexed) borrowed;
        (* The pairs the callee needs kept apart: an `&T` argument and the
           subject the callee writes, or an `&T` argument and a block the
           callee runs. *)
        let arg i = match List.find_opt (fun (j, _, _) -> j = i) indexed with Some (_, _, a) -> a | None -> T.Arg.Value e in
        Needs.iter (check_apart ~is_method ~arg) apart
    | _ -> ()
  in
  (* A write [w] in an arm whose binder names the payload of the scrutinee
     [s]. *)
  let report_binder_write s (binder : T.Local.t) w =
    settle_verdict (verdict w s) (fun overlaps ->
        Env.error env w.expr.T.Expr.span
          (Cite.spec "adt.md" [ "5.1" ] @@ Printf.sprintf
             "this writes %s, which %s the scrutinee %s while `%s` names its payload: an arm with \
              a binder writes its scrutinee only through the binder"
             (if w.runs <> None then "whatever the block passed in writes" else describe w)
             overlaps (describe s) binder.T.Local.name))
  in
  let check_arm pos s (arm : T.Arm.t) =
    match List.assoc_opt pos (Bindings.arm_positions arm) with
    | Some binder -> List.iter (report_binder_write s binder) (writes_block [] arm.T.Arm.body)
    | None -> ()
  in
  (* A binder names its payload for the whole arm. *)
  let check_match (m : T.Match.t) =
    List.iteri
      (fun pos (scrutinee : T.Expr.t) ->
        match claim scrutinee with
        | None -> ()
        | Some s -> List.iter (check_arm pos s) m.T.Match.arms)
      m.T.Match.scrutinees
  in
  (* A lambda's body is checked here too, though it has a frame of its own:
     its calls borrow as any call does. *)
  Traverse.iter
    ~expr:(fun e ->
      check_call e;
      (* Default: only a match has arms whose borrows this check compares; every other node, a new
         one included, borrows as any call does. *)
      match e.T.Expr.node with T.Expr.Match m -> check_match m | _ -> ())
    start;
  !needs

(* A body's parameters, each by its index in the signature. *)
let roles (params : T.Parameter.t list) =
  List.map
    (fun (q : T.Parameter.t) ->
      let p = q.T.Parameter.local and i = q.T.Parameter.index in
      ( p,
        match p.T.Local.ty with
        | _ when q.T.Parameter.subject -> Subject
        | Ty.Reference _ -> Ref i
        | Ty.Concept (Ty.Block _) -> Block_param i
        (* Default: only [Reference] and a block concept mark these roles; every other type, a new
           one included, is an ordinary parameter. *)
        | _ -> Other ))
    params

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Provenance
  | `Types ]

(* Every verb's needs first, to a fixed point, since verbs may call each
   other in a cycle; then every body once more to report. *)
let run (env : reads Env.t) (p : T.Program.t) =
  let summaries = Fixpoint.create ~empty:Needs.empty ~union:Needs.union ~equal:Needs.equal in
  (* Every body: a verb's and a subscript's, each instance included, with
     its parameters and a summary its callers read, and each value of a
     constant, an enum map or a default. Such a value has no summary, so its
     parameters take no role: a parameter's role lets a clash become a
     requirement on the callers (Apart_if), and a value would drop that
     requirement, so the clash is reported in the value instead. *)
  let verbs =
    List.concat_map
      (fun (b : Bodies.t) ->
        let env = Bodies.env env b in
        match (b.Bodies.form, Bodies.code b) with
        | Bodies.Subscript { place; _ }, _ when Option.is_none b.Bodies.instance -> [ (None, [], `Expr place, env) ]
        | Bodies.Subscript { place; _ }, _ -> [ (Some b.Bodies.decl, roles (Bodies.params b), `Expr place, env) ]
        | _, Bodies.Block body -> [ (Some b.Bodies.decl, roles (Bodies.params b), `Block body, env) ]
        | _, (Bodies.Value _ | Bodies.Entries _) -> List.map (fun v -> (None, [], `Expr v, env)) (Bodies.values b))
      (Bodies.all p)
  in
  Fixpoint.settle summaries verbs (fun ~report (decl, params, start, env) ->
      let needs = walk env summaries ~report ~params start in
      Option.iter (fun d -> Fixpoint.add summaries d needs) decl)
