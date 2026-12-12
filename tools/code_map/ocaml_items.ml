(* The OCaml side of the map: a node for each library, module and top-level
   item, and an edge for each reference an item's code makes.

   A reference belongs to the top-level item whose definition holds it, so a
   call made inside a local function counts for the function around it. Code
   that belongs to no item (`let () = ...`, an `include`, a module alias)
   belongs to the module.

   The walk also collects what the C side needs to connect: each `external`
   with the C symbols it names, and each string literal with the item that
   holds it. *)

open Typedtree

type found = {
  externals : (string * string list) list;
  literals : (string * string) list;
  sites : Matches.site list;
}

let library_node graph (unit : Units.t) ~kind =
  Graph.add_node graph
    { id = unit.library; kind; name = unit.library; parent = None; file = Some unit.library; line = 0 }

let module_node graph (unit : Units.t) ~kind ~file =
  Graph.add_node graph
    {
      id = Units.module_id unit;
      kind;
      name = unit.name;
      parent = Some unit.library;
      file = Some file;
      line = 1;
    }

let item_node graph (unit : Units.t) (item : Resolve.item) =
  Graph.add_node graph
    {
      id = item.id;
      kind = item.kind;
      name = item.qualified;
      parent = Some (Units.module_id unit);
      file = Some unit.source;
      line = item.line;
    }

let add_nodes graph (env : Resolve.env) =
  let unit = env.unit in
  match unit.origin with
  | Units.Alias -> ()
  | Units.Vendored -> library_node graph unit ~kind:"vendored"
  | Units.Generated file ->
      library_node graph unit ~kind:"library";
      module_node graph unit ~kind:"generated" ~file
  | Units.Ours ->
      library_node graph unit ~kind:"library";
      module_node graph unit ~kind:"module" ~file:unit.source;
      List.iter (item_node graph unit) (List.rev env.items)

(* A constructor is drawn to the type it builds; an exception's constructor to
   the exception. A constructor of a type the map does not hold (`Some`, `::`)
   resolves to nothing. *)
let constructor_target env (cd : Data_types.constructor_description) =
  match cd.cstr_tag with
  | Data_types.Cstr_extension (path, _) -> Resolve.exn env path
  | _ -> ( try Resolve.type_ env (Data_types.cstr_res_type_path cd) with _ -> None)

let label_target env label =
  try Resolve.type_ env (Data_types.lbl_res_type_path label) with _ -> None

let local_or env default ident =
  Option.value (Hashtbl.find_opt env.Resolve.locals (Ident.unique_name ident)) ~default

let binding_owner env default binding =
  match pat_bound_idents binding.vb_pat with
  | ident :: _ -> local_or env default ident
  | [] -> default

let primitives vd = List.filter (fun name -> name <> "" && name.[0] <> '%') vd.val_prim

(* Walks one unit's typed tree, adding its edges to [graph] and collecting
   its matches over the [targets] types (Matches). *)
let walk graph ~root ~targets (env : Resolve.env) tree =
  let module_id = Units.module_id env.unit in
  let owner = ref module_id in
  let externals = ref [] and literals = ref [] and sites = ref [] in
  let target cd =
    match constructor_target env cd with Some id when List.mem_assoc id targets -> Some id | _ -> None
  in
  let site e =
    Option.iter
      (fun cases ->
        let line = e.exp_loc.Location.loc_start.Lexing.pos_lnum in
        Option.iter
          (fun s -> sites := s :: !sites)
          (Matches.site ~root ~file:env.unit.source ~owner:!owner ~line ~target cases))
      (Matches.cases e)
  in
  let edge kind target =
    Option.iter (fun into -> Graph.add_edge graph ~kind ~from:!owner ~into) target
  in
  let expr sub e =
    site e;
    (match e.exp_desc with
    | Texp_ident (path, _, _) -> edge "uses" (Resolve.value env path)
    | Texp_construct (_, cd, _) -> edge "data" (constructor_target env cd)
    | Texp_record { fields; _ } when Array.length fields > 0 ->
        edge "data" (label_target env (fst fields.(0)))
    | Texp_field (_, _, label) | Texp_setfield (_, _, label, _) -> edge "data" (label_target env label)
    | Texp_constant (Asttypes.Const_string (s, _, _)) -> literals := (!owner, s) :: !literals
    | _ -> ());
    Tast_iterator.default_iterator.expr sub e
  in
  let pat : type k. Tast_iterator.iterator -> k general_pattern -> unit =
   fun sub p ->
    (match p.pat_desc with
    | Tpat_construct (_, cd, _, _) -> edge "data" (constructor_target env cd)
    | Tpat_record ((_, label, _) :: _, _) -> edge "data" (label_target env label)
    | _ -> ());
    Tast_iterator.default_iterator.pat sub p
  in
  let typ sub t =
    (match t.ctyp_desc with Ttyp_constr (path, _, _) -> edge "type" (Resolve.type_ env path) | _ -> ());
    Tast_iterator.default_iterator.typ sub t
  in
  (* `let* x = e in ...` names the operator in [bop_op_path], not in an
     identifier expression. *)
  let binding_op sub op =
    edge "uses" (Resolve.value env op.bop_op_path);
    Tast_iterator.default_iterator.binding_op sub op
  in
  let item (sub : Tast_iterator.iterator) it =
    match it.str_desc with
    | Tstr_value (_, bindings) ->
        List.iter
          (fun binding ->
            owner := binding_owner env module_id binding;
            sub.value_binding sub binding)
          bindings
    | Tstr_type (_, decls) ->
        List.iter
          (fun d ->
            owner := local_or env module_id d.typ_id;
            sub.type_declaration sub d)
          decls
    | Tstr_exception e ->
        owner := local_or env module_id e.tyexn_constructor.ext_id;
        sub.structure_item sub it
    | Tstr_primitive vd ->
        owner := local_or env module_id vd.val_id;
        externals := (!owner, primitives vd) :: !externals;
        sub.structure_item sub it
    | _ ->
        owner := module_id;
        sub.structure_item sub it
  in
  let structure sub s =
    if List.memq s env.structures then List.iter (item sub) s.str_items
    else Tast_iterator.default_iterator.structure sub s
  in
  let iterator = { Tast_iterator.default_iterator with expr; pat; typ; binding_op; structure } in
  iterator.structure iterator tree;
  { externals = !externals; literals = !literals; sites = !sites }

let extract graph ~root ~targets (units : Units.t list) =
  let envs = Resolve.tables units in
  List.iter (fun (env, _) -> add_nodes graph env) envs;
  let walked =
    List.filter_map
      (fun ((env : Resolve.env), structure) ->
        match env.unit.origin with
        | Units.Ours -> Some (walk graph ~root ~targets env structure)
        | _ -> None)
      envs
  in
  {
    externals = List.concat_map (fun f -> f.externals) walked;
    literals = List.concat_map (fun f -> f.literals) walked;
    sites = List.concat_map (fun f -> f.sites) walked;
  }
