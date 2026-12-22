(* Pass 5: operators (operators.md §2.2) and flips, `~` included
   (operators.md §2.7). *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Overloads
open Walk
open Arguments
open Handlers
open Constructor_calls

(* What an operator call at [span] does with its outcome: it files what a
   generic body chose, and an instance runs it ([Chosen]). `@kinds$Equal`'s
   `==` is answered by the operator a comparison of the two values selects,
   so an instance resolves it again. *)
let settle env ctx ~form span ~required (o : outcome) =
  if not (Requirements.is_equal_requirement o.sig_) then Chosen.record env ctx ~form span ~required o.sig_;
  Chosen.settled env ctx ~form span o

let operator env ~flow ctx span (op : N.Operator.t) left right ~swapped handle =
  let left = expr env ctx left in
  let right = expr env ctx right in
  let token = Intrinsics.operator_token op.N.Operator.node in
  let passed = if swapped then [ right; left ] else [ left; right ] in
  let actuals = List.map value_actual passed in
  (* The operator's node, with its operands back in the order written. *)
  let op_node impl args handler =
    match List.filter_map (function T.Arg.Value e -> Some e | T.Arg.Block _ -> None) args with
    | [ a; b ] ->
        let left, right = if swapped then (b, a) else (a, b) in
        T.Expr.Op { op = op.N.Operator.node; impl; left; right; swapped; handler }
    | _ -> T.Expr.Invalid
  in
  let homes = List.filter_map (fun (e : T.Expr.t) -> Verb_signatures.home e.T.Expr.ty) passed in
  (* An operator on a veiled operand is one the kind of its type requires
     (generics.md §3.8), or one generic over the parameter, such as one on
     `Box[T]`, which an operand of another type brings. *)
  let veiled = Requirements.veiled_params (List.map (fun (e : T.Expr.t) -> e.T.Expr.ty) passed) in
  let required =
    List.concat_map
      (fun p -> Requirements.through env p ~wanted:(fun s -> s.S.kind = S.Operator && s.S.name = token))
      veiled
  in
  (* `==` over two literals of one concept type, which has no home
     package: the compiler's own (operators.md §2.7). *)
  let literal_equal =
    match (op.N.Operator.node, passed) with
    | N.Operator.Eq, [ l; r ] ->
        List.filter_map
          (fun (c, s) -> if Ty.same l.T.Expr.ty (Ty.Concept c) && Ty.same r.T.Expr.ty (Ty.Concept c) then Some s else None)
          Intrinsics.equal_signatures
    (* Default: the compiler declares no other operator over concept types. *)
    | _ -> []
  in
  let cands =
    (Verbs.operators (Env.verbs env) op.N.Operator.node |> List.rev
    |> List.filter (fun (s : S.t) -> List.mem s.home homes))
    @ required @ literal_equal
    |> Chosen.candidates env ctx ~form:Operation span
  in
  let missing () =
    match veiled with
    | p :: _ -> Veiled.unrequired env span ~form:"operator" ~name:(quote token) p
    | [] ->
          error env span
            (Printf.sprintf "no operator %s is declared for %s in the home package of either operand"
               (quote token) (describe_args actuals))
  in
  let e =
    Call_sites.(
      call env ~flow ctx ~at:op.N.Operator.span ~missing ~settle:(settle env ctx ~form:Operation span ~required) (site Operator ~callee:(quote token) ~span ~handle actuals)
        [ cands ])
      op_node
  in
  (* `a == b` over a type parameter of a kind that carries `@kinds$Equal` gives
     `@primitives$Bool` (generics.md §3.3). A generic body applies `@kinds$Equal`'s
     requirement and files the operator; each instance applies the
     argument's own `==`, whose result, when it is another type, is
     converted through its implicit constructor. *)
  let equals = (Env.instances env).equal_operators in
  match e.T.Expr.node with
  (* The compiler's `==` over two literals is a call lowering folds, and
     `~` negates it as it does `@kinds$Equal`'s. *)
  | T.Expr.Op { impl; left; right; handler; _ } when List.exists (fun s -> s == impl.T.Verb_ref.signature) literal_equal ->
      Hashtbl.replace equals span ();
      { e with T.Expr.node = T.Expr.Call { callee = impl; args = [ T.Arg.Value left; T.Arg.Value right ]; handler } }
  | T.Expr.Op { impl; _ } when Requirements.is_equal_requirement impl.T.Verb_ref.signature ->
      Hashtbl.replace equals span ();
      e
  | T.Expr.Op _ when Hashtbl.mem equals span && not (Ty.same e.T.Expr.ty Ty.bool_primitive) -> (
      match implicit_constructors env ~src:e.T.Expr.ty ~dst:Ty.bool_primitive with
      | [ ((s, subst) as found) ] ->
          ignore (Instances.request env s subst span);
          coerce_value e found
      (* Default: a match of the requirement converts by exactly one constructor (Requirements). *)
      | _ -> e)
  (* Default: any other operator gives its own result. *)
  | _ -> e

let flip_call env ~flow ctx span value handle =
  let actual = value_actual value in
  let homes = Option.to_list (Verb_signatures.home value.T.Expr.ty) in
  let veiled = Requirements.veiled_param value.T.Expr.ty in
  let required =
    match veiled with
    | Some p -> Requirements.through env p ~wanted:(fun s -> s.S.kind = S.Flip)
    | None -> []
  in
  (* `~` over `@primitives$Bool`, which has no home package: the
     compiler's own (operators.md §2.2). *)
  let provided = if Ty.same value.T.Expr.ty Ty.bool_primitive then [ Intrinsics.flip_bool ] else [] in
  let cands =
    List.filter (fun (s : S.t) -> List.mem s.home homes) (Verbs.flips (Env.verbs env)) @ required @ provided
    |> Chosen.candidates env ctx ~form:Flipped span
  in
  let missing () =
    match veiled with
    | Some p -> Veiled.unrequired env span ~form:"operator" ~name:"`~`" p
    | None ->
      error env span
        (Printf.sprintf "no operator `~` is declared for %s in its home package"
           (quote (Ty.to_string value.T.Expr.ty)))
  in
  Call_sites.(call env ~flow ctx ~missing ~settle:(settle env ctx ~form:Flipped span ~required) (site Flip ~callee:"`~`" ~span ~handle [ actual ]) [ cands ])
    (fun impl args handler ->
      match List.filter_map (function T.Arg.Value e -> Some e | T.Arg.Block _ -> None) args with
      (* The compiler's `~` is a call to `@operators$not`. *)
      | [ v ] when impl.T.Verb_ref.signature == Intrinsics.flip_bool ->
          T.Expr.Call { callee = impl; args = [ T.Arg.Value v ]; handler }
      | [ v ] -> T.Expr.Flip { impl; value = v; handler }
      | _ -> T.Expr.Invalid)

(* operators.md §2.7: `~` on a numeric literal is the literal of the
   opposite sign. *)
let negated_literal span concept (value : T.Expr.t) =
  let node =
    match value.T.Expr.node with
    | T.Expr.Integer_lit s -> T.Expr.Integer_lit (Intrinsics.negated_digits s)
    | T.Expr.Decimal_lit s -> T.Expr.Decimal_lit (Intrinsics.negated_digits s)
    | T.Expr.Var (T.Name_ref.Number_param { value = Ty.Known n; _ }) -> T.Expr.Integer_lit (string_of_int (-n))
    (* Default: only a literal or a known number parameter folds its sign; any other value, a new
       node included, calls the negation. *)
    | _ ->
        T.Expr.Call
          {
            callee =
              {
                T.Verb_ref.owner = Intrinsics.negate_signature.S.owner;
                name = "~";
                signature = Intrinsics.negate_signature;
                instance = [];
              };
            args = [ T.Arg.Value value ];
            handler = None;
          }
  in
  mk node (Ty.Concept concept) span

let flip env ~flow ctx span value handle =
  let value = expr env ctx value in
  match (value.T.Expr.ty, handle) with
  | Ty.Concept ((Ty.Integer_lit | Ty.Decimal_lit) as c), None -> negated_literal span c value
  (* Default: only an unhandled number literal is negated in place; any other value, a new type
     included, calls the flip verb. *)
  | _ -> flip_call env ~flow ctx span value handle
