(* The identifiers in scope where a declaration appears, and the one rule
   every declaration follows: no declaration reuses an identifier that names
   a visible declaration (lexical.md §4.5).

   A scope lists every visible identifier with where it was declared: the
   package members and imported names of its file ([Env.bare_values], or
   the package's types for a type parameter), the generic parameters of the
   signature it is in, and a stack of frames, innermost first, holding the
   parameters and the locals of the enclosing blocks. [declare] reports a
   declaration that reuses one of them and then adds it to the innermost
   frame. Every declaration site declares through it: locals, binders and
   block binders ([Context.declare]), a verb's parameters and a field
   constructor's entries ([Verb_signatures]), a lambda's parameters
   ([Lambdas]), and the type and number parameters of a verb
   ([Verb_signatures.introduce]) and of a type ([Type_decls.header_params]).
   An import is reported with the same wording ([Collect]).

   Two collisions read differently. A second declaration in one list --
   the parameters of one signature, the entries of one type header, the
   fields of one type, the members of one package -- is a duplicate,
   reported "the parameter `x` is already declared at ..."; any other
   collision is a reuse, reported "`x` names the declaration at ..., and a
   local may not reuse an identifier in scope". A frame records whether it
   is such a list.

   Visibility differs by context, and the scope keeps each difference as a
   value: a lambda captures nothing (functions.md §7.4), so [lambda] keeps
   the file and the generic parameters and drops every frame; a method is
   reached only after `:` or `!`, so the package layer lists none
   ([Env.bare_values]). The payload ['a] is what a frame binds each
   identifier to: pass 5 keeps its locals here, so one structure answers
   both what an identifier names and whether it may be declared. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes

type kind = List | Block

type 'a entry = { span : Span.t; value : 'a }

type 'a frame = { kind : kind; names : (string, 'a entry) Hashtbl.t }

type 'a t = {
  file : Env.file;
  (* The generic parameters of the signature the scope is in, each with the
     span of the identifier that introduces it. *)
  generics : (string, Span.t) Hashtbl.t;
  frames : 'a frame list;
}

let create ?(generics = []) file =
  let table = Hashtbl.create 8 in
  List.iter (fun (name, span) -> Hashtbl.replace table name span) generics;
  { file; generics = table; frames = [] }

(* The scope with a new innermost frame: a [List] for one list of
   parameters, a [Block] for a block's locals. *)
let push ?(kind = Block) t = { t with frames = { kind; names = Hashtbl.create 8 } :: t.frames }

(* What a lambda's parameters and body see: the file's package members and
   imported names and the generic parameters of the verb the lambda is
   written in, and no local or parameter of that verb (functions.md
   §7.4). *)
let lambda t = { t with frames = [] }

let find t name = List.find_map (fun f -> Option.map (fun e -> e.value) (Hashtbl.find_opt f.names name)) t.frames

(* Every value the frames bind, innermost first, each identifier once. *)
let values t =
  let seen = Hashtbl.create 16 in
  List.concat_map
    (fun f ->
      Hashtbl.fold
        (fun name e acc -> if Hashtbl.mem seen name then acc else (Hashtbl.add seen name (); e.value :: acc))
        f.names [])
    t.frames

(* Adds [name] to the innermost frame without a check: a declaration the
   checker has already reported, such as a verb's parameter, which pass 4
   declared and pass 5 binds. *)
let bind t name span value =
  match t.frames with f :: _ -> Hashtbl.replace f.names name { span; value } | [] -> ()

let article what =
  match what.[0] with 'a' | 'e' | 'i' | 'o' | 'u' -> "an " ^ what | _ -> "a " ^ what

(* A second declaration of [name] in one list, at [span]; the first is at
   [first]. [what] names the declaration without an article, such as
   "parameter" or "field". *)
let report_duplicate env span ~what name ~first =
  error env span (Printf.sprintf "the %s %s is already declared at %s" what (quote name) (where first))

(* A declaration at [span] that reuses [name], which names the declaration
   at [first] (lexical.md §4.5). *)
let report_reuse env span ~what name ~first =
  error env span
    (Cite.spec "lexical.md" [ "4.5" ] @@ Printf.sprintf "%s names the declaration at %s, and %s may not reuse an identifier in scope"
       (quote name) (where first) (article what))

(* A declaration at [span] that reuses [name], a parameter of its package
   declared at [first] (packages.md §2.6). *)
let report_parameter_reuse env span name ~first =
  error env span
    (Cite.spec "packages.md" [ "2.6" ] @@ Printf.sprintf
       "%s names a parameter of this package, at %s, and no declaration of the package reuses a parameter's name"
       (quote name) (where first))

(* The package member or imported name the file writes as [name]: a type
   for a type parameter ([types]), and a function or package constant for
   every other declaration. *)
let package_member env t ~types name =
  match if types then lookup_types env t.file name else bare_values env t.file name with
  | d :: _ -> Some d.span
  | [] -> None

(* Reports [name], declared at [span], when it reuses a visible
   declaration. An explicit `T Type` parameter introduces its type
   parameter ([introduces]): [declare_generic] already checked that
   identifier against the file and the signature's other parameters, and a
   later introduction of the same identifier names the same type parameter
   (generics.md §3.2), as in `(x T Type, T Type)`. Only a duplicate in its
   parameter list is reported then. *)
let check env t ?(introduces = false) ~types ~what name span =
  let reuse first = report_reuse env span ~what name ~first in
  match t.frames with
  | { kind = List; names } :: _ when Hashtbl.mem names name ->
      report_duplicate env span ~what name ~first:(Hashtbl.find names name).span
  | _ when introduces -> ()
  | _ -> (
      match List.find_map (fun f -> Hashtbl.find_opt f.names name) t.frames with
      | Some e -> reuse e.span
      | None -> (
          match Hashtbl.find_opt t.generics name with
          | Some first -> reuse first
          | None -> (
              match package_member env t ~types name with
              | Some first -> reuse first
              | None ->
                  Option.iter
                    (fun first -> report_parameter_reuse env span name ~first)
                    (Env.package_param env t.file.Env.package name))))

(* Declares [name] in the innermost frame, bound to [value], after
   reporting a duplicate or a reuse. [what] names the declaration, such as
   "local" or "parameter"; [types] holds for a type parameter, and
   [introduces] for an explicit `T Type` or `n Int` parameter. *)
let declare env t ?introduces ?(types = false) ~what (name : N.Name.t) value =
  check env t ?introduces ~types ~what name.N.Name.text name.N.Name.span;
  bind t name.N.Name.text name.N.Name.span value

(* Declares a type or number parameter that a type's header or a verb's
   signature introduces at [name]. It is false, and nothing is declared,
   when [name] is a duplicate in a type's header. *)
let declare_generic env t ~types (name : N.Name.t) =
  let text = name.N.Name.text and span = name.N.Name.span in
  match Hashtbl.find_opt t.generics text with
  | Some first ->
      report_duplicate env span ~what:"type or number parameter" text ~first;
      false
  | None ->
      check env t ~types ~what:"type or number parameter" text span;
      Hashtbl.replace t.generics text span;
      true
