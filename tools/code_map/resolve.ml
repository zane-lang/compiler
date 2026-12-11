(* What each compilation unit declares, and how a path in a typed tree finds the
   node it names.

   The typed tree records each identifier as a resolved [Path.t], but the path
   still goes through module aliases: code in `lib/cgt` writes `Build.arena`,
   which the compiler records as `Cgt__.Build.arena`, and the alias unit
   `Cgt__` holds `module Build = Cgt__Build`. A path in another library goes
   through that library's main module, as in `Cgt.Ref32.frames`. So every unit
   gets a module table (its values, types, exceptions, submodules and
   includes), and a path resolves by walking the tables, following each alias
   to the module it names.

   An identifier bound in the same unit is a local [Ident.t], not a path
   through a module; [locals] maps each top-level identifier, at any depth of
   nested modules, to its node. An identifier bound inside a function is in no
   table, so a path to it resolves to nothing and the map leaves it out. *)

open Typedtree

(* Each entry of a module table carries the position of its declaration in
   the module, and [includes] lists the includes latest first with their
   positions, so a lookup finds the last binding of an identifier, as OCaml does. *)
type modl = {
  values : (string, string * int) Hashtbl.t;
  types : (string, string * int) Hashtbl.t;
  exns : (string, string * int) Hashtbl.t;
  subs : (string, modref * int) Hashtbl.t;
  mutable includes : (modref * int) list;
  mutable count : int;
}

and modref = Known of modl | Alias of env * Path.t

and env = {
  unit : Units.t;
  locals : (string, string) Hashtbl.t;
  local_mods : (string, modref) Hashtbl.t;
  units : (string, (Units.t * modl) list) Hashtbl.t;
  mutable items : item list;
  mutable structures : structure list;
  mutable included : (Types.signature_item * modref) list;
  taken : (string, int) Hashtbl.t;
}

(* A declaration the map may show as a node. [qualified] is the name inside its
   unit, with nested modules: `Tty.is_ref`. *)
and item = { id : string; kind : string; qualified : string; line : int }

let empty () =
  {
    values = Hashtbl.create 16;
    types = Hashtbl.create 8;
    exns = Hashtbl.create 2;
    subs = Hashtbl.create 2;
    includes = [];
    count = 0;
  }

let position m =
  m.count <- m.count + 1;
  m.count

(* The node an item of [unit] maps to: its own node for hand-written code, the
   module's node for generated code, and the library's opaque node for vendored
   code. *)
let item_id (unit : Units.t) ~namespace qualified =
  match unit.origin with
  | Units.Ours -> Printf.sprintf "%s#%s:%s" (Units.module_id unit) namespace qualified
  | Units.Generated _ -> Units.module_id unit
  | Units.Vendored -> unit.library
  | Units.Alias -> ""

(* A module that defines `x` twice has two nodes: the second definition's
   node is `x~2`. The module table keeps the second definition, which code
   outside the module sees. *)
let unique env id =
  match Hashtbl.find_opt env.taken id with
  | None ->
      Hashtbl.replace env.taken id 1;
      id
  | Some n ->
      Hashtbl.replace env.taken id (n + 1);
      Printf.sprintf "%s~%d" id (n + 1)

let declare env m table ~namespace ~kind ~prefix ident loc =
  let name = Ident.name ident in
  let qualified = prefix ^ name in
  let id = item_id env.unit ~namespace qualified in
  let id = match env.unit.origin with Units.Ours -> unique env id | _ -> id in
  Hashtbl.replace table name (id, position m);
  Hashtbl.replace env.locals (Ident.unique_name ident) id;
  let line = loc.Location.loc_start.Lexing.pos_lnum in
  env.items <- { id; kind; qualified; line } :: env.items

let value_kind binding =
  match binding.vb_expr.exp_desc with Texp_function _ -> "function" | _ -> "value"

let rec build env prefix structure =
  env.structures <- structure :: env.structures;
  let m = empty () in
  List.iter (declare_item env prefix m) structure.str_items;
  m

and declare_item env prefix m item =
  match item.str_desc with
  | Tstr_value (_, bindings) -> List.iter (declare_binding env prefix m) bindings
  | Tstr_primitive vd ->
      declare env m m.values ~namespace:"v" ~kind:"external" ~prefix vd.val_id vd.val_loc
  | Tstr_type (_, decls) ->
      List.iter
        (fun d -> declare env m m.types ~namespace:"t" ~kind:"type" ~prefix d.typ_id d.typ_loc)
        decls
  | Tstr_exception e ->
      let c = e.tyexn_constructor in
      declare env m m.exns ~namespace:"e" ~kind:"exception" ~prefix c.ext_id c.ext_loc
  | Tstr_module binding -> declare_module env prefix m binding
  | Tstr_recmodule bindings -> List.iter (declare_module env prefix m) bindings
  | Tstr_include incl ->
      let r = modref env prefix incl.incl_mod in
      m.includes <- (r, position m) :: m.includes;
      env.included <- List.map (fun item -> (item, r)) incl.incl_type @ env.included
  | _ -> ()

and declare_binding env prefix m binding =
  let kind = value_kind binding in
  List.iter
    (fun ident ->
      declare env m m.values ~namespace:"v" ~kind ~prefix ident binding.vb_loc)
    (pat_bound_idents binding.vb_pat)

and declare_module env prefix m binding =
  match binding.mb_id with
  | None -> ()
  | Some ident ->
      let name = Ident.name ident in
      let r = modref env (prefix ^ name ^ ".") binding.mb_expr in
      Hashtbl.replace m.subs name (r, position m);
      Hashtbl.replace env.local_mods (Ident.unique_name ident) r

and modref env prefix expr =
  match expr.mod_desc with
  | Tmod_structure structure -> Known (build env prefix structure)
  | Tmod_ident (path, _) -> Alias (env, path)
  (* `module rec Expr : sig ... end = Expr` declares its types in the
     signature; its body names the module itself, so only the signature
     holds them. *)
  | Tmod_constraint ({ mod_desc = Tmod_ident _; _ }, _, Tmodtype_explicit { mty_desc = Tmty_signature sg; _ }, _)
    ->
      Known (build_sig env prefix sg)
  | Tmod_constraint (inner, _, _, _) -> modref env prefix inner
  | Tmod_functor (_, body) -> modref env prefix body
  | _ -> Known (empty ())

and build_sig env prefix (sg : signature) =
  let m = empty () in
  List.iter
    (fun item ->
      match item.sig_desc with
      | Tsig_value vd -> declare env m m.values ~namespace:"v" ~kind:"value" ~prefix vd.val_id vd.val_loc
      | Tsig_type (_, decls) ->
          List.iter
            (fun d -> declare env m m.types ~namespace:"t" ~kind:"type" ~prefix d.typ_id d.typ_loc)
            decls
      | _ -> ())
    sg.sig_items;
  m

let new_env units unit =
  {
    unit;
    locals = Hashtbl.create 64;
    local_mods = Hashtbl.create 8;
    units;
    items = [];
    structures = [];
    included = [];
    taken = Hashtbl.create 64;
  }

(* Builds every unit's table into [units], keyed by unit name. *)
let tables (all : Units.t list) =
  let units = Hashtbl.create 256 in
  let envs =
    List.filter_map
      (fun (unit : Units.t) ->
        match unit.cmt.cmt_annots with
        | Cmt_format.Implementation structure ->
            let env = new_env units unit in
            let m = build env "" structure in
            let others = Option.value (Hashtbl.find_opt units unit.modname) ~default:[] in
            Hashtbl.replace units unit.modname ((unit, m) :: others);
            Some (env, structure)
        | _ -> None)
      all
  in
  envs

(* Two executables can both have a unit named `Dune__exe__Main`; the resolver
   picks the unit in the referring unit's own directory. *)
let global_module env name =
  match Hashtbl.find_opt env.units name with
  | None | Some [] -> None
  | Some [ (_, m) ] -> Some m
  | Some ((_, first) :: _ as candidates) ->
      let same_library ((u : Units.t), _) = u.library = env.unit.library in
      Some (match List.find_opt same_library candidates with Some (_, m) -> m | None -> first)

let alias_limit = 32

let first_some f items = List.find_map f items

(* The last binding of [name] in [m]: an include after the module's own
   declaration of [name] shadows it, and a declaration after an include shadows
   the include. [find] looks [name] up in a module an include brings in. *)
let latest ~deref depth m local find =
  let after = match local with Some (_, at) -> at | None -> 0 in
  let included =
    if depth > alias_limit then None
    else
      first_some
        (fun (r, at) -> if at > after then Option.bind (deref depth r) find else None)
        m.includes
  in
  match included with Some _ -> included | None -> Option.map fst local


let rec module_of depth env path =
  if depth > alias_limit then None
  else
    match path with
    | Path.Pident ident when Ident.global ident -> global_module env (Ident.name ident)
    | Path.Pident ident ->
        Option.bind (Hashtbl.find_opt env.local_mods (Ident.unique_name ident)) (deref depth)
    | Path.Pdot (parent, name) ->
        Option.bind (module_of depth env parent) (fun m -> submodule depth m name)
    | _ -> None

and deref depth = function
  | Known m -> Some m
  | Alias (env, path) -> module_of (depth + 1) env path

and submodule depth m name =
  let local = Hashtbl.find_opt m.subs name in
  let local = Option.bind local (fun (r, at) -> Option.map (fun i -> (i, at)) (deref depth r)) in
  latest ~deref depth m local (fun i -> submodule (depth + 1) i name)

let rec find_in depth table m name =
  latest ~deref depth m (Hashtbl.find_opt (table m) name) (fun i -> find_in (depth + 1) table i name)

let lookup table env path =
  match path with
  | Path.Pident ident when not (Ident.global ident) ->
      Hashtbl.find_opt env.locals (Ident.unique_name ident)
  | Path.Pdot (parent, name) ->
      Option.bind (module_of 0 env parent) (fun m -> find_in 0 table m name)
  | _ -> None

let value env path = lookup (fun m -> m.values) env path
let type_ env path = lookup (fun m -> m.types) env path
let exn env path = lookup (fun m -> m.exns) env path

(* `include Report` gives each name it brings in a fresh identifier of the
   including unit, so code after it that writes `position` refers to a local
   identifier that no declaration of this unit made. Once every unit's table
   exists, each of those identifiers is bound to the node of the name it
   copies, so the reference reaches `Report.position`. [bind_included] returns
   whether it bound the identifier. *)
let bind_included env (item, r) =
  let bind table ident =
    let target = Option.bind (deref 0 r) (fun m -> find_in 0 table m (Ident.name ident)) in
    Option.iter (fun id -> Hashtbl.replace env.locals (Ident.unique_name ident) id) target;
    Option.is_some target
  in
  match item with
  | Types.Sig_value (ident, _, _) -> bind (fun m -> m.values) ident
  | Types.Sig_type (ident, _, _, _) -> bind (fun m -> m.types) ident
  | Types.Sig_typext (ident, _, _, _) -> bind (fun m -> m.exns) ident
  | Types.Sig_module (ident, _, _, _, _) ->
      let target = Option.bind (deref 0 r) (fun m -> submodule 0 m (Ident.name ident)) in
      Option.iter (fun m -> Hashtbl.replace env.local_mods (Ident.unique_name ident) (Known m)) target;
      Option.is_some target
  | _ -> true

(* `include Base` then `include Inner` reaches `Inner` only once the first
   include has bound it, so the binding repeats over the identifiers still
   unbound until a pass binds none. *)
let rec bind_all pending =
  let unbound = List.filter (fun (env, entry) -> not (bind_included env entry)) pending in
  if List.compare_lengths unbound pending < 0 then bind_all unbound

let tables units =
  let envs = tables units in
  bind_all (List.concat_map (fun (env, _) -> List.map (fun entry -> (env, entry)) env.included) envs);
  envs
