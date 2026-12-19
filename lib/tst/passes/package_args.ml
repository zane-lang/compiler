(* After pass 4: each instance's arguments against its parameters
   (packages.md §2.6, §3.10). [Collect] made the instance from the arguments
   as [Package_instances] read them; here the resolver reads them again, at
   the import, which records what each name resolves to, and each is held
   to its parameter: a type must satisfy a type parameter, under the
   requirements pass 4 has built, and a number fills a number parameter.
   The header is read in the instance, since a header may name a kind its
   package declares. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes

(* A parameter of a header: a type parameter, which names a kind, or a number
   parameter (generics.md §3.3). *)
type parameter = Type_parameter of Ty.kind_expr | Number_parameter | Not_a_parameter

let parameter env (file : file) (p : N.Generic_param.t) =
  match p.N.Generic_param.type_.N.Concept.node with
  | N.Concept.Kind k -> Type_parameter (Type_decls.written_kind env (Type_decls.scope_of file) k)
  | N.Concept.Named n when Type_decls.is_integer_concept n -> Number_parameter
  | N.Concept.Named n ->
      error env n.N.Name_type.span
        (Cite.spec "packages.md" [ "2.6" ] @@ Printf.sprintf
           "%s is neither a kind nor `@concepts$Int`; a package's header holds kinds and number parameters"
           (quote (Type_decls.name_type_text n)));
      Not_a_parameter

(* Whether the argument fits its parameter; a misfit is reported. *)
let check_argument env ~home (name, parameter) (written : N.Generic_arg.t) (arg : Ty.arg) =
  let at = written.N.Generic_arg.span in
  let refuse message =
    error env at message;
    false
  in
  match (parameter, arg) with
  | Not_a_parameter, _ -> true
  | Type_parameter kind, Ty.Type t ->
      Type_decls.satisfies env t kind
      || refuse
          (Cite.specs [ ("packages.md", [ "2.6" ]); ("generics.md", [ "3.6" ]) ] @@ Printf.sprintf
             "%s does not satisfy the kind %s of the parameter %s of %s: %s"
             (quote (Ty.to_string t)) (quote (Ty.kind_to_string kind)) (quote name) (quote home)
             (Type_decls.unsatisfied_because env t kind))
  | Type_parameter _, Ty.Number _ ->
      refuse
        (Cite.spec "packages.md" [ "2.6" ] @@ Printf.sprintf
           "the parameter %s of %s is a type parameter, and this argument is a number" (quote name) (quote home))
  | Number_parameter, Ty.Type _ ->
      refuse
        (Cite.spec "packages.md" [ "2.6" ] @@ Printf.sprintf
           "the parameter %s of %s is a number parameter, and this argument is a type" (quote name) (quote home))
  | Number_parameter, Ty.Number _ -> true

(* One import or export line naming an instance; whether its arguments
   fit. *)
let check_use env (use : instance_use) =
  let instance = package env use.use_instance in
  match (instance.instance_of, instance.files) with
  | Some { home; _ }, file :: _ ->
      let template = package env home in
      let names = List.map (fun (p : N.Generic_param.t) -> p.N.Generic_param.name.N.Name.text) template.params in
      let parameters = List.map (parameter env file) template.params in
      let args = List.map (Type_decls.generic_arg env (Type_decls.scope use.use_file)) use.written in
      List.for_all Fun.id
        (List.map2
           (fun ((name, parameter), written) arg -> check_argument env ~home:template.declared (name, parameter) written arg)
           (List.combine (List.combine names parameters) use.written)
           args)
  (* Default: [Collect] records only uses of instances, which have files. *)
  | _ -> true

(* What the check reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Names
  | `Types
  | `Uses ]

(* Checks every use of an instance, and returns the instances some use
   names with an argument that does not fit. Such an instance is made of
   its home's files at a type the home's checks cannot count on, so it
   keeps no declarations for pass 5 to check: its errors would be the
   misfit's, which is reported once, at the argument. *)
let run (env : reads Env.t) =
  let failed =
    List.concat_map
      (fun name ->
        List.filter_map
          (fun use -> if check_use env use then None else Some use.use_instance)
          (package env name).instance_uses)
      (Names.package_order (Env.names env))
    |> List.sort_uniq String.compare
  in
  List.iter (fun id -> (package env id).decls <- []) failed;
  failed
