(* Pass 5: constructor calls -- positional, with fields, and the case forms
   of a variant (adt.md §3.2). *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Instances
open Overloads
open Supplied
open Walk
open Arguments
open Handlers
open Method_calls

(* How a constructor call names the type it builds, for a message: the
   type, and the member when the call names one. *)
let constructor_named built member =
  quote
    (* Default: only a named type is written by its bare name; any other type, a new one included,
       is written as [Ty.to_string] writes it. *)
    ((match built with Ty.Named (tid, _) -> tid.Ty.name | t -> Ty.to_string t)
    ^ Option.fold ~none:"" ~some:(fun m -> "." ^ m) member)

(* The arguments of a constructor call, typed once, before its candidates are
   known, since their types name the packages searched for them. *)
type written =
  | Positional of actual list
  (* Each entry's name, the entry, and its value. *)
  | Entries of (string * N.Field_arg.t * actual) list

let written_args env ctx (args : N.Constructor_args.t) =
  match args.N.Constructor_args.node with
  | N.Constructor_args.Positional ps -> Positional (List.map (actual_of env ctx) ps)
  | N.Constructor_args.Fields fs ->
      let seen = Hashtbl.create 8 in
      Entries
        (List.map
           (fun (f : N.Field_arg.t) ->
             note_field env seen f.N.Field_arg.name;
             let v = expr env ctx f.N.Field_arg.value in
             (f.N.Field_arg.name.N.Name.text, f, value_actual v))
           fs)

let actuals_of = function Positional actuals -> actuals | Entries es -> List.map (fun (_, _, a) -> a) es

(* What a constructor call may resolve to: the requirements it reaches, and
   those with the declared verbs. *)
type reached = { required : S.t list; cands : S.t list }

(* The constructors and associated functions of [built] named [member] that a
   call with [actuals] reaches: those declared in the home package of
   [built] or in that of an argument's type as written, whatever this file
   imports (types.md §3.11), and those the kind of a type parameter requires,
   when [built] or an argument's type is one (generics.md §3.8, §3.11). One
   declared on an applied type, as `Int Box[Int].tag()`, is reached only
   through a type it fits (types.md §3.4); [open_], a bare generic type's
   parameters, fits each. *)
let constructors_reached env ctx built open_ member actuals =
  let types = built :: List.map (fun a -> a.aty) actuals in
  let homes = List.filter_map Verb_signatures.home types in
  let named_member (s : S.t) = match s.kind with S.Constructor c -> c.member = member | _ -> false in
  let fits (s : S.t) =
    match s.S.kind with
    | S.Constructor { associated = Some owner; _ } when open_ = [] ->
        Option.is_some (Ty.unify ~open_:s.S.generics [] owner built)
    (* Default: any other constructor is selected by its arguments. *)
    | _ -> true
  in
  let key = Verb_signatures.type_key built in
  let declared =
    Option.fold ~none:[] ~some:(Verbs.constructors (Env.verbs env)) key
    |> List.rev
    |> List.filter (fun (s : S.t) -> named_member s && List.mem s.home homes && accessible_sig ctx s && fits s)
  in
  let of_built (s : S.t) =
    match (S.belongs_to s, built) with
    | Ty.Veiled p, Ty.Veiled q -> p.Ty.id = q.Ty.id
    (* Default: a requirement on a type that is no parameter belongs to that type. *)
    | owner, _ -> Option.is_some key && Verb_signatures.type_key owner = key && fits s
  in
  let required =
    List.concat_map
      (fun p -> Requirements.through env p ~wanted:(fun s -> named_member s && of_built s))
      (Requirements.veiled_params types)
  in
  { required; cands = declared @ required }

let is_positional_constructor (s : S.t) =
  match s.kind with S.Constructor { fields; _ } -> not fields | _ -> false

(* adt.md §3.2: naming a case and supplying its single payload, which is a
   coercion site. A case form is not a constructor verb, so no verb is
   named. *)
let case_form env ctx span (tid : Ty.type_id) payload built open_ case (args : N.Constructor_args.t) =
  match args.N.Constructor_args.node with
  | N.Constructor_args.Positional [ a ] -> (
      let actual = actual_of env ctx a in
        let s =
          {
            S.owner = S.Intrinsic (Intrinsic.stand_in "<case>");
            name = tid.Ty.name ^ "." ^ case;
            home = S.Package tid.Ty.package;
            kind = S.Function;
            generics = open_;
            params = [ S.param case payload ];
            ret = built;
            abort = None;
            is_mut = false;
          }
        in
        match Call_sites.(resolve env ctx (site Case ~callee:(quote s.S.name) ~span ~handle:None [ actual ]) [ [ s ] ]) with
        | None -> invalid span
        | Some o -> (
            match o.converted with
            (* The case's type is checked as a generic call's result is:
               a payload that fills a parameter with a concept type builds
               storage that holds it (generics.md §3.6). *)
            | [ Some (T.Arg.Value v) ] when request env ~args:o.converted s o.subst span ->
                mk (T.Expr.Case { case; payload = v }) (Ty.subst o.subst built) span
            | _ -> invalid span))
  | N.Constructor_args.Positional ps ->
      List.iter (fun a -> ignore (actual_of env ctx a)) ps;
      error env span
        (Printf.sprintf "a case carries exactly one payload, so `%s.%s(...)` takes one argument"
           tid.Ty.name case);
      invalid span
  | N.Constructor_args.Fields fs ->
      List.iter (fun (f : N.Field_arg.t) -> ignore (expr env ctx f.N.Field_arg.value)) fs;
      error env span
        (Printf.sprintf "a case is built from one positional payload, `%s.%s(value)`" tid.Ty.name case);
      invalid span

(* operators.md §2.2: the candidates are the operand types' home packages'
   operators, and no operator an import brings. Operands evaluate in written
   order and are passed in the order the desugaring gives (§2.3), each as
   written, with no implicit constructor inserted (§2.7). *)

(* The one way both forms of constructor call resolve: `Type{ f = x }` among
   the field constructors in [cands], and `Type(x)` among the positional
   constructors.
   The two forms are separate overload sets (types.md §3.3), so each lists,
   resolves and tests a bare literal against its own candidates only. [form]
   names the set in an error, and [slots_for] places the call's arguments in a
   candidate's parameters. An instance of a generic body runs the verb
   resolved in the body ([Chosen]): the outcome is returned with the signature the call was
   written against, whose entries a match may name otherwise (generics.md
   §3.12). *)
let resolve_form env ctx ?at span what ~form ?args ~required cands actuals slots_for =
  let missing () =
    error env span
      (Printf.sprintf "%s has no %s constructor" what
         (match form with Call_sites.Fields -> "field" | _ -> "positional"))
  in
  match Call_sites.(resolve env ctx ~missing (site form ~slots_for ?args ~callee:what ~span ~handle:None actuals) [ cands ]) with
  | None -> None
  | Some written ->
      Chosen.record env ctx ~form:Construction span ~required written.sig_;
      let o = Chosen.settled env ctx ~form:Construction span written in
      Option.iter (fun at -> record_callee env at o.sig_) at;
      (* An entry the body leaves out takes the default the match declares,
         which may declare none where the requirement does. *)
      let undefaulted =
        List.find_opt
          (fun ((p : S.param), a) -> Option.is_none a && not p.S.has_default)
          (List.combine o.sig_.S.params o.converted)
      in
      (match undefaulted with
      | None -> Some (written.sig_, o)
      | Some (p, _) ->
          error env span
            (Printf.sprintf "this call leaves out an entry, and %s declares no default for its entry %s"
               (quote (S.to_string o.sig_)) (quote p.S.name));
          None)

(* An associated function may declare an abort, so its call owes a handler
   as a function's does (types.md §3.4, error-handling.md §6); a
   constructor proper cannot abort, so it takes none. *)
let constructor_handler env ~flow ctx ~what ~span (o : outcome) ~well_formed ~ok handle =
  match o.sig_.S.kind with
  | S.Constructor { associated = Some _; _ } ->
      let abort = Option.map (fun a -> if well_formed then Ty.subst o.subst a else Ty.Error) o.sig_.S.abort in
      handle_call env ~flow ctx ~what ~span ~abort ~ok handle
  (* Default: every other constructor, a new form included, cannot abort. *)
  | _ ->
      (match handle with
      | Some (h : N.Abort_handle.t) ->
          error env h.N.Abort_handle.span "a constructor cannot abort, so it takes no handler";
          skip_handler env ctx handle
      | None -> ());
      None

(* `Type{ a = x; b = y; }` against the field constructors: each entry fills
   the slot of the same name and is a coercion site; an entry left out must
   have a default (types.md §3.3). *)
let field_constructor_call env ~flow ctx ?at span what { required; cands } handle entries =
  let field_cands =
    List.filter (fun (s : S.t) -> match s.kind with S.Constructor { fields; _ } -> fields | _ -> false) cands
  in
  let slots_for (s : S.t) =
    let names = List.map (fun (p : S.param) -> p.name) s.params in
    if List.exists (fun (n, _, _) -> not (List.mem n names)) entries then None
    else
      Some
        (List.map
           (fun (p : S.param) ->
             List.find_map (fun (n, _, a) -> if String.equal n p.name then Some a else None) entries)
           s.params)
  in
  let args =
    "{" ^ String.concat "; " (List.map (fun (n, _, a) -> n ^ " = " ^ Ty.to_string a.aty) entries) ^ "}"
  in
  match
    resolve_form env ctx ?at span what ~form:Call_sites.Fields ~args ~required field_cands
      (List.map (fun (_, _, a) -> a) entries)
      slots_for
  with
  | None ->
      skip_handler env ctx handle;
      invalid span
  | Some (against, o) ->
      (* A label names the field of the constructor the call resolved to when
         that constructor declares its fields, and the struct's field
         otherwise. A match that names an entry otherwise than the requirement
         the call is written against is not what the label names. *)
      let labelled =
        List.filter
          (fun (name, _, _) ->
            List.exists2 (fun (p : S.param) (q : S.param) -> p.name = name && q.name = name) against.S.params o.sig_.S.params)
          entries
      in
      let declared =
        match o.sig_.S.owner with
        | S.Declared id -> (
            match (Names.decl (Env.names env) id).kind with
            | Verb { N.Verb_decl.node = N.Verb_decl.Constructor { params = { N.Constructor_params.node = N.Constructor_params.Fields _; _ }; _ }; _ } -> Some id
            | _ -> None
            | exception Not_found -> None)
        | S.Intrinsic _ -> None
      in
      (match (declared, definition env (Ty.subst o.subst o.sig_.ret)) with
      | Some id, _ ->
          List.iter (fun (name, (f : N.Field_arg.t), _) -> Uses.add (Env.uses env) f.N.Field_arg.name.N.Name.span (Uses.Label (id, name))) labelled
      | None, Some (tid, Struct _) ->
          List.iter
            (fun (name, (f : N.Field_arg.t), _) -> Uses.add (Env.uses env) f.N.Field_arg.name.N.Name.span (Uses.Field (tid, name)))
            labelled
      | _ -> ());
      let well_formed = request env ~args:o.converted o.sig_ o.subst span in
      let converted = List.combine (List.combine against.S.params o.sig_.params) o.converted in
      let fields =
        List.filter_map
          (fun (name, (f : N.Field_arg.t), _) ->
            let rec find i = function
              | [] -> None
              | (((p : S.param), (q : S.param)), Some (T.Arg.Value v)) :: _ when String.equal p.name name ->
                  Some { T.Field_value.name = q.name; slot = i; value = v; span = f.N.Field_arg.span }
              | _ :: rest -> find (i + 1) rest
            in
            find 0 converted)
          entries
      in
      let ok = if well_formed then Ty.subst o.subst o.sig_.ret else Ty.Error in
      let handler = constructor_handler env ~flow ctx ~what ~span o ~well_formed ~ok handle in
      mk (T.Expr.Construct_fields { ctor = verb_ref o.sig_ o.subst; fields; handler }) ok span

(* A type name that fixes every argument of its type, such as an alias of
   `Pick[Int]`, builds that type: a generic constructor that infers other
   arguments from the call builds another, and the checker reports it. *)
let names_what_it_builds env span built open_ (made : T.Expr.t) =
  let result = Ty.strip_mode made.T.Expr.ty in
  if open_ = [] && Ty.free_params built = [] && (not (Ty.contains_error result))
     && not (Ty.agrees result (Ty.strip_mode built))
  then begin
    error env span
      (Printf.sprintf "this name builds %s, and the constructor these arguments reach builds %s"
         (quote (Ty.to_string built)) (quote (Ty.to_string result)));
    invalid span
  end
  else made

(* `Type(x, y)` against the positional constructors among [cands]. *)
let positional_constructor_call env ~flow ctx ?at span what { required; cands } handle actuals =
  (* `ArrayRef.fill`'s last parameter, `index`, is the checker's, so it is
     resolved without it (Supplied.fill_index). *)
  let written (s : S.t) =
    if Intrinsics.is_fill s then
      { s with S.params = List.filteri (fun i _ -> i < List.length s.S.params - 1) s.S.params }
    else s
  in
  let positional_cands = List.filter is_positional_constructor cands in
  match
    resolve_form env ctx ?at span what ~form:Call_sites.Constructor ~required (List.map written positional_cands) actuals
      (positional actuals)
  with
  | None ->
      skip_handler env ctx handle;
      invalid span
  | Some (_, o) ->
      let o =
        if Intrinsics.is_fill o.sig_ then
          let full = List.find (fun (s : S.t) -> s.S.owner = o.sig_.S.owner) positional_cands in
          let make = List.nth o.sig_.S.params (List.length o.sig_.S.params - 1) in
          let index =
            (* Default: a fill constructor whose make parameter is not a one-parameter verb failed
               to check, so the index is the error type. *)
            match Ty.subst o.subst make.S.ty with Ty.Verb { Ty.params = [ i ]; _ } -> i | _ -> Ty.Error
          in
          { o with sig_ = full; converted = o.converted @ [ Some (T.Arg.Value (fill_index env span index)) ] }
        else o
      in
      let well_formed = request env ~args:o.converted o.sig_ o.subst span in
      let ret = if well_formed then Ty.subst o.subst o.sig_.ret else Ty.Error in
      let handler = constructor_handler env ~flow ctx ~what ~span o ~well_formed ~ok:ret handle in
      mk
        (T.Expr.Construct
           {
             ctor = verb_ref o.sig_ o.subst;
             args = List.filter_map Fun.id o.converted;
             handler;
           })
        ret span

(* A constructor call with its arguments typed, resolved among those
   [reached]. *)
let reached_call env ~flow ctx ?at span what { required; cands } handle args =
  let reached = { required; cands = Chosen.candidates env ctx ~form:Construction span cands } in
  match args with
  | Positional actuals -> positional_constructor_call env ~flow ctx ?at span what reached handle actuals
  | Entries entries -> field_constructor_call env ~flow ctx ?at span what reached handle entries

let constructor_call env ~flow ctx span (name : N.Constructor_name.t) (args : N.Constructor_args.t) handle =
  let sc = type_scope ctx in
  let member = Option.map (fun (m : N.Name.t) -> m.N.Name.text) name.N.Constructor_name.member in
  let head = Type_decls.resolve_head env sc name.N.Constructor_name.type_ in
  let no_handler () =
    match handle with
    | Some (h : N.Abort_handle.t) ->
        error env h.N.Abort_handle.span "a constructor cannot abort, so it takes no handler";
        skip_handler env ctx handle
    | None -> ()
  in
  let type_args () =
    match args.N.Constructor_args.node with
    | N.Constructor_args.Positional ps -> List.iter (fun a -> ignore (actual_of env ctx a)) ps
    | N.Constructor_args.Fields fs -> List.iter (fun (f : N.Field_arg.t) -> ignore (expr env ctx f.N.Field_arg.value)) fs
  in
  let at = Option.map (fun (n : N.Name.t) -> n.N.Name.span) name.N.Constructor_name.member in
  (* The type that the constructor name builds, before any arguments: a
     generic type is named bare, and its arguments are inferred (generics.md
     §5.1). *)
  let target : [ `Type of Ty.t * Ty.param list | `Veiled of Ty.t | `None ] =
    match head with
    | Type_decls.Unknown -> `None
    | Type_decls.Declared d -> (
        match Type_table.type_info (Env.types env) d.id with
        | Some info -> `Type (Ty.Named (info.tid, List.map Type_decls.param_arg info.params), info.params)
        | None -> (
            match Type_table.alias_info (Env.types env) d.id with
            | Some a when a.alias_params = [] -> `Type (Type_decls.alias_target env a, [])
            | Some _ ->
                error env span "a generic alias cannot name a constructor; name the type it stands for";
                `None
            | None -> `None))
    | Type_decls.Intrinsic_type info ->
        let params =
          List.map2 (fun k of_kind -> Env.fresh_param env ~name:"_" ~kind:k ~of_kind) info.params info.of_kinds
        in
        `Type (Ty.Intrinsic { namespace = info.namespace; name = info.name; args = List.map Type_decls.param_arg params }, params)
    (* A type parameter bound to a type holding the error type builds either
       a type whose error was already reported, or, in a body that nothing
       instantiates (which Program checks with its type parameters bound to
       the error type), a type not yet known. Neither case is reported
       again. *)
    (* `Synth.Dsp(...)` and `T.Rifle(...)`: the type the alias names, built
       as written, or veiled through a type parameter (types.md §3.4). *)
    | Type_decls.Member_of _ -> (
        match Type_decls.apply env sc span head name.N.Constructor_name.type_ [] with
        | Ty.Veiled _ as t -> `Veiled t
        | Ty.Error -> `None
        (* Default: any other type, a new one included, is built as written. *)
        | t -> `Type (t, []))
    | Type_decls.Bound (Ty.Type (Ty.Veiled _ as t)) -> `Veiled t
    | Type_decls.Bound (Ty.Type t) when Ty.contains_error t -> `None
    (* Default: any other bound type, a new one included, is built as written, with no open type
       parameters; the call's member, kept apart, still selects a case or a named constructor. *)
    | Type_decls.Bound (Ty.Type t) -> `Type (t, [])
    | Type_decls.Bound (Ty.Number _) ->
        error env span "a number parameter has no constructor";
        `None
    | Type_decls.Concept_type c ->
        error env span (Printf.sprintf "%s is a concept type, which has no constructor" (quote (Intrinsic.concept_spelling c)));
        `None
  in
  match target with
  | `None ->
      type_args ();
      skip_handler env ctx handle;
      invalid span
  (* `T(...)` and `T.name(...)` on a type parameter resolve, where the
     body is declared, against the constructors the kind of the parameter
     requires (generics.md §3.8, §3.11), and build a veiled value; each
     instance resolves them against the type that fills it. *)
  | `Veiled t -> (
      let args = written_args env ctx args in
      let reached = constructors_reached env ctx t [] member (actuals_of args) in
      match (reached.cands, Requirements.veiled_param t) with
      | [], p ->
          no_handler ();
          Option.iter (fun p -> Veiled.unrequired_constructor env span p member) p;
          mk T.Expr.Invalid t span
      | _ :: _, _ -> reached_call env ~flow ctx ?at span (constructor_named t member) reached handle args)
  | `Type (built, open_) -> (
      match (definition env built, member) with
      | Some (tid, Variant cases), Some m when List.mem_assoc m cases ->
          Option.iter (fun (n : N.Name.t) -> Uses.add (Env.uses env) n.N.Name.span (Uses.Field (tid, m))) name.N.Constructor_name.member;
          no_handler ();
          case_form env ctx span tid (List.assoc m cases) built open_ m args
      | Some (tid, Enum members), Some m when List.mem m members ->
          type_args ();
          no_handler ();
          error env span
            (Printf.sprintf "%s is a member of the enum %s and carries no payload; it is written `%s.%s`"
               (quote m) (quote tid.Ty.name) tid.Ty.name m);
          invalid span
      | _ -> (
          let args = written_args env ctx args in
          let actuals = actuals_of args in
          let reached = constructors_reached env ctx built open_ member actuals in
          (* In an instance, the verb the body resolved the call to, which the
             types of the arguments as written may not lead to. *)
          let reached = { reached with cands = Chosen.candidates env ctx ~form:Construction span reached.cands } in
          let missing () =
            match Requirements.veiled_params (List.map (fun a -> a.aty) actuals) with
            (* An argument that failed to type may be the argument whose package
               declares the constructor. *)
            | _ when any_failed actuals -> ()
            | p :: _ -> Veiled.unreached_constructor env span p (constructor_named built member)
            | [] ->
                error env span
                  (Printf.sprintf "%s has no constructor%s%s" (quote (Ty.to_string built))
                     (match member with Some m -> " named " ^ quote m | None -> "")
                     (match definition env built with
                     | Some (tid, Variant _) when member = None ->
                         Printf.sprintf "; a variant is also built by naming a case, as `%s.case(payload)`"
                           tid.Ty.name
                     | _ -> ""))
          in
          if reached.cands = [] then begin
            no_handler ();
            missing ();
            invalid span
          end
          else
            let made = reached_call env ~flow ctx ?at span (constructor_named built member) reached handle args in
            (* An associated function returns what it declares, not the
               type it is written after (types.md §3.4). *)
            match made.T.Expr.node with
            | T.Expr.Construct { ctor; _ } | T.Expr.Construct_fields { ctor; _ } -> (
                match ctor.T.Verb_ref.signature.S.kind with
                | S.Constructor { associated = Some _; _ } -> made
                (* Default: any other constructor builds the type named. *)
                | _ -> names_what_it_builds env span built open_ made)
            (* Default: a call that resolved to no verb was reported. *)
            | _ -> made))
