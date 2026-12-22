(* Pass 5: the verb an instance of a generic body runs where the body calls a
   constructor, an associated function or an operator (generics.md §3.8).

   The body resolves such a call once, against the requirements its type
   parameters carry and the verbs its own package reaches, and an instance
   runs the verb selected there: a declared verb as it is, and for a requirement
   the match for the types that fill the parameters. Resolving the call
   again at those types could reach another verb, since the home package of
   an argument's type is searched (types.md §3.11), and miss the match, since
   the body may have converted the argument whose type leads to it. The body
   is read before its first instance is typed ([Program.read_ahead]). *)

open Env
module S = Signature

open Context
open Overloads

(* Whether [ctx] checks a generic body where it is declared: each of the
   body's own type parameters stands for itself, veiled. *)
let at_declaration ctx =
  let own (name, (p : Ty.param)) =
    match (p.Ty.kind, List.assoc_opt name ctx.params) with
    (* Default: a number parameter distinguishes the two only beside a type
       parameter, and a body with none is excluded below. *)
    | Ty.Number_kind, _ -> true
    | Ty.Type_kind, Some (Ty.Type (Ty.Veiled q)) -> q.Ty.id = p.Ty.id
    (* Default: a parameter filled with any other type, or with none, makes an instance. *)
    | Ty.Type_kind, _ -> false
  in
  List.exists (fun (_, (p : Ty.param)) -> p.Ty.kind = Ty.Type_kind) ctx.generics && List.for_all own ctx.generics

(* Files the verb that the call of [form] at [span] resolved to in the body [ctx] checks; a
   desugared operator, as `a - b` is `a + ~b`, writes two forms at one place.
   [s] is one of [required], the requirements the call was offered, or a declared
   verb. *)
let record env ctx ~form span ~(required : S.t list) (s : S.t) =
  if at_declaration ctx then
    Hashtbl.replace (Env.instances env).chosen (ctx.package, form, span)
      (if List.memq s required then Requirement s else Declared_verb s.S.owner)

(* The verb filed for the body's call at [span], when [ctx] is an instance of it: a
   requirement is read for the types that fill the parameters. [None] in any
   other body, for a call the body did not resolve, which was reported there,
   and at a type argument that holds a veiled type, as a subscript that
   another generic body applies has. *)
let find env ctx ~form span =
  let subst =
    List.filter_map
      (fun (name, (p : Ty.param)) -> Option.map (fun a -> (p.Ty.id, a)) (List.assoc_opt name ctx.params))
      ctx.generics
  in
  if List.exists (fun (_, a) -> Ty.arg_contains_error a) subst then None
  else
    match Hashtbl.find_opt (Env.instances env).chosen (ctx.package, form, span) with
    | Some (Requirement s) -> Some (Requirement (Requirements.at_instance subst s))
    | (Some (Declared_verb _) | None) as found -> found

(* The candidates of a call in the body [ctx] checks, of those [reached] by
   the types of its arguments: in an instance, the verb filed for the body alone. *)
let candidates env ctx ~form span (reached : S.t list) =
  match find env ctx ~form span with
  | Some (Requirement wanted) when Option.is_some (Requirements.match_for env wanted) -> [ wanted ]
  | Some (Declared_verb owner) -> (
      match List.filter (fun (s : S.t) -> s.S.owner = owner) reached with [] -> reached | chosen -> chosen)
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
