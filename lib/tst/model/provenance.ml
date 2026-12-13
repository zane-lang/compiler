(* Where a check is running, for the diagnostics it reports: outside every
   generic body, in a generic body checked where it is declared, or in a
   generic instance (sem-D12). A provenance is a value: pass 5 makes one when it
   instantiates a generic verb, the environment a check runs in carries it
   ([Env.within]), and [report] renders every diagnostic through it, so the
   place a diagnostic is reported at and the note it carries come from one
   function.

   An instance's provenance holds the chain of instances that led to it,
   outermost first, each with its type arguments and the call that required
   it, and the origin: the place outside every instance where the chain's
   type arguments came from, which is the argument that supplied the type
   when one did (Type_decls.supplier) and else the first call (generics.md
   §3.6, §3.8). Pass 5 reports an error inside an instance at its origin, with
   the chain as a note; the analyses after pass 5 and lowering report in
   place, inside the generic body, and their note names where the chain
   began. *)

module Span = Source.Span

let quote = Messages.quote
let where = Messages.where

(* One instance in a chain: the generic verb's declaration and name, the
   argument each of its type parameters takes, and the call that required
   it. A verb that no declaration holds, as an intrinsic, has no [decl]. *)
type link = { decl : int option; name : string; args : (Ty.param * Ty.arg) list; at : Span.t }

type t =
  | Plain
  (* A generic body checked once where it is declared, with veiled type
     parameters; [instantiated] is false when nothing instantiates it. *)
  | Declared of { name : string; instantiated : bool }
  (* An instance, reported at [origin] when there is one and in place
     otherwise. *)
  | Instance of { origin : Span.t option; chain : link list }

(* The provenance inside the instance [l] of a generic verb, entered from
   [t]: a chain that pass 5 follows grows by [l] and keeps its origin; outside
   every instance [l] begins a chain, from [origin]. In a body checked where
   it is declared, which requests no instances, [l] is reported in place on
   its own. *)
let enter t l ~origin =
  match t with
  | Instance { origin = Some o; chain } -> Instance { origin = Some o; chain = chain @ [ l ] }
  | Plain -> Instance { origin = Some origin; chain = [ l ] }
  | Declared _ | Instance { origin = None; _ } -> Instance { origin = None; chain = [ l ] }

(* [t] reported in place: the analyses after pass 5, lowering and an error
   about the chain itself report inside the instance, not at its origin. *)
let in_place = function Instance { chain; _ } -> Instance { origin = None; chain } | t -> t

(* The declarations along [t]'s chain, outermost first, which the limit on
   one chain counts (Instances.instance_limit). *)
let decls = function
  | Instance { chain; _ } -> List.filter_map (fun l -> l.decl) chain
  | Plain | Declared _ -> []

let describe_link l =
  Printf.sprintf "in %s with %s" (quote l.name)
    (String.concat ", " (List.map (fun ((p : Ty.param), a) -> p.name ^ " = " ^ Ty.arg_to_string a) l.args))

(* A chain as a note: each link with its type arguments, each after the
   first with the call that reached it, and, when [required], the first
   link's call too. A chain of more than four links shows its first three
   and its last. *)
let describe_chain ~required chain =
  let links =
    List.mapi
      (fun i l ->
        if i > 0 then Printf.sprintf "which calls %s at %s, %s" (quote l.name) (where l.at) (describe_link l)
        else if required then Printf.sprintf "%s, required at %s" (describe_link l) (where l.at)
        else describe_link l)
      chain
  in
  let shown =
    match List.length links with
    | n when n > 4 -> List.filteri (fun i _ -> i < 3) links @ [ "..."; List.nth links (n - 1) ]
    | _ -> links
  in
  String.concat "; " shown

(* The diagnostic for an error a check finds at [span], and the span it is
   about when the diagnostic is reported at another span: at an instance's
   origin, which also names [span] unless the error is at the origin
   itself. *)
let report t span message =
  match t with
  | Plain -> (Diagnostic.error span message, None)
  | Declared { name; instantiated } ->
      let nothing = if instantiated then "" else ", which nothing instantiates" in
      (Diagnostic.error span (Printf.sprintf "%s (in %s%s)" message (quote name) nothing), None)
  | Instance { origin = Some o; chain } ->
      let at = if span = o then "" else ", at " ^ where span in
      (Diagnostic.error o (Printf.sprintf "%s (%s%s)" message (describe_chain ~required:false chain) at), Some span)
  | Instance { origin = None; chain } ->
      (Diagnostic.error span (Printf.sprintf "%s (%s)" message (describe_chain ~required:true chain)), None)
