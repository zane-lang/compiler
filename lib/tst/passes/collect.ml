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

let declaration env (tables : names) ~kinds pkg file (d : N.Decl.t) =
  let make kind =
    let decl = { id = Env.fresh_decl_id env; package = pkg.name; file; span = d.N.Decl.span; kind } in
    Hashtbl.replace tables.decls decl.id decl;
    pkg.decls <- decl :: pkg.decls;
    Option.iter (fun span -> Uses.add (Env.uses env) ~declaration:true span (Uses.Decl decl.id)) (name_span decl);
    Some decl
  in
  match d.N.Decl.node with
  | N.Decl.Package name ->
      Uses.add (Env.uses env) ~declaration:true name.N.Name.span (Uses.Package pkg.name);
      None
  | N.Decl.Import _ -> None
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
                own name, written bare and without type arguments");
          None)
  (* Pass 2 resolves the package an export line names, as it does an
     import's. *)
  | N.Decl.ExportLine _ -> None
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
               (quote owner.N.Name.text));
          None)
  | N.Decl.Kind { name; value } -> make (Kind_decl { name; value })
  | N.Decl.EnumMap { enum; property; type_; entries } ->
      make (Enum_map { enum; property; type_; entries })
  | N.Decl.Verb v -> make (Verb v)

(* An identifier that does not name a verb names exactly one declaration: two
   types, two constants, or a constant and a function with the same
   identifier would leave a plain identifier naming two declarations with no
   call site to choose between them. Functions overload, and pass 4 decides
   whether two functions may overload each other. *)
(* A declaration named `Either` or `Equal`, which names a kind the
   compiler provides beside `Type` and `#Type` (generics.md §3.3). It
   reuses an identifier in scope (lexical.md §4.5), so it is reported and
   never filed. *)
let provided_kind env span ~name ~what =
  error env span
    (Cite.spec "lexical.md" [ "4.5" ] @@ Printf.sprintf
       "`%s` names a kind the compiler provides beside `Type` and `#Type`, and %s may not \
        reuse an identifier in scope"
       name what)

let provided name = List.mem_assoc (name_of name) Ty.provided_kinds

let file_under_names env (pkg : package) (decl : decl) =
  let report_twice (first : decl) at what =
    Scope.report_duplicate env at ~what (decl_name decl) ~first:first.span
  in
  match decl.kind with
  | Type_decl { name; alias; _ } when provided name ->
      provided_kind env name.N.Name.span ~name:(name_of name) ~what:(if alias then "an alias" else "a type")
  | Kind_decl { name; _ } when provided name -> provided_kind env name.N.Name.span ~name:(name_of name) ~what:"a kind"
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

let new_file ~package path =
  { path; package; qualifiers = Hashtbl.create 4; bare = Hashtbl.create 16; hidden = Hashtbl.create 4 }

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
let export_line env (file : file) library (p : N.Name.t) span =
  let key = path_key library p and at = path_span library p in
  let pkg = package env file.package in
  if not pkg.is_root then
    error env span
      (Cite.spec "packages.md" [ "8.3" ] @@ Printf.sprintf
         "only a plugin or test package carries export lines, and %s is a library package of this build"
         (quote pkg.declared))
  else
    match resolve_key env file key with
    | Found id -> (
        Uses.add (Env.uses env) p.N.Name.span (Uses.Package id);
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

let import_file env (file : file) (decls : N.Decl.t list) =
  let forms : (string, form * Span.t) Hashtbl.t = Hashtbl.create 8 in
  (* The spelling rule: each new spelling of a package is checked against
     the spellings already written for it. *)
  let record pkg form at =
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
  (* The package an import's key names; an error is reported where the key
   names no package. *)
  let imported library (name : N.Name.t) =
    let key = path_key library name and at = path_span library name in
    match resolve_key env file key with
    | Found id ->
        Uses.add (Env.uses env) name.N.Name.span (Uses.Package id);
        Some id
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
    match imported library p with
    | None -> ()
    | Some id -> (
        let spelling = Option.value ~default:p alias in
        if Env.is_upper (name_of spelling) then
          error env spelling.N.Name.span
            (Printf.sprintf
               "an alias keeps the initial case of the name it renames, so the package %s cannot \
                be spelled %s"
               (quote (name_of p))
               (quote (name_of spelling)))
        else
          match Hashtbl.find_opt file.qualifiers (name_of spelling) with
          | Some (other, at) when String.equal other id ->
              error env spelling.N.Name.span
                (Printf.sprintf "%s already names the package %s, at %s"
                   (quote (name_of spelling))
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
              if record id (Whole (name_of spelling)) span then begin
                Option.iter (fun (a : N.Name.t) -> Uses.add (Env.uses env) a.N.Name.span (Uses.Package id)) alias;
                Hashtbl.replace file.qualifiers (name_of spelling) (id, span)
              end)
  in
  (* `import p$`: every public member of the package, bare, but those its
     `hide` list leaves out (packages.md §3.3). Each hidden name must be one
     the import would bring, and leaves out every declaration of it; the
     file may still import a hidden name by a narrower form. *)
  let bring_all library (p : N.Name.t) (hidden : N.Import_member.t list) span =
    match imported library p with
    | None -> ()
    | Some id ->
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
  List.iter
    (fun (d : N.Decl.t) ->
      match d.N.Decl.node with
      | N.Decl.Import { N.Import.node; span } -> (
          match node with
          | N.Import.Package { library; package = p; alias } -> bring_package library p alias span
          (* An alias that names a kind the compiler provides would hide it
             from the file, so it is reported and brings nothing. *)
          | N.Import.Member { alias = Some a; _ } when List.mem_assoc a.N.Import_member.name Ty.provided_kinds ->
              provided_kind env a.N.Import_member.span ~name:a.N.Import_member.name ~what:"an import's alias"
          | N.Import.Member { library; package = p; member; alias } ->
              Option.iter
                (fun id -> bring id member (Option.value ~default:member alias) span)
                (imported library p)
          | N.Import.Members { library; package = p; members } ->
              Option.iter (fun id -> List.iter (fun m -> bring id m m span) members) (imported library p)
          | N.Import.All { library; package = p; hidden } -> bring_all library p hidden span)
      | N.Decl.ExportLine { library; package = p } -> export_line env file library p d.N.Decl.span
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
  match d.N.Decl.node with
  | N.Decl.Import { N.Import.node; span } -> (
      let library, p = N.Import.path node in
      match resolve_key env file (path_key library p) with
      | Found target -> Hashtbl.add edges pkg.name (target, span)
      | Own | Unknown | Not_given | Ambiguous _ | No_libraries | No_library _ | No_shelf _ -> ())
  (* An export line makes the root depend on the library it names, as an
     import does, so a library that imports the root closes a cycle. Only a
     root carries one; any other package's is refused where it is read. *)
  | N.Decl.ExportLine { library; package = p } when pkg.is_root -> (
      match resolve_key env file (path_key library p) with
      | Found target -> Hashtbl.add edges pkg.name (target, d.N.Decl.span)
      | Own | Unknown | Not_given | Ambiguous _ | No_libraries | No_library _ | No_shelf _ -> ())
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
          if List.mem target path then begin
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
  | `Uses ]

(* Fills [tables], which [Semantics.check] has already installed as the
   environment's view of this pass's group. *)
let run (env : reads Env.t) (tables : names) (assembled : Assembly.package list) =
  (* Every package is registered before any import is read, so an import may
     name a package given later on the command line. *)
  let loaded =
    List.map
      (fun (p : Assembly.package) ->
        let files =
          List.map (fun (f : Assembly.file) -> (new_file ~package:p.id f.path, f)) p.files
        in
        let pkg =
          {
            name = p.id;
            declared = p.name;
            imports = p.imports;
            keyed = p.keyed;
            is_root = p.is_root;
            export_lines = [];
            files = List.map fst files;
            decls = [];
            types = Hashtbl.create 16;
            values = Hashtbl.create 16;
            method_names = Hashtbl.create 16;
            any_methods = Hashtbl.create 4;
          }
        in
        Hashtbl.replace tables.packages p.id pkg;
        tables.package_order := !(tables.package_order) @ [ p.id ];
        (pkg, files))
      assembled
  in
  List.iter
    (fun (pkg, files) ->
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
        (fun (file, (f : Assembly.file)) ->
          List.iter
            (fun d -> ignore (declaration env tables ~kinds pkg file d))
            f.sst.N.Package.decls)
        files;
      pkg.decls <- List.rev pkg.decls;
      List.iter (file_under_names env pkg) pkg.decls)
    loaded;
  List.iter
    (fun (_, files) ->
      List.iter
        (fun (file, (f : Assembly.file)) ->
          import_file env file f.sst.N.Package.decls;
          check_import_collisions env file)
        files)
    loaded;
  check_import_cycles env loaded
