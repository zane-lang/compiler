(* A worker pool's element may hold an `&` only to a package constant
   (concurrency.md §6.4), and its shared state only to a package constant or
   a capability (§6.1): an analysis over the finished TST
   (docs/design/semantics.md sem-D1).

   An `&` whose target type is a capability names a capability wherever it
   was taken; an element's type holds none (Type_kinds). Every other `&` an
   element or a state holds must have been taken from a package constant,
   or from a path through a reference that was itself taken from one. The analysis gives each local a provenance, which covers
   every `&` the local's value holds, at any depth:

   - [Needs ps]: every such `&` names a package constant, provided the
     arguments of the enclosing verb's parameters [ps] do. [Needs] of the
     empty set is a value whose every `&` names a constant.
   - [Bad]: some `&` may name storage the program writes, and [why] says
     which.

   Provenance is flow-insensitive: a local's is the meet of every value
   bound or assigned to it anywhere in its body, so a body is walked until
   no local's provenance changes. A call's result holds only the
   references its arguments hold and references to package constants,
   since a verb mints a reference only from a reference it was passed or
   from a package constant, so the result's provenance is the meet of its
   arguments'. A `mut` call, and a call passed an `&` to a local's place,
   may store the other arguments' references in that local.

   A pool's `start` requires its element's provenance, and a new pool its
   state's, to be [Needs] of no parameter; [Needs ps] instead makes [ps] a requirement of the enclosing
   verb, which every call of the verb checks of its arguments. These
   requirements are per-verb summaries, settled to a fixed point
   ([Fixpoint]). A block's binder holds what its call's arguments hold. A
   lambda's parameters, and a handler's binder, have no
   arguments to check, so their provenance is [Bad], except the `this` of a
   lambda written as a pool's step: it is an element, of which this rule
   already holds. *)

module T = Nodes
module S = Signature
module Ints = Set.Make (Int)
module Span = Source.Span

type prov = Needs of Ints.t | Bad of string

let constant = Needs Ints.empty

let meet a b =
  match (a, b) with
  | (Bad _ as x), _ | _, (Bad _ as x) -> x
  | Needs x, Needs y -> Needs (Ints.union x y)

let same a b =
  match (a, b) with Bad _, Bad _ -> true | Needs x, Needs y -> Ints.equal x y | _ -> false

let meets = List.fold_left meet constant

(* Whether a value of [t] holds an `&` that names no capability. *)
let reaches env t = Option.is_some (Type_decls.stray_reference env t)

type 'env walk = {
  env : 'env;
  summaries : Ints.t Fixpoint.t;
  report : bool;
  (* The enclosing verb, whose requirements a [Needs] adds to. *)
  decl : int option;
  provs : (int, prov) Hashtbl.t;
  (* The bodies of the lambdas written as a pool's step: such a lambda's
     `this` is an element, so this rule already holds of it. *)
  mutable steps : T.Block.t list;
  mutable changed : bool;
  mutable needs : Ints.t;
}

let line (span : Span.t) = span.Span.start_.Lexing.pos_lnum

let local w (l : T.Local.t) = Option.value ~default:constant (Hashtbl.find_opt w.provs l.T.Local.id)

let bind w (l : T.Local.t) p =
  let old = local w l in
  let now = meet old p in
  if not (same old now) then begin
    Hashtbl.replace w.provs l.T.Local.id now;
    w.changed <- true
  end

(* The local a place is reached through, without passing a reference. *)
let rec root (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } | T.Expr.Case_read { target; _ } ->
      if Ty.is_ref target.T.Expr.ty then None else root target
  | T.Expr.Var (T.Name_ref.Local l) when not (Ty.is_ref l.T.Local.ty) -> Some l
  (* Default: only a projection or a local owner has a root local; any other node, a new one
     included, has none, so nothing is bound. *)
  | _ -> None

(* The `return`s and `resolve`s of a block, outside its lambdas: what a
   match arm or a handler gives its expression. *)
let rec results (b : T.Block.t) =
  List.concat_map
    (fun (s : T.Stat.t) ->
      (match s.T.Stat.node with
      | T.Stat.Return e | T.Stat.Resolve e -> [ e ]
      | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Let _ | T.Stat.Assign _ | T.Stat.Abort _ -> [])
      @ List.concat_map inner (Traverse.stat_exprs s))
    b.T.Block.stats

and inner e =
  List.concat_map
    (function
      | Traverse.Same x -> inner x
      | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> results b
      | Traverse.Lambda _ -> [])
    (Traverse.parts e)

(* The provenance of [v], stored where a value of [into] goes: an `&` taken
   of [v] when [into] is a reference and [v] is not. *)
let rec into w (slot : Ty.t) (v : T.Expr.t) =
  if Ty.is_ref slot && not (Ty.is_ref v.T.Expr.ty) then taken w v else value w v

(* An `&` taken of the place [v]. *)
and taken w (v : T.Expr.t) =
  if Type_decls.is_capability w.env v.T.Expr.ty then constant
  else
    let rec from (e : T.Expr.t) =
      match e.T.Expr.node with
      | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } | T.Expr.Case_read { target; _ } ->
          if Ty.is_ref target.T.Expr.ty then value w target else from target
      | T.Expr.Var (T.Name_ref.Global _ | T.Name_ref.Intrinsic _) | T.Expr.Foreign_global _ -> constant
      | T.Expr.Var (T.Name_ref.Local l) when Ty.is_ref l.T.Local.ty -> local w l
      | T.Expr.Var (T.Name_ref.Local l) ->
          Bad
            (Printf.sprintf "the `&` taken at line %d names %s`%s`, a local of the program"
               (line v.T.Expr.span)
               (if e == v then "" else "part of ")
               l.T.Local.name)
      (* Default: any other place, a new node included, is not shown to be a package constant, so
         this check reports it as bad. *)
      | _ -> Bad (Printf.sprintf "the `&` taken at line %d names no package constant" (line v.T.Expr.span))
    in
    from v

(* The provenance of the value [e]. *)
and value w (e : T.Expr.t) =
  let p = node w e in
  if reaches w.env e.T.Expr.ty then p else constant

and node w (e : T.Expr.t) =
  let given = List.concat_map (function Traverse.Arm b | Traverse.Handler b -> results b | _ -> []) in
  let resolved = meets (List.map (value w) (given (Traverse.parts e))) in
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> local w l
  | T.Expr.Var _ | T.Expr.Foreign_global _ | T.Expr.Lambda _ -> constant
  | T.Expr.Call _ | T.Expr.Construct _ | T.Expr.Call_value _ | T.Expr.Construct_fields _ ->
      meet resolved (meets (List.map (fun (_, _, p) -> p) (arguments w (Option.value ~default:[] (Call.of_expr e)))))
  | T.Expr.Init fields ->
      meets
        (List.map
           (fun (f : T.Field_value.t) ->
             match References.member_type w.env e.T.Expr.ty f.T.Field_value.name with
             | Some s -> into w s f.T.Field_value.value
             | None -> value w f.T.Field_value.value)
           fields)
  | T.Expr.Case { case; payload } -> (
      match References.member_type w.env e.T.Expr.ty case with
      | Some s -> into w s payload
      | None -> value w payload)
  | T.Expr.Array_lit _ | T.Expr.Map_lit _ -> meets (List.map (fun (_, t, entry) -> into w t entry) (Entries.typed e))
  (* Default: any other node, a new one included, meets what its arms and handlers resolve and its
     parts, the most cautious answer. *)
  | _ ->
      meet resolved
        (meets
           (List.filter_map (function Traverse.Same x -> Some (value w x) | _ -> None) (Traverse.parts e)))

(* A call's value arguments, each by the index of the parameter it fills,
   with its provenance as stored into that parameter at the call's
   instance. *)
and arguments w passes =
  List.filter_map
    (fun (p : Call.pass) ->
      match p.Call.arg with
      | T.Arg.Value v -> Some (p.Call.index, v, into w p.Call.ty v)
      | T.Arg.Block _ -> None)
    passes

(* A requirement on the value [p] describes: met, added to the enclosing
   verb's requirements, or reported with [say]. *)
let require w p say =
  match p with
  | Needs ps -> w.needs <- Ints.union w.needs ps
  | Bad why -> if w.report then say why

let pool_start (r : T.Verb_ref.t) =
  match r.T.Verb_ref.owner with
  | S.Intrinsic row -> Option.is_some (Intrinsic.pool_start row)
  | S.Declared _ -> false

(* A new pool with shared state, whose `state` is its parameter 1. *)
let pool_new (r : T.Verb_ref.t) =
  match r.T.Verb_ref.owner with
  | S.Intrinsic { Intrinsic.lowering = Intrinsic.Construct Intrinsic.New_pool; _ } -> true
  (* Default: any other verb, a new intrinsic included, takes no state. *)
  | _ -> false

(* What a call may store: the arguments other than the [i]th, into the
   subject's local when the call is [mutating], and into the local of each
   place an `&` is taken of. *)
let stores w passes ~mutating given =
  let others i = meets (List.filter_map (fun (j, _, p) -> if j = i then None else Some p) given) in
  let writes = match given with (0, subject, _) :: _ when mutating -> [ (0, subject) ] | _ -> [] in
  let lent =
    List.filter_map
      (fun (p : Call.pass) ->
        match p.Call.arg with
        | T.Arg.Value v when Ty.is_ref p.Call.ty && not (Ty.is_ref v.T.Expr.ty) -> Some (p.Call.index, v)
        | _ -> None)
      passes
  in
  List.iter (fun (i, v) -> Option.iter (fun l -> bind w l (others i)) (root v)) (writes @ lent)

let call w (callee : T.Verb_ref.t) (a : T.Arg.t list) =
  let passes = Call.of_ref callee a in
  let given = arguments w passes in
  stores w passes ~mutating:callee.T.Verb_ref.signature.S.is_mut given;
  if pool_start callee then begin
    List.iter
      (function
        | T.Arg.Value { T.Expr.node = T.Expr.Lambda { body; _ }; _ } ->
            if not (List.memq body w.steps) then w.steps <- body :: w.steps
        (* Default: only a lambda argument is a step this check follows; any other argument, a new
           node included, adds no step. *)
        | _ -> ())
      a;
    List.iter
      (fun (i, (v : T.Expr.t), p) ->
        if i = 1 then
          require w p (fun why ->
              Env.error w.env v.T.Expr.span
                (Printf.sprintf
                   "a worker pool's element may hold an `&` only to a package constant, since nothing \
                    else it could name is safe from the writes of the program while its workers run %s, \
                    and %s"
                   (Diagnostic.Cite.ref "concurrency.md" [ "6.4" ]) why)))
      given
  end;
  if pool_new callee then
    List.iter
      (fun (i, (v : T.Expr.t), p) ->
        if i = 1 then
          require w p (fun why ->
              Env.error w.env v.T.Expr.span
                (Printf.sprintf
                   "a worker pool's shared state may hold an `&` only to a package constant or a \
                    capability, since nothing else it could name is safe from the writes of the program \
                    while its workers read it %s, and %s"
                   (Diagnostic.Cite.ref "concurrency.md" [ "6.1" ]) why)))
      given;
  match callee.T.Verb_ref.owner with
  | S.Declared id ->
      (* A summary names each parameter by its index in the signature. *)
      let needs = Fixpoint.read w.summaries id in
      List.iter
        (fun (i, (v : T.Expr.t), p) ->
          if Ints.mem i needs then
            require w p (fun why ->
                Env.error w.env v.T.Expr.span
                  (Printf.sprintf
                     "this argument reaches the element or the shared state of a worker pool in %s, \
                      where an `&` may name only a package constant, or in the state a capability %s, \
                      and %s"
                     (Env.quote callee.T.Verb_ref.name) (Diagnostic.Cite.ref "concurrency.md" [ "6.1"; "6.4" ]) why)))
        given
  | S.Intrinsic _ -> ()

(* The work at each statement and each expression; Traverse.iter visits
   them, lambdas included. *)
let stat w (s : T.Stat.t) =
  match s.T.Stat.node with
  | T.Stat.Let { local; value } -> bind w local (into w local.T.Local.ty value)
  | T.Stat.Assign { target; value } -> Option.iter (fun l -> bind w l (into w target.T.Expr.ty value)) (root target)
  | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Abort _ | T.Stat.Return _ | T.Stat.Resolve _ -> ()

let expr w (e : T.Expr.t) =
  (match e.T.Expr.node with
  | T.Expr.Call { callee; args; _ } | T.Expr.Construct { ctor = callee; args; _ } -> call w callee args
  | T.Expr.Call_value { callee; _ } ->
      let passes = Option.value ~default:[] (Call.of_expr e) in
      let mutating =
        match Ty.strip_mode callee.T.Expr.ty with
        | Ty.Verb { Ty.this_ = Some _; is_mut; _ } -> is_mut
        (* Default: only a method verb can mutate its subject; a callee of any other type, an error
           included, mutates nothing. *)
        | _ -> false
      in
      stores w passes ~mutating (arguments w passes)
  | T.Expr.Match { scrutinees; arms; _ } ->
      let p = meets (List.map (value w) scrutinees) in
      List.iter
        (fun (a : T.Arm.t) ->
          List.iter (fun l -> bind w l p) (Bindings.arm a))
        arms
  | T.Expr.Lambda { params; body } ->
      let step = List.memq body w.steps in
      List.iteri
        (fun i (l : T.Local.t) ->
          if not (step && i = 0) then
            bind w l
              (Bad
                 (Printf.sprintf "`%s` is a parameter of a lambda, whose arguments this check cannot follow"
                    l.T.Local.name)))
        params
  (* Default: only calls, matches and lambdas move values into new places; any other node, a new one
     included, binds nothing. *)
  | _ -> ());
  Option.iter
    (fun h ->
      List.iter
        (fun (l : T.Local.t) ->
          bind w l (Bad (Printf.sprintf "`%s` is a handler's binder, which this check cannot follow" l.T.Local.name)))
        (Bindings.handler h))
    (Bindings.handler_of e);
  (* A block's binder holds a value its callee passes, which holds only the
     references the call's arguments hold, as the call's result does: a
     verb hands its block parameter no reference to storage of its own
     (Scopes). *)
  List.iter
    (function
      | Traverse.Block b ->
          List.iter (fun (l : T.Local.t) -> bind w l (if reaches w.env l.T.Local.ty then node w e else constant)) (Bindings.block b)
      | _ -> ())
    (Traverse.parts e)

(* A body walked until no local's provenance changes, then once more to
   report when [report]. *)
let walk env summaries ~report decl params (body : [ `Block of T.Block.t | `Expr of T.Expr.t ]) =
  let w =
    { env; summaries; report = false; decl; provs = Hashtbl.create 16; steps = []; changed = true; needs = Ints.empty }
  in
  List.iter
    (fun (p : T.Parameter.t) ->
      Hashtbl.replace w.provs p.T.Parameter.local.T.Local.id (Needs (Ints.singleton p.T.Parameter.index)))
    params;
  let once w = Traverse.iter ~stat:(stat w) ~expr:(expr w) body in
  while w.changed do
    w.changed <- false;
    w.needs <- Ints.empty;
    once w
  done;
  if report then once { w with report = true };
  Option.iter (fun d -> Fixpoint.add summaries d w.needs) w.decl

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Provenance
  | `Types ]

let run (env : reads Env.t) (p : T.Program.t) =
  let summaries = Fixpoint.create ~empty:Ints.empty ~union:Ints.union ~equal:Ints.equal in
  (* Every body: a verb's, a subscript's and an instance's with its
     parameters, and each value of a constant, an enum map or a default.
     Only a verb's summary is read by its callers. *)
  let bodies =
    List.concat_map
      (fun (b : Bodies.t) ->
        let env = Bodies.env env b in
        match Bodies.code b with
        | Bodies.Block body -> [ (Some b.Bodies.decl, Bodies.params b, `Block body, env) ]
        | Bodies.Value _ | Bodies.Entries _ -> List.map (fun v -> (None, Bodies.params b, `Expr v, env)) (Bodies.values b))
      (Bodies.all p)
  in
  Fixpoint.settle summaries bodies (fun ~report (decl, params, body, env) -> walk env summaries ~report decl params body)
