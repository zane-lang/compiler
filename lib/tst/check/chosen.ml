(* Pass 5: the verb an instance of a generic body runs where the body calls a
   constructor, an associated function or an operator (generics.md §3.8).

   The body resolves such a call once, against the requirements its type
   parameters carry and the verbs its own package reaches, and an instance
   runs the verb selected there: a declared verb as it is, and for a requirement
   the match for the types that fill the parameters. Resolving the call
   again at those types could reach another verb, since the home package of
   an argument's type is searched (types.md §3.11), and miss the match, since
   the body may have converted the argument whose type leads to it. The body
   is read before its first instance is typed ([Program.read_ahead]).

   The body of any verb of a parameterized package is one too: the package's
   parameters stand for themselves where it is declared, and an instance of
   the package fills them (packages.md §2.6, [Program.check_templates]). *)

open Env
module S = Signature

open Context
open Overloads

(* Whether [ctx] checks a body where it is declared, with a type parameter in
   scope: each of the body's own type parameters stands for itself, veiled,
   and so does each parameter of its package. An instance of a parameterized
   package declares nothing: the package itself holds the declaration. *)
let at_declaration env ctx =
  let own (name, (p : Ty.param)) =
    match (p.Ty.kind, List.assoc_opt name ctx.params) with
    (* Default: a number parameter distinguishes the two only beside a type
       parameter, and a body with none is excluded below. *)
    | Ty.Number_kind, _ -> true
    | Ty.Type_kind, Some (Ty.Type (Ty.Veiled q)) -> q.Ty.id = p.Ty.id
    (* Default: a parameter filled with any other type, or with none, makes an instance. *)
    | Ty.Type_kind, _ -> false
  in
  let of_type (_, a) = match a with Ty.Type _ -> true | Ty.Number _ -> false in
  (package env ctx.package).instance_of = None
  && (List.exists (fun (_, (p : Ty.param)) -> p.Ty.kind = Ty.Type_kind) ctx.generics || List.exists of_type ctx.file.bound)
  && List.for_all own ctx.generics

(* The key of a call in the table: an instance of a parameterized package
   shares its home's files, and so its calls' spans. *)
let key ctx form span = (home_of ctx.package, form, span)

(* Files the verb that the call of [form] at [span] resolved to in the body [ctx] checks; a
   desugared operator, as `a - b` is `a + ~b`, writes two forms at one place.
   [s] is one of [required], the requirements the call was offered, or a declared
   verb. *)
let record env ctx ~form span ~(required : S.t list) (s : S.t) =
  if at_declaration env ctx then
    let chosen_params =
      List.filter_map
        (fun (name, a) ->
          match a with
          | Ty.Type (Ty.Veiled p) | Ty.Number (Ty.Number_param p) -> Some (name, p.Ty.id)
          (* Default: any other argument is no parameter. *)
          | Ty.Type _ | Ty.Number _ -> None)
        ctx.params
    in
    let chosen_verb = if List.memq s required then Requirement s else Declared_verb s.S.owner in
    Hashtbl.replace (Env.instances env).chosen (key ctx form span) { chosen_verb; chosen_params }

(* The verb filed for the body's call at [span], when [ctx] is an instance of it, or
   of its package: a requirement is read for the types that fill the parameters.
   [None] in any other body, for a call the body did not resolve, which was
   reported there, and at a type argument that holds a veiled type, as a
   subscript that another generic body applies has. *)
let find env ctx ~form span =
  match Hashtbl.find_opt (Env.instances env).chosen (key ctx form span) with
  | None -> None
  | Some { chosen_verb; chosen_params } -> (
      let subst =
        List.filter_map
          (fun (name, id) -> Option.map (fun a -> (id, a)) (List.assoc_opt name ctx.params))
          chosen_params
      in
      if List.exists (fun (_, a) -> Ty.arg_contains_error a) subst then None
      else
        match chosen_verb with
        | Requirement s -> Some (Requirement (Requirements.at_instance subst s))
        | Declared_verb _ as found -> Some found)

(* Whether two verbs are one declaration: an instance of a parameterized
   package holds its own copy of each, at the span its home writes it. *)
let same_owner env (a : S.owner) (b : S.owner) =
  a = b
  ||
  match (a, b) with
  | S.Declared a, S.Declared b when a >= 0 && b >= 0 ->
      let a = Names.decl (Env.names env) a and b = Names.decl (Env.names env) b in
      a.span = b.span && String.equal (home_of a.package) (home_of b.package)
  (* Default: an intrinsic verb is its own declaration alone. *)
  | _ -> false

(* The candidates of a call in the body [ctx] checks, of those [reached] by
   the types of its arguments: in an instance, the verb filed for the body alone. *)
let candidates env ctx ~form span (reached : S.t list) =
  match find env ctx ~form span with
  | Some (Requirement wanted) when Option.is_some (Requirements.match_for env wanted) -> [ wanted ]
  | Some (Declared_verb owner) -> (
      match List.filter (fun (s : S.t) -> same_owner env s.S.owner owner) reached with [] -> reached | chosen -> chosen)
  (* A requirement nothing matches made the type argument an error. *)
  | Some (Requirement _) | None -> reached

(* [o], a call resolved among [candidates], with the match in place of the
   requirement it resolved to. The match takes the converted arguments as they are:
   its parameter types are the requirement's. *)
let settled env ctx ~form span (o : outcome) =
  match find env ctx ~form span with
  | Some (Requirement wanted) -> (
      match Requirements.match_for env wanted with
      | Some (s, subst) -> { o with sig_ = s; subst = List.map (fun (id, a) -> (id, Ty.subst_arg o.subst a)) subst }
      | None -> o)
  | Some (Declared_verb _) | None -> o
