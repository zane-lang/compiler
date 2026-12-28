(* Lowering's spawned calls (docs/design/lowering.md §9): the frame a
   spawned call's arguments are stored in, the function that runs the call
   on another thread, and the code that settles how the call ended. The walk
   in [Lower] is [w]. *)

module Cite = Diagnostic.Cite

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

(* A spawned call needs a function to run on another thread, which a verb
   expanded where it is called does not have (low-L11). Such a verb gets a
   function of its own, named `zane.expanded.N`: the verb with each literal it
   was given bound where its body reads the literal, one function for each
   verb and set of literals. A block argument cannot be spawned (concurrency.md
   §3.1), and an array literal's elements are values the spawn makes, so the
   array literal's parameter becomes a parameter the function takes, of the
   array's type. So does each leaf of any other literal it is given
   (Capture.walk), such as a value interpolated into a string literal
   (types.md §2.8) or a map literal's key or value (generics.md §8.7), also
   in a literal that is an entry of an array or map literal: the function
   takes the leaf's value, and the literal it is given reads that
   parameter. *)
let specialized st ctx span (v : verb) args =
  let pairs = List.map (fun ((p : T.Parameter.t), a) -> (p.T.Parameter.local, a)) (bound span v args) in
  (* A leaf of a literal given to the spawned call (Capture.walk): a
     parameter of the function, whose argument runs where the call is
     spawned. A leaf held already is read from its slot there. *)
  let param (leaf : Capture.leaf) =
    let l = { T.Local.id = -fresh st; name = leaf.Capture.name; ty = leaf.Capture.ty; span = leaf.Capture.source.T.Expr.span } in
    ([ Either.Right (l, T.Arg.Value leaf.Capture.source) ], l)
  in
  (* The array literal's parameter becomes one of the array's type, which
     the function takes, made from the argument where the call is spawned. *)
  let made (p : T.Local.t) arg elem count =
    let arr = array_type elem count in
    let ctor =
      Tst.Call.intrinsic_ref (Tst.Intrinsic.Construct Tst.Intrinsic.Array_literal) ~where:(fun s ->
          Tty.is_prim Tst.Intrinsic.Array s.Tst.Signature.ret
          (* Default: only an array literal concept is the argument type sought; any other type is
             not. *)
          && match Tst.Call.takes s with Some (Tty.Concept (Tty.Array_lit _)) -> true | _ -> false)
    in
    let a = match arg with T.Arg.Value a -> a | T.Arg.Block _ -> expected span "an array literal" in
    let built = { a with T.Expr.node = T.Expr.Construct { ctor; args = [ arg ]; handler = None }; ty = arr } in
    [ Either.Right ({ p with T.Local.ty = arr }, T.Arg.Value built) ]
  in
  let literals, kept =
    List.partition_map Fun.id
    @@ List.concat_map
      (fun ((p : T.Local.t), arg) ->
        match Capture.classify ctx span p arg with
        | Capture.Value _ -> [ Either.Right (p, arg) ]
        | Capture.Block -> refuse span (Cite.spec "concurrency.md" [ "3.1" ] "a call that takes a block cannot be spawned")
        | Capture.Array { elem; count; _ } -> made p arg elem count
        (* A parameter of stored elements takes the array, however the
           argument holds it: written, or made into its array already. *)
        | (Capture.Held _ | Capture.Written _) as c -> (
            match (Capture.stored_array p.T.Local.ty, c) with
            | Some (elem, count), _ -> made p arg elem count
            (* Any other literal is bound where the function's body reads
               it, with each of its leaves a parameter of the function. *)
            | None, Capture.Written lit ->
                let params, lit = Capture.walk ctx span ~store:param lit in
                Either.Left (p.T.Local.id, lit) :: params
            | None, _ -> refuse span "lowering cannot spawn this call: a literal it is given is held in storage"))
      pairs
  in
  let rec text (_, (e : T.Expr.t)) =
    match e.T.Expr.node with
    (* An array or map literal of literals, each entry as its own literal
       is: the rows in written order, a map entry's key and value in one
       row. *)
    | T.Expr.Array_lit _ -> rows_text "[" ", " "]" e
    | T.Expr.Map_lit _ -> rows_text "{" "; " "}" e
    | T.Expr.Integer_lit s | T.Expr.Decimal_lit s -> s
    | T.Expr.Text_lit pieces ->
        (* Each fragment quoted, so a `\%` the text holds never reads as a
           site, and two literals that differ only in where a site falls
           never share a key. *)
        String.concat " "
          (List.map (function T.Expr.Fragment s -> Printf.sprintf "%S" s | T.Expr.Interpolation _ -> "\\%") pieces)
    (* Default: the checker gives a spawn's specialization only a literal here, so anything else is
       a compiler bug and stops the build. *)
    | _ -> expected span "a literal"
  and rows_text opening between closing e =
    let row entries = String.concat ", " (List.map entry_text entries) in
    opening ^ String.concat between (List.map row (Tst.Entries.entry_rows e)) ^ closing
  (* An entry the function takes as a parameter shapes it only by being
     there; one that is a literal itself is written into it. *)
  and entry_text (e : T.Expr.t) =
    match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) when l.T.Local.name = entry_name -> "_"
    (* Default: only the entry local stands for a hole; any other expression is written out as its
       literal. *)
    | _ -> text (0, literal_of ctx e)
  in
  let key = Printf.sprintf "expanded %s(%s)" v.key (String.concat ", " (List.map text literals)) in
  (* A parameter the function still takes keeps its row, at its new
     position and type; one captured out of a literal (Capture.walk) is new. *)
  let params =
    List.mapi
      (fun index (l : T.Local.t) ->
        match List.find_opt (fun (p : T.Parameter.t) -> p.T.Parameter.local.T.Local.id = l.T.Local.id) v.params with
        | Some p -> { p with T.Parameter.index; local = l }
        | None -> { T.Parameter.param = S.param l.T.Local.name l.T.Local.ty; index; local = l; subject = false })
      (List.map fst kept)
  in
  let signature = { v.signature with S.home = S.Namespace "zane" } in
  let v' = { v with key; params; literals; signature } in
  if not (Hashtbl.mem st.symbols key) then begin
    Hashtbl.replace st.symbols key (Printf.sprintf "zane.expanded.%d" (numbered st.expanded));
    Queue.add v' st.pending
  end;
  (v', List.map snd kept)

(* A spawned call to an intrinsic, which has no function of its own, runs
   through a function named `zane.intrinsic.N` that takes the call's
   arguments and makes the call. A capability's one instance, such as the
   console, stays where the call reads it. A `mut` method's
   subject that is a place of the program's is the function's own `mut`
   subject, `this`, lent by its address as a declared method's subject is
   (low-L6), so the call writes the caller's place. *)
let wrapped st span (callee : T.Verb_ref.t) args ret =
  let spelling = match callee.owner with S.Intrinsic r -> r.Tst.Intrinsic.spelling | S.Declared _ -> "" in
  let s = callee.T.Verb_ref.signature in
  let abort = Option.map (Tty.subst (Tst.Call.instance callee)) s.S.abort in
  let is_mut =
    match args with
    | T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Intrinsic _) | T.Expr.Foreign_global _; _ } :: _ -> false
    (* Default: a call with a subject writes it when the verb is [mut], unless the subject is an
       intrinsic name. *)
    | _ :: _ -> s.S.is_mut
    | [] -> false
  in
  let parts =
    List.mapi
      (fun i arg ->
        match arg with
        | T.Arg.Value ({ T.Expr.node = T.Expr.Var (T.Name_ref.Intrinsic _) | T.Expr.Foreign_global _; _ } as a) -> (None, a)
        (* Default: only an intrinsic name is passed as it is; any other argument is bound to a
           fresh local. *)
        | T.Arg.Value a ->
            let id = -1 - i and ty = a.T.Expr.ty and span = a.T.Expr.span in
            let name = if i = 0 && is_mut then "this" else string_of_int i in
            let l = { T.Local.id; name; ty; span } in
            (Some (l, arg), { a with T.Expr.node = T.Expr.Var (T.Name_ref.Local l) })
        | T.Arg.Block _ -> Diagnostic.bug ~span "lowering: a block argument cannot be spawned")
      args
  in
  let taken = List.filter_map fst parts in
  let given = List.map (fun (_, a) -> T.Arg.Value a) parts in
  let call = T.Expr.Call { callee; args = given; handler = None } in
  let call = { T.Expr.node = call; ty = ret; span } in
  let body = { T.Block.binder = None; stats = [ { T.Stat.node = T.Stat.Return call; span } ]; span } in
  let signature =
    {
      S.owner = callee.owner;
      name = spelling;
      home = S.Namespace "zane";
      kind = S.Function;
      generics = [];
      params = [];
      ret;
      abort;
      is_mut;
    }
  in
  let n = numbered st.intrinsics in
  let key = Printf.sprintf "intrinsic %d" n in
  let v =
    { decl = -1; key; instance = []; signature; params = rows ~subject:is_mut (List.map fst taken); body; literals = []; provenance = st.provenance }
  in
  Hashtbl.replace st.symbols key (Printf.sprintf "zane.intrinsic.%d" n);
  Queue.add v st.pending;
  (v, List.map snd taken)

(* A spawned call to [v]'s function, or through [fn], a function value's
   address, which runs before the arguments and is stored in the frame ahead
   of them. [writes] is whether the call may write its subject. *)
let spawn_call w st ctx span v fn ~writes passed handler =
  let o = outcome st span v in
  let whole = returned o in
  let args = Lower_calls.arguments w ~direct:(Option.is_none fn) st ctx span v passed in
  (* A `mut` subject reached through an owner is copied into the frame,
     and the call works on the copy, which it writes back when it
     returns (§4.4). A function value's subject is lent by its address
     (low-L14), so a subject the function value may not write is read into the
     frame here, where the spawn is written, as a subject passed by value
     is. *)
  let subject =
    match bound span v passed with
    | ({ T.Parameter.local = this; subject = true; _ }, T.Arg.Value subject) :: _
      when by_address st v this
           && (not (owned st this.T.Local.ty))
           && (through_owner st subject || not writes) ->
        Some (this.T.Local.ty, through_owner st subject && snapshots st subject)
    | _ -> None
  in
  let pre, args =
    match (subject, args) with
    | Some (t, shared), first :: rest ->
        let loc = fresh st in
        let place = { Expr.node = Expr.Local loc; ty = Nodes.Ty.Ptr } in
        let read = if shared then Expr.Snapshot place else Expr.Deref place in
        let value = { Expr.node = read; ty = ty st span t } in
        let copy =
          if writes && owns st span t then
            { value with Expr.node = Expr.Copy { value; layout = layout st span t } }
          else value
        in
        ([ Stat.Let { id = loc; value = first } ], (place :: rest) @ [ copy ])
    | _ -> ([], args)
  in
  let fns = Option.to_list fn in
  let shift = List.length fns in
  let stored = fns @ args in
  let copied = List.length stored in
  (* A subject that owns blocks is written in a region of its own
     (Expr.island). The copy is read through a pointer stored after it,
     which the region's maker repoints. *)
  let island =
    if not writes then None
    else
      let sized t =
        { Expr.field = 0; copy = None; size = fst (Nodes.Ty.size_align (ty st span t)); value_layout = layout st span t }
      in
      match (subject, bound span v passed) with
      | Some (t, _), _ when owns st span t -> Some { (sized t) with Expr.field = copied + 1; copy = Some copied }
      | None, ({ T.Parameter.local = this; subject = true; _ }, T.Arg.Value _) :: _
        when by_address st v this
             && (not (owned st this.T.Local.ty))
             && owns st span this.T.Local.ty ->
          Some { (sized this.T.Local.ty) with Expr.field = 1 + shift }
      | _ -> None
  in
  let extra = match island with Some { Expr.copy = Some _; _ } -> [ Nodes.Ty.Ptr ] | _ -> [] in
  let frame = Nodes.Ty.Struct ((whole :: List.map (fun (a : Expr.t) -> a.Expr.ty) stored) @ extra) in
  let at = fresh st in
  let member i = ptr (Expr.Offset { base = local_ptr at; within = frame; path = [ i ] }) in
  let subject_at =
    match island with
    | Some { Expr.copy = Some _; field; _ } -> { Expr.node = Expr.Deref (member field); ty = Nodes.Ty.Ptr }
    | _ -> member copied
  in
  let passes =
    if Option.is_some subject then List.filteri (fun i _ -> i < List.length args - 1) args
    else args
  in
  let read i (a : Expr.t) =
    if i = 0 && Option.is_some subject then subject_at
    else { Expr.node = Expr.Deref (member (i + 1 + shift)); ty = a.Expr.ty }
  in
  let given = List.mapi read passes in
  let call =
    match fn with
    | Some _ ->
        let fn = { Expr.node = Expr.Deref (member 1); ty = Nodes.Ty.Ptr } in
        { Expr.node = Expr.Call_value { fn; args = given }; ty = whole }
    | None -> { Expr.node = Expr.Call { fn = symbol st v; args = given; from = Sites.of_call ctx.site span v.signature }; ty = whole }
  in
  let writeback =
    match subject with
    | Some (t, _) when writes ->
        let size = fst (Nodes.Ty.size_align (ty st span t)) in
        let int n = { Expr.node = Expr.Int (Int64.of_int n); ty = Nodes.Ty.I64 } in
        let target = { Expr.node = Expr.Deref (member (1 + shift)); ty = Nodes.Ty.Ptr } in
        let back =
          Expr.Runtime
            {
              fn = Runtime.Writeback;
              args = [ target; subject_at; int size; layout_table (layout st span t) ];
            }
        in
        [ Stat.Eval { Expr.node = back; ty = Nodes.Ty.Void } ]
    | _ -> []
  in
  let body =
    (if whole = Nodes.Ty.Void then [ Stat.Eval call ]
     else [ Stat.Store { address = member 0; value = call } ])
    @ writeback
  in
  let thunk = Printf.sprintf "zane.spawn.%d" (List.length st.spawned + 1) in
  st.spawned <-
    {
      Func.symbol = thunk;
      linkage = Linkage.Local;
      params = [ (at, Nodes.Ty.Ptr) ];
      places = [];
      ret = Nodes.Ty.Void;
      body;
      values = [];
    }
    :: st.spawned;
  let task = fresh st in
  let dest = if whole = Nodes.Ty.Void then None else Some (fresh st) in
  let home =
    if plain o then layout st span v.signature.S.ret else outcome_layout st span v
  in
  let scope = arena st ctx.scope in
  let spawned = Stat.Spawn { task; scope; thunk; frame; args = stored; dest; layout = home; island } in
  let slot = Option.map (fun id -> ptr (Expr.Address id)) dest in
  if plain o then
    (pre @ [ spawned ], Future { settle = (fun () -> [ Stat.Join task ]); at = slot })
  else
    let slot =
      match slot with
      | Some slot -> slot
      | None -> Diagnostic.bug ~span "lowering: a spawn with an outcome has nowhere to put it"
    in
    let pending = fresh st in
    let payload i = ptr (Expr.Offset { base = slot; within = whole; path = [ i ] }) in
    let settle () =
      let label = fresh st in
      let resolve _ value =
        let value = outcome_case o done_ value in
        [ Stat.Place { address = slot; value; layout = home }; Stat.Leave label ]
      in
      let on_abort =
        match handler with
        | Some h ->
            Lower_match.handle w ~resolve ?dropped:v.signature.S.abort st ctx h label None
        | None -> ctx.abort
      in
      let failed =
        match (o.aborts, v.signature.S.abort) with
        | Some a, Some t ->
            let l = layout st span t in
            let value = Expr.Take { address = payload aborted; layout = l } in
            let value = { Expr.node = value; ty = a } in
            [ (aborted, on_abort span value) ]
        | _ -> []
      in
      let left = if o.exit_ then [ (exited, ctx.finish span) ] else [] in
      let cases = ((done_, []) :: failed) @ left in
      let flag = { Expr.node = Expr.Local pending; ty = Nodes.Ty.I1 } in
      let whole = { Expr.node = Expr.Deref slot; ty = whole } in
      let once =
        [
          Stat.assign pending { Expr.node = Expr.Bool false; ty = Nodes.Ty.I1 };
          Stat.Switch { value = whole; cases };
        ]
      in
      let body = [ Stat.Join task; Stat.If { cond = flag; body = once } ] in
      let settled = Expr.Expand { label; body; result = None } in
      [ Stat.Eval { Expr.node = settled; ty = Nodes.Ty.Void } ]
    in
    ctx.scope.settles <- settle :: ctx.scope.settles;
    let unsettled = { Expr.node = Expr.Bool true; ty = Nodes.Ty.I1 } in
    let first = Stat.Let { id = pending; value = unsettled } in
    let at = if o.ok = Nodes.Ty.Void then None else Some (payload done_) in
    (pre @ [ first; spawned ], Future { settle; at })

(* A map literal given to a spawned call is grouped by key here, where it
   is written, before the call starts (generics.md §8.7): its entries are
   held in slots of this scope and grouped (Lower_calls.captured), and the
   function the call runs on takes each slot's value, its flags among them,
   as a parameter. The arguments written before it run first, as a call's
   arguments do, so each argument up to the last such literal is held in
   a slot of its own, in written order (Lower_calls.held_argument), and
   those after it run with the call. Arguments holding no map literal the
   checker groups are passed as they are. *)
let grouped_here w st ctx span v (args : T.Arg.t list) =
  let rec grouping (e : T.Expr.t) =
    (match Tst.Entries.grouping e with
    | T.Expr.By _ | T.Expr.Again _ -> true
    (* Default: a literal not grouped, or grouped already, has nothing to group here. *)
    | T.Expr.Grouped _ | T.Expr.Ungrouped -> false)
    || List.exists (fun (_, entry) -> grouping (literal_of ctx entry)) (Tst.Entries.entries e)
  in
  let groups = function
    | T.Arg.Value a -> grouping (literal_of ctx a)
    (* Default: a block holds no map literal argument. *)
    | T.Arg.Block _ -> false
  in
  let last = List.fold_left (fun (i, found) a -> (i + 1, if groups a then i else found)) (0, -1) args |> snd in
  if last < 0 then ([], args)
  else
    let _, lets, passed =
      List.fold_left
        (fun (i, lets, passed) ((p : T.Parameter.t), a) ->
          let more, a = if i <= last then Lower_calls.held_argument w st ctx span v p.T.Parameter.local a else ([], a) in
          (i + 1, lets @ more, a :: passed))
        (0, [], []) (bound span v args)
    in
    (lets, List.rev passed)

(* concurrency.md §3. A spawned call's arguments run here, as any call's do
   (low-L6), and are stored in a frame in this block's arena. A function of its
   own reads them from there on a thread of the pool, calls the verb, and
   stores how the call ended at the frame's start. The block waits for the
   call before it drains (§4.1), and the result is copied back to a slot
   reserved in the same arena: at a read of the local the call is bound to,
   or at the drain.

   A call that can abort or exit settles on this thread, once, where it is
   first read, or where the block ends when nothing reads it first
   (concurrency.md §3.3). An abort runs the handler written at the spawn,
   or goes where an abort from here goes, and its `resolve` gives the
   result; an exit ends the run of the block the spawn is in. *)
let rec spawn w st ctx span (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Spawn inner -> spawn w st ctx span inner
  | T.Expr.Call { callee = { owner = S.Declared id; instance; _ } as r; args; handler } -> (
      let args = passed r args in
      match verb_of st id instance with
      | None -> no_body span
      | Some v when expands v ->
          let lets, args = grouped_here w st ctx span v args in
          let v, args = specialized st ctx span v args in
          let stats, future = spawn_call w st ctx span v None ~writes:v.signature.S.is_mut args handler in
          (lets @ stats, future)
      | Some v -> (
          match args with
          | T.Arg.Value subject :: rest
            when v.signature.S.is_mut && Lower_calls.subscripted subject ->
              let lets, args = Lower_calls.held_last w st ctx span v subject rest in
              let stats, future = spawn_call w st ctx span v None ~writes:true args handler in
              (lets @ stats, future)
          | args -> spawn_call w st ctx span v None ~writes:v.signature.S.is_mut args handler))
  | T.Expr.Call { callee = { owner = S.Intrinsic _; _ } as callee; args; handler } -> (
      let v, args = wrapped st span callee args e.T.Expr.ty in
      match args with
      | T.Arg.Value subject :: rest when v.signature.S.is_mut && Lower_calls.subscripted subject ->
          let lets, args = Lower_calls.held_last w st ctx span v subject rest in
          let stats, future = spawn_call w st ctx span v None ~writes:true args handler in
          (lets @ stats, future)
      | args -> spawn_call w st ctx span v None ~writes:v.signature.S.is_mut args handler)
  | T.Expr.Call_value { callee; args; handler } -> (
      match Tty.strip_mode callee.T.Expr.ty with
      | Tty.Verb fv -> (
          let v = value_verb "value" fv (value_params span fv) { T.Block.binder = None; stats = []; span } in
          let (fn : Expr.t) = w.value_of st ctx callee in
          match args with
          | T.Arg.Value subject :: rest
            when fv.Tty.is_mut && Option.is_some fv.Tty.this_ && Lower_calls.subscripted subject ->
              let id = fresh st in
              let read = { Expr.node = Expr.Local id; ty = fn.Expr.ty } in
              let lets, args = Lower_calls.held_last w ~direct:false st ctx span v subject rest in
              let stats, future =
                spawn_call w st ctx span v (Some read) ~writes:true args handler
              in
              ((Stat.Let { id; value = fn } :: lets) @ stats, future)
          | _ -> spawn_call w st ctx span v (Some fn) ~writes:fv.Tty.is_mut args handler)
      (* Default: only a verb-typed value can be spawned; any other type is a compiler bug, and
         stops the build. *)
      | _ -> expected span "a function value")
  (* Default: the checker accepts a spawn only of a call, so any other expression is a compiler bug
     and stops the build. *)
  | _ -> Diagnostic.bug ~span "lowering: a spawn of something not a call"
