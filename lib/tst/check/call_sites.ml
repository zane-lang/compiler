(* Pass 5: a call site as the checker sees it before its overloads resolve,
   and the one resolution every form of call goes through (functions.md §5).

   A [site] holds what the call wrote: its form, the callee as a message
   names it, its typed arguments in the order they are passed, its abort
   handler and its span. [resolve] picks one candidate for the site, reports
   why none or several fit, and on failure types the handler anyway, so the
   mistakes written in it are still reported (sem-D4). Each entry point then
   builds its own node from the outcome: [call] for the calls that name a
   verb, and its own code for a function value, a case form, a subscript and
   a constructor.

   The rules that read the resolved call do not live here. Whether an
   argument is the subject, and so is never converted, is a property of the
   signature's first parameter (Call.is_subject); whether a call takes a
   block is a property of its view at the instance it names
   (Call.takes_block). *)

module N = Sst.Nodes
module Span = Source.Span
module T = Nodes
module S = Signature

open Context
open Overloads
open Arguments
open Handlers

type form = Function | Method | Constructor | Fields | Operator | Flip | Subscript | Case | Value

type site = {
  form : form;
  (* The callee's quoted name: "`f`", "`+`", "`Point`". *)
  callee : string;
  span : Span.t;
  (* In the order they are passed: a method's subject first, a subscript's
     target first, an operator's operands as the desugaring passes them. *)
  actuals : actual list;
  handle : N.Abort_handle.t option;
  (* Places the call's arguments in a candidate's parameters. *)
  slots_for : S.t -> actual option list option;
  (* The arguments as a resolution error lists them: "(Int, Bool)", or
     "{x = Int}" for a field constructor's entries. *)
  args : string;
}

let site ?slots_for ?args form ~callee ~span ~handle actuals =
  let slots_for = Option.value slots_for ~default:(positional actuals) in
  let args = Option.value args ~default:(describe_args actuals) in
  { form; callee; span; actuals; handle; slots_for; args }

(* The callee as a resolution error names it: "method `f`", "operator `+`",
   "subscript". *)
let described site =
  match site.form with
  | Method -> "method " ^ site.callee
  | Operator | Flip -> "operator " ^ site.callee
  | Subscript -> "subscript"
  | Function | Constructor | Fields | Case | Value -> site.callee

(* An operator's operands and a flip's value are passed as written, with no
   implicit constructor inserted (operators.md §2.7). *)
let coerces site = match site.form with Operator | Flip -> false | _ -> true

let skip env ctx site = skip_handler env ctx site.handle

(* The candidate the site resolves to. [resolve] tries [stages] in order and
   reaches a stage only when no candidate of the earlier stages matches
   (functions.md §6.1). [missing] runs when no stage holds a candidate, and
   reports why. A site with an argument that failed to type reports
   nothing more. *)
let resolve env ctx ?(missing = fun () -> ()) site stages =
  let all = List.concat stages in
  if any_failed site.actuals then (
    skip env ctx site;
    None)
  else if all = [] then (
    missing ();
    skip env ctx site;
    None)
  else
    let rec first = function
      | [] -> No_match
      | [] :: rest -> first rest
      | cands :: rest -> (
          match Overloads.resolve ~coerce:(coerces site) env cands site.slots_for with
          | No_match -> first rest
          | r -> r)
    in
    match
      report_resolution env
        ?veiled:(List.find_map (fun a -> Requirements.veiled_param a.aty) site.actuals)
        ~slots_for:site.slots_for ~span:site.span
        ~what:(described site) ~args:site.args (first stages) all
    with
    | None ->
        skip env ctx site;
        None
    | some -> some

(* A resolved call's node, its instance requested and its handler checked
   against what the verb aborts with and returns. *)
let finish env ~flow ctx ?at site o build =
  finish_call env ~flow ctx ?at ~span:site.span ~what:site.callee o site.handle build

(* A call that names a verb, resolved among [stages] and built by [build]
   from the verb's reference, the converted arguments and the handler.
   [settle] replaces the outcome before anything is requested for it
   ([Chosen.settled]). *)
let call env ~flow ctx ?at ?missing ?(settle = Fun.id) site stages build =
  match resolve env ctx ?missing site stages with
  | None -> invalid site.span
  | Some o -> finish env ~flow ctx ?at site (settle o) build
