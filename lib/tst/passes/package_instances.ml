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
   Pass 4 resolves each argument again with the resolver, at the import, and
   checks whether it satisfies its parameter ([Package_args]).
   See docs/design/semantics.md sem-D15. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes

type problem = Span.t * string

let ( let* ) = Result.bind

let rec all = function
  | [] -> Ok []
  | r :: rest ->
      let* x = r in
      let* xs = all rest in
      Ok (x :: xs)

let unsupported span what =
  Error
    ( span,
      Cite.spec "packages.md" [ "3.10" ] @@ Printf.sprintf
        "%s does not fill a package's parameter: an argument names a type, a compile-time integer, a \
         parameter of the importing package, or an associated alias reached through one"
        what )

(* A file whose scope also binds [names] to [args]: an alias's own header
   parameters, read where the alias is declared. *)
let binding (file : file) names args = { file with bound = List.combine names args @ file.bound }

(* An argument as an instance's identity spells it: a type by its package's
   identity, stamp included, and its name, an intrinsic type with `%` for
   its namespace's `@`, as a symbol writes it (docs/design/symbols.md), and
   a number in decimal. The identity of an instance is its home package's
   with the arguments after it, `clap[synth$Synth]`
   (dependencies.md §6.1). *)
let rec spell_ty = function
  | Ty.Named (tid, args) -> tid.Ty.package ^ "$" ^ tid.Ty.name ^ spell_args args
  | Ty.Intrinsic { namespace; name; args } -> "%" ^ namespace ^ "$" ^ name ^ spell_args args
  (* Default: [arguments] reads every argument as a named or intrinsic type
     or a number. *)
  | t -> Ty.to_string t

and spell_args = function [] -> "" | args -> "[" ^ String.concat ", " (List.map spell_arg args) ^ "]"
and spell_arg = function Ty.Type t -> spell_ty t | Ty.Number n -> Ty.number_to_string n

let identity ~home args = home ^ spell_args args

(* A compile-time integer argument, and a number parameter of the importing
   package passed on. *)
let number span text =
  match int_of_string_opt (String.concat "" (String.split_on_char '\'' text)) with
  | Some n -> Ok (Ty.Number (Ty.Known n))
  | None -> Error (span, Printf.sprintf "%s is not a number this compiler can represent" (quote text))

let number_ref span (file : file) (n : N.Name.t) =
  match List.assoc_opt n.N.Name.text file.bound with
  | Some (Ty.Number _ as number) -> Ok number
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

(* [d]'s type with [args], following an alias to what it names. [visiting]
   holds the aliases being read, so a cycle among them ends here; pass 3
   reports it at the alias. *)
let rec declared env ~visiting span (d : decl) (args : Ty.arg list) : (Ty.t, problem) result =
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
      if List.mem d.id visiting then Error (span, Printf.sprintf "the alias %s names itself" (quote (decl_name d)))
      else
        let names = List.map (fun (p : N.Generic_param.t) -> p.N.Generic_param.name.N.Name.text) params in
        match value.N.Type_or_moulded.node with
        | N.Type_or_moulded.Raw t -> type_ env ~visiting:(d.id :: visiting) (binding d.file names args) t
        | N.Type_or_moulded.Moulded _ -> Error (span, Printf.sprintf "%s is not a type an argument names" (quote (decl_name d))))
  (* Default: a kind, a constant or a verb, a new declaration included, is no type. *)
  | _ -> Error (span, Printf.sprintf "%s is not a type" (quote (decl_name d)))

(* The one accessible type [found] holds, as [what] spells it. *)
and found_type env ~visiting span what (found : decl list) args =
  match found with
  | d :: _ -> declared env ~visiting span d args
  | [] -> Error (span, Printf.sprintf "no type named %s is in scope" (quote what))

and head env ~visiting (file : file) (name : N.Name_type.t) (args : Ty.arg list) : (Ty.t, problem) result =
  let span = name.N.Name_type.span in
  match name.N.Name_type.node with
  | N.Name_type.Ident id -> (
      let text = id.N.Name.text in
      match (List.assoc_opt text file.bound, args) with
      | Some (Ty.Type t), [] -> Ok t
      | Some (Ty.Type _), _ :: _ -> Error (span, Printf.sprintf "the parameter %s takes no type arguments" (quote text))
      | Some (Ty.Number _), _ -> Error (span, Printf.sprintf "%s is a number parameter, not a type" (quote text))
      | None, _ -> found_type env ~visiting span text (lookup_types env file text) args)
  | N.Name_type.Qualified { package = q; args = written; ident } -> (
      let* found = qualified_in env ~visiting file q written ident.N.Name.text ~members:(package_types env) in
      match found with (pkg, _, reachable) -> found_type env ~visiting span (pkg ^ "$" ^ ident.N.Name.text) reachable args)
  | N.Name_type.Intrinsic { package = ns; ident } -> (
      let ns = ns.N.Name.text and text = ident.N.Name.text in
      match (Intrinsic.concept_of ns text, Intrinsics.find_type ns text) with
      | None, Some _ -> Ok (Ty.Intrinsic { namespace = ns; name = text; args })
      | Some _, _ -> unsupported span (Printf.sprintf "the concept type %s" (quote ("@" ^ ns ^ "$" ^ text)))
      | None, None -> Error (span, Printf.sprintf "no intrinsic type %s" (quote ("@" ^ ns ^ "$" ^ text))))
  | N.Name_type.Member { owner; member } -> (
      let* owner_ty = head env ~visiting file owner [] in
      match owner_ty with
      (* The owner's own arguments leave its associated aliases as they
         are, as [Type_decls.associated_member] reads them. *)
      | Ty.Named (tid, _) -> (
          let qualified = tid.Ty.name ^ "." ^ member.N.Name.text in
          match package_types env tid.Ty.package qualified with
          | d :: _ -> declared env ~visiting span d args
          | [] ->
              Error
                ( span,
                  Printf.sprintf "%s declares no associated alias %s" (quote (Ty.to_string owner_ty))
                    (quote member.N.Name.text) ))
      (* Default: an associated alias is reached through a declared type alone. *)
      | _ -> unsupported span (Printf.sprintf "an associated alias of %s" (quote (Ty.to_string owner_ty))))

and type_ env ~visiting (file : file) (t : N.Type_expr.t) : (Ty.t, problem) result =
  let span = t.N.Type_expr.span in
  match t.N.Type_expr.node with
  | N.Type_expr.Path { name; generics } ->
      let* args = all (List.map (arg env ~visiting file) generics) in
      head env ~visiting file name args
  | N.Type_expr.Reference _ -> unsupported span "an `&` type"
  | N.Type_expr.Roaming _ -> unsupported span "a `^` type"
  | N.Type_expr.Verb _ -> unsupported span "a verb type"

and arg env ~visiting (file : file) (a : N.Generic_arg.t) : (Ty.arg, problem) result =
  let span = a.N.Generic_arg.span in
  match a.N.Generic_arg.node with
  | N.Generic_arg.Type t ->
      let* t = type_ env ~visiting file t in
      Ok (Ty.Type t)
  | N.Generic_arg.Number text -> number span text
  | N.Generic_arg.NumberRef n -> number_ref span file n
  | N.Generic_arg.Inferred _ | N.Generic_arg.Moded _ -> unsupported span "an introduction"

(* An argument of an instance's full name, `clap[synth$Synth]$Instance`,
   read as [arg] reads an import's. *)
and instance_arg env ~visiting (file : file) (a : N.Name_type.instance_arg) : (Ty.arg, problem) result =
  let span = a.N.Name_type.arg_span in
  match a.N.Name_type.arg with
  | N.Name_type.Arg_type (name, written) ->
      let* args = all (List.map (instance_arg env ~visiting file) written) in
      let* t = head env ~visiting file name args in
      Ok (Ty.Type t)
  | N.Name_type.Arg_number text -> number span text
  | N.Name_type.Arg_number_ref n -> number_ref span file n

(* The qualifier `q[args]` stands for in [file]: [q] with the arguments
   spelled as an instance's identity spells them, the key [Collect] files a
   plain import of the instance under. *)
and qualifier_in env ~visiting (file : file) (q : N.Name.t) written =
  match written with
  | [] -> Ok q.N.Name.text
  | _ ->
      let* args = all (List.map (instance_arg env ~visiting file) written) in
      Ok (q.N.Name.text ^ spell_args args)

(* `q$name` or `q[args]$name`: [Env.qualified], where an instance's
   arguments, read in [file]'s scope, join [q] in the qualifier the file's
   import registered (packages.md §3.10). *)
and qualified_in env ~visiting (file : file) (q : N.Name.t) written name ~members =
  let* key = qualifier_in env ~visiting file q written in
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

(* The arguments an import writes, read in [file]'s scope. *)
let arguments env (file : file) args = all (List.map (arg env ~visiting:[] file) args)

(* [qualified_in] outside a type being read. *)
let qualified env file q written name ~members = qualified_in env ~visiting:[] file q written name ~members

(* The package `q$` or `q[args]$` names in [file], as [Env.qualified_package]
   finds it. *)
let qualified_package env file q written =
  let* key = qualifier_in env ~visiting:[] file q written in
  Result.map_error (located file q key) (Env.qualified_package env file key)
