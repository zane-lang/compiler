(* Walking the typed syntax tree: the parts of each expression and statement,
   each tagged with the context it runs in. An analysis that walks the tree
   by [parts] keeps only its own decisions, such as which parts it walks
   into and its work at each node. The analyses that collect facts walk this
   way (bindings, borrows, comptime_locals, exits, expansions,
   literal_ranges, pool_elements, repeats, spawns), and so do the checker's
   comptime check (`comptime_check.ml`) and lowering's searches of a body:
   its size when a call expands (`Cgt.Verbs`), and its lambdas and worker
   pools (`Cgt.Program`).

   [handler] gives the handler of a call, a match or a case read.
   [Bindings] holds the rules for which locals each construct binds. The four flow
   analyses (moves, references, read_only, scopes) keep a full walk of
   their own, because each fixes for itself the order a call's arguments
   run in and which parameter type each argument meets. Step 11 of
   the remediation plan of the December 2026 audit (audit F06) replaces the
   four walks with one shared walk with per-analysis hooks.
   `just check-central-modules` fails when any other analysis in
   `lib/tst/analyses/` names every expression constructor, the mark of a
   walk of its own (`.github/scripts/central-modules`). *)

module T = Nodes

(* The parts of an expression, tagged with the context each part is in: the
   same context as the expression's, a handler's body, a block argument, or a
   lambda's body. *)
type part =
  | Same of T.Expr.t
  | Arm of T.Block.t
  | Handler of T.Block.t
  | Block of T.Block.t
  | Lambda of T.Block.t

(* A string literal's interpolated values, in written order. *)
let interpolations pieces =
  List.filter_map (function T.Expr.Interpolation v -> Some v | T.Expr.Fragment _ -> None) pieces

let parts (e : T.Expr.t) =
  let same es = List.map (fun x -> Same x) es in
  let handler = function Some (h : T.Handler.t) -> [ Handler h.T.Handler.body ] | None -> [] in
  let args =
    List.map (function T.Arg.Value v -> Same v | T.Arg.Block b -> Block b)
  in
  let fields = List.map (fun (f : T.Field_value.t) -> Same f.T.Field_value.value) in
  match e.T.Expr.node with
  | T.Expr.Call { args = a; handler = h; _ } | T.Expr.Construct { args = a; handler = h; _ } ->
      args a @ handler h
  | T.Expr.Call_value { callee; args = a; handler = h } -> (Same callee :: args a) @ handler h
  | T.Expr.Construct_fields { fields = fs; handler = h; _ } -> fields fs @ handler h
  | T.Expr.Init fs -> fields fs
  | T.Expr.Array_lit _ | T.Expr.Map_lit _ -> same (List.map snd (Entries.entries e))
  | T.Expr.Case { payload = v; _ }
  | T.Expr.Field { target = v; _ }
  | T.Expr.Map_read { target = v; _ }
  | T.Expr.Spawn v
  | T.Expr.Comptime v
  | T.Expr.Coerce { value = v; _ }
  | T.Expr.Coerce_elements { value = v; _ } ->
      [ Same v ]
  | T.Expr.Case_read { target; handler = h; _ } -> Same target :: handler (Some h)
  | T.Expr.Subscript { target; args = a; _ } -> same (target :: a)
  | T.Expr.Op { left; right; handler = h; _ } -> same [ left; right ] @ handler h
  | T.Expr.Flip { value; handler = h; _ } -> Same value :: handler h
  | T.Expr.Match { scrutinees; arms; handler = h } ->
      same scrutinees @ List.map (fun (a : T.Arm.t) -> Arm a.T.Arm.body) arms @ handler h
  | T.Expr.Lambda { body; _ } -> [ Lambda body ]
  | T.Expr.Text_lit pieces -> same (interpolations pieces)
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Bool_lit _
  | T.Expr.Var _ | T.Expr.Type_arg _ | T.Expr.Enum_member _ | T.Expr.Foreign_global _ | T.Expr.Invalid ->
      []

(* The handler an expression gives its call, its match or its case read. *)
let handler (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { handler; _ }
  | T.Expr.Construct { handler; _ }
  | T.Expr.Call_value { handler; _ }
  | T.Expr.Construct_fields { handler; _ }
  | T.Expr.Op { handler; _ }
  | T.Expr.Flip { handler; _ } ->
      handler
  | T.Expr.Match m -> m.T.Match.handler
  | T.Expr.Case_read { handler; _ } -> Some handler
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Text_lit _ | T.Expr.Bool_lit _ | T.Expr.Array_lit _
  | T.Expr.Map_lit _ | T.Expr.Var _ | T.Expr.Type_arg _ | T.Expr.Enum_member _ | T.Expr.Case _ | T.Expr.Field _
  | T.Expr.Map_read _ | T.Expr.Init _ | T.Expr.Spawn _ | T.Expr.Comptime _ | T.Expr.Subscript _
  | T.Expr.Coerce _ | T.Expr.Coerce_elements _ | T.Expr.Lambda _ | T.Expr.Foreign_global _ | T.Expr.Invalid ->
      None

let stat_exprs (s : T.Stat.t) =
  match s.T.Stat.node with
  | T.Stat.Expr e | T.Stat.Spawn e | T.Stat.Abort e | T.Stat.Return e | T.Stat.Resolve e -> [ e ]
  | T.Stat.Let { value; _ } -> [ value ]
  | T.Stat.Assign { target; value } -> [ target; value ]
