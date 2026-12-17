(* Stage 3 from end to end: the five passes of docs/design/semantics.md §3 and the analyses after them, run over
   packages [Assembly] has already put together. *)

type result = {
  program : Nodes.Program.t;
  (* Every problem the passes found, in source order (sem-D4). *)
  diagnostics : Diagnostic.t list;
  (* The names the check resolved, when [record] asked it to record them
     (docs/design/language-server.md). *)
  index : Index.t Lazy.t;
}

(* Every pass, over this check's own tables. [check] installs
   each group's empty tables in the environment ([Env.with_names] and the
   others), runs the pass that fills them, and hands the next pass that
   environment, so a pass runs only after the passes before it. Each pass is
   handed the environment coerced to its own [reads] list
   (docs/design/semantics.md §3), so it can read nothing else. *)
(* [interfaces] gives the declarations and definitions of each package's C
   code, by package identity (docs/design/ffi.md ffi-F6); a package missing from
   [interfaces] has no C. With [record], the check records each name it
   resolves, and what it finds at [placeholder], in a recorder of its own. *)
let check ?(interfaces = []) ?(record = false) ?placeholder (packages : Assembly.package list) =
  let start = Env.start ~interfaces ~uses:(Uses.create ?placeholder record) () in
  let names = Env.empty_names () in
  let named = Env.with_names start names in
  Collect.run (named :> Collect.reads Env.t) names packages;
  let types = Env.empty_types () in
  let defining = Env.with_types named (Env.Type_table.defining types) in
  Type_decls.run (defining :> Type_decls.reads Env.t) types;
  let typed = Env.with_types named (Env.Type_table.view types) in
  let verbs = Env.empty_verbs () in
  let signed = Env.with_verbs typed verbs in
  Verb_signatures.run (signed :> Verb_signatures.reads Env.t) verbs;
  let env = Env.with_instances signed (Env.empty_instances ()) in
  let program = Program.run (env :> Context.reads Env.t) in
  (* The analyses over the finished tree (sem-D1). The blocks that run more than
     once are computed here, once, for the two analyses that need them. *)
  let multi = Repeats.compute program in
  (* The verbs and the entry defaults that can exit, which the read-only
     analysis and the `comptime` locals read. *)
  let exiting = Exits.run (env :> Exits.reads Env.t) program in
  Read_only.run (env :> Read_only.reads Env.t) ~multi ~exiting program;
  (* The place states, from the program's one binding table, which the
     reference and move analyses share. *)
  let states = States.of_program program in
  References.run (env :> References.reads Env.t) states program;
  Moves.run (env :> Moves.reads Env.t) states program;
  Scopes.run (env :> Scopes.reads Env.t) program;
  Expansions.run (env :> Expansions.reads Env.t) program;
  Literal_ranges.run (env :> Literal_ranges.reads Env.t) program;
  Spawns.run (env :> Spawns.reads Env.t) ~multi program;
  Pool_elements.run (env :> Pool_elements.reads Env.t) program;
  Borrows.run (env :> Borrows.reads Env.t) program;
  (* The statements each call marked `comptime` runs before it, which
     lowering copies into the function the call is lifted into. *)
  let comptime = Comptime_locals.run (env :> Comptime_locals.reads Env.t) ~multi ~exiting:exiting.Exits.verbs program in
  let program = { program with Nodes.Program.comptime } in
  let diagnostics =
    List.sort_uniq
      (fun a b ->
        match compare (Diagnostic.position a) (Diagnostic.position b) with
        | 0 -> compare a.Diagnostic.message b.Diagnostic.message
        | c -> c)
      (Env.diagnostics env)
  in
  { program; diagnostics; index = lazy (Index.build (env :> Index.reads Env.t) (Env.uses env)) }

(* The text a build read from [path], which a span is read back out of. *)
let source packages path = Source.Files.find (Assembly.sources packages) path

