(* Pass 5: the abort handlers a call site writes (effects.md §3), checked
   against what the called operation aborts with and returns, and the
   finishing step every resolved call shares. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Instances
open Overloads
open Termination
open Walk
open Arguments

let type_handler env ctx ~abort ~ok (h : N.Abort_handle.t) : T.Handler.t =
  let inner = push { ctx with resolve_target = To_handler ok } in
  let binder = Option.map (fun b -> declare env inner Binder b abort) h.N.Abort_handle.binder in
  let body = block_in env inner h.N.Abort_handle.body in
  if not (ends ~resolve:true body.T.Block.stats) then
    error env h.N.Abort_handle.span
      (Cite.spec "error-handling.md" [ "3.2" ] "every path through a handler ends in `resolve`, `return` or `abort`; this one \
       can fall through");
  { T.Handler.binder; body; ok; span = h.N.Abort_handle.span }

let handler_opt env ctx ~abort ~ok handle = Option.map (type_handler env ctx ~abort ~ok) handle

(* What an abortable operation's call site must write: a handler when the
   operation can abort, and none when it cannot (error-handling.md §6). In
   the value position
   of an arm's `return`, an unhandled abort flows out through the `match`
   instead (adt.md §5.4). *)
let owe_handler env ~flow ctx ~what ~span ~abort ~ok handle =
  match (abort, handle) with
  | None, None -> None
  | None, Some (h : N.Abort_handle.t) ->
      error env h.N.Abort_handle.span (Printf.sprintf "%s cannot abort, so it takes no handler" what);
      Some (type_handler env ctx ~abort:Ty.Error ~ok h)
  | Some a, Some h -> Some (type_handler env ctx ~abort:a ~ok h)
  | Some a, None -> (
      match (flow, ctx.ret_target) with
      | true, To_arm r ->
          r.aborts <- r.aborts @ [ (a, span) ];
          None
      | _ ->
          if not (Ty.unknown a) then
            error env span
              (Printf.sprintf
                 "%s can abort with %s, so the call needs a `?` or `??` handler"
                 what (quote (Ty.to_string a)));
          None)

let handle_call env ~flow ctx ~what ~span ~abort ~ok h = owe_handler env ~flow ctx ~what ~span ~abort ~ok h

let finish_call env ~flow ctx ?at ~span ~what (o : outcome) handle build =
  Option.iter (fun at -> record_callee env at o.sig_) at;
  (* An ill-formed instance was already reported, so its result and abort
     type are typed as errors, and the checks that follow report nothing
     further about them. *)
  let well_formed = request env ~args:o.converted o.sig_ o.subst span in
  let ok = if well_formed then Ty.subst o.subst o.sig_.ret else Ty.Error in
  let abort = Option.map (fun a -> if well_formed then Ty.subst o.subst a else Ty.Error) o.sig_.abort in
  let handler = handle_call env ~flow ctx ~what ~span ~abort ~ok handle in
  let args = List.filter_map Fun.id o.converted in
  mk (build (verb_ref o.sig_ o.subst) args handler) ok span

let skip_handler env ctx handle = ignore (handler_opt env ctx ~abort:Ty.Error ~ok:Ty.Error handle)
