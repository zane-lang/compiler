(* Read-only references (effects.md §4.4): the first analysis over the finished
   TST (docs/design/semantics.md D1).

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
  Types.exists (Type_decls.types env) ~follow
    (fun (t : Ty.t) ->
      match t with
      | Ty.Reference _ | Ty.Param _ -> true
      (* A mixed literal holds references to its element type
         (generics.md §8.4). No call of [carries] reaches one: the analysis
         takes a literal's taint from its entries, and calls [carries] on a
         parameter's, a field's or a result's type, which no program writes
         as a mixed literal. *)
      | Ty.Concept (Ty.Mixed_lit _) -> true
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

type walk = {
  (* Report, or only gather summaries. *)
  report : bool ref;
  summaries : summary Fixpoint.t;
  (* The block parameters each verb runs more than once. *)
  multi : (int * int, unit) Hashtbl.t;
  taints : (int, Taint.t) Hashtbl.t;
  (* Every parameter an origin can name, in this body and its lambdas. *)
  origins : (int, binding) Hashtbl.t;
  (* Where a `return` and a `resolve` send their value. *)
  mutable returned : Taint.t;
  mutable resolved : Taint.t list;
}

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

let rec expr env w (e : T.Expr.t) : Taint.t =
  match e.T.Expr.node with
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Bool_lit _
  | T.Expr.Type_arg _ | T.Expr.Enum_member _ | T.Expr.Foreign_global _ | T.Expr.Invalid ->
      Taint.empty
  (* The literal holds copies of its interpolated values (types.md §2.8). *)
  | T.Expr.Text_lit pieces ->
      List.iter (fun v -> ignore (expr env w v)) (Traverse.interpolations pieces);
      Taint.empty
  | T.Expr.Var (T.Name_ref.Local l) -> taint_of w l
  | T.Expr.Var _ -> Taint.empty
  | T.Expr.Map_read { target; _ } ->
      ignore (expr env w target);
      Taint.empty
  | T.Expr.Array_lit _ | T.Expr.Map_lit _ ->
      List.fold_left
        (fun acc (_, entry) -> Taint.union acc (under [ Elem ] (expr env w entry)))
        Taint.empty (Entries.entries e)
  | T.Expr.Case { case; payload } -> under [ Case case ] (expr env w payload)
  | T.Expr.Field { target; field; _ } -> navigate (expr env w target) [ Field field ]
  | T.Expr.Case_read { target; case; handler } ->
      let t = navigate (expr env w target) [ Case case ] in
      Taint.union t (handler_value env w handler)
  | T.Expr.Spawn inner | T.Expr.Comptime inner -> expr env w inner
  | T.Expr.Init fields ->
      List.fold_left
        (fun acc (f : T.Field_value.t) ->
          let name = f.T.Field_value.name in
          let v = store_field env e.T.Expr.ty name (expr env w f.T.Field_value.value) in
          Taint.union acc (under [ Field name ] v))
        Taint.empty fields
  | T.Expr.Match m ->
      let scrutinee =
        List.fold_left (fun acc s -> Taint.union acc (expr env w s)) Taint.empty m.T.Match.scrutinees
      in
      let arms =
        List.fold_left
          (fun acc (a : T.Arm.t) ->
            List.iter
              (fun (i, (b : T.Local.t)) ->
                let p = List.nth a.T.Arm.patterns i in
                Hashtbl.replace w.taints b.T.Local.id
                  (store env b.T.Local.ty (navigate scrutinee [ Case p.T.Pattern.case ])))
              (Bindings.arm_positions a);
            Taint.union acc (arm_value env w a.T.Arm.body))
          Taint.empty m.T.Match.arms
      in
      Taint.union arms (opt_handler env w m.T.Match.handler)
  | T.Expr.Call { callee; args; handler } ->
      let r = call env w e callee (args_of env w e args) args in
      Taint.union r (opt_handler env w handler)
  | T.Expr.Construct { ctor; args; handler } ->
      let r = call env w e ctor (args_of env w e args) args in
      Taint.union r (opt_handler env w handler)
  | T.Expr.Construct_fields { ctor; fields; handler } ->
      let taints =
        List.map
          (fun (f : T.Field_value.t) -> (f.T.Field_value.name, expr env w f.T.Field_value.value))
          fields
      in
      (* A field constructor's parameters are its fields, by name. *)
      let params = ctor.T.Verb_ref.signature.S.params in
      let taint_of_param (p : S.param) =
        Option.value ~default:Taint.empty (List.assoc_opt p.S.name taints)
      in
      let r =
        match summary_of w ctor with
        | Some s -> substitute (Array.of_list (List.map taint_of_param params)) s.result
        | None when params = [] ->
            whole (List.fold_left (fun acc (_, t) -> Taint.union acc t) Taint.empty taints)
        | None ->
            List.fold_left2
              (fun acc (p : S.param) ty ->
                Taint.union acc (under [ Field p.S.name ] (store env ty (taint_of_param p))))
              Taint.empty params (Call.param_types ctor)
      in
      Taint.union (store env e.T.Expr.ty r) (opt_handler env w handler)
  | T.Expr.Subscript { target; impl; args } ->
      let t = expr env w target in
      let rest = List.map (expr env w) args in
      let r =
        match summary_of w impl with
        | Some s -> substitute (Array.of_list (t :: rest)) s.result
        | None -> navigate t [ Elem ]
      in
      store_or_place env e r
  | T.Expr.Call_value { callee; args; handler } ->
      let fn = expr env w callee in
      let taints = args_of env w e args in
      let tys = List.map (fun (p : Call.pass) -> p.Call.ty) (Option.value ~default:[] (Call.of_expr e)) in
      (match callee.T.Expr.ty with
      | Ty.Verb { Ty.this_ = Some _; is_mut = true; _ } ->
          write_subject env w args taints (whole (passed env (List.tl tys) (List.tl taints)))
      | _ -> ());
      let r = whole (Taint.union fn (passed env tys taints)) in
      Taint.union (store env e.T.Expr.ty r) (opt_handler env w handler)
  | T.Expr.Op { left; right; handler; impl; swapped; _ } ->
      let l = expr env w left and r = expr env w right in
      let args = if swapped then [ r; l ] else [ l; r ] in
      let res =
        match summary_of w impl with
        | Some s -> substitute (Array.of_list args) s.result
        | None -> whole (Taint.union l r)
      in
      Taint.union (store env e.T.Expr.ty res) (opt_handler env w handler)
  | T.Expr.Flip { value; impl; handler } ->
      let v = expr env w value in
      let res = one w impl v in
      Taint.union (store env e.T.Expr.ty res) (opt_handler env w handler)
  | T.Expr.Coerce { ctor; value } ->
      let v = expr env w value in
      let res = one w ctor v in
      store env e.T.Expr.ty res
  (* The constructor converts each entry at the end of [path], as the
     literal holds it, one element step per level. *)
  | T.Expr.Coerce_elements { ctor; path; value } ->
      let v = expr env w value in
      let steps = List.map (fun _ -> Elem) path in
      let res = one w ctor (navigate v steps) in
      store env e.T.Expr.ty (under steps res)
  | T.Expr.Lambda l -> lambda env w e l

(* A call with one argument. *)
and one w callee v =
  match summary_of w callee with Some s -> substitute [| v |] s.result | None -> whole v

(* A subscript names a place, so the value it yields is read in place, not
   stored: the value's taint stays whole unless the value is a copy. *)
and store_or_place env (e : T.Expr.t) r = if carries env e.T.Expr.ty then r else Taint.empty

and args_of env w (call : T.Expr.t) args =
  let often = Repeats.often w.multi call in
  List.mapi
    (fun i a -> arg env w ~often:(Option.value ~default:true (List.nth_opt often i)) a)
    args

and arg env w ~often = function
  | T.Arg.Value e -> expr env w e
  | T.Arg.Block b when not often ->
      block env w b;
      Taint.empty
  | T.Arg.Block b ->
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
        block env w b;
        Hashtbl.iter
          (fun id old -> Hashtbl.replace w.taints id (Taint.union old (taint_by_id w id)))
          before;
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
      if !(w.report) then ignore (once ());
      Taint.empty

and call env w (e : T.Expr.t) (callee : T.Verb_ref.t) taints args =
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
     write_subject env w args taints into);
  store env e.T.Expr.ty res

(* The arguments' taints as a `mut` method's summary may store them in `this`:
   the subject's whole, and every other argument's only when its parameter's
   type can hold a reference, since a value stored is a copy (memory.md
   §2.10). Every instance of a generic shares one summary, so a summary
   records what any instance stores: `push` on a `ListRef<&Jar>` stores its
   argument's reference, and the same summary applies to `push` on a
   `ListRef<Jar>`, whose argument holds none. *)
and stored env tys taints =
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
and passed env tys taints =
  let rec go tys taints =
    match (tys, taints) with
    | ty :: tys, t :: taints -> Taint.union (store env ty t) (go tys taints)
    | [], t :: taints -> Taint.union t (go [] taints)
    | _, [] -> Taint.empty
  in
  go tys taints

(* A `!` call writes its subject: the subject may not reach a read-only reference,
   and the taint the call stores in the subject is recorded there. *)
and write_subject env w args taints into =
  match (args, taints) with
  | T.Arg.Value subject :: _, own :: _ ->
      check_subject env w subject own;
      (match place subject with Some (l, p) -> add w l p into | None -> ())
  | _ -> ()

(* effects.md §4.4: a `!` call is an error when its subject reaches a reference
   derived from a read-only binding. *)
and check_subject env w (subject : T.Expr.t) own =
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

and opt_handler env w = function Some h -> handler_value env w h | None -> Taint.empty

and handler_value env w (h : T.Handler.t) =
  List.iter (fun (b : T.Local.t) -> Hashtbl.replace w.taints b.T.Local.id Taint.empty) (Bindings.handler h);
  resolving env w h.T.Handler.body

(* A `return` in a match arm gives the arm's value, not the verb's
   (docs/design/semantics.md §9). *)
and arm_value env w b =
  let verb = w.returned in
  w.returned <- Taint.empty;
  block env w b;
  let arm = w.returned in
  w.returned <- verb;
  arm

and resolving env w b =
  w.resolved <- Taint.empty :: w.resolved;
  block env w b;
  match w.resolved with
  | r :: rest ->
      w.resolved <- rest;
      r
  | [] -> Taint.empty

and lambda env w (e : T.Expr.t) (l : T.Lambda.t) =
  (* A lambda captures nothing (concurrency.md §5.2): its body sees only its
     own parameters, which are all read-only except a `mut` lambda's
     `this`. *)
  let writable_this =
    match e.T.Expr.ty with Ty.Verb { Ty.this_ = Some _; is_mut = true; _ } -> true | _ -> false
  in
  let inner =
    { w with taints = Hashtbl.create 16; returned = Taint.empty; resolved = [] }
  in
  List.iter
    (fun (q : T.Parameter.t) ->
      let p = q.T.Parameter.local in
      let read_only = not (q.T.Parameter.subject && writable_this) in
      Hashtbl.replace w.origins p.T.Local.id { name = p.T.Local.name; read_only };
      Hashtbl.replace inner.taints p.T.Local.id (Taint.singleton (elem p.T.Local.id [] [])))
    (Bindings.lambda_params e l);
  block env inner l.T.Lambda.body;
  Taint.empty

(* A block argument's binder is read-only, as a parameter is, and so is
   every reference taken from it (control-flow.md §2.5). *)
and block env w (b : T.Block.t) =
  List.iter
    (fun (p : T.Local.t) ->
      Hashtbl.replace w.origins p.T.Local.id { name = p.T.Local.name; read_only = true };
      Hashtbl.replace w.taints p.T.Local.id (Taint.singleton (elem p.T.Local.id [] [])))
    (Bindings.block b);
  List.iter (stat env w) b.T.Block.stats

and stat env w (s : T.Stat.t) =
  match s.T.Stat.node with
  | T.Stat.Expr e | T.Stat.Spawn e | T.Stat.Abort e -> ignore (expr env w e)
  | T.Stat.Let { local; value } ->
      Hashtbl.replace w.taints local.T.Local.id (store env local.T.Local.ty (expr env w value))
  | T.Stat.Assign { target; value } -> (
      let v = store env target.T.Expr.ty (expr env w value) in
      match place target with
      | Some (l, []) when not (direct w l) -> Hashtbl.replace w.taints l.T.Local.id v
      (* A store through a reference is rejected whatever the reference was taken
         from (lifetimes.md §1.1, [References]), so only a `!` call is left for
         this rule. *)
      | Some (l, p) -> add w l p v
      | None -> ignore (expr env w target))
  | T.Stat.Return e -> w.returned <- Taint.union w.returned (store env e.T.Expr.ty (expr env w e))
  | T.Stat.Resolve e -> (
      let v = expr env w e in
      match w.resolved with r :: rest -> w.resolved <- Taint.union r v :: rest | [] -> ())

(* ---------------------------------------------------------------------- *)
(* Verbs                                                                  *)
(* ---------------------------------------------------------------------- *)

(* A summary counts a body's parameters in order, as a call's arguments that
   pass a value line up with them (Call.passed). A value has no parameters
   and no summary: [decl] and [signature] are a verb's or a subscript's. *)
type body = { decl : int option; signature : S.t option; params : T.Parameter.t list; run : walk -> unit }

let walk_body summaries multi ~report (b : body) =
  let w =
    {
      report = ref report;
      summaries;
      multi;
      taints = Hashtbl.create 32;
      origins = Hashtbl.create 8;
      returned = Taint.empty;
      resolved = [];
    }
  in
  let writable_this =
    match b.signature with Some sg -> sg.S.is_mut && S.is_method sg | None -> false
  in
  List.iter
    (fun (q : T.Parameter.t) ->
      let p = q.T.Parameter.local in
      let read_only = not (q.T.Parameter.subject && writable_this) in
      Hashtbl.replace w.origins p.T.Local.id { name = p.T.Local.name; read_only };
      Hashtbl.replace w.taints p.T.Local.id (Taint.singleton (elem p.T.Local.id [] [])))
    b.params;
  b.run w;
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
        Taint.remove (elem 0 [] []) (to_index (taint_of w this.T.Parameter.local))
    | _ -> Taint.empty
  in
  Option.iter (fun d -> Fixpoint.add w.summaries d { result = to_index w.returned; into_this }) b.decl

(* Every body: a verb's, a subscript's, and each value of a constant, an
   enum map or a default, so the lambdas in a value are checked too. *)
let bodies env (p : T.Program.t) =
  List.concat_map
    (fun (b : Bodies.t) ->
      let decl = Some b.Bodies.decl and signature = Bodies.signature b and params = Bodies.params b in
      let within f = Bodies.within env b f in
      match b.Bodies.form with
      | Bodies.Verb { body; _ } -> [ { decl; signature; params; run = (fun w -> within (fun () -> block env w body)) } ]
      (* A subscript hands back the place its body names, read in place: its
         whole taint (functions.md §2.9). *)
      | Bodies.Subscript { place; _ } ->
          [
            {
              decl;
              signature;
              params;
              run = (fun w -> within (fun () -> w.returned <- Taint.union w.returned (expr env w place)));
            };
          ]
      | Bodies.Constant _ | Bodies.Enum_map _ | Bodies.Default _ ->
          List.map
            (fun v -> { decl = None; signature = None; params = []; run = (fun w -> ignore (expr env w v)) })
            (Bodies.values b))
    (Bodies.all p)

let run env ~multi (p : T.Program.t) =
  let summaries = summaries () in
  let bodies = bodies env p in
  (* Every body's summary starts empty, so a callee not yet walked is not
     mistaken for a callee that has no body to walk. *)
  List.iter (fun (b : body) -> Option.iter (Fixpoint.start summaries) b.decl) bodies;
  Fixpoint.settle summaries bodies (walk_body summaries multi)
