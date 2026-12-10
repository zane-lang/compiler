(* The bodies of a checked program: every piece of code in the finished tree
   that an analysis walks and lowering lowers (docs/design/semantics.md §3).
   [of_decl] holds the one match over [Decl.node], and that match
   determines which declarations hold code, and [all] is the one enumeration of a program's
   bodies. An analysis that walks fewer forms filters [all] by name, with a
   comment at the filter that states why it skips the others.

   A body is one of:
   - a verb's checked body, and each instance of a generic verb (D12);
   - a declared subscript's value, the place it names (functions.md §2.9),
     and each instance of a generic subscript, whose body pass 5 builds as a
     block that returns that place;
   - a constant's value, a lambda-variable's lambda included;
   - an enum map's entries, one value per case;
   - a field constructor's default (types.md §3.3), one value per entry
     slot, for the declaration and for each instance of a generic
     constructor.

   A foreign verb's body is C, and a generic verb's or subscript's
   declaration carries none: its instances do. A type or an alias holds no
   code. *)

module T = Nodes
module S = Signature

(* The code of a body, as the tree holds it. *)
type code =
  | Block of T.Block.t
  | Value of T.Expr.t
  (* An enum map's entries, by case, in the order declared. *)
  | Entries of (string * T.Expr.t) list

(* A subscript's body: the place it names, as a declaration holds it, or
   as pass 5 builds an instance's body, a block that returns the place. *)
type place = Place of T.Expr.t | Returning of T.Block.t

type form =
  | Verb of { signature : S.t; params : T.Parameter.t list; body : T.Block.t }
  | Subscript of { signature : S.t; params : T.Parameter.t list; body : place }
  (* [export] is the C symbol of an exported lambda (packages.md §8.2). *)
  | Constant of { name : string; ty : Ty.t; export : string option; value : T.Expr.t }
  | Enum_map of { enum : Ty.t; property : string; ty : Ty.t; entries : (string * T.Expr.t) list }
  (* The default of entry slot [slot] of a field constructor, at the
     constructor's instance [args]; [args] is empty for a declaration. *)
  | Default of { args : (Ty.param * Ty.arg) list; slot : int; value : T.Expr.t }

type t = {
  (* The declaration the body belongs to: the generic declaration for an
     instance, and the constructor for a default. *)
  decl : int;
  form : form;
  (* The instance a body of a generic verb or subscript belongs to. *)
  instance : T.Instance.t option;
}

let declared decl form = { decl; form; instance = None }

(* A declaration's body, if it has one. *)
let of_decl (d : T.Decl.t) =
  let id = d.T.Decl.id in
  match d.T.Decl.node with
  | T.Decl.Verb { signature; body = T.Decl.Checked { params; body } } ->
      Some (declared id (Verb { signature; params; body }))
  | T.Decl.Verb { body = T.Decl.Per_instance | T.Decl.Foreign _; _ } -> None
  | T.Decl.Subscript { signature; params; value = Some v } ->
      Some (declared id (Subscript { signature; params; body = Place v }))
  | T.Decl.Subscript { value = None; _ } -> None
  | T.Decl.Constant { name; ty; value; export } -> Some (declared id (Constant { name; ty; export; value }))
  | T.Decl.Enum_map { enum; property; ty; entries } ->
      Some (declared id (Enum_map { enum; property; ty; entries }))
  | T.Decl.Type _ | T.Decl.Alias _ -> None

let of_instance (i : T.Instance.t) =
  let signature = i.T.Instance.signature and params = i.T.Instance.params and body = i.T.Instance.body in
  let form =
    if signature.S.kind = S.Subscript then Subscript { signature; params; body = Returning body }
    else Verb { signature; params; body }
  in
  { decl = i.T.Instance.decl; form; instance = Some i }

let of_defaults (d : T.Defaults.t) =
  List.map
    (fun (slot, value) -> declared d.T.Defaults.decl (Default { args = d.T.Defaults.args; slot; value }))
    d.T.Defaults.values

(* Every body of the program: the declarations' bodies, package by package
   in the order the program lists them, then the instances, then the
   defaults. *)
let all (p : T.Program.t) =
  List.concat_map (fun (pkg : T.Package.t) -> List.filter_map of_decl pkg.T.Package.decls) p.T.Program.packages
  @ List.map of_instance p.T.Program.instances
  @ List.concat_map of_defaults p.T.Program.defaults

let code b =
  match b.form with
  | Verb { body; _ } -> Block body
  | Subscript { body = Place v; _ } -> Value v
  | Subscript { body = Returning body; _ } -> Block body
  | Constant { value; _ } | Default { value; _ } -> Value value
  | Enum_map { entries; _ } -> Entries entries

(* A verb's or a subscript's signature; none for a value. *)
let signature b =
  match b.form with
  | Verb { signature; _ } | Subscript { signature; _ } -> Some signature
  | Constant _ | Enum_map _ | Default _ -> None

(* The parameters, each with the local that holds its argument; none for a
   value. *)
let params b =
  match b.form with
  | Verb { params; _ } | Subscript { params; _ } -> params
  | Constant _ | Enum_map _ | Default _ -> []

(* The bodies of verbs and subscripts, each of which has a signature and
   parameters, instances included. *)
let signed = List.filter (fun b -> signature b <> None)

(* The bodies of verbs, instances included, without subscripts. *)
let verbs = List.filter (fun b -> match b.form with Verb _ -> true | _ -> false)

(* The values a body's code holds: a value, or each entry of an enum map;
   none for a block. *)
let values b = match code b with Value v -> [ v ] | Entries es -> List.map snd es | Block _ -> []

(* Runs [f] in the body's instance, so a diagnostic inside it names the
   instance (Env.in_instance). *)
let within env b f = match b.instance with Some i -> Env.in_instance env i f | None -> f ()

(* Walks a body's code: [block] on a block, and [value] on each value. *)
let walk ~block ~value b =
  match code b with Block body -> block body | Value v -> value v | Entries es -> List.iter (fun (_, v) -> value v) es
