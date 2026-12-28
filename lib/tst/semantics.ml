(* Stage 3 from end to end: the five passes of docs/design/semantics.md §3 and the analyses after them, run over
   packages [Assembly] has already put together. *)

type result = {
  program : Nodes.Program.t;
  (* Every problem the passes found, in source order (sem-D4). *)
  diagnostics : Diagnostic.t list;
  (* The names the check resolved, when [record] asked it to record them
     (docs/design/language-server.md). *)
  index : Index.t Lazy.t;
  (* Every problem, [diagnostics] included, once the analyses that a check
     with [ahead] left to other processes are done. *)
  settle : unit -> Diagnostic.t list;
}

(* Runs each of [groups], which only report problems, in a process of its own,
   and returns at once (docs/design/tiers.md tier-T16). The function it returns
   waits for them and gives whether none reported a problem, as [clean] finds in
   the process that ran it. [None] when the system cannot fork. *)
let beside ~clean groups =
  let start run =
    match Unix.fork () with
    | 0 ->
        let status = try run (); if clean () then 0 else 1 with _ -> 1 in
        Unix._exit status
    | pid -> pid
  in
  let rec wait pid =
    match Unix.waitpid [] pid with
    | _, status -> status = Unix.WEXITED 0
    | exception Unix.Unix_error (Unix.EINTR, _, _) -> wait pid
    | exception Unix.Unix_error _ -> false
  in
  if Sys.win32 then None
  else
    (* A group whose process does not start counts as one that found a
       problem, so the caller runs the analyses itself. *)
    let started = List.map (fun run -> try Some (start run) with Unix.Unix_error _ | Failure _ -> None) groups in
    Some (fun () -> List.for_all Fun.id (List.map (function Some pid -> wait pid | None -> false) started))

(* The paths of the files of the parameterized packages, whose
   declarations each instance checks again (packages.md §2.6). *)
let template_files env =
  let names = Env.names env in
  List.concat_map
    (fun id ->
      let pkg = Env.Names.package names id in
      if pkg.Env.params = [] then [] else List.map (fun (f : Env.file) -> f.Env.path) pkg.Env.files)
    (Env.Names.package_order names)

let in_files paths (r : Env.report) =
  match r.Env.diagnostic.Diagnostic.location with
  | Diagnostic.Location.Span span -> List.mem span.Source.Span.start_.Lexing.pos_fname paths
  (* Default: a report about a file, a directory or the invocation is about no declaration. *)
  | _ -> false

(* Passes 1 to 4 go through a parameterized package's files once for the
   package itself and once more for each instance, so they report a mistake
   there each time, in the words of the package's parameters first and of an
   instance's arguments after. Of the reports about one place in those files
   the first, the package's own, stands. [reports] holds the newest first. *)
let declared_once env (reports : Env.report list) =
  let paths = template_files env in
  let seen = Hashtbl.create 16 in
  List.fold_left
    (fun kept (r : Env.report) ->
      let at = r.Env.diagnostic.Diagnostic.location in
      if in_files paths r && Hashtbl.mem seen at then kept
      else begin
        Hashtbl.replace seen at ();
        r :: kept
      end)
    [] (List.rev reports)

(* In pass 5 and the analyses, the instances report what does not involve a
   parameter ([Program.check_templates]), each at the same place: a report
   repeated word for word there is made once, while two different reports at a
   place both stand. *)
let once_per_place env (diagnostics : Diagnostic.t list) =
  let paths = template_files env in
  let seen = Hashtbl.create 16 in
  List.filter
    (fun (d : Diagnostic.t) ->
      if not (in_files paths { Env.diagnostic = d; about = None; veiled = false }) then true
      else if Hashtbl.mem seen (d.Diagnostic.location, d.Diagnostic.message) then false
      else begin
        Hashtbl.replace seen (d.Diagnostic.location, d.Diagnostic.message) ();
        true
      end)
    diagnostics

(* Every pass, over this check's own tables. [check] installs
   each group's empty tables in the environment ([Env.with_names] and the
   others), runs the pass that fills them, and hands the next pass that
   environment, so a pass runs only after the passes before it. Each pass is
   handed the environment coerced to its own [reads] list
   (docs/design/semantics.md §3), so it can read nothing else. *)
(* [interfaces] gives the declarations and definitions of each package's C
   code, by package identity (docs/design/ffi.md ffi-F6); a package missing from
   [interfaces] has no C. With [record], the check records each name it
   resolves, and what it finds at [placeholder], in a recorder of its own.
   A check with a [placeholder] answers a completion, which reads the names
   and no problem, so it leaves out the analyses after pass 5.
   With [ahead], a check that has found no problem before the analyses that
   only report problems leaves these to other processes, and [settle]
   gives the caller whether they found any. *)
let check ?(interfaces = []) ?(record = false) ?placeholder ?(ahead = false) (packages : Assembly.package list) =
  let start = Env.start ~interfaces ~uses:(Uses.create ?placeholder record) () in
  let names = Env.empty_names () in
  let named = Env.with_names start names in
  Collect.run (named :> Collect.reads Env.t) names packages;
  let collected = !(Env.reports named) in
  Env.reports named := [];
  (* Passes 3 and 4, on tables of their own. *)
  let declare () =
    let types = Env.empty_types () in
    let defining = Env.with_types named (Env.Type_table.defining types) in
    Type_decls.run (defining :> Type_decls.reads Env.t) types;
    let typed = Env.with_types named (Env.Type_table.view types) in
    let verbs = Env.empty_verbs () in
    let signed = Env.with_verbs typed verbs in
    Verb_signatures.run (signed :> Verb_signatures.reads Env.t) verbs;
    signed
  in
  let signed = declare () in
  (* Whether each instance's arguments satisfy its parameters, under the
     requirements pass 4 has just built. An instance with an argument that
     does not keeps no declarations, and passes 3 and 4 run again without it: their
     reports in its files follow from the misfit, which is reported at its
     argument, while every other instance's stand. *)
  let earlier = !(Env.reports signed) in
  Env.reports signed := [];
  let misfits = Package_args.run (signed :> Package_args.reads Env.t) in
  let argued = !(Env.reports signed) in
  let signed =
    if misfits = [] then signed
    else begin
      Env.reports signed := [];
      declare ()
    end
  in
  let declared = if misfits = [] then earlier else !(Env.reports signed) in
  Env.reports signed := declared_once signed (argued @ declared @ collected);
  (* Another process's record of the names it resolved would be lost. *)
  let ahead = ahead && not record in
  let env = Env.with_instances signed (Env.empty_instances ()) in
  let program, declared = Program.run ~later:ahead (env :> Context.reads Env.t) in
  let index =
    lazy
      (let errors_in_instances = List.filter_map (fun (r : Env.report) -> r.about) !(Env.reports env) in
       Index.build (env :> Index.reads Env.t) ~errors_in_instances (Env.uses env))
  in
  if Option.is_some placeholder then { program; diagnostics = []; settle = (fun () -> []); index }
  else
  (* The analyses over the finished tree (sem-D1). The blocks that run more than
     once are computed here, once, for the two analyses that need them. *)
  let multi = Repeats.compute program in
  (* The verbs and the entry defaults that can exit, which the read-only
     analysis and the `comptime` locals read. *)
  let exiting = Exits.run (env :> Exits.reads Env.t) program in
  (* The place states, from the program's one binding table, which the
     reference and move analyses share. *)
  let states = States.of_program program in
  let read_only () = Read_only.run (env :> Read_only.reads Env.t) ~multi ~exiting program in
  let flows () =
    References.run (env :> References.reads Env.t) states program;
    Moves.run (env :> Moves.reads Env.t) states program;
    Scopes.run (env :> Scopes.reads Env.t) program
  in
  let values () =
    Expansions.run (env :> Expansions.reads Env.t) program;
    Literal_ranges.run (env :> Literal_ranges.reads Env.t) program
  in
  (* The borrow analysis reads the reads that settle a spawn. *)
  let places () =
    let settles = Spawns.run (env :> Spawns.reads Env.t) ~multi program in
    Pool_elements.run (env :> Pool_elements.reads Env.t) program;
    Borrows.run (env :> Borrows.reads Env.t) ~settles program
  in
  let clean () = !(Env.reports env) = [] in
  let running =
    if ahead && clean () then
      beside ~clean [ (fun () -> read_only (); values ()); (fun () -> declared (); flows ()); places ]
    else None
  in
  let analyses () = List.iter (fun run -> run ()) [ declared; read_only; flows; values; places ] in
  if Option.is_none running then analyses ();
  (* The statements each call marked `comptime` runs before it, which
     lowering copies into the function the call is lifted into. *)
  let comptime = Comptime_locals.run (env :> Comptime_locals.reads Env.t) ~multi ~exiting program in
  let program = { program with Nodes.Program.comptime } in
  let found () =
    List.sort_uniq
      (fun a b ->
        match compare (Diagnostic.position a) (Diagnostic.position b) with
        | 0 -> compare a.Diagnostic.message b.Diagnostic.message
        | c -> c)
      (once_per_place env (Env.diagnostics env))
  in
  let settle =
    match running with
    | None -> found
    | Some clean ->
        let settled =
          lazy
            (if not (clean ()) then analyses ();
             found ())
        in
        fun () -> Lazy.force settled
  in
  (* A problem found since the other processes started is reported with
     theirs. *)
  let diagnostics = if clean () then found () else settle () in
  { program; diagnostics; settle; index }

(* The text a build read from [path], which a span is read back out of. *)
let source packages path = Source.Files.find (Assembly.sources packages) path

