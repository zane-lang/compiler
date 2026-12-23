(* The locals a call marked `comptime` names (effects.md §5.6,
   docs/design/comptime.md ct-K2): an analysis over the finished TST
   (docs/design/semantics.md sem-D1).

   Every build evaluates a marked call at compile time, so each local the
   call names must be computed at compile time too. An argument may depend on a literal, a
   constant, a capability parameter, the result of another marked call, or a
   computation of those that reads no capability-backed state (§5.3). For
   each marked call, this analysis finds the statements before the call that
   compute the locals it names, transitively. Lowering runs those statements
   again in the function the call is lifted into (Cgt.Lower_comptime), so the
   evaluator computes each local's value itself, and an unoptimized build
   needs no fold to know it.

   The statements come from the path from the body to the call: in each
   block the path enters, the statements before the statement holding the
   call. The analysis walks them backward from the call, holding the locals
   whose values the call still depends on.
   A statement is taken when it writes one of those locals. It is
   taken whole, so every local it names joins them. A declaration and an
   assignment to the whole local (`x = e`) give the local its value whatever
   it held before, so the walk stops depending on the local there, and no
   earlier statement is taken for it. A local is refused when those
   statements do not fix its value at the call:
   - a parameter, or a binder of a `match` arm or a handler around the call,
     whose value the verb's caller or the run decides;
   - a local whose type is not a value type, since other storage can change
     it through a reference;
   - a local whose value comes from before a block around the call that can
     run more than once, and that the block writes, since each run of the
     call could see another value;
   - a local written by the statement that holds the call (or one around it)
     other than in the blocks the path enters, since that write's place
     relative to the call is decided by the callee.
   A statement taken may not read capability-backed state, return from or
   abort the verb, or, outside a block it holds, call an exiting verb or a
   constructor omitting an entry whose default exits. Whether it writes is
   judged with the marked call's own writes, from the lifted function
   (Optimize.Comptime_writes). *)

module T = Nodes
module S = Signature

(* How the path entered a block: the body itself, a block run at most once
   each time its holder runs, or a block that may run more than once. *)
type entry = Body | Once | Often

(* A block on the path to the call: its statements before [holder], the
   statement that holds the call, and how the path entered the block. *)
type level = { before : T.Stat.t list; holder : T.Stat.t; entry : entry }

(* The local a place is reached through. *)
let rec root (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> Some l
  | T.Expr.Field { target; _ } | T.Expr.Case_read { target; _ } | T.Expr.Subscript { target; _ } ->
      root target
  (* Default: only a local or a projection of one has a root local; any other node, a new one
     included, has none, so it names no local to compute. *)
  | _ -> None

(* The subject a call writes: a `!` call's, or a call's through a `mut`
   function value. *)
let subject env (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee = { T.Verb_ref.signature = sg; _ }; args = T.Arg.Value s :: _; _ }
    when sg.S.is_mut && S.is_method sg ->
      Some s
  | T.Expr.Call_value
      {
        callee = { T.Expr.ty = Ty.Verb { Ty.this_ = Some _; is_mut = true; _ }; _ };
        args = T.Arg.Value s :: _;
        _;
      } ->
      Some s
  (* Default: only a `!` call has a subject it writes; any other node, a new one included, writes
     none here. *)
  | _ -> None

(* Each local the statements [stats] and expressions [exprs] name and do not
   bind, with the span it is first named at, in written order. A lambda
   names no local of the code around it (functions.md §7), so its body is
   skipped. A marked call inside is skipped too: it computes the locals it
   names in its own lifted function, and gives only its value. *)
let free stats exprs =
  let bound = Hashtbl.create 8 and named = ref [] in
  let bind (l : T.Local.t) = Hashtbl.replace bound l.T.Local.id () in
  let rec stat (s : T.Stat.t) =
    (match s.T.Stat.node with
    | T.Stat.Let { local; _ } -> bind local
    | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Assign _ | T.Stat.Abort _ | T.Stat.Return _ | T.Stat.Resolve _ -> ());
    List.iter expr (Traverse.stat_exprs s)
  and expr (e : T.Expr.t) =
    (match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) -> named := (l, e.T.Expr.span) :: !named
    (* Default: any other node, a new one included, binds the locals [Bindings.bound_by] gives it.
       *)
    | _ -> List.iter bind (Bindings.bound_by e));
    List.iter
      (function
        | Traverse.Same x -> expr x
        | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> List.iter stat b.T.Block.stats
        | Traverse.Lambda _ -> ())
      (* Default: only a nested comptime expression is left to its own check; every other node, a
         new one included, is searched through its parts. *)
      (match e.T.Expr.node with T.Expr.Comptime _ -> [] | _ -> Traverse.parts e)
  in
  List.iter stat stats;
  List.iter expr exprs;
  let seen = Hashtbl.create 8 in
  List.filter
    (fun ((l : T.Local.t), _) ->
      let fresh = (not (Hashtbl.mem bound l.T.Local.id)) && not (Hashtbl.mem seen l.T.Local.id) in
      Hashtbl.replace seen l.T.Local.id ();
      fresh)
    (List.rev !named)

(* The ids of the locals [s] writes, at any depth but a lambda's body: a
   local it declares, a place it assigns, a subject it writes. [skip_block]
   and [skip_expr] leave out the parts the caller walks itself. With
   [spare], the write [s] itself makes once its value is computed is left
   out: the target of an assignment, or the subject of the call it is. *)
let writes env ?(skip_block = fun _ -> false) ?(skip_expr = fun _ -> false) ?(spare = false)
    (s : T.Stat.t) =
  let found = ref [] in
  let note e = Option.iter (fun (l : T.Local.t) -> found := l.T.Local.id :: !found) (root e) in
  let rec stat ~top (s : T.Stat.t) =
    (match s.T.Stat.node with
    | T.Stat.Let { local; _ } -> found := local.T.Local.id :: !found
    | T.Stat.Assign { target; _ } -> if not top then note target
    | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Abort _ | T.Stat.Return _ | T.Stat.Resolve _ -> ());
    List.iter (expr ~top) (Traverse.stat_exprs s)
  and expr ~top (e : T.Expr.t) =
    if not (skip_expr e) then begin
      if not top then Option.iter note (subject env e);
      List.iter
        (function
          | Traverse.Same x -> expr ~top:false x
          | Traverse.Arm b | Traverse.Handler b | Traverse.Block b ->
              if not (skip_block b) then List.iter (stat ~top:false) b.T.Block.stats
          | Traverse.Lambda _ -> ())
        (Traverse.parts e)
    end
  in
  stat ~top:spare s;
  !found

(* Whether [b], a block argument of [e], may run more than once each time
   [e] runs (Repeats). *)
let often multi (e : T.Expr.t) (b : T.Block.t) =
  match Repeats.call_parts e with
  | Some (callee, passed) -> (
      match List.find_opt (fun (p : Call.pass) -> match p.Call.arg with T.Arg.Block x -> x == b | T.Arg.Value _ -> false) passed with
      | Some p -> Repeats.runs_often multi callee p.Call.index
      | None -> true)
  | None -> true

(* The blocks from [body] to the marked expression [m], outermost first, and
   the locals the expressions around [m] bind. A lambda's body is a body of
   its own, so the path does not enter one. *)
let path env multi (body : T.Block.t) (m : T.Expr.t) =
  let around = ref [] in
  let rec block entry (b : T.Block.t) =
    let rec go before = function
      | [] -> None
      | s :: rest -> (
          match List.find_map expr (Traverse.stat_exprs s) with
          | Some inner -> Some ({ before = List.rev before; holder = s; entry } :: inner)
          | None -> go (s :: before) rest)
    in
    go [] b.T.Block.stats
  and expr (e : T.Expr.t) =
    if e == m then Some []
    else
      let found =
        List.find_map
          (function
            | Traverse.Same x -> expr x
            | Traverse.Arm b | Traverse.Handler b -> block Once b
            | Traverse.Block b -> block (if often multi e b then Often else Once) b
            | Traverse.Lambda _ -> None)
          (Traverse.parts e)
      in
      if Option.is_some found then around := Bindings.bound_by e @ !around;
      found
  in
  Option.map (fun levels -> (levels, !around)) (block Body body)

(* Whether [s], run in the lifted function, could leave it: a `return` that
   is not a `match` arm's, an `abort`, or a `resolve` outside a handler of
   [s]. *)
let leaves (s : T.Stat.t) =
  let rec stat ~arm ~handler (s : T.Stat.t) =
    (match s.T.Stat.node with
      | T.Stat.Abort _ -> true
      | T.Stat.Return _ -> not arm
      | T.Stat.Resolve _ -> not handler
      | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Let _ | T.Stat.Assign _ -> false)
    || List.exists (expr ~arm ~handler) (Traverse.stat_exprs s)
  and expr ~arm ~handler (e : T.Expr.t) =
    List.exists
      (function
        | Traverse.Same x -> expr ~arm ~handler x
        | Traverse.Arm b -> List.exists (stat ~arm:true ~handler) b.T.Block.stats
        | Traverse.Handler b -> List.exists (stat ~arm ~handler:true) b.T.Block.stats
        | Traverse.Block b -> List.exists (stat ~arm ~handler) b.T.Block.stats
        | Traverse.Lambda _ -> false)
      (Traverse.parts e)
  in
  stat ~arm:false ~handler:false s

(* The verb that [s] calls in its own frame, outside any block it holds, and
   that can exit, or the constructor it calls there omitting an entry whose
   default exits (Exits): its exit would end no block in the lifted
   function. *)
let exiting_call exiting (s : T.Stat.t) =
  let rec expr (e : T.Expr.t) =
    match (e.T.Expr.node, Exits.callee e) with
    | T.Expr.Call { callee = { owner = S.Intrinsic ({ Intrinsic.exits = true; _ } as r); _ }; _ }, _ ->
        Some r.Intrinsic.spelling
    | _, Some (_, name) when Exits.call_exits exiting e -> Some name
    (* Default: any other node, a new one included, exits only through a part that does, which the
       search below finds. *)
    | _ ->
        List.find_map
          (function
            | Traverse.Same x -> expr x
            | Traverse.Arm b | Traverse.Handler b -> List.find_map stat b.T.Block.stats
            | Traverse.Block _ | Traverse.Lambda _ -> None)
          (Traverse.parts e)
  and stat s = List.find_map expr (Traverse.stat_exprs s) in
  stat s

(* Whether a statement of one of the blocks on the path, before the call,
   declares the local [id]. *)
let declared levels id =
  let declares (s : T.Stat.t) =
    match s.T.Stat.node with
    | T.Stat.Let { local; _ } -> local.T.Local.id = id
    | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Assign _ | T.Stat.Abort _ | T.Stat.Return _ | T.Stat.Resolve _ -> false
  in
  Array.exists (fun lv -> List.exists declares lv.before) levels

(* The locals the holder at index [k] writes outside the path: the block of
   the next index walks its own statements, and the holder of the call
   itself spares the write it makes once its value is computed. *)
let written_around env levels (m : T.Expr.t) k =
  let n = Array.length levels - 1 in
  if k = n then writes env ~spare:true ~skip_expr:(fun e -> e == m) levels.(k).holder
  else
    let inside (b : T.Block.t) = List.memq levels.(k + 1).holder b.T.Block.stats in
    writes env ~skip_block:inside levels.(k).holder

(* A local the call depends on, and the local of the call through which it
   does. *)
type dependence = { local : T.Local.t; via : T.Local.t }

(* The backward walk from a call: [live], by id, the locals whose values at
   the walk's place the call depends on; [taken], the statements taken, in
   written order, each with the dependence that took it; and [refused], by
   id, the locals with no value fixed at the call, with the reason. *)
type 'caps walk = {
  env : 'caps Env.t;
  levels : level array;
  live : (int, dependence) Hashtbl.t;
  mutable taken : (T.Stat.t * dependence) list;
  refused : (int, dependence * string) Hashtbl.t;
}

(* Refuses the local of [d] because it [what], unless it is refused already. *)
let refuse w d what =
  let id = d.local.T.Local.id in
  if not (Hashtbl.mem w.refused id) then Hashtbl.replace w.refused id (d, what)

(* Refuses each live local among [ids] that the path declares. A live local
   it does not declare is refused where the walk ends ([refuse_undeclared]). *)
let refuse_written w ids what =
  Hashtbl.iter (fun id d -> if List.mem id ids && declared w.levels id then refuse w d what) w.live

(* Makes the call depend on [local], through [via], at the walk's place. *)
let depend w via (local : T.Local.t) =
  let id = local.T.Local.id in
  if not (Hashtbl.mem w.live id) then begin
    let d = { local; via } in
    Hashtbl.replace w.live id d;
    if declared w.levels id && not (Type_decls.is_value w.env local.T.Local.ty) then
      refuse w d
        (Printf.sprintf
           "is a local of type %s, which is not a value type, so other storage can change it through \
            a reference"
           (Env.quote (Ty.to_string local.T.Local.ty)))
  end

(* The local [s] gives a value whatever it held before, and the expressions
   [s] runs to do so: a local it declares, or one it assigns whole. *)
let sets (s : T.Stat.t) =
  match s.T.Stat.node with
  | T.Stat.Let { local; value }
  | T.Stat.Assign { target = { T.Expr.node = T.Expr.Var (T.Name_ref.Local local); _ }; value } ->
      Some (local, value)
  (* Default: an assignment to any other target, a new node included, writes part of a local or a
     place that is none, so it sets no local whole. *)
  | T.Stat.Assign _ | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Abort _ | T.Stat.Return _ | T.Stat.Resolve _ -> None

(* Walks back over [s]: takes it when it writes a live local. The local it
   sets, if any, is live before it only when its own value names the local.
   A local whose type is not a value type stays live, since other storage can
   change it after [s], so it is refused wherever it is declared. *)
let step w (s : T.Stat.t) =
  match List.find_map (Hashtbl.find_opt w.live) (writes w.env s) with
  | None -> ()
  | Some d ->
      w.taken <- (s, d) :: w.taken;
      let named =
        match sets s with
        | Some (local, value) when Type_decls.is_value w.env local.T.Local.ty ->
            Hashtbl.remove w.live local.T.Local.id;
            free [] [ value ]
        | Some _ | None -> free [ s ] []
      in
      List.iter (fun (l, _) -> depend w d.via l) named

(* Walks back from the call [m] through the block at index [k] and the
   blocks around it. *)
let rec climb w (m : T.Expr.t) k =
  let lv = w.levels.(k) in
  refuse_written w
    (written_around w.env w.levels m k)
    "is written by the statement that holds the call, outside the blocks the call is in, so its \
     value at the call is known only when the verb runs";
  List.iter (step w) (List.rev lv.before);
  if k > 0 then begin
    if lv.entry = Often then
      refuse_written w
        (writes w.env w.levels.(k - 1).holder)
        "is written again inside a block around the call that can run more than once, so each run \
         of the call could see another value";
    climb w m (k - 1)
  end

(* Refuses each local still live where the walk ends, which no statement on
   the path gives its value. *)
let refuse_undeclared w ~params ~around =
  let why id =
    let mem = List.exists (fun (l : T.Local.t) -> l.T.Local.id = id) in
    if mem params then "is a parameter of the verb it is in, whose value is known only when the verb runs"
    else if mem around then
      "is bound by a `match` arm, a handler or a block's binder around the call, whose value is \
       known only when the verb runs"
    (* A local the call can name is declared on the path or around the
       call, so this is a guard rather than a rule. *)
    else "is declared where no statement before the call declares it"
  in
  Hashtbl.iter (fun id d -> refuse w d (why id)) w.live

(* The statements [stats], which the walk took, as the lifted function runs
   them. When no statement before an assignment to a whole local was taken
   for the local, its declaration is not among them, so the assignment
   declares the local instead. *)
let declaring stats =
  let known = Hashtbl.create 8 in
  List.map
    (fun (s : T.Stat.t) ->
      match sets s with
      | Some (local, value) when not (Hashtbl.mem known local.T.Local.id) ->
          Hashtbl.replace known local.T.Local.id ();
          { s with T.Stat.node = T.Stat.Let { local; value } }
      | Some _ | None -> s)
    stats

(* Why the statement [s], taken for a call, cannot run in the function the
   call is lifted into. *)
let statement_problems env exiting (s : T.Stat.t) =
  let reads =
    match List.concat_map (Comptime_check.reading env) (Traverse.stat_exprs s) with
    | v :: _ ->
        [
          Printf.sprintf
            "is computed by a call that is given %s, which reaches a capability; capability-backed \
             state is read only inside a marked call, so mark that call `comptime` too"
            (Env.quote (Ty.to_string v.T.Expr.ty));
        ]
    | [] -> []
  in
  let leaving =
    if leaves s then
      [
        "is computed by a statement that can return from or abort the verb, which a `comptime` \
         call cannot do";
      ]
    else []
  in
  let exits =
    match exiting_call exiting s with
    | Some name ->
        [
          Printf.sprintf
            "is computed by a call to %s, which can exit and end a block the `comptime` call is \
             not in"
            (Env.quote name);
        ]
    | None -> []
  in
  reads @ leaving @ exits

(* Reports that [x], which the call [inner] depends on through its own local
   [via], [what], at the place [inner] names [via]. *)
let report env seeds (inner : T.Expr.t) ({ local = x; via }, what) =
  let at =
    match List.find_opt (fun ((l : T.Local.t), _) -> l.T.Local.id = via.T.Local.id) seeds with
    | Some (_, span) -> span
    | None -> inner.T.Expr.span
  in
  let who =
    if x.T.Local.id = via.T.Local.id then Printf.sprintf "%s %s" (Env.quote x.T.Local.name) what
    else
      Printf.sprintf "%s depends on %s, which %s" (Env.quote via.T.Local.name)
        (Env.quote x.T.Local.name) what
  in
  Env.error env at ("a `comptime` call is evaluated at compile time, and " ^ who)

(* The statements that compute the locals the marked call [m], whose call is
   [inner], depends on, in the body [body] with parameters [params]; each
   local that cannot be had at compile time is reported. *)
let analyse env multi exiting ~params (body : T.Block.t) (m : T.Expr.t) (inner : T.Expr.t) =
  let seeds = free [] [ inner ] in
  match (seeds, path env multi body m) with
  | [], _ | _, None -> []
  | _, Some (levels, around) ->
      let levels = Array.of_list levels in
      let w =
        { env; levels; live = Hashtbl.create 8; taken = []; refused = Hashtbl.create 8 }
      in
      List.iter (fun (l, _) -> depend w l l) seeds;
      climb w m (Array.length levels - 1);
      refuse_undeclared w ~params ~around;
      let locals = Hashtbl.fold (fun _ problem found -> problem :: found) w.refused [] in
      let statement (s, d) = List.map (fun what -> (d, what)) (statement_problems env exiting s) in
      let problems = locals @ List.concat_map statement w.taken in
      List.iter (report env seeds inner) problems;
      if problems <> [] then [] else declaring (List.map fst w.taken)

(* Each marked call in [body], a body with parameters [params], and in the
   lambdas it holds, with the statements that compute the locals it names,
   when it names any. *)
let rec body env multi exiting ~params (root : T.Block.t) =
  let found = ref [] in
  (* A lambda's body is a body of its own, with its own parameters. *)
  Traverse.iter ~lambdas:false
    ~expr:(fun (e : T.Expr.t) ->
      match e.T.Expr.node with
      | T.Expr.Comptime inner -> (
          match analyse env multi exiting ~params root e inner with
          | [] -> ()
          | computes -> found := (inner, computes) :: !found)
      | T.Expr.Lambda { params; body = lb } -> found := body env multi exiting ~params lb @ !found
      (* Default: only a comptime expression and a lambda hold marked calls of their own; every
         other node, a new one included, is searched by the walk around it. *)
      | _ -> ())
    (`Block root);
  List.rev !found

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Types ]

(* Every body of the program, defaults included. A value has no parameters.
   The search for a marked call's path reads a body as levels of
   statements, each with the statement that holds the next level (path), so
   a value is read as a body whose one statement is the value. *)
let run (env : reads Env.t) ~multi ~exiting (p : T.Program.t) =
  let one ~params b = body env multi exiting ~params b in
  let as_body (e : T.Expr.t) =
    let span = e.T.Expr.span in
    { T.Block.binder = None; stats = [ { T.Stat.node = T.Stat.Expr e; span } ]; span }
  in
  List.concat_map
    (fun (b : Bodies.t) ->
      let params = List.map (fun (p : T.Parameter.t) -> p.T.Parameter.local) (Bodies.params b) in
      match Bodies.code b with
      | Bodies.Block body -> one ~params body
      | Bodies.Value _ | Bodies.Entries _ -> List.concat_map (fun v -> one ~params (as_body v)) (Bodies.values b))
    (Bodies.all p)
