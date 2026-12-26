(* The introductions a verb's signature writes (generics.md §3.2): the
   marked occurrences `x T Type`, `Array[T Type, n @concepts$Int]`,
   `^T Either` and `&T #Type`, a `T` introduced by the return type, and an
   explicit `T Type` or `n @concepts$Int` value parameter.

   [of_verb] scans a signature once and returns every introduction in
   written order, and the functions after it answer each question the
   checker asks of the result: which identifiers the signature introduces
   ([identifiers]), which type parameters a value parameter marks
   ([marked_by]), which value parameter binds a type or a number
   ([binds]), and which parameter the shadowing rule exempts ([exempt]).
   Pass 2 asks whether a method's subject is a type parameter, pass 4 makes
   the signature's parameters, the resolver finds the parameter a marked
   occurrence names, and pass 5 finds where each parameter was introduced.
   The scan reads only syntax, so it reports nothing; pass 4 reports what
   the items show. *)

module N = Sst.Nodes

(* `@concepts$Int`, the concept a number parameter is declared with
   (generics.md §3.3). An intrinsic namespace is spelled the same in every
   file, so this needs no scope. *)
let is_integer_concept (n : N.Name_type.t) =
  match n.N.Name_type.node with
  | N.Name_type.Intrinsic { package; ident } ->
      Intrinsic.concept_of package.N.Name.text ident.N.Name.text = Some Intrinsic.Int_concept
  | _ -> false

(* How a type name was written, for a message about the type. *)
let rec name_type_text (n : N.Name_type.t) =
  match n.N.Name_type.node with
  | N.Name_type.Ident i -> i.N.Name.text
  | N.Name_type.Qualified { package; args; ident } ->
      package.N.Name.text ^ instance_args_text args ^ "$" ^ ident.N.Name.text
  | N.Name_type.Intrinsic { package; ident } -> "@" ^ package.N.Name.text ^ "$" ^ ident.N.Name.text
  | N.Name_type.Member { owner; member } -> name_type_text owner ^ "." ^ member.N.Name.text

and instance_args_text = function
  | [] -> ""
  | args -> "[" ^ String.concat ", " (List.map instance_arg_text args) ^ "]"

and instance_arg_text (a : N.Name_type.instance_arg) =
  match a.N.Name_type.arg with
  | N.Name_type.Arg_type (t, args) -> name_type_text t ^ instance_args_text args
  | N.Name_type.Arg_number n -> n
  | N.Name_type.Arg_number_ref n -> n.N.Name.text

let is_integer_concept_type (te : N.Type_expr.t) =
  match te.N.Type_expr.node with
  | N.Type_expr.Path { name; generics = [] } -> is_integer_concept name
  | _ -> false

type introduction = {
  name : string;
  kind : Ty.kind;
  (* The kind of a type parameter, as written (generics.md
     §3.3); [None] for a number parameter. *)
  of_kind : N.Kind.t option;
  (* The identifier as written, and the whole introduction, such as
     `^T Either`. *)
  at : Source.Span.t;
  span : Source.Span.t;
  (* How the introduction is written, as a message quotes it. *)
  text : string;
  (* The value parameter whose type writes the introduction, by its
     identifier (`this` for a subject); [None] for the return type. *)
  param : string option;
  (* An explicit `T Type` or `n @concepts$Int` value parameter, which
     introduces a parameter of its own identifier. *)
  explicit : bool;
}

type item =
  | Introduction of introduction
  (* An introduction inside type arguments whose concept is neither `Type`
     nor `@concepts$Int`. *)
  | Wrong_concept of { at : Source.Span.t; name : string }
  (* A subject that introduces a type parameter, written other than as the
     bare `this S Type` (generics.md §3.7). *)
  | Malformed_subject of Source.Span.t

(* Every introduction and malformed introduction, in written order. *)
type t = item list

(* ---------------------------------------------------------------------- *)
(* The scan                                                               *)
(* ---------------------------------------------------------------------- *)

let sigil = function N.Mode.Plain -> "" | N.Mode.Roaming -> "^" | N.Mode.Reference -> "&"

let introduction ?param ?(explicit = false) ?of_kind ~at ~text span name kind =
  Introduction { name; kind; of_kind; at; span; text; param; explicit }

(* The kind of a concept, and how a message quotes it. *)
let kind_of (c : N.Concept.t) =
  match c.N.Concept.node with N.Concept.Kind k -> Some k | N.Concept.Named _ -> None

let kind_text (k : N.Kind.t) =
  let rec go ~top (k : N.Kind.t) =
    match k.N.Kind.node with
    | N.Kind.Value -> "Type"
    | N.Kind.Reference -> "#Type"
    | N.Kind.Named n -> name_type_text n
    | N.Kind.And (l, r) -> go ~top:false l ^ " and " ^ go ~top:false r
    | N.Kind.Or (l, r) ->
        let s = go ~top:true l ^ " or " ^ go ~top:true r in
        if top then s else "(" ^ s ^ ")"
  in
  go ~top:true k

let rec type_ ?param (te : N.Type_expr.t) =
  match te.N.Type_expr.node with
  | N.Type_expr.Reference inner | N.Type_expr.Roaming inner -> type_ ?param inner
  | N.Type_expr.Verb verb -> (
      match verb.N.Verb_type.node with
      | N.Verb_type.Func { params; ret_type } -> List.concat_map (param_type ?param) params @ ret ?param ret_type
      | N.Verb_type.Meth { this_type; params; ret_type; _ } ->
          type_ ?param this_type @ List.concat_map (param_type ?param) params @ ret ?param ret_type)
  (* A block's type argument introduces no parameter (generics.md §4.4,
     §5.5); [Type_decls] reports an introduction written there, which
     [first_in] finds. *)
  | N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Intrinsic { package; ident }; _ }; _ }
    when Intrinsic.concept_of package.N.Name.text ident.N.Name.text = Some Intrinsic.Block_concept ->
      []
  | N.Type_expr.Path { generics; _ } -> generic_args ?param generics

and generic_args ?param generics = List.concat_map (generic_arg ?param) generics

and generic_arg ?param (g : N.Generic_arg.t) =
  match g.N.Generic_arg.node with
  | N.Generic_arg.Type t -> type_ ?param t
  | N.Generic_arg.Inferred p -> (
      let name = p.N.Param.name.N.Name.text and at = p.N.Param.name.N.Name.span in
      let span = g.N.Generic_arg.span in
      match p.N.Param.type_.N.Param_type.node with
      | N.Param_type.Concept { N.Concept.node = N.Concept.Kind k; _ } ->
          [ introduction ?param ~of_kind:k ~at ~text:(name ^ " " ^ kind_text k) span name Ty.Type_kind ]
      | N.Param_type.Concrete t when is_integer_concept_type t ->
          [
            introduction ?param ~at
              ~text:(name ^ " " ^ Intrinsic.concept_spelling Intrinsic.Int_concept)
              span name Ty.Number_kind;
          ]
      | _ -> [ Wrong_concept { at = span; name } ])
  | N.Generic_arg.Moded t -> param_type ?param t
  | N.Generic_arg.Number _ | N.Generic_arg.NumberRef _ -> []

and ret ?param (r : N.Ret_type.t) =
  match r.N.Ret_type.node with
  | N.Ret_type.Safe t -> type_ ?param t
  | N.Ret_type.Abort { ok; abort } -> type_ ?param ok @ type_ ?param abort
  | N.Ret_type.Introduced { name; concept; mode } ->
      let k = kind_of concept in
      let written = match k with Some k -> kind_text k | None -> "Type" in
      [
        introduction ?param ?of_kind:k ~at:name.N.Name.span
          ~text:(sigil mode ^ name.N.Name.text ^ " " ^ written)
          r.N.Ret_type.span name.N.Name.text Ty.Type_kind;
      ]

and param_type ?param (pt : N.Param_type.t) =
  match pt.N.Param_type.node with
  | N.Param_type.Concrete t -> type_ ?param t
  | N.Param_type.Concept _ -> []
  | N.Param_type.InferredType { name; mode; concept } ->
      let k = kind_of concept in
      let written = match k with Some k -> kind_text k | None -> "Type" in
      [
        introduction ?param ?of_kind:k ~at:name.N.Name.span
          ~text:(sigil mode ^ name.N.Name.text ^ " " ^ written)
          pt.N.Param_type.span name.N.Name.text Ty.Type_kind;
      ]

(* Whether [p] is an explicit `T Type` value parameter, which introduces a
   type parameter of its own name. *)
let type_value_kind (p : N.Param.t) =
  match p.N.Param.type_.N.Param_type.node with
  | N.Param_type.Concept { N.Concept.node = N.Concept.Kind k; _ } -> Some k
  (* An explicit `^T Kind` or `&T Kind` parameter (generics.md §3.10): the
     grammar writes its own name as the introduction's. *)
  | N.Param_type.InferredType { name; concept = { N.Concept.node = N.Concept.Kind k; _ }; _ }
    when name.N.Name.text = p.N.Param.name.N.Name.text ->
      Some k
  (* Default: any other parameter, a new form included, introduces no type parameter of its own
     name. *)
  | _ -> None

(* The passing mode an explicit type parameter is written with: `T Kind`
   plain, `^T Kind` roaming, `&T Kind` a reference (generics.md §3.10). *)
let explicit_mode (p : N.Param.t) =
  match p.N.Param.type_.N.Param_type.node with
  | N.Param_type.InferredType { name; mode; _ } when name.N.Name.text = p.N.Param.name.N.Name.text -> mode
  (* Default: any other parameter, a new form included, writes no mode on a type parameter. *)
  | _ -> N.Mode.Plain

(* A value parameter. A `T Type` parameter always introduces a type
   parameter. An `@concepts$Int` parameter is a compile-time integer either
   way, since `@concepts$Int` is a leaf concept type (syntax.md §2.8); it
   introduces a number parameter when [numbers], the identifiers the verb
   writes where a number goes, hold its identifier, as
   `Array[T, n](T Type, n @concepts$Int)` does, and is otherwise an
   ordinary parameter that accepts an integer literal
   (docs/design/semantics.md §9). Any other parameter's type may introduce
   parameters inline, which the parameter marks. *)
let value_param ~numbers (p : N.Param.t) =
  let name = p.N.Param.name.N.Name.text in
  let explicit ?of_kind kind text =
    [ introduction ~param:name ~explicit:true ?of_kind ~at:p.N.Param.name.N.Name.span ~text p.N.Param.span name kind ]
  in
  match (p.N.Param.type_.N.Param_type.node, type_value_kind p) with
  | _, Some k -> explicit ~of_kind:k Ty.Type_kind (sigil (explicit_mode p) ^ name ^ " " ^ kind_text k)
  | N.Param_type.Concrete t, None when is_integer_concept_type t && List.mem name numbers ->
      explicit Ty.Number_kind (name ^ " " ^ Intrinsic.concept_spelling Intrinsic.Int_concept)
  | _, None -> param_type ~param:name p.N.Param.type_

(* A subject's type, which the subject `this` marks. `this S Type`
   introduces `S` as the subject's whole type (generics.md §3.7): a bare
   identifier, introduced before every other parameter. *)
let subject ~this_introduces (this_type : N.Type_expr.t) =
  let whole =
    match (this_introduces, this_type.N.Type_expr.node) with
    | None, _ -> []
    | Some c, N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Ident n; _ }; generics = [] } ->
        let k = kind_of c in
        let written = match k with Some k -> kind_text k | None -> "Type" in
        [
          introduction ~param:"this" ?of_kind:k ~at:n.N.Name.span ~text:(n.N.Name.text ^ " " ^ written)
            this_type.N.Type_expr.span n.N.Name.text Ty.Type_kind;
        ]
    (* Default: any other subject type is no bare identifier. *)
    | Some _, _ -> [ Malformed_subject this_type.N.Type_expr.span ]
  in
  whole @ type_ ~param:"this" this_type

(* The introductions [v]'s signature writes, in the order pass 4 meets
   them: the subject, the value parameters, then the return type. A
   constructor's built type and a subscript's result introduce nothing.
   [numbers] are the identifiers the verb writes where a number goes
   ([value_param]). *)
let of_verb ~numbers (v : N.Verb_decl.t) : t =
  let params ps = List.concat_map (value_param ~numbers) ps in
  match v.N.Verb_decl.node with
  | N.Verb_decl.Func { params = ps; ret_type; _ }
  | N.Verb_decl.Op { params = ps; ret_type; _ }
  | N.Verb_decl.Flip { params = ps; ret_type; _ } ->
      params ps @ ret ret_type
  | N.Verb_decl.Meth { this_type; this_introduces; params = ps; ret_type; _ } ->
      subject ~this_introduces this_type @ params ps @ ret ret_type
  | N.Verb_decl.Constructor { params = cps; _ } -> (
      match cps.N.Constructor_params.node with
      | N.Constructor_params.Positional ps -> params ps
      | N.Constructor_params.Fields fs ->
          List.concat_map
            (fun (f : N.Constructor_field.t) ->
              param_type ~param:f.N.Constructor_field.name.N.Name.text f.N.Constructor_field.type_)
            fs)
  | N.Verb_decl.Subscript { this_type; params = ps; _ } -> type_ ~param:"this" this_type @ params ps

(* ---------------------------------------------------------------------- *)
(* Questions                                                              *)
(* ---------------------------------------------------------------------- *)

let introductions (t : t) = List.filter_map (function Introduction i -> Some i | _ -> None) t

(* The identifiers the signature introduces, each by its first
   introduction. A later introduction of the same identifier names the
   parameter that the first introduction made (generics.md §3.2). *)
let identifiers (t : t) =
  List.rev
    (List.fold_left
       (fun acc i -> if List.exists (fun j -> String.equal j.name i.name) acc then acc else i :: acc)
       [] (introductions t))

(* The first introduction of [name], which makes its parameter. *)
let first (t : t) name = List.find_opt (fun i -> String.equal i.name name) (introductions t)

(* The identifiers of the type parameters the value parameter [param]
   marks: those its own type introduces, as `x T Type`, `Array[T Type, n]`
   or `this S Type` does. Every other type parameter its type writes is a
   bare occurrence (generics.md §5.2). An explicit parameter marks
   nothing; it binds the parameter it introduces. *)
let marked_by (t : t) param =
  List.sort_uniq String.compare
    (List.filter_map
       (fun i -> if i.param = Some param && not i.explicit then Some i.name else None)
       (introductions t))

(* The kind of the parameter that the value parameter [param] binds when it
   is an explicit `T Type` or `n @concepts$Int` (generics.md §5.3). *)
let binds (t : t) param =
  List.find_map (fun i -> if i.explicit && i.param = Some param then Some i.kind else None) (introductions t)

(* Whether the shadowing rule exempts the value parameter [param]: an
   explicit parameter introduces the type or number parameter of its own
   identifier, so the two are one declaration (lexical.md §4.5). *)
let exempt (t : t) param = Option.is_some (binds t param)

(* The identifiers of the type parameters [v] introduces, explicitly or at
   a marked occurrence. *)
let type_names (v : N.Verb_decl.t) =
  List.filter_map (fun i -> if i.kind = Ty.Type_kind then Some i.name else None) (identifiers (of_verb ~numbers:[] v))

(* Whether a method's subject is a type parameter, so that the method
   applies to a subject of any type (generics.md §3.7): `this S Type`
   introduces it, and a bare `this T` names one that another parameter or
   the return type introduces, as `(this T, x T Type)` does. *)
let subject_is_type_param (v : N.Verb_decl.t) =
  match v.N.Verb_decl.node with
  | N.Verb_decl.Meth { this_introduces = Some _; _ } -> true
  | N.Verb_decl.Meth
      { this_type = { N.Type_expr.node = N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Ident n; _ }; generics = [] }; _ }; _ } ->
      List.mem n.N.Name.text (type_names v)
  | _ -> false

(* The first introduction or malformed introduction written anywhere in
   [generics], as a message quotes it and where it is written: what a
   block's type argument may not hold (generics.md §5.5). *)
let first_in (generics : N.Generic_arg.t list) =
  let in_arg (g : N.Generic_arg.t) =
    match g.N.Generic_arg.node with
    (* A block nested in a block's argument introduces nothing either. *)
    | N.Generic_arg.Type { N.Type_expr.node = N.Type_expr.Path { generics; _ }; _ } -> generic_args generics
    | _ -> generic_arg g
  in
  List.find_map
    (function
      | Introduction i -> Some (i.text, i.span)
      | Wrong_concept { at; name } -> Some (name, at)
      | Malformed_subject _ -> None)
    (List.concat_map in_arg generics)

(* A scan whose introductions pass 4 has made into parameters: the
   parameter each identifier names, in the order of first introduction. *)
type bound = { scan : t; params : (string * Ty.param) list }

(* The parameter an introduction of [name] names. *)
let parameter (b : bound) name = List.assoc_opt name b.params

(* The type parameters the value parameter [param] marks ([marked_by]). *)
let marked_params (b : bound) param = List.filter_map (parameter b) (marked_by b.scan param)
