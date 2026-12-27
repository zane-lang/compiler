(* The instances of parameterized packages (packages.md §2.6, §3.10): what an
   import's arguments stand for, and the identity of the instance they name.

   An instance is a package of its own, made of its home package's files, so
   it has to exist when pass 1 files declarations, before pass 3 resolves a
   single type. Its identity therefore cannot wait for the resolver: the
   arguments are read here, in the importing file's scope, by the same rules
   the resolver follows for the few forms an argument may take -- a type of
   the build, written bare or qualified, with its own arguments; an
   intrinsic type; an alias, read through to what it names; an associated
   alias reached through a type; a parameter of the importing package; a
   compile-time integer. Two spellings of one argument name one instance.
   Each reading records the names it resolves ([Uses]), which is the only
   record of the arguments a use site writes, `clap[Synth]$describe()`.
   Pass 4 resolves each argument again with the resolver, at the import, and
   checks whether it satisfies its parameter ([Package_args]).

   A parameterized package's own files import instances with its parameters
   themselves, `import gui[App] as g;` in `package clap[App AppKind];`. There
   the argument is the veiled `App`, or for `App.Params` a veiled parameter
   held to what `AppKind` requires of the alias.
   See docs/design/semantics.md sem-D15. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes

type problem = Span.t * string

let ( let* ) = Result.bind

(* What [read] makes of each element, or the first error. [read] may make a
   parameter, so it runs from left to right, which [List.map] does not
   promise. *)
let rec all read = function
  | [] -> Ok []
  | x :: rest ->
      let* y = read x in
      let* ys = all read rest in
      Ok (y :: ys)

let unsupported span what =
  Error
    ( span,
      Cite.spec "packages.md" [ "3.10" ] @@ Printf.sprintf
        "%s does not fill a package's parameter: an argument names a type, a compile-time integer, a \
         parameter of the importing package, or an associated alias reached through one"
        what )

(* A file whose scope also binds [names] to [args]: an alias's own header
   parameters, read where the alias is declared. A name that the alias binds
   no longer names a parameter of the package's header. *)
let binding (file : file) names args =
  let header = List.filter (fun (name, _) -> not (List.mem name names)) file.header in
  { file with bound = List.combine names args @ file.bound; header }

(* What a reading of arguments carries: [visiting] holds the aliases being
   read, so a cycle among them ends here and pass 3 reports it at the alias,
   and [reach] makes the veiled parameter that `App.Params` stands for, given
   `App`, the alias's bare name and the [N.Kind.t] its requirement writes. Pass 1
   makes each once; a later pass finds the parameters pass 1 made, and
   passes no [reach]. *)
type reading = { visiting : int list; reach : (Ty.param -> string -> file * N.Kind.t -> Ty.param) option }

(* An argument as an instance's identity spells it: a type by its package's
   identity, stamp included, and its name, an intrinsic type with `%` for
   its namespace's `@`, as a symbol writes it (docs/design/symbols.md), a
   number in decimal, and a parameter of the importing package, which only a
   template's identity holds ([Env.is_template]), by its name and package.
   The identity of an instance is its home package's with the arguments
   after it, `clap[synth$Synth]` (dependencies.md §6.1). *)
let rec spell_ty = function
  | Ty.Named (tid, args) -> tid.Ty.package ^ "$" ^ tid.Ty.name ^ spell_args args
  | Ty.Intrinsic { namespace; name; args } -> "%" ^ namespace ^ "$" ^ name ^ spell_args args
  | Ty.Veiled p -> spell_param p
  (* Default: [arguments] reads every argument as a named or intrinsic type
     or a number. *)
  | t -> Ty.to_string t

and spell_args = function [] -> "" | args -> "[" ^ String.concat ", " (List.map spell_arg args) ^ "]"
and spell_arg = function
  | Ty.Type t -> spell_ty t
  | Ty.Number (Ty.Number_param p) -> spell_param p
  | Ty.Number (Ty.Known _ as n) -> Ty.number_to_string n

and spell_param (p : Ty.param) =
  match p.Ty.of_package with Some package -> p.Ty.name ^ " of " ^ package | None -> p.Ty.name

let identity ~home args = home ^ spell_args args

(* A compile-time integer argument, and a number parameter of the importing
   package passed on. *)
let number span text =
  match int_of_string_opt (String.concat "" (String.split_on_char '\'' text)) with
  | Some n -> Ok (Ty.Number (Ty.Known n))
  | None -> Error (span, Printf.sprintf "%s is not a number this compiler can represent" (quote text))

let number_ref env span (file : file) (n : N.Name.t) =
  match List.assoc_opt n.N.Name.text file.bound with
  | Some (Ty.Number _ as number) ->
      Uses.parameter (Env.uses env) ~header:file.header n.N.Name.span n.N.Name.text number;
      Ok number
  | Some (Ty.Type _) -> Error (span, Printf.sprintf "%s is a type parameter, not a number" (quote n.N.Name.text))
  | None -> unsupported span (quote n.N.Name.text)

(* The first of [params] whose argument in [args] does not fill it, with
   the argument it takes: a type for a parameter a kind declares, a number
   for an `@concepts$Int` parameter (generics.md §4.2). *)
let misfit (params : N.Generic_param.t list) (args : Ty.arg list) =
  List.find_map
    (fun ((p : N.Generic_param.t), a) ->
      match (p.N.Generic_param.type_.N.Concept.node, a) with
      | N.Concept.Kind _, Ty.Number _ -> Some (p, "a type, not a number,")
      | N.Concept.Named _, Ty.Type t when t <> Ty.Error -> Some (p, "a number, not a type,")
      | _ -> None)
    (List.combine params args)

(* The `kind` declaration that the type name [name] reaches from [file], for
   `AppKind` and each kind that `AppKind` combines. *)
let declared_kind env (file : file) (name : N.Name_type.t) =
  let found =
    match name.N.Name_type.node with
    | N.Name_type.Ident id -> lookup_types env file id.N.Name.text
    | N.Name_type.Qualified { package = q; args = []; ident } -> (
        match qualified env file q.N.Name.text ident.N.Name.text ~members:(package_types env) with
        | Ok (_, _, reachable) -> reachable
        | Error _ -> [])
    (* A kind named through an instance, `clap[Synth]$AppKind`, is not
       followed, since the arguments of that instance may still wait to be
       read. An intrinsic kind has no requirement, and no alias is a
       kind. *)
    | N.Name_type.Qualified _ | N.Name_type.Intrinsic _ | N.Name_type.Member _ -> []
  in
  List.find_map (fun (d : decl) -> match d.kind with Kind_decl { name; value } -> Some (d, name.N.Name.text, value) | _ -> None) found

(* The requirement `alias K.member = ...;` that the kind [k], written in
   [file], carries, with the file that writes it. Pass 3 determines whether
   both sides of an `or` carry it alike, and reports the use of an alias
   that only one does. *)
let alias_requirement env (file, (k : N.Kind.t)) member =
  let rec through ~visiting (file : file) (k : N.Kind.t) =
    match k.N.Kind.node with
    | N.Kind.Value | N.Kind.Reference -> None
    | N.Kind.And (a, b) | N.Kind.Or (a, b) -> (
        match through ~visiting file a with Some r -> Some r | None -> through ~visiting file b)
    | N.Kind.Named n -> (
        match declared_kind env file n with
        | Some (d, kind, value) when not (List.mem d.id visiting) -> (
            let requires (r : decl) =
              match r.kind with
              | Alias_requirement { owner; name; value } when owner.N.Name.text = kind && name.N.Name.text = member ->
                  Some (r.file, value)
              (* Default: any other declaration requires no alias of this name. *)
              | _ -> None
            in
            match List.find_map requires (package env d.package).decls with
            | Some r -> Some r
            | None -> through ~visiting:(d.id :: visiting) d.file value)
        | Some _ | None -> None)
  in
  through ~visiting:[] file k

(* [d]'s type with [args], following an alias to what it names. *)
let rec declared env ~reading span (d : decl) (args : Ty.arg list) : (Ty.t, problem) result =
  match d.kind with
  | Type_decl { params; _ } when List.length params <> List.length args ->
      Error
        ( span,
          Printf.sprintf "%s takes %d type arguments, and is given %d" (quote (decl_name d)) (List.length params)
            (List.length args) )
  | Type_decl { params; _ } when Option.is_some (misfit params args) ->
      let p, expected = Option.get (misfit params args) in
      Error
        ( span,
          Printf.sprintf "%s expects %s for its parameter %s" (quote (decl_name d)) expected
            (quote p.N.Generic_param.name.N.Name.text) )
  | Type_decl { alias = false; name; _ } -> Ok (Ty.Named ({ Ty.package = d.package; name = name.N.Name.text }, args))
  | Type_decl { alias = true; params; value; _ } -> (
      if List.mem d.id reading.visiting then Error (span, Printf.sprintf "the alias %s names itself" (quote (decl_name d)))
      else
        let names = List.map (fun (p : N.Generic_param.t) -> p.N.Generic_param.name.N.Name.text) params in
        match value.N.Type_or_moulded.node with
        | N.Type_or_moulded.Raw t -> type_ env ~reading:{ reading with visiting = d.id :: reading.visiting } (binding d.file names args) t
        | N.Type_or_moulded.Moulded _ -> Error (span, Printf.sprintf "%s is not a type an argument names" (quote (decl_name d))))
  (* Default: a kind, a constant or a verb, a new declaration included, is no type. *)
  | _ -> Error (span, Printf.sprintf "%s is not a type" (quote (decl_name d)))

(* The one accessible type [found] holds, as [what] spells it and [id]
   names it. *)
and found_type env ~reading span what (id : N.Name.t) (found : decl list) args =
  match found with
  | d :: _ ->
      Uses.add (Env.uses env) id.N.Name.span (Uses.Decl d.id);
      declared env ~reading span d args
  | [] -> Error (span, Printf.sprintf "no type named %s is in scope" (quote what))

and head env ~reading (file : file) (name : N.Name_type.t) (args : Ty.arg list) : (Ty.t, problem) result =
  let span = name.N.Name_type.span in
  match name.N.Name_type.node with
  | N.Name_type.Ident id -> (
      let text = id.N.Name.text in
      match (List.assoc_opt text file.bound, args) with
      | Some (Ty.Type t as arg), [] ->
          Uses.parameter (Env.uses env) ~header:file.header id.N.Name.span text arg;
          Ok t
      | Some (Ty.Type _), _ :: _ -> Error (span, Printf.sprintf "the parameter %s takes no type arguments" (quote text))
      | Some (Ty.Number _), _ -> Error (span, Printf.sprintf "%s is a number parameter, not a type" (quote text))
      | None, _ -> found_type env ~reading span text id (lookup_types env file text) args)
  | N.Name_type.Qualified { package = q; args = written; ident } -> (
      let* found = qualified_in env ~reading file q written ident.N.Name.text ~members:(package_types env) in
      let pkg, _, reachable = found in
      Uses.add (Env.uses env) q.N.Name.span (Uses.Package pkg);
      found_type env ~reading span (pkg ^ "$" ^ ident.N.Name.text) ident reachable args)
  | N.Name_type.Intrinsic { package = ns; ident } -> (
      let ns = ns.N.Name.text and text = ident.N.Name.text in
      match (Intrinsic.concept_of ns text, Intrinsics.find_type ns text) with
      | None, Some _ ->
          Uses.add (Env.uses env) span (Uses.Intrinsic ("@" ^ ns ^ "$" ^ text));
          Ok (Ty.Intrinsic { namespace = ns; name = text; args })
      | Some _, _ -> unsupported span (Printf.sprintf "the concept type %s" (quote ("@" ^ ns ^ "$" ^ text)))
      | None, None -> Error (span, Printf.sprintf "no intrinsic type %s" (quote ("@" ^ ns ^ "$" ^ text))))
  | N.Name_type.Member { owner; member } -> (
      let* owner_ty = head env ~reading file owner [] in
      match owner_ty with
      (* The owner's own arguments leave its associated aliases as they
         are, as [Type_decls.associated_member] reads them. *)
      | Ty.Named (tid, _) -> (
          let qualified = tid.Ty.name ^ "." ^ member.N.Name.text in
          match package_types env tid.Ty.package qualified with
          | d :: _ ->
              Uses.add (Env.uses env) member.N.Name.span (Uses.Decl d.id);
              declared env ~reading span d args
          | [] ->
              Error
                ( span,
                  Printf.sprintf "%s declares no associated alias %s" (quote (Ty.to_string owner_ty))
                    (quote member.N.Name.text) ))
      | Ty.Veiled p -> reached env ~reading span p member.N.Name.text
      (* Default: an associated alias is reached through a declared type or a
         type parameter alone. *)
      | _ -> unsupported span (Printf.sprintf "an associated alias of %s" (quote (Ty.to_string owner_ty))))

(* What `App.Params` stands for, where `App` is a parameter of the importing
   package: a parameter of its own, when the requirement of the
   alias names a kind, or exactly the type the requirement names (generics.md
   §3.8). *)
and reached env ~reading span (p : Ty.param) member =
  let made = Names.header_params (Env.names env) in
  let is_reached (h : header_param) =
    match h.reached with Some (q, m) -> q.Ty.id = p.Ty.id && m = member | None -> false
  in
  let unmade () = unsupported span (quote (p.Ty.name ^ "." ^ member)) in
  match List.find_opt is_reached made with
  | Some h -> Ok (Ty.Veiled h.header_param)
  | None -> (
      match List.find_opt (fun h -> h.header_param.Ty.id = p.Ty.id) made with
      | None -> unmade ()
      | Some h -> (
          let of_kind file k =
            match reading.reach with Some make -> Ok (Ty.Veiled (make p member (file, k))) | None -> unmade ()
          in
          match alias_requirement env h.kind_written member with
          | None ->
              Error
                ( span,
                  Cite.specs [ ("packages.md", [ "3.10" ]); ("generics.md", [ "3.8" ]) ] @@ Printf.sprintf
                    "the kind of the parameter %s requires no associated alias %s, and a package names through its \
                     parameter only the aliases its kind requires"
                    (quote p.Ty.name) (quote member) )
          | Some (file, N.Alias_value.Kind k) -> of_kind file k
          | Some (file, N.Alias_value.Type { N.Type_expr.node = N.Type_expr.Path { name; generics = [] }; span })
            when names_kind env file name ->
              of_kind file { N.Kind.node = N.Kind.Named name; span }
          | Some (file, N.Alias_value.Type t) -> type_ env ~reading file t))

and names_kind env file (n : N.Name_type.t) =
  match n.N.Name_type.node with
  | N.Name_type.Intrinsic { package; ident } ->
      Option.is_some (Ty.intrinsic_kind ~namespace:package.N.Name.text ident.N.Name.text)
  (* Default: a declared kind, found as any type name is. *)
  | _ -> Option.is_some (declared_kind env file n)

and type_ env ~reading (file : file) (t : N.Type_expr.t) : (Ty.t, problem) result =
  let span = t.N.Type_expr.span in
  match t.N.Type_expr.node with
  | N.Type_expr.Path { name; generics } ->
      let* args = all (arg env ~reading file) generics in
      head env ~reading file name args
  | N.Type_expr.Reference _ -> unsupported span "an `&` type"
  | N.Type_expr.Roaming _ -> unsupported span "a `^` type"
  | N.Type_expr.Verb _ -> unsupported span "a verb type"

and arg env ~reading (file : file) (a : N.Generic_arg.t) : (Ty.arg, problem) result =
  let span = a.N.Generic_arg.span in
  match a.N.Generic_arg.node with
  | N.Generic_arg.Type t ->
      let* t = type_ env ~reading file t in
      Ok (Ty.Type t)
  | N.Generic_arg.Number text -> number span text
  | N.Generic_arg.NumberRef n -> number_ref env span file n
  | N.Generic_arg.Inferred _ | N.Generic_arg.Moded _ -> unsupported span "an introduction"

(* An argument of an instance's full name, `clap[synth$Synth]$Instance`,
   read as [arg] reads an import's. *)
and instance_arg env ~reading (file : file) (a : N.Name_type.instance_arg) : (Ty.arg, problem) result =
  let span = a.N.Name_type.arg_span in
  match a.N.Name_type.arg with
  | N.Name_type.Arg_type (name, written) ->
      let* args = all (instance_arg env ~reading file) written in
      let* t = head env ~reading file name args in
      Ok (Ty.Type t)
  | N.Name_type.Arg_number text -> number span text
  | N.Name_type.Arg_number_ref n -> number_ref env span file n

(* The qualifier `q[args]` stands for in [file]: [q] with the arguments
   spelled as an instance's identity spells them, the key [Collect] files a
   plain import of the instance under. *)
and qualifier_in env ~reading (file : file) (q : N.Name.t) written =
  match written with
  | [] -> Ok q.N.Name.text
  | _ ->
      let* args = all (instance_arg env ~reading file) written in
      Ok (q.N.Name.text ^ spell_args args)

(* `q$name` or `q[args]$name`: [Env.qualified], where an instance's
   arguments, read in [file]'s scope, join [q] in the qualifier the file's
   import registered (packages.md §3.10). *)
and qualified_in env ~reading (file : file) (q : N.Name.t) written name ~members =
  let* key = qualifier_in env ~reading file q written in
  Result.map_error (located file q key) (qualified env file key name ~members)

(* A character of a package's name, which a key ending a longer id may not
   follow. *)
and ident_char = function 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' -> true | _ -> false

(* [Env]'s diagnostic for a qualifier the file has no import for, at [q];
   for an instance the file imports under an `as` alias, it names the
   alias. *)
and located (file : file) (q : N.Name.t) key message =
  let spelled_as =
    Hashtbl.fold
      (fun alias (id, _) found ->
        let k = String.length key and n = String.length id in
        let same = n >= k && String.sub id (n - k) k = key && (n = k || not (ident_char id.[n - k - 1])) in
        if same && not (String.equal alias key) then Some alias else found)
      file.qualifiers None
  in
  match spelled_as with
  | Some alias when key <> q.N.Name.text ->
      (q.N.Name.span, Printf.sprintf "this file imports the instance %s as %s, and spells its members %s" (quote key) (quote alias) (quote (alias ^ "$member")))
  | _ -> (q.N.Name.span, message)

(* A use site reads arguments after pass 1 has made every parameter. *)
let at_use = { visiting = []; reach = None }

(* The arguments an import writes, read in [file]'s scope. *)
let arguments env ~reach (file : file) args =
  all (arg env ~reading:{ visiting = []; reach = Some reach } file) args

(* [qualified_in] outside a type being read. Every use site of `q$name`
   resolves here, so a completion's placeholder after a qualifier is recorded
   here. *)
let qualified env (file : file) (q : N.Name.t) written name ~members =
  let found = qualified_in env ~reading:at_use file q written name ~members in
  (match found with
  | Ok (of_, _, _) when Uses.is_placeholder (Env.uses env) name ->
      Uses.probe (Env.uses env) q.N.Name.span (Uses.Package_member { of_; package = file.package })
  | Ok _ | Error _ -> ());
  found

(* The package `q$` or `q[args]$` names in [file], as [Env.qualified_package]
   finds it. *)
let qualified_package env file q written =
  let* key = qualifier_in env ~reading:at_use file q written in
  Result.map_error (located file q key) (Env.qualified_package env file key)
