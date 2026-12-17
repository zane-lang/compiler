(* Pass 5: a verb call sent to the kind of call it writes, and the two
   forms that wrap a call: `spawn` (concurrency.md §3.1) and `comptime`
   (effects.md §5.6). *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Arguments
open Function_calls
open Method_calls
open Constructor_calls
open Operator_calls

let rec verb_call env ~flow ctx (vc : N.Verb_call.t) : T.Expr.t =
  Overloads.with_call_blocks env (fun () -> verb_call_in env ~flow ctx vc)

and verb_call_in env ~flow ctx (vc : N.Verb_call.t) : T.Expr.t =
  let span = vc.N.Verb_call.span in
  match vc.N.Verb_call.node with
  | N.Verb_call.Call { callee; args; form; abort_handle } -> (
      let actuals = List.map (actual_of env ctx) args in
      match form with
      | N.Call_form.Function -> function_call env ~flow ctx span callee actuals abort_handle
      | N.Call_form.Method { is_mut } -> method_call env ~flow ctx span callee actuals ~is_mut abort_handle)
  | N.Verb_call.Constructor { name; args; abort_handle } -> constructor_call env ~flow ctx span name args abort_handle
  | N.Verb_call.Op { op; left; right; swapped; abort_handle } ->
      operator env ~flow ctx span op left right ~swapped abort_handle
  | N.Verb_call.Flip { value; abort_handle; derived } -> flip env ~flow ctx span ~derived value abort_handle

(* A spawned call and a call marked `comptime` both run apart from the block
   they are written in, so neither takes a block argument (concurrency.md
   §3.1, effects.md §5.6). The rule reads the call's view: a parameter that
   takes a block at the call's instance (Call.takes_block). [what] finishes
   the message. *)
let takes_no_block env span ~what (e : T.Expr.t) =
  match (e.T.Expr.node, Call.of_expr e) with
  | (T.Expr.Call { callee = r; _ } | T.Expr.Construct { ctor = r; _ } | T.Expr.Construct_fields { ctor = r; _ }), Some passes
    when Call.takes_block passes ->
      error env span
        (Printf.sprintf "%s takes a block, and %s" (quote r.T.Verb_ref.signature.S.name) what);
      false
  (* Default: any call that takes no block, or any other node, a new one included, passes this
     check. *)
  | _ -> true

(* concurrency.md §3.1, syntax.md §4.4. *)
let spawn env ctx (call : N.Verb_call.t) =
  let span = call.N.Verb_call.span in
  let e = verb_call env ~flow:false ctx call in
  (match e.T.Expr.node with
  | T.Expr.Invalid | T.Expr.Call_value _ -> ()
  | T.Expr.Call _ -> ignore (takes_no_block env span ~what:"a verb that takes a block cannot be spawned" e)
  (* Default: any other node, a new one included, is not a call that spawn can start, and is
     reported. *)
  | _ -> error env span "`spawn` starts a function or method call, and this is neither");
  mk (T.Expr.Spawn e) e.T.Expr.ty span

(* effects.md §5.6, syntax.md §4.10. What is known from the call is checked
   here: the call's form, its result's type, that no call in its arguments
   reads, and that nothing in it leaves the verb. The locals it names are
   checked once the whole body is typed (Comptime_locals), and the evaluator
   checks what the call may write when it evaluates the call
   (docs/design/comptime.md). *)
let comptime env ctx span (call : N.Verb_call.t) =
  let e = verb_call env ~flow:false ctx call in
  let checked =
    match (call.N.Verb_call.node, e.T.Expr.node) with
    | _, T.Expr.Invalid -> false
    (* Default: a `!` call is refused whatever node checking gave it, since a comptime call never
       writes a subject; a call checked into a new node is refused for the same reason. *)
    | N.Verb_call.Call { form = N.Call_form.Method { is_mut = true }; _ }, _ ->
        error env span
          "a `comptime` call writes no subject, so a `!` call is never marked; mark a `:` call or a function call";
        false
    | _, (T.Expr.Call _ | T.Expr.Call_value _ | T.Expr.Construct _ | T.Expr.Construct_fields _) ->
        takes_no_block env span ~what:"a call to a verb that takes a block cannot be marked `comptime`" e
    (* Default: any other node, a new one included, is not a call that comptime can mark, and is
       reported. *)
    | _ ->
        error env span "`comptime` marks a function or method call, and this is neither";
        false
  in
  if checked then begin
    Comptime_check.result env span e.T.Expr.ty;
    Comptime_check.no_reads env e;
    Comptime_check.stays env e
  end;
  mk (T.Expr.Comptime e) e.T.Expr.ty span
