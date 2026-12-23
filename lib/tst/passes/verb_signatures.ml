(* Pass 4 (docs/design/semantics.md §3): every verb's parameter and return types,
   and the checks that need only signatures -- overload identity, the operator
   and implicit-constructor home-package rules, enum-map exhaustiveness.

   A verb has no `[ ]` header. It introduces each type or number parameter at
   the parameter's first *marked* occurrence -- `x T Type`, `Array[T Type, n
   @concepts$Int]`, or an explicit `T Type` or `n @concepts$Int` value
   parameter -- and every other occurrence of the identifier, before or after,
   refers to that parameter (generics.md §3.2).
   So the introductions are found first, over the whole signature, and only
   then is any type in it resolved. *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module S = Signature

(* ---------------------------------------------------------------------- *)
(* Introductions                                                          *)
(* ---------------------------------------------------------------------- *)

(* Pass 4's work at each item [Introductions.of_verb] found, in written
   order: the first introduction of an identifier makes its parameter, a
   later introduction names that parameter (generics.md §3.2), and a
   malformed introduction is reported.
   Each first introduction declares its parameter in [scope], the
   signature's scope, which reports one that reuses a package member or an
   imported name of the verb's file (lexical.md §4.5). *)
let introduce env (scope : unit Scope.t) (scan : Introductions.t) : Introductions.bound =
  let params =
    List.fold_left
      (fun found (item : Introductions.item) ->
        match item with
        | Introductions.Introduction i -> (
            match List.assoc_opt i.name found with
            | Some p ->
                Uses.param (Env.uses env) ~declaration:false i.at p;
                if p.Ty.kind <> i.kind then
                  error env i.span (Printf.sprintf "%s is introduced as both a type and a number" (quote i.name));
                found
            | None ->
                ignore
                  (Scope.declare_generic env scope ~types:(i.kind = Ty.Type_kind)
                     { N.Name.text = i.name; span = i.at });
                let of_kind =
                  match i.of_kind with
                  | Some k -> Type_decls.written_kind env (Type_decls.scope_of scope.Scope.file) k
                  | None -> Ty.Value_kind
                in
                let p = Env.fresh_param env ~name:i.name ~kind:i.kind ~of_kind in
                Uses.param (Env.uses env) ~declaration:true i.at p;
                found @ [ (i.name, p) ])
        | Introductions.Wrong_concept { at; name } ->
            error env at
              (Cite.spec "generics.md" [ "3.3" ] @@ Printf.sprintf "%s introduces a parameter, which takes a kind or `@concepts$Int`"
                 (quote name));
            found
        | Introductions.Malformed_subject at ->
            error env at
              (Cite.spec "generics.md" [ "3.7" ] "a subject that introduces a type parameter is written `this S Type`, with the \
               parameter's bare name");
            found)
      [] scan
  in
  { Introductions.scan; params }

(* The identifiers a type writes where a number goes. *)
let rec number_refs (te : N.Type_expr.t) =
  match te.N.Type_expr.node with
  | N.Type_expr.Reference inner | N.Type_expr.Roaming inner -> number_refs inner
  | N.Type_expr.Verb v -> (
      match v.N.Verb_type.node with
      | N.Verb_type.Func { params; ret_type } ->
          List.concat_map param_type_number_refs params @ ret_number_refs ret_type
      | N.Verb_type.Meth { this_type; params; ret_type; _ } ->
          number_refs this_type
          @ List.concat_map param_type_number_refs params
          @ ret_number_refs ret_type)
  | N.Type_expr.Path { generics; _ } ->
      List.concat_map
        (fun (g : N.Generic_arg.t) ->
          match g.N.Generic_arg.node with
          | N.Generic_arg.Type t -> number_refs t
          | N.Generic_arg.NumberRef n -> [ n.N.Name.text ]
          | N.Generic_arg.Inferred p -> param_type_number_refs p.N.Param.type_
          | N.Generic_arg.Number _ | N.Generic_arg.Moded _ -> [])
        generics

and param_type_number_refs (pt : N.Param_type.t) =
  match pt.N.Param_type.node with N.Param_type.Concrete t -> number_refs t | _ -> []

and ret_number_refs (r : N.Ret_type.t) =
  match r.N.Ret_type.node with
  | N.Ret_type.Safe t -> number_refs t
  | N.Ret_type.Abort { ok; abort } -> number_refs ok @ number_refs abort
  | N.Ret_type.Introduced _ -> []

(* ---------------------------------------------------------------------- *)
(* Building a signature                                                   *)
(* ---------------------------------------------------------------------- *)

(* [kinds] binds, in a requirement, each kind of the package to the type
   parameter that stands for the type satisfying it (generics.md §3.11). *)
let signature_scope ?(kinds = []) (d : decl) (intro : Introductions.bound) =
  Type_decls.scope ~signature:intro
    ~params:(kinds @ List.map (fun (n, p) -> (n, Type_decls.param_arg p)) intro.params)
    d.file

(* A value parameter of type [ty], written at [span], which marks the type
   parameters its own type introduced (generics.md §5.2). A concept type
   inside a storage type in [ty] is storage (syntax.md §2.8), so the
   signature keeps the type [Type_decls.storage] hands back. A type
   parameter that a concept type fills is checked where an instance is made
   (Instances.check_result). *)
let value_param env intro ~span ~name ?has_default ty =
  let ty = Type_decls.storage env span (Type_decls.Parameter name) ty in
  S.marking ?has_default ~marked:(Introductions.marked_params intro name) name ty

let param env sc intro (p : N.Param.t) : S.param =
  let name = p.N.Param.name.N.Name.text in
  match Option.bind (Introductions.binds intro.Introductions.scan name) (fun _ -> Introductions.parameter intro name) with
  | Some binds ->
      (* An explicit `^T` or `&T` parameter keeps its mark on the parameter's
         type, so that `T`, `^T` and `&T` overloads differ (generics.md
         §3.10), and its argument names a type with that mark. Only a
         reference type is marked, so the kind of the parameter is within `#Type`. *)
      let mode = Introductions.explicit_mode p in
      (match mode with
      | N.Mode.Plain -> ()
      | N.Mode.Roaming | N.Mode.Reference ->
          if not (Ty.within_reference binds.Ty.of_kind) then
            error env p.N.Param.span
              (Cite.spec "generics.md" [ "3.10" ] @@ Printf.sprintf
                 "%s marks the type parameter %s, whose kind %s a value type satisfies; an explicit \
                  `^` or `&` type parameter takes only a reference type, so its kind is within `#Type`"
                 (quote (Introductions.sigil mode ^ name)) (quote name) (quote (Ty.kind_to_string binds.Ty.of_kind))));
      let ty =
        match binds.Ty.kind with
        | Ty.Type_kind -> Ty.Concept Ty.Type_value
        | Ty.Number_kind -> Ty.Concept Ty.Integer_lit
      in
      let ty =
        match mode with N.Mode.Plain -> ty | N.Mode.Roaming -> Ty.Roaming ty | N.Mode.Reference -> Ty.Reference ty
      in
      S.param ~binds name ty
  | None -> value_param env intro ~span:p.N.Param.span ~name (Type_decls.param_type env sc p.N.Param.type_)

let ret env sc (r : N.Ret_type.t) = Type_decls.ret_type_of env sc r

(* A verb's parameters, and a field constructor's entries, which are
   parameters of its body too: one list in the signature's [scope], so
   each names a distinct identifier, and none reuses a type or number
   parameter of the signature or a package member or imported name of the
   verb's file (lexical.md §4.5). [names] are the parameters'
   identifiers. An explicit `T Type` parameter introduces its type
   parameter, which [introduce] has declared already. *)
let declare_params env (scope : unit Scope.t) (intro : Introductions.bound) (names : N.Name.t list) =
  let scope = Scope.push ~kind:Scope.List scope in
  List.iter
    (fun (n : N.Name.t) ->
      let introduces = Introductions.exempt intro.Introductions.scan n.N.Name.text in
      Scope.declare env scope ~introduces ~what:"parameter" n ())
    names

(* Where each parameter of `main`, a function, was written, by name. *)
let main_param_spans (d : decl) =
  match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Func { params; _ }; _ } ->
      List.map (fun (p : N.Param.t) -> (p.N.Param.name.N.Name.text, p.N.Param.span)) params
  (* Default: `main` is a function, so no other declaration has its parameters. *)
  | _ -> []

let param_names (params : N.Param.t list) = List.map (fun (p : N.Param.t) -> p.N.Param.name) params

let type_key (t : Ty.t) =
  match t with
  | Ty.Named (tid, _) -> Some (Declared_type tid)
  | Ty.Intrinsic { namespace; name; _ } -> Some (Intrinsic_type (namespace, name))
  | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> None

(* The type a constructor builds, in the form that keys its overload set: the
   defining package and the type name, without the arguments, which mention
   each declaration's own parameter identifiers. *)
let type_head (t : Ty.t) =
  match t with
  | Ty.Named (tid, _) -> tid.Ty.package ^ "$" ^ tid.Ty.name
  | Ty.Intrinsic { namespace; name; _ } -> "@" ^ namespace ^ "$" ^ name
  (* Default: only named and intrinsic types have a package-qualified spelling; any other type, a
     new one included, is spelled as [Ty.to_string] spells it. *)
  | t -> Ty.to_string t

let type_name (t : Ty.t) =
  match t with
  | Ty.Named (tid, _) -> tid.Ty.name
  (* Default: only a named type is written by its bare name; any other type, a new one included, is
     written as [Ty.to_string] writes it. *)
  | t -> Ty.to_string t

(* The home of a type, for the rules that need one: the package that
   declared the type, or the namespace that supplies it (functions.md §6.1).
   A type parameter has no home, since it stands for types from anywhere. *)
let rec home (t : Ty.t) : S.home option =
  match t with
  | Ty.Named (tid, _) -> Some (S.Package tid.Ty.package)
  | Ty.Intrinsic { namespace; _ } -> Some (S.Namespace namespace)
  | Ty.Concept _ -> Some (S.Namespace "concepts")
  | Ty.Reference t | Ty.Roaming t -> home t
  | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> None

(* The identifiers a verb writes where a number goes, in its signature or in any
   type its body writes: a local `a Array[Int, n]` makes the body's types
   depend on `n` as surely as the signature's would. *)
let verb_number_refs (v : N.Verb_decl.t) =
  let params ps = List.concat_map (fun (p : N.Param.t) -> param_type_number_refs p.N.Param.type_) ps in
  let body b = List.concat_map number_refs (Sst.Walk.type_exprs_of_block b) in
  match v.N.Verb_decl.node with
  | N.Verb_decl.Func { params = ps; ret_type; body = b; _ }
  | N.Verb_decl.Op { params = ps; ret_type; body = b; _ }
  | N.Verb_decl.Flip { params = ps; ret_type; body = b } ->
      params ps @ ret_number_refs ret_type @ body b
  | N.Verb_decl.Meth { this_type; params = ps; ret_type; body = b; _ } ->
      number_refs this_type @ params ps @ ret_number_refs ret_type @ body b
  | N.Verb_decl.Subscript { this_type; params = ps; value } ->
      number_refs this_type @ params ps
      @ List.concat_map number_refs (Sst.Walk.type_exprs_of_expr value)
  | N.Verb_decl.Constructor { type_; params = cps; body = b; _ } -> (
      number_refs type_ @ body b
      @
      match cps.N.Constructor_params.node with
      | N.Constructor_params.Positional ps -> params ps
      | N.Constructor_params.Fields fs ->
          List.concat_map
            (fun (f : N.Constructor_field.t) -> param_type_number_refs f.N.Constructor_field.type_)
            fs)

(* ---------------------------------------------------------------------- *)
(* Number parameters passed on                                            *)
(* ---------------------------------------------------------------------- *)

(* A verb's `@concepts$Int` parameter is a number parameter when the verb
   writes it where a number goes. A type is one such place, and
   [verb_number_refs] finds those. The other place is an argument to another
   verb's number parameter -- `outer(n @concepts$Int) => measured(values, n)`
   with `measured`'s `n` a number parameter -- and whether the callee's
   parameter is a number parameter depends in turn on the callee's own body.
   So the result is a fixed point over every verb of the build: start from
   the number parameters the types show, promote a parameter whenever a call
   hands it to a number parameter, and repeat until nothing changes. The set
   only grows, and there are finitely many parameters, so the iteration ends,
   cycles of calls included.

   A call is matched here the way pass 5 will look it up, by name and arity,
   before any overload is resolved: a parameter is promoted when some
   candidate takes it as a number. Resolution then picks one candidate, and
   if that candidate is not one the promotion anticipated, the only cost is a
   generic parameter where an ordinary one would have done. *)


let numbers_of (tables : verbs) (d : decl) v =
  let own =
    match Hashtbl.find_opt tables.own_numbers d.id with
    | Some r -> r
    | None ->
        let r = verb_number_refs v in
        Hashtbl.replace tables.own_numbers d.id r;
        r
  in
  own @ Option.value ~default:[] (Hashtbl.find_opt tables.promoted d.id)

(* A verb's parameters in the order a call passes them -- a method's and a
   subscript's subject first -- each as the identifier of an `@concepts$Int`
   parameter, or [None] for any other parameter. *)
let positions (v : N.Verb_decl.t) =
  let of_param (p : N.Param.t) =
    match p.N.Param.type_.N.Param_type.node with
    | N.Param_type.Concrete t when Introductions.is_integer_concept_type t -> Some p.N.Param.name.N.Name.text
    | _ -> None
  in
  match v.N.Verb_decl.node with
  | N.Verb_decl.Func { params; _ } | N.Verb_decl.Op { params; _ } | N.Verb_decl.Flip { params; _ } ->
      List.map of_param params
  | N.Verb_decl.Meth { params; _ } | N.Verb_decl.Subscript { params; _ } -> None :: List.map of_param params
  | N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Positional ps; _ }; _ } ->
      List.map of_param ps
  | N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields _; _ }; _ } -> []

let body_calls (v : N.Verb_decl.t) =
  match v.N.Verb_decl.node with
  | N.Verb_decl.Func { body; _ }
  | N.Verb_decl.Meth { body; _ }
  | N.Verb_decl.Op { body; _ }
  | N.Verb_decl.Flip { body; _ }
  | N.Verb_decl.Constructor { body; _ } ->
      Sst.Walk.calls_of_block body
  | N.Verb_decl.Subscript { value; _ } -> Sst.Walk.calls_of_expr value

(* The calls a field constructor's defaults write. *)
let default_calls (v : N.Verb_decl.t) =
  match v.N.Verb_decl.node with
  | N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields fs; _ }; _ } ->
      List.concat_map
        (fun (f : N.Constructor_field.t) -> Option.fold ~none:[] ~some:Sst.Walk.calls_of_expr f.N.Constructor_field.default)
        fs
  (* Default: no other verb has defaults. *)
  | _ -> []

let all_verbs env () =
  Names.fold_decls (fun _ (d : decl) acc -> match d.kind with Verb v -> (d, v) :: acc | _ -> acc) (Env.names env) []

(* The methods by name and the constructors by the type they build and the
   member they name, each found once, so a call looks its candidates up
   rather than scanning every verb of the build. *)
type index = {
  methods : (string, decl * N.Verb_decl.t) Hashtbl.t;
  constructors : (int * string option, decl * N.Verb_decl.t) Hashtbl.t;
}

let member_text (m : N.Name.t option) = Option.map (fun (m : N.Name.t) -> m.N.Name.text) m

let index env verbs =
  let methods = Hashtbl.create 64 and constructors = Hashtbl.create 64 in
  List.iter
    (fun (((x : decl), (v : N.Verb_decl.t)) as verb) ->
      match v.N.Verb_decl.node with
      | N.Verb_decl.Meth { name; _ } -> Hashtbl.add methods name.N.Name.text verb
      | N.Verb_decl.Constructor
          { type_ = { N.Type_expr.node = N.Type_expr.Path { name = n; _ }; _ }; member = m; _ } -> (
          match Type_decls.resolve_head env (Type_decls.scope x.file) n with
          | Type_decls.Declared t -> Hashtbl.add constructors (t.id, member_text m) verb
          | _ -> ())
      | _ -> ())
    (List.rev verbs);
  { methods; constructors }

(* The verbs a call could reach, by name, and the arguments the call passes
   them. *)
let call_targets env index (d : decl) (c : N.Verb_call.t) =
  let functions ds = List.filter_map (fun (x : decl) -> match x.kind with Verb v when is_function x -> Some (x, v) | _ -> None) ds in
  match c.N.Verb_call.node with
  | N.Verb_call.Call
      { callee = { N.Expr.node = N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident id; _ }; _ }; args; form; _ } -> (
      match form with
      | N.Call_form.Function -> (functions (lookup_values env d.file id.N.Name.text), args)
      | N.Call_form.Method _ -> (Hashtbl.find_all index.methods id.N.Name.text, args))
  | N.Verb_call.Call
      {
        callee = { N.Expr.node = N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Qualified { package; args = written; ident }; _ }; _ };
        args;
        _;
      } -> (
      match Package_instances.qualified env d.file package written ident.N.Name.text ~members:(package_values env) with
      | Ok (_, _, reachable) -> (functions reachable, args)
      | Error _ -> ([], args))
  | N.Verb_call.Constructor
      { name; args = { N.Constructor_args.node = N.Constructor_args.Positional args; _ }; _ } -> (
      match Type_decls.resolve_head env (Type_decls.scope d.file) name.N.Constructor_name.type_ with
      | Type_decls.Declared built ->
          (Hashtbl.find_all index.constructors (built.id, member_text name.N.Constructor_name.member), args)
      | _ -> ([], args))
  | _ -> ([], [])

let bare_name (a : N.Call_arg.t) =
  match a.N.Call_arg.node with
  | N.Call_arg.Value { N.Expr.node = N.Expr.NameExpr { N.Name_expr.node = N.Name_expr.Ident id; _ }; _ } ->
      Some id.N.Name.text
  | _ -> None

let takes_number_at tables (d, v) arity i =
  let ps = positions v in
  List.length ps = arity
  && match List.nth_opt ps i with Some (Some name) -> List.mem name (numbers_of tables d v) | _ -> false

let promote env tables =
  (* Identifiers are looked up here ahead of pass 5, which looks them up
     again, reports any problem with them and records their uses; this pass
     runs quietly, so it reports and records nothing. *)
  Env.quietly env @@ fun env ->
  let verbs = all_verbs env () in
  let index = index env verbs in
  let calls = Hashtbl.create 64 in
  List.iter (fun ((d : decl), v) -> Hashtbl.replace calls d.id (List.map (call_targets env index d) (body_calls v))) verbs;
  let changed = ref true in
  (* Argument [i] of a call in [d]'s body promotes [d]'s parameter when it
     passes that parameter bare where a callee takes a number. *)
  let promote_argument (d : decl) ordinary (targets, args) i a =
    match bare_name a with
    | Some n
      when List.mem n ordinary
           && List.exists (fun t -> takes_number_at tables t (List.length args) i) targets ->
        (* [ordinary] holds this round's ordinary parameters; an earlier
           call in the same body may already have promoted [n]. *)
        let before = Option.value ~default:[] (Hashtbl.find_opt tables.promoted d.id) in
        if not (List.mem n before) then begin
          Hashtbl.replace tables.promoted d.id (before @ [ n ]);
          changed := true
        end
    | _ -> ()
  in
  let promote_verb ((d : decl), v) =
    let ordinary =
      List.filter_map Fun.id (positions v)
      |> List.filter (fun n -> not (List.mem n (numbers_of tables d v)))
    in
    if ordinary <> [] then
      List.iter
        (fun ((_, args) as call) -> List.iteri (promote_argument d ordinary call) args)
        (Hashtbl.find calls d.id)
  in
  while !changed do
    changed := false;
    List.iter promote_verb verbs
  done

let build ?(kinds = []) env tables (d : decl) (v : N.Verb_decl.t) : S.t option =
  let signature_scope = signature_scope ~kinds in
  let scope = Scope.create d.file in
  let intro = introduce env scope (Introductions.of_verb ~numbers:(numbers_of tables d v) v) in
  (* A result and an abort type are storage (syntax.md §2.8), and the
     signature keeps the type [Type_decls.storage] hands back, so a
     call of a verb whose result was rejected draws no second diagnostic.
     A result may be a roaming owner (syntax.md §2.3). *)
  let make ?(is_mut = false) ?(abort = None) ~kind ~name params ret_ty =
    let stored what = Type_decls.storage env ~roaming:true ~of_:name d.span (Type_decls.Stored what) in
    Some
      {
        S.owner = S.Declared d.id;
        name;
        home = S.Package d.package;
        kind;
        generics = List.map snd intro.Introductions.params;
        params;
        ret = (match kind with S.Subscript -> ret_ty | _ -> stored "a result" ret_ty);
        abort = Option.map (stored "an abort type") abort;
        is_mut;
      }
  in
  match v.N.Verb_decl.node with
  | N.Verb_decl.Func { name; params; ret_type; _ } ->
      declare_params env scope intro (param_names params);
      let sc = signature_scope d intro in
      let r, abort = ret env sc ret_type in
      make ~abort ~kind:S.Function ~name:name.N.Name.text (List.map (param env sc intro) params) r
  | N.Verb_decl.Meth { name; this_type; params; ret_type; is_mut; _ } ->
      declare_params env scope intro (param_names params);
      let sc = signature_scope d intro in
      let this_ = value_param env intro ~span:this_type.N.Type_expr.span ~name:"this" (Type_decls.resolve env sc this_type) in
      let r, abort = ret env sc ret_type in
      make ~is_mut ~abort ~kind:S.Method ~name:name.N.Name.text
        (this_ :: List.map (param env sc intro) params)
        r
  | N.Verb_decl.Op { op; params; ret_type; _ } ->
      declare_params env scope intro (param_names params);
      let token = Intrinsics.operator_token op.N.Operator.node in
      if List.length params <> 2 then begin
        error env d.span
          (Printf.sprintf "the operator %s takes two operands, and %d are declared"
             (quote token) (List.length params));
        None
      end
      else
        let sc = signature_scope d intro in
        let r, abort = ret env sc ret_type in
        make ~abort ~kind:S.Operator ~name:token (List.map (param env sc intro) params) r
  | N.Verb_decl.Flip { params; ret_type; _ } ->
      declare_params env scope intro (param_names params);
      if List.length params <> 1 then begin
        error env d.span
          (Printf.sprintf "the operator `~` takes one operand, and %d are declared"
             (List.length params));
        None
      end
      else
        let sc = signature_scope d intro in
        let r, abort = ret env sc ret_type in
        make ~abort ~kind:S.Flip ~name:"~" (List.map (param env sc intro) params) r
  | N.Verb_decl.Constructor { type_; member; params; is_implicit; returns; _ } -> (
      let fields = match params.N.Constructor_params.node with N.Constructor_params.Fields _ -> true | _ -> false in
      (match params.N.Constructor_params.node with
      | N.Constructor_params.Positional ps ->
          declare_params env scope intro (param_names ps)
      | N.Constructor_params.Fields fs ->
          declare_params env scope intro
            (List.map (fun (f : N.Constructor_field.t) -> f.N.Constructor_field.name) fs));
      let sc = signature_scope d intro in
      let built = Type_decls.resolve env sc type_ in
      let member = Option.map (fun (m : N.Name.t) -> m.N.Name.text) member in
      let ps =
        match params.N.Constructor_params.node with
        | N.Constructor_params.Positional ps -> List.map (param env sc intro) ps
        | N.Constructor_params.Fields fs ->
            List.map
              (fun (f : N.Constructor_field.t) ->
                value_param env intro ~span:f.N.Constructor_field.span ~name:f.N.Constructor_field.name.N.Name.text
                  ~has_default:(Option.is_some f.N.Constructor_field.default)
                  (Type_decls.param_type env sc f.N.Constructor_field.type_))
              fs
      in
      match built with
      | Ty.Named _ | Ty.Intrinsic _ ->
          let name =
            type_name built ^ match member with Some m -> "." ^ m | None -> ""
          in
          (match returns with
          | None -> make ~kind:(S.Constructor { implicit = is_implicit; member; fields; associated = None }) ~name ps built
          (* An associated function that writes a return type returns it,
             and is found under the type it is declared on (types.md §3.4). *)
          | Some r ->
              let r, abort = ret env sc r in
              make ~abort ~kind:(S.Constructor { implicit = false; member; fields; associated = Some built }) ~name ps r)
      | Ty.Error -> None
      (* A requirement's constructor builds the type that satisfies the kind of the requirement
         (generics.md §3.11). *)
      | Ty.Param p when kinds <> [] ->
          let name = p.Ty.name ^ match member with Some m -> "." ^ m | None -> "" in
          (match returns with
          | None -> make ~kind:(S.Constructor { implicit = is_implicit; member; fields; associated = None }) ~name ps built
          | Some r ->
              let r, abort = ret env sc r in
              make ~abort ~kind:(S.Constructor { implicit = false; member; fields; associated = Some built }) ~name ps r)
      (* Default: any other built type, a new one included, is not a type a constructor can build,
         and is reported. *)
      | other ->
          error env type_.N.Type_expr.span
            (Printf.sprintf "a constructor is named after the type it builds, and %s is not one"
               (quote (Ty.to_string other)));
          None)
  | N.Verb_decl.Subscript { this_type; params; _ } ->
      declare_params env scope intro (param_names params);
      let sc = signature_scope d intro in
      let this_ = value_param env intro ~span:this_type.N.Type_expr.span ~name:"this" (Type_decls.resolve env sc this_type) in
      (* A subscript's result is "inferred from the projected place"
         (functions.md §2.9), which pass 5 types; [Subscripts] fills the result
         in. *)
      make ~kind:S.Subscript ~name:"[]" (this_ :: List.map (param env sc intro) params) Ty.Error

(* ---------------------------------------------------------------------- *)
(* Checks                                                                 *)
(* ---------------------------------------------------------------------- *)

let params_key erase (s : S.t) = Ty.canonical (List.map (fun (p : S.param) -> erase p.ty) s.params)

(* functions.md §4.1: one overload set, no two members with the same ordered
   parameter types, and none that differ only in a passing mode, a literal
   parameter's element mode included, or in the `mut` of a function-type
   parameter. A signature with a rejected parameter type, which
   [Type_decls.storage] replaced by [Ty.Error], takes no part: its error
   was reported, and its parameter types are unknown. *)
(* Whether two generic overloads introduce, at the same position, type
   parameters of kinds that no type satisfies both: one within `Type`, the
   other within `#Type`. Every type falls on one side, so at most one of
   them is viable at any call, and they are different overloads
   (functions.md §4.1). The two are compared only when their parameter
   types have the same structure ([params_key]), so walking both together
   pairs each parameter with the parameter at the same position. *)
let opposite_sides (a : S.t) (b : S.t) =
  let rec paired (x : Ty.t) (y : Ty.t) =
    match (Ty.strip_mode x, Ty.strip_mode y) with
    | Ty.Param p, Ty.Param q -> [ (p, q) ]
    (* Default: any other pair, a new type included, pairs the parameters
       its components hold, compared without their modes as [params_key]
       compares them. *)
    | _ -> (
        match Ty.zip (Ty.strip_mode x) (Ty.strip_mode y) with
        | Some (parts, _) -> List.concat_map (fun (x, y) -> paired x y) parts
        | None -> [])
  in
  let slot (p : S.param) (q : S.param) =
    match (p.S.binds, q.S.binds) with
    | Some g, Some h -> [ (g, h) ]
    (* Default: a value parameter's type pairs what it holds. *)
    | _ -> paired p.S.ty q.S.ty
  in
  let opposite ((p : Ty.param), (q : Ty.param)) =
    (Ty.within_value p.Ty.of_kind && Ty.within_reference q.Ty.of_kind)
    || (Ty.within_reference p.Ty.of_kind && Ty.within_value q.Ty.of_kind)
  in
  List.compare_lengths a.S.params b.S.params = 0
  && List.exists opposite (List.concat (List.map2 slot a.S.params b.S.params))

let check_overload_set env what (sigs : (decl * S.t) list) =
  let sigs = List.filter (fun (_, (s : S.t)) -> not (List.exists (fun (p : S.param) -> Ty.contains_error p.ty) s.params)) sigs in
  let passing t =
    match t with
    (* An explicit `^T` or `&T` type parameter keeps its mark: a call names
       the `^` or `&` type in the open, so `T`, `^T` and `&T` overloads
       differ (functions.md §4.1). *)
    | Ty.Reference (Ty.Concept Ty.Type_value) | Ty.Roaming (Ty.Concept Ty.Type_value) -> t
    (* Default: every other parameter, a new type included, is compared without its mode below. *)
    | _ ->
    match Ty.strip_mode t with
    | Ty.Concept (Ty.Array_lit _) as t -> Entries.map_ty Nodes.Part.Elements Ty.strip_mode t
    (* A map literal of owners matches `&V` values too (generics.md §8.7). *)
    | Ty.Concept (Ty.Map_lit _) as t -> Entries.map_ty Nodes.Part.Values Ty.strip_mode t
    (* Default: only an array literal's elements and a map literal's values are passed without
       their mode; any other type, a new one included, is passed as written. *)
    | t -> t
  in
  let modes t = Ty.without_mut (passing t) in
  let rec go seen = function
    | [] -> ()
    | ((d : decl), s) :: rest ->
        (match
           List.find_opt (fun (_, t) -> params_key modes t = params_key modes s && not (opposite_sides t s)) seen
         with
        | Some ((first : decl), t) ->
            if params_key passing t <> params_key passing s then
              error env d.span
                (Printf.sprintf
                   "illegal overload set: this %s differs from the one at %s only by \
                    `mut` on a function-type parameter, and a function value that does not \
                    declare `mut` would match both; rename one declaration or choose a \
                    single signature"
                   what (where first.span))
            else if params_key Fun.id t <> params_key Fun.id s then
              error env d.span
                (Printf.sprintf
                   "illegal overload set: this %s differs from the one at %s only by \
                    the passing mode on a parameter; rename one declaration or choose \
                    a single signature"
                   what (where first.span))
            else
              error env d.span
                (Printf.sprintf
                   "this %s takes the same parameter types as the one at %s, so no call \
                    could tell them apart; parameter names, `this`, `mut` and the return \
                    type do not distinguish overloads"
                   what (where first.span))
        | None -> ());
        go (seen @ [ (d, s) ]) rest
  in
  go [] sigs

let group_by key items =
  let table = Hashtbl.create 16 in
  let order = ref [] in
  List.iter
    (fun item ->
      let k = key item in
      if not (Hashtbl.mem table k) then order := k :: !order;
      Hashtbl.add table k item)
    items;
  List.rev_map (fun k -> List.rev (Hashtbl.find_all table k)) !order

(* operators.md §2.2: an operator must be declared in the home package of one
   of its operands' types, whether that package is `core` or any other. *)
let check_operator_home env (d : decl) (s : S.t) =
  let homes = List.filter_map (fun (p : S.param) -> home p.ty) s.params in
  if not (List.mem (S.Package d.package) homes) then
    let operands = String.concat " and " (List.map (fun (p : S.param) -> quote (Ty.to_string p.ty)) s.params) in
    error env d.span
      (Printf.sprintf
         "the operator %s on %s may be declared only in the home package of an \
          operand type, and %s is not one"
         (quote s.name) operands (quote d.package))

(* The home packages a call to the constructor or associated function [s]
   searches (types.md §3.11): that of the type it belongs to, and those of
   its parameters' types. An explicit `T Type` or `n @concepts$Int` slot takes
   a type or a number, which has no home package. *)
let constructor_homes (s : S.t) =
  let valued = List.filter (fun (p : S.param) -> Option.is_none p.S.binds) s.S.params in
  List.filter_map home (S.belongs_to s :: List.map (fun (p : S.param) -> p.S.ty) valued)

(* types.md §3.11, §4.5: a constructor, positional or with fields, and an
   associated function are declared in one of those home packages. A
   parameter whose type did not resolve was reported, and may have been the
   parameter that makes the declaration legal. *)
let check_constructor_home env (d : decl) (s : S.t) =
  let failed = List.exists (fun (p : S.param) -> Ty.contains_failure p.S.ty) s.S.params in
  match s.S.kind with
  | S.Constructor { associated; fields; _ } when (not failed) && not (List.mem (S.Package d.package) (constructor_homes s)) ->
      let parameters =
        match s.S.params with
        | [] -> "takes no parameter"
        | ps ->
            Printf.sprintf "takes %s" (String.concat " and " (List.map (fun (p : S.param) -> quote (Ty.to_string p.S.ty)) ps))
      in
      error env d.span
        (Cite.spec "types.md" [ "3.11" ] @@ Printf.sprintf
           "%s %s may be declared only in the home package of %s or of one of its parameters' types; it %s, \
            and %s is the home of none of them"
           (if Option.is_some associated then "the associated function"
            else if fields then "the field constructor"
            else "the constructor")
           (quote s.S.name)
           (quote (type_name (S.belongs_to s)))
           parameters (quote d.package))
  (* Default: any other verb follows the rule of its own form. *)
  | _ -> ()

let check_implicit_source env (d : decl) source_ty =
  match source_ty with
  | Ty.Reference _ ->
      error env d.span
        "the source of an implicit constructor cannot be an `&`; it must be a value type or a \
         concept type"
  | Ty.Concept _ | Ty.Param _ | Ty.Error -> ()
  | (Ty.Named _ | Ty.Intrinsic _ | Ty.Roaming _ | Ty.Verb _ | Ty.Veiled _) as t ->
      if Type_decls.is_reference env t then
        error env d.span
          (Printf.sprintf
             "the source of an implicit constructor must be a value type or a concept type, and %s \
              is a reference type"
             (quote (Ty.to_string t)))

(* types.md §4.1, §4.4, §4.5. *)
let check_implicit env (d : decl) (s : S.t) =
  match s.kind with
  | S.Constructor { implicit = true; member; fields } -> (
      if Option.is_some member then
        error env d.span
          "a named constructor cannot be `implicit`: an implicit constructor is the \
           anonymous conversion a coercion site inserts, and a name has nothing to \
           insert"
      else if fields then
        error env d.span "an implicit constructor takes one positional parameter, not a field list"
      else
        match s.params with
        | [ source ] -> check_implicit_source env d source.ty
        | params ->
            error env d.span
              (Printf.sprintf "an implicit constructor takes exactly one parameter, and %d are declared"
                 (List.length params)))
  | _ -> ()

(* Every mould declares constructors (types.md §3.1), with two limits that
   come from the mould. A named constructor, and an associated function that
   writes a return type, share the `Type.name` spelling with an enum member
   and a variant case, so their names differ from each of them, in whichever
   package they are declared (types.md §3.4, §3.11). An enum or a variant has
   no fields, so its constructors are positional, never the field-header form
   (types.md §3.3). *)
let check_constructor_target env (d : decl) (s : S.t) =
  match (s.kind, S.belongs_to s) with
  | S.Constructor { member; fields; associated; _ }, Ty.Named (tid, _) -> (
      let definition =
        match Type_decls.type_info_of_id env tid with Some { definition; _ } -> definition | None -> None
      in
      let clash m what =
        error env d.span
          (Printf.sprintf
             "%s is %s of %s, and naming it already builds one; %s takes a \
              name that no member or case of its type has"
             (quote m) what (quote tid.Ty.name)
             (if Option.is_some associated then "an associated function" else "a named constructor"))
      in
      (match (definition, member) with
      | Some (Variant cases), Some m when List.mem_assoc m cases -> clash m "a case"
      | Some (Enum members), Some m when List.mem m members -> clash m "a member"
      | _ -> ());
      match definition with
      | Some ((Variant _ | Enum _) as mould) when fields && Option.is_none associated ->
          error env d.span
            (Printf.sprintf
               "%s is %s, which has no fields, so its constructors take positional parameters, \
                not a field list"
               (quote tid.Ty.name)
               (match mould with Enum _ -> "an enum" | _ -> "a variant"))
      | _ -> ())
  (* Default: only a constructor of a named type has a mould to check against; any other signature,
     a new type included, has nothing to clash with. *)
  | _ -> ()

(* memory.md §2.9: the subject is always a borrow, so no marker is written
   on it, and a reference-typed result is written `^T` or `&T`. A
   constructor's result is the value it builds, which is fresh, and a
   subscript's result is the place it projects, so neither result is a
   return. *)
let check_modes env (d : decl) (s : S.t) =
  (match (s.kind, s.params) with
  | (S.Method | S.Subscript), { S.ty = (Ty.Reference _ | Ty.Roaming _) as t; _ } :: _ ->
      error env d.span
        (Printf.sprintf
           "the subject is written %s, and it is always a borrow of the object the method is \
            called on, so neither `^` nor `&` is written on `this`"
           (quote (Ty.to_string t)))
  (* Default: only a method or subscript subject written with a mode is reported; any other subject
     type, a new one included, is accepted. *)
  | _ -> ());
  List.iter (fun (p : S.param) -> Type_decls.check_function_types env d.span p.S.ty) s.params;
  match s.kind with
  | S.Constructor { associated = None; _ } | S.Subscript -> ()
  | _ ->
      Type_decls.check_result env d.span
        (Printf.sprintf "%s returns" (quote s.name)) s.ret;
      Option.iter
        (Type_decls.check_result env d.span (Printf.sprintf "%s aborts with" (quote s.name)))
        s.abort;
      Type_decls.check_function_types env d.span s.ret;
      Option.iter (Type_decls.check_function_types env d.span) s.abort

(* Every member of the enum has exactly one entry. *)
let check_enum_entries env (d : decl) (tid : Ty.type_id) members entries =
  let seen = Hashtbl.create 8 in
  let entry ((m : N.Name.t), _) =
    if not (List.mem m.N.Name.text members) then
      error env m.N.Name.span
        (Messages.no_member ~owner:tid.Ty.name m.N.Name.text)
    else if Hashtbl.mem seen m.N.Name.text then
      error env m.N.Name.span
        (Printf.sprintf "the member %s already has an entry" (quote m.N.Name.text))
    else Hashtbl.add seen m.N.Name.text ()
  in
  List.iter entry entries;
  let missing = List.filter (fun m -> not (Hashtbl.mem seen m)) members in
  if missing <> [] then
    error env d.span
      (Printf.sprintf "an enum map covers every member, and this one has no entry for %s"
         (String.concat ", " (List.map quote missing)))

(* One package gives an enum at most one map with a given name. *)
let add_enum_map env (tables : verbs) (d : decl) (tid : Ty.type_id) (property : N.Name.t) ty =
  let key = (tid, property.N.Name.text) in
  let existing = Option.value ~default:[] (Hashtbl.find_opt tables.enum_maps key) in
  (match List.find_opt (fun m -> m.map_decl.package = d.package) existing with
  | Some first ->
      error env property.N.Name.span
        (Printf.sprintf "%s already has a map %s, at %s" (quote tid.Ty.name)
           (quote property.N.Name.text) (where first.map_decl.span))
  | None -> ());
  Hashtbl.replace tables.enum_maps key (existing @ [ { map_decl = d; map_enum = tid; map_ty = ty } ])

let enum_map env (tables : verbs) (d : decl) =
  match d.kind with
  | Enum_map { enum; property; type_; entries } -> (
      let sc = Type_decls.scope d.file in
      let enum_ty = Type_decls.resolve env sc enum in
      let ty = Type_decls.storage env type_.N.Type_expr.span (Type_decls.Stored "the type of an enum map") (Type_decls.resolve env sc type_) in
      Hashtbl.replace tables.constant_types d.id ty;
      let not_enum t =
        error env enum.N.Type_expr.span
          (Printf.sprintf "an enum map ranges over an enum, and %s is not one" (quote (Ty.to_string t)))
      in
      match enum_ty with
      | Ty.Error -> ()
      | Ty.Named (tid, _) -> (
          match Type_decls.type_info_of_id env tid with
          | Some { definition = Some (Enum members); _ } ->
              check_enum_entries env d tid members entries;
              add_enum_map env tables d tid property ty
          | _ -> not_enum enum_ty)
      (* Default: any other range type, a new one included, is not an enum, and is reported. *)
      | other -> not_enum other)
  | _ -> ()

(* Files a built signature in the table for its kind of verb, where a call
   looks for it. *)
let register (tables : verbs) v (s : S.t) =
  match s.kind with
  | S.Method -> Hashtbl.add tables.methods s.name s
  | S.Operator -> (
      match v.N.Verb_decl.node with
      | N.Verb_decl.Op { op; _ } -> Hashtbl.add tables.operators op.N.Operator.node s
      | _ -> ())
  | S.Flip -> tables.flips := !(tables.flips) @ [ s ]
  | S.Subscript -> tables.subscripts := !(tables.subscripts) @ [ s ]
  | S.Constructor _ -> (
      match type_key (S.belongs_to s) with Some key -> Hashtbl.add tables.constructors key s | None -> ())
  | S.Function | S.Associated_constant _ | S.Associated_alias _ -> ()

(* ---------------------------------------------------------------------- *)
(* Requirements                                                           *)
(* ---------------------------------------------------------------------- *)

(* Each kind of those [d]'s package declares, each with the type parameter that
   stands, in a requirement, for the type satisfying it. *)
let package_kinds env (d : decl) =
  List.filter_map
    (fun (k : decl) ->
      match k.kind with
      | Kind_decl { name; value } ->
          let inner =
            Env.quietly env (fun env ->
                Type_decls.kind_expr ~visiting:[ k.id ] env (Type_decls.scope_of k.file) value)
          in
          let tid = { Ty.package = k.package; name = name.N.Name.text } in
          let self = Env.fresh_param env ~name:name.N.Name.text ~kind:Ty.Type_kind ~of_kind:(Ty.Declared_kind (tid, inner)) in
          Uses.stands_for_kind (Env.uses env) self k.id;
          Some (tid, self)
      (* Default: every other declaration declares no kind. *)
      | Type_decl _ | Constant _ | Constant_requirement _ | Alias_requirement _ | Verb _ | Enum_map _ -> None)
    (package env d.package).decls

(* A declaration without a body is a requirement of the one kind of its
   package that it writes where a type stands (generics.md §3.11), which
   [Requirements] matches each type against. It names no other kind as a
   type, and may introduce type and number parameters as any verb does,
   which a match introduces too. *)
let requirement env (tables : verbs) ~required (d : decl) (v : N.Verb_decl.t) =
  let kinds = package_kinds env d in
  let bound = List.map (fun ((tid : Ty.type_id), self) -> (tid.Ty.name, Ty.Type (Ty.Param self))) kinds in
  let cite = Cite.spec "generics.md" [ "3.11" ] in
  match v.N.Verb_decl.node with
  | N.Verb_decl.Subscript _ ->
      error env d.span (cite "a subscript has no requirement form: its result is the place its body projects, and a requirement has no body")
  (* Default: every other verb, a new form included, may be a requirement. *)
  | _ -> (
      match build ~kinds:bound env tables d v with
      | None -> ()
      (* No requirement form is `implicit`: a body converts to a type
         parameter only by calling a required constructor by name. *)
      | Some s when S.is_implicit s ->
          error env d.span
            (Cite.specs
               [ ("syntax.md", [ "1.6" ]); ("generics.md", [ "3.8" ]) ]
               "a kind requires no `implicit` constructor: a requirement is a type's own declaration form with no \
                body, and a generic body calls a required constructor by name, as `T(...)`; drop `implicit` to \
                require a constructor")
      | Some s -> (
          let mentions (self : Ty.param) =
            List.exists
              (Ty.exists (function
                 | Ty.Param p -> p.Ty.id = self.Ty.id
                 (* Default: any other type, a new one included, is not [self]. *)
                 | _ -> false))
              (s.S.ret :: Option.to_list s.S.abort
              @ List.map (fun (p : S.param) -> p.S.ty) s.S.params
              @ match s.S.kind with S.Constructor { associated = Some t; _ } -> [ t ] | _ -> [])
          in
          match List.filter (fun (_, self) -> mentions self) kinds with
          | [ (tid, self) ] ->
              Hashtbl.add tables.requirements tid { self; signature = s; span = d.span };
              required := (tid, (d, s)) :: !required
          | [] ->
              error env d.span
                (cite "a declaration without a body is a kind's requirement, and writes the name of a kind of its \
                       package where a type stands; this one names none, so it needs a body")
          | several ->
              error env d.span
                (cite @@ Printf.sprintf
                   "a requirement names one kind as a type, and this one names %s; it introduces a parameter \
                    of another kind, as `x T Other` does, or reaches one type of it through an associated alias"
                   (String.concat " and " (List.map (fun ((tid : Ty.type_id), _) -> quote tid.Ty.name) several)))))

(* An associated constant's owner: a type, never an alias, declared in the
   constant's own package (types.md §3.4). *)
let constant_owner env (d : decl) (owner : N.Name.t) =
  match package_types env d.package owner.N.Name.text with
  | [ { kind = Type_decl { alias = false; _ }; id; _ } ] ->
      Uses.add (Env.uses env) owner.N.Name.span (Uses.Decl id);
      Some { Ty.package = d.package; name = owner.N.Name.text }
  (* Default: an alias, a kind, or no type of that name, a new declaration included. *)
  | _ ->
      error env owner.N.Name.span
        (Cite.spec "types.md" [ "3.4" ] @@ Printf.sprintf
           "%s is not a type declared in this package, and an associated member is declared in the \
            home package of its type, after the type's own name"
           (quote owner.N.Name.text));
      None

(* `Synth.name String("Synth")`: filed by its type and member, as a
   requirement of one reads it, for [Requirements] to match. *)
let associated_constant env (tables : verbs) (d : decl) (owner : N.Name.t) (type_ : N.Type_expr.t) =
  match constant_owner env d owner with
  | None -> ()
  | Some tid ->
      let member = String.sub (decl_name d) (String.length owner.N.Name.text + 1)
          (String.length (decl_name d) - String.length owner.N.Name.text - 1) in
      let ty = Env.quietly env (fun env -> Type_decls.resolve env (Type_decls.scope_of d.file) type_) in
      let associated = Ty.Named (tid, []) in
      Hashtbl.replace tables.associated_constants (tid, member)
        {
          S.owner = S.Declared d.id;
          name = member;
          home = S.Package d.package;
          kind = S.Associated_constant { member; associated };
          generics = [];
          params = [];
          ret = ty;
          abort = None;
          is_mut = false;
        }

(* `Shooter.name String;`: a requirement of the kind [owner], of this
   package, that the type satisfying it declares the constant (generics.md
   §3.11). *)
let constant_requirement env (tables : verbs) ~required (d : decl) (owner : N.Name.t) (name : N.Name.t) type_ =
  let kinds = package_kinds env d in
  match List.find_opt (fun ((tid : Ty.type_id), _) -> tid.Ty.name = owner.N.Name.text) kinds with
  | None ->
      error env owner.N.Name.span
        (Cite.spec "generics.md" [ "3.11" ] @@ Printf.sprintf
           "%s is not a kind of this package, and a declaration without a value is a requirement of a \
            kind its package declares"
           (quote owner.N.Name.text))
  | Some (tid, self) ->
      Uses.param (Env.uses env) owner.N.Name.span self;
      let bound = List.map (fun ((k : Ty.type_id), p) -> (k.Ty.name, Ty.Type (Ty.Param p))) kinds in
      let ty = Type_decls.resolve env (Type_decls.scope ~params:bound d.file) type_ in
      let member = name.N.Name.text in
      let s =
        {
          S.owner = S.Declared d.id;
          name = member;
          home = S.Package d.package;
          kind = S.Associated_constant { member; associated = Ty.Param self };
          generics = [];
          params = [];
          ret = ty;
          abort = None;
          is_mut = false;
        }
      in
      Hashtbl.add tables.requirements tid { self; signature = s; span = d.span };
      required := (tid, (d, s)) :: !required

(* The alias requirements pass 3 built (Type_decls.build_alias_requirements),
   filed with the other requirements of each `kind` declaration for [Requirements] to match
   each type against (generics.md §3.11). *)
let alias_requirements env (tables : verbs) ~required =
  Hashtbl.iter
    (fun tid (r : alias_requirement) ->
      let d = r.requirement_decl in
      let s =
        {
          S.owner = S.Declared d.id;
          name = r.alias_member;
          home = S.Package d.package;
          kind = S.Associated_alias { member = r.alias_member; associated = Ty.Param r.alias_self; satisfying = r.satisfying };
          generics = [];
          params = [];
          ret = Type_decls.exact_type env r;
          abort = None;
          is_mut = false;
        }
      in
      Hashtbl.add tables.requirements tid { self = r.alias_self; signature = s; span = d.span };
      required := (tid, (d, s)) :: !required)
    (Type_decls.requirements env).Env.alias_requirements

(* A kind that a parameterized package declares is the same in every
   instance (packages.md §2.6), so a requirement of it names nothing that
   differs from one instance to another: a parameter of the package, or a
   type the package declares, which each instance declares anew. *)
let check_same_in_every_instance env ((_ : Ty.type_id), ((d : decl), (s : S.t))) =
  let differs = function
    | Ty.Named (tid, _) when String.equal tid.Ty.package d.package -> Some ("the type " ^ quote tid.Ty.name)
    | Ty.Veiled p when p.Ty.of_package = Some d.package -> Some ("the parameter " ^ quote p.Ty.name)
    (* Default: any other type is the same type in every instance, and so are its components unless one is found. *)
    | _ -> None
  in
  let number = function Ty.Number_param p when p.Ty.of_package = Some d.package -> Some ("the parameter " ^ quote p.Ty.name) | _ -> None in
  let rec found t =
    match differs t with
    | Some what -> Some what
    | None -> (
        match List.find_map number (Ty.numbers t) with Some what -> Some what | None -> List.find_map found (Ty.children t))
  in
  if (package env d.package).params <> [] then
    match List.find_map found ((s.S.ret :: Option.to_list s.S.abort) @ List.map (fun (p : S.param) -> p.S.ty) s.S.params) with
    | Some what ->
        error env d.span
          (Cite.spec "packages.md" [ "2.6" ] @@ Printf.sprintf
             "a kind that a parameterized package declares is the same in every instance of the package, and this \
              requirement of one names %s, which differs from one instance to another"
             what)
    | None -> ()

(* Within one type, an associated constant's name differs from each set of
   associated functions and named constructors, each variant case and each
   enum member (types.md §3.4). A function declared outside the home package
   of the type clashes only with a constant that package can name, and the
   error is at the function, whose package reaches the type (§3.11). *)
let check_constant_names env (tables : verbs) built =
  Hashtbl.iter
    (fun ((tid : Ty.type_id), member) (c : S.t) ->
      let at = match c.S.owner with S.Declared id -> Some (Names.decl (Env.names env) id) | _ -> None in
      let clash what =
        Option.iter
          (fun (d : decl) ->
            error env (Option.value ~default:d.span (name_span d))
              (Cite.spec "types.md" [ "3.4" ] @@ Printf.sprintf
                 "%s is %s of %s, and the name of each associated constant of a type differs from \
                  the names of its other members"
                 (quote member) what (quote tid.Ty.name)))
          at
      in
      let definition =
        match Type_decls.type_info_of_id env tid with Some { definition; _ } -> definition | None -> None
      in
      (match definition with
      | Some (Variant cases) when List.mem_assoc member cases -> clash "a case"
      | Some (Enum members) when List.mem member members -> clash "a member"
      (* Default: any other definition has no member of that name. *)
      | _ -> ());
      let names_member ((_ : decl), (s : S.t)) =
        match s.S.kind with
        | S.Constructor { member = Some m; _ } ->
            m = member
            && (match S.belongs_to s with
               | Ty.Named (r, _) -> r = tid
               (* Default: a verb of any other type is no member of [tid]. *)
               | _ -> false)
        (* Default: a verb of another form names no member of the type. *)
        | _ -> false
      in
      let at_home, elsewhere =
        List.partition (fun ((d : decl), _) -> d.package = tid.Ty.package) (List.filter names_member built)
      in
      if at_home <> [] then clash "a named constructor or associated function";
      if not (is_private member) then
        List.iter
          (fun ((d : decl), _) ->
            error env (Option.value ~default:d.span (name_span d))
              (Cite.spec "types.md" [ "3.11" ] @@ Printf.sprintf
                 "%s is an associated constant of %s, and an associated function declared outside the home \
                  package of a type takes a name that no accessible constant of the type has"
                 (quote member) (quote tid.Ty.name)))
          elsewhere)
    tables.associated_constants

(* What pass 4 reads and writes of the environment (docs/design/semantics.md §3):
   the names and types of passes 1 to 3, its own verbs group through its
   view, and the packages' C interfaces, which [Foreign_decls] checks foreign
   verbs against. *)
type reads =
  [ `Diagnostics
  | `Interfaces
  | `Names
  | `Param_ids
  | `Types
  | `Uses
  | `Verbs ]

(* Fills [tables], which [Semantics.check] has already installed as the
   environment's view of this pass's group. *)
(* The requirement of `@kinds$Equal`, a kind the compiler provides (generics.md
   §3.3): `@primitives$Bool ==(left @kinds$Equal, right @kinds$Equal);`. No declaration
   writes it, so it names none, and [Requirements] lets a match return a
   type that converts to `@primitives$Bool` too. *)
let equal_requirement env (tables : verbs) =
  let self = Env.fresh_param env ~name:Ty.equal_id.Ty.name ~kind:Ty.Type_kind ~of_kind:Ty.equal_kind in
  let operand name = S.param name (Ty.Param self) in
  let signature =
    {
      S.owner = S.Declared (-1);
      name = "==";
      home = S.Package "";
      kind = S.Operator;
      generics = [];
      params = [ operand "left"; operand "right" ];
      ret = Ty.bool_primitive;
      abort = None;
      is_mut = false;
    }
  in
  Hashtbl.add tables.requirements Ty.equal_id { self; signature; span = Span.none }

(* A package may declare one constructor, of the same parameter types, for
   two types of one name, each of another package, or one of them its own. A
   constructor is named after its type's bare name, and a verb's symbol is
   its package, name and parameter types (docs/design/symbols.md), so such a
   constructor of another package's type is named after the qualified type. *)
let told_apart built =
  let table = Hashtbl.create 64 in
  let key ((d : decl), (s : S.t)) =
    match s.S.kind with
    | S.Constructor { fields; _ } ->
        let entries = if fields then List.map (fun (p : S.param) -> p.S.name) s.S.params else [] in
        Some (d.package, s.S.name, fields, entries, params_key Fun.id s)
    (* Default: any other verb of one name and parameter types is one declaration twice. *)
    | _ -> None
  in
  List.iter (fun ((_, s) as item) -> Option.iter (fun k -> Hashtbl.add table k (type_head (S.belongs_to s))) (key item)) built;
  let shared item =
    match key item with
    | Some k -> List.length (List.sort_uniq String.compare (Hashtbl.find_all table k)) > 1
    | None -> false
  in
  List.map
    (fun (((d : decl), (s : S.t)) as item) ->
      match S.belongs_to s with
      | Ty.Named (tid, _) when tid.Ty.package <> d.package && shared item ->
          (d, { s with S.name = tid.Ty.package ^ "$" ^ s.S.name })
      (* Default: a type of the package itself, or one with a qualified name already, keeps it. *)
      | _ -> item)
    built

let run (env : reads Env.t) (tables : verbs) =
  promote env tables;
  equal_requirement env tables;
  let built = ref [] and required = ref [] in
  alias_requirements env tables ~required;
  List.iter
    (fun pkg_name ->
      let pkg = package env pkg_name in
      List.iter
        (fun (d : decl) ->
          match d.kind with
          | Verb v when v.N.Verb_decl.required -> requirement env tables ~required d v
          | Verb v -> (
              match build env tables d v with
              | None -> ()
              | Some s -> built := (d, s) :: !built)
          | Enum_map _ -> enum_map env tables d
          | Constant { owner = Some owner; type_; _ } -> associated_constant env tables d owner type_
          | Constant_requirement { owner; name; type_ } -> constant_requirement env tables ~required d owner name type_
          | Constant { owner = None; _ } | Type_decl _ | Kind_decl _ | Alias_requirement _ -> ())
        pkg.decls)
    (Names.package_order (Env.names env));
  let built = told_apart (List.rev !built) in
  List.iter
    (fun ((d : decl), s) ->
      Hashtbl.replace tables.signatures d.id s;
      match d.kind with
      | Verb v -> register tables v s
      (* Default: [build] makes a signature of a verb alone. *)
      | _ -> ())
    built;
  (* Overload identity, per package and per name. *)
  let key ((d : decl), (s : S.t)) =
    let kind =
      match s.kind with
      | S.Function -> "function " ^ s.name
      | S.Method -> "method " ^ s.name
      | S.Operator -> "operator " ^ s.name
      | S.Flip -> "operator ~"
      | S.Subscript -> "subscript"
      | S.Constructor { associated = Some _; _ } -> "associated function " ^ s.name
      | S.Associated_constant { member; _ } -> "associated constant " ^ member
      | S.Associated_alias { member; _ } -> "associated alias " ^ member
      | S.Constructor { member; _ } ->
          "constructor " ^ Ty.to_string s.ret ^ Option.fold ~none:"" ~some:(fun m -> "." ^ m) member
    in
    (d.package, kind)
  in
  let check_group group =
    match group with
    | [] | [ _ ] -> ()
    | ((_, (s : S.t)) :: _) as group ->
        let what =
          match s.kind with
          | S.Function -> "function"
          | S.Method -> "method"
          | S.Operator | S.Flip -> "operator"
          | S.Subscript -> "subscript"
          | S.Constructor _ -> "constructor"
          | S.Associated_constant _ -> "associated constant"
          | S.Associated_alias _ -> "associated alias"
        in
        check_overload_set env what group
  in
  List.iter (check_same_in_every_instance env) (List.rev !required);
  (* Two requirements of one kind with one name follow the overload rules
     of any two verbs (generics.md §3.11). *)
  List.iter
    (fun group -> check_group (List.map snd group))
    (group_by (fun ((tid : Ty.type_id), item) -> (tid, key item)) (List.rev !required));
  List.iter check_group
    (group_by
       (fun ((d, s) as item) ->
         match s.S.kind with
         (* A field constructor and a positional one are called with
            different brackets, so no call could confuse the two: each form
            is its own overload set. *)
         | S.Constructor { associated; member; fields; _ } ->
             ( d.package,
               (if Option.is_some associated then "associated function " else "constructor ")
               ^ type_head (S.belongs_to s)
               ^ Option.fold ~none:"" ~some:(fun m -> "." ^ m) member
               ^ if fields then "{}" else "()" )
         | _ -> key item)
       built);
  List.iter
    (fun ((d : decl), (s : S.t)) ->
      (match s.kind with
      | S.Operator | S.Flip -> check_operator_home env d s
      | _ -> ());
      check_constructor_home env d s;
      check_implicit env d s;
      check_constructor_target env d s;
      check_modes env d s)
    built;
  check_constant_names env tables built;
  (* Every parameter of `main` is a capability parameter (packages.md §6.2,
     effects.md §6.1), which the start-up code fills, so its signature
     leaves them out and [entry_params] keeps them for its body. It may
     return any type, and declares no abort type or `@primitives$String`,
     which the program reports when `main` aborts (§6.3). *)
  List.iter
    (fun pkg_name ->
      let pkg = package env pkg_name in
      if pkg.is_root then
        List.iter
          (fun (d : decl) ->
            match Verbs.signature (Env.verbs env) d.id with
            | Some ({ kind = S.Function; name = "main"; _ } as s) ->
                (match s.abort with
                | Some a when not (Ty.agrees (Ty.strip_mode a) Ty.string_primitive) ->
                    error env d.span
                      "`main`'s one abort type is `@primitives$String`, the message the program reports when `main` aborts"
                | _ -> ());
                let at = main_param_spans d in
                let span_of name = Option.value ~default:d.span (List.assoc_opt name at) in
                let classified =
                  Entry_points.classify env ~what:"`main`"
                    (List.map (fun (p : S.param) -> (p.S.name, p.S.ty, span_of p.S.name)) s.params)
                in
                List.iter
                  (fun (_, name, t, r) ->
                    match r with
                    | Entry_points.Not_capability when not (Ty.unknown t) ->
                        error env (span_of name)
                          (Cite.specs [ ("packages.md", [ "6.2" ]); ("effects.md", [ "6.1" ]) ] @@ Printf.sprintf
                             "every parameter of `main` is a capability parameter, and %s is of type %s, which is neither a capability type nor a wrapper: a type whose home package declares exactly one anonymous constructor that takes only `&`s to capability types"
                             (quote name) (quote (Ty.to_string t)))
                    | _ -> ())
                  classified;
                Hashtbl.replace tables.entry_params d.id s.params;
                Hashtbl.replace tables.signatures d.id { s with params = [] }
            | _ -> ())
          (package_values env pkg_name "main"))
    (Names.package_order (Env.names env));
  List.iter
    (fun pkg_name -> List.iter (Collect.check_import_overloads env) (package env pkg_name).files)
    (Names.package_order (Env.names env));
  Foreign_decls.run (env :> Foreign_decls.reads Env.t) tables;
  Requirements.install env
