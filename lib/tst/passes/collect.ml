(* Passes 1 and 2 (docs/design/semantics.md §3): file every declaration of every
   package under its name, then build each file's import map.

   Nothing here reads a type. Whether two functions of one name form a legal
   overload set needs their parameter types, so that part of the collision
   rule waits for pass 4 ([check_import_overloads]). *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes

let name_of (n : N.Name.t) = n.N.Name.text

(* An import path as the driver's keys spell it (packages.md §3.1): `pkg` for
   a package of the importing project, `lib.pkg` for the shelf `pkg` of the
   library its project's manifest keys `lib`. *)
let path_key library package =
  match library with Some l -> name_of l ^ "." ^ name_of package | None -> name_of package

(* Where the path is written, from its key to its package's name. *)
let path_span library (package : N.Name.t) =
  match library with
  | Some (l : N.Name.t) -> Span.join l.N.Name.span package.N.Name.span
  | None -> package.N.Name.span

(* ---------------------------------------------------------------------- *)
(* Pass 1                                                                 *)
(* ---------------------------------------------------------------------- *)

(* A kind and its requirements name none of their package's parameters, so
   they are the same in every instance of a parameterized package
   (packages.md §2.6): the package itself files them once, and its
   instances reach that declaration ([share_kinds]). *)
let same_in_every_instance = function
  | Kind_decl _ | Constant_requirement _ | Alias_requirement _ -> true
  | Verb v -> v.N.Verb_decl.required
  | Type_decl _ | Constant _ | Enum_map _ -> false

let declaration env (tables : names) ~kinds pkg file (d : N.Decl.t) =
  let make kind =
    if not (Option.is_some pkg.instance_of && same_in_every_instance kind) then begin
      let decl = { id = Env.fresh_decl_id env; package = pkg.name; file; span = d.N.Decl.span; kind } in
      Hashtbl.replace tables.decls decl.id decl;
      pkg.decls <- decl :: pkg.decls;
      Option.iter (fun span -> Uses.add (Env.uses env) ~declaration:true span (Uses.Decl decl.id)) (name_span decl)
    end
  in
  match d.N.Decl.node with
  | N.Decl.Package { name; params } ->
      Uses.add (Env.uses env) ~declaration:true name.N.Name.span (Uses.Package pkg.name);
      (* Every file repeats the header (packages.md §2.4), so each file's
         declares the parameters. An instance shares its home's files and
         parameters, which the home declares. *)
      if Option.is_none pkg.instance_of then
        List.iter
          (fun (g : N.Generic_param.t) ->
            let name = g.N.Generic_param.name in
            Option.iter (Uses.param (Env.uses env) ~declaration:true name.N.Name.span) (List.assoc_opt name.N.Name.text file.header))
          params
  | N.Decl.Import _ -> ()
  | N.Decl.Var { name; type_; value } -> make (Constant { name; type_; value; export = None; owner = None })
  | N.Decl.ExportedVar { name; type_; value; symbol } ->
      make (Constant { name; type_; value; export = Some symbol; owner = None })
  (* An associated member is declared in the home package of its type, which
     it names by the type's own identifier (types.md §3.4). *)
  | N.Decl.Associated_constant { owner; name; type_; value } -> (
      match owner.N.Type_expr.node with
      | N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Ident o; _ }; generics = [] } -> (
          match value with
          | Some value ->
              let qualified = { name with N.Name.text = o.N.Name.text ^ "." ^ name.N.Name.text } in
              make (Constant { name = qualified; type_; value; export = None; owner = Some o })
          | None -> make (Constant_requirement { owner = o; name; type_ }))
      (* Default: a qualified, an intrinsic or a generic owner, a new form included, is not a type of this package. *)
      | _ ->
          error env owner.N.Type_expr.span
            (Cite.spec "types.md" [ "3.4" ]
               "an associated member is declared in the home package of its type, after the type's \
                own name, written bare and without type arguments"))
  (* Pass 2 resolves the package an export line names, as it does an
     import's. *)
  | N.Decl.ExportLine _ -> ()
  | N.Decl.Type { name; params; value } ->
      make (Type_decl { name; params; value; alias = false; owner = None })
  | N.Decl.Alias { name; params; value } ->
      make (Type_decl { name; params; value; alias = true; owner = None })
  (* `alias Synth.Dsp = SynthDsp;` is an alias named `Synth.Dsp`, which no
     bare name reaches; after a kind of this package it is a requirement
     (types.md §3.4, generics.md §3.11). *)
  | N.Decl.Associated_alias { owner; name; value } -> (
      match value with
      | _ when List.mem owner.N.Name.text kinds -> make (Alias_requirement { owner; name; value })
      | N.Alias_value.Type t ->
          let qualified = { name with N.Name.text = owner.N.Name.text ^ "." ^ name.N.Name.text } in
          let value = { N.Type_or_moulded.node = N.Type_or_moulded.Raw t; span = t.N.Type_expr.span } in
          make (Type_decl { name = qualified; params = []; value; alias = true; owner = Some owner })
      | N.Alias_value.Kind k ->
          error env k.N.Kind.span
            (Cite.spec "generics.md" [ "3.11" ] @@ Printf.sprintf
               "%s is not a kind of this package, and only a requirement of a kind its package \
                declares names a kind as an alias's right-hand side; a type's alias names a type"
               (quote owner.N.Name.text)))
  | N.Decl.Kind { name; value } -> make (Kind_decl { name; value })
  | N.Decl.EnumMap { enum; property; type_; entries } ->
      make (Enum_map { enum; property; type_; entries })
  | N.Decl.Verb v -> make (Verb v)

(* An identifier that does not name a verb names exactly one declaration: two
   types, two constants, or a constant and a function with the same
   identifier would leave a plain identifier naming two declarations with no
   call site to choose between them. Functions overload, and pass 4 decides
   whether two functions may overload each other. *)
let file_under_names env (pkg : package) (decl : decl) =
  let report_twice (first : decl) at what =
    Scope.report_duplicate env at ~what (decl_name decl) ~first:first.span
  in
  match decl.kind with
  | Type_decl { name; alias; _ } -> (
      match Hashtbl.find_opt pkg.types (name_of name) with
      | Some first ->
          report_twice first name.N.Name.span (if alias then "alias" else "type")
      | None -> Hashtbl.replace pkg.types (name_of name) decl)
  | Kind_decl { name; _ } -> (
      match Hashtbl.find_opt pkg.types (name_of name) with
      | Some first -> report_twice first name.N.Name.span "kind"
      | None -> Hashtbl.replace pkg.types (name_of name) decl)
  | Constant { name; _ } -> (
      match Hashtbl.find_opt pkg.values (name_of name) with
      | Some (first :: _) -> report_twice first name.N.Name.span "name"
      | _ -> Hashtbl.replace pkg.values (name_of name) [ decl ])
  | Verb { N.Verb_decl.node = N.Verb_decl.Func { name; _ }; _ } -> (
      let existing =
        Option.value ~default:[] (Hashtbl.find_opt pkg.values (name_of name))
      in
      match List.find_opt (fun d -> not (is_function d)) existing with
      | Some constant -> report_twice constant name.N.Name.span "name"
      | None -> Hashtbl.replace pkg.values (name_of name) (existing @ [ decl ]))
  | Verb ({ N.Verb_decl.node = N.Verb_decl.Meth { name; _ }; _ } as v) ->
      Hashtbl.replace pkg.method_names (name_of name) ();
      if Introductions.subject_is_type_param v then
        Hashtbl.add pkg.any_methods (name_of name) decl
  (* A requirement `K.name T;` is filed under `K` in pass 4. *)
  | Verb _ | Enum_map _ | Constant_requirement _ | Alias_requirement _ -> ()

(* Files each kind that [home] declares under its name in the instance [pkg]:
   one kind, whichever instance names it. A declaration of the instance
   that reuses a kind's name is reported where [home] is filed. A kind's
   requirements need no name in [pkg]: the later passes read them among the
   declarations of [home]. *)
let share_kinds (home : package) (pkg : package) =
  List.iter
    (fun (d : decl) ->
      match d.kind with
      | Kind_decl { name; _ } -> Hashtbl.replace pkg.types (name_of name) d
      (* Default: an instance files its own copy of any other declaration that
         a file reaches by an identifier. *)
      | _ -> ())
    home.decls

(* The parameters a parameterized package declares, each standing for
   itself: what the package's own files bind their names to, so that the
   package is checked as it is written, before any argument fills them
   (packages.md §2.6). Pass 3 reports an entry that is neither a kind nor
   `@concepts$Int` ([Type_decls.resolve_headers]). *)
let own_params env ~package (params : N.Generic_param.t list) =
  let own (g : N.Generic_param.t) =
    let name = g.N.Generic_param.name.N.Name.text in
    let param kind = Env.fresh_param env ~of_package:package ~name ~kind ~of_kind:Ty.Error_kind in
    match g.N.Generic_param.type_.N.Concept.node with
    | N.Concept.Kind _ -> (name, Ty.Type (Ty.Veiled (param Ty.Type_kind)))
    | N.Concept.Named n when Introductions.is_integer_concept n ->
        (name, Ty.Number (Ty.Number_param (param Ty.Number_kind)))
    | N.Concept.Named _ -> (name, Ty.Type Ty.Error)
  in
  (* Each parameter is numbered in the order written, which [List.map] does
     not promise. *)
  List.rev (List.fold_left (fun made g -> own g :: made) [] params)

(* The parameters that [bound], made by [own_params], binds. *)
let header_of bound =
  List.filter_map
    (fun (name, (own : Ty.arg)) ->
      match own with
      | Ty.Type (Ty.Veiled p) | Ty.Number (Ty.Number_param p) -> Some (name, p)
      (* Default: an entry that is neither a kind nor `@concepts$Int` made no parameter. *)
      | _ -> None)
    bound

let new_file ~bound ~header ~package path =
  { path; package; qualifiers = Hashtbl.create 4; bare = Hashtbl.create 16; hidden = Hashtbl.create 4; bound; header }

(* ---------------------------------------------------------------------- *)
(* Pass 2                                                                 *)
(* ---------------------------------------------------------------------- *)

(* The spellings a file has already used for a package, so that a second
   spelling of the same package is caught at the import that adds it
   (packages.md §3.4). [All_members] carries the names its `hide` list
   leaves out, which it gives no spelling, so another import may (§3.3). *)
type form = Whole of string | All_members of string list | One_member of string

let form_to_string pkg = function
  | Whole spelling -> "import " ^ spelling
  | All_members [] -> "import " ^ pkg ^ "$"
  | All_members hidden -> "import " ^ pkg ^ "$ hide [" ^ String.concat ", " hidden ^ "]"
  | One_member m -> "import " ^ pkg ^ "$" ^ m

let conflicts a b =
  match (a, b) with
  | Whole _, _ | _, Whole _ -> true
  | All_members _, All_members _ -> true
  | All_members hidden, One_member m | One_member m, All_members hidden -> not (List.mem m hidden)
  | One_member x, One_member y -> String.equal x y

let members_of env pkg name = package_types env pkg name @ package_values env pkg name

(* An export line (packages.md §8.3): only a root package carries one, and
   it names a library package of the build, which its key resolves as an
   import's does. Each package is named once, since a second line would give
   its exported lambdas their C names twice (§8.2). *)
let export_line env ~instance (file : file) library (p : N.Name.t) args span =
  let key = path_key library p and at = path_span library p in
  let pkg = package env file.package in
  if not pkg.is_root then
    error env span
      (Cite.spec "packages.md" [ "8.3" ] @@ Printf.sprintf
         "only a plugin or test package carries export lines, and %s is a library package of this build"
         (quote pkg.declared))
  else
    match resolve_key env file key with
    | Found home -> (
        Uses.add (Env.uses env) p.N.Name.span (Uses.Package home);
        match instance file ~home ~args ~at with
        | None -> ()
        | Some id ->
        match List.assoc_opt id pkg.export_lines with
        | Some earlier ->
            error env span
              (Printf.sprintf "an export line already names %s, at %s" (quote key) (where earlier))
        | None -> pkg.export_lines <- pkg.export_lines @ [ (id, span) ])
    | Own ->
        error env at
          (Cite.spec "packages.md" [ "8.3" ] @@ Printf.sprintf
             "%s is this file's own package; its exported lambdas get their C symbols without an export line, which names a library package"
             (quote key))
    | (Unknown | Not_given | Ambiguous _ | No_libraries | No_library _ | No_shelf _) as found ->
        Option.iter (error env at) (key_message key found)

(* An import or an export line that writes arguments waits until every
   file's other imports are read, since its arguments are read in its file's
   scope ([Package_instances]); [run] then makes the instance it names. *)
type deferred = {
  d_file : file;
  d_line : [ `Import of N.Import.t * string | `Export of N.Name.t option * N.Name.t * Span.t ];
  d_args : N.Generic_arg.t list;
}

(* Whether an import's argument list fits the package it names: a
   parameterized package's import writes one argument for each of its
   parameters, and any other package's writes none (packages.md §3.10).
   [Some home] when it names an instance of [home]. *)
let arity env ~key ~at (target : package) (args : N.Generic_arg.t list) =
  let n = List.length target.params and given = List.length args in
  if n = 0 && given = 0 then `Plain
  else if n = 0 then begin
    error env at
      (Cite.spec "packages.md" [ "3.10" ] @@ Printf.sprintf
         "%s declares no parameters, so an import of it writes no arguments" (quote key));
    `Refused
  end
  else if given = 0 then begin
    error env at
      (Cite.spec "packages.md" [ "3.10" ] @@ Printf.sprintf
         "%s is a parameterized package, and an import of it names an instance by writing its %d \
          argument%s after its name, as `%s[...]`"
         (quote key) n (if n = 1 then "" else "s") key);
    `Refused
  end
  else if n <> given then begin
    error env at
      (Cite.spec "packages.md" [ "3.10" ] @@ Printf.sprintf
         "%s takes %d argument%s, and this import writes %d" (quote key) n (if n = 1 then "" else "s") given);
    `Refused
  end
  else `Instance

(* The spellings each file has written for each package (packages.md
   §3.4), by the file's package and path: an instance's files share their
   paths with their home's. *)
type forms_table = (string * string, (string, form * Span.t) Hashtbl.t) Hashtbl.t

let forms_of (table : forms_table) (file : file) =
  match Hashtbl.find_opt table (file.package, file.path) with
  | Some forms -> forms
  | None ->
      let forms = Hashtbl.create 8 in
      Hashtbl.replace table (file.package, file.path) forms;
      forms

(* Brings what the import [node] writes from the package [id] into
   [file]. *)
let bring_import env (forms : (string, form * Span.t) Hashtbl.t) (file : file) ~id (node : N.Import.node) ~args span =
  (* An instance's files write the imports of its home, which are checked
     there. Two of them that name one instance only because the arguments
     coincide, as `import gui[A];` and `import gui[B];` do where one type
     fills both parameters, are not two spellings that the file writes for
     one package. *)
  let written_here = Option.is_none (package env file.package).instance_of in
  (* The spelling rule: each new spelling of a package is checked against
     the spellings already written for it. *)
  let record pkg form at =
    (not written_here)
    ||
    match
      List.find_opt (fun (f, _) -> conflicts f form) (Hashtbl.find_all forms pkg)
    with
    | Some (earlier, earlier_at) ->
        error env at
          (Printf.sprintf
             "%s gives the members of %s a second spelling, after `%s` at %s; a \
              member has one spelling per file"
             (quote (form_to_string pkg form))
             (quote pkg)
             (form_to_string pkg earlier)
             (where earlier_at));
        false
    | None ->
        Hashtbl.add forms pkg (form, at);
        true
  in
  (* Whether [member] names a member an import of [pkg] may bring; a name
     that does not is reported. *)
  let importable pkg (member : N.Import_member.t) =
    let found = members_of env pkg member.N.Import_member.name in
    let any_method = Hashtbl.mem (package env pkg).any_methods member.N.Import_member.name in
    if found = [] && not any_method then begin
      if Hashtbl.mem (package env pkg).method_names member.N.Import_member.name then
        error env member.N.Import_member.span
          (Printf.sprintf
             "%s is a method, and a method is not importable: it is reached by \
              its subject, as `subject:%s$%s()`"
             (quote member.N.Import_member.name)
             pkg member.N.Import_member.name)
      else
        error env member.N.Import_member.span
          (Messages.no_package_member ~package:pkg member.N.Import_member.name);
      false
    end
    else if is_private member.N.Import_member.name then begin
      error env member.N.Import_member.span
        (Messages.private_to ~package:pkg member.N.Import_member.name);
      false
    end
    else true
  in
  (* The declarations an imported or hidden name stands for, recorded as
     uses of them at [spans]. *)
  let mark_uses pkg name spans =
    let found = members_of env pkg name in
    let methods = Hashtbl.find_all (package env pkg).any_methods name in
    List.iter (fun (d : decl) -> List.iter (fun at -> Uses.add (Env.uses env) at (Uses.Decl d.id)) spans) (found @ methods)
  in
  let bring pkg (member : N.Import_member.t) (spelling : N.Import_member.t) at =
    if not (importable pkg member) then ()
    else if member.N.Import_member.is_type <> spelling.N.Import_member.is_type then
      error env spelling.N.Import_member.span
        (Printf.sprintf
           "an alias keeps the initial case of the name it renames, so %s cannot \
            be spelled %s"
           (quote member.N.Import_member.name)
           (quote spelling.N.Import_member.name))
    else if record pkg (One_member member.N.Import_member.name) at then begin
      (* An alias such as `P` in `import geo$Point as P` names the member too;
         a rename leaves it alone, since its text is not the old name. *)
      let spans =
        if spelling.N.Import_member.span = member.N.Import_member.span then [ member.N.Import_member.span ]
        else [ member.N.Import_member.span; spelling.N.Import_member.span ]
      in
      mark_uses pkg member.N.Import_member.name spans;
      Hashtbl.add file.bare spelling.N.Import_member.name
        { from = pkg; member = member.N.Import_member.name; at }
    end
  in
  (* `import p` or `import p as q`: the package under one qualifier. *)
  let bring_package library (p : N.Name.t) alias span =
    let spelling = Option.value ~default:p alias in
    (* A plain import of an instance gives the file its full name,
       `clap[synth$Synth]$Instance` (packages.md §3.10): the qualifier is
       the package's name with the arguments [id] spells after its home,
       the key [Package_instances.qualifier_in] builds from the same
       arguments at a use site. *)
    let key =
      match alias with
      | None when args <> [] ->
          let home = Assembly.home_of id in
          name_of p ^ String.sub id (String.length home) (String.length id - String.length home)
      | _ -> name_of spelling
    in
    if Env.is_upper (name_of spelling) then
      error env spelling.N.Name.span
        (Printf.sprintf
           "an alias keeps the initial case of the name it renames, so the package %s cannot \
            be spelled %s"
           (quote (name_of p))
           (quote (name_of spelling)))
    else
      match Hashtbl.find_opt file.qualifiers key with
      | Some (other, _) when String.equal other id && not written_here -> ()
      | Some (other, at) when String.equal other id ->
          error env spelling.N.Name.span
            (Printf.sprintf "%s already names the package %s, at %s"
               (quote key)
               (quote other) (where at))
      (* Two packages of one name, as two libraries' shelves may be,
         cannot share a spelling in one file (packages.md §3.4). *)
      | Some (_, at) ->
          error env spelling.N.Name.span
            (Cite.spec "packages.md" [ "3.4" ] @@ Printf.sprintf
               "%s already spells another package, imported at %s; an `as` alias gives %s a \
                spelling of its own"
               (quote (name_of spelling))
               (where at)
               (quote (path_key library p)))
      | None ->
          if record id (Whole key) span then begin
            Option.iter (fun (a : N.Name.t) -> Uses.add (Env.uses env) a.N.Name.span (Uses.Package id)) alias;
            Hashtbl.replace file.qualifiers key (id, span)
          end
  in
  (* `import p$`: every public member of the package, bare, but those its
     `hide` list leaves out (packages.md §3.3). Each hidden name must be one
     the import would bring, and leaves out every declaration of it; the
     file may still import a hidden name by a narrower form. *)
  let bring_all (hidden : N.Import_member.t list) span =
    let hidden = List.filter (importable id) hidden in
    let names = List.map (fun (m : N.Import_member.t) -> m.N.Import_member.name) hidden in
    if record id (All_members names) span then begin
      List.iter (fun (m : N.Import_member.t) -> mark_uses id m.N.Import_member.name [ m.N.Import_member.span ]) hidden;
      List.iter (fun n -> Hashtbl.add file.hidden n id) names;
      let target = package env id in
      Hashtbl.fold (fun n _ acc -> n :: acc) target.types []
      @ Hashtbl.fold (fun n _ acc -> n :: acc) target.values []
      (* A method is found through its subject's type, except a method
         whose subject is a type parameter, which is found by its name
         (functions.md §6.1). *)
      @ Hashtbl.fold (fun n _ acc -> n :: acc) target.any_methods []
      |> List.filter (fun n -> not (is_private n || List.mem n names))
      |> List.sort_uniq String.compare
      |> List.iter (fun n -> Hashtbl.add file.bare n { from = id; member = n; at = span })
    end
  in
  match node with
  | N.Import.Package { library; package = p; alias } -> bring_package library p alias span
  | N.Import.Member { member; alias; _ } -> bring id member (Option.value ~default:member alias) span
  | N.Import.Members { members; _ } -> List.iter (fun m -> bring id m m span) members
  | N.Import.All { hidden; _ } -> bring_all hidden span

(* The package an import's key names; an error is reported where the key
   names no package. *)
let imported env (file : file) library (name : N.Name.t) ~args =
  let key = path_key library name and at = path_span library name in
  match resolve_key env file key with
  | Found id ->
      Uses.add (Env.uses env) name.N.Name.span (Uses.Package id);
      Some id
  (* An instance of the file's own package closes a cycle, which
     [check_import_cycles] reports. *)
  | Own when args <> [] -> None
  | Own ->
      error env at
        (Printf.sprintf
           "%s is this file's own package; its members are available without an \
            import"
           (quote key));
      None
  | (Unknown | Not_given | Ambiguous _ | No_libraries | No_library _ | No_shelf _) as found ->
      Option.iter (error env at) (key_message key found);
      None

(* Pass 2 for one file: every import of a package that takes no parameters
   is read here, and every import of an instance is handed to [defer]. *)
let import_file env ~(forms : forms_table) ~instance ~defer (file : file) (decls : N.Decl.t list) =
  List.iter
    (fun (d : N.Decl.t) ->
      match d.N.Decl.node with
      | N.Decl.Import { import = { N.Import.node; span } as import; args } -> (
          let library, p = N.Import.path node in
          let key = path_key library p and at = path_span library p in
          match imported env file library p ~args with
          | None -> ()
          | Some id -> (
              match arity env ~key ~at (package env id) args with
              | `Plain -> bring_import env (forms_of forms file) file ~id node ~args span
              | `Refused -> ()
              | `Instance -> defer { d_file = file; d_line = `Import (import, id); d_args = args }))
      | N.Decl.ExportLine { library; package = p; args = [] } -> export_line env ~instance file library p [] d.N.Decl.span
      | N.Decl.ExportLine { library; package = p; args } ->
          defer { d_file = file; d_line = `Export (library, p, d.N.Decl.span); d_args = args }
      | _ -> ())
    decls

let report_collision env name b (d : decl) seen =
  let clashes =
    List.filter (fun ((e : decl), _) -> e.id <> d.id && not (is_function d && is_function e)) seen
  in
  match clashes with
  | (other, other_at) :: _ ->
      (* The import reuses an identifier the file's package declares, or
         that an earlier import brought (lexical.md §4.5, packages.md
         §3.8). *)
      Scope.report_reuse env b.at
        ~what:(Printf.sprintf "import from %s" (quote b.from))
        name ~first:(Option.value ~default:other.span other_at)
  | [] -> ()

(* A bare identifier that two imports bring, or that an import and the file's
   own package both declare, is legal only as an overload set of functions
   (packages.md §3.8). Any other case is reported at the import that brought
   the second declaration; an import never shadows. The case of two functions
   needs signatures, and [check_import_overloads] handles it. *)
let check_import_collisions env (file : file) =
  let names = Hashtbl.fold (fun n _ acc -> n :: acc) file.bare [] |> List.sort_uniq String.compare in
  List.iter
    (fun name ->
      let imports = List.rev (Hashtbl.find_all file.bare name) in
      let own = members_of env file.package name in
      (match (Env.package_param env file.package name, imports) with
      | Some first, b :: _ -> Scope.report_parameter_reuse env b.at name ~first
      | _ -> ());
      let seen = ref (List.map (fun d -> (d, None)) own) in
      let bring b (d : decl) =
        report_collision env name b d !seen;
        seen := !seen @ [ (d, Some b.at) ]
      in
      List.iter
        (fun b ->
          members_of env b.from b.member
          |> List.filter (accessible ~from:file.package)
          |> List.iter (bring b))
        imports)
    names

let parameter_key env (d : decl) =
  let param_ty (p : Signature.param) = Ty.without_mut (Ty.strip_mode p.ty) in
  Option.map
    (fun (s : Signature.t) -> Ty.canonical (List.map param_ty s.params))
    (Verbs.signature (Env.verbs env) d.id)

let report_overload env name b (d : decl) seen =
  let key = parameter_key env in
  let same_types ((e : decl), _) =
    e.id <> d.id && e.package <> d.package && key e <> None && key e = key d
  in
  match List.find_opt same_types seen with
  | Some (other, _) ->
      error env b.at
        (Printf.sprintf
           "this import brings %s from %s, which takes the same parameter types as the %s declared \
            at %s; the two cannot be told apart at a call"
           (quote name) (quote b.from) (quote name) (where other.span))
  | None -> ()

(* The half of §3.8 that waits for signatures: functions with one bare
   identifier, from different packages, must differ in their parameter
   types. *)
let check_import_overloads env (file : file) =
  let names = Hashtbl.fold (fun n _ acc -> n :: acc) file.bare [] |> List.sort_uniq String.compare in
  List.iter
    (fun name ->
      let own =
        members_of env file.package name |> List.filter is_function
        |> List.map (fun d -> (d, None))
      in
      let seen = ref own in
      let bring b (d : decl) =
        report_overload env name b d !seen;
        if not (List.exists (fun ((e : decl), _) -> e.id = d.id) !seen) then
          seen := !seen @ [ (d, Some b.at) ]
      in
      List.iter
        (fun b ->
          members_of env b.from b.member
          |> List.filter (fun d -> is_function d && accessible ~from:file.package d)
          |> List.iter (bring b))
        (List.rev (Hashtbl.find_all file.bare name)))
    names

(* ---------------------------------------------------------------------- *)
(* Both passes                                                            *)
(* ---------------------------------------------------------------------- *)

let add_import_edge env edges (pkg : package) file (d : N.Decl.t) =
  let edge library p args span =
    match resolve_key env file (path_key library p) with
    | Found target -> Hashtbl.add edges pkg.name (target, span)
    (* A parameterized package that imports an instance of itself closes a
       cycle (packages.md §4.3), unlike a plain import of a file's own
       package, which [imported] reports. *)
    | Own when args <> [] -> Hashtbl.add edges pkg.name (pkg.name, span)
    | Own | Unknown | Not_given | Ambiguous _ | No_libraries | No_library _ | No_shelf _ -> ()
  in
  match d.N.Decl.node with
  | N.Decl.Import { import = { N.Import.node; span }; args } ->
      let library, p = N.Import.path node in
      edge library p args span
  (* An export line makes the root depend on the library it names, as an
     import does, so a library that imports the root closes a cycle. Only a
     root carries one; any other package's is refused where it is read. *)
  | N.Decl.ExportLine { library; package = p; args } when pkg.is_root -> edge library p args d.N.Decl.span
  | _ -> ()

(* The tail of [path] that starts at [target]. *)
let rec cycle_to target = function
  | p :: rest -> if String.equal p target then p :: rest else cycle_to target rest
  | [] -> []

(* The package dependency graph is acyclic (dependencies.md §10). Each import
   that closes a cycle is reported there, with the packages around the cycle
   in order. *)
let check_import_cycles env (loaded : (package * (file * Assembly.file) list) list) =
  let edges : (string, string * Span.t) Hashtbl.t = Hashtbl.create 16 in
  List.iter
    (fun ((pkg : package), files) ->
      List.iter
        (fun ((file : file), (f : Assembly.file)) ->
          List.iter (add_import_edge env edges pkg file) f.sst.N.Package.decls)
        files)
    loaded;
  let finished = Hashtbl.create 16 in
  let rec visit path name =
    if not (Hashtbl.mem finished name) then begin
      List.iter
        (fun (target, span) ->
          if String.equal target name || List.mem target path then begin
            let cycle = cycle_to target (List.rev (name :: path)) @ [ target ] in
            error env span
              (Cite.spec "dependencies.md" [ "10" ] @@ Printf.sprintf
                 "this import closes a cycle of packages, %s; the packages of a \
                  build import one another without a cycle"
                 (String.concat " -> " (List.map quote cycle)))
          end
          else visit (name :: path) target)
        (List.rev (Hashtbl.find_all edges name));
      Hashtbl.replace finished name ()
    end
  in
  List.iter (visit []) (Names.package_order (Env.names env))

(* What passes 1 and 2 read and write of the environment (docs/design/semantics.md
   §3): they number each declaration, report, record uses, and read the
   names group they fill through its view. *)
type reads =
  [ `Decl_ids
  | `Diagnostics
  | `Names
  | `Param_ids
  | `Uses ]

(* Fills [tables], which [Semantics.check] has already installed as the
   environment's view of this pass's group. *)
(* A parameter's name is in scope in every file of its package, and no
   declaration of the package introduces a symbol of the same name
   (packages.md §2.6). *)
let parameter_reuse env (pkg : package) (params : N.Generic_param.t list) =
  List.iter
    (fun (p : N.Generic_param.t) ->
      let name = p.N.Generic_param.name.N.Name.text in
      Option.to_list (Hashtbl.find_opt pkg.types name) @ Option.value ~default:[] (Hashtbl.find_opt pkg.values name)
      |> List.iter (fun (d : decl) ->
             Scope.report_parameter_reuse env
               (Option.value ~default:d.span (name_span d))
               name ~first:p.N.Generic_param.name.N.Name.span))
    params

let run (env : reads Env.t) (tables : names) (assembled : Assembly.package list) =
  let register ~id ~declared ~imports ~keyed ~is_root ~params ~instance_of files =
    let pkg =
      {
        name = id;
        declared;
        imports;
        keyed;
        is_root;
        export_lines = [];
        files = List.map fst files;
        decls = [];
        types = Hashtbl.create 16;
        values = Hashtbl.create 16;
        method_names = Hashtbl.create 16;
        any_methods = Hashtbl.create 4;
        params;
        instance_of;
        instance_uses = [];
      }
    in
    Hashtbl.replace tables.packages id pkg;
    tables.package_order := !(tables.package_order) @ [ id ];
    (pkg, files)
  in
  (* Pass 1 for one package. *)
  let file_declarations ((pkg : package), files) =
    (* The names of the package's `kind` declarations, which own its requirements. *)
    let kinds =
      List.concat_map
        (fun (_, (f : Assembly.file)) ->
          List.filter_map
            (fun (d : N.Decl.t) ->
              match d.N.Decl.node with
              | N.Decl.Kind { name; _ } -> Some name.N.Name.text
              (* Default: any other declaration, a new one included, is no kind. *)
              | _ -> None)
            f.sst.N.Package.decls)
        files
    in
    List.iter
      (fun (file, (f : Assembly.file)) -> List.iter (declaration env tables ~kinds pkg file) f.sst.N.Package.decls)
      files;
    pkg.decls <- List.rev pkg.decls;
    Option.iter (fun (i : instance) -> share_kinds (package env i.home) pkg) pkg.instance_of;
    List.iter (file_under_names env pkg) pkg.decls;
    parameter_reuse env pkg pkg.params
  in
  (* Every package is registered before any import is read, so an import may
     name a package given later on the command line. *)
  let loaded =
    List.map
      (fun (p : Assembly.package) ->
        let bound = own_params env ~package:p.id p.params in
        let header = header_of bound in
        let files =
          List.map (fun (f : Assembly.file) -> (new_file ~bound ~header ~package:p.id f.path, f)) p.files
        in
        (* Every file repeats the header (packages.md §2.4), so the first
           file's scope determines what every copy of a header names. *)
        (match files with
        | (file, _) :: others ->
            let other_headers = List.map (fun (_, f) -> Array.of_list (Assembly.params_of f)) others in
            List.iteri
              (fun i ((g : N.Generic_param.t), (_, bound)) ->
                match (g.N.Generic_param.type_.N.Concept.node, bound) with
                | N.Concept.Kind k, Ty.Type (Ty.Veiled header_param) ->
                    let kind_repeated =
                      List.filter_map
                        (fun header ->
                          match header.(i).N.Generic_param.type_.N.Concept.node with
                          | N.Concept.Kind k -> Some k
                          | N.Concept.Named _ -> None)
                        other_headers
                    in
                    tables.header_params :=
                      !(tables.header_params) @ [ { header_param; kind_written = (file, k); kind_repeated; reached = None } ]
                (* Default: a number parameter has no kind to resolve. *)
                | _ -> ())
              (List.combine p.params bound)
        | [] -> ());
        register ~id:p.id ~declared:p.name ~imports:p.imports ~keyed:p.keyed ~is_root:p.is_root
          ~params:p.params ~instance_of:None files)
      assembled
  in
  List.iter file_declarations loaded;
  let forms : forms_table = Hashtbl.create 16 in
  let deferred : deferred Queue.t = Queue.create () in
  (* Makes the parameter that `App.Params` stands for where an import of
     `App`'s package passes it on ([Package_instances.reached]). *)
  let reach (p : Ty.param) member kind_written =
    let made =
      Env.fresh_param env ?of_package:p.Ty.of_package ~name:(p.Ty.name ^ "." ^ member) ~kind:Ty.Type_kind
        ~of_kind:Ty.Error_kind
    in
    tables.header_params := !(tables.header_params) @ [ { header_param = made; kind_written; kind_repeated = []; reached = Some (p, member) } ];
    made
  in
  let arguments file args = Package_instances.arguments env ~reach file args in
  (* The parameterized packages each instance was reached through, its own
     home included: an instance never makes another instance of one of
     them, which would be a cycle (packages.md §4.3) that
     [check_import_cycles] reports among the parameterized packages
     themselves. *)
  let chains : (string, string list) Hashtbl.t = Hashtbl.create 8 in
  let chain_of id = Option.value ~default:[ id ] (Hashtbl.find_opt chains id) in
  (* The instance of [home] at [args], made the first time an import names
     it: a package of its own, whose files are its home's with each
     parameter bound to its argument, filed and imported as any package's
     are, except that a kind stays its home's (packages.md §2.6). [None] on a
     cycle. *)
  let rec instantiate ~from ~home args =
    let id = Package_instances.identity ~home args in
    let chain = chain_of from in
    if Hashtbl.mem tables.packages id then Some id
    else if List.mem home chain then None
    else begin
      let template = package env home in
      let bound =
        List.combine (List.map (fun (p : N.Generic_param.t) -> p.N.Generic_param.name.N.Name.text) template.params) args
      in
      let header = match template.files with file :: _ -> file.header | [] -> [] in
      let sources = List.find_map (fun (p : Assembly.package) -> if p.id = home then Some p.files else None) assembled in
      let files =
        List.map (fun (f : Assembly.file) -> (new_file ~bound ~header ~package:id f.path, f)) (Option.value ~default:[] sources)
      in
      let made =
        register ~id ~declared:template.declared ~imports:template.imports ~keyed:template.keyed ~is_root:false
          ~params:[] ~instance_of:(Some { home; args }) files
      in
      Hashtbl.replace chains id (home :: chain);
      file_declarations made;
      List.iter (fun (file, (f : Assembly.file)) -> imports_of file f) files;
      Some id
    end
  (* The package an import or an export line with [args] names from [file]:
     [home] itself when it takes no parameters, or its instance at
     [args]. *)
  and instance (file : file) ~home ~args ~at =
    let key = (package env home).declared in
    match arity env ~key ~at (package env home) args with
    | `Plain -> Some home
    | `Refused -> None
    | `Instance -> (
        match arguments file args with
        | Error (span, message) ->
            error env span message;
            None
        | Ok values ->
            let made = instantiate ~from:file.package ~home values in
            Option.iter
              (fun id ->
                let user = package env file.package in
                user.instance_uses <- user.instance_uses @ [ { use_file = file; written = args; use_instance = id; use_at = at } ])
              made;
            made)
  and imports_of file (f : Assembly.file) =
    import_file env ~forms ~instance ~defer:(fun d -> Queue.push d deferred) file f.sst.N.Package.decls
  in
  List.iter (fun (_, files) -> List.iter (fun (file, f) -> imports_of file f) files) loaded;
  let settle d =
    match d.d_line with
    | `Import ({ N.Import.node; span }, home) -> (
        let library, p = N.Import.path node in
        match instance d.d_file ~home ~args:d.d_args ~at:(path_span library p) with
        | Some id -> bring_import env (forms_of forms d.d_file) d.d_file ~id node ~args:d.d_args span
        | None -> ())
    | `Export (library, p, span) -> export_line env ~instance d.d_file library p d.d_args span
  in
  (* The lines that write arguments, once every other import of their files
     is read; a new instance's own imports join the queue. An argument may
     name a package that another such import brings, `import c[p$Thing];`
     before `import p[Int] as p;`, so a line whose arguments cannot be read
     yet waits for the next round, and is reported only once a round
     settles no line. *)
  let rec rounds () =
    let waiting = ref [] and settled = ref false in
    while not (Queue.is_empty deferred) do
      let d = Queue.pop deferred in
      match arguments d.d_file d.d_args with
      | Error _ -> waiting := d :: !waiting
      | Ok _ ->
          settled := true;
          settle d
    done;
    let waiting = List.rev !waiting in
    if waiting <> [] && !settled then begin
      List.iter (fun d -> Queue.push d deferred) waiting;
      rounds ()
    end
    else List.iter settle waiting
  in
  rounds ();
  List.iter
    (fun name -> List.iter (check_import_collisions env) (package env name).files)
    (Names.package_order (Env.names env));
  check_import_cycles env loaded
