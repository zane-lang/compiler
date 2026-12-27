(* [Env.quietly], the one way the checker runs a check speculatively: the
   fork gets fresh per-check state, so nothing it produces reaches its
   caller, and it shares the rest of the environment
   (docs/design/semantics.md §3). Each per-check field is filled and shown
   reset in the fork and untouched outside it, and so are a fork inside a
   fork, a fork that raises, and two forks of one check on two domains at
   once, each at a provenance of its own. An analysis's walk silences its own rounds with
   [Fixpoint.without_reports] instead, which restores its flag even when a
   round raises. *)

open Support
module Ty = Tst.Ty
module T = Tst.Nodes
module Env = Tst__Env
module Overloads = Tst__Overloads

let span = Source.Span.of_loc (Lexing.dummy_pos, Lexing.dummy_pos)
let int = Ty.prim_ty Tst.Intrinsic.I64


(* A span the language server could ask about: [Uses] records nothing at a
   span with no position. *)
let written = Source.Span.of_loc ({ Lexing.dummy_pos with pos_cnum = 0 }, { Lexing.dummy_pos with pos_cnum = 1 })

(* The number of entries each per-check field holds. The pattern names every
   field without a wildcard, and warning 9 is an error here, so a field added
   to [Env.per_check] stops this test from compiling until [dirty] fills it
   and this counts it. *)
let produced (c : Env.per_check) =
  match c with
  | { Env.reports; pending_blocks; uses } ->
      let count p = List.length (List.filter p !reports) in
      [
        ("reports", List.length !reports);
        ("reports at an origin", count (fun (r : Env.report) -> Option.is_some r.about));
        ("veiled reports", count (fun (r : Env.report) -> r.veiled));
        ("pending_blocks", List.length !pending_blocks);
        ("uses", List.length uses.Tst.Uses.uses + List.length uses.Tst.Uses.probes);
      ]
[@@warning "@9"]

let clean c = List.for_all (fun (_, n) -> n = 0) (produced c)
let all_dirty c = List.for_all (fun (_, n) -> n > 0) (produced c)

(* A provenance inside an instance of [name], whose origin is [span]. *)
let instance name =
  Tst.Provenance.Instance
    { origin = Some span; chain = [ { Tst.Provenance.decl = None; name; args = []; at = span } ] }

(* Puts an entry in every per-check field of [env]: an error inside an
   instance, which is reported at the instance's origin, a forbidden use of
   a veiled value, a deferred block argument, and a resolved name and a
   completion probe. *)
let dirty env =
  Env.error (Env.within env (instance "f")) written "an error";
  Env.veiled_error env span "a veiled use";
  ignore (Overloads.defer_block env (fun _ -> { T.Block.binder = None; stats = []; span }));
  Tst.Uses.add (Env.uses env) written (Tst.Uses.Package "app");
  Tst.Uses.probe (Env.uses env) written (Tst.Uses.Type_member_of { ty = int; open_ = []; package = "app" })

(* A check that records the names it resolves, as the language server's
   does, so that [quietly] has a recording to turn off. *)
let recording () = Env.create ~uses:(Tst.Uses.create true) ()

let run () =
  (* Every per-check field is reset in the fork, and left alone outside. *)
  let env = recording () in
  dirty env;
  check "dirty fills every per-check field" (all_dirty (Env.produced env));
  let before = produced (Env.produced env) in
  let decls = Env.fresh_decl_id env in
  Env.quietly env (fun quiet ->
      check "a fork starts with every per-check field empty" (clean (Env.produced quiet));
      check "a fork records no names" (not (Env.uses quiet).Tst.Uses.recording);
      dirty quiet;
      (* [dirty] records no use in a fork, which records nothing; the rest
         it fills. *)
      check "a fork keeps what it produces"
        (List.for_all (fun (f, n) -> n > 0 || f = "uses") (produced (Env.produced quiet)));
      ignore (Env.fresh_decl_id quiet);
      check "a fork runs at its caller's provenance" (Env.provenance quiet = Env.provenance env));
  check "a fork leaves every per-check field of its caller as it was" (produced (Env.produced env) = before);
  check "a fork shares the counters" (Env.fresh_decl_id env = decls + 2);
  check "an environment within another provenance leaves its caller's as it was"
    (Env.provenance env = Tst.Provenance.Plain);
  (* A fork inside a fork leaves the outer fork as it was. *)
  let env = recording () in
  Env.quietly env (fun outer ->
      Env.error outer span "outer";
      let inner_saw =
        Env.quietly outer (fun inner ->
            Env.error inner span "inner";
            Env.veiled_error inner span "inner veiled";
            List.length !(Env.reports inner))
      in
      check "a nested fork starts from nothing" (inner_saw = 2);
      check "a nested fork leaves the fork around it as it was" (List.length !(Env.reports outer) = 1));
  check "nested forks leave the check as it was" (clean (Env.produced env));
  (* A fork that raises leaves its caller as it was. *)
  let env = recording () in
  (match Env.quietly (Env.within env (instance "outside")) (fun quiet -> dirty quiet; failwith "stop") with
  | () -> check "the raising fork raised" false
  | exception Failure _ -> ());
  check "a fork that raises leaves its caller as it was" (clean (Env.produced env));
  (* Forks of one check taken side by side, on two domains at once, each
     keep their own diagnostics, and the check keeps none of them. Each fork
     runs within an instance of its own, and every diagnostic it reports
     names that instance, never the other fork's. *)
  let env = recording () in
  let errors name n quiet =
    let quiet = Env.within quiet (instance name) in
    for _ = 1 to n do
      Env.error quiet written "side by side"
    done;
    List.filter
      (fun d -> Tst.Messages.(String.ends_with ~suffix:(Printf.sprintf "(in %s with , at %s)" (quote name) (where written)) d.Diagnostic.message))
      (Env.diagnostics quiet)
    |> List.length
  in
  let a = Domain.spawn (fun () -> Env.quietly env (errors "a" 300))
  and b = Domain.spawn (fun () -> Env.quietly env (errors "b" 500)) in
  let a = Domain.join a and b = Domain.join b in
  check "forks side by side each keep their own diagnostics, each naming its own instance" (a = 300 && b = 500);
  check "forks side by side leave the check as it was" (clean (Env.produced env));
  (* An analysis's walk silences its own rounds with
     [Fixpoint.without_reports], which turns the flag back however the
     rounds end. *)
  let report = ref true in
  let inside = Tst__Fixpoint.without_reports report (fun () -> !report) in
  check "without_reports turns reporting off inside" (not inside);
  check "without_reports turns reporting back on" !report;
  (match Tst__Fixpoint.without_reports report (fun () -> failwith "stop") with
  | () -> check "the raising walk raised" false
  | exception Failure _ -> ());
  check "without_reports turns reporting back on after a raise" !report;
  let report = ref false in
  Tst__Fixpoint.without_reports report ignore;
  check "without_reports leaves a silenced walk silenced" (not !report)
;;

(* A call's block arguments (audit F11): one the call resolved is typed
   once, with its binder; one it never resolved is typed with its binder at
   the error type when the call is done; and a call that raises drops its
   blocks untyped. Each leaves the queue as it was. *)
let call_blocks () =
  let env = Env.create () in
  let typed_at = ref [] in
  let finish binder =
    typed_at := binder :: !typed_at;
    { T.Block.binder = None; stats = []; span }
  in
  let resolved =
    Overloads.with_call_blocks env (fun () ->
        match Overloads.defer_block env finish with
        | Overloads.Pending.Deferred_block id ->
            ignore (Overloads.typed_block env id int);
            ignore (Overloads.typed_block env id int);
            true
        | Overloads.Pending.Value _ -> false)
  in
  check "a deferred block argument is named by its id" resolved;
  check "a resolved block argument is typed once, with its binder" (!typed_at = [ int ]);
  check "a resolved call leaves no block argument queued" (!(Env.pending_blocks env) = []);
  typed_at := [];
  Overloads.with_call_blocks env (fun () -> ignore (Overloads.defer_block env finish));
  check "an unresolved block argument is typed at the error type" (!typed_at = [ Tst.Ty.Error ]);
  check "an unresolved call leaves no block argument queued" (!(Env.pending_blocks env) = []);
  typed_at := [];
  (match Overloads.with_call_blocks env (fun () -> ignore (Overloads.defer_block env finish); failwith "stop") with
  | () -> check "the raising call raised" false
  | exception Failure _ -> ());
  check "a call that raises types none of its block arguments" (!typed_at = []);
  check "a call that raises leaves no block argument queued" (!(Env.pending_blocks env) = [])
