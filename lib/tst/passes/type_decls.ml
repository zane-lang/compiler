(* Resolving type expressions, and pass 3 (docs/design/semantics.md §3): every `type`
   and `alias` right-hand side resolved to a [Ty.t].

   The resolver is shared by the later passes too. Its scope lists which identifiers
   are parameters: a type's header, a verb signature's inline introductions
   (generics.md §3.2), or -- inside a body checked for one instantiation --
   the concrete arguments those parameters stand for (sem-D12). *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes

type scope = {
  file : Env.file;
  (* A parameter's identifier and the type it resolves to: [Ty.Type (Param
     p)] while a signature is being resolved, and the argument itself inside
     an instance. *)
  params : (string * Ty.arg) list;
  (* In a verb signature, its introductions, which pass 4 made into
     parameters before any type was resolved: there a `T Type` inside
     `[ ]` names the parameter it introduces rather than being a
     mistake. *)
  signature : Introductions.bound option;
  (* In a verb's body, the generic parameters its signature declares, by
     identifier: what a written parameter names however it is bound, for the
     language server's index (Uses). *)
  generics : (string * Ty.param) list;
}

(* A file of an instance of a parameterized package holds the package's
   parameters in every scope, after any of the scope's own (packages.md
   §2.6). *)
let scope ?(params = []) ?signature ?(generics = []) (file : Env.file) =
  { file; params = params @ file.bound; signature; generics }

(* The scope of [file] alone, with no parameter in it: where a kind
   declaration's value is resolved, and where pass 4 resolves the types of
   a file's declarations. *)
let scope_of file = scope file

(* Whether [scope] is a verb's signature or body, where a type parameter is
   an object type (generics.md §3.10). *)
let in_verb scope = Option.is_some scope.signature || scope.generics <> []

let introduced scope name = Option.bind scope.signature (fun b -> Introductions.parameter b name)

(* How a type name was written, for a message about the type. *)
let name_type_text = Introductions.name_type_text

let is_integer_concept = Introductions.is_integer_concept

(* The kind of a type, and kind satisfaction ([Type_kinds]). *)
include Type_kinds

(* ---------------------------------------------------------------------- *)
(* The marks a type argument is written with                              *)
(* ---------------------------------------------------------------------- *)

(* Where a type's header parameter reaches its storage, which checks the
   `^` or `&` an argument for it is written with (generics.md §3.10): a
   `ListRef`'s element, which never holds a settled owner, so a reference
   type there is written `^X` or `&X`; a field, which never takes a `^`
   type; and an `&` the type's body writes over it, which never takes an
   `&` type. *)
type reach = List_element | Field_slot | Under_reference

(* The places [tid]'s header parameters reach, each with the path to it,
   through the types its fields hold. A type that holds itself is walked
   once. *)
let rec reaches env ~visiting (tid : Ty.type_id) : (Ty.param * reach * string list) list =
  if List.exists (fun (v : Ty.type_id) -> v = tid) visiting then []
  else
    match type_info_of_id env tid with
    | Some { definition = Some (Struct fields | Variant fields); _ } ->
        List.concat_map
          (fun (n, ft) ->
            reaches_in env ~visiting:(tid :: visiting) ~top:true
              [ Printf.sprintf "%s's field %s" (quote tid.Ty.name) (quote n) ]
              ft)
          fields
    | Some { definition = Some (Distinct u); _ } ->
        reaches_in env ~visiting:(tid :: visiting) ~top:true [ Printf.sprintf "the type %s wraps" (quote tid.Ty.name) ] u
    (* Default: an enum, a handle, or a type not yet defined holds no parameter. *)
    | _ -> []

and reaches_in env ~visiting ~top path (t : Ty.t) =
  let inside = reaches_in env ~visiting ~top:false path in
  match t with
  | Ty.Param p -> if top then [ (p, Field_slot, path) ] else []
  | Ty.Reference (Ty.Param p) -> [ (p, Under_reference, path) ]
  (* Default: a mark over any other type, a new one included, is searched for the parameters
     inside it. *)
  | Ty.Reference x | Ty.Roaming x -> inside x
  | Ty.Intrinsic { args = [ Ty.Type e ]; _ } when is_list_ref t -> list_element_reaches env ~visiting path e
  | Ty.Intrinsic { args; _ } ->
      List.concat_map (function Ty.Type x -> inside x | Ty.Number _ -> []) args
  | Ty.Named (inner, args) ->
      let passed =
        match type_info_of_id env inner with
        | Some info ->
            List.concat_map
              (fun ((q : Ty.param), r, sub) ->
                let index = List.find_index (fun (x : Ty.param) -> x.Ty.id = q.Ty.id) info.params in
                match Option.bind index (List.nth_opt args) with
                | Some (Ty.Type (Ty.Param p)) -> [ (p, r, path @ sub) ]
                | Some (Ty.Type (Ty.Roaming (Ty.Param p))) when r = Field_slot -> [ (p, Field_slot, path @ sub) ]
                (* Default: any other argument, a new type included, was checked where it is
                   written. *)
                | _ -> [])
              (reaches env ~visiting inner)
        | None -> []
      in
      passed @ List.concat_map (function Ty.Type x -> inside x | Ty.Number _ -> []) args
  | Ty.Concept _ | Ty.Verb _ | Ty.Veiled _ | Ty.Error -> []

and is_list_ref t = match Ty.prim t with Some (Intrinsic.List_ref, _) -> true | Some _ | None -> false

and list_element_reaches env ~visiting path e =
  let elements = path @ [ "the elements of `@primitives$ListRef`" ] in
  match e with
  | Ty.Param p -> [ (p, List_element, elements) ]
  | Ty.Roaming (Ty.Param _) -> []
  (* Default: any other element, a new type included, is searched for the parameters it
     passes on. *)
  | e -> reaches_in env ~visiting ~top:false elements e

(* The header parameters of [t]'s head, by position, with what each
   reaches. *)
let reached_by env (t : Ty.t) =
  match t with
  | Ty.Intrinsic _ when is_list_ref t -> [ (0, List_element, []) ]
  | Ty.Named (tid, _) -> (
      match type_info_of_id env tid with
      | Some { params = []; _ } -> []
      | Some info ->
          List.filter_map
            (fun ((q : Ty.param), r, path) ->
              Option.map (fun i -> (i, r, path)) (List.find_index (fun (x : Ty.param) -> x.Ty.id = q.Ty.id) info.params))
            (reaches env ~visiting:[] tid)
      | None -> [])
  (* Default: any other type, a new one included, has no header parameter that checks a mark. *)
  | _ -> []

(* The arguments of [t], as written, against the storage their parameters
   reach: one report per argument, at the argument. [verb] is set when a
   verb's signature or body writes [t]: there a type parameter is an
   object type, so one that may be a reference type is a bare owner. *)
let report_marks env ~verb ~reached ~(shown : string) (args : (Ty.arg * Span.t) list) =
  let reported = ref [] in
  let report i at message =
    if not (List.mem i !reported) then begin
      reported := i :: !reported;
      error env at message
    end
  in
  let through path = if path = [] then "" else ", which reaches " ^ String.concat ", then " path in
  List.iter
    (fun (i, r, path) ->
      match List.nth_opt args i with
      | Some (Ty.Type x, at) -> (
          let fills = Printf.sprintf "%s fills %s%s" (quote (Ty.to_string x)) (quote shown) (through path) in
          match (r, x) with
          | List_element, (Ty.Param p | Ty.Veiled p) when verb && not (Ty.within_value p.Ty.of_kind) ->
              report i at
                (Cite.spec "generics.md" [ "3.10"; "8.5" ] @@ Printf.sprintf
                   "%s; the type parameter %s has the kind %s, so it may be a reference type, and a \
                    list never holds a settled owner: a verb writes `[%s Type]` for values, `[^%s \
                    #Type]` for owners and `[&%s #Type]` for references"
                   fills (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)) p.Ty.name p.Ty.name p.Ty.name)
          | List_element, (Ty.Named _ | Ty.Intrinsic _) when is_reference env x ->
              report i at
                (Cite.spec "generics.md" [ "8.5" ] @@ Printf.sprintf
                   "%s; %s is a reference type, and a list never holds a settled owner, so it is \
                    written %s for a list of owners or %s for a list of references"
                   fills (quote (Ty.to_string x)) (quote ("^" ^ Ty.to_string x)) (quote ("&" ^ Ty.to_string x)))
          | Field_slot, Ty.Roaming _ ->
              report i at
                (Cite.spec "generics.md" [ "3.10" ] @@ Printf.sprintf
                   "%s; a field is never declared roaming (memory.md §2.8.1), so it never takes a \
                    `^` type: write %s"
                   fills (quote (Ty.to_string (Ty.strip_mode x))))
          (* A parameter the type writes `&` on takes neither mark: an `&`
             of an `&` is no type, and no type carries `^` and `&` together
             (syntax.md §2.3), so either is a wrong-kind argument. *)
          | Under_reference, Ty.Reference _ ->
              report i at
                (Cite.spec "generics.md" [ "3.10" ] @@ Printf.sprintf
                   "%s, which makes it a wrong-kind argument: the type writes `&` on that \
                    parameter, and an `&` of an `&` is no type; write %s"
                   fills (quote (Ty.to_string (Ty.strip_mode x))))
          | Under_reference, Ty.Roaming _ ->
              report i at
                (Cite.spec "generics.md" [ "3.10" ] @@ Printf.sprintf
                   "%s, which makes it a wrong-kind argument: the type writes `&` on that \
                    parameter, and no type carries `^` and `&` together; write %s"
                   fills (quote (Ty.to_string (Ty.strip_mode x))))
          (* Default: every other argument, a new type included, takes the mark it is written with. *)
          | _ -> ())
      | Some (Ty.Number _, _) | None -> ())
    reached

(* [t] as its arguments were written, marks included: once applied, a
   closed `^X` argument is the type itself ([Ty.owner_args]), so the
   applied type would print an unmarked list of owners as if marked. *)
let written_spelling (t : Ty.t) (args : (Ty.arg * Span.t) list) =
  let head =
    match t with
    | Ty.Named (tid, _) -> Some (tid.Ty.package ^ "$" ^ tid.Ty.name)
    | Ty.Intrinsic { namespace; name; _ } -> Some ("@" ^ namespace ^ "$" ^ name)
    (* Default: only a named or intrinsic type is written with arguments. *)
    | _ -> None
  in
  match (head, args) with
  | Some h, _ :: _ -> h ^ "[" ^ String.concat ", " (List.map (fun (a, _) -> Ty.arg_to_string a) args) ^ "]"
  | Some _, [] | None, _ -> Ty.to_string t

(* Marks are checked once every type is defined, as kinds are. [reached]
   gives what each parameter of the type reaches; by default the head of
   [t]'s. *)
let check_marks ?reached ?shown env ~verb (t : Ty.t) (args : (Ty.arg * Span.t) list) =
  let run () =
    let reached = match reached with Some r -> r () | None -> reached_by env t in
    report_marks env ~verb ~reached ~shown:(match shown with Some s -> s | None -> written_spelling t args) args
  in
  match Type_table.deferred (Env.types env) with
  | Some deferred -> Queue.push run deferred.marked_args
  | None -> run ()

(* What each parameter of an alias reaches through its target, which is
   expanded where the alias is written (types.md §5.2): the target's own
   arguments were checked where the alias is declared, and an argument
   that fills a parameter the target passes on is checked here. *)
let alias_reaches env (params : Ty.param list) (target : Ty.t) =
  List.filter_map
    (fun ((q : Ty.param), r, path) ->
      Option.map (fun i -> (i, r, path)) (List.find_index (fun (x : Ty.param) -> x.Ty.id = q.Ty.id) params))
    (reaches_in env ~visiting:[] ~top:false [] target)

(* ---------------------------------------------------------------------- *)
(* Resolution                                                             *)
(* ---------------------------------------------------------------------- *)

(* The declaration or parameter a type name refers to, before any arguments
   are applied. *)
type head =
  | Declared of decl
  | Intrinsic_type of Intrinsics.type_info
  | Concept_type of Intrinsic.concept
  (* A parameter, or the type a parameter stands for inside an instance. *)
  | Bound of Ty.arg
  (* `Synth.Dsp` or `T.Rifle`: an associated alias of the type [owner]
     names, found once [owner] is resolved ([apply]). *)
  | Member_of of N.Name_type.t * N.Name.t
  | Unknown

(* The alias `Type.Member` the home package of [tid] declares. *)
let associated_decl env (tid : Ty.type_id) m =
  List.find_opt
    (fun (d : decl) -> match d.kind with Type_decl { owner = Some _; _ } -> true | _ -> false)
    (package_types env tid.Ty.package (tid.Ty.name ^ "." ^ m))

let param_arg (p : Ty.param) =
  match p.kind with
  | Ty.Type_kind -> Ty.Type (Ty.Param p)
  | Ty.Number_kind -> Ty.Number (Ty.Number_param p)

(* The type [d] declares, with its own parameters as its arguments. None for
   an alias. *)
let declared_type env (d : decl) =
  Type_table.type_info (Env.types env) d.id
  |> Option.map (fun (info : type_info) -> (Ty.Named (info.tid, List.map param_arg info.params), info.params))

(* The type a head names before any arguments: a generic type written bare,
   with its parameters, which a call then infers (generics.md §5.1). None for
   a head that names no type declaration. *)
let bare_type env = function
  | Declared d -> declared_type env d
  | Intrinsic_type info ->
      let params = List.map2 (fun k of_kind -> Env.fresh_param env ~name:"_" ~kind:k ~of_kind) info.params info.of_kinds in
      Some (Ty.Intrinsic { namespace = info.namespace; name = info.name; args = List.map param_arg params }, params)
  | Member_of _ | Bound _ | Concept_type _ | Unknown -> None

(* The type parameter that [text] names in [scope]: one that the verb around
   it declares, then one of the package's header, then one of the header of the
   type being declared, which stands for itself there. *)
let written_parameter scope text =
  let of_type_header () =
    match List.assoc_opt text scope.params with
    | Some (Ty.Type (Ty.Param p)) -> Some p
    (* Default: any other argument, a new type included, fills a parameter. *)
    | _ -> None
  in
  List.find_map (fun find -> find ())
    [ (fun () -> List.assoc_opt text scope.generics); (fun () -> List.assoc_opt text scope.file.header); of_type_header ]

(* Records the type [ty] for the language server where [member], written after
   the type [owner], is a completion's placeholder. [ty] is the type [owner]
   names, with the parameters [open_] when it is generic and written bare. *)
let probe_type_member env scope (owner : N.Name_type.t) (member : N.Name.t) ?(open_ = []) ty =
  if Uses.is_placeholder (Env.uses env) member.N.Name.text then
    let parameter =
      match owner.N.Name_type.node with
      | N.Name_type.Ident id -> written_parameter scope id.N.Name.text
      | N.Name_type.Qualified _ | N.Name_type.Intrinsic _ | N.Name_type.Member _ -> None
    in
    let ty = match parameter with Some p -> Ty.Veiled p | None -> ty in
    Uses.probe (Env.uses env) member.N.Name.span (Uses.Type_member_of { ty; open_; package = scope.file.package })

let resolve_head env scope (name : N.Name_type.t) : head =
  let span = name.N.Name_type.span in
  match name.N.Name_type.node with
  | N.Name_type.Member { owner; member } -> ignore scope; Member_of (owner, member)
  | N.Name_type.Ident id -> (
      let text = id.N.Name.text in
      if Uses.is_placeholder (Env.uses env) text then
        Uses.probe (Env.uses env) id.N.Name.span
          (Uses.Type_in { params = List.map fst scope.params; package = scope.file.package; path = scope.file.path });
      match List.assoc_opt text scope.params with
      | Some arg ->
          Uses.parameter (Env.uses env) ~generics:scope.generics ~header:scope.file.header id.N.Name.span text arg;
          Bound arg
      | None -> (
          match lookup_types env scope.file text with
          | d :: _ ->
              Uses.add (Env.uses env) id.N.Name.span (Uses.Decl d.id);
              Declared d
          | [] ->
              let hint = missing_import_hint env scope.file text ~members:(package_types env) in
              error env span (Printf.sprintf "no type named %s is in scope%s" (quote text) hint);
              Unknown))
  | N.Name_type.Qualified { package = q; args = written; ident } -> (
      match Package_instances.qualified env scope.file q written ident.N.Name.text ~members:(package_types env) with
      | Error (where, message) ->
          error env where message;
          Unknown
      | Ok (pkg, found, reachable) -> (
          Uses.add (Env.uses env) q.N.Name.span (Uses.Package pkg);
          match (found, reachable) with
          | _, d :: _ ->
              Uses.add (Env.uses env) ident.N.Name.span (Uses.Decl d.id);
              Declared d
          | _ :: _, [] ->
              error env span
                (Messages.private_to ~package:pkg ident.N.Name.text);
              Unknown
          | [], _ ->
              error env span
                (Printf.sprintf "the package %s has no type %s" (quote pkg)
                   (quote ident.N.Name.text));
              Unknown))
  | N.Name_type.Intrinsic { package = ns; ident } -> (
      let ns = ns.N.Name.text and text = ident.N.Name.text in
      if Uses.is_placeholder (Env.uses env) text then
        Uses.probe (Env.uses env) ident.N.Name.span
          (Uses.Type_in { params = List.map fst scope.params; package = scope.file.package; path = scope.file.path });
      match (Intrinsic.concept_of ns text, Intrinsics.find_type ns text) with
      (* `@kinds$Either` and `@kinds$Equal` are kinds (generics.md §3.3),
         never types. *)
      | None, None when Option.is_some (Ty.intrinsic_kind ~namespace:ns text) ->
          let spelling = "@" ^ ns ^ "$" ^ text in
          Uses.add (Env.uses env) span (Uses.Intrinsic spelling);
          error env span
            (Cite.specs [ ("generics.md", [ "3.3" ]); ("syntax.md", [ "2.11" ]) ] @@ Printf.sprintf
               "`%s` is a kind, the type of a type, and a kind is never storage; a verb introduces \
                a parameter of it, as in `x T %s`" spelling spelling);
          Unknown
      | Some c, _ ->
          Uses.add (Env.uses env) span (Uses.Intrinsic ("@" ^ ns ^ "$" ^ text));
          Concept_type c
      | None, Some t ->
          Uses.add (Env.uses env) span (Uses.Intrinsic ("@" ^ ns ^ "$" ^ text));
          Intrinsic_type t
      | None, None ->
          error env span (Printf.sprintf "no intrinsic type %s" (quote ("@" ^ ns ^ "$" ^ text)));
          Unknown)

(* ---------------------------------------------------------------------- *)
(* Kinds                                                                  *)
(* ---------------------------------------------------------------------- *)

(* The largest number of kind expressions one kind declaration may expand to. A declared kind is
   expanded where it is written, so `kind K2 = K1 and K1;` doubles what
   `K1` expands to, and a short chain of such declarations would make every
   walk over a kind exponential in the chain's length. *)
let kind_limit = 1024

(* The size of a kind built on one past [kind_limit], which stands for
   every type and is reported at that one declaration alone. *)
let past_limit = max_int

(* The kind of [k] as written (generics.md §3.3): `Type`, `#Type`, a declared
   kind's name, or two kinds joined by `and` or `or`. A declared kind is
   expanded where it is written, as an alias is (types.md §5.2), and keeps
   its name for messages. [visiting] holds the kind declarations being
   expanded: meeting one again closes a cycle, which [check_kind_decls]
   reports once at the declaration, so here it stands for every type.
   [on_cycle] hears of each such meeting. *)
let rec kind_expr ?(visiting = []) ?(on_cycle = fun (_ : int) -> ()) env scope (k : N.Kind.t) : Ty.kind_expr =
  let e, _, _ = kind_sized ~visiting ~on_cycle env scope k in
  e

(* [kind_expr] with the number of kinds the result holds, and whether its
   expansion met a cycle. *)
and kind_sized ~visiting ~on_cycle env scope (k : N.Kind.t) : Ty.kind_expr * int * bool =
  let go = kind_sized ~visiting ~on_cycle env scope in
  let join make a b =
    let a, m, ca = go a and b, n, cb = go b in
    (make a b, (if m = past_limit || n = past_limit then past_limit else min (kind_limit + 1) (1 + m + n)), ca || cb)
  in
  match k.N.Kind.node with
  | N.Kind.Value -> (Ty.Value_kind, 1, false)
  | N.Kind.Reference -> (Ty.Reference_kind, 1, false)
  | N.Kind.And (a, b) -> join (fun a b -> Ty.And_kind (a, b)) a b
  | N.Kind.Or (a, b) -> join (fun a b -> Ty.Or_kind (a, b)) a b
  (* `@kinds$Either` and `@kinds$Equal`, the compiler's as `Type` and
     `#Type` are (syntax.md §2.7). *)
  | N.Kind.Named { N.Name_type.node = N.Name_type.Intrinsic { package = ns; ident }; span } -> (
      let spelling = "@" ^ ns.N.Name.text ^ "$" ^ ident.N.Name.text in
      match Ty.intrinsic_kind ~namespace:ns.N.Name.text ident.N.Name.text with
      | Some k ->
          Uses.add (Env.uses env) span (Uses.Intrinsic spelling);
          (k, 1, false)
      | None ->
          error env span
            (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
               "%s is not a kind: a type parameter's concept is `Type`, `#Type`, `@kinds$Either`, \
                `@kinds$Equal` or a declared kind"
               (quote spelling));
          (Ty.Error_kind, 1, false))
  (* A bare `Either` or `Equal` that nothing in scope declares: the
     compiler's own are `@kinds$Either` and `@kinds$Equal`, and `core`
     declares the bare names for them. *)
  | N.Kind.Named { N.Name_type.node = N.Name_type.Ident { N.Name.text; _ }; span }
    when List.mem_assoc text Ty.intrinsic_kinds && (not (List.mem_assoc text scope.params)) && lookup_types env scope.file text = [] ->
      error env span
        (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
           "no kind named `%s` is in scope: the compiler provides `@kinds$%s`, and `core` declares \
            `kind %s = @kinds$%s;`"
           text text text text);
      (Ty.Error_kind, 1, false)
  | N.Kind.Named n -> (
      match resolve_head env scope n with
      | Declared ({ kind = Kind_decl _; _ } as d) -> kind_decl ~visiting ~on_cycle env d
      | Unknown -> (Ty.Error_kind, 1, false)
      (* Default: a type, an intrinsic, a concept type or a parameter, a new
         head included, is no kind. *)
      | _ ->
          error env n.N.Name_type.span
            (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
               "%s is not a kind: a type parameter's concept is `Type`, `#Type`, `@kinds$Either`, \
                `@kinds$Equal` or a declared kind"
               (quote (name_type_text n)));
          (Ty.Error_kind, 1, false))

(* A kind declaration [d] expanded, once per compilation unless its
   expansion meets a cycle. One past [kind_limit] is [Ty.Error_kind], as
   an unresolved kind is, so the declarations built on it stay small, and
   [check_kind_decls] reports the first of them. *)
and kind_decl ~visiting ~on_cycle env (d : decl) =
  let memo = Type_table.kinds (Env.types env) in
  match (Hashtbl.find_opt memo d.id, d.kind) with
  | Some (e, n, _), _ -> (e, n, false)
  | None, _ when List.mem d.id visiting ->
      on_cycle d.id;
      (Ty.Error_kind, 1, true)
  | None, Kind_decl { name; value } ->
      let inner, n, cyclic = kind_sized ~visiting:(d.id :: visiting) ~on_cycle env (scope_of d.file) value in
      let e, size, first =
        if n = past_limit then (Ty.Error_kind, past_limit, false)
        else if 1 + n > kind_limit then (Ty.Error_kind, past_limit, true)
        else (Ty.Declared_kind ({ Ty.package = d.package; name = name.N.Name.text }, inner), 1 + n, false)
      in
      if not cyclic then Hashtbl.replace memo d.id (e, size, first);
      (e, size, cyclic)
  (* Default: only a kind declaration is expanded here. *)
  | None, _ -> (Ty.Error_kind, 1, false)

(* Whether a kind written as [k] declares nothing that no type satisfies,
   apart from a declared kind it names, which its own declaration reports,
   and a kind that failed to resolve, which is reported where it fails. *)
let rec unsatisfiable_here (k : Ty.kind_expr) =
  let empty k = Ty.kind_sides k = (false, false) && not (Ty.has_error_kind k) in
  match k with
  | Ty.Declared_kind _ -> false
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> false
  | Ty.And_kind (a, b) | Ty.Or_kind (a, b) ->
      unsatisfiable_here a || unsatisfiable_here b
      || (empty k && not (declared_empty a || declared_empty b))

and declared_empty = function
  | Ty.Declared_kind (_, inner) -> Ty.kind_sides inner = (false, false)
  | Ty.And_kind (a, b) | Ty.Or_kind (a, b) -> declared_empty a && declared_empty b
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> false

(* The kind of a parameter as introduced: resolved, and reported where it
   is written when no type can satisfy it (generics.md §3.3). *)
let written_kind env scope (k : N.Kind.t) =
  let resolved = kind_expr env scope k in
  if unsatisfiable_here resolved then
    error env k.N.Kind.span
      (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
         "no type satisfies %s: every type is a value type or a reference type, never both"
         (quote (Ty.kind_to_string resolved)));
  resolved

(* An integer literal's value. A `'` only separates groups of digits. *)
let integer_value text =
  int_of_string_opt (String.concat "" (String.split_on_char '\'' text))

let parse_number env span text =
  match integer_value text with
  | Some n -> Ty.Known n
  | None ->
      error env span (Printf.sprintf "%s is not a number this compiler can represent" (quote text));
      Ty.Known 0

(* `^T` over a type parameter filled with a value type is an ordinary value
   (memory.md §2.1). In an instance [T] already stands for its argument, so
   the `^` written over it marks nothing and the type is the plain value,
   as it is over `T.Item`, an associated alias reached through the parameter;
   every other `^` is a roaming owner, checked as one. In a declaration [T]
   stands for itself, and `T.Item` may still be a concrete type, as under
   `alias Source.Item = Int;`: a `^` over a value type is wrong there in
   every instance, so it is checked and reported at the declaration. *)
let roaming env scope span (inner : N.Type_expr.t) (t : Ty.t) : Ty.t =
  let rec root_param (name : N.Name_type.t) =
    match name.N.Name_type.node with
    | N.Name_type.Ident id -> List.assoc_opt id.N.Name.text scope.params
    | N.Name_type.Member { owner; _ } -> root_param owner
    | N.Name_type.Qualified _ | N.Name_type.Intrinsic _ -> None
  in
  let over =
    match inner.N.Type_expr.node with
    | N.Type_expr.Path { name; generics = [] } -> root_param name
    | _ -> None
  in
  match over with
  | Some (Ty.Type (Ty.Param _ | Ty.Veiled _)) -> roaming_owner ~declaration:true env span t
  (* Default: the parameter stands for the concrete type that fills it, a new one included. *)
  | Some _ when is_value env t -> t
  (* Default: a reference type that fills the parameter, or a type written over no parameter, keeps
     its `^`. *)
  | _ -> roaming_owner env span t

(* A type that fills a type parameter, written in `[ ]` or passed to a call
   as an argument: a type parameter is never filled with a roaming owner, so
   `ListRef[^Box]` and `pick(^Box)` are both reported (syntax.md §2.3). A
   roaming type is reported once, as [Ty.Error], so nothing that holds it
   reports it again. A roaming type over a type that failed to resolve was
   reported already. *)
let type_argument ?(call = false) env span (t : Ty.t) =
  match t with
  (* A call passes `^X` in the open to an explicit `^T` parameter, which
     fills `T` with `X` (generics.md §3.10); overload resolution determines
     whether a parameter takes it. *)
  | Ty.Roaming _ when call -> t
  (* In `[ ]`, `^X` marks the objects a reference type holds as roaming
     owners (generics.md §3.10, syntax.md §2.3), and the storage that
     receives it checks the mark ([check_marks]). Over a type parameter the
     mark is written only on a parameter of a kind within `#Type`. *)
  | Ty.Roaming (Ty.Param p | Ty.Veiled p) when not (Ty.within_reference p.Ty.of_kind) ->
      error env span
        (Cite.spec "generics.md" [ "3.10" ] @@ Printf.sprintf
           "%s marks the type parameter %s, whose kind %s a value type satisfies; `^` in a type \
            argument marks only a reference type's objects as roaming owners, so the parameter's \
            kind is within `#Type`"
           (quote (Ty.to_string t)) (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)));
      Ty.Error
  (* Default: any other type argument, a new type included, stands as written. *)
  | t -> t

(* [param] is set on a value parameter's own type, the only place a marked
   introduction may stand inside type arguments: as its `@concepts$Array`'s
   element (generics.md §8.4). *)
let rec resolve ?(param = false) env scope (te : N.Type_expr.t) : Ty.t =
  let span = te.N.Type_expr.span in
  match te.N.Type_expr.node with
  | N.Type_expr.Reference inner ->
      reference_to env span (resolve env scope inner)
  | N.Type_expr.Roaming inner -> roaming env scope span inner (resolve env scope inner)
  | N.Type_expr.Verb v -> Ty.Verb (verb_type env scope v)
  | N.Type_expr.Path { name; generics } -> apply ~param env scope span (resolve_head env scope name) name generics

and generic_arg ?(element = false) env scope (a : N.Generic_arg.t) : Ty.arg =
  let span = a.N.Generic_arg.span in
  match a.N.Generic_arg.node with
  | N.Generic_arg.Type t ->
      Ty.Type (type_argument env span (resolve env scope t))
  | N.Generic_arg.Number text -> Ty.Number (parse_number env span text)
  | N.Generic_arg.NumberRef n -> (
      match List.assoc_opt n.N.Name.text scope.params with
      | Some (Ty.Number _ as number) ->
          Uses.parameter (Env.uses env) ~generics:scope.generics ~header:scope.file.header n.N.Name.span n.N.Name.text number;
          number
      | Some (Ty.Type _) ->
          error env span (Printf.sprintf "%s is a type parameter, not a number" (quote n.N.Name.text));
          Ty.Number (Ty.Known 0)
      | None ->
          error env span
            (Printf.sprintf "no number parameter named %s is in scope" (quote n.N.Name.text));
          Ty.Number (Ty.Known 0))
  | N.Generic_arg.Inferred p -> (
      let name = p.N.Param.name.N.Name.text in
      if Option.is_none scope.signature then begin
        error env span
          (Printf.sprintf
             "%s introduces a parameter, which only a verb signature may do; a \
              type lists its parameters in its `[ ]` header"
             (quote name));
        Ty.Type Ty.Error
      end
      else
        match Option.map param_arg (introduced scope name) with
        | Some arg -> arg
        | None -> Ty.Type Ty.Error)
  (* A verb reaches a type that holds references or roaming owners through
     a nested type that writes the mark, `ListRef[&T #Type]`, whose `T`
     stays an object type (generics.md §3.10). As the element of a
     parameter's `@concepts$Array` the mark is the mode each element is
     passed in (§8.4). *)
  | N.Generic_arg.Moded t ->
      if element then Ty.Type (param_type env scope t)
      else if Option.is_some scope.signature then Ty.Type (type_argument env span (param_type env scope t))
      else begin
        error env span
          "a marked introduction is written only in a verb's signature, where `[&T #Type]` \
           introduces `T` as the object type of the references a type holds";
        Ty.Type Ty.Error
      end

(* Arguments against the parameters they fill: one each, of the parameter's [Ty.kind]
   (generics.md §4.2). *)
and apply_args env scope span what (kinds : Ty.kind list) generics =
  let args = List.map (generic_arg env scope) generics in
  if List.length args <> List.length kinds then begin
    error env span
      (Printf.sprintf "%s takes %d type argument%s, and %d %s written" what
         (List.length kinds)
         (if List.length kinds = 1 then "" else "s")
         (List.length args)
         (if List.length args = 1 then "was" else "were"));
    None
  end
  else begin
    let ok = ref true in
    List.iter2
      (fun kind (arg, (g : N.Generic_arg.t)) ->
        match (kind, arg) with
        | Ty.Type_kind, Ty.Number _ ->
            ok := false;
            error env g.N.Generic_arg.span (Printf.sprintf "%s expects a type here, not a number" what)
        | Ty.Number_kind, Ty.Type t when t <> Ty.Error ->
            ok := false;
            error env g.N.Generic_arg.span (Printf.sprintf "%s expects a number here, not a type" what)
        | _ -> ())
      kinds
      (List.combine args generics);
    if !ok then Some args else None
  end

and apply ?(param = false) env scope span head (name : N.Name_type.t) generics : Ty.t =
  match head with
  | Unknown -> Ty.Error
  | Member_of (owner, member) ->
      if generics <> [] then
        error env span
          (Cite.spec "types.md" [ "3.4" ] "an associated alias takes no type arguments: it names one type");
      let owner_head = resolve_head env scope owner in
      let t = apply env scope owner.N.Name_type.span owner_head owner [] in
      let bare =
        match owner_head with
        | Declared d -> declared_type env d
        | Intrinsic_type _ | Member_of _ | Bound _ | Concept_type _ | Unknown -> None
      in
      let named, open_ = Option.value ~default:(t, []) bare in
      probe_type_member env scope owner member ~open_ named;
      associated_member env scope span name t member
  | Bound (Ty.Type t) ->
      if generics <> [] then
        error env span "a type parameter takes no type arguments";
      t
  | Bound (Ty.Number _) ->
      error env span "a number parameter is not a type";
      Ty.Error
  | Intrinsic_type info -> (
      match apply_args env scope span (quote ("@" ^ info.namespace ^ "$" ^ info.name)) info.params generics with
      | Some args ->
          let t = Ty.Intrinsic { namespace = info.namespace; name = info.name; args } in
          check_kinds env span t (arg_spans args generics);
          check_marks env ~verb:(in_verb scope) t (arg_spans args generics);
          Ty.owner_args t
      | None -> Ty.Error)
  | Concept_type c -> concept ~param env scope span c generics
  | Declared d -> (
      match Type_table.type_info (Env.types env) d.id with
      | Some info -> (
          let kinds = List.map (fun (p : Ty.param) -> p.kind) info.params in
          match apply_args env scope span (quote info.tid.name) kinds generics with
          | Some args ->
              let t = Ty.Named (info.tid, args) in
              check_kinds env span t (arg_spans args generics);
              check_marks env ~verb:(in_verb scope) t (arg_spans args generics);
              Ty.owner_args t
          | None -> Ty.Error)
      | None -> (
          match Type_table.alias_info (Env.types env) d.id with
          | Some alias -> apply_alias env scope span d name alias generics
          | None ->
              (match d.kind with
              | Kind_decl _ ->
                  error env span
                    (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
                       "%s is a kind, a concept type whose values are types, and a kind is never \
                        storage; a verb introduces a parameter of it, as in `x T %s`"
                       (quote (name_type_text name)) (name_type_text name))
              (* Default: any other declaration without a type's or alias's entry was reported
                 where it is declared. *)
              | _ -> ());
              Ty.Error))

(* `Synth.Dsp`: the alias the home package of [t] declares on it
   (types.md §3.4); `T.Rifle`, for [T] of kind `Shooter`: `Int` under
   `alias Shooter.Rifle = Int;`, or a type parameter of kind `Weapon` under
   `alias Shooter.Rifle = Weapon;`, veiled in a generic body as [T] is
   (generics.md §3.8). *)
and associated_member env scope span name (t : Ty.t) (member : N.Name.t) =
  let m = member.N.Name.text in
  let r = requirements env in
  let no_alias (p : Ty.param) =
    (* A kind that failed to resolve was reported at its declaration. The
       error is judged by the kind of [p], never by the type an instance
       fills it with, so it is kept when an instance resolves the alias
       (generics.md §3.8). *)
    if not (Ty.has_error_kind p.Ty.of_kind) then
      veiled_error env member.N.Name.span
        (Cite.spec "generics.md" [ "3.8"; "3.11" ] @@ Printf.sprintf
           "the kind of %s, %s, requires no associated alias %s, and a generic declaration \
            names through a parameter only the aliases its kind requires"
           (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)) (quote m))
  in
  let through (p : Ty.param) ~veiled =
    match r.Env.member_param p m with
    | Some t ->
        (* Before pass 4 has built the requirements, `A or B` compares
           `Weapon` in `alias A.Item = Weapon;` with the kind `B.Item`
           names as if neither had requirements of its own, so a type definition's `T.Item` is checked again once
           they are known. *)
        if not r.Env.ready then
          Queue.push (fun () -> if Option.is_none (r.Env.member_param p m) then no_alias p) r.Env.pending;
        (match t with
        | Ty.Param q when veiled -> Ty.Veiled q
        (* Default: the exact type an alias requirement names, or the derived
           parameter outside a generic body, is the type itself. *)
        | t -> t)
    | None ->
        no_alias p;
        Ty.Error
  in
  match t with
  | Ty.Error -> Ty.Error
  | Ty.Param p -> through p ~veiled:false
  | Ty.Veiled p -> through p ~veiled:true
  | Ty.Named (tid, _) -> (
      match associated_decl env tid m with
      | Some d ->
          Uses.add (Env.uses env) member.N.Name.span (Uses.Decl d.id);
          (* A `_` alias is private to its type's home package, as any
             alias is (packages.md §4.1). *)
          if is_private m && not (String.equal d.package scope.file.package) then
            error env member.N.Name.span (Messages.private_to ~package:d.package (decl_name d));
          apply env scope span (Declared d) name []
      | None ->
          error env member.N.Name.span
            (Cite.spec "types.md" [ "3.4" ] @@ Printf.sprintf "%s declares no associated alias %s"
               (quote tid.Ty.name) (quote m));
          Ty.Error)
  (* Default: an intrinsic, a reference, a concept or a function type, a new
     one included, has no associated aliases. *)
  | _ ->
      error env member.N.Name.span
        (Cite.spec "types.md" [ "3.4" ] @@ Printf.sprintf "%s declares no associated alias %s"
           (quote (Ty.to_string t)) (quote m));
      Ty.Error

(* An alias applied to its arguments: its target, with them in place. The
   target was checked where the alias is declared, so only the arguments
   are checked here, against the kinds of the parameters and the storage they reach through
   the target. *)
and apply_alias env scope span d (name : N.Name_type.t) alias generics =
  let kinds = List.map (fun (p : Ty.param) -> p.kind) alias.alias_params in
  match apply_args env scope span (quote (decl_name d)) kinds generics with
  | Some args ->
      let target = alias_target env alias in
      let t = Ty.instantiate alias.alias_params args target in
      if generics <> [] then begin
        check_alias_kinds env span (decl_name d) alias.alias_params t (arg_spans args generics);
        check_marks env ~verb:(in_verb scope)
          ~reached:(fun () -> alias_reaches env alias.alias_params target)
          ~shown:(name_type_text name) t (arg_spans args generics)
      end;
      t
  | None -> Ty.Error

and arg_spans args (generics : N.Generic_arg.t list) =
  List.combine args (List.map (fun (g : N.Generic_arg.t) -> g.N.Generic_arg.span) generics)

and concept ~param env scope span c generics : Ty.t =
  let args () = List.map (generic_arg env scope) generics in
  let expect n =
    if List.length generics <> n then begin
      error env span
        (Printf.sprintf "%s takes %d argument%s" (quote (Intrinsic.concept_spelling c)) n
           (if n = 1 then "" else "s"));
      false
    end
    else true
  in
  match c with
  | Intrinsic.Int_concept -> if expect 0 then Ty.Concept Ty.Integer_lit else Ty.Error
  | Intrinsic.Float_concept -> if expect 0 then Ty.Concept Ty.Decimal_lit else Ty.Error
  | Intrinsic.String_concept -> if expect 0 then Ty.Concept Ty.Text_lit else Ty.Error
  (* The type argument names the type of the value each run of the block
     receives. It names a type that the rest of the signature fixes, and
     never introduces a parameter (syntax.md §2.12, generics.md §5.5). *)
  | Intrinsic.Block_concept -> (
      match Introductions.first_in generics with
      | Some (text, at) ->
          error env at
            (Cite.spec "generics.md" [ "4.4"; "5.5" ] @@ Printf.sprintf
               "%s introduces a parameter, and a block's type argument introduces none: \
                introduce it at a value parameter"
               (quote text));
          Ty.Error
      | None -> (
          match args () with
          | [ Ty.Type t ] -> Ty.Concept (Ty.Block t)
          | _ ->
              error env span
                (Cite.spec "control-flow.md" [ "2.1" ] "`@concepts$Block` takes one type argument, the type of the value its \
                 callee passes each run; a verb with none to pass declares \
                 `@concepts$Block[@primitives$Unit]`");
              Ty.Error))
  | Intrinsic.Array_concept -> (
      let args =
        List.mapi (fun i g -> generic_arg ~element:(param && i = 0) env scope g) generics
      in
      match args with
      | [ Ty.Type t; Ty.Number n ] -> Ty.Concept (Ty.Array_lit (t, n))
      | _ ->
          error env span "`@concepts$Array` takes a type and a number";
          Ty.Error)
  | Intrinsic.Map_concept -> (
      match args () with
      | [ Ty.Type k; Ty.Type v ] -> Ty.Concept (Ty.Map_lit (k, v))
      | _ ->
          error env span "`@concepts$Map` takes two types";
          Ty.Error)

and verb_type env scope (v : N.Verb_type.t) : Ty.verb =
  match v.N.Verb_type.node with
  | N.Verb_type.Func { params; ret_type } ->
      let ret, abort = ret_type_of env scope ret_type in
      { Ty.this_ = None; params = List.map (param_type env scope) params; ret; abort; is_mut = false }
  | N.Verb_type.Meth { this_type; params; ret_type; is_mut } ->
      let ret, abort = ret_type_of env scope ret_type in
      {
        Ty.this_ = Some (resolve env scope this_type);
        params = List.map (param_type env scope) params;
        ret;
        abort;
        is_mut;
      }

and ret_type_of env scope (r : N.Ret_type.t) =
  match r.N.Ret_type.node with
  | N.Ret_type.Safe t -> (resolve env scope t, None)
  | N.Ret_type.Abort { ok; abort } -> (resolve env scope ok, Some (resolve env scope abort))
  | N.Ret_type.Introduced { name; concept; mode } ->
      (* The introduction reads as one in a parameter slot does. *)
      ( param_type env scope
          { N.Param_type.node = N.Param_type.InferredType { name; concept; mode }; span = r.N.Ret_type.span },
        None )

and param_type env scope (p : N.Param_type.t) : Ty.t =
  match p.N.Param_type.node with
  | N.Param_type.Concrete t -> resolve ~param:true env scope t
  | N.Param_type.Concept { N.Concept.node = N.Concept.Kind _; _ } -> Ty.Concept Ty.Type_value
  (* Only a type's header entry is written this way, and the grammar builds
     such an entry nowhere else. *)
  | N.Param_type.Concept { N.Concept.node = N.Concept.Named _; _ } -> Ty.Error
  | N.Param_type.InferredType { name; mode; _ } -> (
      if Option.is_none scope.signature then begin
        error env p.N.Param_type.span
          (Cite.spec "generics.md" [ "9" ] @@ Printf.sprintf
             "%s introduces a parameter, and only a named verb may: a generic \
              function value is not specified"
             (quote name.N.Name.text));
        Ty.Error
      end
      else
        match Option.map param_arg (introduced scope name.N.Name.text) with
        | Some (Ty.Type t) -> (
            match mode with
            | N.Mode.Plain -> t
            | N.Mode.Roaming -> roaming_owner env p.N.Param_type.span t
            | N.Mode.Reference -> reference_to env p.N.Param_type.span t)
        | _ -> Ty.Error)

(* An alias is expanded where it is written (sem-D5), so it has no identity of
   its own; resolving one that leads back to itself would never end. *)
and alias_target env (alias : alias_info) =
  match alias.target with
  | Some t -> t
  | None ->
      if alias.resolving then begin
        error env alias.alias_decl.span
          (Printf.sprintf "the alias %s is defined in terms of itself"
             (quote (decl_name alias.alias_decl)));
        alias.target <- Some Ty.Error;
        Ty.Error
      end
      else begin
        alias.resolving <- true;
        let t =
          match alias.alias_decl.kind with
          | Type_decl { value = { N.Type_or_moulded.node = N.Type_or_moulded.Raw te; _ }; _ } ->
              let params =
                List.map (fun (p : Ty.param) -> (p.name, param_arg p)) alias.alias_params
              in
              resolve env (scope ~params alias.alias_decl.file) te
          | _ -> Ty.Error
        in
        alias.resolving <- false;
        match alias.target with
        | None ->
            alias.target <- Some t;
            t
        | Some t -> t
      end

(* ---------------------------------------------------------------------- *)
(* Pass 3                                                                 *)
(* ---------------------------------------------------------------------- *)

(* A type's `[ ]` header declares its parameters in one scope, which
   reports a duplicate, dropped from the type, and a parameter that reuses
   a package member or an imported name of the type's file (lexical.md
   §4.5). *)
let header_params env file (params : N.Generic_param.t list) =
  let scope : unit Scope.t = Scope.create file in
  List.filter_map
    (fun (g : N.Generic_param.t) ->
      let name = g.N.Generic_param.name.N.Name.text in
      let types = match g.N.Generic_param.type_.N.Concept.node with N.Concept.Kind _ -> true | N.Concept.Named _ -> false in
      if not (Scope.declare_generic env scope ~types g.N.Generic_param.name) then None
      else begin
        let kind, of_kind =
          match g.N.Generic_param.type_.N.Concept.node with
          | N.Concept.Kind k -> (Ty.Type_kind, written_kind env (scope_of file) k)
          | N.Concept.Named n ->
              if not (is_integer_concept n) then
                error env g.N.Generic_param.type_.N.Concept.span
                  (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
                     "a type's `[ ]` header holds kinds and `@concepts$Int` \
                      parameters, and %s is neither"
                     (quote (name_type_text n)));
              (Ty.Number_kind, Ty.Value_kind)
        in
        let p = Env.fresh_param env ~name ~kind ~of_kind in
        Uses.param (Env.uses env) ~declaration:true g.N.Generic_param.name.N.Name.span p;
        Some p
      end)
    params

(* Every kind declaration, resolved once so that a kind defined in terms of
   itself, or one that no type satisfies, is reported at its declaration
   (generics.md §3.3). *)
let check_kind_decls env () =
  List.iter
    (fun pkg_name ->
      let pkg = package env pkg_name in
      List.iter
        (fun (d : decl) ->
          match d.kind with
          | Kind_decl { name; value } ->
              let cycle = ref false in
              let declared, _, _ = kind_decl ~visiting:[] ~on_cycle:(fun id -> if id = d.id then cycle := true) env d in
              (* What the declaration's value expands to, without the name it gives it. *)
              let resolved = match declared with Ty.Declared_kind (_, inner) -> inner | k -> k in
              let oversized = match Hashtbl.find_opt (Type_table.kinds (Env.types env)) d.id with Some (_, _, o) -> o | None -> false in
              if !cycle then
                error env name.N.Name.span
                  (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
                     "the kind %s is defined in terms of itself" (quote name.N.Name.text))
              else if oversized then
                error env name.N.Name.span
                  (Printf.sprintf
                     "the kind %s expands to more than %d kinds, since each declared kind it names is \
                      written out in full where it is named; name fewer kinds, or the same kind fewer times"
                     (quote name.N.Name.text) kind_limit)
              else if unsatisfiable_here resolved then
                error env value.N.Kind.span
                  (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf
                     "no type satisfies %s: every type is a value type or a reference type, never both"
                     (quote (Ty.kind_to_string resolved)))
          (* Default: every other declaration declares no kind. *)
          | Type_decl _ | Constant _ | Constant_requirement _ | Alias_requirement _ | Verb _ | Enum_map _ -> ())
        pkg.decls)
    (Names.package_order (Env.names env))

(* The kinds of the parameters of each parameterized package's header, which
   pass 1 made before any kind could resolve ([Collect.own_params]). An entry
   of a header is a kind or `@concepts$Int` (packages.md §2.6). The kind of
   an alias reached through a parameter was reported at its requirement. *)
let resolve_headers env () =
  List.iter
    (fun name ->
      List.iter
        (fun (p : N.Generic_param.t) ->
          match p.N.Generic_param.type_.N.Concept.node with
          | N.Concept.Named n when not (is_integer_concept n) ->
              error env n.N.Name_type.span
                (Cite.spec "packages.md" [ "2.6" ] @@ Printf.sprintf
                   "%s is neither a kind nor `@concepts$Int`; a package's header holds kinds and number parameters"
                   (quote (name_type_text n)))
          | N.Concept.Named _ | N.Concept.Kind _ -> ())
        (package env name).params)
    (Names.package_order (Env.names env));
  List.iter
    (fun (h : header_param) ->
      let file, k = h.kind_written in
      h.header_param.Ty.of_kind <-
        (match h.reached with
        | None -> written_kind env (scope_of file) k
        | Some _ -> Env.quietly env (fun quiet -> kind_expr quiet (scope_of file) k));
      (* Another file's copy of `AppKind` names what the first file's does,
         whatever that other file imports, so it resolves in the first
         file's scope, for the uses it records alone. It records them even
         where it has a problem, as the first file's header does, which
         reported the problem: a rename then edits every header alike. *)
      List.iter
        (fun copy ->
          Env.quietly ~uses:(Env.uses env) env (fun quiet -> ignore (kind_expr quiet (scope_of file) copy)))
        h.kind_repeated)
    (Names.header_params (Env.names env))

let register env (tables : types) =
  List.iter
    (fun pkg_name ->
      let pkg = package env pkg_name in
      List.iter
        (fun (d : decl) ->
          match d.kind with
          | Type_decl { name; params; value; alias; _ } -> (
              let params = header_params env d.file params in
              let is_mould =
                match value.N.Type_or_moulded.node with
                | N.Type_or_moulded.Moulded _ -> true
                | N.Type_or_moulded.Raw _ -> false
              in
              match (alias, is_mould) with
              | true, false ->
                  Hashtbl.replace tables.alias_infos d.id
                    { alias_decl = d; alias_params = params; target = None; resolving = false }
              | _ ->
                  let info =
                    {
                      tid = { Ty.package = pkg_name; name = name.N.Name.text };
                      decl = d;
                      params;
                      definition = None;
                      reference = None;
                    }
                  in
                  Hashtbl.replace tables.type_infos d.id info;
                  (* A type declared twice is reported where it is collected;
                     its id keeps naming the first declaration, which is
                     the declaration name lookup finds. *)
                  if not (Hashtbl.mem tables.type_infos_by_id info.tid) then
                    Hashtbl.replace tables.type_infos_by_id info.tid info)
          | _ -> ())
        pkg.decls)
    (Names.package_order (Env.names env))

let members env what (entries : N.Body_field.t list) resolve_field =
  let seen = Hashtbl.create 8 in
  List.filter_map
    (fun (f : N.Body_field.t) ->
      let name = f.N.Body_field.name.N.Name.text in
      match Hashtbl.find_opt seen name with
      | Some (first : Span.t) ->
          Scope.report_duplicate env f.N.Body_field.name.N.Name.span ~what name ~first;
          None
      | None ->
          Hashtbl.add seen name f.N.Body_field.span;
          Some (name, resolve_field f))
    entries

(* An enum's members, each listed once. *)
let enum_members env names =
  let seen = Hashtbl.create 8 in
  let member (n : N.Name.t) =
    match Hashtbl.find_opt seen n.N.Name.text with
    | Some first ->
        Scope.report_duplicate env n.N.Name.span ~what:"member" n.N.Name.text ~first;
        None
    | None ->
        Hashtbl.add seen n.N.Name.text n.N.Name.span;
        Some n.N.Name.text
  in
  List.filter_map member names

(* A C identifier, spelled as a symbol or a type name that an interface
   header declares. *)
let is_c_identifier s =
  s <> ""
  && (match s.[0] with 'a' .. 'z' | 'A' .. 'Z' | '_' -> true | _ -> false)
  && String.for_all (function 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' -> true | _ -> false) s

(* What a `#handle{ ... }` or an `#extern{ ... }` declares (syntax.md
   §2.16): a foreign handle or a foreign capability. *)
type foreign_form = Handle_form | Extern_form

let form_name = function Handle_form -> "a foreign handle" | Extern_form -> "a foreign capability"

(* The entries of a foreign handle or a foreign capability (syntax.md
   §2.16), each at most once and each a C identifier. A handle takes
   `cType` and `free`, both required, and `set`; a capability takes `cType`
   and `global`, both required, and `init`. *)
let handle_entries env form span entries =
  let keys, functions =
    match form with
    | Handle_form -> ([ "cType"; "set"; "free" ], [ "set"; "free" ])
    | Extern_form -> ([ "cType"; "global"; "init" ], [ "init" ])
  in
  let seen = Hashtbl.create 4 in
  List.iter
    (fun ((key : N.Name.t), (value : N.Name.t)) ->
      let k = key.N.Name.text in
      if not (List.mem k keys) then
        error env key.N.Name.span
          (Cite.spec "syntax.md" [ "2.16" ] @@ Printf.sprintf "%s takes the entries %s, and not %s" (form_name form)
             (match List.rev_map (fun k -> "`" ^ k ^ "`") keys with
             | last :: rest -> String.concat ", " (List.rev rest) ^ " and " ^ last
             | [] -> "")
             (quote k))
      else if Hashtbl.mem seen k then error env key.N.Name.span (Printf.sprintf "the entry %s is written twice" (quote k))
      else begin
        Hashtbl.add seen k value.N.Name.text;
        if not (is_c_identifier value.N.Name.text) then
          error env value.N.Name.span
            (Printf.sprintf "%s is not a C name: the entry %s names a C %s"
               (quote value.N.Name.text) (quote k)
               (if k = "cType" then "type" else if List.mem k functions then "function" else "global"))
      end)
    entries;
  let find k = Hashtbl.find_opt seen k in
  let required k what =
    if find k = None then
      error env span (Cite.spec "syntax.md" [ "2.16" ] @@ Printf.sprintf "%s names %s with `%s`" (form_name form) what k)
  in
  required "cType" (match form with Handle_form -> "the C type of its objects" | Extern_form -> "the C type of its global");
  let c_type = Option.value ~default:"" (find "cType") in
  match form with
  | Handle_form ->
      required "free" "the free function that releases an object";
      Nodes.Handle.{ c_type; set = find "set"; free = find "free"; extern = None }
  | Extern_form ->
      required "global" "the C global that is its one instance";
      Nodes.Handle.
        {
          c_type;
          set = None;
          free = None;
          extern = Some { global = Option.value ~default:"" (find "global"); init = find "init" };
        }

(* A foreign handle or capability declared in a form that may not declare
   one: by `alias`, without the `#` a reference type carries, or with type
   parameters. *)
let check_handle_form env (info : type_info) form ~alias ~axis =
  let span = info.decl.span in
  let what = form_name form in
  if alias then error env span (Printf.sprintf "%s is declared only by `type`, which gives it an identity of its own" what);
  if axis <> N.Type_axis.Reference then
    error env span
      (Printf.sprintf "%s is a reference type, written `#%s{ ... }`" what
         (match form with Handle_form -> "handle" | Extern_form -> "extern"));
  if info.params <> [] then error env span (Printf.sprintf "%s takes no type parameters" what)

let define env (info : type_info) =
  match info.decl.kind with
  | Type_decl { value; alias; _ } ->
      let params = List.map (fun (p : Ty.param) -> (p.name, param_arg p)) info.params in
      let sc = scope ~params info.decl.file in
      let value_mould =
        match value.N.Type_or_moulded.node with
        | N.Type_or_moulded.Moulded { N.Moulded.axis = { N.Type_axis.node = N.Type_axis.Value; _ }; _ } -> true
        (* Default: a reference mould or a distinct type holds either kind of type. *)
        | _ -> false
      in
      let field (f : N.Body_field.t) =
        let span = f.N.Body_field.type_.N.Type_expr.span in
        let t = storage env span (Stored "a field") (resolve env sc f.N.Body_field.type_) in
        (match t with
        (* A value mould holds only values (memory.md §2.10), so a parameter
           that reaches its field has a kind within `Type` (generics.md
           §3.6), whatever fills it. *)
        | (Ty.Param p | Ty.Veiled p) when value_mould && not (Ty.within_value p.Ty.of_kind) ->
            error env span
              (Cite.spec "generics.md" [ "3.6" ] @@ Printf.sprintf
                 "the field %s of the value type %s has the type parameter %s, whose kind %s a \
                  reference type satisfies; a value type holds only values, so a parameter that \
                  reaches its field has a kind within `Type`"
                 (quote f.N.Body_field.name.N.Name.text) (quote info.tid.Ty.name) (quote p.Ty.name)
                 (quote (Ty.kind_to_string p.Ty.of_kind)))
        (* Default: any other field type is checked where its own arguments are written. *)
        | _ -> ());
        t
      in
      let definition, reference =
        match value.N.Type_or_moulded.node with
        | N.Type_or_moulded.Raw te ->
            (Distinct (storage env te.N.Type_expr.span (Stored "the definition of a type") (resolve env sc te)), None)
        | N.Type_or_moulded.Moulded { N.Moulded.mould; axis; _ } ->
            let reference = axis.N.Type_axis.node = N.Type_axis.Reference in
            let declare make (n : N.Name.t) = Uses.add (Env.uses env) ~declaration:true n.N.Name.span (make info.tid n.N.Name.text) in
            let declare_fields = List.iter (fun (f : N.Body_field.t) -> declare (fun t n -> Uses.Field (t, n)) f.N.Body_field.name) in
            (match mould.N.Mould.node with
            | N.Mould.Struct entries | N.Mould.Variant entries -> declare_fields entries
            | N.Mould.Enum names -> List.iter (declare (fun t n -> Uses.Member (t, n))) names
            | N.Mould.Handle _ | N.Mould.Extern _ -> ());
            let definition =
              match mould.N.Mould.node with
              | N.Mould.Struct fields -> Struct (members env "field" fields field)
              | N.Mould.Variant cases -> Variant (members env "case" cases field)
              | N.Mould.Enum names -> Enum (enum_members env names)
              | N.Mould.Handle entries ->
                  check_handle_form env info Handle_form ~alias ~axis:axis.N.Type_axis.node;
                  Handle (handle_entries env Handle_form mould.N.Mould.span entries)
              | N.Mould.Extern entries ->
                  check_handle_form env info Extern_form ~alias ~axis:axis.N.Type_axis.node;
                  Handle (handle_entries env Extern_form mould.N.Mould.span entries)
            in
            (definition, Some reference)
      in
      info.definition <- Some definition;
      info.reference <- reference
  | _ -> ()

(* A distinct type whose definition leads back to itself without passing
   through a mould has no layout at all: `type A = B` and `type B = A`. *)
(* Declarations in source order, so the reports of a whole-table check do not
   depend on how a hash table happens to iterate. *)
let infos_in_order env () =
  Type_table.fold_type_infos (fun _ info acc -> info :: acc) (Env.types env) []
  |> List.sort (fun (a : type_info) b -> compare a.decl.id b.decl.id)

let check_distinct_cycles env () =
  List.iter
    (fun (info : type_info) ->
      let rec follow seen (t : Ty.t) =
        match t with
        | Ty.Named (tid, _) -> (
            if List.mem tid seen then true
            else
              match type_info_of_id env tid with
              | Some { definition = Some (Distinct rhs); _ } -> follow (tid :: seen) rhs
              | _ -> false)
        (* Default: only a named type can lead back to the declaration; any other type, a new one
           included, cannot form a cycle of distinct types. *)
        | _ -> false
      in
      match info.definition with
      | Some (Distinct rhs) when follow [ info.tid ] rhs ->
          error env info.decl.span
            (Printf.sprintf "the type %s is defined in terms of itself" (quote info.tid.name));
          info.definition <- Some (Distinct Ty.Error)
      | _ -> ())
    (infos_in_order env ())

(* generics.md §2.4, the growing-argument rule: where a type leads back to
   itself through its members, each argument it passes back is either one of
   its own parameters as written or an argument that names none of them. `Grow[T]` holding
   `Grow[Array[T, 2]]` would have a distinct instance at every depth, which no
   layout, and no walk over its members, could finish.

   The graph's nodes are the generic types' parameters. Each occurrence of
   `B[args]` in a member of `A` -- inside `&`, `^` and the element types of
   the intrinsic generics too -- gives an edge from each parameter of `A` an
   argument names to the parameter of `B` it is passed as: plain when the
   argument is that parameter itself, growing otherwise. A path from one of
   `A`'s parameters to another of them leads from `A` back to `A`, and
   the argument it passes back grows when the path takes a growing edge. So a
   growing edge breaks the rule when some declaration has a parameter that
   reaches the edge and a parameter the edge reaches. That is wider than a
   cycle through the edge: `A[T, U]` holding `A[Array[U, 2], U]` passes back a
   larger argument, though its instances are finite. The member that holds
   the edge is reported, and its type replaced by [Ty.Error], so that nothing
   after this pass walks it. *)
type growth = {
  g_from : int;
  g_to : int;
  g_growing : bool;
  g_owner : type_info;
  g_member : string;
  g_arg : Ty.arg;
  g_target : type_info;
  g_param : Ty.param;
}

let field_span (info : type_info) name fields =
  match
    List.find_opt (fun (f : N.Body_field.t) -> f.N.Body_field.name.N.Name.text = name) fields
  with
  | Some f -> f.N.Body_field.type_.N.Type_expr.span
  | None -> info.decl.span

let member_span (info : type_info) name =
  match info.decl.kind with
  | Type_decl { value; _ } -> (
      match value.N.Type_or_moulded.node with
      | N.Type_or_moulded.Raw te -> te.N.Type_expr.span
      | N.Type_or_moulded.Moulded { N.Moulded.mould; _ } -> (
          match mould.N.Mould.node with
          | N.Mould.Struct fields | N.Mould.Variant fields -> field_span info name fields
          | N.Mould.Enum _ | N.Mould.Handle _ | N.Mould.Extern _ -> info.decl.span))
  | _ -> info.decl.span

let check_growing_arguments env () =
  let infos = infos_in_order env () in
  let members (info : type_info) =
    match info.definition with
    | Some (Struct fs) -> List.map (fun (n, t) -> ("field", n, t)) fs
    | Some (Variant fs) -> List.map (fun (n, t) -> ("case", n, t)) fs
    | Some (Distinct t) -> [ ("definition", "", t) ]
    | _ -> []
  in
  let edges = ref [] in
  (* The edges one argument adds: from each parameter the argument names to
     the parameter of [target] that the argument is passed for. *)
  let add_argument_edges owner member (target : type_info) (param : Ty.param) arg =
    let named =
      match arg with
      | Ty.Type t -> Ty.free_params t
      | Ty.Number (Ty.Number_param p) -> [ p ]
      | Ty.Number (Ty.Known _) -> []
    in
    let bare =
      (* Default: only a type or number parameter is a bare argument; any other argument, a new type
         included, is not. *)
      match arg with Ty.Type (Ty.Param _) | Ty.Number (Ty.Number_param _) -> true | _ -> false
    in
    List.iter
      (fun (from : Ty.param) ->
        edges :=
          {
            g_from = from.id;
            g_to = param.id;
            g_growing = not bare;
            g_owner = owner;
            g_member = member;
            g_arg = arg;
            g_target = target;
            g_param = param;
          }
          :: !edges)
      named
  in
  let rec occurrences owner member (t : Ty.t) =
    match t with
    | Ty.Named (tid, args) ->
        (match type_info_of_id env tid with
        | Some target when List.compare_lengths target.params args = 0 ->
            List.iter2 (add_argument_edges owner member target) target.params args
        | _ -> ());
        List.iter (occurrences owner member) (Ty.children t)
    | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ ->
        List.iter (occurrences owner member) (Ty.children t)
    (* A function-typed member holds only a function pointer, so an
       instance of its owner has one finite layout whatever the function
       type's arguments are, and generics.md §2.4 lists no function type
       among the members the rule follows. A generic verb that recurses
       through such a member at a growing argument is stopped by the
       instance limit (Instances) instead (remediation plan of the
       December 2026 audit, decision 3). *)
    | Ty.Verb _ -> ()
    | Ty.Param _ | Ty.Veiled _ | Ty.Error -> ()
  in
  List.iter
    (fun (owner : type_info) ->
      List.iter (fun (_, member, t) -> occurrences owner member t) (members owner))
    infos;
  let edges = List.rev !edges in
  if List.exists (fun e -> e.g_growing) edges then begin
    let forward = Hashtbl.create 16 and backward = Hashtbl.create 16 in
    List.iter
      (fun e ->
        Hashtbl.add forward e.g_from e.g_to;
        Hashtbl.add backward e.g_to e.g_from)
      edges;
    let reach graph (params : Ty.param list) =
      let seen = Hashtbl.create 16 in
      let rec visit id =
        if not (Hashtbl.mem seen id) then begin
          Hashtbl.add seen id ();
          List.iter visit (Hashtbl.find_all graph id)
        end
      in
      List.iter (fun (p : Ty.param) -> visit p.id) params;
      seen
    in
    let reaches = Hashtbl.create 16 in
    let sets (info : type_info) =
      match Hashtbl.find_opt reaches info.decl.id with
      | Some r -> r
      | None ->
          (* The parameters that reach the declaration's parameters, and the
     parameters they reach. *)
          let r = (reach backward info.params, reach forward info.params) in
          Hashtbl.add reaches info.decl.id r;
          r
    in
    (* The declaration that leads back to itself through the edge: the
       declaration that holds the edge, when that declaration does lead
       back. *)
    let leads_back e =
      let through (info : type_info) =
        let reaching, reached = sets info in
        Hashtbl.mem reached e.g_from && Hashtbl.mem reaching e.g_to
      in
      List.find_opt through (e.g_owner :: List.filter (fun i -> i != e.g_owner) infos)
    in
    (* The growing edge [e], reported once at the member it comes from. *)
    let report_growing e (looping : type_info) =
      let kind, _, _ = List.find (fun (_, n, _) -> n = e.g_member) (members e.g_owner) in
      let which =
        match kind with "definition" -> "definition" | _ -> kind ^ " " ^ quote e.g_member
      in
      let holder =
        if looping == e.g_owner then "its " ^ which
        else Printf.sprintf "the %s of %s" which (quote e.g_owner.tid.name)
      in
      error env
        (member_span e.g_owner e.g_member)
        (Printf.sprintf
           "%s holds itself at a growing argument: %s passes %s as %s of %s; where a type leads \
            back to itself, each argument it passes back is one of its own parameters as written \
            or names none of them"
           (quote looping.tid.name) holder
           (quote (Ty.arg_to_string e.g_arg))
           (quote e.g_param.name) (quote e.g_target.tid.name))
    in
    (* A reported member's type becomes [Ty.Error], so that nothing after
       this pass walks it. *)
    let blank_member (id, member) () =
      match List.find_opt (fun (i : type_info) -> i.decl.id = id) infos with
      | Some info ->
          let blank fs = List.map (fun (n, t) -> (n, if n = member then Ty.Error else t)) fs in
          info.definition <-
            (match info.definition with
            | Some (Struct fs) -> Some (Struct (blank fs))
            | Some (Variant fs) -> Some (Variant (blank fs))
            | Some (Distinct _) -> Some (Distinct Ty.Error)
            | d -> d)
      | None -> ()
    in
    let reported = Hashtbl.create 4 in
    List.iter
      (fun e ->
        let key = (e.g_owner.decl.id, e.g_member) in
        if e.g_growing && not (Hashtbl.mem reported key) then
          match leads_back e with
          | None -> ()
          | Some looping ->
              Hashtbl.add reported key ();
              report_growing e looping)
      edges;
    Hashtbl.iter blank_member reported
  end

(* A value type is transitively a value: it has no reference-type or `&`
   member at any depth (memory.md §2.10). Every member's own type obeys the
   same rule where it is declared, so checking one level checks all
   levels. *)
let check_value_downstream env () =
  List.iter
    (fun (info : type_info) ->
      (match info.definition with
      | Some (Struct fs) | Some (Variant fs) ->
          List.iter (fun (_, t) -> check_function_types env info.decl.span t) fs
      | Some (Distinct t) -> check_function_types env info.decl.span t
      | _ -> ());
      if info.reference = Some false then
        let members =
          match info.definition with
          | Some (Struct fs) | Some (Variant fs) -> fs
          | _ -> []
        in
        List.iter
          (fun (name, (t : Ty.t)) ->
            match t with
            | Ty.Reference _ ->
                error env info.decl.span
                  (Printf.sprintf
                     "%s is a value type, so its member %s cannot be an `&`; only a \
                      `#` mould may hold one"
                     (quote info.tid.name) (quote name))
            | Ty.Param _ | Ty.Error -> ()
            (* Default: any other member type, a new one included, is a reference only when
               [is_reference] says it is one, and is reported then. *)
            | _ ->
                if is_reference env t then
                  error env info.decl.span
                    (Printf.sprintf
                       "%s is a value type, so its member %s cannot hold %s, a \
                        reference type; a value type is a value all the way down"
                       (quote info.tid.name) (quote name) (quote (Ty.to_string t))))
          members)
    (infos_in_order env ())

(* What pass 3 reads and writes of the environment (docs/design/semantics.md §3):
   pass 1's names, its own types group through the view that holds its
   deferred checks, and it numbers the type parameters of generic types. *)
type reads =
  [ `Diagnostics
  | `Names
  | `Param_ids
  | `Types
  | `Uses ]

(* Whether two kinds are interchangeable (generics.md §3.3): kinds joined
   by `and`, or by `or`, compare as the sets of what they join, whatever
   their order. *)
let rec same_kind (a : Ty.kind_expr) (b : Ty.kind_expr) =
  let rec joined ~conj (k : Ty.kind_expr) =
    match (k, conj) with
    | Ty.And_kind (x, y), true | Ty.Or_kind (x, y), false -> joined ~conj x @ joined ~conj y
    (* Default: any other kind, a new one included, is one operand. *)
    | _ -> [ k ]
  in
  let same_set xs ys =
    List.for_all (fun x -> List.exists (same_kind x) ys) xs && List.for_all (fun y -> List.exists (same_kind y) xs) ys
  in
  match (a, b) with
  | Ty.And_kind _, _ | _, Ty.And_kind _ -> same_set (joined ~conj:true a) (joined ~conj:true b)
  | Ty.Or_kind _, _ | _, Ty.Or_kind _ -> same_set (joined ~conj:false a) (joined ~conj:false b)
  | Ty.Value_kind, Ty.Value_kind | Ty.Reference_kind, Ty.Reference_kind | Ty.Error_kind, Ty.Error_kind -> true
  | Ty.Declared_kind (x, _), Ty.Declared_kind (y, _) -> x = y
  (* Default: two different forms of kind, a new one included, differ. *)
  | _ -> false

(* [k] with each declared kind that has no requirements of its own
   replaced by its kind expression, as [Requirements.resolved] does; before
   pass 4 has built the requirements, every declared kind is replaced. *)
let rec resolved_kind env (k : Ty.kind_expr) =
  match k with
  | Ty.Declared_kind (tid, inner)
    when (not ((requirements env).Env.has_requirements tid))
         && not (Hashtbl.mem (requirements env).Env.alias_requirements tid) ->
      resolved_kind env inner
  | Ty.Declared_kind _ | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> k
  | Ty.And_kind (a, b) -> Ty.And_kind (resolved_kind env a, resolved_kind env b)
  | Ty.Or_kind (a, b) -> Ty.Or_kind (resolved_kind env a, resolved_kind env b)

(* The type [r] requires its alias to name exactly. Resolving it may read
   `T.Member` through a generic alias, and so the requirement itself, which
   is then defined in terms of itself (types.md §3.4). *)
let exact_type env (r : alias_requirement) =
  try Lazy.force r.exactly
  with Lazy.Undefined ->
    let d = r.requirement_decl in
    error env d.span
      (Cite.spec "types.md" [ "3.4" ] @@ Printf.sprintf "the alias %s is defined in terms of itself"
         (quote (decl_name d)));
    Ty.Error

(* Whether two alias requirements are one (generics.md §3.11): of one
   member, with right-hand sides equal. *)
let same_alias env (a : alias_requirement) (b : alias_requirement) =
  a.alias_member = b.alias_member
  &&
  match (a.satisfying, b.satisfying) with
  | Some x, Some y -> same_kind (resolved_kind env x) (resolved_kind env y)
  | None, None -> Ty.same (exact_type env a) (exact_type env b)
  | Some _, None | None, Some _ -> false

(* The alias requirements a type parameter of kind [k] carries: those of
   each kind [k] names through `and`, and of `A or B` those both carry
   alike. An alias's right-hand side never writes the satisfying type, so
   none needs another alias to compare. *)
let rec carried_aliases env (k : Ty.kind_expr) =
  match k with
  | Ty.Declared_kind (tid, inner) ->
      List.rev (Hashtbl.find_all (requirements env).Env.alias_requirements tid) @ carried_aliases env inner
  | Ty.And_kind (a, b) -> carried_aliases env a @ carried_aliases env b
  | Ty.Or_kind (a, b) ->
      let on_b = carried_aliases env b in
      List.filter (fun r -> List.exists (same_alias env r) on_b) (carried_aliases env a)
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> []

(* `alias Shooter.Rifle = Weapon;` and `alias Shooter.Ammo = Int;`, built
   before any type is defined, so that a definition may name `T.Rifle`
   (generics.md §3.11). A right-hand side that names a kind, `Type`,
   `#Type` or `@kinds$Either` included, requires a type that satisfies it; any
   other is exactly the type it names. *)
let build_alias_requirements env () =
  List.iter
    (fun pkg_name ->
      List.iter
        (fun (d : decl) ->
          match d.kind with
          | Alias_requirement { owner; name; value } ->
              let sc = scope d.file in
              let named (n : N.Name_type.t) span = { N.Kind.node = N.Kind.Named n; span } in
              let of_kind =
                kind_expr env sc (named { N.Name_type.node = N.Name_type.Ident owner; span = owner.N.Name.span } owner.N.Name.span)
              in
              let alias_self = Env.fresh_param env ~name:owner.N.Name.text ~kind:Ty.Type_kind ~of_kind in
              let names_kind (n : N.Name_type.t) =
                match n.N.Name_type.node with
                | N.Name_type.Intrinsic { package; ident } when Option.is_some (Ty.intrinsic_kind ~namespace:package.N.Name.text ident.N.Name.text) -> true
                (* Default: a declared kind, found as any type name is. *)
                | _ -> (
                    match Env.quietly env (fun quiet -> resolve_head quiet sc n) with
                    | Declared { kind = Kind_decl _; _ } -> true
                    (* Default: a type, an alias, a parameter or an unknown name. *)
                    | _ -> false)
              in
              let satisfying, exactly =
                match value with
                | N.Alias_value.Kind k -> (Some (kind_expr env sc k), Lazy.from_val Ty.Error)
                | N.Alias_value.Type { N.Type_expr.node = N.Type_expr.Path { name = n; generics = [] }; span }
                  when names_kind n ->
                    (Some (kind_expr env sc (named n span)), Lazy.from_val Ty.Error)
                | N.Alias_value.Type t -> (None, lazy (resolve env sc t))
              in
              let tid = { Ty.package = d.package; name = owner.N.Name.text } in
              Hashtbl.add (requirements env).Env.alias_requirements tid
                { alias_member = name.N.Name.text; satisfying; exactly; requirement_decl = d; alias_self }
          (* Default: any other declaration is no alias requirement. *)
          | _ -> ())
        (package env pkg_name).decls)
    (Names.package_order (Env.names env));
  (* Every requirement is registered, so an exact right-hand side that reads
     `T.Member` through a generic alias finds it. *)
  Hashtbl.iter (fun _ r -> ignore (exact_type env r)) (requirements env).Env.alias_requirements

(* What `T.Rifle` reads for [T] of kind `Shooter` (generics.md §3.8):
   `Int` under `alias Shooter.Rifle = Int;`, or under `alias Shooter.Rifle =
   Weapon;` a type parameter of kind `Weapon`, one for each parameter and
   member, which
   [Ty.subst] fills once [T] is filled. *)
let install_aliases env =
  let derived = Hashtbl.create 8 and parents = Hashtbl.create 8 in
  let derive (p : Ty.param) m q =
    Hashtbl.replace derived (p.Ty.id, m) q;
    Hashtbl.replace parents q.Ty.id (p, m)
  in
  (* Pass 1 made the parameters that an import passes on. *)
  List.iter
    (fun (h : header_param) -> Option.iter (fun (p, m) -> derive p m h.header_param) h.reached)
    (Names.header_params (Env.names env));
  let member_param (p : Ty.param) m =
    match List.find_opt (fun r -> r.alias_member = m) (carried_aliases env p.Ty.of_kind) with
    | Some { satisfying = Some k; _ } -> (
        match Hashtbl.find_opt derived (p.Ty.id, m) with
        | Some q -> Some (Ty.Param q)
        | None ->
            let q = Env.fresh_param env ~name:(p.Ty.name ^ "." ^ m) ~kind:Ty.Type_kind ~of_kind:k in
            derive p m q;
            Some (Ty.Param q))
    | Some r -> Some (exact_type env r)
    | None -> None
  in
  (requirements env).Env.member_param <- member_param;
  Ty.member_of := fun q -> Hashtbl.find_opt parents q.Ty.id

(* The alias `Type.Member` of [t], or the type `T.Member` stands for, as
   [Ty.subst] fills `T.Member` once `T` is filled; [Ty.Error] where there
   is none, which the declaration that names it reports. *)
let member_type env (t : Ty.t) m =
  match Ty.strip_mode t with
  | Ty.Named (tid, _) -> (
      match Option.bind (associated_decl env tid m) (fun d -> Type_table.alias_info (Env.types env) d.id) with
      | Some a -> alias_target env a
      | None -> Ty.Error)
  | Ty.Param p -> Option.value ~default:Ty.Error ((requirements env).Env.member_param p m)
  | Ty.Veiled p -> (
      match (requirements env).Env.member_param p m with
      | Some (Ty.Param q) -> Ty.Veiled q
      (* Default: the exact type an alias requirement names is the type itself. *)
      | Some t -> t
      | None -> Ty.Error)
  (* Default: any other type, a new one included, has no associated aliases. *)
  | _ -> Ty.Error

(* An associated alias is declared in the home package of its type, after
   the type's own name: a type, never an alias or a kind (types.md §3.4). *)
let check_alias_owners env () =
  Names.fold_decls
    (fun _ (d : decl) () ->
      match d.kind with
      | Type_decl { owner = Some o; _ } -> (
          match package_types env d.package o.N.Name.text with
          | [ { kind = Type_decl { alias = false; _ }; id; _ } ] -> Uses.add (Env.uses env) o.N.Name.span (Uses.Decl id)
          (* Default: an alias, a kind, or no type of that name. *)
          | _ ->
              error env o.N.Name.span
                (Cite.spec "types.md" [ "3.4" ] @@ Printf.sprintf
                   "%s is not a type declared in this package, and an associated member is declared \
                    in the home package of its type, after the type's own name"
                   (quote o.N.Name.text)))
      (* Default: any other declaration is no associated alias. *)
      | _ -> ())
    (Env.names env) ()

(* Fills [tables], which [Semantics.check] has installed as the
   environment's view of this pass's group, with the queues of the checks
   this pass defers ([Type_table.defining]). The checks that depend on
   whether each type is a reference type wait in those queues until every
   type is defined. *)
let run (env : reads Env.t) (tables : types) =
  let deferred =
    match Type_table.deferred (Env.types env) with
    | Some d -> d
    | None -> Diagnostic.bug "pass 3 runs on a view that defers no check"
  in
  Ty.reference_type := (fun _ -> false);
  Ty.member_of := (fun _ -> None);
  Ty.member_type := member_type env;
  resolve_headers env ();
  register env tables;
  check_kind_decls env ();
  install_aliases env;
  build_alias_requirements env ();
  List.iter (define env) (infos_in_order env ());
  let aliases = Type_table.fold_alias_infos (fun _ a acc -> a :: acc) (Env.types env) [] in
  List.iter (fun a -> ignore (alias_target env a)) (List.sort (fun a b -> compare a.alias_decl.id b.alias_decl.id) aliases);
  check_distinct_cycles env ();
  check_alias_owners env ();
  check_growing_arguments env ();
  (* Every type is defined, so no type's classification changes any more. *)
  Types.freeze tables.table;
  Ty.reference_type := Types.is_reference tables.table;
  let env = Env.types_defined env in
  Queue.iter (fun (t, span) -> check_marker env span t) deferred.marks;
  (* A kind's requirements are known once pass 4 has built them. *)
  Queue.iter (fun (t, args, span) -> Queue.push (fun () -> report_kinds env span t args) (requirements env).Env.pending) deferred.kinds;
  Queue.iter (fun run -> run ()) deferred.marked_args;
  check_value_downstream env ()
