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

(* The address of an element (functions.md §2.9): a list's or an array's
   element, checked against its length, or the place a declared subscript's
   body names, with `this` bound to the target's place. *)
let subscript w st ctx span (target : T.Expr.t) (impl : T.Verb_ref.t) args =
  let int n = { Expr.node = Expr.Int (Int64.of_int n); ty = Nodes.Ty.I64 } in
  match (impl.owner, args) with
  | S.Intrinsic "@primitives$[]", [ index ] -> (
      let target_ty = Tty.strip_mode target.T.Expr.ty in
      match (element target_ty, array_of target_ty) with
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
      | Some ({ params = this :: rest; body = { stats = [ { node = T.Stat.Return e; _ } ]; _ }; _ }
             as v)
        when List.length rest = List.length args ->
          let env = Hashtbl.create 4 in
          let at = fresh st in
          Hashtbl.replace env this.T.Local.id (Pointer at);
          let binds =
            Stat.Let { id = at; value = w.lend st ctx span target }
            :: List.map2
                 (fun (p : T.Local.t) a ->
                   let id = fresh st in
                   Hashtbl.replace env p.T.Local.id (slot st p.T.Local.ty id);
                   Stat.Let { id; value = w.borrow st ctx span a })
                 rest args
          in
          let inner = { ctx with env; expanding = v.decl :: ctx.expanding } in
          let label = fresh st in
          let result = fresh st in
          (* The body's own storage: a subscript names where its element
             is, and an `&` element is where the reference is held, which
             the caller reads (Lower.expr, Subscript). *)
          let place =
            match w.storage st inner span e with
            | Some p -> p
            | None -> Diagnostic.bug ~span "lowering expected a subscript's body to name a place"
          in
          ptr
            (Expr.Expand
               { label; body = binds @ [ Stat.assign result place ]; result = Some result })
      | _ -> Diagnostic.bug ~span "lowering: a declared subscript with no single place to name")
  | _ -> Diagnostic.bug ~span "lowering: a subscript of no owner it knows"

(* Experimental pooled variants: whether [v]'s function builds its pooled
   result in a pool its caller gives it, as one more parameter after its
   own, and returns the position of the result's top node in that pool
   (Lower.into). A verb written out where it is called, or a verb that can
   abort or exit, returns its result as a plain value. *)
let pours st span (v : verb) =
  v.decl >= 0
  && pooled st (Tty.strip_mode v.signature.S.ret)
  && (not (expands v))
  && Option.is_none (size st v)
  && plain (outcome st span v)

(* A type written where a value goes, or a number given to an explicit
   number parameter, picks the instance, and an instance takes no parameter
   for that type or number (generics.md §5.3). *)
let passed (v : verb) args =
  let bound =
    if List.length v.signature.S.params = List.length args then
      List.map (fun (p : S.param) -> Option.is_some p.S.binds) v.signature.S.params
    else List.map (fun _ -> false) args
  in
  List.combine bound args
  |> List.filter_map (fun (bound, arg) ->
         match arg with
         | T.Arg.Value { T.Expr.node = T.Expr.Type_arg _; _ } -> None
         | _ -> if bound then None else Some arg)

(* Lent conversions (docs/design/lowering.md L11). Whether a value of a type
   is only looked at and owned by nothing that could write it: the type is
   not a reference, an owner, a `^T` or a pooled variant, and not a literal
   or block that stands for itself. *)
let plain_value st t =
  (not (Tty.is_ref t))
  && (not (Tty.is_roaming t))
  && (not (reference st t))
  && (not (pooled st t))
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
            (List.find_index (fun (p : T.Local.t) -> p.T.Local.id = l.T.Local.id) v.params)
      | _ -> None
  in
  match v.body.T.Block.stats with
  | [ { T.Stat.node = T.Stat.Return e; _ } ]
    when v.decl >= 0
         && (not v.signature.S.is_mut)
         && Option.is_none v.signature.S.abort
         && Tty.strip_mode e.T.Expr.ty = Tty.strip_mode v.signature.S.ret
         && List.for_all (fun (p : T.Local.t) -> plain_value st p.T.Local.ty) v.params ->
      path e []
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
      match l.T.Local.ty with Tty.Concept _ -> false | _ -> settled ctx l)
  | T.Expr.Var (T.Name_ref.Global _) -> true
  | T.Expr.Field { target; _ } -> inert st ctx target
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Bool_lit _ | T.Expr.Type_arg _ -> true
  | T.Expr.Text_lit pieces ->
      List.for_all (function T.Expr.Fragment _ -> true | T.Expr.Interpolation _ -> false) pieces
  | T.Expr.Call { callee = { owner = S.Intrinsic spelling; _ }; args; handler = None }
    when String.starts_with ~prefix:"@operators$" spelling
         || String.starts_with ~prefix:"@math$" spelling ->
      inert_args st ctx args
  | T.Expr.Construct { ctor = { owner = S.Intrinsic _; _ }; args; handler = None } ->
      inert_args st ctx args
  | T.Expr.Coerce { ctor = { owner = S.Intrinsic _; _ }; value = a } -> inert st ctx a
  | _ -> Option.is_some (lent st ctx e)

(* Whether every argument is [inert]: a block argument runs code that may
   write anything it reaches. *)
and inert_args st ctx args =
  List.for_all (function T.Arg.Value a -> inert st ctx a | T.Arg.Block _ -> false) args

(* L11. A call of a verb [returns_path] picks, rewritten as the member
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
    | T.Expr.Coerce { ctor = { owner = S.Declared id; instance; _ }; value } ->
        Some (id, instance, [ T.Arg.Value value ])
    | T.Expr.Call { callee = { owner = S.Declared id; instance; _ }; args; handler = None } ->
        Some (id, instance, args)
    | _ -> None
  in
  let* v = verb_of st id instance in
  let args = passed v args in
  let* index, fields =
    if List.length args = List.length v.params then returns_path st v else None
  in
  let others = List.filteri (fun i _ -> i <> index) args in
  let* root =
    match List.nth args index with
    | T.Arg.Value a
      when plain_value st a.T.Expr.ty
           && Tty.strip_mode a.T.Expr.ty = Tty.strip_mode (List.nth v.params index).T.Local.ty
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
    | _ -> None

(* A lent conversion's place may also be a member of an owner (a
   reference-type instance) that a local holds, as `jsonParse(this.text)`
   reads `this.text`'s String in place rather than copying it. The call that
   [lent_arguments] lends the place to writes nothing through its parameters,
   and its other arguments are [inert], so nothing reaches the owner while
   the call runs; a place that a spawned call may write back ([snapshots]) is
   still copied. *)
and owner_path st ctx (e : T.Expr.t) =
  if Tty.is_ref e.T.Expr.ty || Tty.is_roaming e.T.Expr.ty || pooled st e.T.Expr.ty then None
  else
    match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) -> if settled ctx l then Some e else None
    | T.Expr.Field { target; _ } -> Option.map (fun _ -> e) (owner_path st ctx target)
    | _ -> None

(* The arguments of a direct, unspawned call to [v], each a lent
   conversion's member path where [lent] finds one and the call can take
   that path: [v] writes nothing through its parameters, being no `mut` method
   and taking only value parameters, and every other argument is [inert],
   so nothing in the call writes the place while it is lent (memory.md
   §2.9.1). *)
let lent_arguments st ctx (v : verb) args =
  let lendable (p : T.Local.t) = plain_value st p.T.Local.ty && not (by_address st v p) in
  let lent_at i a =
    match a with
    | T.Arg.Value e -> (
        match lent st ctx e with
        | Some path when inert_args st ctx (List.filteri (fun j _ -> j <> i) args) ->
            T.Arg.Value path
        | _ -> a)
    | T.Arg.Block _ -> a
  in
  if
    v.signature.S.is_mut
    || List.length args <> List.length v.params
    || not (List.for_all lendable v.params)
  then args
  else List.mapi lent_at args

let rec call w st ctx span verb args handler ret : Expr.t =
  match verb with
  | None -> Diagnostic.bug ~span "lowering: a call to a verb it has no body for"
  | Some v -> (
      match passed v args with
      | T.Arg.Value subject :: rest when v.signature.S.is_mut && subscripted subject ->
          located_last w st ctx span v subject rest handler ret
      | args -> plain_call w st ctx span v args handler ret)

and plain_call w st ctx span v args handler ret =
  if writes_out w st ctx span v args then expand w st ctx span v args handler ret
  else invoke w st ctx span v (arguments w st ctx span v (lent_arguments st ctx v args)) handler

(* Whether this call to [v] is replaced by its body (L11). A call to an
   expression verb is not replaced when it gives a fresh value to a value
   parameter that owns blocks: written out, the value would be held in a slot
   of the caller's and copied wherever the body keeps it, whereas the verb's
   function takes the value over (Regions.taken_params). *)
and writes_out w st ctx span v args =
  expands v
  || (inlines st ctx v || walks st ctx v)
     && List.length args = List.length v.params
     && not
          (List.exists2
             (fun (p : T.Local.t) a ->
               match a with
               | T.Arg.Value e ->
                   p.T.Local.name <> "this"
                   && (not (owned st p.T.Local.ty))
                   && (not (Tty.is_ref p.T.Local.ty))
                   && (not (roaming st p.T.Local.ty))
                   && held st span p.T.Local.ty
                   && not (w.is_place e)
               | T.Arg.Block _ -> false)
             v.params args)

(* A call through a function value, which is read before its arguments. *)
and call_value w st ctx span (callee : T.Expr.t) args handler =
  match Tty.strip_mode callee.T.Expr.ty with
  | Tty.Verb fv -> (
      let v = value_verb "value" fv (value_params span fv) { T.Block.stats = []; span } in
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
  | _ -> Diagnostic.bug ~span "lowering expected a function value here"

(* A `!` call whose subject is reached through a subscript (memory.md §2.12):
   the subject's operands run first, then the arguments, each held in a slot
   of its own in written order, and only then is the subject located, so an
   argument that moves the list holding the subject moves it before the call
   finds where the element is. *)
and located_last w st ctx span v subject rest handler ret =
  let lets, args = held_last w st ctx span v subject rest in
  held_in st lets (plain_call w st ctx span v args handler ret)

(* The subject's operands pinned and each argument held, as [located_last]
   needs them, for any call form that runs a `!` call on a subscripted
   subject: returns the statements, and the arguments to pass. *)
and held_last w ?direct st ctx span v subject rest =
  let pins, subject = pinned w st ctx span subject in
  let held =
    match v.params with
    | _ :: params when List.length params = List.length rest ->
        List.map2 (held_argument w ?direct st ctx span v) params rest
    | _ -> Diagnostic.bug ~span "lowering: a `!` call with the wrong arguments"
  in
  (pins @ List.concat_map fst held, T.Arg.Value subject :: List.map snd held)

(* One argument for parameter [p], run now and held in a slot of its own:
   returns the statement that holds the argument, and the argument that reads
   it back. A literal or a block that an expanded verb takes stands for
   itself, so it is passed on unchanged. *)
and held_argument w ?direct st ctx span v (p : T.Local.t) a =
  match (a, p.T.Local.ty) with
  (* An array literal's elements are values, so the array is made now, as
     [expand] would make it where it binds the parameter. *)
  | T.Arg.Value e, Tty.Concept (Tty.Array_lit (t, n))
    when expands v && stored_elements t && is_array_lit (literal_of ctx e) ->
      let arr = array_type t n in
      let value = w.primitive st ctx span "@primitives$Array" [ a ] arr in
      let id = fresh st in
      let l = { p with T.Local.id = -id } in
      Hashtbl.replace ctx.env l.T.Local.id (slot st arr id);
      let hold =
        if held st span arr then Stat.Hold { id; scope = arena st ctx.scope; value; layout = layout st span arr }
        else Stat.Let { id; value }
      in
      ([ hold ], T.Arg.Value { e with T.Expr.node = T.Expr.Var (T.Name_ref.Local l) })
  | T.Arg.Value e, Tty.Concept _ when expands v ->
      let lets, lit = captured w st ctx span ~into:ctx.env (literal_of ctx e) in
      if lets = [] then ([], T.Arg.Value e) else (lets, T.Arg.Value lit)
  | T.Arg.Value e, _ ->
      let value = argument w ?direct st ctx span v p e in
      let id = fresh st in
      let l = { p with T.Local.id = -id } in
      Hashtbl.replace ctx.env l.T.Local.id
        (if by_address st v p then pointer_binding st v p id else slot st p.T.Local.ty id);
      let read = { e with T.Expr.node = T.Expr.Var (T.Name_ref.Local l) } in
      ([ Stat.Let { id; value } ], T.Arg.Value read)
  | (T.Arg.Block _ as b), _ -> ([], b)

(* A string literal given to a concept parameter, with each value
   interpolated into it evaluated where the literal is written, in written
   order, and a copy of each value held in a slot of this scope (types.md
   §2.8): returns the statements that hold the copies, and the literal
   rewritten to read the slots. The slots are also named in [into], where
   the body reads the literal. A literal passed on from a parameter already
   reads its slots, which are given to [into] unchanged. *)
and captured w st ctx span ~into (lit : T.Expr.t) =
  match lit.T.Expr.node with
  | T.Expr.Text_lit pieces when interpolates lit ->
      let prim = Tst.Intrinsics.prim "String" in
      let piece = function
        | T.Expr.Interpolation { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); _ } as p
          when l.T.Local.name = interpolated_name ->
            Hashtbl.replace into l.T.Local.id (lookup ctx span l);
            ([], p)
        | T.Expr.Interpolation v ->
            let id = fresh st in
            let l = { T.Local.id = -id; name = interpolated_name; ty = prim; span = v.T.Expr.span } in
            let b = slot st prim id in
            Hashtbl.replace ctx.env l.T.Local.id b;
            Hashtbl.replace into l.T.Local.id b;
            let hold = Build.bind st ctx.scope span prim id (w.moved st ctx span prim v) in
            ([ hold ], T.Expr.Interpolation { v with T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = prim })
        | p -> ([], p)
      in
      let held = List.map piece pieces in
      (List.concat_map fst held, { lit with T.Expr.node = T.Expr.Text_lit (List.map snd held) })
  (* A map literal's keys and values, each run once where the literal is
     written, in written order, and held in a slot of this scope, so that a
     body reading the keys and then the values runs no entry twice
     (generics.md §8.7). *)
  | T.Expr.Map_lit entries ->
      let k, v =
        match lit.T.Expr.ty with Tty.Concept (Tty.Map_lit (k, v)) -> (k, v) | _ -> (Tty.Error, Tty.Error)
      in
      let hold = held_entry w st ctx span ~into in
      let held =
        List.map
          (fun (key, value) ->
            let a, key = hold k key in
            let b, value = hold v value in
            (a @ b, (key, value)))
          entries
      in
      (List.concat_map fst held, { lit with T.Expr.node = T.Expr.Map_lit (List.map snd held) })
  (* An array literal of literals, each element captured as its own literal
     is, so a string element's interpolated values run where the array
     literal is written. *)
  | T.Expr.Array_lit items when literal_elements lit.T.Expr.ty ->
      let held = List.map (fun i -> captured w st ctx span ~into (literal_of ctx i)) items in
      (List.concat_map fst held, { lit with T.Expr.node = T.Expr.Array_lit (List.map snd held) })
  (* An array literal of stored elements inside another literal, such as a
     map's value `[effect(), I64(2)]`: each element runs once, where the
     outer literal is written, and is held in a slot, as a map's entries
     are. *)
  | T.Expr.Array_lit items -> (
      match lit.T.Expr.ty with
      | Tty.Concept (Tty.Array_lit (t, _)) ->
          let held = List.map (held_entry w st ctx span ~into t) items in
          (List.concat_map fst held, { lit with T.Expr.node = T.Expr.Array_lit (List.map snd held) })
      | _ -> ([], lit))
  | _ -> ([], lit)

(* One entry of a literal of type [t], run where the literal is written and
   held in a slot of this scope, which [into] names too: returns the
   statement that holds it, and the entry rewritten to read the slot. An
   entry already held is named in [into] unchanged, and an entry that is a
   literal itself, such as `"a"` in a `@concepts$Map<@concepts$String, V>`,
   has no storage: it is captured as a lone literal is, and converts where
   the outer literal meets a fixed type (types.md §4.2). *)
and held_entry w st ctx span ~into t (e : T.Expr.t) =
  match (t, e.T.Expr.node) with
  | Tty.Concept _, _ -> captured w st ctx span ~into (literal_of ctx e)
  | _, T.Expr.Var (T.Name_ref.Local l) when l.T.Local.name = entry_name ->
      Hashtbl.replace into l.T.Local.id (lookup ctx span l);
      ([], e)
  | _, _ ->
      let id = fresh st in
      let l = { T.Local.id = -id; name = entry_name; ty = t; span = e.T.Expr.span } in
      let b = slot st t id in
      Hashtbl.replace ctx.env l.T.Local.id b;
      Hashtbl.replace into l.T.Local.id b;
      let held = Build.bind st ctx.scope span t id (w.moved st ctx span t e) in
      ([ held ], { e with T.Expr.node = T.Expr.Var (T.Name_ref.Local l); ty = t })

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
      let held =
        List.map
          (fun (a : T.Expr.t) ->
            let id = fresh st in
            let l = { T.Local.id = -id; name = "index"; ty = a.T.Expr.ty; span = a.T.Expr.span } in
            Hashtbl.replace ctx.env l.T.Local.id (slot st a.T.Expr.ty id);
            let read = { a with T.Expr.node = T.Expr.Var (T.Name_ref.Local l) } in
            (Stat.Let { id; value = w.borrow st ctx span a }, read))
          args
      in
      let args = List.map snd held in
      (pins @ List.map fst held, { e with T.Expr.node = T.Expr.Subscript { s with target; args } })
  | _ -> ([], e)

and arguments w ?direct st ctx span v args =
  List.map2
    (fun (p : T.Local.t) arg ->
      match arg with
      | T.Arg.Value a -> argument w ?direct st ctx span v p a
      | T.Arg.Block _ -> Diagnostic.bug ~span "lowering: a block argument to a verb it does not expand")
    v.params args

(* An argument as the callee takes it (L6): a place the callee may write, or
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
         let index = Option.value ~default:(-1) (List.find_index same v.params) in
         ctx.scope.wants <- (symbol st v, index) :: ctx.scope.wants);
    w.moved st ctx span p.T.Local.ty a
  end
  else w.borrow st ctx span a

(* L12. A call that can end other than by finishing is switched on how it ended:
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

(* L11. A parameter is bound to the code or storage it stands for in the body: a block
   argument to its code, a literal to itself, the subject or a borrowed
   owner to the caller's place, a `^T` argument to a slot this scope holds
   the moved value in, and any other argument to a new slot holding its
   value (L6). *)
and expand w st ctx span v args handler ret =
  if List.mem v.decl ctx.expanding then
    Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` expands into itself" v.signature.S.name);
  if List.length args <> List.length v.params then
    Diagnostic.bug ~span "lowering expected an argument for every parameter";
  let env = Hashtbl.create 8 in
  let bind (p : T.Local.t) b = Hashtbl.replace env p.T.Local.id b in

  let binds =
    List.concat
      (List.map2
         (fun (p : T.Local.t) arg ->
           match (arg, p.T.Local.ty) with
           | T.Arg.Block block, _ ->
               bind p (Code { block; ctx });
               []
           | T.Arg.Value a, Tty.Concept Tty.Block -> (
               match a.T.Expr.node with
               | T.Expr.Var (T.Name_ref.Local l) -> (
                   match lookup ctx span l with
                   | Code c ->
                       bind p (Code c);
                       []
                   | _ -> Diagnostic.bug ~span "lowering expected a block here")
               | _ -> Diagnostic.bug ~span "lowering expected a block here")
           (* An array literal's elements are values the caller's code
              names, so the array is made here, where the call is written,
              and the parameter names its slot. *)
           | T.Arg.Value a, Tty.Concept (Tty.Array_lit (t, n))
             when stored_elements t && is_array_lit (literal_of ctx a) ->
               let arr = array_type t n in
               let value = w.primitive st ctx span "@primitives$Array" [ arg ] arr in
               let id = fresh st in
               bind p (slot st arr id);
               if held st span arr then
                 let layout = layout st span arr in
                 [ Stat.Hold { id; scope = arena st ctx.scope; value; layout } ]
               else [ Stat.Let { id; value } ]
           (* A literal stands for itself. A spawned call's array literal is
              a value in a slot by now (specialized), which the parameter
              names too. *)
           | T.Arg.Value a, Tty.Concept _ -> (
               let lit = literal_of ctx a in
               match lit.T.Expr.node with
               | T.Expr.Var (T.Name_ref.Local l) -> (
                   match lookup ctx span l with
                   | (Slot _ | Pointer _) as b ->
                       bind p b;
                       []
                   | _ ->
                       bind p (Literal lit);
                       [])
               | _ ->
                   let lets, lit = captured w st ctx span ~into:env lit in
                   bind p (Literal lit);
                   lets)
           | ( T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); T.Expr.ty = at; _ },
               _ )
             when (p.T.Local.name = "this" || (owned st p.T.Local.ty && not (roaming st p.T.Local.ty)))
                  && (not (viewed st v p))
                  && not (Tty.is_ref at) -> (
               match lookup ctx span l with
               | (Slot _ | Pointer _) as b ->
                   bind p b;
                   []
               | Future { settle; at = Some at } ->
                   let id = fresh st in
                   bind p (Pointer id);
                   settle () @ [ Stat.Let { id; value = at } ]
               | _ -> Diagnostic.bug ~span "lowering expected a place here")
           (* A verb that writes none of its parameters reads a local it is
              given in the caller's slot: nothing else in the call writes
              the storage the call borrows (memory.md §2.9.1), and no code
              the body runs can write it. *)
           | ( T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); T.Expr.ty = at; _ },
               _ )
             when (not v.signature.S.is_mut)
                  && (not (Tty.is_ref at))
                  && (not (Tty.is_ref p.T.Local.ty))
                  && (not (roaming st p.T.Local.ty))
                  && (not (viewed st v p))
                  && match lookup ctx span l with Slot _ | Pointer _ -> true | _ -> false ->
               bind p (lookup ctx span l);
               []
           (* A pooled variant is lent as its node (Type_layout.pooled). *)
           | T.Arg.Value a, _ when viewed st v p ->
               let value = w.view st ctx span a in
               let id = fresh st in
               bind p (Node id);
               [ Stat.Let { id; value } ]
           (* Any other place the body may write, or that it borrows, is lent
              by its address. *)
           | T.Arg.Value a, _
             when p.T.Local.name = "this" || (owned st p.T.Local.ty && not (roaming st p.T.Local.ty)) ->
               let value = w.lend st ctx span a in
               let id = fresh st in
               bind p (Pointer id);
               [ Stat.Let { id; value } ]
           (* A taken owner is moved into a slot of its own, which this scope
              holds, so it dies with the scope unless the body moves it on. *)
           | T.Arg.Value a, _ when roaming st p.T.Local.ty ->
               let value = w.moved st ctx span p.T.Local.ty a in
               let id = fresh st in
               bind p (slot st p.T.Local.ty id);
               [ Build.bind st ctx.scope span p.T.Local.ty id value ]
           | T.Arg.Value a, _ ->
               let value =
                 if Tty.is_ref p.T.Local.ty then w.reference_to st ctx span a
                 else w.borrow st ctx span a
               in
               let id = fresh st in
               bind p (slot st p.T.Local.ty id);
               [ Stat.Let { id; value } ])
         v.params args)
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
      expanding = v.decl :: ctx.expanding;
      (* A verb written out that neither always expands nor is an
         expression verb is a walk. *)
      loop = (if (not (expands v)) && Option.is_none (size st v) then Walked else ctx.loop);
      abort =
        (match handler with
        | Some h -> Lower_match.handle w ?dropped:v.signature.S.abort st ctx h label result
        | None -> ctx.abort);
      resolve = None;
      finish = no_block;
      exit_call = ctx.finish;
      scope = ctx.scope;
    }
  in
  (* A body that only returns a value is replaced by that value, unless the
     value names the expansion, as an owner moved out of the expansion
     does. *)
  let named value =
    Traverse.exists_in [ Stat.Eval value ]
      ~expr:(fun e -> match e.Expr.node with Expr.Escape { exit; _ } -> exit = Some label | _ -> false)
      ~stat:(function Stat.Leave l -> l = label | _ -> false)
  in
  match binds @ w.block st inner v.body with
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
  | body -> { Expr.node = Expr.Expand { label; body; result }; ty = t }
