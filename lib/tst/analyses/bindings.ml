(* The binding table: every local of every body, with the construct that
   binds it (docs/design/semantics.md §9). The rules for which locals a
   construct binds live only in this module, so every analysis and lowering
   read the same binders:

   - a verb's or a subscript's parameter, an instance's included, binds the
     local its [T.Parameter.t] names, the subject first;
   - a lambda's parameters bind its [params], the subject first when the
     lambda's type has one ([lambda_params]);
   - a block argument binds its `(name);` ([block]);
   - a handler binds the value the call aborted with ([handler]);
   - a match arm's pattern binds the payload of the scrutinee at the
     pattern's position ([arm]);
   - a `let` binds its local after its value runs.

   [of_program] builds the table once per program from [Bodies.all]. Each
   local's id is unique in the program, so the locals of two bodies never
   collide. *)

module T = Nodes

type kind =
  (* A verb's or a subscript's parameter, at its index in the signature. *)
  | Param of { index : int; subject : bool }
  | Lambda_param of { index : int; subject : bool }
  | Block_binder
  | Handler_binder
  | Pattern_binder
  | Let

(* How a local holds its value, from its declared type: a `^T` local owns a
   roaming value, a `&T` local is a reference, and any other local is
   bare. *)
type mode = Bare | Roaming | Reference

let mode (l : T.Local.t) =
  match l.T.Local.ty with
  | Ty.Roaming _ -> Roaming
  | Ty.Reference _ -> Reference
  | Ty.Named _ | Ty.Intrinsic _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> Bare

type row = {
  local : T.Local.t;
  kind : kind;
  (* The declaration of the body the local belongs to (Bodies.t.decl). *)
  body : int;
}

type t = (int, row) Hashtbl.t

let kind (t : t) (l : T.Local.t) = Option.map (fun r -> r.kind) (Hashtbl.find_opt t l.T.Local.id)

(* Whether [l] is the subject of a verb, a subscript or a lambda. *)
let is_subject t l =
  match kind t l with Some (Param { subject; _ } | Lambda_param { subject; _ }) -> subject | _ -> false

(* Whether [l] holds a value its caller lends: a parameter other than the
   subject, or a block argument's binder, which holds the value its callee
   passes as a parameter holds its argument (control-flow.md §2.5). *)
let is_lent t l =
  match kind t l with
  | Some (Param { subject = false; _ } | Lambda_param { subject = false; _ } | Block_binder) -> true
  | _ -> false

(* ---------------------------------------------------------------------- *)
(* The locals each construct binds                                        *)
(* ---------------------------------------------------------------------- *)

(* A block argument's binder. *)
let block (b : T.Block.t) = Option.to_list b.T.Block.binder

(* A handler's binder. *)
let handler (h : T.Handler.t) = Option.to_list h.T.Handler.binder

(* An arm's binders, each with the position of the pattern, and so of the
   scrutinee, whose payload it binds. *)
let arm_positions (a : T.Arm.t) =
  List.concat
    (List.mapi
       (fun i (p : T.Pattern.t) -> match p.T.Pattern.binder with Some b -> [ (i, b) ] | None -> [])
       a.T.Arm.patterns)

let arm a = List.map snd (arm_positions a)

(* Whether the lambda [e] takes a subject: its type is a method's. *)
let lambda_has_subject (e : T.Expr.t) =
  (* Default: only a verb type has a subject; a lambda whose type is any other, an error included,
     takes none. *)
  match e.T.Expr.ty with Ty.Verb v -> Option.is_some v.Ty.this_ | _ -> false

(* A lambda's parameters in the shape of a verb's: each local at its index,
   with the first parameter the subject when the lambda has one. *)
let lambda_params (e : T.Expr.t) (l : T.Lambda.t) =
  let subject = lambda_has_subject e in
  List.mapi
    (fun index (local : T.Local.t) ->
      {
        T.Parameter.param = Signature.param local.T.Local.name local.T.Local.ty;
        index;
        local;
        subject = subject && index = 0;
      })
    l.T.Lambda.params

(* The handler an expression gives its call, its match or its case read. *)
let handler_of = Traverse.handler

(* The locals an expression's own node binds: a lambda's parameters, each
   arm's binders, its handler's binder and each block argument's binder. *)
let bound_by (e : T.Expr.t) =
  (match e.T.Expr.node with
  | T.Expr.Lambda l -> l.T.Lambda.params
  | T.Expr.Match m -> List.concat_map arm m.T.Match.arms
  (* Default: only a lambda and a match bind locals of their own; any other node, a new one
     included, binds only what its handler binds. *)
  | _ -> [])
  @ Option.fold ~none:[] ~some:handler (handler_of e)
  @ List.concat_map (function Traverse.Block b -> block b | _ -> []) (Traverse.parts e)

(* ---------------------------------------------------------------------- *)
(* The table                                                              *)
(* ---------------------------------------------------------------------- *)

let of_program (p : T.Program.t) : t =
  let block_binders = block in
  let t = Hashtbl.create 256 in
  let add body kind (l : T.Local.t) = Hashtbl.replace t l.T.Local.id { local = l; kind; body } in
  let param body kind_of (q : T.Parameter.t) =
    add body (kind_of q.T.Parameter.index q.T.Parameter.subject) q.T.Parameter.local
  in
  let rec block body (b : T.Block.t) =
    List.iter (add body Block_binder) (block_binders b);
    List.iter
      (fun (s : T.Stat.t) ->
        List.iter (expr body) (Traverse.stat_exprs s);
        match s.T.Stat.node with
        | T.Stat.Let { local; _ } -> add body Let local
        | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Assign _ | T.Stat.Abort _ | T.Stat.Return _
        | T.Stat.Resolve _ ->
            ())
      b.T.Block.stats
  and expr body (e : T.Expr.t) =
    (match e.T.Expr.node with
    | T.Expr.Match m -> List.iter (fun a -> List.iter (add body Pattern_binder) (arm a)) m.T.Match.arms
    | T.Expr.Lambda l ->
        List.iter
          (param body (fun index subject -> Lambda_param { index; subject }))
          (lambda_params e l)
    (* Default: only a match and a lambda bind locals here; any other node, a new one included,
       binds only its handler's binders. *)
    | _ -> ());
    Option.iter (fun h -> List.iter (add body Handler_binder) (handler h)) (handler_of e);
    List.iter
      (function
        | Traverse.Same x -> expr body x
        | Traverse.Arm b | Traverse.Handler b | Traverse.Block b | Traverse.Lambda b -> block body b)
      (Traverse.parts e)
  in
  List.iter
    (fun (b : Bodies.t) ->
      let body = b.Bodies.decl in
      List.iter (param body (fun index subject -> Param { index; subject })) (Bodies.params b);
      Bodies.walk ~block:(block body) ~value:(expr body) b)
    (Bodies.all p);
  t
