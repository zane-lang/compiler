(* Spawn safety (concurrency.md §4.2–4.3): an analysis over the finished TST
   (docs/design/semantics.md D1).

   A spawned `mut` call writes its subject, so the subject must be a value
   (§4.2). The spawn's borrow of the subject's location lasts until the block
   the spawn is written in drains, which waits for the call (§4.1). While the
   borrow lasts, no other spawned call may borrow an overlapping location, and
   the block and the blocks inside it may not touch an overlapping location
   (§4.3). A spawn in a block that runs more than once must take its subject
   from storage declared in that block, so each run borrows a location of its
   own.

   A spawn whose value is read where it is written is waited for at once, so
   its borrow ends where it began; only a spawn written as a statement, or
   bound by a `let`, keeps its borrow.

   Such a lasting spawn is also lent every owner it is passed, directly or
   through a reference, and may read that owner until the same drain, and the
   block may not write it directly, through a `!` call, by moving it, or
   through a reference that may name it (§4.3).

   A write through a reference is a write of every place the reference may
   name. The checker follows an `&` local along the body: a binding points it
   where its value points, and after a block that may not run, the local may
   point where it pointed before the block or where the block left it. A block
   that runs more than once is walked until those places stop growing. Each
   arm of a `match` starts where the scrutinees left the walk. A `match`
   binder is the payload of its scrutinee. A lasting spawn's handler is
   checked where the spawn may settle, at a read of its local or where its
   block ends, against the loans live there. A local that a spawn's handler
   binds again names every place it is bound to anywhere in the body. A
   place the checker cannot locate -- one behind an `&` field, or a call's
   result -- is any place of a matching type among those a reference may
   reach: a place outside the body, reached from a parameter, or a place the
   body owns once a reference to it has escaped into storage the checker
   does not follow. A reference that may name a located place or an
   unlocated one keeps both.

   Two places from two of the verb's parameters are one owner only if the
   caller passes one for both. The body records such a pair in the verb's
   summary ([Needs]) instead of reporting it, and each call checks the
   places its arguments named where each was evaluated, so the summaries are
   computed to a fixed point over every body. *)

module T = Nodes
module S = Signature

(* A place: the local it is reached through, and the path from there. *)
type place = { local : T.Local.t; path : Read_only.step list }

(* Two places overlap when one's path is a prefix of the other's. The checker
   does not tell elements apart, so two subscripts of one list overlap. *)
let overlap a b =
  let rec prefix x y =
    match (x, y) with
    | [], _ | _, [] -> true
    | s :: xs, t :: ys -> s = t && prefix xs ys
  in
  a.local.T.Local.id = b.local.T.Local.id && prefix a.path b.path

let place_of e = Option.map (fun (local, path) -> { local; path }) (Read_only.place e)

let describe p =
  let step = function
    | Read_only.Field f -> "." ^ f
    | Read_only.Case c -> "." ^ c
    | Read_only.Elem -> "[]"
  in
  "`" ^ p.local.T.Local.name ^ String.concat "" (List.map step p.path) ^ "`"

(* The types a type holds through owning edges: its members, the type a
   distinct type wraps, and a list's or fixed array's elements. A reference
   member holds no type this way. *)
let members env (t : Ty.t) =
  match t with
  | Ty.Named (tid, args) -> (
      match Type_decls.type_info_of_id env tid with
      | Some info -> (
          let sub = Ty.instantiate info.Env.params args in
          match info.Env.definition with
          | Some (Env.Struct fs | Env.Variant fs) -> List.map (fun (_, m) -> sub m) fs
          | Some (Env.Distinct u) -> [ sub u ]
          | _ -> [])
      | _ -> [])
  | Ty.Intrinsic { name = "List" | "ListRef"; args = [ Ty.Type e ]; _ } -> [ e ]
  | Ty.Intrinsic { name = "ArrayRef"; args = Ty.Type e :: _; _ } -> [ e ]
  | _ -> []

(* Whether a value of type [outer] may hold a value of type [inner]. *)
let rec contains env ?(seen = []) outer inner =
  Ty.equal outer inner
  || (not (List.exists (Ty.equal outer) seen))
     && List.exists
          (fun m ->
            (match m with Ty.Reference _ -> false | _ -> true)
            && contains env ~seen:(outer :: seen) m inner)
          (members env outer)

(* The types a place passes through, from the place itself to its root. *)
let rec chain (e : T.Expr.t) =
  Ty.strip_mode e.T.Expr.ty
  ::
  (match e.T.Expr.node with
  | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } | T.Expr.Case_read { target; _ }
    ->
      chain target
  | _ -> [])

(* A path that steps through an `&` field reaches an object outside the tree
   its root names, so the root does not determine which place the path
   reaches. *)
let rec through_reference (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } | T.Expr.Case_read { target; _ }
    -> (
      match (target.T.Expr.ty, target.T.Expr.node) with
      | Ty.Reference _, T.Expr.Var _ -> false
      | Ty.Reference _, _ -> true
      | _ -> through_reference target)
  | _ -> false

(* The types a value of type [t] reaches through `&` fields, at any depth,
   where [members] gives a type's members. Type_decls rejects a type that
   holds itself at a growing argument (generics.md §2.4), which is the only
   kind of type whose members lead to ever new types. A walk that keeps
   growing (Ty.Growth) therefore shows Type_decls missed such a type: an
   internal error, not a hang. *)
let reached_through_references ~members t =
  let seen = Hashtbl.create 16 in
  let rec go path acc t =
    if Hashtbl.mem seen t then acc
    else
      let path =
        match Ty.Growth.step path t with
        | Some path -> path
        | None ->
            Diagnostic.bug
              (Printf.sprintf "spawns: the members of `%s` grow without end" (Ty.to_string t))
      in
      Hashtbl.replace seen t ();
      List.fold_left
        (fun acc m ->
          match m with
          | Ty.Reference r ->
              let acc = if List.exists (Ty.equal r) acc then acc else r :: acc in
              go path acc r
          | m -> go path acc m)
        acc (members t)
  in
  go Ty.Growth.start [] (Ty.strip_mode t)

let behind_references env t = reached_through_references ~members:(members env) t

(* The places a reference or a write may be: the places the checker can
   locate, and whether it may also be a place the checker cannot locate. *)
type at = { known : place list; unknown : bool }

let only known = { known; unknown = false }
let nowhere = only []
let unknown = { known = []; unknown = true }
let same_place a b = a.local.T.Local.id = b.local.T.Local.id && a.path = b.path

let union (a : at) (b : at) : at =
  {
    known = a.known @ List.filter (fun y -> not (List.exists (same_place y) a.known)) b.known;
    unknown = a.unknown || b.unknown;
  }

let equal_places (a : at) (b : at) =
  a.unknown = b.unknown
  && List.length a.known = List.length b.known
  && List.for_all (fun x -> List.exists (same_place x) b.known) a.known

(* An owner lent to a spawn: the places it may be, its type, the argument
   it was lent through, and the number of the spawn it was lent to. *)
type lend = { at : at; lent : Ty.t; through : T.Expr.t; by : int }

(* A place as written, the places it may be, the type of the value it holds,
   and the number of the spawn holding it, or 0 for a claim no spawn
   holds. *)
type claim = { written : place; at : at; ty : Ty.t; held : int }

(* A block being walked: the locals declared in it, whether it runs more than
   once, and the borrows that spawns in the block hold until the block
   drains. *)
type frame = {
  declared : (int, unit) Hashtbl.t;
  often : bool;
  mutable borrows : claim list;
  mutable lends : lend list;
}

(* A spawn's handler not yet run: the number of its spawn, and the frame of
   the block it ends with. *)
type pending = { handler : T.Block.t; spawn : int; home : frame }

(* A part of an expression to walk, with whether a block argument runs more
   than once. *)
type piece = Plain of Traverse.part | Run of T.Block.t * bool

(* The parts of a place other than the place it is reached through: a
   subscript's index, and a case read's handler. *)
let rec beside (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } -> beside target
  | T.Expr.Subscript { target; args; _ } ->
      List.map (fun a -> Traverse.Same a) args @ beside target
  | T.Expr.Case_read { target; handler; _ } -> Traverse.Handler handler.T.Handler.body :: beside target
  | _ -> []

(* Every statement and expression in [b], lambdas and handlers included. *)
let rec scan_block ~stat ~expr (b : T.Block.t) = List.iter (scan_stat ~stat ~expr) b.T.Block.stats

and scan_stat ~stat ~expr s =
  stat s;
  List.iter (scan_expr ~stat ~expr) (Traverse.stat_exprs s)

and scan_expr ~stat ~expr e =
  expr e;
  List.iter
    (function
      | Traverse.Same x -> scan_expr ~stat ~expr x
      | Traverse.Arm b | Traverse.Handler b | Traverse.Block b | Traverse.Lambda b ->
          scan_block ~stat ~expr b)
    (Traverse.parts e)

(* The `&` local a statement binds again, if any. *)
let rebinding (s : T.Stat.t) =
  match s.T.Stat.node with
  | T.Stat.Assign
      { target = { T.Expr.ty = Ty.Reference _; node = T.Expr.Var (T.Name_ref.Local l); _ }; _ } ->
      Some l
  | _ -> None

let rebinds (b : T.Block.t) =
  let found = ref false in
  scan_block ~stat:(fun s -> if Option.is_some (rebinding s) then found := true) ~expr:ignore b;
  !found

let is_mut_call env (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee; args = T.Arg.Value _ :: _; _ } -> (
      match Env.signature_of env callee with Some sg -> sg.S.is_mut | None -> false)
  | T.Expr.Call_value { callee = { T.Expr.ty = Ty.Verb v; _ }; args = T.Arg.Value _ :: _; _ } ->
      Option.is_some v.Ty.this_ && v.Ty.is_mut
  | _ -> false

(* The most steps a followed path keeps. *)
let depth = 8

(* Each pair of parameter positions whose arguments a verb's callers must
   keep from naming one owner: the body lends what one of them reaches to a
   spawned call and touches what the other reaches while the loan lasts, and
   only the caller knows whether the two are one owner. Positions count the
   parameters that take an argument, the subject first. *)
module Needs = Set.Make (struct
  type t = int * int

  let compare = compare
end)

let summary_of summaries (r : T.Verb_ref.t) =
  match r.T.Verb_ref.owner with
  | S.Declared id -> Fixpoint.read summaries id
  | S.Intrinsic _ -> Needs.empty

(* Whether an argument fills a parameter of the instance called, rather than
   a binding parameter's type or number. *)
let takes_a_parameter ((p : S.param), a) =
  Option.is_none p.S.binds
  && match a with T.Arg.Value { T.Expr.node = T.Expr.Type_arg _; _ } -> false | _ -> true

(* The arguments of a call to a declared verb, by the positions its summary
   counts, with the verb's summary. *)
let passed env summaries (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } -> (
      match Env.signature_of env callee with
      | Some sg when List.length sg.S.params = List.length args ->
          let values =
            List.filter_map
              (fun (p, a) ->
                if takes_a_parameter (p, a) then
                  Some (match a with T.Arg.Value v -> Some v | T.Arg.Block _ -> None)
                else None)
              (List.combine sg.S.params args)
          in
          Some (callee, values, summary_of summaries callee)
      | _ -> None)
  | T.Expr.Construct_fields { ctor; fields; _ } -> (
      match Env.signature_of env ctor with
      | Some sg ->
          (* An entry the call omits is filled by its default, a value of its
             own. *)
          let declared = List.filter (fun (p : S.param) -> Option.is_none p.S.binds) sg.S.params in
          let values =
            List.map
              (fun (p : S.param) ->
                Option.map
                  (fun (f : T.Field_value.t) -> f.T.Field_value.value)
                  (List.find_opt (fun (f : T.Field_value.t) -> f.T.Field_value.name = p.S.name) fields))
              declared
          in
          Some (ctor, values, summary_of summaries ctor)
      | None -> None)
  (* An operator's parameters take its operands in declared order, which a
     swapped operator writes the other way round. *)
  | T.Expr.Op { impl = { T.Verb_ref.owner = S.Declared _; _ } as impl; left; right; swapped; _ } ->
      let values = if swapped then [ Some right; Some left ] else [ Some left; Some right ] in
      Some (impl, values, summary_of summaries impl)
  | _ -> None

let walk_body env multi summaries ~report:reporting ~(params : T.Local.t list) (body : T.Block.t) =
  let report = ref reporting in
  (* The position of each of the verb's parameters, and the pairs of them
     the body needs its callers to keep apart. A lambda's parameter has no
     position: no summary reaches the callers of a function value. *)
  let position = Hashtbl.create 8 in
  List.iteri (fun i (l : T.Local.t) -> Hashtbl.replace position l.T.Local.id i) params;
  let needs = ref Needs.empty in
  (* A handler is walked at every point where it may run, so one error may
     be found more than once. *)
  let reported = Hashtbl.create 8 in
  let error span message =
    if !report && not (Hashtbl.mem reported (span, message)) then begin
      Hashtbl.replace reported (span, message) ();
      Env.error env span message
    end
  in
  let quietly f =
    let was = !report in
    report := false;
    f ();
    report := was
  in
  (* The locals that name storage outside the body: the parameters of the verb
     and of its lambdas, other than a `^T` one, which moves in. *)
  let outside = Hashtbl.create 8 in
  let from_outside (l : T.Local.t) =
    if not (Ty.is_roaming l.T.Local.ty) then Hashtbl.replace outside l.T.Local.id ()
  in
  List.iter from_outside params;
  (* The `&` locals bound again anywhere, and those bound again in a spawn's
     handler. The handler runs where the spawn settles, a point the walk
     cannot place, so such a local may name any place it is ever bound to. *)
  let rebound = Hashtbl.create 8 and restless = Hashtbl.create 8 in
  let handlers (e : T.Expr.t) =
    List.filter_map (function Traverse.Handler b -> Some b | _ -> None) (Traverse.parts e)
  in
  let spawned (e : T.Expr.t) =
    let inner = match e.T.Expr.node with T.Expr.Spawn inner -> inner | _ -> e in
    List.iter
      (scan_block
         ~stat:(fun s ->
           Option.iter (fun (l : T.Local.t) -> Hashtbl.replace restless l.T.Local.id l) (rebinding s))
         ~expr:ignore)
      (handlers inner)
  in
  scan_block
    ~stat:(fun s ->
      Option.iter (fun (l : T.Local.t) -> Hashtbl.replace rebound l.T.Local.id l) (rebinding s);
      match s.T.Stat.node with T.Stat.Spawn e -> spawned e | _ -> ())
    ~expr:(fun e ->
      match e.T.Expr.node with
      | T.Expr.Lambda { params; _ } -> List.iter from_outside params
      | T.Expr.Spawn _ -> spawned e
      | _ -> ())
    body;
  (* Where each `&` local may point at the current point of the walk, and the
     payload each `match` binder is. *)
  let origins : (int, at) Hashtbl.t = Hashtbl.create 8 in
  let aliases : (int, at) Hashtbl.t = Hashtbl.create 8 in
  (* The handlers of lasting spawns that have not settled yet, by the local
     bound to the spawn's result, or by the negated number of a spawn bound
     to none. A spawn settles at the first read of its local, or else where
     its block ends (concurrency.md §3.3), and its handler runs there. *)
  let waiting : (int, pending) Hashtbl.t = Hashtbl.create 8 in
  let spawns = ref 0 in
  (* The arguments whose places a call's needs compare, and the places each
     named when it was evaluated. *)
  let watched = ref [] and captured = ref [] in
  (* The places the body owns that a reference to has been stored where the
     checker does not follow it: in a field, an element, or a call's result. *)
  let escaped = ref [] in
  (* Every place each `&` local is bound to anywhere in the body, gathered by
     the quiet walks before the reporting walk. *)
  let ever : (int, at) Hashtbl.t = Hashtbl.create 8 in
  let escape (a : at) =
    List.iter
      (fun p -> if not (List.exists (same_place p) !escaped) then escaped := p :: !escaped)
      a.known
  in
  let bind (l : T.Local.t) (o : at) =
    Hashtbl.replace origins l.T.Local.id o;
    let was = Option.value ~default:nowhere (Hashtbl.find_opt ever l.T.Local.id) in
    Hashtbl.replace ever l.T.Local.id (union was o)
  in
  (* A followed path is cut at [depth] steps, so a binding through the bound
     local itself, such as `r = r.next` in a loop, cannot make the places grow
     without end. A cut path names a bigger place than the real path, which
     can only make the analysis stricter. *)
  let extend (a : at) path =
    { a with known = List.map (fun o -> { o with path = Read_only.cut depth (o.path @ path) }) a.known }
  in
  let is_outside p = Hashtbl.mem outside p.local.T.Local.id in
  (* Every place an `&` local may name at a point the walk does not place:
     its parameter's root, and every place it is bound to. *)
  let anywhere (l : T.Local.t) : at =
    union
        (only (if is_outside { local = l; path = [] } then [ { local = l; path = [] } ] else []))
        (Option.value ~default:nowhere (Hashtbl.find_opt ever l.T.Local.id))
  in
  let resolve p : at =
    let l = p.local in
    match l.T.Local.ty with
    | Ty.Reference _ ->
        if Hashtbl.mem restless l.T.Local.id then extend (anywhere l) p.path
        else (
          match Hashtbl.find_opt origins l.T.Local.id with
          | Some o -> extend o p.path
          (* An `&T` parameter is a root of its own, outside the body. *)
          | None -> if Hashtbl.mem outside l.T.Local.id then only [ p ] else unknown)
    | _ -> (
        match Hashtbl.find_opt aliases l.T.Local.id with Some a -> extend a p.path | None -> only [ p ])
  in
  (* The storage a place expression names. *)
  let slot (e : T.Expr.t) =
    if through_reference e then unknown
    else match place_of e with Some p -> resolve p | None -> unknown
  in
  (* The places a reference-typed expression names, or the place a value is
     taken from. *)
  let origin (e : T.Expr.t) =
    match (e.T.Expr.ty, e.T.Expr.node) with
    | Ty.Reference _, T.Expr.Var (T.Name_ref.Local l) -> resolve { local = l; path = [] }
    | Ty.Reference _, _ -> unknown
    | _ -> slot e
  in
  (* Whether a reference the checker cannot follow may reach the known place
     [x]. *)
  let reachable x = is_outside x || List.exists (overlap x) !escaped in
  (* Whether two claims on storage may overlap. Two places with one root
     overlap by their paths; two roots outside the body may be one object;
     a root the body owns is apart from every other root. A place the
     checker cannot locate may be any place outside the body or any place
     that escaped, and [by_type] decides whether it meets one. *)
  (* Places from two of the verb's parameters may be one owner only if the
     caller passes one owner for both, so the pair becomes a need the callers
     check, and the two places are apart here. *)
  let meet ~by_type (a : at) (b : at) =
        let wanted = ref [] in
        let clash =
          List.exists
            (fun x ->
              List.exists
                (fun y ->
                  if x.local.T.Local.id = y.local.T.Local.id then overlap x y
                  else if is_outside x && is_outside y && by_type () then
                    match
                      ( Hashtbl.find_opt position x.local.T.Local.id,
                        Hashtbl.find_opt position y.local.T.Local.id )
                    with
                    | Some i, Some j ->
                        wanted := (min i j, max i j) :: !wanted;
                        false
                    | _ -> true
                  else false)
                b.known)
            a.known
          (* A place the checker cannot locate may be any place outside the
             body or any place that escaped. *)
          || (a.unknown && List.exists reachable b.known && by_type ())
          || (b.unknown && List.exists reachable a.known && by_type ())
          || (a.unknown && b.unknown && by_type ())
        in
        if not clash then List.iter (fun n -> needs := Needs.add n !needs) !wanted;
        clash
  in
  let lent_name (l : lend) =
    match place_of l.through with
    | Some p -> describe p
    | None -> "`" ^ Ty.to_string l.through.T.Expr.ty ^ "`"
  in
  let lent_by frames ~(at : at) ~by_type =
    List.find_map (fun (f : frame) -> List.find_opt (fun (l : lend) -> meet ~by_type:(by_type l) at l.at) f.lends) frames
  in
  (* A write to the place [e], or a move out of it, while a spawn may still
     read an owner it was lent. *)
  let write ?(verb = "writes") frames (e : T.Expr.t) =
    match place_of e with
    | None -> ()
    | Some p -> (
        let types = chain e in
        let by_type (l : lend) () =
          contains env (Ty.strip_mode e.T.Expr.ty) l.lent
          || List.exists (fun c -> contains env l.lent c) types
        in
        match lent_by frames ~at:(slot e) ~by_type with
        | Some l ->
            error e.T.Expr.span
              (Printf.sprintf
                 "this %s %s, which may be part of an owner lent through %s to a spawned call \
                  that may read it until its block drains"
                 verb (describe p) (lent_name l))
        | None -> ())
  in
  (* A `!` call may write every place its subject reaches through `&`
     fields. *)
  let write_behind frames (subject : T.Expr.t) =
    let held = Ty.strip_mode subject.T.Expr.ty in
    List.iter
      (fun r ->
        let by_type (l : lend) () = contains env r l.lent || contains env l.lent r in
        match lent_by frames ~at:unknown ~by_type with
        | Some l ->
            error subject.T.Expr.span
              (Printf.sprintf
                 "this `!` call may write what %s reaches through a reference it holds, which may \
                  be part of an owner lent through %s to a spawned call that may read it until \
                  its block drains"
                 (match place_of subject with Some p -> describe p | None -> "its subject")
                 (lent_name l))
        | None -> ())
      (behind_references env held)
  in
  (* An owner read from a place into owning storage moves out of the place. *)
  let moved frames (e : T.Expr.t) =
    match e.T.Expr.ty with
    | Ty.Reference _ -> ()
    | t when Type_decls.is_reference env (Ty.strip_mode t) -> write ~verb:"moves" frames e
    | _ -> ()
  in
  (* A call or literal that may keep a reference it is given: in its result,
     or in its `mut` subject. *)
  let keeps (e : T.Expr.t) =
    match e.T.Expr.node with
    | T.Expr.Var _ | T.Expr.Field _ | T.Expr.Case_read _ | T.Expr.Map_read _ | T.Expr.Spawn _
    | T.Expr.Comptime _ | T.Expr.Match _ | T.Expr.Lambda _ ->
        false
    | _ -> (
        Read_only.carries env e.T.Expr.ty
        ||
        match e.T.Expr.node with
        | (T.Expr.Call { args = T.Arg.Value subject :: _; _ }
          | T.Expr.Call_value { args = T.Arg.Value subject :: _; _ })
          when is_mut_call env e ->
            Read_only.carries env (Ty.strip_mode subject.T.Expr.ty)
        | _ -> false)
  in
  (* Whether a value may be a reference: one already, or an owner of a
     reference type that an `&T` parameter or field mints one from. *)
  let referable (x : T.Expr.t) =
    match x.T.Expr.ty with
    | Ty.Reference _ -> true
    | t -> Type_decls.is_reference env (Ty.strip_mode t) && Option.is_some (place_of x)
  in
  let escape_value (x : T.Expr.t) = if referable x then escape (origin x) in
  let escapes (e : T.Expr.t) =
    if keeps e then
      List.iter
        (function
          | Traverse.Same x -> (
              match e.T.Expr.node with
              (* A subscript's target is where it reads, not a value kept. *)
              | T.Expr.Subscript { target; _ } when x == target -> ()
              | _ -> escape_value x)
          | _ -> ())
        (Traverse.parts e)
  in
  let claim ?(held = 0) (e : T.Expr.t) p =
    { written = p; at = slot e; ty = Ty.strip_mode e.T.Expr.ty; held }
  in
  (* The spawned `mut` call holding a borrow that [c] may overlap. *)
  let borrowed frames (c : claim) =
    List.find_map
      (fun f ->
        List.find_opt
          (fun (b : claim) ->
            meet
              ~by_type:(fun () -> contains env c.ty b.ty || contains env b.ty c.ty)
              c.at b.at)
          f.borrows)
      frames
  in
  let snapshot () = (Hashtbl.copy origins, Hashtbl.copy waiting) in
  let restore (o, w) =
    Hashtbl.reset origins;
    Hashtbl.iter (Hashtbl.replace origins) o;
    Hashtbl.reset waiting;
    Hashtbl.iter (Hashtbl.replace waiting) w
  in
  (* After a block that may not run, a local may point where it pointed
     before, and a handler that waited before may still wait. *)
  let join_with (o, w) =
    Hashtbl.iter
      (fun id was ->
        let now = Option.value ~default:was (Hashtbl.find_opt origins id) in
        Hashtbl.replace origins id (union was now))
      o;
    Hashtbl.iter (fun k h -> if not (Hashtbl.mem waiting k) then Hashtbl.replace waiting k h) w
  in
  let stable (o, w) =
    Hashtbl.length waiting = Hashtbl.length w
    && Hashtbl.fold
         (fun id was acc ->
           acc
           && match Hashtbl.find_opt origins id with Some now -> equal_places was now | None -> true)
         o true
  in
  (* A block that runs more than once starts each run where the last left a
     local, so its walk starts from every place a run may leave one, walked
     again until the places stop growing. Each round only adds places, and
     with paths cut there are finitely many, so the rounds end. *)
  let settle run =
    let rec round () =
      let entry = snapshot () in
      quietly run;
      join_with entry;
      if not (stable entry) then round ()
    in
    round ()
  in
  let rec block frames often (b : T.Block.t) =
    let before = snapshot () in
    let run () =
      let f = { declared = Hashtbl.create 8; often; borrows = []; lends = [] } in
      let frames = f :: frames in
      List.iter (stat frames) b.T.Block.stats;
      (* A spawn nothing has read settles where its block ends. *)
      let ending = Hashtbl.fold (fun k h acc -> if h.home == f then k :: acc else acc) waiting [] in
      List.iter (fun k -> run_handler frames k) (List.sort compare ending)
    in
    if often && rebinds b then settle run;
    run ();
    join_with before
  and stat frames (s : T.Stat.t) =
    match s.T.Stat.node with
    | T.Stat.Spawn e -> spawn frames ~keeps:true e
    | T.Stat.Let { local; value = { T.Expr.node = T.Expr.Spawn _; _ } as e } ->
        spawn frames ~keeps:true ~bound:local e;
        (match local.T.Local.ty with
        | Ty.Reference _ -> bind local unknown
        | _ -> ());
        declare frames local
    | T.Stat.Let { local; value } ->
        expr frames value;
        (match local.T.Local.ty with
        | Ty.Reference _ -> bind local (origin value)
        | _ -> moved frames value);
        declare frames local
    | T.Stat.Assign { target; value } ->
        expr frames value;
        (match (target.T.Expr.ty, target.T.Expr.node) with
        | Ty.Reference _, T.Expr.Var (T.Name_ref.Local l) ->
            (* A reference bound again points where the new value does. *)
            bind l (origin value)
        | _ ->
            write frames target;
            escape_value value;
            moved frames value);
        expr frames target
    | T.Stat.Return e ->
        expr frames e;
        moved frames e
    | T.Stat.Resolve e ->
        expr frames e;
        (* The value leaves through the expression the block belongs to,
           which the checker does not follow. *)
escape_value e
    | _ -> List.iter (expr frames) (Traverse.stat_exprs s)
  and declare frames (l : T.Local.t) =
    match frames with f :: _ -> Hashtbl.replace f.declared l.T.Local.id () | [] -> ()
  (* A place touched while a spawn holds an overlapping borrow. *)
  and touch frames (e : T.Expr.t) p =
    match borrowed frames (claim e p) with
    | Some { written = b; _ } ->
        error e.T.Expr.span
          (Printf.sprintf
             "%s is borrowed by a spawned `mut` call on %s, which holds it until its block \
              drains"
             (describe p) (describe b))
    | None -> ()
  (* The arguments a callee needs kept apart, checked where it is called.
     The check runs once the arguments are walked, against the places each
     named where it was evaluated. *)
  and apart (e : T.Expr.t) =
    match passed env summaries e with
    | Some (callee, values, wanted) when not (Needs.is_empty wanted) ->
        let given = List.filter_map Fun.id values in
        watched := given @ !watched;
        let before = List.map (fun v -> (v, origin v)) given in
        fun () ->
          watched := List.filter (fun v -> not (List.memq v given)) !watched;
          (* An argument the walk did not reach may name what it named
             before the walk or after. *)
          let named_at v =
            match List.assq_opt v !captured with
            | Some a -> a
            | None -> union (List.assq v before) (origin v)
          in
          separate callee values wanted named_at;
          captured := List.filter (fun (v, _) -> not (List.memq v given)) !captured
    | _ -> ignore
  and separate callee values wanted named_at =
    let argument i = Option.join (List.nth_opt values i) in
    (* An argument that is neither a place nor a reference is a value of its
       own, which no other argument names. *)
    let named (v : T.Expr.t) =
      match v.T.Expr.ty with Ty.Reference _ -> true | _ -> Option.is_some (place_of v)
    in
    let name (v : T.Expr.t) = match place_of v with Some p -> describe p | None -> "this argument" in
    Needs.iter
      (fun (i, j) ->
        match (argument i, argument j) with
        | Some a, Some b when named a && named b ->
            let ta = Ty.strip_mode a.T.Expr.ty and tb = Ty.strip_mode b.T.Expr.ty in
            let by_type () = contains env ta tb || contains env tb ta in
            if meet ~by_type (named_at a) (named_at b) then
              error b.T.Expr.span
                (Printf.sprintf
                   "%s and %s may name one owner, and `%s` needs the two kept apart: it, or a \
                    verb it calls, lends what one of them reaches to a spawned call and touches \
                    what the other reaches before the spawn's block drains (concurrency.md §4.3)"
                   (name a) (name b) callee.T.Verb_ref.name)
        | _ -> ())
      wanted
  and calls frames (e : T.Expr.t) =
    (* A `!` call writes its subject, and every place the subject reaches
       through `&` fields, and an owner passed to a `^T` parameter moves; a
       bare reference-type parameter borrows the owner instead (memory.md
       §2.9). *)
    escapes e;
    match e.T.Expr.node with
    | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } -> (
        match Env.signature_of env callee with
        | Some sg ->
            (match args with
            | T.Arg.Value subject :: _ when sg.S.is_mut ->
                write frames subject;
                write_behind frames subject
            | _ -> ());
            (match callee.T.Verb_ref.owner with
            | S.Declared _ when List.length sg.S.params = List.length args ->
                let filled =
                  List.map (fun ((q : Ty.param), a) -> (q.Ty.id, a)) callee.T.Verb_ref.instance
                in
                List.iter2
                  (fun (p : S.param) a ->
                    match a with
                    | T.Arg.Value v
                      when Ty.is_roaming p.S.ty
                           && Type_decls.is_reference env (Ty.strip_mode (Ty.subst filled p.S.ty)) ->
                        moved frames v
                    | _ -> ())
                  sg.S.params args
            | _ -> ())
        | None -> ())
    (* A call through a function value: its type marks a `mut` subject and
       each `^T` parameter. *)
    | T.Expr.Call_value { callee = { T.Expr.ty = Ty.Verb v; _ }; args; _ } ->
        (match args with
        | T.Arg.Value subject :: _ when is_mut_call env e ->
            write frames subject;
            write_behind frames subject
        | _ -> ());
        let tys = Option.to_list v.Ty.this_ @ v.Ty.params in
        if List.length tys = List.length args then
          List.iter2
            (fun t a ->
              match a with
              | T.Arg.Value v
                when Ty.is_roaming t && Type_decls.is_reference env (Ty.strip_mode t) ->
                  moved frames v
              | _ -> ())
            tys args
    | _ -> ()
  and expr frames (e : T.Expr.t) =
    reads frames e;
    let check = apart e in
    calls frames e;
    (match e.T.Expr.node with
    | T.Expr.Spawn _ -> spawn frames ~keeps:false e
    | T.Expr.Match m -> matched frames m
    | _ -> (
        match place_of e with
        | Some p ->
            touch frames e p;
            List.iter (fun x -> part frames (Plain x)) (beside e)
        | None -> List.iter (part frames) (parts e)));
    check ();
    if List.memq e !watched then captured := (e, origin e) :: !captured
  (* A read of a spawn's local settles the spawn, if nothing has yet. *)
  and reads frames (e : T.Expr.t) =
    match place_of e with
    | Some p when Hashtbl.mem waiting p.local.T.Local.id -> run_handler frames p.local.T.Local.id
    | _ -> ()
  (* The handler runs on abort, against every loan live where it runs other
     than its own spawn's, which has finished. *)
  and run_handler frames k =
    let h = Hashtbl.find waiting k in
    Hashtbl.remove waiting k;
    let others =
      List.map
        (fun f ->
          {
            f with
            borrows = List.filter (fun (c : claim) -> c.held <> h.spawn) f.borrows;
            lends = List.filter (fun (l : lend) -> l.by <> h.spawn) f.lends;
          })
        frames
    in
    settled others h.handler
  (* A binder is its scrutinee's payload for the whole arm: a write through
     it writes the scrutinee. *)
  and matched frames (m : T.Match.t) =
    List.iter (expr frames) m.T.Match.scrutinees;
    (* One arm runs, or the handler: each starts where the scrutinees left
       the walk, and the walk goes on from every place one may leave. *)
    let entry = snapshot () in
    let ends = ref [] in
    let alternative walk =
      restore entry;
      walk ();
      ends := snapshot () :: !ends
    in
    List.iter
      (fun (arm : T.Arm.t) ->
        alternative @@ fun () ->
        List.iteri
          (fun pos (pat : T.Pattern.t) ->
            match (pat.T.Pattern.binder, List.nth_opt m.T.Match.scrutinees pos) with
            | Some (b : T.Local.t), Some s -> (
                let case = [ Read_only.Case pat.T.Pattern.case ] in
                match (b.T.Local.ty, s.T.Expr.ty, place_of s) with
                (* A payload that is itself a reference names what it was
                   minted from, which the checker does not follow. *)
                | Ty.Reference _, _, _ -> Hashtbl.replace origins b.T.Local.id unknown
                | _, Ty.Reference _, _ -> Hashtbl.replace aliases b.T.Local.id (extend (origin s) case)
                | _, _, Some _ -> Hashtbl.replace aliases b.T.Local.id (extend (slot s) case)
                (* The payload of a temporary is storage of the binder's own. *)
                | _, _, None -> ())
            | _ -> ())
          arm.T.Arm.patterns;
        block frames false arm.T.Arm.body)
      m.T.Match.arms;
    Option.iter
      (fun (h : T.Handler.t) -> alternative (fun () -> block frames false h.T.Handler.body))
      m.T.Match.handler;
    restore entry;
    List.iter join_with !ends
  and parts (e : T.Expr.t) =
    (* A block argument runs more than once when its callee runs it more
       than once. *)
    match Repeats.call_parts env e with
    | Some (callee, args) ->
        (* A block's binder holds a value its callee passes, which may be
           any place the call's arguments name: what an `&` argument names,
           the place an argument is, and, for a binder that holds a
           reference, anything a reference inside such a place names
           (control-flow.md §2.5). *)
        let holds = Ty.is_ref in
        let passed refs =
          List.fold_left
            (fun acc a ->
              match a with
              | T.Arg.Value v when holds v.T.Expr.ty -> union acc (origin v)
              | T.Arg.Value v -> (
                  match place_of v with
                  | Some _ ->
                      union acc
                        (if refs && Read_only.carries env v.T.Expr.ty then union (slot v) unknown else slot v)
                  | None -> if refs then unknown else acc)
              | T.Arg.Block _ -> acc)
            nowhere args
        in
        List.iter
          (function
            | T.Arg.Block { T.Block.binder = Some l; _ } -> (
                match l.T.Local.ty with
                | Ty.Reference _ -> bind l (passed true)
                | _ -> Hashtbl.replace aliases l.T.Local.id (passed false))
            | _ -> ())
          args;
        let often =
          List.concat
            (List.mapi
               (fun i a ->
                 match a with
                 | T.Arg.Block b -> [ (b, Repeats.runs_often multi callee i) ]
                 | _ -> [])
               args)
        in
        List.map
          (function
            | Traverse.Block b -> Run (b, Option.value ~default:false (List.assq_opt b often))
            | p -> Plain p)
          (Traverse.parts e)
    | None -> List.map (fun p -> Plain p) (Traverse.parts e)
  and part frames = function
    | Run (b, often) -> block frames often b
    | Plain (Traverse.Same x) -> expr frames x
    | Plain (Traverse.Block b | Traverse.Arm b | Traverse.Handler b) -> block frames false b
    (* A lambda has a frame of its own, and captures nothing. *)
    | Plain (Traverse.Lambda b) -> block [] false b
  (* A spawn's handler runs where the spawn settles, so a reference bound
     again anywhere may name there any place it is ever bound to. *)
  and settled frames (h : T.Block.t) =
    let before = snapshot () in
    Hashtbl.iter (fun id l -> Hashtbl.replace origins id (anywhere l)) rebound;
    block frames false h;
    restore before
  and spawn frames ~keeps ?bound (e : T.Expr.t) =
    let inner = match e.T.Expr.node with T.Expr.Spawn inner -> inner | _ -> e in
    incr spawns;
    let number = !spawns in
    (* A lasting spawn's handler waits for the spawn to settle; any other
       spawn's result is read where it is written. *)
    let handle (h : T.Block.t) =
      match frames with
      | home :: _ when keeps ->
          let key = match bound with Some (l : T.Local.t) -> l.T.Local.id | None -> -number in
          Hashtbl.replace waiting key { handler = h; spawn = number; home }
      | _ -> settled frames h
    in
    match inner.T.Expr.node with
    | T.Expr.Call { callee; args = T.Arg.Value subject :: rest; handler }
      when (match Env.signature_of env callee with Some sg -> sg.S.is_mut | None -> false) ->
        escapes inner;
        let check = apart inner in
        let owner = match subject.T.Expr.ty with Ty.Reference t -> t | t -> t in
        let reference = Type_decls.is_reference env owner in
        if reference then
          error subject.T.Expr.span
            (Printf.sprintf
               "a spawned `mut` call writes its subject, and `%s` is a reference type: only a \
                value-typed subject may be written from spawned work"
               (Ty.to_string subject.T.Expr.ty));
        let p = place_of subject in
        (match p with
        | Some p -> (
            reads frames subject;
            (* An index or a case read's handler in the subject is read here. *)
            List.iter (fun x -> part frames (Plain x)) (beside subject);
            match borrowed frames (claim subject p) with
            | Some { written = b; _ } ->
                error subject.T.Expr.span
                  (Printf.sprintf
                     "%s overlaps %s, which a spawned `mut` call in this block or around it \
                      already borrows"
                     (describe p) (describe b))
            | None -> ())
        | None -> expr frames subject);
        List.iter
          (function T.Arg.Value v -> expr frames v | T.Arg.Block b -> block frames false b)
          rest;
        check ();
        Option.iter (fun (h : T.Handler.t) -> handle h.T.Handler.body) handler;
        if keeps && not reference then begin
          (* In a block that runs more than once, the subject must be
             declared in that block, or in a block inside it. *)
          (match (p, List.find_opt (fun f -> f.often) frames) with
          | Some p, Some _ ->
              let rec inside = function
                | [] -> false
                | f :: rest ->
                    Hashtbl.mem f.declared p.local.T.Local.id || ((not f.often) && inside rest)
              in
              if not (inside frames) then
                error subject.T.Expr.span
                  (Printf.sprintf
                     "this block runs more than once, so a spawned `mut` call in it takes its \
                      subject from storage declared in it, and %s is declared outside"
                     (describe p))
          | _ -> ());
          match (p, frames) with
          | Some p, f :: _ -> f.borrows <- claim ~held:number subject p :: f.borrows
          | _ -> ()
        end;
        if keeps then lend frames number (List.filter_map value rest)
    | T.Expr.Call { args; _ } ->
        let check = apart inner in
        calls frames inner;
        let handlers = ref [] in
        List.iter
          (function Plain (Traverse.Handler b) -> handlers := b :: !handlers | p -> part frames p)
          (parts inner);
        check ();
        List.iter handle (List.rev !handlers);
        if keeps then lend frames number (List.filter_map value args)
    | _ -> expr frames inner
  and value = function T.Arg.Value v -> Some v | T.Arg.Block _ -> None
  (* The owners a lasting spawn is passed, directly or through a reference,
     and every owner those reach through `&` fields. *)
  and lend frames by args =
    List.iter
      (fun (a : T.Expr.t) ->
        let add l = match frames with f :: _ -> f.lends <- l :: f.lends | [] -> () in
        let lent = Ty.strip_mode a.T.Expr.ty in
        (* An owner passed directly or through a reference is lent; a value
           of its own, such as a temporary, is not. *)
        (match a.T.Expr.ty with
        | Ty.Reference _ -> add { at = origin a; lent; through = a; by }
        | t when Type_decls.is_reference env t && Option.is_some (place_of a) ->
            add { at = origin a; lent; through = a; by }
        | _ -> ());
        (* What the argument reaches through `&` fields is lent, whether or
           not the argument is a place: `Grip(knob)` lends `knob`. *)
        List.iter (fun r -> add { at = unknown; lent = r; through = a; by }) (behind_references env lent))
      args
  in
  (* The first walks gather every place that escapes, which a reference the
     checker cannot follow may name anywhere in the body, and every place
     each `&` local is bound to, until neither grows; the last reports. *)
  let fresh () =
    Hashtbl.reset origins;
    Hashtbl.reset aliases;
    Hashtbl.reset waiting
  in
  let rec gather () =
    let escaped_before = List.length !escaped and ever_before = Hashtbl.copy ever in
    fresh ();
    quietly (fun () -> block [] false body);
    let grew =
      List.length !escaped <> escaped_before
      || Hashtbl.length ever <> Hashtbl.length ever_before
      || Hashtbl.fold
           (fun id now acc ->
             acc
             || not (equal_places now (Option.value ~default:nowhere (Hashtbl.find_opt ever_before id))))
           ever false
    in
    if grew then gather ()
  in
  gather ();
  fresh ();
  report := reporting;
  needs := Needs.empty;
  block [] false body;
  !needs

(* Every verb's needs first, to a fixed point, since verbs may call each
   other in a cycle; then every body once more to report. *)
let run env ~multi (p : T.Program.t) =
  let summaries = Fixpoint.create ~empty:Needs.empty ~union:Needs.union ~equal:Needs.equal in
  let plain f = f () in
  let verbs =
    List.concat_map
      (fun (pkg : T.Package.t) ->
        List.filter_map
          (fun (d : T.Decl.t) ->
            match d.T.Decl.node with
            | T.Decl.Verb { body = T.Decl.Checked { params; body }; _ } ->
                Some (d.T.Decl.id, params, body, plain)
            | _ -> None)
          pkg.T.Package.decls)
      p.T.Program.packages
    @ List.map
        (fun (i : T.Instance.t) ->
          (i.T.Instance.decl, i.T.Instance.params, i.T.Instance.body, fun f -> Env.in_instance env i f))
        p.T.Program.instances
  in
  Fixpoint.settle summaries verbs (fun ~report (decl, params, body, within) ->
      within (fun () ->
          let needs = walk_body env multi summaries ~report ~params body in
          Fixpoint.add summaries decl needs))
