(* The shared walk of the flow analyses (docs/design/semantics.md §9): one
   walk over a body that fixes, for every analysis that runs on it,

   - the order a construct's parts run in: an expression's parts in written
     order, a call's callee before its arguments and its arguments before
     its handler, a match's scrutinees before its arms, and a subscripted
     assignment target's indices before the value and the rest of the
     target after it, as lowering runs them (memory.md §2.12);
   - which locals each construct binds, read from [Bindings];
   - which parameter each argument fills, read from [Call];
   - where each value goes ([dest]) and where a `return`, an `abort` and a
     `resolve` send their value ([frame]).

   An analysis supplies [hooks], which the walk calls at each event, and a
   value type ['v], which the walk computes for every expression from the
   values of its parts ([hooks.value]). A summary's fixed point stays
   outside the walk: an analysis walks a body as many times as it needs.

   An expression that reads a local is a read: a local, or a field path
   from one ([States.field_path]). The walk reports the whole path once, as
   [hooks.read], and walks the path's steps without reporting their own
   locals. An assignment's target that is a field path is no read: the
   assignment writes it. Any other target is walked as an expression after
   the value is stored, except the indices of its subscripts: lowering runs
   those before the value and locates the destination after it
   (Lower_calls.pinned), so the walk runs them first, in written order, and
   reuses their values when it walks the rest of the target. *)

module T = Nodes

(* Where a `return` sends its value: the result of the body or lambda, of
   the result type, or the value of the match whose arm holds it
   (docs/design/semantics.md §9), which goes to that match's [dest]. *)
type ret = Result of Ty.t | Arm of { match_ : T.Expr.t; dest : dest }

(* Where a `resolve` sends its value: the value of the expression whose
   handler holds it, which goes to that expression's [dest], or none
   outside a handler. A block argument passes its `resolve` on to [outer],
   the target around the call. *)
and resolve = No_handler | Handler of { expr : T.Expr.t; dest : dest } | Block_arg of { call : T.Expr.t; outer : resolve }

(* Where a value goes once the walk has computed it. *)
and dest =
  (* The value is read and dropped: a statement's expression, a scrutinee,
     a callee, a target. *)
  | Nowhere
  (* A `let`'s local. *)
  | Local of T.Local.t
  (* An assignment's target. *)
  | Place of T.Expr.t
  (* The parameter [pass] of the call [call] (Call.of_expr). *)
  | Pass of { call : T.Expr.t; pass : Call.pass }
  (* An entry of an array or map literal, of the literal's entry type. *)
  | Entry of Ty.t
  (* A value interpolated into a string literal, which the literal copies. *)
  | Interpolation
  (* The payload of the case form [variant] for case [case]. *)
  | Payload of { variant : T.Expr.t; case : string }
  (* The field [name] of the object `init{ }` [init] fills. *)
  | Field of { init : T.Expr.t; name : string }
  | Return of ret
  (* An `abort`'s value, at the enclosing verb's or lambda's abort type. *)
  | Abort of Ty.t
  | Resolve of resolve
  (* A subscript's place, which the subscript hands back in place
     (functions.md §2.9). *)
  | Projected
  (* A constant's value or an enum map's entry, of the declared type. *)
  | Declared of Ty.t
  (* A field constructor's default, of its slot's type (types.md §3.3). *)
  | Default of Ty.t

type frame = {
  ret : ret;
  abort : Ty.t;
  resolve : resolve;
  (* The innermost match with a handler around the arm being walked: a call
     in the arm with no handler of its own hands its abort to that match's
     handler (adt.md §5.4). None outside an arm, and inside a lambda. *)
  unhandled : T.Expr.t option;
}

(* The frame of a verb's or a lambda's body. *)
let body ~ret ~abort = { ret = Result ret; abort; resolve = No_handler; unhandled = None }

(* A lambda's frame: its result and abort types. *)
let lambda_frame (e : T.Expr.t) =
  match e.T.Expr.ty with
  | Ty.Verb v -> body ~ret:v.Ty.ret ~abort:(Option.value ~default:Ty.Error v.Ty.abort)
  (* Default: a lambda whose type is not a verb failed to check; its body returns and aborts into
     error frames, which accept anything. *)
  | _ -> body ~ret:Ty.Error ~abort:Ty.Error

type 'v hooks = {
  (* A local, or a field path from one, read as a value. *)
  read : frame -> T.Expr.t -> unit;
  (* The value [e], whose value is [v], goes to [dest]: right after [e] is
     walked. *)
  store : frame -> dest -> T.Expr.t -> 'v -> unit;
  (* After a call's callee and arguments were walked and stored, before its
     handler. The function gives the value of each part walked. *)
  call : frame -> T.Expr.t -> (T.Expr.t -> 'v) -> unit;
  (* The value of [e], from the values of its parts, once all of [e] was
     walked. *)
  value : frame -> T.Expr.t -> (T.Expr.t -> 'v) -> 'v;
  (* A scope opens: a block, with the locals bound at its top (its binder,
     and the parameters, binders or lambda parameters around it), or a
     subscript's place ([None]), with its parameters. *)
  enter : frame -> T.Block.t option -> T.Local.t list -> unit;
  leave : frame -> unit;
  (* A `let`'s local comes into scope, after its value is stored. *)
  bind : frame -> T.Local.t -> unit;
  (* Before arm [i] of the match [e]; the function gives each scrutinee's
     value. *)
  arm : frame -> T.Expr.t -> int -> T.Arm.t -> (T.Expr.t -> 'v) -> unit;
  (* Before the handler of [e] runs. *)
  handler : frame -> T.Expr.t -> T.Handler.t -> unit;
  (* A block argument at [pass] of the call [e]: [run] walks the block once,
     and the hook calls it as often as the analysis needs. *)
  block_arg : frame -> T.Expr.t -> Call.pass -> (unit -> unit) -> unit;
  (* A lambda [e]: [run] walks its body in the lambda's own frame. *)
  lambda : frame -> T.Expr.t -> (unit -> unit) -> unit;
}

(* How a flow analysis treats the events of one constructor's nodes: its
   hooks act on them, or the events do not concern it, for the reason
   given. Each flow analysis lists, by name, every expression constructor
   whose nodes have parts, [Var], and every statement constructor; the
   coverage test in tests/unit/traversals.ml checks that each list names
   exactly those constructors. A new constructor with parts, or a new
   statement, therefore fails the test until every flow analysis states how
   it treats the constructor's events. The test selects constructors by
   their parts, so a new leaf constructor that produces an event must be
   added to the test's selection by hand, as [Var] is. *)
type concern = Acts | Irrelevant of string

type coverage = { exprs : (string * concern) list; stats : (string * concern) list }

let acts names = List.map (fun n -> (n, Acts)) names
let irrelevant why names = List.map (fun n -> (n, Irrelevant why)) names

(* The reasons more than one analysis gives. *)
let passes_through = "the walk hands the part's value on to no destination, so only the part's own events occur"
let reads_nothing = "the expression's value goes nowhere"
let copies_interpolations = Diagnostic.Cite.spec "types.md" [ "2.8" ] "a string literal copies the values it interpolates"

(* Hooks that do nothing, for an analysis to override. *)
let nothing =
  {
    read = (fun _ _ -> ());
    store = (fun _ _ _ () -> ());
    call = (fun _ _ _ -> ());
    value = (fun _ _ _ -> ());
    enter = (fun _ _ _ -> ());
    leave = (fun _ -> ());
    bind = (fun _ _ -> ());
    arm = (fun _ _ _ _ _ -> ());
    handler = (fun _ _ _ -> ());
    block_arg = (fun _ _ _ run -> run ());
    lambda = (fun _ _ run -> run ());
  }

(* A call's passes in the order the arguments are written: an operator's
   are in parameter order, which a swapped operator reverses (Call.of_expr). *)
let written (e : T.Expr.t) passes =
  (* Default: only a swapped operator writes its passes out of parameter order; any other node, a
     new one included, keeps the order. *)
  match e.T.Expr.node with T.Expr.Op { swapped = true; _ } -> List.rev passes | _ -> passes

(* A table keyed by a node's identity. *)
module By_node = Hashtbl.Make (struct
  type t = T.Expr.t

  let equal = ( == )
  let hash (e : T.Expr.t) = Hashtbl.hash e.T.Expr.span
end)

(* A node with more parts than this looks their values up in a table, so a
   long literal does not search a list once per entry. *)
let few = 16

let rec expr : 'v. 'v hooks -> frame -> ?path:bool -> ?pins:'v By_node.t -> dest -> T.Expr.t -> 'v =
 fun h fr ?(path = false) ?pins dest e ->
  let got = ref [] and count = ref 0 and table = ref None in
  (* A part that [pin] walked already: its value, and no second walk. *)
  let pinned x = match pins with Some t -> By_node.find_opt t x | None -> None in
  let sub ?(path = false) d x =
    let v = match pinned x with Some v -> v | None -> expr h fr ~path ?pins d x in
    got := (x, v) :: !got;
    incr count;
    table := None;
    v
  in
  let stored d x = if Option.is_some (pinned x) then ignore (sub d x) else h.store fr d x (sub d x) in
  let find x =
    if !count <= few then List.assq_opt x !got
    else
      let t =
        match !table with
        | Some t -> t
        | None ->
            let t = By_node.create !count in
            List.iter (fun (k, v) -> if not (By_node.mem t k) then By_node.add t k v) !got;
            table := Some t;
            t
      in
      By_node.find_opt t x
  in
  let get x =
    match find x with
    | Some v -> v
    | None -> Diagnostic.bug ~span:x.T.Expr.span "Flow: the value of a part that was not walked"
  in
  let handler_of_e hd = handle h fr e dest hd in
  (match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local _) -> if not path then h.read fr e
  | T.Expr.Var _ | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Bool_lit _ | T.Expr.Type_arg _
  | T.Expr.Enum_member _ | T.Expr.Foreign_global _ | T.Expr.Invalid ->
      ()
  | T.Expr.Text_lit pieces -> List.iter (stored Interpolation) (Traverse.interpolations pieces)
  | T.Expr.Array_lit _ | T.Expr.Map_lit _ -> List.iter (fun (_, t, entry) -> stored (Entry t) entry) (Entries.typed e)
  | T.Expr.Case { case; payload } -> stored (Payload { variant = e; case }) payload
  | T.Expr.Field { target; _ } ->
      (* The target of a field path is a field path too, so only the
         outermost [Field] of a path builds it. *)
      let is_path = path || Option.is_some (States.field_path e) in
      ignore (sub ~path:is_path Nowhere target);
      if is_path && not path then h.read fr e
  | T.Expr.Map_read { target; _ } | T.Expr.Spawn target | T.Expr.Comptime target -> ignore (sub Nowhere target)
  | T.Expr.Case_read { target; handler; _ } ->
      ignore (sub Nowhere target);
      handler_of_e handler
  | T.Expr.Init fields ->
      List.iter (fun (f : T.Field_value.t) -> stored (Field { init = e; name = f.T.Field_value.name }) f.T.Field_value.value) fields
  | T.Expr.Match m ->
      List.iter (fun s -> ignore (sub Nowhere s)) m.T.Match.scrutinees;
      let inner =
        {
          fr with
          ret = Arm { match_ = e; dest };
          unhandled = (if Option.is_some m.T.Match.handler then Some e else fr.unhandled);
        }
      in
      List.iteri
        (fun i (a : T.Arm.t) ->
          h.arm fr e i a get;
          block h inner ~bound:(Bindings.arm a) a.T.Arm.body)
        m.T.Match.arms;
      Option.iter handler_of_e m.T.Match.handler
  | T.Expr.Lambda l -> h.lambda fr e (fun () -> block h (lambda_frame e) ~bound:l.T.Lambda.params l.T.Lambda.body)
  | T.Expr.Call _ | T.Expr.Construct _ | T.Expr.Call_value _ | T.Expr.Construct_fields _ | T.Expr.Op _
  | T.Expr.Flip _ | T.Expr.Subscript _ | T.Expr.Coerce _ | T.Expr.Coerce_elements _ ->
      (* Default: only a call through a value walks its callee first; any other call shape, a new
         one included, has no callee expression. *)
      (match e.T.Expr.node with T.Expr.Call_value { callee; _ } -> ignore (sub Nowhere callee) | _ -> ());
      (match Call.of_expr e with
      | Some passes ->
          List.iter
            (fun (p : Call.pass) ->
              match p.Call.arg with
              | T.Arg.Value v -> stored (Pass { call = e; pass = p }) v
              | T.Arg.Block b -> block_arg h fr e p b)
            (written e passes)
      | None -> (
          (* A call through a value whose type failed to check: its
             arguments are walked, and go nowhere. *)
          match e.T.Expr.node with
          | T.Expr.Call_value { args; _ } ->
              List.iter
                (function
                  | T.Arg.Value v -> ignore (sub Nowhere v)
                  | T.Arg.Block b -> block h { fr with resolve = Block_arg { call = e; outer = fr.resolve } } b)
                args
          (* Default: only a call through a value has arguments to walk when its type failed; any
             other node, a new one included, has none here. *)
          | _ -> ()));
      h.call fr e get;
      Option.iter handler_of_e (Traverse.handler e));
  h.value fr e get

(* The handler [hd] of [e], whose value goes to [dest]: its binder is bound
   in its body, and a `resolve` in it gives [e]'s value. *)
and handle : 'v. 'v hooks -> frame -> T.Expr.t -> dest -> T.Handler.t -> unit =
 fun h fr e dest hd ->
  h.handler fr e hd;
  block h { fr with resolve = Handler { expr = e; dest } } ~bound:(Bindings.handler hd) hd.T.Handler.body

and block_arg : 'v. 'v hooks -> frame -> T.Expr.t -> Call.pass -> T.Block.t -> unit =
 fun h fr e p b ->
  h.block_arg fr e p (fun () -> block h { fr with resolve = Block_arg { call = e; outer = fr.resolve } } b)

(* A block: its binder and [bound] are bound at its top. *)
and block : 'v. 'v hooks -> frame -> ?bound:T.Local.t list -> T.Block.t -> unit =
 fun h fr ?(bound = []) b ->
  h.enter fr (Some b) (Bindings.block b @ bound);
  List.iter (stat h fr) b.T.Block.stats;
  h.leave fr

and stat : 'v. 'v hooks -> frame -> T.Stat.t -> unit =
 fun h fr s ->
  let stored d e = h.store fr d e (expr h fr d e) in
  match s.T.Stat.node with
  | T.Stat.Expr e | T.Stat.Spawn e -> ignore (expr h fr Nowhere e)
  | T.Stat.Abort e -> stored (Abort fr.abort) e
  | T.Stat.Let { local; value } ->
      stored (Local local) value;
      h.bind fr local
  | T.Stat.Assign { target; value } when Option.is_some (States.field_path target) -> stored (Place target) value
  | T.Stat.Assign { target; value } ->
      let pins = By_node.create 4 in
      pin h fr pins target;
      stored (Place target) value;
      ignore (expr h fr ~pins Nowhere target)
  | T.Stat.Return e -> stored (Return fr.ret) e
  | T.Stat.Resolve e -> stored (Resolve fr.resolve) e

(* The indices of the subscripts in an assignment's target [e], walked in
   written order into [pins], through the fields and subscripts the target
   is reached by, as lowering runs them before the value
   (Lower_calls.pinned). *)
and pin : 'v. 'v hooks -> frame -> 'v By_node.t -> T.Expr.t -> unit =
 fun h fr pins e ->
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } -> pin h fr pins target
  | T.Expr.Subscript { target; _ } ->
      pin h fr pins target;
      List.iter
        (fun (p : Call.pass) ->
          match p.Call.arg with
          | T.Arg.Value v when v != target ->
              let d = Pass { call = e; pass = p } in
              let x = expr h fr d v in
              h.store fr d v x;
              By_node.replace pins v x
          | _ -> ())
        (Option.value ~default:[] (Call.of_expr e))
  (* Default: only fields and subscripts are steps an assignment target pins through; any other
     node, a new one included, pins nothing. *)
  | _ -> ()

(* A value that goes to [dest], walked in [fr]. *)
let value h fr dest e = h.store fr dest e (expr h fr dest e)

(* A verb's body: its parameters are bound at its top. *)
let verb h fr (params : T.Parameter.t list) (body : T.Block.t) =
  block h fr ~bound:(List.map (fun (p : T.Parameter.t) -> p.T.Parameter.local) params) body

(* A subscript's place, in a scope that binds the subscript's parameters. *)
let place h fr (params : T.Parameter.t list) (place : T.Expr.t) =
  h.enter fr None (List.map (fun (p : T.Parameter.t) -> p.T.Parameter.local) params);
  value h fr Projected place;
  h.leave fr

(* Where a `resolve` in a block argument sends its value: the target
   around the call. *)
let rec resolve_target = function Block_arg { outer; _ } -> resolve_target outer | r -> r
