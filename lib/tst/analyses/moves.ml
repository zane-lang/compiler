(* Moves: which values a store into an owner may take, and what a move leaves
   behind (lifetimes.md §1.2, §1.3, §1.6, §1.8). An analysis over the finished
   TST (docs/design/semantics.md sem-D1).

   A reference-type value is never copied, so storing one where an owner goes
   -- an owning local or field, a `^T` parameter, a return, an abort, an
   element, a case payload -- moves it. A store may move only a roaming value
   that it is entitled to consume:

   - a roaming owner named by a symbol, a local or a parameter declared
     `^T`, and only in the block that declares it (§1.3), where a parameter
     is declared at the top of the body;
   - a field of such a symbol, which leaves the symbol partly spent;
   - a verb's result, or a case form: a fresh value nothing owns yet.

   A settled owner never moves (memory.md §2.1), a borrow -- a bare
   reference-type parameter, and `this` -- belongs to the caller, and an
   element, a case payload, a package constant and a reference are none of
   the movable values above.
   A bare reference-type parameter is a borrow, so passing to one moves
   nothing; passing to a `^T` one is a move like any other (§1.8).

   A moved symbol is spent: any use of it is an error until a store refills
   it, and that store too is confined to its declaring block (§1.6). A field
   moved out of a roaming symbol leaves that field spent, and the symbol
   spent as a whole, until the field is refilled. Because a symbol changes
   between owning and spent only in its own block, one walk in source order
   checks each use against the right state: a nested block can neither spend
   nor refill the symbol. *)

module Cite = Diagnostic.Cite

module T = Nodes
module S = Signature

type walk = {
  (* The last block number given, shared by every walk of a run. *)
  blocks : int ref;
  (* The block each local is declared in. *)
  declared : (int, int) Hashtbl.t;
  (* Where each spent symbol was moved. *)
  spent : (int, Source.Span.t) Hashtbl.t;
  (* The fields moved out of a roaming symbol, each with where it was moved. *)
  partly : (int, (string list * Source.Span.t) list) Hashtbl.t;
  states : States.t;
  (* The block being walked. *)
  mutable block : int;
  (* The `^T` parameters of exported lambdas that end a C-held object, which
     the body reads and never moves (packages.md §8.5). *)
  kept : (int, unit) Hashtbl.t;
}

(* Whether storage of type [t] owns the value stored in it. A reference names
   an owner elsewhere, and a type parameter is filled per instance (sem-D12). *)
let owning env (t : Ty.t) =
  match t with
  | Ty.Reference _ | Ty.Param _ | Ty.Roaming (Ty.Param _) | Ty.Error -> false
  (* Default: any other type, a new one included, owns its value only when it is a reference type,
     as [Type_decls.is_reference] decides. *)
  | t -> Type_decls.is_reference env (Ty.strip_mode t)

(* A parameter of type [t] takes its argument by moving it only when the
   parameter is written `^T`. A bare reference-type parameter is a borrow
   (memory.md §2.9), which moves nothing. *)
let taken env (t : Ty.t) = if Ty.is_roaming t then t else if owning env t then Ty.Error else t

let line (span : Source.Span.t) = span.Source.Span.start_.Lexing.pos_lnum

let dotted path = String.concat "." path

(* Whether one field path lies inside the other: reading either reads the
   moved field. *)
let overlaps a b =
  let rec prefix x y = match (x, y) with [], _ -> true | p :: x, q :: y -> p = q && prefix x y | _ -> false in
  prefix a b || prefix b a

(* ---------------------------------------------------------------------- *)
(* Moving                                                                 *)
(* ---------------------------------------------------------------------- *)

(* A move out of the roaming symbol [l], or out of its field at [path]: a
   move in the block that declares [l] marks the symbol spent, or the field
   moved. *)
let move_roaming env w (v : T.Expr.t) (l : T.Local.t) path =
  let name = Env.quote l.T.Local.name in
  if Hashtbl.mem w.kept l.T.Local.id then
    Env.error env v.T.Expr.span
      (Cite.spec "packages.md" [ "8.5" ] @@ Printf.sprintf
         "%s ends a C-held object, which the body reads and never moves: the object dies when the call's scope drains"
         name)
  else if Hashtbl.find_opt w.declared l.T.Local.id <> Some w.block then
    Env.error env v.T.Expr.span
      (Printf.sprintf
         "%s is declared in an enclosing block, and a roaming owner is moved only in the block \
          that declares it"
         name)
  else if
    (* Moving out of a place that is already spent was reported
       as a use, and changes nothing. *)
    Hashtbl.mem w.spent l.T.Local.id
    || List.exists
         (fun (p, _) -> overlaps p path)
         (Option.value ~default:[] (Hashtbl.find_opt w.partly l.T.Local.id))
  then ()
  else if path = [] then begin
    if not (Hashtbl.mem w.spent l.T.Local.id) then
      Hashtbl.replace w.spent l.T.Local.id v.T.Expr.span
  end
  else
    let old = Option.value ~default:[] (Hashtbl.find_opt w.partly l.T.Local.id) in
    Hashtbl.replace w.partly l.T.Local.id ((path, v.T.Expr.span) :: old)

let move env w (v : T.Expr.t) =
  let say what =
    Env.error env v.T.Expr.span
      (Printf.sprintf
         "%s is not a move-source: an owner is moved only from a roaming symbol (one declared \
          `^T`), a field of one, a verb's result or a case form"
         what)
  in
  if Ty.is_ref v.T.Expr.ty then
    say "a reference, which names an owner rather than being one,"
  else
    match States.described w.states v with
    (* Default: a fresh value moves freely, whatever node it is. *)
    | States.Fresh, _ -> ()
    (* Default: a roaming value is described by its path, whatever node it is. *)
    | States.Roaming, _ -> (
        match States.field_path v with
        | Some (l, path) -> move_roaming env w v l path
        | None -> say "this place")
    | States.Settled, T.Expr.Var (T.Name_ref.Local l) ->
        Env.error env v.T.Expr.span
          (Printf.sprintf
             "%s is a settled owner, which may be referenced and so never moves; an owner that \
              is to move is declared `^T`"
             (Env.quote l.T.Local.name))
    | States.Settled, T.Expr.Var (T.Name_ref.Global _) -> say "a package constant"
    | States.Settled, T.Expr.Field _ ->
        say "a field of a settled owner, which is overwritten in place and never moved out,"
    (* Default: a settled place read through any other node, a new one included, gets the general name. *)
    | States.Settled, _ -> say "this settled place"
    | States.Borrowed, T.Expr.Var (T.Name_ref.Local l) when Bindings.is_subject w.states.States.bindings l ->
        Env.error env v.T.Expr.span
          "`this` is a borrow of the object the method was called on, and a method never moves it"
    | States.Borrowed, T.Expr.Var (T.Name_ref.Local l) ->
        Env.error env v.T.Expr.span
          (Printf.sprintf
             "%s is a borrow: the caller lends it for the call, and a borrow is never moved, \
              stored or returned; a parameter that takes its argument is declared `^T`"
             (Env.quote l.T.Local.name))
    (* Default: a part of a borrow read through any other node, a new one included, gets the
       general name. *)
    | States.Borrowed, _ -> say "a part of a borrow"
    | States.Contingent, T.Expr.Subscript _ -> say "an element of a container"
    | States.Contingent, (T.Expr.Case_read _ | T.Expr.Var _) -> say "a variant case's payload"
    (* Default: a contingent value read through any other node, a new one included, is a part of a
       temporary value. *)
    | States.Contingent, _ -> say "a part of a temporary value"

(* A value stored where a value of type [into] goes. *)
let store env w into v = if owning env into then move env w v

(* ---------------------------------------------------------------------- *)
(* Spent places                                                           *)
(* ---------------------------------------------------------------------- *)

(* The message for a use of the symbol [name] after a move on line [at]. *)
let spent name at = Printf.sprintf "%s was moved on line %d, and is spent until a store refills it" name (line at)

(* A use of [l] at field [path] ([] for the symbol itself). *)
let use env w (e : T.Expr.t) (l : T.Local.t) path =
  let name = Env.quote l.T.Local.name in
  match Hashtbl.find_opt w.spent l.T.Local.id with
  | Some at ->
      Env.error env e.T.Expr.span (spent name at)
  | None -> (
      let moved = Option.value ~default:[] (Hashtbl.find_opt w.partly l.T.Local.id) in
      match List.find_opt (fun (p, _) -> overlaps p path) moved with
      | Some (p, at) ->
          Env.error env e.T.Expr.span
            (if path = [] then
               Printf.sprintf
                 "%s is partly spent: its field %s was moved on line %d, and the owner is spent \
                  as a whole until a store refills that field"
                 name (Env.quote (dotted p)) (line at)
             else
               spent (Env.quote (dotted (l.T.Local.name :: p))) at)
      | None -> ())

(* ---------------------------------------------------------------------- *)
(* The hooks on the shared walk                                           *)
(* ---------------------------------------------------------------------- *)

(* A store into a symbol, or into a field of one: an owner the symbol holds is
   overwritten, and a spent symbol or field is refilled, which is confined
   to the symbol's declaring block (§1.6). The store reads the symbol only to
   locate where it writes, and that read is not a use. *)
let refill env w (target : T.Expr.t) (l : T.Local.t) path =
  let moved = Option.value ~default:[] (Hashtbl.find_opt w.partly l.T.Local.id) in
  let refilled = List.filter (fun (p, _) -> overlaps p path && List.length p >= List.length path) moved in
  let spent = Hashtbl.mem w.spent l.T.Local.id in
  let blocked = List.filter (fun (p, _) -> overlaps p path && List.length p < List.length path) moved in
  if spent && path <> [] then use env w target l path
  else if blocked <> [] then use env w target l path
  else if spent || refilled <> [] then
    if Hashtbl.find_opt w.declared l.T.Local.id = Some w.block then begin
      Hashtbl.remove w.spent l.T.Local.id;
      Hashtbl.replace w.partly l.T.Local.id (List.filter (fun e -> not (List.memq e refilled)) moved)
    end
    else
      Env.error env target.T.Expr.span
        (Printf.sprintf
           "%s is spent, and a store that refills it must be in the block that declares %s"
           (Env.quote (dotted (l.T.Local.name :: path))) (Env.quote l.T.Local.name))

(* An intrinsic constructor or flip reads its arguments without moving them
   (docs/design/semantics.md §9): each is passed as a type or a number is,
   with nothing stored. *)
let reads_only (call : T.Expr.t) =
  match call.T.Expr.node with
  | T.Expr.Construct { ctor = r; _ }
  | T.Expr.Flip { impl = r; _ }
  | T.Expr.Coerce { ctor = r; _ }
  | T.Expr.Coerce_elements { ctor = r; _ } -> (
      match r.T.Verb_ref.owner with S.Intrinsic _ -> true | S.Declared _ -> false)
  (* Default: only an intrinsic constructor, flip or conversion reads its arguments without moving
     them; any other node, a new one included, may move them, the cautious answer. *)
  | _ -> false

(* The type a value is stored as at [dest], when a store there may move it:
   none for a destination that stores nothing. A bare reference-type
   parameter is a borrow, which moves nothing ([taken]); a field
   constructor's entry is stored into its parameter as a field is into its
   slot. *)
let rec into env (dest : Flow.dest) =
  match dest with
  | Flow.Entry t | Flow.Local { T.Local.ty = t; _ } | Flow.Abort t | Flow.Declared t | Flow.Default t -> Some t
  | Flow.Place target -> Some target.T.Expr.ty
  | Flow.Interpolation -> Some (Intrinsics.prim Intrinsic.String)
  | Flow.Payload { variant; case } ->
      Some (Option.value ~default:Ty.Error (References.member_type env variant.T.Expr.ty case))
  | Flow.Field { init; name } -> Some (Option.value ~default:Ty.Error (References.member_type env init.T.Expr.ty name))
  | Flow.Pass { call = { T.Expr.node = T.Expr.Construct_fields _; _ }; pass } -> Some pass.Call.ty
  | Flow.Pass { call; pass = { Call.role = Call.Value; ty; _ } } when not (reads_only call) -> Some (taken env ty)
  (* Default: any other argument is passed without being taken, so it stores nothing. *)
  | Flow.Pass _ -> None
  | Flow.Return (Flow.Result ty) -> Some ty
  | Flow.Return (Flow.Arm { dest; _ }) -> Some (nested env dest)
  | Flow.Resolve r -> (
      match Flow.resolve_target r with
      (* A case read is a place, and so is the value its handler resolves:
         the store the case read feeds determines whether anything moves. *)
      | Flow.Handler { expr = { T.Expr.node = T.Expr.Case_read _; _ }; _ } -> None
      (* Default: a handler of any node other than a case read, a new one included, resolves into
         its own destination. *)
      | Flow.Handler { dest; _ } -> Some (nested env dest)
      | Flow.No_handler | Flow.Block_arg _ -> None)
  | Flow.Nowhere | Flow.Projected -> None

(* [into] for the values a `return` in a match arm, or a `resolve` in a
   handler, hands on in place of the expression whose value goes to
   [dest]: the outer store determines whether the value moves. A
   constant's value is checked as stored once, after it is walked. *)
and nested env dest = match dest with Flow.Declared _ -> Ty.Error | d -> Option.value ~default:Ty.Error (into env d)

(* A value [v] that moves while [lent] are the places lent to the calls [v] is
   part of, by their subjects and by the arguments written before [v]. *)
let not_lent env lent (v : T.Expr.t) =
  match States.field_path v with
  | Some (l, path) -> (
      match
        List.find_opt
          (fun ((m : T.Local.t), p) -> m.T.Local.id = l.T.Local.id && overlaps p path)
          lent
      with
      | Some (m, p) ->
          Env.error env v.T.Expr.span
            (Printf.sprintf
               "this takes %s, while a call that this is part of borrows %s, and a borrow lasts \
                for the whole call"
               (Env.quote (dotted (l.T.Local.name :: path)))
               (Env.quote (dotted (m.T.Local.name :: p))))
      | None -> ())
  | None -> ()

(* The symbol or field that holds the place [v] names: an element or a case
   payload is lent as the whole field that holds it. A place reached through a
   reference is in no owner that may move. *)
let rec lent_place (v : T.Expr.t) =
  match States.field_path v with
  | Some place -> Some place
  | None when Spawns.through_reference v -> None
  | None -> Option.bind (Traverse.projected v) lent_place

(* Arguments in order, each read and then, for a `^T` parameter, moved: a
   symbol passed twice is spent by the first argument. An argument passed to
   a borrow is lent for the whole call (memory.md §2.9), so nothing in a later
   argument may take the place it lends, or any place overlapping that place;
   [lent] starts with the subject's place, which for a subscript is its target. *)
let pass env w lent (call : T.Expr.t) (p : Call.pass) (v : T.Expr.t) =
  let lends () = Option.to_list (lent_place v) in
  let mine = Option.value ~default:[] (List.assq_opt call !lent) in
  let set l = lent := (call, l) :: List.remove_assq call !lent in
  match (call.T.Expr.node, p.Call.role) with
  (* Default: the subject of any call is lent for the call, a subscript's target included. *)
  | _, Call.Subject -> set (lends ())
  | T.Expr.Construct_fields _, _ -> store env w p.Call.ty v
  | _, Call.Value when not (reads_only call) ->
      let ty = p.Call.ty in
      let into = taken env ty in
      store env w into v;
      if not (Ty.is_roaming ty || Ty.is_ref ty) then set (lends () @ mine)
  (* Default: only these roles store or lend what they are passed; any other pairing, a new node
     included, keeps the value where it is. *)
  | _ -> ()

let hooks env w =
  let lent = ref [] in
  (* Runs in a new block that declares [bind]. *)
  let outer = ref [] in
  let enter _ _ bind =
    outer := w.block :: !outer;
    incr w.blocks;
    w.block <- !(w.blocks);
    List.iter (fun (l : T.Local.t) -> Hashtbl.replace w.declared l.T.Local.id w.block) bind
  in
  let leave _ =
    match !outer with
    | b :: rest ->
        w.block <- b;
        outer := rest
    | [] -> ()
  in
  let read _ (e : T.Expr.t) = match States.field_path e with Some (l, path) -> use env w e l path | None -> () in
  let store _ dest (v : T.Expr.t) () =
    (* The value moves while every call around it keeps its borrows. A
       reference never names an owner that may move, so the paths alone
       determine whether two places overlap. *)
    (match into env dest with
    | Some t when owning env t -> not_lent env (List.concat_map snd !lent) v
    | _ -> ());
    match dest with
    | Flow.Pass { call; pass = p } -> pass env w lent call p v
    | Flow.Place target -> (
        store env w target.T.Expr.ty v;
        match States.field_path target with Some (l, path) -> refill env w target l path | None -> ())
    | d -> Option.iter (fun t -> store env w t v) (into env d)
  in
  let call _ e _ = lent := List.remove_assq e !lent in
  let bind _ (l : T.Local.t) = Hashtbl.replace w.declared l.T.Local.id w.block in
  { Flow.nothing with read; store; call; enter; leave; bind }

(* ---------------------------------------------------------------------- *)
(* Declarations                                                           *)
(* ---------------------------------------------------------------------- *)

(* How the hooks treat each constructor's events (Flow.coverage). *)
let coverage =
  {
    Flow.exprs =
      Flow.acts
        [
          "Var"; "Field"; "Text_lit"; "Array_lit"; "Map_lit"; "Case"; "Init"; "Construct"; "Construct_fields";
          "Call"; "Call_value"; "Op"; "Flip"; "Coerce"; "Coerce_elements"; "Subscript"; "Match"; "Case_read";
          "Lambda";
        ]
      @ Flow.irrelevant Flow.passes_through [ "Map_read"; "Spawn"; "Comptime" ];
    stats =
      Flow.acts [ "Let"; "Assign"; "Abort"; "Return"; "Resolve" ]
      @ Flow.irrelevant Flow.reads_nothing [ "Expr"; "Spawn" ];
  }

let fresh states blocks =
  {
    blocks;
    declared = Hashtbl.create 32;
    spent = Hashtbl.create 8;
    partly = Hashtbl.create 4;
    states;
    block = 0;
    kept = Hashtbl.create 1;
  }

let frame (sg : S.t) = Flow.body ~ret:sg.S.ret ~abort:(Option.value ~default:Ty.Error sg.S.abort)

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Provenance
  | `Types ]

(* A body's top block declares its parameters. *)
let run (env : reads Env.t) states (p : T.Program.t) =
  (* Blocks are numbered across the whole run. *)
  let blocks = ref 0 in
  let walk env =
    let w = fresh states blocks in
    (w, hooks env w)
  in
  let value ty dest v =
    let _, h = walk env in
    Flow.value h (Flow.body ~ret:ty ~abort:Ty.Error) dest v
  in
  List.iter
    (fun (b : Bodies.t) ->
      match b.Bodies.form with
      | Bodies.Verb { signature; params; body } ->
          Flow.verb (snd (walk (Bodies.env env b))) (frame signature) params body
      (* A subscript's body is a place, not a value the subscript hands
         over (functions.md §2.9): the place is read in the body's top
         block, where its parameters are declared, and moves nothing out. *)
      | Bodies.Subscript { signature; params; place } ->
          Flow.place (snd (walk (Bodies.env env b))) (frame signature) params place
      | Bodies.Constant { ty; export; value = v; _ } ->
          let w, h = walk env in
          (match (export, v.T.Expr.node) with
          | Some _, T.Expr.Lambda l ->
              List.iter
                (fun (p : T.Local.t) ->
                  if Ty.is_roaming p.T.Local.ty && Foreign_decls.c_held env p.T.Local.ty then
                    Hashtbl.replace w.kept p.T.Local.id ())
                l.T.Lambda.params
          (* Default: only an exported lambda keeps the owners C holds; any other constant, a new
             node included, keeps none. *)
          | _ -> ());
          Flow.value h (Flow.body ~ret:ty ~abort:Ty.Error) (Flow.Declared ty) v
      | Bodies.Enum_map { ty; entries; _ } -> List.iter (fun (_, v) -> value ty (Flow.Declared ty) v) entries
      (* A default is stored in its slot by each call that leaves its entry
         out, so it is checked once here as that store. *)
      | Bodies.Default { ty; value = v; _ } -> value ty (Flow.Default ty) v)
    (Bodies.all p)
