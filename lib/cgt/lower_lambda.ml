(* Lowering's lambdas (docs/design/lowering.md): each lambda is lifted out as
   a function of its own, which [Program] lowers like any verb. *)

module T = Tst.Nodes
module Tty = Tst.Ty
open State
open Verbs

(* low-L14. A lambda captures nothing (functions.md §7.4), so it is lifted out
   as a function of its own, once, and its value is that function's address.
   A call through the lambda ends only in the ways its type allows, which is
   why a lambda's body may not exit (control-flow.md §4.2). *)
let lambda ?(export = false) st span t (l : T.Lambda.t) =
  match (List.assq_opt l.T.Lambda.body st.lambdas, t) with
  (* Default: a lambda with no name is a compiler bug, whatever its type. *)
  | None, _ -> Diagnostic.bug ~span "lowering: a lambda it gave no name"
  | Some s, Tty.Verb fv ->
      let key = "lambda " ^ s in
      let entry ?(export = false) (takes, gives) =
        st.callbacks <-
          { Nodes.Callback.symbol = s; takes; gives; here = false; entry = Nodes.Callback.entry s; export }
          :: List.filter
               (fun (c : Nodes.Callback.t) -> not (c.Nodes.Callback.symbol = s && c.Nodes.Callback.export = export))
               st.callbacks
      in
      (* Whether the lambda's value has a C entry that takes a context
         (spec ffi.md §3.8), which C passes as the address of a subject's
         place rather than as a C-held object. *)
      let takes_context () =
        List.exists
          (fun (c : Nodes.Callback.t) ->
            c.Nodes.Callback.symbol = s && (not c.Nodes.Callback.export)
            && List.exists (function Nodes.Callback.Context -> true | _ -> false) c.Nodes.Callback.takes)
          st.callbacks
      in
      if not (Hashtbl.mem st.symbols key) then begin
        Hashtbl.replace st.symbols key s;
        (* A `comptime` call's lambda is called once, at compile time, and
           C never calls it, nor a lambda whose subject no foreign method
           passes as a context. *)
        if not (Hashtbl.mem st.comptime s) && Lower_foreign.context_reached st fv then
          Option.iter entry (Lower_foreign.c_signature st span fv);
        Queue.add (value_verb ~provenance:st.provenance key fv l.T.Lambda.params l.T.Lambda.body) st.pending
      end;
      (* An exported lambda's C entry also passes C-held objects
         (packages.md §8.5), which no function value C calls passes. When
         the lambda's value takes a context instead, the export is a record
         of its own, so that a foreign method that passes the value a
         context still reaches the context's entry. *)
      if export then Option.iter (entry ~export:(takes_context ())) (Lower_foreign.export_signature st span fv);
      s
  (* Default: a named lambda of any type other than a verb is a compiler bug, reported as one. *)
  | Some _, _ -> expected span "a function type"
