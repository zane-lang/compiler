(* Pass 5's driver (docs/design/semantics.md §3): the walk [Check] assembles,
   run over every verb body, declared subscript's value, field-constructor
   default, constant and enum-map entry of the build, and every generic
   instance a call asked for, into the program's declarations. The analyses
   and lowering read the bodies this pass builds through [Bodies]. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Instances
open Overloads
open Termination
open Check

let verb_body (d : decl) =
  match d.kind with
  | Verb v -> (
      match v.N.Verb_decl.node with
      (* A foreign verb's body is C (ffi.md §3.1). *)
      | N.Verb_decl.Func { foreign = Some _; _ } | N.Verb_decl.Meth { foreign = Some _; _ } -> None
      | N.Verb_decl.Func { body; _ }
      | N.Verb_decl.Meth { body; _ }
      | N.Verb_decl.Op { body; _ }
      | N.Verb_decl.Flip { body; _ }
      | N.Verb_decl.Constructor { body; _ } -> Some body
      | N.Verb_decl.Subscript _ -> None)
  | _ -> None

(* The capability parameters of the root package's `main`, each written
   parameter with its resolution, which pass 4 took out of its signature
   (effects.md §6.1). *)
let main_capabilities env (d : decl) =
  match (Verbs.entry_params (Env.verbs env) d.id, d.kind) with
  | [], _ -> None
  | params, Verb { N.Verb_decl.node = N.Verb_decl.Func { params = written; _ }; _ } ->
      Some
        (List.filter_map
           (fun (w : N.Param.t) ->
             Option.map
               (fun (p : S.param) -> (w, Entry_points.resolve env p.S.ty))
               (List.find_opt (fun (p : S.param) -> p.S.name = w.N.Param.name.N.Name.text) params))
           written)
  | _ -> None

(* The start-up functions of the foreign capabilities that the build's
   entry points, its `main` and [exports], have capability parameters
   resolving to (ffi.md §5.1), each once. A build with no root, a library's,
   makes no start-up calls, but a `comptime` call in any of its exported
   lambdas starts the capability it reads through (§5.4), so its every
   exported lambda counts. *)
let startups env (exports : T.Export.t list) =
  let decls = List.concat_map (fun name -> (package env name).decls) (program_packages env) in
  let library = if Option.is_none (Exports.root env) then List.concat_map (Constants.capabilities env) decls else [] in
  let received =
    List.concat_map
      (fun (d : decl) ->
        if (package env d.package).is_root then
          match d.kind with
          | Verb { N.Verb_decl.node = N.Verb_decl.Func { name; _ }; _ } when name.N.Name.text = "main" ->
              List.concat_map
                (fun (_, r) -> Entry_points.resolves_to r)
                (Option.value ~default:[] (main_capabilities env d))
          | _ -> []
        else [])
      decls
    @ List.concat_map (fun (e : T.Export.t) -> Constants.capabilities env (Names.decl (Env.names env) e.T.Export.decl)) exports
    @ library
  in
  List.fold_left
    (fun acc t ->
      match Ty.strip_mode t with
      | Ty.Named (tid, []) -> (
          match Type_decls.type_info_of_id env tid with
          | Some { definition = Some (Handle { T.Handle.extern = Some { T.Handle.global; init = Some init }; _ }); _ } ->
              let s = { T.Startup.symbol = global; package = tid.Ty.package; init } in
              if List.mem s acc then acc else acc @ [ s ]
          | _ -> acc)
      (* Default: an intrinsic capability, or any other type, has no start-up function. *)
      | _ -> acc)
    [] received

let is_main env (d : decl) =
  (package env d.package).is_root
  && match d.kind with Verb { N.Verb_decl.node = N.Verb_decl.Func { name; _ }; _ } -> name.N.Name.text = "main" | _ -> false

let check_body env (d : decl) (s : S.t) subst =
  let ctx, params = verb_context env d s subst in
  let ctx, prelude =
    if is_main env d then Entry_bodies.enter env ctx ~package:d.package (Option.value ~default:[] (main_capabilities env d))
    else (ctx, [])
  in
  match verb_body d with
  | None -> None
  | Some body ->
      let typed = block_in env ctx (Entry_bodies.with_prelude prelude body) in
      if not (ends ~resolve:false typed.T.Block.stats) then
        error env body.N.Block.span
          (Cite.spec "functions.md" [ "3.5" ] @@ Printf.sprintf
             "not every path through %s returns; a block-bodied verb returns explicitly \
              on every path, `Unit` included"
             (quote s.name));
      Some (params, typed)

(* A field constructor's defaults are values of their entries' types, and a
   default is a declaration, not a coercion site. Each default is typed with
   the constructor's parameters as [subst] gives them, and returned with its
   entry's slot; an instance's defaults are typed again, and only a
   declaration's defaults [report] whether a default fits its entry. *)
let typed_defaults env ?(report = true) (d : decl) (s : S.t) subst =
  match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields fs; _ }; _ }; _ } ->
      let ctx, _ = verb_context env d s subst in
      let ctx = { ctx with scope = Scope.push (Scope.lambda ctx.scope); building = None; ret_target = No_return } in
      List.concat
        (List.mapi
           (fun slot ((f : N.Constructor_field.t), (p : S.param)) ->
             match f.N.Constructor_field.default with
             | Some default ->
                 let v = expr env ctx default in
                 let dst = Ty.subst subst p.ty in
                 if report && not (Ty.assignable ~dst ~src:v.T.Expr.ty) then
                   error env v.T.Expr.span
                     (Printf.sprintf "the default of %s is %s, and the entry is %s"
                        (quote p.name) (quote (Ty.to_string v.T.Expr.ty)) (quote (Ty.to_string dst)));
                 [ (slot, v) ]
             | None -> [])
           (List.combine fs s.params))
  | _ -> []


let check_defaults env (d : decl) (s : S.t) =
  match typed_defaults env d s [] with
  | [] -> ()
  | values -> if s.S.generics = [] then (Env.instances env).defaults := { T.Defaults.decl = d.id; args = []; values } :: !((Env.instances env).defaults)


(* An enum-map entry is a coercion site (adt.md §6): its value matches
   exactly, or is converted by the single implicit constructor that
   applies. *)
let coerce_to env ctx (v : T.Expr.t) dst =
  if Ty.assignable ~dst ~src:v.T.Expr.ty then v
  else
    match implicit_constructors env ~src:v.T.Expr.ty ~dst with
    | [ ((s, subst) as found) ] ->
        ignore (request env s subst v.T.Expr.span);
        coerce_value v found
    | [] ->
        error env v.T.Expr.span
          (Messages.no_conversion
             (Printf.sprintf "this entry is %s, and the map holds %s" (quote (Ty.to_string v.T.Expr.ty))
                (quote (Ty.to_string dst))));
        v
    | several ->
        ignore ctx;
        error env v.T.Expr.span
          (Messages.ambiguous_conversion ~src:v.T.Expr.ty ~dst several);
        v

let type_definition env (info : type_info) : T.Decl.definition =
  match info.definition with
  | Some (Handle h) ->
      (* A handle that no foreign verb makes has no kind from a verb: it is a
         data handle, and a foreign capability is a capability. *)
      let kind =
        match Verbs.handle_kind (Env.verbs env) info.tid with
        | Some k -> k
        | None -> if T.Handle.is_capability h then T.Decl.Capability else T.Decl.Data
      in
      T.Decl.Handle (h, kind)
  | Some (Struct fs) -> T.Decl.Struct fs
  | Some (Variant cs) -> T.Decl.Variant cs
  | Some (Enum ms) -> T.Decl.Enum ms
  | Some (Distinct t) -> T.Decl.Distinct t
  | None -> T.Decl.Distinct Ty.Error

(* A generic subscript is checked per instance; any other subscript is checked
   here. *)
let subscript_declaration env (d : decl) (s : S.t) =
  if s.generics <> [] then T.Decl.Subscript { signature = s; params = []; value = None }
  else
    let ty = subscript_result env d s [] d.span in
    let key = subscript_key d.id [] s in
    let params, value =
      match Hashtbl.find_opt (Env.instances env).subscript_instances key with
      | Some (_, _, ps, v, _) -> (ps, Some v)
      | None -> ([], None)
    in
    T.Decl.Subscript { signature = { s with ret = ty }; params; value }

let verb_declaration env (d : decl) (s : S.t) =
  let foreign =
    match d.kind with
    | Verb { N.Verb_decl.node = N.Verb_decl.Func { foreign = Some _; _ } | N.Verb_decl.Meth { foreign = Some _; _ }; _ } -> true
    | _ -> false
  in
  (* A foreign verb's body is C. A foreign verb that [Foreign_decls] rejected
     has no body, and is left out, as a verb whose signature did not resolve
     is. *)
  if foreign then Option.map (fun f -> T.Decl.Verb { signature = s; body = T.Decl.Foreign f }) (Verbs.foreign_verb (Env.verbs env) d.id)
  else if s.generics <> [] then Some (T.Decl.Verb { signature = s; body = T.Decl.Per_instance })
  else
    match check_body env d s [] with
    | Some (params, body) ->
        Some (T.Decl.Verb { signature = s; body = T.Decl.Checked { params; body } })
    | None -> None

let declaration env (d : decl) : T.Decl.t option =
  let node : T.Decl.node option =
    match d.kind with
    | Type_decl { name; _ } -> (
        match Type_table.type_info (Env.types env) d.id with
        | Some info ->
            Some
              (T.Decl.Type
                 {
                   name = name.N.Name.text;
                   params = info.params;
                   reference = Type_decls.is_reference env (Ty.Named (info.tid, List.map Type_decls.param_arg info.params));
                   definition = type_definition env info;
                 })
        | None -> (
            match Type_table.alias_info (Env.types env) d.id with
            | Some a ->
                Some (T.Decl.Alias { name = name.N.Name.text; params = a.alias_params; target = Type_decls.alias_target env a })
            | None -> None))
    | Constant { name; value; export; _ } ->
        let ty = constant_type env d in
        let v = match constant_value env d with Some v -> v | None -> invalid value.N.Expr.span in
        Option.iter (Exports.check_lambda env ty) export;
        Some (T.Decl.Constant { name = name.N.Name.text; ty; value = v; export = Option.map (fun (s : N.Name.t) -> s.N.Name.text) export })
    | Enum_map { enum; property; entries; _ } ->
        let ty = Option.value ~default:Ty.Error (Verbs.constant_type (Env.verbs env) d.id) in
        let ctx = package_context env d in
        let enum = Type_decls.resolve env (Type_decls.scope d.file) enum in
        (match Context.definition env enum with
        | Some (tid, Enum _) ->
            List.iter (fun ((m : N.Name.t), _) -> Uses.add (Env.uses env) m.N.Name.span (Uses.Member (tid, m.N.Name.text))) entries
        | _ -> ());
        let entries =
          List.map (fun ((m : N.Name.t), value) -> (m.N.Name.text, coerce_to env ctx (expr env ctx value) ty)) entries
        in
        Some (T.Decl.Enum_map { enum; property = property.N.Name.text; ty; entries })
    (* A kind is a concept type, known only at compile time, so it leaves
       nothing in the program (generics.md §3.3). *)
    | Kind_decl _ -> None
    (* A constant requirement `K.name T;` is met by each type that satisfies `K`,
       and has no value of its own (generics.md §3.11). *)
    | Constant_requirement _ | Alias_requirement _ -> None
    | Verb _ -> (
        match Verbs.signature (Env.verbs env) d.id with
        | None -> None
        | Some s -> (
            check_defaults env d s;
            match s.kind with
            | S.Subscript -> Some (subscript_declaration env d s)
            | _ -> verb_declaration env d s))
  in
  Option.map (fun node -> { T.Decl.id = d.id; span = d.span; node }) node

(* Fills [instances] while it checks every body, and returns the program. *)

(* One requested instance: its field-constructor defaults and its body,
   typed at its arguments, into the instances the program carries. *)
let veiled_subst = Subscripts.veiled_subst

(* What the calls in [d]'s body choose where it is declared, for its
   instances to run: the `==` operators it applies through `@kinds$Equal`'s
   requirement, which give `@primitives$Bool` in each instance too
   (generics.md §3.3), and the verbs its constructor and operator calls
   resolve to ([Chosen]). The body and the defaults are checked veiled,
   quietly and without requests, before the first instance
   ([Subscripts.unread]). A subscript's instance is read where its call site
   types it ([Subscripts.subscript_result]). *)
let read_ahead env (d : decl) (s : S.t) =
  if Subscripts.unread env d s then
    Subscripts.preread env d (fun quiet ->
        let subst = veiled_subst s in
        ignore (typed_defaults quiet ~report:false d s subst);
        ignore (check_body quiet d s subst))

let check_instance env (p : pending) =
  match p.p_sig.kind with
  | S.Subscript -> ()
  | _ -> (
      read_ahead env p.p_decl p.p_sig;
      (match typed_defaults env ~report:false p.p_decl p.p_sig p.p_subst with
      | [] -> ()
      | values ->
          (Env.instances env).defaults :=
            { T.Defaults.decl = p.p_decl.id; args = binding_args p.p_sig p.p_subst; values }
            :: !((Env.instances env).defaults));
      (* A generic foreign verb has no body to check: its instance is its
         parameters at the arguments, and its function calls the one C
         function its symbol names (ffi.md §3.1). Its context at the
         arguments may hold outside state, so the rule on what it returns
         is tested again (ffi.md §5.2). *)
      let checked =
        if Option.is_some (Verbs.foreign_verb (Env.verbs env) p.p_decl.id) then
          let _, params = verb_context env p.p_decl p.p_sig p.p_subst in
          (match params with
          | { T.Parameter.subject = true; local; _ } :: _ ->
              Foreign_decls.check_instance_maker env p.p_decl.span ~subject:local.T.Local.ty ~ret:p.p_sig.S.ret
          | _ -> ());
          Some (params, { T.Block.binder = None; stats = []; span = p.p_decl.span })
        else check_body env p.p_decl p.p_sig p.p_subst
      in
      match checked with
      | Some (params, body) ->
          (Env.instances env).checked :=
            {
              T.Instance.decl = p.p_decl.id;
              signature = p.p_sig;
              args = binding_args p.p_sig p.p_subst;
              params;
              body = T.Instance.Block body;
              provenance = Provenance.in_place p.p_provenance;
            }
            :: !((Env.instances env).checked)
      | None -> ())

(* The uses of veiled values the declaration check reported join the other
   diagnostics. An instance's error about the same place in the body is that
   use failing for one type argument, so it is dropped: one mistake, one
   diagnostic (sem-D4). An instance of a parameterized package reports such
   an error at the use itself, so any other report at the location of a
   veiled use is dropped too. *)
let merge_veiled env =
  let reports = !(Env.reports env) in
  let spans =
    List.filter_map (fun (r : Env.report) -> if r.veiled then Some r.diagnostic.Diagnostic.location else None) reports
  in
  let same (r : Env.report) =
    (not r.veiled)
    && (List.mem r.diagnostic.Diagnostic.location spans
       || match r.about with Some body -> List.mem (Diagnostic.Location.Span body) spans | None -> false)
  in
  Env.reports env := List.filter_map (fun (r : Env.report) -> if same r then None else Some { r with veiled = false }) reports

(* Checks the generic verb [d] of signature [s] where it is declared, with
   each of its type parameters veiled. [instantiated] tells an error's note
   whether a call reaches the verb. *)
let check_declared env (d : decl) (s : S.t) ~instantiated =
  let subst = veiled_subst s in
  let env = Env.within env (Provenance.Declared { name = s.S.name; instantiated }) in
  match s.S.kind with
  | S.Subscript -> ignore (subscript_body env d s subst)
  | _ -> ignore (check_body env d s subst)

(* Runs [check], a check of code where it is declared. Where instances of the
   code report the rest, only the uses of veiled values leave the fork. *)
let keeping_veiled env ~instantiated check =
  if instantiated then
    Env.quietly env (fun quiet ->
        check quiet;
        Env.reports env := List.filter (fun (r : Env.report) -> r.veiled) !(Env.reports quiet) @ !(Env.reports env))
  else check env

(* The parameterized packages, each after every one its files reach through
   their imports, so that a package's check runs after the check of those
   whose instances it uses. *)
let templates_in_order env =
  let seen = Hashtbl.create 16 and order = ref [] in
  let rec visit name =
    if not (Hashtbl.mem seen name) then begin
      Hashtbl.replace seen name ();
      let pkg = package env name in
      List.iter
        (fun (f : file) ->
          let imported = Hashtbl.fold (fun _ (id, _) acc -> id :: acc) f.qualifiers [] in
          let imported = Hashtbl.fold (fun _ (b : bare) acc -> b.from :: acc) f.bare imported in
          List.iter (fun id -> visit (home_of id)) (List.sort_uniq String.compare imported))
        pkg.files;
      if pkg.params <> [] then order := name :: !order
    end
  in
  List.iter (fun name -> visit (home_of name)) (Names.package_order (Env.names env));
  List.rev !order

(* Every parameterized package checked as it is declared, with its
   parameters standing for themselves (packages.md §2.6): a value whose type
   is one of them is veiled, as a value of a type parameter is in a generic
   body, so a use of it that no requirement allows is reported whatever
   the instances' arguments allow. The check comes before that of any
   instance, which runs the verbs the package's calls resolve to ([Chosen]).
   Nothing it types enters the program. For a package with an instance in
   the build, the instance reports the errors that do not involve a
   parameter, as for a generic verb below; any other package is reported
   whole here. *)
let check_templates env =
  let instances =
    List.filter_map
      (fun name ->
        let pkg = package env name in
        (* An instance whose argument does not fit keeps no declarations
           ([Package_args.run]), and reports nothing. *)
        if pkg.decls = [] then None else Option.map (fun (i : Env.instance) -> i.home) pkg.instance_of)
      (program_packages env)
  in
  let env = Env.without_requests env in
  List.iter
    (fun name ->
      let decls = (package env name).decls in
      keeping_veiled env ~instantiated:(List.mem name instances) (fun env ->
          List.iter (fun d -> ignore (constant_value env d)) decls;
          List.iter (fun d -> ignore (declaration env d)) decls;
          List.iter
            (fun (d : decl) ->
              match Verbs.signature (Env.verbs env) d.id with
              | Some s when s.S.generics <> [] ->
                  (* An instance of the package may instantiate its copy of the
                     verb; without one, nothing does. *)
                  check_declared env d s ~instantiated:(List.mem name instances);
                  Env.quietly env (fun quiet -> ignore (typed_defaults quiet ~report:false d s (veiled_subst s)))
              | Some _ | None -> ())
            decls))
    (templates_in_order env)

(* With [later], the check of each generic body where it is declared, which
   gives the program nothing and only reports problems, is left to the
   caller, as the function beside the program. *)
let run ?(later = false) (env : Context.reads Env.t) : T.Program.t * (unit -> unit) =
  let requests =
    match (Env.instances env).requests with
    | Some r -> r
    | None -> Diagnostic.bug "pass 5 starts with its queue of instance requests closed"
  in
  check_templates env;
  (* Every constant is settled before any body names it ([Constants]). *)
  List.iter
    (fun name -> List.iter (fun d -> ignore (constant_value env d)) (package env name).decls)
    (program_packages env);
  (* A parameterized package holds no declaration of the program, whose
     declarations are its instances', but it is one of the packages that the
     build names: the first of them is the root, or the package that a
     library's object is written for, and it may be a parameterized one. *)
  let packages =
    List.filter_map
      (fun name ->
        if not (is_template env name) then
          Some { T.Package.name; decls = List.filter_map (declaration env) (package env name).decls }
        else if String.equal (home_of name) name then Some { T.Package.name; decls = [] }
        else None)
      (Names.package_order (Env.names env))
  in
  (* The latest instance requested is checked first, so a chain is followed
     to its end before the instances beside it: a chain that never ends
     reaches the limit after as many steps as the limit, not after every
     instance its branches would have requested. *)
  while not (Stack.is_empty requests.pending) do
    let p = Stack.pop requests.pending in
    check_instance (Env.within env p.p_provenance) p
  done;
  (* sem-D12 checks a generic body once per instantiation. Each generic body is
     also checked once where it is declared, with every type parameter
     standing for [Ty.Veiled]: code that depends on the parameter is
     accepted, as for any expression that failed to type, except a use of a
     veiled value that generics.md §3.8 forbids, which this check reports
     whether or not anything instantiates the body. For a body that nothing
     instantiates, the check also reports code that does not depend on a
     parameter -- an identifier that resolves nowhere, a call no overload
     takes -- so an unused body is not an unchecked one; for an instantiated
     body its instances report those. A number parameter stays a number
     parameter. Nothing from this check enters the tree. The check runs
     without requests, so it requests no instances. *)
  let instantiated_subscripts = Hashtbl.create 16 in
  Hashtbl.iter
    (fun _ ((t : S.t), _, _, _, _) ->
      match t.S.owner with S.Declared id -> Hashtbl.replace instantiated_subscripts id () | _ -> ())
    (Env.instances env).subscript_instances;
  let instantiated (d : decl) (s : S.t) =
    match s.S.kind with
    | S.Subscript -> Hashtbl.mem instantiated_subscripts d.id
    | _ -> Hashtbl.mem requests.instantiated d.id
  in
  let declared () =
    let checking = Env.without_requests env in
    List.iter
      (fun name ->
        List.iter
          (fun (d : decl) ->
            match Verbs.signature (Env.verbs env) d.id with
            | Some s when s.S.generics <> [] ->
                let instantiated = instantiated d s in
                keeping_veiled checking ~instantiated (fun env -> check_declared env d s ~instantiated)
            | _ -> ())
          (package env name).decls)
      (program_packages env);
    merge_veiled env
  in
  if not later then declared ();
  (* Generic subscripts were instantiated as their call sites were typed. *)
  let subscript_bodies =
    Hashtbl.fold
      (fun _ (s, subst, params, (v : T.Expr.t), provenance) acc ->
        match s.S.owner with
        | S.Declared id when s.S.generics <> [] ->
            {
              T.Instance.decl = id;
              signature = { s with ret = v.T.Expr.ty };
              args = binding_args s subst;
              params;
              body = T.Instance.Place v;
              provenance;
            }
            :: acc
        | _ -> acc)
      (Env.instances env).subscript_instances []
  in
  let key (i : T.Instance.t) =
    (i.decl, String.concat "," (List.map (fun (_, a) -> Ty.arg_to_string a) i.args))
  in
  let all = List.rev !((Env.instances env).checked) @ subscript_bodies in
  let exports = Exports.of_build env in
  ( {
    T.Program.packages;
    instances = List.sort (fun a b -> compare (key a) (key b)) all;
    defaults = List.rev !((Env.instances env).defaults);
    exports;
    export_lines = Exports.lines env;
    startups = startups env exports;
    comptime = [];
    types = Type_table.table (Env.types env);
  },
    if later then declared else Fun.id )
