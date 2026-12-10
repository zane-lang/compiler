(* The introductions a verb's signature writes (generics.md §3.2): the
   marked occurrences `x T Type`, `Array<T Type, n @concepts$Int>`,
   `^T Type` and `&T Type`, a `T` introduced by the return type, and an
   explicit `T Type` value parameter. Pass 4 scans them to build a
   signature, and pass 2 to tell whether a method's subject is a type
   parameter; both walk the syntax here, and each passes its own work at an
   introduction as a [visitor]. *)

module N = Sst.Nodes

type visitor = {
  (* An introduction of [name], of [kind], written at [at] in [span]. *)
  introduce : at:Source.Span.t -> Source.Span.t -> string -> Ty.kind -> unit;
  (* An introduction inside type arguments whose concept is neither `Type`
     nor `@concepts$Int`, written at [span]. *)
  wrong_concept : Source.Span.t -> string -> unit;
}

let rec type_ v (te : N.Type_expr.t) =
  match te.N.Type_expr.node with
  | N.Type_expr.Reference inner | N.Type_expr.Roaming inner -> type_ v inner
  | N.Type_expr.Verb verb -> (
      match verb.N.Verb_type.node with
      | N.Verb_type.Func { params; ret_type } ->
          List.iter (param_type v) params;
          ret v ret_type
      | N.Verb_type.Meth { this_type; params; ret_type; _ } ->
          type_ v this_type;
          List.iter (param_type v) params;
          ret v ret_type)
  (* A block's type argument introduces no parameter (generics.md §4.4,
     §5.5); [Type_decls] reports an introduction written there. *)
  | N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Intrinsic { package; ident }; _ }; _ }
    when Intrinsic.concept_of package.N.Name.text ident.N.Name.text = Some Intrinsic.Block_concept ->
      ()
  | N.Type_expr.Path { generics; _ } ->
      List.iter
        (fun (g : N.Generic_arg.t) ->
          match g.N.Generic_arg.node with
          | N.Generic_arg.Type t -> type_ v t
          | N.Generic_arg.Inferred p -> (
              let name = p.N.Param.name.N.Name.text and at = p.N.Param.name.N.Name.span in
              match p.N.Param.type_.N.Param_type.node with
              | N.Param_type.Concept { N.Concept.node = N.Concept.Type; _ } ->
                  v.introduce ~at g.N.Generic_arg.span name Ty.Type_kind
              | N.Param_type.Concrete t when Type_decls.is_integer_concept_type t ->
                  v.introduce ~at g.N.Generic_arg.span name Ty.Number_kind
              | _ -> v.wrong_concept g.N.Generic_arg.span name)
          | N.Generic_arg.Moded t -> param_type v t
          | _ -> ())
        generics

and ret v (r : N.Ret_type.t) =
  match r.N.Ret_type.node with
  | N.Ret_type.Safe t -> type_ v t
  | N.Ret_type.Abort { ok; abort } ->
      type_ v ok;
      type_ v abort
  | N.Ret_type.Introduced { name; _ } ->
      v.introduce ~at:name.N.Name.span r.N.Ret_type.span name.N.Name.text Ty.Type_kind

and param_type v (pt : N.Param_type.t) =
  match pt.N.Param_type.node with
  | N.Param_type.Concrete t -> type_ v t
  | N.Param_type.Concept _ -> ()
  | N.Param_type.InferredType { name; _ } ->
      v.introduce ~at:name.N.Name.span pt.N.Param_type.span name.N.Name.text Ty.Type_kind

(* Whether [p] is an explicit `T Type` value parameter, which introduces a
   type parameter of its own name. *)
let is_type_value (p : N.Param.t) =
  match p.N.Param.type_.N.Param_type.node with
  | N.Param_type.Concept { N.Concept.node = N.Concept.Type; _ } -> true
  | _ -> false

(* The identifiers of the type parameters the value parameters [params]
   and the return type [r] introduce, explicitly or at a marked
   occurrence. *)
let type_names (params : N.Param.t list) (r : N.Ret_type.t) =
  let found = ref [] in
  let v =
    {
      introduce = (fun ~at:_ _ name kind -> if kind = Ty.Type_kind then found := name :: !found);
      wrong_concept = (fun _ _ -> ());
    }
  in
  List.iter
    (fun (p : N.Param.t) ->
      if is_type_value p then found := p.N.Param.name.N.Name.text :: !found else param_type v p.N.Param.type_)
    params;
  ret v r;
  !found

(* Whether a method's subject is a type parameter, so that the method
   applies to a subject of any type (generics.md §3.7): `this S Type`
   introduces it, and a bare `this T` names one that another parameter or
   the return type introduces, as `(this T, x T Type)` does. *)
let subject_is_type_param ~this_type ~this_introduces params r =
  this_introduces
  ||
  match this_type.N.Type_expr.node with
  | N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Ident n; _ }; generics = [] } ->
      List.mem n.N.Name.text (type_names params r)
  | _ -> false
