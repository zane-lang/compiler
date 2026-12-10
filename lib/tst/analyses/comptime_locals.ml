(* The locals a call marked `comptime` names (effects.md §5.6,
   docs/design/comptime.md K2): an analysis over the finished TST
   (docs/design/semantics.md D1).

   Every build evaluates a marked call at compile time, so each local the
   call names must be computed at compile time too. An argument may depend on a literal, a
   constant, a foreign variable, the result of another marked call, or a
   computation of those that reads no capability-backed state (§5.3). For
   each marked call, this analysis finds the statements before the call that
   compute the locals it names, transitively. Lowering runs those statements
   again in the function the call is lifted into (Cgt.Lower_comptime), so the
   evaluator computes each local's value itself, and an unoptimized build
   needs no fold to know it.

   The statements come from the path from the body to the call: in each
   block the path enters, the statements before the statement holding the
   call.
   A statement is taken when it writes a local the call depends on. It is
   taken whole, so every local it names joins the locals the call depends
   on. A local is refused when those statements do not fix its value at the
   call:
   - a parameter, or a binder of a `match` arm or a handler around the call,
     whose value the verb's caller or the run decides;
   - a local whose type is not a value type, since other storage can change
     it through a reference;
   - a local written again inside a block around the call that can run more
     than once, since each run of the call could see another value;
   - a local written by the statement that holds the call (or one around it)
     other than in the blocks the path enters, since that write's place
     relative to the call is decided by the callee.
   A statement taken may not read capability-backed state, return from or
   abort the verb, or call an exiting verb outside a block it holds. Whether
   it writes is judged with the marked call's own writes, from the lifted
   function (Optimize.Comptime_writes). *)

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
  | _ -> None

(* The locals an expression's own node binds: a lambda's parameters, a
   handler's binder, a block argument's binder, and a `match` arm's
   binders. *)
let binders (e : T.Expr.t) =
  let handler = function
    | Some (h : T.Handler.t) -> Option.to_list h.T.Handler.binder
    | None -> []
  in
  let blocks =
    List.filter_map (function T.Arg.Block b -> b.T.Block.binder | T.Arg.Value _ -> None)
  in
  match e.T.Expr.node with
  | T.Expr.Lambda { params; _ } -> params
  | T.Expr.Call { handler = h; args; _ }
  | T.Expr.Call_value { handler = h; args; _ }
  | T.Expr.Construct { handler = h; args; _ } ->
      handler h @ blocks args
  | T.Expr.Construct_fields { handler = h; _ }
  | T.Expr.Op { handler = h; _ }
  | T.Expr.Flip { handler = h; _ } ->
      handler h
  | T.Expr.Case_read { handler = h; _ } -> handler (Some h)
  | T.Expr.Match { arms; handler = h; _ } ->
      handler h
      @ List.concat_map
          (fun (a : T.Arm.t) ->
            List.filter_map (fun (p : T.Pattern.t) -> p.T.Pattern.binder) a.T.Arm.patterns)
          arms
  | _ -> []

(* Each local the statements [stats] and expressions [exprs] name and do not
   bind, with the span it is first named at, in written order. A lambda
   names no local of the code around it (functions.md §7), so its body is
   skipped. A marked call inside is skipped too: it computes the locals it
   names in its own lifted function, and gives only its value. *)
let free stats exprs =
  let bound = Hashtbl.create 8 and named = ref [] in
  let bind (l : T.Local.t) = Hashtbl.replace bound l.T.Local.id () in
  let rec stat (s : T.Stat.t) =
    (match s.T.Stat.node with T.Stat.Let { local; _ } -> bind local | _ -> ());
    List.iter expr (Traverse.stat_exprs s)
  and expr (e : T.Expr.t) =
    (match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) -> named := (l, e.T.Expr.span) :: !named
    | _ -> List.iter bind (binders e));
    List.iter
      (function
        | Traverse.Same x -> expr x
        | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> List.iter stat b.T.Block.stats
        | Traverse.Lambda _ -> ())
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
    | _ -> ());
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
      if Option.is_some found then around := binders e @ !around;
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
      | _ -> false)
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
   that can exit (Exits): its exit would end no block in the lifted
   function. *)
let exiting_call exiting (s : T.Stat.t) =
  let rec expr (e : T.Expr.t) =
    match (e.T.Expr.node, Exits.callee e) with
    | T.Expr.Call { callee = { owner = S.Intrinsic "@controlflow$exitFromCall"; _ }; _ }, _ ->
        Some "@controlflow$exitFromCall"
    | _, Some (id, name) when Hashtbl.mem exiting id -> Some name
    | _ ->
        List.find_map
          (function
            | Traverse.Same x -> expr x
            | Traverse.Arm b | Traverse.Handler b -> List.find_map stat b.T.Block.stats
            | Traverse.Block _ | Traverse.Lambda _ -> None)
          (Traverse.parts e)
  and stat s = List.find_map expr (Traverse.stat_exprs s) in
  stat s

(* The id of a local the call depends on that [s] writes, when [s] is to be
   taken. A foreign variable is fixed where it is declared: a `!` call on it
   writes state outside the program, which a marked call reads as the build
   machine's, so only its declaration is taken. *)
let taken_for env depends (s : T.Stat.t) =
  let declares id =
    match s.T.Stat.node with T.Stat.Let { local; _ } -> local.T.Local.id = id | _ -> false
  in
  let takes id =
    Hashtbl.mem depends id && ((not (Hashtbl.mem env.Env.foreign_locals id)) || declares id)
  in
  List.find_opt takes (writes env s)

(* Takes [s] when it writes a local the call depends on, and adds each local
   it names to [depends], through the same local of the call; whether [s]
   was taken now. *)
let take env depends taken (s : T.Stat.t) =
  if List.mem_assq s !taken then false
  else
    match taken_for env depends s with
    | None -> false
    | Some id ->
        let x, via = Hashtbl.find depends id in
        taken := (s, (x, via)) :: !taken;
        let add ((l : T.Local.t), _) =
          if not (Hashtbl.mem depends l.T.Local.id) then
            Hashtbl.replace depends l.T.Local.id (l, via)
        in
        List.iter add (free [ s ] []);
        true

(* Takes statements from the blocks on the path until no more are taken. *)
let rec grow env depends taken levels =
  let level changed lv =
    List.fold_left (fun c s -> take env depends taken s || c) changed lv.before
  in
  if List.fold_left level false levels then grow env depends taken levels

(* The index of the block on the path whose statements before the call
   declare the local [id]. *)
let declared_at levels id =
  let declares (s : T.Stat.t) =
    match s.T.Stat.node with T.Stat.Let { local; _ } -> local.T.Local.id = id | _ -> false
  in
  let rec find j =
    if j >= Array.length levels then None
    else if List.exists declares levels.(j).before then Some j
    else find (j + 1)
  in
  find 0

(* The first block on the path, from index [k] in, that may run more than
   once. *)
let rec first_often levels k =
  if k >= Array.length levels then None
  else if levels.(k).entry = Often then Some k
  else first_often levels (k + 1)

(* The locals the holder at index [k] writes outside the path: the block of
   the next index walks its own statements, and the holder of the call
   itself spares the write it makes once its value is computed. *)
let written_around env levels (m : T.Expr.t) k =
  let n = Array.length levels - 1 in
  if k = n then writes env ~spare:true ~skip_expr:(fun e -> e == m) levels.(k).holder
  else
    let inside (b : T.Block.t) = List.memq levels.(k + 1).holder b.T.Block.stats in
    writes env ~skip_block:inside levels.(k).holder

(* Why the local [x], declared in the block at index [j], has no value
   fixed at the call [m], if it has none. *)
let declared_problem env levels m id (x : T.Local.t) j =
  let n = Array.length levels - 1 in
  let last = match first_often levels (j + 1) with Some k -> k - 1 | None -> n in
  if not (Type_decls.is_value env x.T.Local.ty) then
    Some
      (Printf.sprintf
         "is a local of type %s, which is not a value type, so other storage can change it through \
          a reference"
         (Env.quote (Ty.to_string x.T.Local.ty)))
  else if last < n && List.mem id (writes env levels.(last).holder) then
    Some
      "is written again inside a block around the call that can run more than once, so each run of \
       the call could see another value"
  else if
    List.exists
      (fun k -> List.mem id (written_around env levels m k))
      (List.init (n - j + 1) (fun i -> j + i))
  then
    Some
      "is written by the statement that holds the call, outside the blocks the call is in, so its \
       value at the call is known only when the verb runs"
  else None

(* Why the local [x] that the call [m] depends on has no value fixed at the
   call, if it has none. *)
let local_problem env ~params ~around levels m id (x : T.Local.t) =
  let mem = List.exists (fun (l : T.Local.t) -> l.T.Local.id = id) in
  if Hashtbl.mem env.Env.foreign_locals id then None
  else
    match declared_at levels id with
    | Some j -> declared_problem env levels m id x j
    | None when mem params ->
        Some "is a parameter of the verb it is in, whose value is known only when the verb runs"
    | None when mem around ->
        Some
          "is bound by a `match` arm, a handler or a block's binder around the call, whose value \
           is known only when the verb runs"
    (* A local the call can name is declared on the path or around the
       call, so this is a guard rather than a rule. *)
    | None -> Some "is declared where no statement before the call declares it"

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
let report env seeds (inner : T.Expr.t) ((x : T.Local.t), (via : T.Local.t), what) =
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
      (* Each local the call depends on, by id: the local, and the local of
         the call through which it depends on it. *)
      let depends = Hashtbl.create 8 in
      List.iter (fun ((l : T.Local.t), _) -> Hashtbl.replace depends l.T.Local.id (l, l)) seeds;
      (* Each statement taken, with the local it writes that took it. *)
      let taken = ref [] in
      grow env depends taken levels;
      let taken = List.rev !taken in
      let path = Array.of_list levels in
      let local id (x, via) found =
        match local_problem env ~params ~around path m id x with
        | Some what -> (x, via, what) :: found
        | None -> found
      in
      let statement (s, (x, via)) =
        List.map (fun what -> (x, via, what)) (statement_problems env exiting s)
      in
      let problems = Hashtbl.fold local depends [] @ List.concat_map statement taken in
      List.iter (report env seeds inner) problems;
      if problems <> [] then []
      else List.concat_map (fun lv -> List.filter (fun s -> List.mem_assq s taken) lv.before) levels

(* Each marked call in [body], a body with parameters [params], and in the
   lambdas it holds, with the statements that compute the locals it names,
   when it names any. *)
let rec body env multi exiting ~params (root : T.Block.t) =
  let found = ref [] in
  let rec stats (b : T.Block.t) =
    List.iter (fun s -> List.iter expr (Traverse.stat_exprs s)) b.T.Block.stats
  and expr (e : T.Expr.t) =
    (match e.T.Expr.node with
    | T.Expr.Comptime inner -> (
        match analyse env multi exiting ~params root e inner with
        | [] -> ()
        | computes -> found := (inner, computes) :: !found)
    | T.Expr.Lambda { params; body = lb } -> found := body env multi exiting ~params lb @ !found
    | _ -> ());
    List.iter
      (function
        | Traverse.Same x -> expr x
        | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> stats b
        | Traverse.Lambda _ -> ())
      (Traverse.parts e)
  in
  stats root;
  List.rev !found

(* Every body of the program: a verb's, an instance's, a subscript's, and the
   values of constants, enum maps and defaults, which have no parameters. *)
let run env ~multi ~exiting (p : T.Program.t) =
  let one ~params b = body env multi exiting ~params b in
  let locals = List.map (fun (p : T.Parameter.t) -> p.T.Parameter.local) in
  let value (e : T.Expr.t) =
    let span = e.T.Expr.span in
    { T.Block.binder = None; stats = [ { T.Stat.node = T.Stat.Expr e; span } ]; span }
  in
  List.concat_map
    (fun (pkg : T.Package.t) ->
      List.concat_map
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Verb { body = T.Decl.Checked { params; body }; _ } -> one ~params:(locals params) body
          | T.Decl.Subscript { params; value = Some e; _ } -> one ~params:(locals params) (value e)
          | T.Decl.Constant { value = e; _ } -> one ~params:[] (value e)
          | T.Decl.Enum_map { entries; _ } ->
              List.concat_map (fun (_, e) -> one ~params:[] (value e)) entries
          | _ -> [])
        pkg.T.Package.decls)
    p.T.Program.packages
  @ List.concat_map
      (fun (i : T.Instance.t) -> one ~params:(locals i.T.Instance.params) i.T.Instance.body)
      p.T.Program.instances
  @ List.concat_map
      (fun (d : T.Defaults.t) ->
        List.concat_map (fun (_, e) -> one ~params:[] (value e)) d.T.Defaults.values)
      p.T.Program.defaults
