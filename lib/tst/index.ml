(* The facts a check found about the names of a build, for the language server
   (docs/design/language-server.md): every use [Uses] recorded, and a
   description of each target a use can name. *)

open Env
module S = Signature
module Span = Source.Span

type kind =
  | Struct
  | Variant
  | Enum
  | Handle
  | Distinct
  | Alias
  | Kind
  | Constant
  | Function
  | Method
  | Operator
  | Constructor
  | Subscript
  | Flip
  | Enum_map

type entry = {
  name : string;
  kind : kind;
  (* The identity of the package that declares it. *)
  package : string;
  path : string;
  (* The whole declaration, whose first line a documentation comment
     precedes. *)
  span : Span.t;
  (* The declaration as a reader would write it: a signature, a type's
     definition, a constant's type. *)
  detail : string;
}

(* What a member completion offers. A method has the signature a call of it
   reaches. *)
type member_kind = Field_member | Case_member | Enum_member | Map_member | Method_member of S.t

type t = {
  uses : Uses.use list;
  decls : (int, entry) Hashtbl.t;
  (* The type of each struct field and variant case. *)
  fields : (Ty.type_id * string, Ty.t) Hashtbl.t;
  locals : (int, Nodes.Local.t) Hashtbl.t;
  parameters : (int, unit) Hashtbl.t;
  params : (int, Ty.param) Hashtbl.t;
  probes : (Span.t * Uses.probe) list;
  (* The members a value of a type offers in a file of [package] at [path]:
     fields, cases, enum maps and methods, each with its [member_kind] and a
     description, under the rules the checker reads them by. *)
  members_of : Ty.t -> package:string -> path:string -> (string * member_kind * string) list;
  (* The methods of the package [of_] that `value:of_$name(...)` reaches in a
     file of [package], for a value of this type. *)
  package_methods : Ty.t -> of_:string -> package:string -> (string * member_kind * string) list;
  (* The members of the package [of_] that a file of [package] names after
     `of_$`, or in an import of [of_], which may also name a method of any
     subject: each with its [kind] and description. None when the build does
     not hold [of_]. *)
  package_members : of_:string -> package:string -> (string * kind * string) list;
  (* The members of a type itself: an enum's members and a variant's
     cases. *)
  type_members_of : Ty.t -> (string * member_kind * string) list;
  (* The names a file can write: the declarations of its own package and the
     members its imports bring bare, each with its [kind] and description,
     and the qualifiers it may write before `$`. [of_package] picks among
     the copies of the file that the instances of a parameterized package hold. *)
  in_scope : ?of_package:string -> path:string -> unit -> (string * kind * string) list * string list;
  (* The package identities of the build, the root first. *)
  packages : string list;
  (* The place of each error in a generic body that the diagnostic reports
     elsewhere, at the origin of an instance ([Env.report]). *)
  errors_in_instances : Span.t list;
}

let params_to_string (ps : Ty.param list) =
  match ps with
  | [] -> ""
  | ps ->
      "["
      ^ String.concat ", "
          (List.map
             (fun (p : Ty.param) ->
               p.Ty.name ^ match p.Ty.kind with
               | Ty.Type_kind -> " " ^ Ty.kind_to_string p.Ty.of_kind
               | Ty.Number_kind -> " @concepts$Int")
             ps)
      ^ "]"

let fields_to_string fs = String.concat "; " (List.map (fun (n, t) -> n ^ " " ^ Ty.to_string t) fs)

let describe env (d : decl) : (kind * string) option =
  let name = decl_name d in
  match d.kind with
  | Kind_decl { value; _ } -> Some (Kind, Printf.sprintf "kind %s = %s" name (Introductions.kind_text value))
  | Type_decl { alias = true; _ } -> (
      match Type_table.alias_info (Env.types env) d.id with
      | Some a ->
          let target = match a.target with Some t -> Ty.to_string t | None -> "?" in
          Some (Alias, Printf.sprintf "alias %s%s = %s" name (params_to_string a.alias_params) target)
      | None -> (
          (* An alias of a mould is registered as a type. *)
          match Type_table.type_info (Env.types env) d.id with
          | Some _ -> None
          | None -> Some (Alias, "alias " ^ name)))
  | Type_decl _ -> None
  | Constant_requirement { owner; name; _ } ->
      Some (Constant, Printf.sprintf "requirement %s.%s" owner.N.Name.text name.N.Name.text)
  | Alias_requirement { owner; name; _ } ->
      Some (Alias, Printf.sprintf "requirement alias %s.%s" owner.N.Name.text name.N.Name.text)
  | Constant _ ->
      let ty = Option.value ~default:Ty.Error (Verbs.constant_type (Env.verbs env) d.id) in
      Some (Constant, Printf.sprintf "%s %s" name (Ty.to_string ty))
  | Enum_map _ ->
      let ty = Option.value ~default:Ty.Error (Verbs.constant_type (Env.verbs env) d.id) in
      Some (Enum_map, Printf.sprintf "%s %s" name (Ty.to_string ty))
  | Verb _ -> (
      match Verbs.signature (Env.verbs env) d.id with
      | None -> None
      | Some s ->
          let kind =
            match s.S.kind with
            | S.Function -> Function
            | S.Method -> Method
            | S.Operator -> Operator
            | S.Flip -> Flip
            | S.Constructor _ -> Constructor
            | S.Subscript -> Subscript
            | S.Associated_constant _ -> Constant
            | S.Associated_alias _ -> Alias
          in
          Some (kind, S.to_string s))

let type_entry (info : type_info) =
  let header = info.tid.Ty.name ^ params_to_string info.params in
  let reference = match info.reference with Some true -> "#" | _ -> "" in
  match info.definition with
  | Some (Struct fs) -> (Struct, Printf.sprintf "type %s = %sstruct{ %s }" header reference (fields_to_string fs))
  | Some (Variant cs) -> (Variant, Printf.sprintf "type %s = %svariant{ %s }" header reference (fields_to_string cs))
  | Some (Enum ms) -> (Enum, Printf.sprintf "type %s = enum{ %s }" header (String.concat "; " ms))
  | Some (Handle ({ Nodes.Handle.extern = Some e; _ } as h)) ->
      let init = match e.Nodes.Handle.init with Some f -> Printf.sprintf " init = %s;" f | None -> "" in
      ( Handle,
        Printf.sprintf "type %s = #extern{ cType = %s; global = %s;%s }" header h.Nodes.Handle.c_type e.Nodes.Handle.global init )
  | Some (Handle h) -> (Handle, Printf.sprintf "type %s = #handle{ cType = %s }" header h.Nodes.Handle.c_type)
  | Some (Distinct t) -> (Distinct, Printf.sprintf "type %s = %s" header (Ty.to_string t))
  | None -> (Distinct, "type " ^ header)

(* The identifier the index shows for [d]: the member of a named constructor
   such as `Box.make`, and [decl_name] for every other declaration. *)
let index_name (d : decl) =
  match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Constructor { member = Some m; _ }; _ } -> m.N.Name.text
  | _ -> decl_name d

(* Whether a method's subject takes a value of [a]: the same type, with
   the same arguments where the method fixes them. *)
let rec fits (p : Ty.t) (a : Ty.t) =
  let p = Ty.strip_mode p and a = Ty.strip_mode a in
  let fixed = function
    | Ty.Param _ | Ty.Error -> false
    | Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Veiled _ -> true
  in
  (* A parameter takes any type, and a type that failed to type fits any. *)
  (not (fixed p)) || a = Ty.Error
  ||
  match (p, a) with
  (* Below a declared or intrinsic type, each argument fits in turn; any
     other type fits only itself. *)
  | (Ty.Named _ | Ty.Intrinsic _), _ -> (
      match Ty.zip p a with
      | Some (types, numbers) ->
          List.for_all (fun (p, a) -> fits p a) types
          && List.for_all (fun (n, m) -> match n with Ty.Number_param _ -> true | Ty.Known _ -> n = m) numbers
      | None -> false)
  | (Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error), _ -> p = a

(* Whether [s] is a method whose subject takes a value of [t]. *)
let subject_fits (s : S.t) t = match s.S.params with { S.ty; _ } :: _ -> fits ty t | [] -> false

(* What the index reads of the environment once the check is done
   (docs/design/semantics.md §3). *)
type reads =
  [ `Names
  | `Types
  | `Verbs ]

let build (env : reads Env.t) ~errors_in_instances (uses : Uses.t) : t =
  let decls = Hashtbl.create 256 in
  let fields = Hashtbl.create 64 in
  Names.fold_decls
    (fun id (d : decl) () ->
      let add kind detail =
        Hashtbl.replace decls id { name = index_name d; kind; package = d.package; path = d.file.path; span = d.span; detail }
      in
      match Type_table.type_info (Env.types env) id with
      | Some info ->
          let kind, detail = type_entry info in
          add kind detail;
          (match info.definition with
          | Some (Struct fs | Variant fs) -> List.iter (fun (n, t) -> Hashtbl.replace fields (info.tid, n) t) fs
          | _ -> ())
      | None -> Option.iter (fun (kind, detail) -> add kind detail) (describe env d))
    (Env.names env) ();
  let files () = List.concat_map (fun name -> (package env name).files) (Names.package_order (Env.names env)) in
  (* The copy of the file at [path] that answers for it: the one [of_package]
     holds, when a check reached the file there. A parameterized
     package and each of its instances hold a copy of their own, whose
     imports and scopes are read with that package's arguments. Otherwise an
     instance's copy answers when there is one, since the types it shows
     are the program's, and else the parameterized package's own. *)
  let analyzed ?of_package path =
    let copies = List.filter (fun (f : file) -> String.equal f.path path) (files ()) in
    let filled (f : file) = not (Env.is_template env f.package) in
    let asked (f : file) = Option.equal String.equal of_package (Some f.package) in
    List.find_opt asked copies
    |> (function None -> List.find_opt filled copies | found -> found)
    |> function None -> List.nth_opt copies 0 | found -> found
  in
  let add_method name (s : S.t) acc =
    let detail = S.to_string s in
    if List.exists (fun (n, _, d) -> String.equal n name && String.equal d detail) acc then acc
    else (name, Method_member s, detail) :: acc
  in
  let by_name = List.sort_uniq (fun (n, _, d) (n', _, d') -> compare (n, d) (n', d')) in
  let members_of (t : Ty.t) ~package ~path =
    let visible_field (tid : Ty.type_id) n = String.equal tid.Ty.package package || not (is_private n) in
    let tid, own =
      match Context.definition env t with
      | Some (tid, Struct fs) -> (tid, List.filter_map (fun (n, ft) -> if visible_field tid n then Some (n, Field_member, Ty.to_string ft) else None) fs)
      | Some (tid, Variant cs) -> (tid, List.map (fun (n, ct) -> (n, Case_member, Ty.to_string ct)) cs)
      | Some (tid, _) -> (tid, [])
      | None -> ({ Ty.package = ""; name = "" }, [])
    in
    (* An enum map is found where Members.map_read finds it: in the enum's
       home package, then in the current package. *)
    let maps =
      Names.fold_decls
        (fun _ (d : decl) acc ->
          match d.kind with
          | Enum_map { property; _ } when not (List.exists (fun (n, _, _) -> n = property.N.Name.text) acc) -> (
              let all = Option.value ~default:[] (Verbs.enum_maps (Env.verbs env) (tid, property.N.Name.text)) in
              let in_package p = List.filter (fun (m : enum_map) -> m.map_decl.package = p) all in
              match in_package tid.Ty.package @ in_package package with
              | m :: _ -> (property.N.Name.text, Map_member, Ty.to_string m.map_ty) :: acc
              | [] -> acc)
          | _ -> acc)
        (Env.names env) []
    in
    let home = Verb_signatures.home t in
    let subject_fits s = subject_fits s t in
    (* Method_calls.method_call reaches a method of the subject's home package or
       of the current package, and Context.accessible_sig hides another
       package's private method. A method of any subject is reached in the
       current package or through an import alone. *)
    let reachable (s : S.t) =
      match s.S.home with
      | S.Package p -> p = package || (Some s.S.home = home && not (S.takes_any_subject s || is_private s.S.name))
      | S.Namespace _ -> Some s.S.home = home && not (S.takes_any_subject s)
    in
    let methods =
      Verbs.fold_methods (fun name (s : S.t) acc -> if reachable s && subject_fits s then add_method name s acc else acc) (Env.verbs env) []
    in
    (* A method of any subject that the file imports, under the file's
       spelling of it, as Method_calls.any_subject finds it: among the methods of
       the importing package, which another package sees only when public. *)
    let imported =
      (* Each instance holds its own copy of the file, with the imports
         its arguments read: the probe's package picks the copy. *)
      let mine (f : file) = String.equal f.path path && String.equal f.package package in
      match List.find_opt mine (files ()) with
      | None -> []
      | Some file ->
          let any_subject (b : bare) (s : S.t) =
            s.S.home = S.Package b.from
            && (b.from = package || not (is_private s.S.name))
            && S.takes_any_subject s
          in
          Hashtbl.fold
            (fun spelling (b : bare) acc ->
              List.fold_left
                (fun acc s -> if any_subject b s then add_method spelling s acc else acc)
                acc (Verbs.methods (Env.verbs env) b.member))
            file.bare []
    in
    own @ List.rev maps @ by_name (methods @ imported)
  in
  let package_methods (t : Ty.t) ~of_ ~package =
    Verbs.fold_methods
      (fun name (s : S.t) acc ->
        if s.S.home = S.Package of_ && (of_ = package || not (is_private name)) && subject_fits s t then add_method name s acc else acc)
      (Env.verbs env) []
    |> by_name
  in
  let package_members ~of_ ~package:from =
    if not (List.mem of_ (Names.package_order (Env.names env))) then []
    else
      let target = package env of_ in
      Env.importable_names env of_
      |> List.concat_map (fun name ->
             package_types env of_ name @ package_values env of_ name @ Hashtbl.find_all target.any_methods name
             |> List.filter (accessible ~from)
             |> List.filter_map (fun (d : decl) ->
                    Option.map (fun (e : entry) -> (name, e.kind, e.detail)) (Hashtbl.find_opt decls d.id)))
  in
  let type_members_of (t : Ty.t) =
    match Context.definition env t with
    | Some (tid, Enum ms) -> List.map (fun m -> (m, Enum_member, tid.Ty.name)) ms
    | Some (_, Variant cs) -> List.map (fun (n, ct) -> (n, Case_member, Ty.to_string ct)) cs
    | _ -> []
  in
  let in_scope ?of_package ~path () =
    match analyzed ?of_package path with
    | None -> ([], [])
    | Some file ->
        let entry (d : decl) =
          Option.map (fun (e : entry) -> (e.name, e.kind, e.detail)) (Hashtbl.find_opt decls d.id)
        in
        (* A kind's constant or alias requirement keeps its entry for
           navigation, but no bare name reaches it: a generic body writes it
           through a type parameter, as `T.Item` (generics.md §3.8). *)
        let reachable (d : decl) =
          match d.kind with
          | Constant_requirement _ | Alias_requirement _ -> false
          (* Default: any other declaration, a new one included, is named as written. *)
          | _ -> true
        in
        let own = List.filter_map entry (List.filter reachable (package env file.package).decls) in
        let bare =
          Hashtbl.fold
            (fun spelling (b : bare) acc ->
              let found = package_types env b.from b.member @ package_values env b.from b.member in
              List.filter_map (fun d -> Option.map (fun (_, k, detail) -> (spelling, k, detail)) (entry d)) found @ acc)
            file.bare []
        in
        let qualifiers = Hashtbl.fold (fun q _ acc -> q :: acc) file.qualifiers [] in
        (own @ bare, List.sort_uniq compare qualifiers)
  in
  {
    uses = uses.Uses.uses;
    decls;
    fields;
    locals = uses.Uses.locals;
    parameters = uses.Uses.parameters;
    params = uses.Uses.params;
    probes = uses.Uses.probes;
    members_of;
    package_methods;
    package_members;
    type_members_of;
    in_scope;
    packages = Names.package_order (Env.names env);
    errors_in_instances;
  }
