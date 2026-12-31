(* Lowering's calls (docs/design/lowering.md): subscripts, calls to a
   verb's function or through a function value, the arguments they are
   passed, and a verb expanded where it is called. The walk in [Lower] is
   [w]. *)

module T = Tst.Nodes
module S = Tst.Signature
module Tty = Tst.Ty
open Nodes
open State
open Type_layout
open Literals
open Verbs
open Outcome
open Build

(* `@primitives$Array` of an array literal, which lowering calls to make a
   literal's array. *)
let array_constructor =
  lazy
    (Tst.Intrinsics.signature
       ~where:(fun s -> Tty.is_prim Tst.Intrinsic.Array s.Tst.Signature.ret)
       (Tst.Intrinsic.Construct Tst.Intrinsic.Array_literal))

(* `@primitives$[]`, which lowering writes to read each element that a `map`
   gives its lambda. The signature is the overload for an `Array`. It serves
   an `ArrayRef` too, whose elements have the same layout, because the target's
   own type determines how lowering reads the element. *)
let array_subscript =
  lazy
    (Tst.Intrinsics.signature
       ~where:(fun s -> match s.S.params with this :: _ -> Tty.is_prim Tst.Intrinsic.Array this.S.ty | [] -> false)
       Tst.Intrinsic.Subscript)

(* The verb that a call or a subscript lowering writes names, by its
   intrinsic's signature. *)
let intrinsic_ref (s : S.t) = { T.Verb_ref.owner = s.S.owner; name = s.S.name; signature = s; instance = [] }

(* The largest value, in bytes, that an expansion copies out of a place to bind
   it to a parameter. LLVM keeps the members of a small copy in registers,
   where a read through the caller's place could be repeated after each store
   the body makes. *)
let largest_copy = 128

(* Whether a value argument [a], for a parameter of type [t], that runs before
   its call or its expansion is read where the caller keeps it rather than in a
   copy, as a call passes it (low-L6): the argument is a place, its value is
   larger than [largest_copy], and no spawned call may write the place back
   while the callee reads it ([snapshots]). Nothing else in a call writes what
   the call borrows (memory.md §2.9.1), so the callee reads the same bytes
   either way. *)
let lends_large w st span t (a : T.Expr.t) =
  w.is_place a
  && fst (Nodes.Ty.size_align (ty st span t)) > largest_copy
  && not (through_owner st a && snapshots st a)

(* A borrowed value argument [a], for a parameter of type [t], run now: returns
   a new slot, what a local bound to the slot reads, and the statement that
   fills it, with the address of [a]'s place when [lends_large], and otherwise
   with the value. *)
let held_borrow w st ctx span t (a : T.Expr.t) =
  match if lends_large w st span t a then w.addr st ctx span a else None with
  | Some at ->
      let id = fresh st in
      (id, Pointer id, Stat.Let { id; value = at })
  | None ->
      let value = w.borrow st ctx span a in
      let id = fresh st in
      (id, slot st t id, Stat.Let { id; value })

(* The address of an element (functions.md §2.9): a list's or an array's
   element, checked against its length, or the place a declared subscript's
   body names, with `this` bound to the target's place. *)
let subscript w st ctx span (target : T.Expr.t) (impl : T.Verb_ref.t) args =
  let int n = { Expr.node = Expr.Int (Int64.of_int n); ty = Nodes.Ty.I64 } in
  match (impl.owner, args) with
  | S.Intrinsic { Tst.Intrinsic.lowering = Tst.Intrinsic.Subscript; _ }, [ index ] -> (
      let target_ty = Tty.strip_mode target.T.Expr.ty in
      match (Types.element target_ty, Types.array_of target_ty) with
      | Some t, _ ->
          let at list =
            ptr (Expr.Runtime { fn = Runtime.List_at; args = [ list; w.borrow st ctx span index; int (stride st span t) ] })
          in
          (* A list in a place a write-back may replace (concurrency.md
             §4.4, §4.7) is indexed through a snapshot of its handle, so
             its block and its count are of one value: a write-back never
             changes a block it publishes, and keeps the block it replaces
             while a reader may follow it. *)
          if Option.is_some (owned_place st target) && snapshots st target then begin
            let handle = fresh st and label = fresh st and result = fresh st in
            let value = { Expr.node = Expr.Snapshot (w.lend st ctx span target); ty = Type_layout.ty st span target_ty } in
            ptr
              (Expr.Expand
                 {
                   label;
                   body = [ Stat.Let { id = handle; value }; Stat.assign result (at (ptr (Expr.Address handle))) ];
                   result = Some result;
                 })
          end
          else at (w.lend st ctx span target)
      | None, Some (t, n) ->
          let array = w.lend st ctx span target in
          let index = w.borrow st ctx span index in
          ptr
            (Expr.Runtime
               { fn = Runtime.Array_at; args = [ array; index; int n; int (stride st span t) ] })
      | None, None -> Diagnostic.bug ~span "lowering: an intrinsic subscript of something not a list or an array")
  | S.Declared id, _ -> (
      match verb_of st id impl.instance with
      | Some ({ body = { stats = [ { node = T.Stat.Return e; _ } ]; _ }; _ } as v)
        when v.params <> [] ->
          let this, rest =
            match bound span v (passed impl (List.map (fun a -> T.Arg.Value a) (target :: args))) with
            | (this, _) :: rest -> (this.T.Parameter.local, rest)
            | [] -> Diagnostic.bug ~span "lowering: a subscript with no subject"
          in
          let env = Hashtbl.create 4 in
          let at = fresh st in
          Hashtbl.replace env this.T.Local.id (Pointer at);
          let binds =
            Stat.Let { id = at; value = w.lend st ctx span target }
            :: List.map
                 (fun ((p : T.Parameter.t), a) ->
                   let p = p.T.Parameter.local in
                   let a = match a with T.Arg.Value a -> a | T.Arg.Block _ -> Diagnostic.bug ~span "lowering: a block given to a subscript" in
                   let _, binding, held = held_borrow w st ctx span p.T.Local.ty a in
                   Hashtbl.replace env p.T.Local.id binding;
                   held)
                 rest
          in
          let inner = { ctx with env; expanding = (v.decl, v.key) :: ctx.expanding; provenance = v.provenance } in
          let label = fresh st in
          let result = fresh st in
          (* The body's own storage: a subscript names where its element
             is, and an `&` element is where the reference is held, which
             the caller reads (Lower.expr, Subscript). *)
          let place =
            match rendered st v.provenance (fun () -> w.storage st inner span e) with
            | Some p -> p
            | None -> Diagnostic.bug ~span "lowering expected a subscript's body to name a place"
          in
          ptr
            (Expr.Expand
               { label; body = binds @ [ Stat.assign result place ]; result = Some result })
      (* Default: a declared subscript names a single place; anything else is a compiler bug, and
         stops the build. *)
      | _ -> Diagnostic.bug ~span "lowering: a declared subscript with no single place to name")
  | _ -> Diagnostic.bug ~span "lowering: a subscript of no owner it knows"

(* Experimental pooled variants: whether [v]'s function builds its pooled
   result in a pool its caller gives it, as one more parameter after its
   own, and returns the position of the result's top node in that pool
   (Lower.into). A verb written out where it is called, or a verb that can
   abort or exit, returns its result as a plain value. *)
let pours st span (v : verb) =
  v.decl >= 0
  && Types.pooled st.types (Tty.strip_mode v.signature.S.ret)
  && (not (expands v))
  && Option.is_none (size st v)
  && plain (outcome st span v)

(* Lent conversions (docs/design/lowering.md low-L11). Whether a value of a type
   is only looked at and owned by nothing that could write it: the type is
   not a reference, an owner, a `^T` or a pooled variant, and not a literal
   or block that stands for itself. *)
let plain_value st t =
  (not (Tty.is_ref t))
  && (not (Tty.is_roaming t))
  && (not (Types.is_reference st.types t))
  && (not (Types.pooled st.types t))
  (* Default: only a concept type is not a plain value; every other type that passes the checks
     above is one. *)
  && match t with Tty.Concept _ -> false | _ -> true

(* A verb whose body returns a member path of one of its parameters, as
   `implicit String(v Text) => v._value` does, and that can do nothing
   else: no `mut`, no abort, and only value parameters. Returns the
   parameter's index and the fields from it, outermost last. *)
let returns_path st (v : verb) =
  let rec path (e : T.Expr.t) fields =
    if not (plain_value st e.T.Expr.ty) then None
    else
      match e.T.Expr.node with
      | T.Expr.Field { target; field; slot } -> path target ((e, field, slot) :: fields)
      | T.Expr.Var (T.Name_ref.Local l) ->
          Option.map (fun i -> (i, fields))
            (List.find_index (fun (p : T.Local.t) -> p.T.Local.id = l.T.Local.id) (locals v))
      (* Default: only a field path that starts at a parameter is a path into the arguments; any
         other expression is not. *)
      | _ -> None
  in
  match v.body.T.Block.stats with
  | [ { T.Stat.node = T.Stat.Return e; _ } ]
    when v.decl >= 0
         && (not v.signature.S.is_mut)
         && Option.is_none v.signature.S.abort
         && Tty.strip_mode e.T.Expr.ty = Tty.strip_mode v.signature.S.ret
         && List.for_all (fun (p : T.Local.t) -> plain_value st p.T.Local.ty) (locals v) ->
      path e []
  (* Default: only a function whose body returns a path into its plain parameters returns a path;
     any other function does not. *)
  | _ -> None

(* Whether reading a local runs nothing: a local bound to a spawned call
   settles the call where the local is read, which runs the handler written
   at the spawn, and that handler may write anything
   (Lower_spawn.spawn_call). *)
let settled ctx (l : T.Local.t) =
  match Hashtbl.find_opt ctx.env l.T.Local.id with Some (Future _) | None -> false | Some _ -> true

(* An expression that writes nothing and runs no code that could write: a read
   of a [settled] local or a constant and its members, a literal with
   nothing interpolated, an operator or math intrinsic of such operands, a
   primitive made or converted from them, or a conversion [lent] takes
   apart. *)
let rec inert st ctx (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> (
      (* Default: only a concept-typed local can hold code, which is never inert; every other local
         is inert when settled. *)
      match l.T.Local.ty with Tty.Concept _ -> false | _ -> settled ctx l)
  | T.Expr.Var (T.Name_ref.Global _) -> true
  | T.Expr.Field { target; _ } -> inert st ctx target
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Bool_lit _ | T.Expr.Type_arg _ -> true
  | T.Expr.Text_lit pieces ->
      List.for_all (function T.Expr.Fragment _ -> true | T.Expr.Interpolation _ -> false) pieces
  | T.Expr.Call
      { callee = { owner = S.Intrinsic { Tst.Intrinsic.lowering = Tst.Intrinsic.Operation _ | Tst.Intrinsic.Math _; _ }; _ }; args; handler = None }
    ->
      inert_args st ctx args
  | T.Expr.Construct { ctor = { owner = S.Intrinsic _; _ }; args; handler = None } ->
      inert_args st ctx args
  | T.Expr.Coerce { ctor = { owner = S.Intrinsic _; _ }; value = a } -> inert st ctx a
  (* Default: any other expression is inert when it is lent. *)
  | _ -> Option.is_some (lent st ctx e)

(* Whether every argument is [inert]: a block argument runs code that may
   write anything it reaches. *)
and inert_args st ctx args =
  List.for_all (function T.Arg.Value a -> inert st ctx a | T.Arg.Block _ -> false) args

(* low-L11. A call of a verb [returns_path] picks, rewritten as the member
   path it returns, rooted at the argument it was given: `f(conv(x))`
   becomes `f(x._value)`, which reads the member in place instead of
   copying it out (memory.md §2.9). The argument is a value place, or such
   a call itself, and every other argument is [inert], so dropping the call
   leaves out no effect the call would have had. [None] when the expression
   is not such a call. *)
and lent st ctx (e : T.Expr.t) : T.Expr.t option =
  let ( let* ) = Option.bind in
  let* id, instance, args =
    match e.T.Expr.node with
    | T.Expr.Coerce { ctor = { owner = S.Declared id; instance; _ } as r; value } ->
        Some (id, instance, passed r [ T.Arg.Value value ])
    | T.Expr.Call { callee = { owner = S.Declared id; instance; _ } as r; args; handler = None } ->
        Some (id, instance, passed r args)
    (* Default: only a declared function's call without a handler can lend; any other expression
       lends nothing. *)
    | _ -> None
  in
  let* v = verb_of st id instance in
  let pairs = bound e.T.Expr.span v args in
  let* index, fields = returns_path st v in
  let others = List.filteri (fun i _ -> i <> index) args in
  let* root =
    match List.nth pairs index with
    | p, T.Arg.Value a
      when plain_value st a.T.Expr.ty
           && Tty.strip_mode a.T.Expr.ty = Tty.strip_mode p.T.Parameter.local.T.Local.ty
           && inert_args st ctx others -> (
        match place_path st ctx a with Some _ as p -> p | None -> lent st ctx a)
    | _ -> None
  in
  Some
    (List.fold_left
       (fun target ((f : T.Expr.t), field, slot) ->
         { f with T.Expr.node = T.Expr.Field { target; field; slot }; span = e.T.Expr.span })
       root fields)

(* A value place lent conversions start from: a local or constant, and the
   value members below it. *)
and place_path st ctx (e : T.Expr.t) =
  if not (plain_value st e.T.Expr.ty) then None
  else
    match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) -> if settled ctx l then Some e else None
    | T.Expr.Var (T.Name_ref.Global _) -> Some e
    | T.Expr.Field { target; _ } when not (snapshots st e) ->
        Option.map (fun _ -> e) (owner_path st ctx target)
    | T.Expr.Field { target; _ } -> Option.map (fun _ -> e) (place_path st ctx target)
    (* Default: only a subscript, a case read and a field are place paths; any other expression is
       not. *)
    | _ -> None

(* A lent conversion's place may also be a member of an owner (a
   reference-type instance) that a local holds, as `jsonParse(this.text)`
   reads `this.text`'s String in place rather than copying it. The call that
   [lent_arguments] lends the place to writes nothing that could be the owner,
   and its other arguments are [inert], so nothing reaches the owner while
   the call runs; a place that a spawned call may write back ([snapshots]) is
   still copied. *)
and owner_path st ctx (e : T.Expr.t) =
  if Tty.is_ref e.T.Expr.ty || Tty.is_roaming e.T.Expr.ty || Types.pooled st.types e.T.Expr.ty then None
  else
    match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) -> if settled ctx l then Some e else None
    | T.Expr.Field { target; _ } -> Option.map (fun _ -> e) (owner_path st ctx target)
    (* Default: only a settled local and a field of one are owner paths; any other expression is
       not. *)
    | _ -> None

(* The local that a place is reached from by fields, and by elements where
   [elements], and whether the path passes a reference. Finding the element
   runs its index, which must be [inert]. *)
let rec rooted ~elements st ctx (e : T.Expr.t) =
  let below target =
    Option.map (fun (l, through) -> (l, through || Tty.is_ref e.T.Expr.ty)) (rooted ~elements st ctx target)
  in
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> Some (l, Tty.is_ref l.T.Local.ty)
  | T.Expr.Field { target; _ } -> below target
  | T.Expr.Subscript { target; impl = { owner = S.Intrinsic _; _ }; args } when elements && List.for_all (inert st ctx) args ->
      below target
  (* Default: only a local, and a field or an element of a place, have a root local; any other
     expression has none. *)
  | _ -> None

(* Whether a value of this type holds a reference, at any depth, through
   which a `!` call on it could write another object. *)
let reaches_reference st t =
  let follow parent (m : Types.member) = m.Types.held = Types.Referent || Types.stored parent m in
  List.exists Tty.is_ref (Types.reached st.types ~follow (Tty.strip_mode t))

(* Whether a `!` call on [subject] writes nothing in the member path [path]
   that [lent] returned. The checker compared [subject] with the
   conversion's result, a temporary, so lowering compares it with the place
   itself (memory.md §2.9.1). The call writes its subject's place and what
   the subject reaches through references. The subject's root is `this` or a
   local with a slot of its own, since a match binder names storage of its
   scrutinee, which [path] may name too. A path from another local is
   then apart from the subject's place: the caller keeps the borrowed
   parameters apart from the subject, and a block or an arm writes no place
   its binder borrows. A value local lies inside no object a reference
   names; an owner may be such an object, so a path from one needs a subject
   that reaches no reference. *)
let written_apart st ctx (subject : T.Expr.t) path =
  match (rooted ~elements:true st ctx subject, rooted ~elements:false st ctx path) with
  | Some (written, through), Some (source, _) ->
      let own =
        String.equal written.T.Local.name "this"
        || match Hashtbl.find_opt ctx.env written.T.Local.id with Some (Slot _) -> true | _ -> false
      in
      own && settled ctx written
      && written.T.Local.id <> source.T.Local.id
      && (plain_value st source.T.Local.ty || not (through || reaches_reference st subject.T.Expr.ty))
  (* A constant is written by nothing. *)
  | Some (written, _), None -> settled ctx written
  | None, _ -> false

(* The arguments of a direct, unspawned call to [v], each a lent
   conversion's member path where [lent] finds one and nothing in the call
   writes the place while it is lent (memory.md §2.9.1): a verb writes no
   parameter but a `mut` method's subject (effects.md §4.1), which is
   [written_apart] from the place, and every other argument is [inert]. A
   call that takes an owner (`^T`) may end the owner the place is in, so it
   is given copies. *)
let lent_arguments st ctx span (v : verb) args =
  let ty_of ((p : T.Parameter.t), _) = p.T.Parameter.local.T.Local.ty in
  let only_borrows pair =
    let t = ty_of pair in
    (not (Tty.is_roaming t))
    && (not (Types.pooled st.types (Tty.strip_mode t)))
    (* Default: only a concept type stands for code or a literal; every other type is passed as a
       borrow or a reference. *)
    && match t with Tty.Concept _ -> false | _ -> true
  in
  let subject, rest =
    match args with
    | T.Arg.Value s :: rest when v.signature.S.is_mut -> (Some s, rest)
    | _ -> (None, args)
  in
  let apart path = match subject with Some s -> written_apart st ctx s path | None -> true in
  let lent_at i ((_, a) as pair) =
    match a with
    | T.Arg.Value e when plain_value st (ty_of pair) -> (
        match lent st ctx e with
        | Some path when apart path && inert_args st ctx (List.filteri (fun j _ -> j <> i) rest) -> T.Arg.Value path
        | _ -> a)
    | T.Arg.Value _ | T.Arg.Block _ -> a
  in
  let pairs = bound span v args in
  if not (List.for_all only_borrows pairs) then args
  else
    match subject with
    | Some s -> T.Arg.Value s :: List.mapi lent_at (List.tl pairs)
    | None -> List.mapi lent_at pairs

let rec call w st ctx span verb args handler ret : Expr.t =
  match verb with
  | None -> no_body span
  | Some v -> (
      match args with
      | T.Arg.Value subject :: rest when v.signature.S.is_mut && subscripted subject ->
          let rest = if writes_out w st ctx span v args then rest else List.tl (lent_arguments st ctx span v args) in
          located_last w st ctx span v subject rest handler ret
      | args -> plain_call w st ctx span v args handler ret)

and plain_call w st ctx span v args handler ret =
  if writes_out w st ctx span v args then expand w st ctx span v args handler ret
  else invoke w st ctx span v (arguments w st ctx span v (lent_arguments st ctx span v args)) handler

(* Whether this call to [v] is replaced by its body (low-L11). A call to an
   expression verb is not replaced when it gives a fresh value to a value
   parameter that owns blocks: written out, the value would be held in a slot
   of the caller's and copied wherever the body keeps it, whereas the verb's
   function takes the value over (Regions.taken_params). *)
and writes_out w st ctx span v args =
  expands v
  || (inlines st ctx v || walks st ctx v)
     && not
          (List.exists
             (fun ((q : T.Parameter.t), a) ->
               let p = q.T.Parameter.local in
               match a with
               | T.Arg.Value e ->
                   (not q.T.Parameter.subject)
                   && (not (owned st p.T.Local.ty))
                   && (not (Tty.is_ref p.T.Local.ty))
                   && (not (roaming st p.T.Local.ty))
                   && held st span p.T.Local.ty
                   && not (w.is_place e)
               | T.Arg.Block _ -> false)
             (bound span v args))

(* A call through a function value, which is read before its arguments. *)
and call_value w st ctx span (callee : T.Expr.t) args handler =
  match Tty.strip_mode callee.T.Expr.ty with
  | Tty.Verb fv -> (
      let v = value_verb "value" fv (value_params span fv) { T.Block.binder = None; stats = []; span } in
      let (fn : Expr.t) = w.value_of st ctx callee in
      match args with
      | T.Arg.Value subject :: rest
        when fv.Tty.is_mut && Option.is_some fv.Tty.this_ && subscripted subject ->
          (* The function value is read first, as it is written. *)
          let id = fresh st in
          let read = { Expr.node = Expr.Local id; ty = fn.Expr.ty } in
          let lets, args = held_last w ~direct:false st ctx span v subject rest in
          held_in st
            (Stat.Let { id; value = fn } :: lets)
            (invoke w ~fn:read st ctx span v (arguments w ~direct:false st ctx span v args) handler)
      | _ -> invoke w ~fn st ctx span v (arguments w ~direct:false st ctx span v args) handler)
  (* Default: only a verb-typed value is called; any other type is a compiler bug, and stops the
     build. *)
  | _ -> expected span "a function value"

(* A `!` call whose subject is reached through a subscript (memory.md §2.12):
   the subject's operands run first, then the arguments in written order, each
   held as [held_argument] holds it, and only then is the subject located, so
   an argument that moves the list holding the subject moves it before the
   call finds where the element is. *)
and located_last w st ctx span v subject rest handler ret =
  let lets, args = held_last w st ctx span v subject rest in
  held_in st lets (plain_call w st ctx span v args handler ret)

(* The subject's operands pinned and each argument held, as [located_last]
   needs them, for any call form that runs a `!` call on a subscripted
   subject: returns the statements, and the arguments to pass. *)
and held_last w ?direct st ctx span v subject rest =
  let pairs = bound span v (T.Arg.Value subject :: rest) in
  let pins, subject = pinned w st ctx span subject in
  let held =
    match pairs with
    | _ :: pairs -> List.map (fun ((p : T.Parameter.t), a) -> held_argument w ?direct st ctx span v p.T.Parameter.local a) pairs
    | [] -> Diagnostic.bug ~span "lowering: a `!` call with no subject"
  in
  (pins @ List.concat_map fst held, T.Arg.Value subject :: List.map snd held)

(* One argument for parameter [p], run now: returns the statements that run
   it, and the argument to pass in its place. A value is held in a slot of
   its own, which the argument reads back, and a large value that a place holds
   stays there, its address in the slot ([held_borrow]): the address is found
   now, so the place's operands run in written order, and neither a later
   argument nor the callee may write the place (memory.md §2.9.1). An array
   literal of stored
   elements is made into its array, held the same way. Any other literal
   stands for itself, with its leaves held in slots (Capture.walk), and a
   block, a literal with no leaves, or one held already is passed on
   unchanged. *)
and held_argument w ?direct st ctx span v (p : T.Local.t) a =
  match Capture.classify ctx span p a with
  (* An array literal's elements are values, so the array is made now, as
     [expand] would make it where it binds the parameter. *)
  | Capture.Array { elem; count; written } ->
      let arr = array_type elem count in
      let value = w.primitive st ctx span (Lazy.force array_constructor) [ a ] arr in
      let id = fresh st in
      let l = { p with T.Local.id = -id } in
      Hashtbl.replace ctx.env l.T.Local.id (slot st arr id);
      let made =
        if held st span arr then Stat.Hold { id; scope = arena st ctx.scope; value; layout = layout st span arr }
        else Stat.Let { id; value }
      in
      ([ made ], T.Arg.Value { written with T.Expr.node = T.Expr.Var (T.Name_ref.Local l) })
  | Capture.Written lit ->
      let lets, lit = captured w st ctx span ~into:ctx.env lit in
      if lets = [] then ([], a) else (lets, T.Arg.Value lit)
  | Capture.Block | Capture.Held _ -> ([], a)
  | Capture.Value e ->
      let held, _, read = held_value w ?direct st ctx span v p e in
      ([ held ], T.Arg.Value read)

(* A value argument [e] for the parameter [p] of [v], run now, as
   [argument] passes it: returns the statement that holds it, the value the
   call takes, and a local that names it for a verb expanded where it is
   called. The local has the parameter's type: an owner given to an `&T`
   parameter is held as the reference already minted, and a reference given
   to a borrow as the owner's address. *)
and held_value w ?direct st ctx span v (p : T.Local.t) (e : T.Expr.t) =
  let id, binding, held, passed =
    if borrows_value st v p then
      let id, binding, held = held_borrow w st ctx span p.T.Local.ty e in
      let at = { Expr.node = Expr.Local id; ty = Nodes.Ty.Ptr } and t = ty st span p.T.Local.ty in
      let read = match binding with Pointer _ -> Expr.Deref at | _ -> Expr.Local id in
      (id, binding, held, { Expr.node = read; ty = t })
    else
      let value = argument w ?direct st ctx span v p e in
      let id = fresh st in
      let binding = if by_address st v p then pointer_binding st v p id else slot st p.T.Local.ty id in
      (id, binding, Stat.Let { id; value }, { Expr.node = Expr.Local id; ty = value.Expr.ty })
  in
  let l = { p with T.Local.id = -id } in
  Hashtbl.replace ctx.env l.T.Local.id binding;
  (held, passed, { e with T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = l.T.Local.ty })

(* A literal given to a concept parameter, with each of its leaves (each
   value interpolated into a string literal, each entry of an array or map
   literal) evaluated where the literal is written, in written order, and a
   copy of each held in a slot of this scope (types.md §2.8, generics.md
   §8.7), so that a body reading a map's keys and then its values runs no
   entry twice: returns the statements that hold the copies, and the
   literal rewritten to read the slots. The slots are also named in [into],
   where the body reads the literal. *)
and captured w st ctx span ~into (lit : T.Expr.t) =
  let lets, lit = Capture.walk ctx span ~store:(hold w st ctx span ~into) lit in
  let grouping, lit = grouped_all w st ctx span ~into lit in
  (lets @ grouping, lit)

(* [lit] with each map literal in it grouped ([grouped]), those it holds as
   entries before it, in written order. *)
and grouped_all w st ctx span ~into (lit : T.Expr.t) =
  let inner =
    Tst.Entries.fold_map
      (fun _ (e : T.Expr.t) ->
        match e.T.Expr.node with
        | T.Expr.Array_lit _ | T.Expr.Map_lit _ -> grouped_all w st ctx span ~into e
        (* Default: an entry held in a local, or a literal with no entries, groups nothing. *)
        | _ -> ([], e))
      lit
  in
  let stats, lit = Option.value ~default:([], lit) inner in
  let more, lit = grouped w st ctx span ~into lit in
  (stats @ more, lit)

(* A map literal grouped by key once, where its entries are held
   (generics.md §8.7): per entry, a flag that it is kept, set, and the
   position of the entry whose value it reads, its own. Then each entry,
   from the second, is compared by `K`'s `==` with each entry before it
   still kept, in written order, until one equals it. That earlier entry
   keeps its position and reads the later entry's value from then on, and
   the later entry is no longer kept: its key and the value replaced stay
   in their slots, which this scope drops. `==` runs only between two kept
   entries. Returns the statements, and the literal with its locals
   ([T.Expr.Grouped]), by which readers push the kept entries
   (Lower_data.entries). A key of a type with storage is read through the
   local that holds it, and a literal key names its literal, as a literal
   parameter does. A literal whose stored keys are not each read through a
   local, or that is grouped already or not at all, is returned
   unchanged. *)
and grouped w st ctx span ~into (lit : T.Expr.t) =
  let literal_keys (l : T.Local.t) =
    match l.T.Local.ty with
    | Tty.Concept _ -> true
    (* Default: a key of any other type has storage. *)
    | _ -> false
  in
  let local_of (e : T.Expr.t) =
    match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) -> Some l
    (* Default: an entry that is a literal itself is held in no local. *)
    | _ -> None
  in
  let entries = Tst.Entries.pairs lit in
  let stored = List.for_all (fun (k, _) -> local_of k <> None) entries in
  let read (l : T.Local.t) = { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = l.T.Local.ty; span } in
  (* Each entry starts kept, reading its own value. *)
  let fresh_row i = (Expr.{ node = Bool true; ty = Nodes.Ty.I1 }, Expr.{ node = Int (Int64.of_int i); ty = Nodes.Ty.I64 }) in
  match Tst.Entries.grouping lit with
  | T.Expr.By { T.Expr.node = T.Expr.Lambda { params = [ left; right ]; body }; _ } when literal_keys left || stored ->
      by_key w st ctx span ~into lit ~init:fresh_row left right body
  (* Grouped again where a parameter converts its keys: the entries the
     first grouping kept start kept, each reading the value it read there. *)
  | T.Expr.Again { by = { T.Expr.node = T.Expr.Lambda { params = [ left; right ]; body }; _ }; first } when stored ->
      let init =
        match first with
        | T.Expr.Grouped rows ->
            fun i ->
              let r = List.nth rows i in
              (w.expr st ctx (read r.T.Expr.kept), w.expr st ctx (read r.T.Expr.source))
        | T.Expr.Ungrouped -> fresh_row
        | T.Expr.By _ | T.Expr.Again _ -> Diagnostic.bug ~span "lowering found a map literal grouped again before it was grouped"
      in
      by_key w st ctx span ~into lit ~init left right body
  (* Default: a literal grouped already, not grouped, or not a map literal, is returned unchanged with no statements. *)
  | T.Expr.By _ | T.Expr.Again _ | T.Expr.Grouped _ | T.Expr.Ungrouped -> ([], lit)

(* [grouped]'s comparisons, by the lambda [(left, right) => body], with the
   flags of entry [i] starting as [init i]. *)
and by_key w st ctx span ~into lit ~init left right body =
  let literal_keys (l : T.Local.t) =
    match l.T.Local.ty with
    | Tty.Concept _ -> true
    (* Default: a key of any other type has storage. *)
    | _ -> false
  in
  let entries = Tst.Entries.pairs lit in
  let bool = Tty.bool_primitive and index = Tst.Intrinsics.prim Tst.Intrinsic.I64 in
  let read (l : T.Local.t) = { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = l.T.Local.ty; span } in
  let local name t value =
    let id = fresh st in
    let l = { T.Local.id = -id; name; ty = t; span } in
    let b = slot st t id in
    Hashtbl.replace ctx.env l.T.Local.id b;
    Hashtbl.replace into l.T.Local.id b;
    (l, Stat.Let { id; value })
  in
  (* A fold, so each entry's locals take their fresh ids in written order. *)
  let rows =
    List.rev
      (snd
         (List.fold_left
            (fun (i, acc) (k, _) ->
              let k0, s0 = init i in
              let kept, set = local kept_name bool k0 in
              let source, own = local source_name index s0 in
              (i + 1, (k, { T.Expr.kept; source }, [ set; own ]) :: acc))
            (0, []) entries))
  in
  let intrinsic key = List.assoc key Tst.Intrinsics.functions in
  let call key args ty =
    let s = intrinsic key in
    { T.Expr.node = T.Expr.Call { callee = intrinsic_ref s; args; handler = None }; ty; span }
  in
  let stat node = { T.Stat.node; span } in
  let block stats = { T.Block.binder = None; stats; span } in
  let branch cond stats = stat (T.Stat.Expr (call ("controlflow", "branch") [ T.Arg.Value cond; T.Arg.Block (block stats) ] Tty.unit_primitive)) in
  let equal =
    match body.T.Block.stats with
    | [ { T.Stat.node = T.Stat.Return e; _ } ] -> e
    (* Default: the checker writes the lambda as one returned value (Overloads.grouping). *)
    | _ -> Diagnostic.bug ~span "lowering found a map literal's `==` that is not one returned value"
  in
  (* Entry [i] against a kept entry [j] before it. Entry [i]'s source is
     still its own position, since only a kept entry's changes. *)
  let against (ki, (ri : T.Expr.grouped), _) (kj, (rj : T.Expr.grouped), _) =
    let keys =
      if literal_keys left then []
      else [ stat (T.Stat.Let { local = left; value = kj }); stat (T.Stat.Let { local = right; value = ki }) ]
    in
    branch
      (call ("operators", "conjoin") [ T.Arg.Value (read ri.kept); T.Arg.Value (read rj.kept) ] bool)
      (keys
      @ [
          branch equal
            [
              stat (T.Stat.Assign { target = read rj.source; value = read ri.source });
              stat (T.Stat.Assign { target = read ri.kept; value = { T.Expr.node = T.Expr.Bool_lit false; ty = bool; span } });
            ];
        ])
  in
  let pairs = List.concat (List.mapi (fun i row -> List.map (fun r -> (row, r)) (List.filteri (fun j _ -> j < i) rows)) rows) in
  let lowered =
    if pairs = [] then []
    else if literal_keys left then
      List.concat_map
        (fun (((ki, _, _) as i), ((kj, _, _) as j)) ->
          Hashtbl.replace ctx.env left.T.Local.id (Literal kj);
          Hashtbl.replace ctx.env right.T.Local.id (Literal ki);
          w.block st ctx (block [ against i j ]))
        pairs
    else w.block st ctx (block (List.map (fun (i, j) -> against i j) pairs))
  in
  ( List.concat_map (fun (_, _, lets) -> lets) rows @ lowered,
    Tst.Entries.regrouped lit (T.Expr.Grouped (List.map (fun (_, r, _) -> r) rows)) )

(* One leaf of a literal, held in a slot of this scope, which [into] names
   too: returns the statement that holds it, and the local that reads the
   slot. A leaf held already, by a literal passed on from a parameter, is
   named in [into] unchanged. *)
and hold w st ctx span ~into (leaf : Capture.leaf) =
  match leaf.Capture.held with
  | Some l ->
      Hashtbl.replace into l.T.Local.id (lookup ctx span l);
      ([], l)
  | None ->
      let t = leaf.Capture.ty and e = leaf.Capture.source in
      let id = fresh st in
      let l = { T.Local.id = -id; name = leaf.Capture.name; ty = t; span = e.T.Expr.span } in
      let b = slot st t id in
      Hashtbl.replace ctx.env l.T.Local.id b;
      Hashtbl.replace into l.T.Local.id b;
      ([ Build.bind st ctx.scope span t id (w.moved st ctx span t e) ], l)

(* [lets], then [value], as one expression. *)
and held_in st lets (value : Expr.t) =
  let label = fresh st in
  let body, result =
    if value.Expr.ty = Nodes.Ty.Void then (lets @ [ Stat.Eval value ], None)
    else
      let result = fresh st in
      (lets @ [ Stat.assign result value ], Some result)
  in
  { Expr.node = Expr.Expand { label; body; result }; ty = value.Expr.ty }

(* Whether a place is reached through a subscript, since a list that grows
   would move the subscripted element. *)
and subscripted (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Subscript _ -> true
  | T.Expr.Field { target; _ } | T.Expr.Case_read { target; _ } -> subscripted target
  (* Default: only a subscript, or a field or case read of one, is subscripted; any other expression
     is not. *)
  | _ -> false

(* A place's operands, its subscripts' indices, run now into slots of their
   own in written order, and the place rewritten to read them: code that
   runs after them no longer changes which element is meant, and the
   element's address is found when the place is located. *)
and pinned w st ctx span (e : T.Expr.t) : Stat.t list * T.Expr.t =
  match e.T.Expr.node with
  | T.Expr.Field ({ target; _ } as f) ->
      let pins, target = pinned w st ctx span target in
      (pins, { e with T.Expr.node = T.Expr.Field { f with target } })
  | T.Expr.Subscript ({ target; args; _ } as s) ->
      let pins, target = pinned w st ctx span target in
      (* A type argument picks the instance and has no value to hold
         (operators.md §2.8). *)
      let held =
        List.map
          (fun (a : T.Expr.t) ->
            match a.T.Expr.node with
            | T.Expr.Type_arg _ -> ([], a)
            (* Default: every other index is a value, held in a slot of its own. *)
            | _ ->
                let id = fresh st in
                let l = { T.Local.id = -id; name = "index"; ty = a.T.Expr.ty; span = a.T.Expr.span } in
                Hashtbl.replace ctx.env l.T.Local.id (slot st a.T.Expr.ty id);
                let read = { a with T.Expr.node = T.Expr.Var (T.Name_ref.Local l) } in
                ([ Stat.Let { id; value = w.borrow st ctx span a } ], read))
          args
      in
      let args = List.map snd held in
      (pins @ List.concat_map fst held, { e with T.Expr.node = T.Expr.Subscript { s with target; args } })
  (* Default: only a subscript pins its arguments; any other expression pins nothing. *)
  | _ -> ([], e)

and arguments w ?direct st ctx span v args =
  List.map
    (fun ((p : T.Parameter.t), arg) ->
      match arg with
      | T.Arg.Value a -> argument w ?direct st ctx span v p.T.Parameter.local a
      | T.Arg.Block _ -> Diagnostic.bug ~span "lowering: a block argument to a verb it does not expand")
    (bound span v args)

(* An argument as the callee takes it (low-L6): a place the callee may write, or
   a borrowed owner, is lent by its address, a reference is minted or copied,
   a `^T` argument is moved, and a value is borrowed.

   A fresh owner moved into a `^T` parameter is made in this block's
   region. A callee that drops the owner leaves its blocks there (memory.md
   §3.5), so they are freed when this block drains, as they would be in the
   block's own scope, rather than piling up in an enclosing scope for as long
   as a loop runs. The block keeps an arena for that only when the callee can
   drop the owner, which Regions settles; a call through a function value,
   and a verb expanded here, which has no function of its own, can always
   drop it. *)
and argument w ?(direct = true) st ctx span v (p : T.Local.t) a =
  if viewed st v p then w.view st ctx span a
  else if by_address st v p then w.lend st ctx span a
  else if Tty.is_ref p.T.Local.ty then w.reference_to st ctx span a
  else if roaming st p.T.Local.ty then begin
    (if held st span p.T.Local.ty && not (w.is_place a) then
       if (not direct) || written_out st ctx v then
         (* A callee that Regions cannot see may drop the owner, so the arena
   stays. *)
         ctx.scope.wants <- (dropping, -1) :: ctx.scope.wants
       else
         let same (q : T.Local.t) = q.T.Local.id = p.T.Local.id in
         let index = Option.value ~default:(-1) (List.find_index same (locals v)) in
         ctx.scope.wants <- (symbol st v, index) :: ctx.scope.wants);
    w.moved st ctx span p.T.Local.ty a
  end
  else w.borrow st ctx span a

(* low-L12. A call that can end other than by finishing is switched on how it ended:
   a finished call gives its result, an aborted call runs its handler or the
   abort of the `match` it flows out of, and an exit ends this invocation
   too. The call is to [v]'s function, or through [fn], a function value's
   address. *)
and invoke w ?fn st ctx span v args handler =
  if pours st span v then begin
    if Option.is_some fn then refuse span "pooled variants: a function value that returns one";
    poured st span v args
  end
  else invoked w ?fn st ctx span v args handler

(* A call to a function that [pours] its result, given a new pool of its
   own to build the result in. *)
and poured st span v args =
  let handle = ty st span (Tty.strip_mode v.signature.S.ret) in
  let h = fresh st and label = fresh st and result = fresh st in
  let address = ptr (Expr.Address h) in
  let body =
    [
      Stat.Let { id = h; value = { Expr.node = Expr.Runtime { fn = Runtime.List_new; args = [] }; ty = handle } };
      Stat.Eval { Expr.node = Expr.Runtime { fn = Runtime.Pool_new; args = [ address ] }; ty = Nodes.Ty.Void };
      Stat.Eval { Expr.node = Expr.Call { fn = symbol st v; args = args @ [ address ] }; ty = Nodes.Ty.I64 };
      Stat.assign result { Expr.node = Expr.Local h; ty = handle };
    ]
  in
  { Expr.node = Expr.Expand { label; body; result = Some result }; ty = handle }

and invoked w ?fn st ctx span v args handler =
  let o = outcome st span v in
  let call =
    match fn with
    | Some fn -> Expr.Call_value { fn; args }
    | None -> Expr.Call { fn = symbol st v; args }
  in
  let value = { Expr.node = call; ty = returned o } in
  if plain o then value
  else
    let label = fresh st in
    let result = if o.ok = Nodes.Ty.Void then None else Some (fresh st) in
    let id = fresh st in
    let source = { Expr.node = Expr.Local id; ty = value.Expr.ty } in
    let payload index t = { Expr.node = Expr.Payload { value = source; index }; ty = t } in
    let on_abort =
      match handler with
      | Some h -> Lower_match.handle w ?dropped:v.signature.S.abort st ctx h label result
      | None -> ctx.abort
    in
    let finished =
      if o.ok = Nodes.Ty.Void then [ (done_, [ Stat.Leave label ]) ]
      else [ (done_, leave label result (payload done_ o.ok)) ]
    in
    let failed =
      match o.aborts with Some a -> [ (aborted, on_abort span (payload aborted a)) ] | None -> []
    in
    let left = if o.exit_ then [ (exited, ctx.finish span) ] else [] in
    let cases = finished @ failed @ left in
    let body = [ Stat.Let { id; value }; Stat.Switch { value = source; cases } ] in
    { Expr.node = Expr.Expand { label; body; result }; ty = o.ok }

(* Binds parameter [p] of an expanded verb, or the binder of a block that
   `@controlflow$run` runs, to the value argument [a], and returns the
   statements that run first. A block is spliced in where the body names
   the parameter. An array literal of stored elements is made into its array
   here, and one made already names its slot. Any other literal given to a
   concept-typed parameter stands for itself, with its leaves held in slots
   (Capture.walk). Any other value is bound by [bind_value]. *)
and bind_argument w st ctx span ~is_mut ~viewed ~into bind (p : T.Local.t) (a : T.Expr.t) =
  match Capture.classify ctx span p (T.Arg.Value a) with
  | Capture.Block -> (
      match a.T.Expr.node with
      | T.Expr.Var (T.Name_ref.Local l) -> (
          match lookup ctx span l with
          | Code c ->
              bind p (Code c);
              []
          | _ -> expected span "a block")
      (* Default: a block argument is a local bound to code; anything else is a compiler bug, and
         stops the build. *)
      | _ -> expected span "a block")
  (* An array literal's elements are values the caller's code
     names, so the array is made here, where the call is written,
     and the parameter names its slot. *)
  | Capture.Array { elem; count; _ } ->
      let arr = array_type elem count in
      let value = w.primitive st ctx span (Lazy.force array_constructor) [ T.Arg.Value a ] arr in
      let id = fresh st in
      bind p (slot st arr id);
      if held st span arr then
        let layout = layout st span arr in
        [ Stat.Hold { id; scope = arena st ctx.scope; value; layout } ]
      else [ Stat.Let { id; value } ]
  (* An array literal made into its array already, by a call that passed
     it on or by a spawned call (specialized): the parameter names its
     slot too. *)
  | Capture.Held b ->
      bind p b;
      []
  (* A literal stands for itself. *)
  | Capture.Written lit ->
      let lets, lit = captured w st ctx span ~into lit in
      bind p (Literal lit);
      lets
  | Capture.Value _ -> bind_value w st ctx span ~is_mut ~viewed:(viewed ()) bind p a

(* Whether [argument] passes [a] to the parameter [p] as a borrowed value,
   rather than as an address, a reference or a moved owner. *)
and borrows_value st v (p : T.Local.t) =
  not (viewed st v p || by_address st v p || Tty.is_ref p.T.Local.ty || roaming st p.T.Local.ty)

(* A value argument [a] bound to the parameter [p] of a verb being expanded
   (low-L11), or to a block's binder, which receives its value as a parameter
   does (control-flow.md §2.5): the subject or a borrowed owner to the
   caller's place, a `^T` argument to a slot this scope holds the moved value
   in, a large value to the caller's place too ([lends_large]), and any other
   argument to a new slot holding its value (low-L6). [is_mut]
   holds when the verb writes its parameters, and [viewed] when [p] is lent
   as a pooled variant's node. *)
and bind_value w st ctx span ~is_mut ~viewed bind (p : T.Local.t) (a : T.Expr.t) =
  match a with
  | { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); T.Expr.ty = at; _ }
    when (p.T.Local.name = "this" || (owned st p.T.Local.ty && not (roaming st p.T.Local.ty)))
         && (not viewed)
         && not (Tty.is_ref at) -> (
      match lookup ctx span l with
      | (Slot _ | Pointer _) as b ->
          bind p b;
          []
      | Future { settle; at = Some at } ->
          let id = fresh st in
          bind p (Pointer id);
          settle () @ [ Stat.Let { id; value = at } ]
      | _ -> expected span "a place")
  (* A verb that writes none of its parameters reads a local it is
     given in the caller's slot: nothing else in the call writes
     the storage the call borrows (memory.md §2.9.1), and no code
     the body runs can write it. *)
  | { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); T.Expr.ty = at; _ }
    when (not is_mut)
         && (not (Tty.is_ref at))
         && (not (Tty.is_ref p.T.Local.ty))
         && (not (roaming st p.T.Local.ty))
         && (not viewed)
         && match lookup ctx span l with Slot _ | Pointer _ -> true | _ -> false ->
      bind p (lookup ctx span l);
      []
  (* A pooled variant is lent as its node (Type_layout.pooled). *)
  | a when viewed ->
      let value = w.view st ctx span a in
      let id = fresh st in
      bind p (Node id);
      [ Stat.Let { id; value } ]
  (* Any other place the body may write, or that it borrows, is lent
     by its address. *)
  | a when p.T.Local.name = "this" || (owned st p.T.Local.ty && not (roaming st p.T.Local.ty)) ->
      let value = w.lend st ctx span a in
      let id = fresh st in
      bind p (Pointer id);
      [ Stat.Let { id; value } ]
  (* A taken owner is moved into a slot of its own, which this scope
     holds, so it dies with the scope unless the body moves it on. *)
  | a when roaming st p.T.Local.ty ->
      let value = w.moved st ctx span p.T.Local.ty a in
      let id = fresh st in
      bind p (slot st p.T.Local.ty id);
      [ Build.bind st ctx.scope span p.T.Local.ty id value ]
  | a when Tty.is_ref p.T.Local.ty ->
      let value = w.reference_to st ctx span a in
      let id = fresh st in
      bind p (slot st p.T.Local.ty id);
      [ Stat.Let { id; value } ]
  (* Default: any other argument is a borrowed value. *)
  | a ->
      let _, binding, held = held_borrow w st ctx span p.T.Local.ty a in
      bind p binding;
      [ held ]

(* low-L11. A parameter is bound to the code or storage it stands for in the body: a block
   argument to its code, a literal to itself, the subject or a borrowed
   owner to the caller's place, a `^T` argument to a slot this scope holds
   the moved value in, a large value to the caller's place ([lends_large]),
   and any other argument to a new slot holding its value (low-L6). *)
and expand w st ctx span v args handler ret =
  if List.exists (fun (_, key) -> String.equal key v.key) ctx.expanding then
    Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` expands into itself" v.signature.S.name);
  let pairs = bound span v args in
  let env = Hashtbl.create 8 in
  let bind (p : T.Local.t) b = Hashtbl.replace env p.T.Local.id b in

  let binds =
    List.concat
      (List.map
         (fun ((p : T.Parameter.t), arg) ->
           let p = p.T.Parameter.local in
           match arg with
           | T.Arg.Block block ->
               bind p (Code { block; ctx });
               []
           | T.Arg.Value a ->
               bind_argument w st ctx span ~is_mut:v.signature.S.is_mut
                 ~viewed:(fun () -> viewed st v p) ~into:env bind p a)
         pairs)
  in
  let t = ty st span ret in
  let label = fresh st in
  let result = if t = Nodes.Ty.Void then None else Some (fresh st) in
  (* An exit in the body ends the invocation the call was written in, and an
     exit in a verb the body calls ends the expansion (control-flow.md
     §4.2). *)
  let inner =
    {
      env;
      exit = Leave { label; result; ret };
      expanding = (v.decl, v.key) :: ctx.expanding;
      (* A verb written out that neither always expands nor is an
         expression verb is a walk. *)
      loop = (if (not (expands v)) && Option.is_none (size st v) then Walked else ctx.loop);
      (* The caller's handler and its end of the invocation are the
         caller's code, rendered at its provenance. *)
      abort =
        (let abort =
           match handler with
           | Some h -> Lower_match.handle w ?dropped:v.signature.S.abort st ctx h label result
           | None -> ctx.abort
         in
         fun span e -> rendered st ctx.provenance (fun () -> abort span e));
      resolve = None;
      finish = no_block;
      exit_call = (fun span -> rendered st ctx.provenance (fun () -> ctx.finish span));
      scope = ctx.scope;
      provenance = v.provenance;
    }
  in
  (* A body that only returns a value is replaced by that value, unless the
     value names the expansion, as an owner moved out of the expansion
     does. *)
  let named value =
    Traverse.exists_in [ Stat.Eval value ]
      (* Default: only an [Escape] can leave the label from an expression; any other expression does
         not. *)
      ~expr:(fun e -> match e.Expr.node with Expr.Escape { exit; _ } -> exit = Some label | _ -> false)
      (* Default: only a [Leave] of the label leaves it; any other statement does not. *)
      ~stat:(function Stat.Leave l -> l = label | _ -> false)
  in
  match binds @ rendered st v.provenance (fun () -> w.block st inner v.body) with
  | [ Stat.Assign { place = { local; path = []; deref = false; _ }; value }; Stat.Leave l ]
    when Some local = result && l = label && not (named value) ->
      value
  | [ Stat.Eval value; Stat.Leave l ] when result = None && l = label && not (named value) -> value
  (* So is a body that binds an argument and returns it, as a constructor
     that wraps its argument does. *)
  | [
      Stat.Let { id; value };
      Stat.Assign { place = { local; path = []; deref = false; _ }; value = { Expr.node = Expr.Local x; _ } };
      Stat.Leave l;
    ]
    when x = id && Some local = result && l = label && not (named value) ->
      value
  (* Default: any other body stays an expansion. *)
  | body -> { Expr.node = Expr.Expand { label; body; result }; ty = t }
