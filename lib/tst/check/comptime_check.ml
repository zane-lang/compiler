(* The checks of a call marked `comptime` (effects.md §5.6) that the tree
   settles, made by [Calls.comptime] on the call it typed. The locals the
   call names are checked once the verb's whole body is typed
   (Comptime_locals), and the evaluator checks the call's writes when it
   evaluates the call (docs/design/comptime.md). *)

open Env
module T = Nodes

(* The result is built into the program as a constant, so it is a value
   type: no reference, capability or handle crosses into the program
   (memory.md §2.10). A type that still names a parameter is checked in each
   instance instead. *)
let result env span (t : Ty.t) =
  if (not (Ty.contains_error t)) && Ty.free_params t = [] && not (Type_decls.is_value env t) then
    error env span
      (Printf.sprintf
         "a `comptime` call's result is built into the program, so it must be a value type, and \
          %s is not"
         (quote (Ty.to_string t)))

(* Whether a value of [t] reaches a capability: is one, or holds an `&` to
   one through the fields or elements it owns at any depth. *)
let reaches_capability env (t : Ty.t) =
  let seen = Hashtbl.create 8 in
  let rec walk (t : Ty.t) =
    Type_decls.is_capability env t
    ||
    match t with
    | Ty.Reference _ | Ty.Roaming _ | Ty.Intrinsic _ -> List.exists walk (Ty.children t)
    | Ty.Named (tid, args) when not (Hashtbl.mem seen t) -> (
        Hashtbl.add seen t ();
        match Type_decls.type_info_of_id env tid with
        | Some ({ definition = Some (Struct fs | Variant fs); _ } as info) ->
            List.exists (fun (_, ft) -> walk (Ty.instantiate info.params args ft)) fs
        | Some ({ definition = Some (Distinct u); _ } as info) ->
            walk (Ty.instantiate info.params args u)
        | _ -> false)
    (* An instance already examined. *)
    | Ty.Named _ -> false
    (* A function value captures nothing, and a concept type is never
       storage (syntax.md §2.8), so neither holds a capability. *)
    | Ty.Verb _ | Ty.Concept _ -> false
    | Ty.Param _ | Ty.Veiled _ | Ty.Error -> false
  in
  walk t

(* The values a call in an expression is given: its arguments, an
   operator's operands, a subscript's target and indices, and the value an
   implicit constructor converts. *)
let given (x : T.Expr.t) =
  match x.T.Expr.node with
  | T.Expr.Call { args; _ } | T.Expr.Call_value { args; _ } | T.Expr.Construct { args; _ } ->
      List.filter_map (function T.Arg.Value v -> Some v | T.Arg.Block _ -> None) args
  | T.Expr.Construct_fields { fields; _ } ->
      List.map (fun (f : T.Field_value.t) -> f.T.Field_value.value) fields
  | T.Expr.Op { left; right; _ } -> [ left; right ]
  | T.Expr.Flip { value; _ } -> [ value ]
  | T.Expr.Subscript { target; args; _ } -> target :: args
  | T.Expr.Coerce { value; _ } | T.Expr.Coerce_elements { value; _ } -> [ value ]
  | _ -> []

(* Each value that reaches a capability and that a call in [x], other than a
   marked call, is given, in written order. Such a call may read
   capability-backed state, and a lambda anywhere in [x] may run while [x]
   is computed, so its body counts. *)
let reading env (x : T.Expr.t) =
  let found = ref [] in
  let rec argument (x : T.Expr.t) =
    match x.T.Expr.node with
    | T.Expr.Comptime _ -> ()
    | _ ->
        let reaching (v : T.Expr.t) = reaches_capability env v.T.Expr.ty in
        Option.iter (fun v -> found := v :: !found) (List.find_opt reaching (given x));
        List.iter
          (function
            | Traverse.Same e -> argument e
            | Traverse.Arm b | Traverse.Handler b | Traverse.Block b | Traverse.Lambda b ->
                List.iter (fun s -> List.iter argument (Traverse.stat_exprs s)) b.T.Block.stats)
          (Traverse.parts x)
  in
  argument x;
  List.rev !found

(* A read of capability-backed state is made only inside the marked call:
   one made while its arguments are computed is a compile-time error
   (effects.md §5.6). A read takes a capability, so no call in an argument
   may be given a value that reaches one. A capability given to the marked
   call itself, or to another marked call, is read inside that call. A
   lambda given to the marked call runs inside it; a lambda anywhere else in
   the arguments may run while they are computed, so its body is held to
   the same rule. *)
let no_reads env (e : T.Expr.t) =
  List.iter
    (fun (v : T.Expr.t) ->
      match v.T.Expr.node with
      | T.Expr.Lambda _ -> ()
      | _ ->
          List.iter
            (fun (v : T.Expr.t) ->
              error env v.T.Expr.span
                (Printf.sprintf
                   "a `comptime` call's arguments pass %s, which reaches a capability, to a call that is \
                    not marked; capability-backed state is read only inside a marked call, so mark this \
                    call `comptime` too or pass the capability to the marked call itself"
                   (quote (Ty.to_string v.T.Expr.ty))))
            (reading env v))
    (given e)

(* The marked expression, handlers included, is one constant (effects.md
   §5.6), so nothing in it leaves the verb it is in: no `abort`, and no
   `return` but an arm's, which gives the arm's value (adt.md §5.1). A
   handler finishes with `resolve`. A lambda's body is its own. *)
let stays env (e : T.Expr.t) =
  let rec expr ~arm (x : T.Expr.t) =
    List.iter
      (function
        | Traverse.Same x -> expr ~arm x
        | Traverse.Arm b -> block ~arm:true b
        | Traverse.Handler b | Traverse.Block b -> block ~arm b
        | Traverse.Lambda _ -> ())
      (Traverse.parts x)
  and block ~arm (b : T.Block.t) =
    List.iter
      (fun (s : T.Stat.t) ->
        (match s.T.Stat.node with
        | T.Stat.Abort _ ->
            error env s.T.Stat.span
              "a `comptime` call is evaluated whole at compile time, so nothing in it may abort the verb it \
               is in; finish its handler with `resolve`"
        | T.Stat.Return _ when not arm ->
            error env s.T.Stat.span
              "a `comptime` call is evaluated whole at compile time, so nothing in it may return from the \
               verb it is in; finish its handler with `resolve`"
        | _ -> ());
        List.iter (expr ~arm) (Traverse.stat_exprs s))
      b.T.Block.stats
  in
  expr ~arm:false e
