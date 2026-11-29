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
   that runs more than once is walked until those places stop growing. A
   `match` binder is the payload of its scrutinee. A local that a spawn's
   handler binds again names every place it is bound to anywhere in the
   body. A place the checker cannot locate -- one behind an `&` field, or a
   call's result -- is any place of a matching type among those a reference
   may reach: a place outside the body, reached from a parameter, or a place
   the body owns once a reference to it has escaped into storage the checker
   does not follow. *)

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

(* The places a reference or a write may be: a list when the checker can
   locate it, [None] when it cannot. *)
type at = place list option

let same_place a b = a.local.T.Local.id = b.local.T.Local.id && a.path = b.path

let union (a : at) (b : at) : at =
  match (a, b) with
  | Some xs, Some ys -> Some (xs @ List.filter (fun y -> not (List.exists (same_place y) xs)) ys)
  | _ -> None

let equal_places (a : at) (b : at) =
  match (a, b) with
  | Some xs, Some ys ->
      List.length xs = List.length ys && List.for_all (fun x -> List.exists (same_place x) ys) xs
  | None, None -> true
  | _ -> false

(* An owner lent to a spawn: the places it may be, its type, and the argument
   it was lent through. *)
type lend = { at : at; lent : Ty.t; through : T.Expr.t }

(* A place as written, the places it may be, and the type of the value it
   holds. *)
type claim = { written : place; at : at; ty : Ty.t }

(* A block being walked: the locals declared in it, whether it runs more than
   once, and the borrows that spawns in the block hold until the block
   drains. *)
type frame = {
  declared : (int, unit) Hashtbl.t;
  often : bool;
  mutable borrows : claim list;
  mutable lends : lend list;
}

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

let walk_body env multi ~(params : T.Local.t list) (body : T.Block.t) =
  let report = ref true in
  let error span message = if !report then Env.error env span message in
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
  (* The places the body owns that a reference to has been stored where the
     checker does not follow it: in a field, an element, or a call's result. *)
  let escaped = ref [] in
  (* Every place each `&` local is bound to anywhere in the body, gathered by
     the quiet walks before the reporting walk. *)
  let ever : (int, at) Hashtbl.t = Hashtbl.create 8 in
  (* Set when those walks stop before the places stop growing: then a
     reference the checker cannot follow may reach any place. *)
  let lost = ref false in
  let escape (a : at) =
    Option.iter
      (List.iter (fun p -> if not (List.exists (same_place p) !escaped) then escaped := p :: !escaped))
      a
  in
  let bind (l : T.Local.t) (o : at) =
    Hashtbl.replace origins l.T.Local.id o;
    let was = Option.value ~default:(Some []) (Hashtbl.find_opt ever l.T.Local.id) in
    Hashtbl.replace ever l.T.Local.id (union was o)
  in
  let extend (a : at) path = Option.map (List.map (fun o -> { o with path = o.path @ path })) a in
  let is_outside p = Hashtbl.mem outside p.local.T.Local.id in
  (* Every place an `&` local may name at a point the walk does not place:
     its parameter's root, and every place it is bound to. *)
  let anywhere (l : T.Local.t) : at =
    if !lost then None
    else
      union
        (Some (if is_outside { local = l; path = [] } then [ { local = l; path = [] } ] else []))
        (Option.value ~default:(Some []) (Hashtbl.find_opt ever l.T.Local.id))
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
          | None -> if Hashtbl.mem outside l.T.Local.id then Some [ p ] else None)
    | _ -> (
        match Hashtbl.find_opt aliases l.T.Local.id with Some a -> extend a p.path | None -> Some [ p ])
  in
  (* The storage a place expression names. *)
  let slot (e : T.Expr.t) = if through_reference e then None else Option.bind (place_of e) resolve in
  (* The places a reference-typed expression names, or the place a value is
     taken from. *)
  let origin (e : T.Expr.t) =
    match (e.T.Expr.ty, e.T.Expr.node) with
    | Ty.Reference _, T.Expr.Var (T.Name_ref.Local l) -> resolve { local = l; path = [] }
    | Ty.Reference _, _ -> None
    | _ -> slot e
  in
  (* Whether a reference the checker cannot follow may reach the known place
     [x]. *)
  let reachable x = !lost || is_outside x || List.exists (overlap x) !escaped in
  (* Whether two claims on storage may overlap. Two places with one root
     overlap by their paths; two roots outside the body may be one object;
     a root the body owns is apart from every other root. Where the places
     are not known, [by_type] decides. *)
  let meet ~by_type (a : at) (b : at) =
    match (a, b) with
    | Some xs, Some ys ->
        List.exists
          (fun x ->
            List.exists
              (fun y ->
                if x.local.T.Local.id = y.local.T.Local.id then overlap x y
                else is_outside x && is_outside y && by_type ())
              ys)
          xs
    | Some xs, None | None, Some xs -> List.exists reachable xs && by_type ()
    | None, None -> by_type ()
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
        match lent_by frames ~at:None ~by_type with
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
  let claim (e : T.Expr.t) p = { written = p; at = slot e; ty = Ty.strip_mode e.T.Expr.ty } in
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
  let snapshot () = Hashtbl.copy origins in
  (* After a block that may not run, a local may point where it pointed
     before. *)
  let join_with before =
    Hashtbl.iter
      (fun id was ->
        let now = Option.value ~default:was (Hashtbl.find_opt origins id) in
        Hashtbl.replace origins id (union was now))
      before
  in
  let stable before =
    Hashtbl.fold
      (fun id was acc ->
        acc
        && match Hashtbl.find_opt origins id with Some now -> equal_places was now | None -> true)
      before true
  in
  (* A block that runs more than once starts each run where the last left a
     local, so its walk starts from every place a run may leave one. After a
     few rounds, a local whose places still grow may point anywhere. *)
  let settle run =
    let rec round n =
      let entry = snapshot () in
      quietly run;
      join_with entry;
      if not (stable entry) then
        if n = 0 then begin
          lost := true;
          Hashtbl.iter
            (fun id was ->
              match Hashtbl.find_opt origins id with
              | Some now when not (equal_places was now) -> Hashtbl.replace origins id None
              | _ -> ())
            entry
        end
        else round (n - 1)
    in
    round 4
  in
  let rec block frames often (b : T.Block.t) =
    let before = snapshot () in
    let run () =
      let f = { declared = Hashtbl.create 8; often; borrows = []; lends = [] } in
      let frames = f :: frames in
      List.iter (stat frames) b.T.Block.stats
    in
    if often && rebinds b then settle run;
    run ();
    join_with before
  and stat frames (s : T.Stat.t) =
    match s.T.Stat.node with
    | T.Stat.Spawn e -> spawn frames ~keeps:true e
    | T.Stat.Let { local; value = { T.Expr.node = T.Expr.Spawn _; _ } as e } ->
        spawn frames ~keeps:true e;
        (match local.T.Local.ty with
        | Ty.Reference _ -> bind local None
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
    | _ -> ()
  and expr frames (e : T.Expr.t) =
    calls frames e;
    match e.T.Expr.node with
    | T.Expr.Spawn _ -> spawn frames ~keeps:false e
    | T.Expr.Match m -> matched frames m
    | _ -> (
        match place_of e with
        | Some p ->
            touch frames e p;
            List.iter (fun x -> part frames (Plain x)) (beside e)
        | None -> List.iter (part frames) (parts e))
  (* A binder is its scrutinee's payload for the whole arm: a write through
     it writes the scrutinee. *)
  and matched frames (m : T.Match.t) =
    List.iter (expr frames) m.T.Match.scrutinees;
    List.iter
      (fun (arm : T.Arm.t) ->
        List.iteri
          (fun pos (pat : T.Pattern.t) ->
            match (pat.T.Pattern.binder, List.nth_opt m.T.Match.scrutinees pos) with
            | Some (b : T.Local.t), Some s -> (
                let case = [ Read_only.Case pat.T.Pattern.case ] in
                match (b.T.Local.ty, s.T.Expr.ty, place_of s) with
                (* A payload that is itself a reference names what it was
                   minted from, which the checker does not follow. *)
                | Ty.Reference _, _, _ -> Hashtbl.replace origins b.T.Local.id None
                | _, Ty.Reference _, _ -> Hashtbl.replace aliases b.T.Local.id (extend (origin s) case)
                | _, _, Some _ -> Hashtbl.replace aliases b.T.Local.id (extend (slot s) case)
                (* The payload of a temporary is storage of the binder's own. *)
                | _, _, None -> ())
            | _ -> ())
          arm.T.Arm.patterns;
        block frames false arm.T.Arm.body)
      m.T.Match.arms;
    Option.iter (fun (h : T.Handler.t) -> block frames false h.T.Handler.body) m.T.Match.handler
  and parts (e : T.Expr.t) =
    (* A block argument runs more than once when its callee runs it more
       than once. *)
    match Repeats.call_parts env e with
    | Some (callee, args) ->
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
    Hashtbl.reset origins;
    Hashtbl.iter (Hashtbl.replace origins) before
  and spawn frames ~keeps (e : T.Expr.t) =
    let inner = match e.T.Expr.node with T.Expr.Spawn inner -> inner | _ -> e in
    match inner.T.Expr.node with
    | T.Expr.Call { callee; args = T.Arg.Value subject :: rest; handler }
      when (match Env.signature_of env callee with Some sg -> sg.S.is_mut | None -> false) ->
        escapes inner;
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
        Option.iter (fun (h : T.Handler.t) -> settled frames h.T.Handler.body) handler;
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
          | Some p, f :: _ -> f.borrows <- claim subject p :: f.borrows
          | _ -> ()
        end;
        if keeps then lend frames (List.filter_map value rest)
    | T.Expr.Call { args; _ } ->
        calls frames inner;
        List.iter
          (function Plain (Traverse.Handler b) -> settled frames b | p -> part frames p)
          (parts inner);
        if keeps then lend frames (List.filter_map value args)
    | _ -> expr frames inner
  and value = function T.Arg.Value v -> Some v | T.Arg.Block _ -> None
  (* The owners a lasting spawn is passed, directly or through a reference,
     and every owner those reach through `&` fields. *)
  and lend frames args =
    List.iter
      (fun (a : T.Expr.t) ->
        let add l = match frames with f :: _ -> f.lends <- l :: f.lends | [] -> () in
        let passed () =
          let lent = Ty.strip_mode a.T.Expr.ty in
          add { at = origin a; lent; through = a };
          List.iter (fun r -> add { at = None; lent = r; through = a }) (behind_references env lent)
        in
        match a.T.Expr.ty with
        | Ty.Reference _ -> passed ()
        | t when Type_decls.is_reference env t && Option.is_some (place_of a) -> passed ()
        | _ -> ())
      args
  in
  (* The first walks gather every place that escapes, which a reference the
     checker cannot follow may name anywhere in the body, and every place
     each `&` local is bound to, until neither grows; the last reports. *)
  let fresh () =
    Hashtbl.reset origins;
    Hashtbl.reset aliases
  in
  let rec gather n =
    let escaped_before = List.length !escaped and ever_before = Hashtbl.copy ever in
    fresh ();
    quietly (fun () -> block [] false body);
    let grew =
      List.length !escaped <> escaped_before
      || Hashtbl.length ever <> Hashtbl.length ever_before
      || Hashtbl.fold
           (fun id now acc ->
             acc
             || not (equal_places now (Option.value ~default:(Some []) (Hashtbl.find_opt ever_before id))))
           ever false
    in
    if grew then if n = 0 then lost := true else gather (n - 1)
  in
  gather 8;
  fresh ();
  block [] false body

let run env ~multi (p : T.Program.t) =
  List.iter
    (fun (pkg : T.Package.t) ->
      List.iter
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Verb { body = T.Decl.Checked { params; body }; _ } ->
              walk_body env multi ~params body
          | _ -> ())
        pkg.T.Package.decls)
    p.T.Program.packages;
  List.iter
    (fun (i : T.Instance.t) ->
      Env.in_instance env i (fun () -> walk_body env multi ~params:i.T.Instance.params i.T.Instance.body))
    p.T.Program.instances
