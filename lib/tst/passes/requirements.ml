(* The end of pass 4: whether a concrete type declares a match for each
   requirement of a declared kind (generics.md §3.11, §3.12). [install]
   hands [Type_decls] the check, once [Verb_signatures] has built every
   signature and every requirement, and the kind checks that waited for it
   run then.

   A requirement of `K` is matched by a verb of the same form (function,
   method, operator, or constructor) and name, and of the requirement's
   signature with `K` replaced by the type, apart from parameter names. The
   match of a constructor, an associated function or an operator is declared
   in a home package a call to it searches, and any other in the home
   package of the type that satisfies `K` ([homes]). A generic verb matches
   when it does so with its own parameters inferred from the type, each
   satisfying the kind of that parameter. A requirement that introduces a
   parameter is matched only by a verb that introduces one in its place, of
   the same concept. When several verbs match, the match is the one overload
   resolution selects ([select]). *)

open Env
module S = Signature

(* [s] with each type it writes replaced by [f] of it, and a constructor
   named after the type it then belongs to. *)
let map_types f (s : S.t) =
  let mapped =
    {
      s with
      S.params = List.map (fun (p : S.param) -> { p with S.ty = f p.S.ty; pattern = f p.S.pattern }) s.S.params;
      ret = f s.S.ret;
      abort = Option.map f s.S.abort;
      kind =
        (match s.S.kind with
        | S.Constructor c -> S.Constructor { c with associated = Option.map f c.associated }
        | S.Associated_constant c -> S.Associated_constant { c with associated = f c.associated }
        | S.Associated_alias c -> S.Associated_alias { c with associated = f c.associated }
        (* Default: only an associated member names a type besides its parameters and result. *)
        | k -> k);
    }
  in
  match mapped.S.kind with
  | S.Constructor { member; _ } ->
      { mapped with S.name = Ty.to_string (S.belongs_to mapped) ^ Option.fold ~none:"" ~some:(fun m -> "." ^ m) member }
  (* Default: every other verb keeps its own name. *)
  | _ -> mapped

(* The requirement's signature with [t] in place of [r.self]. *)
let instantiated (r : requirement) (t : Ty.t) = map_types (Ty.subst [ (r.self.Ty.id, Ty.Type t) ]) r.signature

(* [s], a requirement read for the type parameters of a generic body
   ([through]), at an instance of the body: each veiled type replaced by the
   type [subst] fills its parameter with. *)
let at_instance subst (s : S.t) =
  let rec unveiled (t : Ty.t) =
    match t with
    | Ty.Veiled p -> Ty.Param p
    (* Default: any other type, a new one included, holds veiled types only inside it. *)
    | t -> Ty.map unveiled t
  in
  map_types (fun t -> Ty.subst subst (unveiled t)) s

(* Whether a verb of form [c] answers a requirement of form [r]. An
   `implicit` constructor answers as any other does: the modifier determines
   only whether a coercion site inserts it (types.md §3.11). *)
let same_form (r : S.kind) (c : S.kind) =
  match (r, c) with
  | S.Function, S.Function | S.Method, S.Method | S.Operator, S.Operator | S.Flip, S.Flip -> true
  | S.Constructor a, S.Constructor b -> a.member = b.member && a.fields = b.fields
  | S.Associated_constant a, S.Associated_constant b -> a.member = b.member
  | S.Associated_alias a, S.Associated_alias b -> a.member = b.member
  (* Default: two different forms, a new one included, never match. *)
  | _ -> false

(* A constructor is named by the type it builds, which [matches] compares
   as its result; every other verb by its name. *)
let same_name (wanted : S.t) (c : S.t) =
  match wanted.S.kind with S.Constructor _ -> true | _ -> c.S.name = wanted.S.name

(* [k] with each declared kind that has no requirements of its own
   replaced by its kind expression: such a kind is interchangeable with
   its expression, as an alias is with its type (generics.md §3.3). A kind
   with requirements of its own stays itself. *)
let rec resolved verbs (k : Ty.kind_expr) =
  match k with
  | Ty.Declared_kind (tid, inner) when Verbs.requirements verbs tid = [] -> resolved verbs inner
  | Ty.Declared_kind _ | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> k
  | Ty.And_kind (a, b) -> Ty.And_kind (resolved verbs a, resolved verbs b)
  | Ty.Or_kind (a, b) -> Ty.Or_kind (resolved verbs a, resolved verbs b)

(* Whether two resolved kind expressions are equal: a declared kind by its
   identity, and kinds joined by `and`, or by `or`, as the sets of what
   they join, so `A and B` is `B and A`, and `A and A` is `A`. *)
let same_kind = Type_decls.same_kind

(* Whether the inferred [subst] maps exactly one of [c]'s own parameters,
   of the same concept, to each parameter the requirement introduces: a
   match introduces a parameter where the requirement does (generics.md
   §3.12), and a parameter of a wider kind accepts more than the
   requirement demands, which is not its signature. *)
let introduces_alike ~verbs (wanted : S.t) (c : S.t) subst =
  let image (g : Ty.param) (p : Ty.param) =
    match List.assoc_opt p.Ty.id subst with
    | Some (Ty.Type (Ty.Param q)) | Some (Ty.Number (Ty.Number_param q)) -> q.Ty.id = g.Ty.id
    (* Default: a parameter fixed to anything else stands for no introduced one. *)
    | _ -> false
  in
  List.for_all
    (fun (g : Ty.param) ->
      match List.filter (image g) c.S.generics with
      | [ p ] ->
          p.Ty.kind = g.Ty.kind
          && (g.Ty.kind = Ty.Number_kind || same_kind (resolved verbs p.Ty.of_kind) (resolved verbs g.Ty.of_kind))
      (* Default: none, or several of [c]'s parameters for one, is no match. *)
      | _ -> false)
    wanted.S.generics

(* The bindings with which [c] matches [wanted], the requirement with a type
   in place of [r.self]: the same passing mode and type at each parameter, the
   same result and abort type, with [c]'s own type parameters inferred, each
   satisfying the kind of that parameter. [satisfies] judges those kinds. *)
let matching ~verbs ~satisfies (wanted : S.t) (c : S.t) =
  let open_ = c.S.generics in
  let unify subst pattern actual = Option.bind subst (fun s -> Ty.unify ~open_ s pattern actual) in
  let pairs =
    List.map2 (fun (w : S.param) (p : S.param) -> (p.S.ty, w.S.ty)) wanted.S.params c.S.params
    @ [ (c.S.ret, wanted.S.ret) ]
    @ (match (c.S.kind, wanted.S.kind) with
      | S.Constructor { associated = Some a; _ }, S.Constructor { associated = Some b; _ } -> [ (a, b) ]
      | S.Associated_constant { associated = a; _ }, S.Associated_constant { associated = b; _ } -> [ (a, b) ]
      (* Default: a verb that is no associated member names no type it is declared on. *)
      | _ -> [])
    @ match (c.S.abort, wanted.S.abort) with Some a, Some b -> [ (a, b) ] | _ -> []
  in
  let same_abort = Option.is_some c.S.abort = Option.is_some wanted.S.abort in
  let modes_agree =
    List.for_all2
      (fun (w : S.param) (p : S.param) -> Ty.is_ref w.S.ty = Ty.is_ref p.S.ty && Ty.is_roaming w.S.ty = Ty.is_roaming p.S.ty)
      wanted.S.params c.S.params
  in
  (* An explicit `T Type` or `n @concepts$Int` slot binds its parameter
     rather than writing it in a type, so the two slots pair their
     parameters directly; an explicit slot matches only another. *)
  let explicit =
    List.fold_left2
      (fun acc (w : S.param) (p : S.param) ->
        match (acc, w.S.binds, p.S.binds) with
        | None, _, _ -> None
        | Some s, Some g, Some q when g.Ty.kind = q.Ty.kind ->
            let arg = match g.Ty.kind with Ty.Type_kind -> Ty.Type (Ty.Param g) | Ty.Number_kind -> Ty.Number (Ty.Number_param g) in
            Some ((q.Ty.id, arg) :: s)
        | Some s, None, None -> Some s
        (* Default: an explicit slot against a value slot, or slots of two concepts, never match. *)
        | Some _, _, _ -> None)
      (Some []) wanted.S.params c.S.params
  in
  let holds subst =
      (* A second pass over [pairs] holds each `T.Member` component that the
         first pass deferred, met before [T] was fixed, against the member
         of the type [T] is fixed to. *)
      Option.is_some (List.fold_left (fun s (pattern, actual) -> unify s pattern actual) (Some subst) pairs)
      && introduces_alike ~verbs wanted c subst
      && List.for_all
        (fun (p : Ty.param) ->
          match List.assoc_opt p.Ty.id subst with
          | Some (Ty.Type x) -> satisfies x p.Ty.of_kind
          | Some (Ty.Number _) | None -> true)
        open_
      && List.for_all2
           (fun (w : S.param) (p : S.param) -> Ty.same (Ty.strip_mode (Ty.subst subst p.S.ty)) (Ty.strip_mode w.S.ty))
           wanted.S.params c.S.params
  in
  if same_abort && modes_agree && wanted.S.is_mut = c.S.is_mut then
    match List.fold_left (fun s (pattern, actual) -> unify s pattern actual) explicit pairs with
    | Some subst when holds subst -> Some subst
    | Some _ | None -> None
  else None

let matches ~verbs ~satisfies wanted c = Option.is_some (matching ~verbs ~satisfies wanted c)

(* The home package of a concrete type: a declared type's package. A
   compiler-provided type has none, so it declares no match. *)
let home (t : Ty.t) =
  match t with
  | Ty.Named (tid, _) -> Some (S.Package tid.Ty.package)
  (* Default: an intrinsic, a concept or a function type, a new one included, has no package. *)
  | _ -> None

(* The home packages in which a match of [wanted], a requirement read for
   [t], may be declared (generics.md §3.12): for a constructor, an associated
   function or an operator, those a call to it searches, by the parameter
   types the requirement writes (types.md §3.11, operators.md §2.2), and for
   any other requirement that of [t]. *)
let homes (wanted : S.t) (t : Ty.t) =
  let once kept home = if List.mem home kept then kept else kept @ [ home ] in
  let of_params =
    List.filter_map
      (fun (p : S.param) -> if Option.is_none p.S.binds then home (Ty.strip_mode p.S.ty) else None)
      wanted.S.params
  in
  match wanted.S.kind with
  | S.Constructor _ -> List.fold_left once [] (Option.to_list (home (Ty.strip_mode (S.belongs_to wanted))) @ of_params)
  | S.Operator | S.Flip -> List.fold_left once [] of_params
  | S.Function | S.Method | S.Subscript | S.Associated_constant _ | S.Associated_alias _ -> Option.to_list (home t)

(* The verbs that may match a requirement: of [found], each with its
   bindings, those overload resolution selects among for arguments of the
   requirement's parameter types, so a direct one before a generic one
   (functions.md §5). One is the match, and two are ambiguous. *)
let select (found : (S.t * Ty.subst) list) =
  match List.filter (fun ((c : S.t), _) -> c.S.generics = []) found with
  | [] -> found
  | direct -> direct

(* The verbs declared in [homes wanted t] that match [wanted], as [select]
   leaves them. *)
let declared_matches ~verbs ~answers (wanted : S.t) (t : Ty.t) =
  let homes = homes wanted t in
  let add (c : S.t) found =
    if
      List.mem c.S.home homes && same_form wanted.S.kind c.S.kind && same_name wanted c
      && List.length c.S.params = List.length wanted.S.params
    then match answers wanted c with Some subst -> (c, subst) :: found | None -> found
    else found
  in
  select (Verbs.fold_signatures (fun _ c found -> add c found) verbs [])

(* The verb an instance runs for [wanted], a requirement read for a type
   that satisfies it, with the bindings of the verb's own parameters
   (generics.md §3.8). [None] for a requirement with no match, whose wrong
   type argument was reported. *)
let match_for env (wanted : S.t) =
  let verbs = Env.verbs env in
  let satisfies t k = Type_decls.satisfies env t k in
  (* A constructor or an operator searches the types it writes, so the type
     that satisfies the kind adds nothing. *)
  match declared_matches ~verbs ~answers:(matching ~verbs ~satisfies) wanted Ty.Error with
  | [ one ] -> Some one
  | [] | _ :: _ :: _ -> None

(* What a match of [wanted] introduces, when the requirement introduces a
   parameter: one in its place, of the same concept (generics.md §3.12). *)
let introducing (wanted : S.t) =
  match wanted.S.generics with
  | [] -> ""
  | generics ->
      let concept (g : Ty.param) =
        match g.Ty.kind with
        | Ty.Number_kind -> Intrinsic.concept_spelling Intrinsic.Int_concept
        | Ty.Type_kind -> Ty.kind_to_string g.Ty.of_kind
      in
      Printf.sprintf " that introduces %s in its place"
        (String.concat " and " (List.map (fun (g : Ty.param) -> quote (g.Ty.name ^ " " ^ concept g)) generics))

(* The check [install] hands [Type_decls]: why the first requirement of [tid]
   that nothing answers for [t] has no match. A type
   is assumed to satisfy a kind while that very question is being asked,
   so a generic verb over the kind of the requirement matches itself. *)
(* `Owner.item Box(Int(1));` writes the bare `Box`, whose arguments come from
   the value: its signature holds [Ty.Error] until the constant is settled, and
   the settled type, `Box[Int]`, is what a requirement meets. The flag is
   false while the constant is not settled yet. *)
let settled_constant ~verbs (c : S.t) =
  match (c.S.ret, c.S.owner) with
  | Ty.Error, S.Declared id -> (
      match Verbs.constant_type verbs id with
      | Some ty -> ({ c with S.ret = ty }, true)
      | None -> (c, false))
  (* Default: a written type was resolved where the constant was registered. *)
  | _ -> (c, true)

(* Whether [r] reaches `@primitives$Bool` through exactly one implicit
   constructor that the home package of [r] declares, as core's `Bool`
   does: the result `@kinds$Equal`'s requirement also accepts (generics.md §3.3).
   A generic constructor binds its parameters from [r], as a conversion
   does (Overloads.implicit_constructors), and two constructors make the
   conversion ambiguous, so neither converts. *)
let converts_to_bool ~verbs (r : Ty.t) =
  match (Ty.bool_primitive, home r) with
  | Ty.Intrinsic { namespace; name; _ }, Some home ->
      let key = Intrinsic_type (namespace, name) in
      let converts (s : S.t) =
        S.is_implicit s && s.S.home = home
        &&
        match s.S.params with
        | [ p ] -> (
            match Ty.unify ~open_:s.S.generics [] (Ty.strip_mode p.S.ty) (Ty.strip_mode r) with
            | Some subst -> List.for_all (fun (q : Ty.param) -> List.mem_assoc q.Ty.id subst) s.S.generics
            | None -> false)
        (* Default: a constructor of any other arity converts nothing. *)
        | _ -> false
      in
      List.length (List.filter converts (Verbs.constructors verbs key)) = 1
  (* Default: an intrinsic or a concept type declares no constructor. *)
  | _ -> false

(* The result of [c], an `==` that may answer [wanted], at the operand
   types of [wanted]: a generic `==` over `Box[T]` that gives `T` gives
   `Truth` for `Box[Truth]`. *)
let result_at (wanted : S.t) (c : S.t) =
  if List.length wanted.S.params <> List.length c.S.params then c.S.ret
  else
    let unify subst (w : S.param) (p : S.param) =
      Option.bind subst (fun subst -> Ty.unify ~open_:c.S.generics subst (Ty.strip_mode p.S.ty) (Ty.strip_mode w.S.ty))
    in
    match List.fold_left2 unify (Some []) wanted.S.params c.S.params with
    | Some subst -> Ty.subst subst c.S.ret
    | None -> c.S.ret

(* Whether [c] answers [wanted], the `==` that `@kinds$Equal` requires: by
   [matches], or with a result that converts to `@primitives$Bool`. *)
let answers_requirement ~verbs ~satisfies (wanted : S.t) (c : S.t) =
  matches ~verbs ~satisfies wanted c
  ||
  let result = result_at wanted c in
  converts_to_bool ~verbs result && matches ~verbs ~satisfies { wanted with S.ret = result } c

(* The `==` that an ordinary `a == b` over two values of [t] selects
   (operators.md §2.7, Overloads.resolve): among the operators the home
   package of [t] declares over two of its values, a direct one before a
   generic one, whose inferred types satisfy the kinds of its parameters,
   with the bindings that fill it. [None] when no `==` takes two [t]s or
   two in one phase do, which makes such a comparison ambiguous. `@kinds$Equal` is
   satisfied by that operator alone, and a map literal is grouped by it
   (Overloads.grouping), so the two agree. *)
let equal_operator ~verbs ~satisfies (t : Ty.t) =
  let t = Ty.strip_mode t in
  let applies (s : S.t) =
    match s.S.params with
    | [ l; r ] when Some s.S.home = home t -> (
        let unify subst (p : S.param) = Option.bind subst (fun subst -> Ty.unify ~open_:s.S.generics subst (Ty.strip_mode p.S.ty) t) in
        (* Again with the bindings found, as overload resolution holds each
           argument against its parameter once every one has fixed the
           generics: `Box[T.Item]` met before `T` is bound is checked once it
           is. *)
        let both subst = unify (unify subst l) r in
        match Option.bind (both (Some [])) (fun subst -> both (Some subst)) with
        | Some subst
          when List.for_all
                 (fun (q : Ty.param) ->
                   match List.assoc_opt q.Ty.id subst with
                   | Some (Ty.Type u) -> satisfies u q.Ty.of_kind
                   | Some (Ty.Number _) -> true
                   | None -> false)
                 s.S.generics ->
            Some (s, subst)
        (* Default: an operator whose parameters do not both take [t], or whose inferred type
           for a generic misses that generic's `of_kind`, takes no two [t]s. *)
        | _ -> None)
    (* Default: an operator of another arity or package takes no two [t]s. *)
    | _ -> None
  in
  let found = List.filter_map applies (Verbs.operators verbs Sst.Nodes.Operator.Eq) in
  let direct, generic = List.partition (fun ((s : S.t), _) -> s.S.generics = []) found in
  match if direct <> [] then direct else generic with
  | [ one ] -> Some one
  (* Default: no `==` in the phase, or two, select nothing. *)
  | _ -> None

(* Whether [s] is `@kinds$Equal`'s requirement, as a generic body applies it. *)
let is_equal_requirement (s : S.t) = s.S.kind = S.Operator && s.S.name = "==" && s.S.home = S.Package ""

(* Why nothing answers a requirement, before the kind that has it is named. *)
let unmatched (wanted : S.t) (t : Ty.t) found =
  let wanted_text = quote (S.to_string wanted) ^ introducing wanted in
  let package = function S.Package p -> p | S.Namespace n -> n in
  match (found, homes wanted t) with
  | _ :: _, _ ->
      Printf.sprintf "%s are ambiguous for %s as matches for %s"
        (String.concat " and "
           (List.sort String.compare
              (List.map (fun (c : S.t) -> Printf.sprintf "%s of %s" (quote (S.to_string c)) (quote (package c.S.home))) found)))
        (quote (Ty.to_string t)) wanted_text
  | [], [ one ] when Some one = home t ->
      Printf.sprintf "the home package of %s declares no match for %s" (quote (Ty.to_string t)) wanted_text
  | [], homes ->
      Printf.sprintf "no home package a call to it searches, %s, declares a match for %s"
        (String.concat " or " (List.map (fun h -> quote (package h)) homes))
        wanted_text

let missing env =
  let asking = Hashtbl.create 16 in
  let answers = Hashtbl.create 64 in
  let satisfies t k = Type_decls.satisfies env t k in
  let verbs = Env.verbs env in
  fun (t : Ty.t) (tid : Ty.type_id) ->
    (* Keyed on the type itself: two spellings that differ only in the
       kinds of their parameters can differ in what they satisfy. *)
    let key = (t, tid) in
    match Hashtbl.find_opt answers key with
    | Some answer -> answer
    (* A concept type `==` compares answers `@kinds$Equal` with the compiler's own
       `==` (generics.md §3.3, §3.12, Intrinsics.equal_signatures). *)
    | None when tid = Ty.equal_id && List.exists (fun c -> Ty.same t (Ty.Concept c)) Intrinsics.compared_concepts -> None
    | None when Hashtbl.mem asking key -> None
    | None ->
        Hashtbl.replace asking key ();
        let provisional = ref false in
        (* Why nothing answers [wanted], or [None] when something does. *)
        let unanswered (wanted : S.t) =
          let judged answered = if answered then None else Some (unmatched wanted t []) in
          match (wanted.S.kind, t) with
          (* A constant is found by its type and name (generics.md §3.11). *)
          | S.Associated_constant { member; _ }, Ty.Named (owner, _) -> (
              match Verbs.associated_constant verbs owner member with
              | Some c ->
                  let c, settled = settled_constant ~verbs c in
                  (* An answer given before the constant settles is not kept. *)
                  if not settled then provisional := true;
                  judged (matches ~verbs ~satisfies wanted c)
              | None -> judged false)
          (* An alias, by its type and name, naming a type that satisfies
             `Weapon` under `alias Shooter.Rifle = Weapon;`, or exactly `Int`
             under `alias Shooter.Ammo = Int;`. *)
          | S.Associated_alias { member; satisfying; _ }, Ty.Named (owner, _) -> (
              match Type_decls.associated_decl env owner member with
              | None -> judged false
              | Some _ -> (
                  let target = Type_decls.member_type env t member in
                  match satisfying with
                  | Some k -> judged (satisfies target k)
                  | None -> judged (Ty.contains_failure wanted.S.ret || Ty.same target wanted.S.ret)))
          (* `@kinds$Equal`'s `==` is answered by the operator a comparison of two
             values of [t] selects, and by no other. *)
          | S.Operator, _ when tid = Ty.equal_id -> (
              match equal_operator ~verbs ~satisfies t with
              | Some (c, _) -> judged (answers_requirement ~verbs ~satisfies wanted c)
              | None -> judged false)
          (* Default: a verb, found among every signature of the packages its match may live in. *)
          | _ -> (
              match declared_matches ~verbs ~answers:(matching ~verbs ~satisfies) wanted t with
              | [ _ ] -> None
              | found -> Some (unmatched wanted t (List.map fst found)))
        in
        let answer =
          List.find_map
            (fun (r : requirement) ->
              let wanted = instantiated r t in
              match home t with
              | Some _ -> unanswered wanted
              (* A type with no home package satisfies no kind with requirements. *)
              | None -> Some (unmatched wanted t []))
            (Verbs.requirements verbs tid)
        in
        Hashtbl.remove asking key;
        if not !provisional then Hashtbl.replace answers key answer;
        answer

(* ---------------------------------------------------------------------- *)
(* Through a type parameter                                               *)
(* ---------------------------------------------------------------------- *)

(* Each declared kind with requirements a type parameter of kind [k]
   carries (generics.md §3.11): those [k] names, through `and`, and of a
   kind declared with `A or B` those that both branches carry, such as a
   third kind each branch names through `and`. *)
let rec carried (k : Ty.kind_expr) =
  match k with
  | Ty.Declared_kind (tid, inner) -> tid :: carried inner
  | Ty.And_kind (a, b) -> carried a @ carried b
  | Ty.Or_kind (a, b) ->
      let on_b = carried b in
      List.filter (fun tid -> List.mem tid on_b) (carried a)
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> []

(* Whether two requirements [a] and [b], each with one type in place of
   [r.self], are one requirement (generics.md §3.11): of the same form and
   name, each matching the other, so the same parameter types, modes,
   result and abort, apart from parameter names. *)
let same_requirement ~verbs (a : S.t) (b : S.t) =
  let either _ _ = true in
  let same_right =
    match (a.S.kind, b.S.kind) with
    | S.Associated_alias { satisfying = Some x; _ }, S.Associated_alias { satisfying = Some y; _ } ->
        same_kind (resolved verbs x) (resolved verbs y)
    | S.Associated_alias { satisfying = Some _; _ }, S.Associated_alias _
    | S.Associated_alias _, S.Associated_alias { satisfying = Some _; _ } ->
        false
    (* Default: an alias of exactly one type is compared by its result
       below, as any other requirement is. *)
    | _ -> true
  in
  same_right
  && same_form a.S.kind b.S.kind
  && same_name a b
  && List.length a.S.params = List.length b.S.params
  && matches ~verbs ~satisfies:either a b
  && matches ~verbs ~satisfies:either b a

(* The requirements a type parameter of kind [k] carries, each with [t]
   in place of [r.self] (generics.md §3.11): those of
   each kind [k] names through `and`, and of `A or B` those that [A] and
   [B] both carry, each kept once. *)
(* Whether [s] reads [Ty.Error] anywhere: an alias `A or B` does not carry. *)
let mentions_error (s : S.t) =
  (match s.S.kind with
  | S.Associated_alias { satisfying = Some _; _ } -> false
  (* Default: any other requirement's result is a type it writes. *)
  | _ -> Ty.contains_failure s.S.ret)
  || List.exists (fun (p : S.param) -> Ty.contains_failure p.S.ty) s.S.params
  || Option.fold ~none:false ~some:Ty.contains_failure s.S.abort

let rec carried_requirements ~verbs (k : Ty.kind_expr) (t : Ty.t) =
  let once xs =
    List.fold_left (fun kept x -> if List.exists (same_requirement ~verbs x) kept then kept else kept @ [ x ]) [] xs
  in
  match k with
  | Ty.Declared_kind (tid, inner) ->
      once (List.map (fun r -> instantiated r t) (Verbs.requirements verbs tid) @ carried_requirements ~verbs inner t)
  | Ty.And_kind (a, b) -> once (carried_requirements ~verbs a t @ carried_requirements ~verbs b t)
  (* A requirement that writes an alias of [a] or [b], such as `A.Item`,
     reads [Ty.Error] for it unless the `or` kind carries that alias too,
     and is then carried by neither. *)
  | Ty.Or_kind (a, b) ->
      let on_b = carried_requirements ~verbs b t in
      List.filter
        (fun r -> (not (mentions_error r)) && List.exists (same_requirement ~verbs r) on_b)
        (carried_requirements ~verbs a t)
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> []

(* The requirements of the kind of [p] that [wanted] selects, each with
   [p] itself in place of [r.self], veiled: what a generic body may apply to a
   veiled value of type [p] (generics.md §3.8). *)
let through env (p : Ty.param) ~(wanted : S.t -> bool) =
  carried_requirements ~verbs:(Env.verbs env) p.Ty.of_kind (Ty.Veiled p) |> List.filter wanted

(* The first requirement of a declared kind [k] carries, as it reads for
   [p], that the kind of [p] carries nothing equal to, apart from the
   name of [k]: what a body that passes [p] on to a parameter of [k]
   cannot apply to a value of it (generics.md §3.6, §3.12). *)
let uncarried env (p : Ty.param) (k : Ty.kind_expr) =
  let verbs = Env.verbs env in
  let have = carried_requirements ~verbs p.Ty.of_kind (Ty.Veiled p) in
  List.find_map
    (fun tid ->
      List.find_map
        (fun r ->
          let wanted = instantiated r (Ty.Veiled p) in
          if List.exists (same_requirement ~verbs wanted) have then None else Some (tid, S.to_string wanted))
        (Verbs.requirements verbs tid))
    (carried k)

(* The type parameter a value's type is, through any `&` or `^`. *)
let veiled_param (t : Ty.t) =
  match Ty.strip_mode t with
  | Ty.Veiled p -> Some p
  (* Default: any other type, a new one included, is not veiled. *)
  | _ -> None

(* The type parameters the types [ts] are, each once, whose kinds bring their
   requirements to a call over values of those types. *)
let veiled_params ts =
  List.fold_left
    (fun kept t ->
      match veiled_param t with
      | Some p when not (List.exists (fun (q : Ty.param) -> q.Ty.id = p.Ty.id) kept) -> kept @ [ p ]
      | Some _ | None -> kept)
    [] ts

(* Pass 4's end: hands [Type_decls] the checks that need every requirement
   built. A type parameter of kind [inner] carries the declared kind [tid]
   when each requirement of [tid] equals one [inner] carries, both read
   for one type, whichever kind declares it (generics.md §3.12). *)
let install env =
  let verbs = Env.verbs env in
  (* One stand-in per kind [inner], of kind [inner], so that an alias it
     carries, such as `T.Item` under `alias A.Item = Weapon;`, reads as the
     same derived parameter in the requirements of [inner] and of [tid]. *)
  let stand_ins = Hashtbl.create 16 in
  let stand_in inner =
    match Hashtbl.find_opt stand_ins inner with
    | Some p -> p
    | None ->
        let p = Env.fresh_param env ~name:"T" ~kind:Ty.Type_kind ~of_kind:inner in
        Hashtbl.replace stand_ins inner p;
        p
  in
  let answers = Hashtbl.create 16 in
  let carried inner tid =
    match Hashtbl.find_opt answers (inner, tid) with
    | Some answer -> answer
    | None ->
        let t = Ty.Veiled (stand_in inner) in
        let have = carried_requirements ~verbs inner t in
        let answer =
          List.for_all
            (fun r -> List.exists (same_requirement ~verbs (instantiated r t)) have)
            (Verbs.requirements verbs tid)
        in
        Hashtbl.replace answers (inner, tid) answer;
        answer
  in
  Type_decls.install_requirements env ~missing:(missing env)
    ~has_requirements:(fun tid -> Verbs.requirements verbs tid <> [])
    ~carried
