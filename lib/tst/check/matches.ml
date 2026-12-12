(* Pass 5: `match` (adt.md §5). *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Termination
open Walk
open Handlers
open Calls

let match_ env ~flow ctx (m : N.Match_expr.t) =
  let span = m.N.Match_expr.span in
  let scrutinees = List.map (expr env ctx) m.N.Match_expr.scrutinees in
  let shapes =
    List.map
      (fun (s : T.Expr.t) ->
        match (Ty.strip_mode s.T.Expr.ty, definition env s.T.Expr.ty) with
        | Ty.Veiled p, _ ->
            Veiled.scrutinee env s.T.Expr.span p;
            `Unknown
        | Ty.Error, _ -> `Unknown
        (* Default: a type with a variant definition is matched on its cases, whatever constructor
           carries it. *)
        | _, Some (tid, Variant cases) -> `Variant (tid, cases)
        (* Default: a type with an enum definition is matched on its members, whatever constructor
           carries it. *)
        | _, Some (tid, Enum members) -> `Enum (tid, members)
        (* Default: any other type, a new one included, has no cases to match on, and is reported.
           *)
        | t, _ ->
            error env s.T.Expr.span
              (Printf.sprintf "a match dispatches on a variant or an enum, and %s is neither"
                 (quote (Ty.to_string t)));
            `Unknown)
      scrutinees
  in
  let results = { results = []; aborts = [] } in
  let arm_ctx = { ctx with ret_target = To_arm results } in
  let covered = Hashtbl.create 16 in
  let arms =
    List.map
      (fun (arm : N.Match_arm.t) ->
        let inner = push arm_ctx in
        let patterns = arm.N.Match_arm.patterns in
        if List.length patterns <> List.length shapes then
          error env arm.N.Match_arm.span
            (Printf.sprintf "this arm selects %d case%s, and the match has %d scrutinee%s"
               (List.length patterns) (if List.length patterns = 1 then "" else "s")
               (List.length shapes) (if List.length shapes = 1 then "" else "s"));
        let typed =
          List.mapi
            (fun i (p : N.Match_pattern.t) ->
              let case = p.N.Match_pattern.case.N.Name.text in
              let shape = match List.nth_opt shapes i with Some s -> s | None -> `Unknown in
              let payload =
                match shape with
                | `Variant (tid, cases) -> (
                    match List.assoc_opt case cases with
                    | Some t ->
                        Uses.add (Env.uses env) p.N.Match_pattern.case.N.Name.span (Uses.Field (tid, case));
                        Some t
                    | None ->
                        error env p.N.Match_pattern.case.N.Name.span
                          (Printf.sprintf "%s has no case %s" (quote tid.Ty.name) (quote case));
                        Some Ty.Error)
                | `Enum (tid, members) ->
                    if List.mem case members then
                      Uses.add (Env.uses env) p.N.Match_pattern.case.N.Name.span (Uses.Member (tid, case));
                    if not (List.mem case members) then
                      error env p.N.Match_pattern.case.N.Name.span
                        (Printf.sprintf "%s has no member %s" (quote tid.Ty.name) (quote case));
                    (match p.N.Match_pattern.binder with
                    | Some b ->
                        error env b.N.Name.span
                          (Printf.sprintf "%s is an enum member and carries no payload to bind" (quote case))
                    | None -> ());
                    None
                | `Unknown -> Some Ty.Error
              in
              let binder =
                match (p.N.Match_pattern.binder, payload) with
                | Some b, Some t -> Some (declare env inner Binder b t)
                | _ -> None
              in
              { T.Pattern.binder; case; span = p.N.Match_pattern.span })
            patterns
        in
        let key = String.concat "," (List.map (fun (p : T.Pattern.t) -> p.T.Pattern.case) typed) in
        (match Hashtbl.find_opt covered key with
        | Some (first : Span.t) ->
            error env arm.N.Match_arm.span
              (Printf.sprintf "%s is already covered by the arm at %s; every case is covered exactly once"
                 (quote key) (where first))
        | None -> Hashtbl.add covered key arm.N.Match_arm.span);
        let body = block_in env inner arm.N.Match_arm.body in
        if not (ends ~resolve:false body.T.Block.stats) then
          error env arm.N.Match_arm.body.N.Block.span "every path through a match arm ends in `return` or `abort`";
        { T.Arm.patterns = typed; body; span = arm.N.Match_arm.span })
      m.N.Match_expr.arms
  in
  (* Every combination of cases, covered. *)
  if List.for_all (fun s -> s <> `Unknown) shapes && List.length shapes > 0 then begin
    let cases_of = function
      | `Variant (_, cases) -> List.map fst cases
      | `Enum (_, members) -> members
      | `Unknown -> []
    in
    Option.iter (error env span) (Coverage.missing (List.map cases_of shapes) covered)
  end;
  let ty =
    match results.results with
    | [] -> Ty.Error
    | (first, _) :: rest ->
        List.iter
          (fun (t, at) ->
            if not (Ty.agrees t first) then
              error env at
                (Printf.sprintf
                   "every arm of a match yields one type: this yields %s, and the first \
                    arm yields %s; an arm is not a coercion site"
                   (quote (Ty.to_string t)) (quote (Ty.to_string first))))
          rest;
        first
  in
  let abort =
    match results.aborts with
    | [] -> None
    | (first, _) :: rest ->
        List.iter
          (fun (t, at) ->
            if not (Ty.agrees t first) then
              error env at
                (Printf.sprintf "the arms of a match abort with one type: this is %s, and an earlier arm's is %s"
                   (quote (Ty.to_string t)) (quote (Ty.to_string first))))
          rest;
        Some first
  in
  let handler = owe_handler env ~flow ctx ~what:"this match" ~span ~abort ~ok:ty m.N.Match_expr.abort_handle in
  mk (T.Expr.Match { scrutinees; arms; handler }) ty span
