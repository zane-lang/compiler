(* Read-only references (effects.md §4.4): the first analysis over the finished
   TST (docs/design/semantics.md sem-D1).

   A reference derived from a read-only binding is read-only wherever it goes:
   bound to a local, stored in a field, passed as an argument, or returned.
   §4.1 is checked while the tree is built, because it needs nothing but the
   place a write names: a parameter, or a place reached through one. This
   rule needs the place each reference went to, and the tree shows that only once
   every call in it has a callee. So this analysis runs afterwards, over the
   whole program.

   The analysis tracks a [taint]: for a value, the places in it that hold a
   reference taken from a parameter. Each [elem] records that at [at] inside the
   value sits a reference reached from parameter [origin] at [src]. A value
   type carries no taint, because a value is copied deep and holds no reference
   (memory.md §2.10), so storing a value drops its taint.

   A verb's [summary] holds the facts a call needs without the body: which
   parameters reach the verb's result, and which come to rest in its `this`.
   It is the same record as lifetimes.md §1.11's resting places, without the
   owners, and like them it is transitive: a call substitutes its arguments'
   taints for the parameters.
   Summaries are computed to a fixed point, since verbs may call each other in
   a cycle; only then is each body walked once more to report. *)

module T = Nodes
module S = Signature

type step = Field of string | Elem | Case of string
type path = step list

(* In a body, [origin] is a local's id; in a summary, a parameter's index. *)
type elem = { origin : int; src : path; at : path }

module Taint = Set.Make (struct
  type t = elem

  let compare = compare
end)

(* Recursive types would let a path grow without end, so a long path is cut. A
   cut path names a bigger place than the real path, which can only make the
   analysis stricter, never let a write through. *)
let depth = 4

let rec cut n = function [] -> [] | _ when n = 0 -> [] | x :: r -> x :: cut (n - 1) r
let elem origin src at = { origin; src = cut depth src; at = cut depth at }

let rec is_prefix p q =
  match (p, q) with
  | [], _ -> true
  | x :: p, y :: q -> x = y && is_prefix p q
  | _ -> false

let rec drop p q = match (p, q) with _ :: p, _ :: q -> drop p q | _, q -> q

(* The taint of the part of a value at [p]. A reference at [p] or below stays,
   re-rooted at [p]; a reference above [p] covers the whole part, since [p] is
   then reached through that reference. *)
let navigate s p =
  Taint.fold
    (fun e acc ->
      if is_prefix p e.at then Taint.add (elem e.origin e.src (drop p e.at)) acc
      else if is_prefix e.at p then Taint.add (elem e.origin (e.src @ drop e.at p) []) acc
      else acc)
    s Taint.empty

let under p s = Taint.map (fun e -> elem e.origin e.src (p @ e.at)) s

(* The taint of a value whose parts cannot be told apart: every reference in
   the value, rooted at the whole value. *)
let whole s = Taint.map (fun e -> elem e.origin e.src []) s

(* ---------------------------------------------------------------------- *)
(* Types                                                                  *)
(* ---------------------------------------------------------------------- *)

(* Whether storage of type [t] can hold a reference: an `&`, a type
   parameter, or a mixed literal anywhere among the members a value of [t]
   holds. A named type's type arguments count as held even where its
   members do not use them. A block, and the other concept types, hold no
   value, so a block's value is not followed. *)
let carries env (t : Ty.t) =
  let follow _ (m : Types.member) = m.held <> Types.Block_value in
  Types.asked (Type_decls.types env) Types.Carries t @@ fun () ->
  Types.exists (Type_decls.types env) ~follow
    (fun (t : Ty.t) ->
      match t with
      | Ty.Reference _ | Ty.Param _ -> true
      (* A mixed literal holds references to its element type
         (generics.md §8.4). No call of [carries] reaches one: the analysis
         takes a literal's taint from its entries, and calls [carries] on a
         parameter's, a field's or a result's type, which no program writes
         as a mixed literal. *)
      | Ty.Concept (Ty.Mixed_lit _ | Ty.Mixed_map_lit _) -> true
      (* A function value captures nothing, and a type that failed to type
         holds no value. The members of the rest are followed. *)
      | Ty.Named _ | Ty.Roaming _ | Ty.Intrinsic _ | Ty.Concept _ | Ty.Error | Ty.Veiled _ | Ty.Verb _ -> false)
    t

(* The part of a value's taint that storing it as type [t] keeps: all of it
   when [t] can hold a reference, and none otherwise. *)
let store env t s = if carries env t then s else Taint.empty

(* The declared type of a struct's field, which determines whether the field can
   hold a reference: the value written into the field may be a place that a
   reference is minted from, and that value's own type does not show it. *)
let field_type env (t : Ty.t) name =
  match Types.definition (Type_decls.types env) t with
  | Some (Types.Struct fs) -> List.assoc_opt name fs
  | _ -> None

let store_field env t name s = match field_type env t name with Some ft -> store env ft s | None -> s

(* ---------------------------------------------------------------------- *)
(* Summaries                                                              *)
(* ---------------------------------------------------------------------- *)

type summary = {
  (* Origins are parameter indices, the subject first. *)
  result : Taint.t;
  (* The taint that comes to rest in `this`, for a `mut` method. *)
  into_this : Taint.t;
}

let empty = { result = Taint.empty; into_this = Taint.empty }

let summaries () =
  Fixpoint.create ~empty
    ~union:(fun a b ->
      { result = Taint.union a.result b.result; into_this = Taint.union a.into_this b.into_this })
    ~equal:(fun a b -> Taint.equal a.result b.result && Taint.equal a.into_this b.into_this)

(* A summary's taint with each parameter replaced by its argument's. *)
let substitute (args : Taint.t array) s =
  Taint.fold
    (fun e acc ->
      if e.origin < 0 || e.origin >= Array.length args then acc
      else
        Taint.fold
          (fun a acc -> Taint.add (elem a.origin a.src (e.at @ a.at)) acc)
          (navigate args.(e.origin) e.src)
          acc)
    s Taint.empty

(* ---------------------------------------------------------------------- *)
(* Walking a body                                                         *)
(* ---------------------------------------------------------------------- *)

type binding = { name : string; read_only : bool }

(* A table keyed by an expression node itself, by physical identity: two
   nodes with equal contents are still two expressions. *)
module By_node = Hashtbl.Make (struct
  type t = T.Expr.t

  let equal = ( == )
  let hash (e : T.Expr.t) = Hashtbl.hash e.T.Expr.span
end)

type walk = {
  (* Report, or only gather summaries. *)
  report : bool ref;
  summaries : summary Fixpoint.t;
  (* The block parameters each verb runs more than once. *)
  multi : (int * int, unit) Hashtbl.t;
  (* The verbs and the defaults that can exit (Exits.run). *)
  exiting : Exits.t;
  (* The taint of each local in the body or lambda being walked: a lambda
     captures nothing (concurrency.md §5.2), so its body has a table of its
     own. *)
  mutable taints : (int, Taint.t) Hashtbl.t;
  (* Every parameter an origin can name, in this body and its lambdas. *)
  origins : (int, binding) Hashtbl.t;
  (* What the body's `return`s hand back, for its summary. *)
  mutable returned : Taint.t;
  (* How many lambdas around the part being walked: a `return` in a lambda
     gives the lambda's result, which no summary records. *)
  mutable lambdas : int;
  (* What the `return`s in a match's arms, and the `resolve`s in an
     expression's handler, hand on, by the match or the expression. *)
  arms : Taint.t By_node.t;
  resolved : Taint.t By_node.t;
  (* The value of each call the call hook computed, by the call. *)
  calls : Taint.t By_node.t;
  (* What each local held where a block argument returned from the verb or
     lambda: the code after the call never sees it, but the summary's
     [into_this] does. *)
  left : (int, Taint.t) Hashtbl.t;
}

(* Whether running [e] can leave the block it is written in other than by
   a `return`: an `@controlflow$exitFromCall`, a call to a verb that can
   exit or a constructor call that omits an entry whose default exits,
   which ends the block its call is written in (control-flow.md §4.2), or
   an abort that no handler on the call itself takes, which a
   handler in the same body can catch, so the code after that handler
   runs. A lambda's body is its own frame. *)
let rec bypasses exiting (e : T.Expr.t) =
  let aborts (s : S.t) handler = s.S.abort <> None && handler = None in
  let own =
    match e.T.Expr.node with
    | T.Expr.Call { callee = { owner = S.Intrinsic { Intrinsic.exits = true; _ }; _ }; _ } -> true
    | T.Expr.Call { callee = r; handler; _ }
    | T.Expr.Construct { ctor = r; handler; _ }
    | T.Expr.Construct_fields { ctor = r; handler; _ }
    | T.Expr.Op { impl = r; handler; _ }
    | T.Expr.Flip { impl = r; handler; _ } ->
        aborts r.T.Verb_ref.signature handler
    | T.Expr.Call_value { callee; handler; _ } -> (
        match callee.T.Expr.ty with Ty.Verb v -> v.Ty.abort <> None && handler = None
        (* Default: a callee of no function type is a checker error, reported there. *)
        | _ -> false)
    (* Default: any other node, a new one included, leaves no block by itself. *)
    | _ -> false
  in
  own
  || Exits.call_exits exiting e
  || List.exists
       (function
         | Traverse.Same x -> bypasses exiting x
         | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> stats_bypass exiting b.T.Block.stats
         | Traverse.Lambda _ -> false)
       (Traverse.parts e)

and stats_bypass exiting stats =
  List.exists
    (fun (st : T.Stat.t) ->
      (match st.T.Stat.node with T.Stat.Abort _ -> true
       (* Default: any other statement leaves only through the expressions it runs. *)
       | _ -> false)
      || List.exists (bypasses exiting) (Traverse.stat_exprs st))
    stats

(* Whether a block argument returns in its own statements, so that each run
   of it ends the verb or lambda when a `return` there gives its result:
   nothing it runs before that `return`, or in it, can leave the block
   without returning and resume the code after the call ([bypasses]). *)
let leaves exiting (fr : Flow.frame) (p : Call.pass) =
  match (fr.Flow.ret, p.Call.arg) with
  | Flow.Result _, T.Arg.Block b -> (
      let rec upto acc = function
        | [] -> None
        | ({ T.Stat.node = T.Stat.Return _; _ } as st) :: _ -> Some (List.rev (st :: acc))
        (* Default: every statement before the first `return` runs ahead of it. *)
        | st :: rest -> upto (st :: acc) rest
      in
      match upto [] b.T.Block.stats with
      | Some run -> not (stats_bypass exiting run)
      | None -> false)
  (* Default: a `return` in a match arm gives the match's value, and the code after the match
     runs; any other argument, a new form included, ends nothing. *)
  | _ -> false

let found table (e : T.Expr.t) = Option.value ~default:Taint.empty (By_node.find_opt table e)
let set table (e : T.Expr.t) t = By_node.replace table e t
let join table e t = set table e (Taint.union (found table e) t)

let read_only w s =
  Taint.exists
    (fun e -> match Hashtbl.find_opt w.origins e.origin with Some b -> b.read_only | None -> false)
    s

let blame w s =
  let names =
    Taint.fold
      (fun e acc ->
        match Hashtbl.find_opt w.origins e.origin with
        | Some b when b.read_only && not (List.mem b.name acc) -> b.name :: acc
        | _ -> acc)
      s []
  in
  match List.sort compare names with
  | [ "this" ] -> "`this`, which is read-only in a method that is not `mut`"
  | [ n ] -> Env.quote n ^ ", a read-only parameter"
  | ns -> String.concat " and " (List.map Env.quote ns) ^ ", read-only parameters"

let error env w span message = if !(w.report) then Env.error env span message

(* A place: the local it is reached through, and the path from there. *)
let rec place (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> Some (l, [])
  | T.Expr.Field { target; field; _ } -> step target (Field field)
  | T.Expr.Case_read { target; case; _ } -> step target (Case case)
  | T.Expr.Subscript { target; _ } -> step target Elem
  (* Default: only a field, a case read and a subscript are steps of a place; any other node, a new
     one included, is no place. *)
  | _ -> None

and step target s = Option.map (fun (l, p) -> (l, p @ [ s ])) (place target)

let taint_by_id w id = Option.value ~default:Taint.empty (Hashtbl.find_opt w.taints id)
let taint_of w (l : T.Local.t) = taint_by_id w l.T.Local.id

(* §4.1 already reported a write whose place is reached straight from a
   read-only parameter; this rule adds the references derived from such a
   parameter. *)
let direct w (l : T.Local.t) =
  match Hashtbl.find_opt w.origins l.T.Local.id with Some b -> b.read_only | None -> false

let add w (l : T.Local.t) p s =
  if not (Taint.is_empty s) then begin
    let old = taint_of w l in
    Hashtbl.replace w.taints l.T.Local.id (Taint.union old (under p s))
  end

let summary_of w (r : T.Verb_ref.t) =
  match r.T.Verb_ref.owner with
  | S.Declared id -> Fixpoint.read_opt w.summaries id
  | S.Intrinsic _ -> None

(* A call with one argument. *)
let one w callee v =
  match summary_of w callee with Some s -> substitute [| v |] s.result | None -> whole v

(* A subscript names a place, so the value it yields is read in place, not
   stored: the value's taint stays whole unless the value is a copy. *)
let store_or_place env (e : T.Expr.t) r = if carries env e.T.Expr.ty then r else Taint.empty

(* The arguments' taints as a `mut` method's summary may store them in `this`:
   the subject's whole, and every other argument's only when its parameter's
   type can hold a reference, since a value stored is a copy (memory.md
   §2.10). Every instance of a generic shares one summary, so a summary
   records what any instance stores: `push` on a `ListRef[&Jar]` stores its
   argument's reference, and the same summary applies to `push` on a
   `ListRef[Jar]`, whose argument holds none. *)
let stored env tys taints =
  let rec go tys taints =
    match (tys, taints) with
    | ty :: tys, t :: taints -> store env ty t :: go tys taints
    | [], taints -> taints
    | _, [] -> []
  in
  match (tys, taints) with _ :: tys, subject :: rest -> subject :: go tys rest | _ -> taints

(* The taint that a verb with no body to summarise -- an intrinsic, a function
   value -- may have kept of its arguments: the taint of every argument whose
   parameter's type can hold a reference. A parameter whose type cannot hold a
   reference keeps nothing. *)
let passed env tys taints =
  let rec go tys taints =
    match (tys, taints) with
    | ty :: tys, t :: taints -> Taint.union (store env ty t) (go tys taints)
    | [], t :: taints -> Taint.union t (go [] taints)
    | _, [] -> Taint.empty
  in
  go tys taints

(* effects.md §4.4: a `!` call is an error when its subject reaches a reference
   derived from a read-only binding. *)
let check_subject env w (subject : T.Expr.t) own =
  let reaches =
    match place subject with
    | Some (l, _) when direct w l -> Taint.empty
    | Some (l, p) -> navigate (taint_of w l) p
    | None -> own
  in
  if read_only w reaches then
    error env w subject.T.Expr.span
      (Printf.sprintf "a `!` call writes its subject, and it reaches a reference taken from %s"
         (blame w reaches))

(* A `!` call writes its subject: the subject may not reach a read-only reference,
   and the taint the call stores in the subject is recorded there. [this_] is
   the type of the callee's `this`: a call stores no reference in a subject
   whose type can hold none, such as an `Int` (lifetimes.md §1.11). *)
let write_subject env w this_ args taints into =
  match (args, taints) with
  | T.Arg.Value subject :: _, own :: _ ->
      check_subject env w subject own;
      let into = store env this_ into in
      (match place subject with Some (l, p) -> add w l p into | None -> ())
  | _ -> ()

(* A call to a verb, after its arguments: the result's taint, and what a `!`
   method stores in its subject. *)
let call env w (e : T.Expr.t) (callee : T.Verb_ref.t) taints args =
  let s = summary_of w callee in
  let sg = callee.T.Verb_ref.signature in
  (* The arguments that pass a value, as a summary counts the callee's
     parameters, each with its parameter's type at the call's instance (the
     type `@primitives$push` takes once filled with `Int`, which holds no
     reference): a type or a number that picks the instance passes
     nothing. *)
  let kept = List.filter (fun ((p : Call.pass), _) -> p.Call.role <> Call.Picks) (List.combine (Call.of_ref callee args) taints) in
  let tys = List.map (fun ((p : Call.pass), _) -> p.Call.ty) kept and taints_ = List.map snd kept in
  let res =
    match s with
    | Some s -> substitute (Array.of_list taints_) s.result
    | None -> whole (passed env tys taints_)
  in
  (if sg.S.is_mut && S.is_method sg then
     let into =
       match s with
       | Some s -> substitute (Array.of_list (stored env tys taints_)) s.into_this
       | None -> whole (passed env (List.tl tys) (List.tl taints_))
     in
     write_subject env w (List.hd tys) args taints into);
  store env e.T.Expr.ty res

(* ---------------------------------------------------------------------- *)
(* The hooks on the shared walk                                           *)
(* ---------------------------------------------------------------------- *)

(* A parameter, or a block argument's binder, is read-only unless it is a
   `mut` method's `this`, and its taint is itself. *)
let parameter w ~read_only (p : T.Local.t) =
  Hashtbl.replace w.origins p.T.Local.id { name = p.T.Local.name; read_only };
  Hashtbl.replace w.taints p.T.Local.id (Taint.singleton (elem p.T.Local.id [] []))

let hooks env w =
  let taints_of get args = List.map (function T.Arg.Value v -> get v | T.Arg.Block _ -> Taint.empty) args in
  let value _ (e : T.Expr.t) get =
    let handled () = found w.resolved e in
    match e.T.Expr.node with
    | T.Expr.Var (T.Name_ref.Local l) -> taint_of w l
    | T.Expr.Array_lit _ | T.Expr.Map_lit _ ->
        List.fold_left (fun acc (_, entry) -> Taint.union acc (under [ Elem ] (get entry))) Taint.empty (Entries.entries e)
    | T.Expr.Case { case; payload } -> under [ Case case ] (get payload)
    | T.Expr.Field { target; field; _ } -> navigate (get target) [ Field field ]
    | T.Expr.Case_read { target; case; _ } -> Taint.union (navigate (get target) [ Case case ]) (handled ())
    | T.Expr.Spawn inner | T.Expr.Comptime inner -> get inner
    | T.Expr.Init fields ->
        List.fold_left
          (fun acc (f : T.Field_value.t) ->
            let name = f.T.Field_value.name in
            let v = store_field env e.T.Expr.ty name (get f.T.Field_value.value) in
            Taint.union acc (under [ Field name ] v))
          Taint.empty fields
    | T.Expr.Match _ -> Taint.union (found w.arms e) (handled ())
    | T.Expr.Call _ | T.Expr.Construct _ | T.Expr.Call_value _ -> Taint.union (found w.calls e) (handled ())
    | T.Expr.Construct_fields { ctor; fields; _ } ->
        let taints = List.map (fun (f : T.Field_value.t) -> (f.T.Field_value.name, get f.T.Field_value.value)) fields in
        (* A field constructor's parameters are its fields, by name. *)
        let params = ctor.T.Verb_ref.signature.S.params in
        let taint_of_param (p : S.param) = Option.value ~default:Taint.empty (List.assoc_opt p.S.name taints) in
        let r =
          match summary_of w ctor with
          | Some s -> substitute (Array.of_list (List.map taint_of_param params)) s.result
          | None when params = [] -> whole (List.fold_left (fun acc (_, t) -> Taint.union acc t) Taint.empty taints)
          | None ->
              List.fold_left2
                (fun acc (p : S.param) ty -> Taint.union acc (under [ Field p.S.name ] (store env ty (taint_of_param p))))
                Taint.empty params (Call.param_types ctor)
        in
        Taint.union (store env e.T.Expr.ty r) (handled ())
    | T.Expr.Subscript { target; impl; args } ->
        let t = get target in
        let r =
          match summary_of w impl with
          | Some s -> substitute (Array.of_list (t :: List.map get args)) s.result
          | None -> navigate t [ Elem ]
        in
        store_or_place env e r
    | T.Expr.Op { left; right; impl; swapped; _ } ->
        let l = get left and r = get right in
        let res =
          match summary_of w impl with
          | Some s -> substitute (Array.of_list (if swapped then [ r; l ] else [ l; r ])) s.result
          | None -> whole (Taint.union l r)
        in
        Taint.union (store env e.T.Expr.ty res) (handled ())
    | T.Expr.Flip { value; impl; _ } -> Taint.union (store env e.T.Expr.ty (one w impl (get value))) (handled ())
    | T.Expr.Coerce { ctor; value } -> store env e.T.Expr.ty (one w ctor (get value))
    (* The constructor converts each entry at the end of [path], as the
       literal holds it, one element step per level. *)
    | T.Expr.Coerce_elements { ctor; path; value } ->
        let steps = List.map (fun _ -> Elem) path in
        store env e.T.Expr.ty (under steps (one w ctor (navigate (get value) steps)))
    (* Default: every other value carries no reference: a literal holds copies of its
       interpolated values (types.md §2.8), a lambda captures nothing
       (concurrency.md §5.2), and a map read yields a copy. The coverage test
       in tests/unit/traversals.ml lists these constructors. *)
    | _ -> Taint.empty
  in
  let call _ (e : T.Expr.t) get =
    match e.T.Expr.node with
    | T.Expr.Call { callee = r; args; _ } | T.Expr.Construct { ctor = r; args; _ } ->
        set w.calls e (call env w e r (taints_of get args) args)
    | T.Expr.Call_value { callee; args; _ } ->
        let fn = get callee and taints = taints_of get args in
        let tys = List.map (fun (p : Call.pass) -> p.Call.ty) (Option.value ~default:[] (Call.of_expr e)) in
        (match callee.T.Expr.ty with
        | Ty.Verb { Ty.this_ = Some _; is_mut = true; _ } ->
            write_subject env w (List.hd tys) args taints (whole (passed env (List.tl tys) (List.tl taints)))
        (* Default: only a mut method writes through its subject; a callee of any other type, an
           error included, writes nothing. *)
        | _ -> ());
        set w.calls e (store env e.T.Expr.ty (whole (Taint.union fn (passed env tys taints))))
    (* Default: only calls record their taints here; any other node, a new one included, has no call
       summary. *)
    | _ -> ()
  in
  let stores _ dest (v : T.Expr.t) t =
    match dest with
    | Flow.Local local -> Hashtbl.replace w.taints local.T.Local.id (store env local.T.Local.ty t)
    | Flow.Place target -> (
        let t = store env target.T.Expr.ty t in
        match place target with
        | Some (l, []) when not (direct w l) -> Hashtbl.replace w.taints l.T.Local.id t
        (* A store through a reference is rejected whatever the reference
           was taken from (lifetimes.md §1.1, [References]), so only a `!`
           call is left for this rule. *)
        | Some (l, p) -> add w l p t
        | None -> ())
    | Flow.Return (Flow.Result _) -> if w.lambdas = 0 then w.returned <- Taint.union w.returned (store env v.T.Expr.ty t)
    (* A `return` in a match arm gives the arm's value, not the verb's
       (docs/design/semantics.md §9). *)
    | Flow.Return (Flow.Arm { match_; _ }) -> join w.arms match_ (store env v.T.Expr.ty t)
    | Flow.Resolve r -> (
        match Flow.resolve_target r with Flow.Handler { expr; _ } -> join w.resolved expr t | _ -> ())
    (* A subscript hands back the place its body names, read in place: its
       whole taint (functions.md §2.9). *)
    | Flow.Projected -> w.returned <- Taint.union w.returned t
    | Flow.Nowhere | Flow.Pass _ | Flow.Entry _ | Flow.Interpolation | Flow.Payload _ | Flow.Field _ | Flow.Abort _
    | Flow.Declared _ | Flow.Default _ ->
        ()
  in
  (* A block argument's binder is read-only, as a parameter is, and so is
     every reference taken from it (control-flow.md §2.5). *)
  let enter _ b _ = Option.iter (fun b -> List.iter (parameter w ~read_only:true) (Bindings.block b)) b in
  let arm _ (e : T.Expr.t) i (a : T.Arm.t) get =
    if i = 0 then set w.arms e Taint.empty;
    match e.T.Expr.node with
    | T.Expr.Match m ->
        let scrutinee = List.fold_left (fun acc s -> Taint.union acc (get s)) Taint.empty m.T.Match.scrutinees in
        List.iter
          (fun (i, (b : T.Local.t)) ->
            let p = List.nth a.T.Arm.patterns i in
            Hashtbl.replace w.taints b.T.Local.id (store env b.T.Local.ty (navigate scrutinee [ Case p.T.Pattern.case ])))
          (Bindings.arm_positions a)
    (* Default: only a match binds arm locals; any other node, a new one included, has none. *)
    | _ -> ()
  in
  let handler _ e (h : T.Handler.t) =
    List.iter (fun (b : T.Local.t) -> Hashtbl.replace w.taints b.T.Local.id Taint.empty) (Bindings.handler h);
    set w.resolved e Taint.empty
  in
  let rec block_arg fr (call : T.Expr.t) (p : Call.pass) run =
    if leaves w.exiting fr p then begin
      let before = Hashtbl.copy w.taints in
      runs call p run;
      (* A block that returns in its own statements ends the verb whenever
         it runs, so what it stored reaches nothing after it: the code after
         the call runs only where the block did not (effects.md §4.4). The
         stores still reach the caller through `this`, so they are kept in
         [left] for the summary. *)
      Hashtbl.iter (fun id t -> Hashtbl.replace w.left id (Taint.union t (Option.value ~default:Taint.empty (Hashtbl.find_opt w.left id)))) w.taints;
      w.taints <- before
    end
    else runs call p run
  and runs call p run =
    if Option.value ~default:true (List.nth_opt (Repeats.often w.multi call) p.Call.index) then begin
      (* A block argument run more than once sees the taints the previous run
         stored, so the block is walked silently until those taints stop
         growing, and then once more to report. *)
      (* After the block a local holds the taint of any run's stores, so each
         run is joined into the run before, and the walk stops once a run
         adds nothing. A `let` or an assignment replaces the taint a run sees,
         which is why the join, and not the size of the table, determines
         when the walk stops. *)
      let once () =
        let before = Hashtbl.copy w.taints in
        run ();
        Hashtbl.iter (fun id old -> Hashtbl.replace w.taints id (Taint.union old (taint_by_id w id))) before;
        Hashtbl.fold
          (fun id now grew ->
            grew
            ||
            let old = Option.value ~default:Taint.empty (Hashtbl.find_opt before id) in
            not (Taint.subset now old))
          w.taints false
      in
      Fixpoint.without_reports w.report (fun () ->
          while once () do
            ()
          done);
      if !(w.report) then ignore (once ())
    end
    else run ()
  in
  (* A lambda captures nothing (concurrency.md §5.2): its body sees only its
     own parameters, which are all read-only except a `mut` lambda's
     `this`. *)
  let lambda _ (e : T.Expr.t) run =
    (* Default: only a mut method's lambda has a writable this; any other type, an error included,
       keeps every parameter read-only. *)
    let writable_this = match e.T.Expr.ty with Ty.Verb { Ty.this_ = Some _; is_mut = true; _ } -> true | _ -> false in
    let outer = w.taints in
    w.taints <- Hashtbl.create 16;
    w.lambdas <- w.lambdas + 1;
    (match e.T.Expr.node with
    | T.Expr.Lambda l ->
        List.iter
          (fun (q : T.Parameter.t) ->
            parameter w ~read_only:(not (q.T.Parameter.subject && writable_this)) q.T.Parameter.local)
          (Bindings.lambda_params e l)
    (* Default: only a lambda has parameters; any other node, a new one included, declares none. *)
    | _ -> ());
    run ();
    w.lambdas <- w.lambdas - 1;
    w.taints <- outer
  in
  { Flow.read = (fun _ _ -> ()); store = stores; call; value; enter; leave = (fun _ -> ()); bind = (fun _ _ -> ()); arm; handler; block_arg; lambda }

(* How the hooks treat each constructor's events (Flow.coverage). *)
let coverage =
  {
    Flow.exprs =
      Flow.acts
        [
          "Var"; "Field"; "Array_lit"; "Map_lit"; "Case"; "Init"; "Construct"; "Construct_fields"; "Call";
          "Call_value"; "Op"; "Flip"; "Coerce"; "Coerce_elements"; "Subscript"; "Match"; "Case_read"; "Lambda";
          "Spawn"; "Comptime";
        ]
      @ Flow.irrelevant Flow.copies_interpolations [ "Text_lit" ]
      @ Flow.irrelevant "a map read yields a copy, which carries no reference" [ "Map_read" ];
    stats =
      Flow.acts [ "Let"; "Assign"; "Return"; "Resolve" ]
      @ Flow.irrelevant "an aborted value leaves the body, and no summary records it" [ "Abort" ]
      @ Flow.irrelevant Flow.reads_nothing [ "Expr"; "Spawn" ];
  }

(* ---------------------------------------------------------------------- *)
(* Verbs                                                                  *)
(* ---------------------------------------------------------------------- *)

(* A summary counts a body's parameters in order, as a call's arguments that
   pass a value line up with them (Call.passed). A value has no parameters
   and no summary: [decl] and [signature] are a verb's or a subscript's. *)
(* One body to walk, with the environment it is walked in ([Bodies.env]). *)
type 'env body = {
  decl : int option;
  signature : S.t option;
  params : T.Parameter.t list;
  env : 'env;
  run : Taint.t Flow.hooks -> unit;
}

let walk_body summaries multi exiting ~report (b : _ body) =
  let w =
    {
      report = ref report;
      summaries;
      multi;
      exiting;
      taints = Hashtbl.create 32;
      origins = Hashtbl.create 8;
      returned = Taint.empty;
      lambdas = 0;
      arms = By_node.create 8;
      resolved = By_node.create 8;
      calls = By_node.create 32;
      left = Hashtbl.create 8;
    }
  in
  let writable_this =
    match b.signature with Some sg -> sg.S.is_mut && S.is_method sg | None -> false
  in
  List.iter
    (fun (q : T.Parameter.t) -> parameter w ~read_only:(not (q.T.Parameter.subject && writable_this)) q.T.Parameter.local)
    b.params;
  b.run (hooks b.env w);
  let index = Hashtbl.create 8 in
  List.iteri (fun i (p : T.Parameter.t) -> Hashtbl.replace index p.T.Parameter.local.T.Local.id i) b.params;
  let to_index s =
    Taint.fold
      (fun e acc ->
        match Hashtbl.find_opt index e.origin with
        | Some i -> Taint.add (elem i e.src e.at) acc
        | None -> acc)
      s Taint.empty
  in
  let into_this =
    match b.params with
    | this :: _ when writable_this && this.T.Parameter.subject ->
        let id = this.T.Parameter.local.T.Local.id in
        let left = Option.value ~default:Taint.empty (Hashtbl.find_opt w.left id) in
        Taint.remove (elem 0 [] []) (to_index (Taint.union left (taint_by_id w id)))
    | _ -> Taint.empty
  in
  Option.iter (fun d -> Fixpoint.add w.summaries d { result = to_index w.returned; into_this }) b.decl

let frame (sg : S.t option) =
  match sg with
  | Some sg -> Flow.body ~ret:sg.S.ret ~abort:(Option.value ~default:Ty.Error sg.S.abort)
  | None -> Flow.body ~ret:Ty.Error ~abort:Ty.Error

(* Every body: a verb's, a subscript's, and each value of a constant, an
   enum map or a default, so the lambdas in a value are checked too. *)
let bodies env (p : T.Program.t) =
  List.concat_map
    (fun (b : Bodies.t) ->
      let decl = Some b.Bodies.decl and signature = Bodies.signature b and params = Bodies.params b in
      let env = Bodies.env env b in
      match b.Bodies.form with
      | Bodies.Verb { body; _ } ->
          [ { decl; signature; params; env; run = (fun h -> Flow.verb h (frame signature) params body) } ]
      | Bodies.Subscript { place; _ } ->
          [ { decl; signature; params; env; run = (fun h -> Flow.place h (frame signature) params place) } ]
      | Bodies.Constant _ | Bodies.Enum_map _ | Bodies.Default _ ->
          List.map
            (fun v ->
              { decl = None; signature = None; params = []; env; run = (fun h -> Flow.value h (frame None) Flow.Nowhere v) })
            (Bodies.values b))
    (Bodies.all p)

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Provenance
  | `Types ]

let run (env : reads Env.t) ~multi ~exiting (p : T.Program.t) =
  let summaries = summaries () in
  let bodies = bodies env p in
  (* Every body's summary starts empty, so a callee not yet walked is not
     mistaken for a callee that has no body to walk. *)
  List.iter (fun (b : _ body) -> Option.iter (Fixpoint.start summaries) b.decl) bodies;
  Fixpoint.settle summaries bodies (walk_body summaries multi exiting)
