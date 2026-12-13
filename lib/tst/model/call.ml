(* The view of one call that every analysis and lowering reads: each
   argument with the parameter it fills, that parameter's type at the call's
   instance, and the argument's role (docs/design/semantics.md §6). The
   checker places every argument when it resolves the overload
   (Overloads.try_candidate) and records the signature it resolved to on the
   call's [Verb_ref], so this module only reads what the checker decided and
   never looks a callee up again.

   Two rules are stated here and nowhere else:

   - A call's arguments fill its signature's parameters one to one, in
     order. An argument at a parameter that binds a type or a number
     (generics.md §5.3) [Picks] the instance and passes no value; [passed]
     drops it, and a body has no local for it (Nodes.Parameter). The checker
     builds every call this way, the arguments it supplies included
     (Supplied), so a call whose counts differ is a bug in the compiler.
   - The subject of a call is the argument at position 0 of a method or a
     subscript, and a function value's `this` ([is_subject]). A subject is
     never converted (types.md §4.6). *)

module T = Nodes
module S = Signature

type role =
  | Subject
  (* A value or a block, at a parameter that receives it. *)
  | Value
  (* A type or a number at a parameter that binds it: it picks the instance
     and passes nothing. *)
  | Picks

type pass = {
  (* The parameter's position among the signature's parameters, which a
     body's [Nodes.Parameter.index] names too. *)
  index : int;
  param : S.param;
  (* [param]'s type with the call's instance substituted. *)
  ty : Ty.t;
  arg : T.Arg.t;
  role : role;
}

let is_subject (s : S.t) i = i = 0 && S.is_method s

let role (s : S.t) i (p : S.param) =
  if Option.is_some p.S.binds then Picks else if is_subject s i then Subject else Value

let instance (r : T.Verb_ref.t) = List.map (fun ((p : Ty.param), a) -> (p.Ty.id, a)) r.T.Verb_ref.instance

let mismatch name params args =
  Diagnostic.bug
    (Printf.sprintf "a call to %s gives %d arguments for %d parameters" name (List.length args) (List.length params))

(* The type of each of [r]'s parameters at [r]'s instance, in order: what a
   field constructor's entries are passed to, the omitted entries included. *)
let param_types (r : T.Verb_ref.t) =
  let subst = instance r in
  List.map (fun (p : S.param) -> Ty.subst subst p.S.ty) r.T.Verb_ref.signature.S.params

(* A call of the verb [r] names, with [args] in parameter order. *)
let of_ref (r : T.Verb_ref.t) (args : T.Arg.t list) =
  let s = r.T.Verb_ref.signature in
  if List.length args <> List.length s.S.params then mismatch s.S.name s.S.params args;
  let subst = instance r in
  List.mapi
    (fun index ((p : S.param), arg) -> { index; param = p; ty = Ty.subst subst p.S.ty; arg; role = role s index p })
    (List.combine s.S.params args)

(* A call of a function value of type [v]: its subject first, as the checker
   placed it (Function_calls.call_value). A function value binds no type. *)
let of_value (v : Ty.verb) (args : T.Arg.t list) =
  let tys = Option.to_list v.Ty.this_ @ v.Ty.params in
  if List.length args <> List.length tys then mismatch "a function value" tys args;
  List.mapi
    (fun index (ty, arg) ->
      let role = if index = 0 && Option.is_some v.Ty.this_ then Subject else Value in
      { index; param = S.param (string_of_int index) ty; ty; arg; role })
    (List.combine tys args)

let value (e : T.Expr.t) = T.Arg.Value e

(* The view of a call node: [None] for a node that calls nothing, and for a
   call through a value whose type failed to check. An operator's operands
   are in parameter order, which a swapped operator reverses
   (Operator_calls.operator). A subscript's target is its subject. A field
   constructor gives one pass for each entry written, in written order, at
   the parameter its slot names; an entry left out is filled by its default
   and has none. *)
let of_expr (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee = r; args; _ } | T.Expr.Construct { ctor = r; args; _ } -> Some (of_ref r args)
  | T.Expr.Call_value { callee; args; _ } -> (
      (* Default: a call through a value whose type is not a verb failed to check, and has no
         passes. *)
      match Ty.strip_mode callee.T.Expr.ty with Ty.Verb v -> Some (of_value v args) | _ -> None)
  | T.Expr.Op { impl; left; right; swapped; _ } ->
      Some (of_ref impl (List.map value (if swapped then [ right; left ] else [ left; right ])))
  | T.Expr.Flip { impl; value = v; _ } -> Some (of_ref impl [ value v ])
  | T.Expr.Subscript { target; impl; args } -> Some (of_ref impl (List.map value (target :: args)))
  | T.Expr.Coerce { ctor; value = v } | T.Expr.Coerce_elements { ctor; value = v; _ } -> Some (of_ref ctor [ value v ])
  | T.Expr.Construct_fields { ctor; fields; _ } ->
      let s = ctor.T.Verb_ref.signature in
      let subst = instance ctor in
      Some
        (List.map
           (fun (f : T.Field_value.t) ->
             let index = f.T.Field_value.slot in
             let p = List.nth s.S.params index in
             { index; param = p; ty = Ty.subst subst p.S.ty; arg = value f.T.Field_value.value; role = role s index p })
           fields)
  | T.Expr.Integer_lit _ | T.Expr.Decimal_lit _ | T.Expr.Text_lit _ | T.Expr.Bool_lit _ | T.Expr.Array_lit _
  | T.Expr.Map_lit _ | T.Expr.Var _ | T.Expr.Type_arg _ | T.Expr.Enum_member _ | T.Expr.Case _ | T.Expr.Field _
  | T.Expr.Case_read _ | T.Expr.Map_read _ | T.Expr.Init _ | T.Expr.Spawn _ | T.Expr.Comptime _ | T.Expr.Match _
  | T.Expr.Lambda _ | T.Expr.Foreign_global _ | T.Expr.Invalid ->
      None

(* The arguments that pass a value or a block: every one but those that pick
   the instance. They line up with the callee body's parameters. *)
let passed passes = List.filter (fun p -> p.role <> Picks) passes

(* A type a verb takes no function for: a block it runs, or a literal it
   embeds (docs/design/lowering.md low-L11). *)
(* Default: only a concept type takes no function; every other type, a new one included, does. *)
let is_concept ty = match ty with Ty.Concept _ -> true | _ -> false

(* Whether a call passes a block to a parameter that takes one, at the
   call's instance. *)
let takes_block passes =
  (* Default: only a block concept marks a block parameter; any other type, a new one included,
     takes a value. *)
  List.exists (fun p -> p.role <> Picks && match p.ty with Ty.Concept (Ty.Block _) -> true | _ -> false) passes

(* Whether a verb whose parameters that take a value have the types [tys], at
   one instance, has no function of its own and is written out at each call
   instead (docs/design/lowering.md low-L11): one of them is a concept type,
   written so or filled in by the instance. Lowering asks this of a body's
   parameters, and [expands] of a signature. *)
let expands_with tys = List.exists is_concept tys

(* [expands_with] for the signature [s] at the instance [subst]. A parameter
   that binds a type or a number passes nothing, though its own type is the
   concept `@concepts$Type` or `@concepts$Int`. *)
let expands (s : S.t) subst =
  expands_with
    (List.filter_map
       (fun (p : S.param) -> if Option.is_none p.S.binds then Some (Ty.subst subst p.S.ty) else None)
       s.S.params)

(* A reference to an intrinsic for a call that lowering writes itself, such
   as a `push` onto a list it builds, recording the overload lowered as
   [lowering] for which [where] holds (Intrinsics.signature). *)
let intrinsic_ref ?name ~where lowering =
  let s = Intrinsics.signature ~where lowering in
  { T.Verb_ref.owner = s.S.owner; name = Option.value ~default:s.S.name name; signature = s; instance = [] }

(* The first parameter's type of [s], with its arguments, for choosing an
   intrinsic overload by the type it takes. *)
let takes (s : S.t) = match s.S.params with p :: _ -> Some (Ty.strip_mode p.S.ty) | [] -> None
