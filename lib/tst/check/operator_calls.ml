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

let operator env ~flow ctx span (op : N.Operator.t) left right ~swapped handle =
  let left = expr env ctx left in
  let right = expr env ctx right in
  let token = Intrinsics.operator_token op.N.Operator.node in
  let passed = if swapped then [ right; left ] else [ left; right ] in
  let actuals =
    List.map (fun (e : T.Expr.t) -> { arg = T.Arg.Value e; aty = e.T.Expr.ty; aspan = e.T.Expr.span; subject = false }) passed
  in
  (* The operator's node, with its operands back in the order written. *)
  let op_node impl args handler =
    match List.filter_map arg_expr args with
    | [ a; b ] ->
        let left, right = if swapped then (b, a) else (a, b) in
        T.Expr.Op { op = op.N.Operator.node; impl; left; right; swapped; handler }
    | _ -> T.Expr.Invalid
  in
  let homes = List.filter_map (fun (e : T.Expr.t) -> Verb_signatures.home e.T.Expr.ty) passed in
  let cands =
    Verbs.operators env.verbs op.N.Operator.node |> List.rev
    |> List.filter (fun (s : S.t) -> List.mem s.home homes)
  in
  (* An operator on a veiled operand resolves in each instance (generics.md
     §3.8); here it resolves only to a candidate generic over the
     parameter, such as one on `Box<T>`. *)
  if any_failed actuals || (cands = [] && any_veiled actuals) then (skip_handler env ctx handle; (invalid span, None))
  else
    if cands = [] then begin
      error env span
        (Printf.sprintf "no operator %s is declared for %s in the home package of either operand"
           (quote token) (describe_args actuals));
      skip_handler env ctx handle;
      (invalid span, None)
    end
    else
      match
        report_resolution env ~veiled:(any_veiled actuals) ~slots_for:(positional actuals) ~span
          ~what:(Printf.sprintf "operator %s" (quote token))
          ~args:(describe_args actuals) (resolve ~coerce:false env cands (positional actuals)) cands
      with
      | None ->
          skip_handler env ctx handle;
          (invalid span, None)
      | Some o -> finish_call env ~flow ctx ~at:op.N.Operator.span ~span ~what:(quote token) o handle op_node

let flip_call env ~flow ctx span value handle =
  let actual = { arg = T.Arg.Value value; aty = value.T.Expr.ty; aspan = value.T.Expr.span; subject = false } in
  let homes = Option.to_list (Verb_signatures.home value.T.Expr.ty) in
  let cands = List.filter (fun (s : S.t) -> List.mem s.home homes) (Verbs.flips env.verbs) in
  if any_failed [ actual ] || (cands = [] && any_veiled [ actual ]) then (skip_handler env ctx handle; (invalid span, None))
  else
    if cands = [] then begin
      error env span
        (Printf.sprintf "no operator `~` is declared for %s in its home package"
           (quote (Ty.to_string value.T.Expr.ty)));
      skip_handler env ctx handle;
      (invalid span, None)
    end
    else
      match
        report_resolution env ~veiled:(any_veiled [ actual ]) ~slots_for:(positional [ actual ])
          ~span ~what:"operator `~`" ~args:(describe_args [ actual ])
          (resolve ~coerce:false env cands (positional [ actual ])) cands
      with
      | None ->
          skip_handler env ctx handle;
          (invalid span, None)
      | Some o ->
          finish_call env ~flow ctx ~span ~what:"`~`" o handle (fun impl args handler ->
              match List.filter_map arg_expr args with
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
    | _ ->
        T.Expr.Call
          {
            callee =
              {
                T.Verb_ref.owner = S.Intrinsic Intrinsics.negate_literal;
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
  | Ty.Concept ((Ty.Integer_lit | Ty.Decimal_lit) as c), None -> (negated_literal span c value, None)
  | _ -> flip_call env ~flow ctx span value handle
