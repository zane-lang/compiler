(* The kind of a type, for pass 3 and the passes after it
   (docs/design/semantics.md §3): whether a type is a value or a reference,
   where a `^` or `&` type or a concept type may stand, and whether a type
   satisfies a kind and its requirements (generics.md §3.6, §3.12).
   [Type_decls] includes it, so its definitions are read as
   [Type_decls]'s. *)

open Env

(* ---------------------------------------------------------------------- *)
(* Kind                                                                   *)
(* ---------------------------------------------------------------------- *)

(* What each type is has one owner, [Types], over the table pass 3 fills;
   these read it through the environment. *)
let types env = Type_table.table (Env.types env)

let is_reference env t = Types.is_reference (types env) t

let type_info_of_id env tid = Type_table.type_info_of_id (Env.types env) tid

(* A concept type is never storage (syntax.md §2.8): not a field, not a
   local, not a result, not an element of a stored type. It may still type
   a parameter, sit inside another concept type, or fill a type parameter
   (generics.md §3.6). *)
let rec concepts_in (t : Ty.t) =
  match t with
  | Ty.Concept _ -> [ t ]
  (* A function value is storage, and so is what it returns and anything
     its subject or its parameters store. *)
  | Ty.Verb v ->
      (* A block runs only inside the call it is passed to, so no function
         value takes one (control-flow.md §2.1). *)
      (* Default: only a block concept is a block parameter; any other parameter type, a new one
         included, is not one. *)
      List.filter (function Ty.Concept (Ty.Block _) -> true | _ -> false)
        (List.map Ty.strip_mode v.Ty.params)
      @ List.map snd (List.concat_map param_concepts (Option.to_list v.Ty.this_ @ v.Ty.params))
      @ concepts_in v.Ty.ret
      @ Option.fold ~none:[] ~some:concepts_in v.Ty.abort
  | Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ -> List.concat_map concepts_in (Ty.children t)
  | Ty.Param _ | Ty.Veiled _ | Ty.Error -> []

(* The concept types a parameter of type [t] stores, each with the storage
   type that holds it, in written order. A parameter may be a concept type
   itself, or an entry of an array or map concept type, so only a concept
   type inside a storage type is listed. *)
and param_concepts (t : Ty.t) =
  match Ty.strip_mode t with
  (* A literal's entries are passed as parameters are, and a binder holds
     its value as a parameter does. *)
  | Ty.Concept (Ty.Array_lit _ | Ty.Mixed_lit _ | Ty.Map_lit _ | Ty.Mixed_map_lit _ | Ty.Block _) as t ->
      List.concat_map param_concepts (Ty.children t)
  | Ty.Concept (Ty.Integer_lit | Ty.Decimal_lit | Ty.Text_lit | Ty.Block_arg | Ty.Type_value) -> []
  | (Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error) as t
    ->
      List.map (fun c -> (t, c)) (concepts_in t)

(* The first concept type [t] holds as storage, in written order. *)
let concept_in t = List.nth_opt (concepts_in t) 0

(* A roaming owner `^T` stands only on a local, a parameter or a return type
   (syntax.md §2.3): [what] names the place [t] was written, such as a field
   or a type argument. *)
let misplaced_roaming env span what (t : Ty.t) =
  error env span
    (Printf.sprintf
       "%s is a roaming owner, and `^` is written only on a local, a parameter or a return \
        type, so it cannot be %s"
       (quote (Ty.to_string t)) what)

(* Where a type is written, for the storage rule (syntax.md §2.8). At a
   [Stored] place the type is storage itself, as a field's, a local's or a
   result's is; [what] names the place, such as "a field". A [Parameter]'s
   type may be a concept type, and so may an entry type of a concept type
   it has, as the element of `@concepts$Array[@concepts$Array[@concepts$Int,
   2], n]` is; only a concept type inside a storage type in it is storage
   ([param_concepts]). *)
type place = Stored of string | Parameter of string

(* The concept type that [storage] rejects in [t] at [place], with the type
   that holds it, or [None]. *)
let rejected place (t : Ty.t) =
  match place with
  | Stored _ -> Option.map (fun c -> (t, c)) (concept_in t)
  | Parameter _ -> List.nth_opt (param_concepts t) 0

(* The type later checks see for a type [t] written at [place]: [t] itself,
   or [Ty.Error] once [t] is reported, so a rejected type draws no second
   diagnostic (sem-D4). Every place that holds storage checks its type here, so
   the rule has one message: it names the concept type, the type that holds
   it, and the place. [of_] names the declaration the place belongs to; an
   instance that made the place is the provenance of [env] (Instances).
   [roaming] is true when the storage may be a roaming owner: a local and a
   verb's result or abort type may, and a field, a constant or a type's
   definition may not (syntax.md §2.3). *)
let storage env ?(roaming = false) ?of_ span place (t : Ty.t) =
  let of_ = match of_ with Some name -> Printf.sprintf " of %s" (quote name) | None -> "" in
  let where =
    match place with
    | Stored what -> what ^ of_
    | Parameter name -> Printf.sprintf "in the type of the parameter %s%s" (quote name) of_
  in
  match rejected place t with
  | Some (holder, c) ->
      let held =
        if Ty.same holder c then Printf.sprintf "%s is a concept type" (quote (Ty.to_string c))
        else
          Printf.sprintf "%s holds %s, a concept type" (quote (Ty.to_string holder)) (quote (Ty.to_string c))
      in
      error env span
        (Printf.sprintf "%s, which is never storage, so it cannot be %s" held where);
      Ty.Error
  | None -> (
      match place with
      | Stored _ when Ty.is_roaming t && not roaming ->
          misplaced_roaming env span where t;
          Ty.Error
      | _ -> t)

(* `&` and `^` mark only a reference type (memory.md §2.1, §2.4). A type
   parameter may be a reference type or a value type, and is checked where
   it is filled. Kinds are known only once every type is defined, so a
   marker found before then is checked afterwards. [declaration] is set for a
   `^` over a type reached through a type parameter that stands for itself: an
   instance drops that `^`, so the error is kept from the declaration's own
   check ([veiled_error]). *)
let check_marker ?(declaration = false) env span (marked : Ty.t) =
  match Type_table.deferred (Env.types env) with
  | Some deferred -> Queue.push (marked, span) deferred.marks
  | None -> (
      match marked with
      (* A parameter under `&` has a kind within `#Type` (generics.md §3.6),
         checked at the declaration whatever fills it. *)
      | Ty.Reference (Ty.Param p | Ty.Veiled p) when not (Ty.within_reference p.Ty.of_kind) ->
          error env span
            (Diagnostic.Cite.spec "generics.md" [ "3.6" ] @@ Printf.sprintf
               "%s marks the type parameter %s, whose kind %s a value type satisfies; `&` takes \
                only a reference type, so a parameter under `&` has a kind within `#Type`"
               (quote (Ty.to_string marked)) (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)))
      | Ty.Reference (Ty.Param _ | Ty.Veiled _ | Ty.Error) | Ty.Roaming (Ty.Param _ | Ty.Veiled _ | Ty.Error) -> ()
      | Ty.Reference inner when not (is_reference env inner) ->
          error env span
            (Printf.sprintf
               "%s is a value type, and `&` marks only a reference type (a `#` \
                mould or a reference primitive)"
               (quote (Ty.to_string inner)))
      | Ty.Roaming inner when not (is_reference env inner) ->
          (if declaration then veiled_error else error) env span
            (Printf.sprintf
               "%s is a value type, and `^` marks only a roaming owner of a reference type; a \
                value is never owned, only copied"
               (quote (Ty.to_string inner)))
      (* Default: a marked reference type, or any other type, a new one included, raises no mode
         error here; the type's own checks apply to it. *)
      | _ -> ())

(* `&` written over [t], at [span]. *)
let reference_to env span (t : Ty.t) =
  let marked = Ty.Reference t in
  check_marker env span marked;
  marked

(* `^` written over [t], at [span]. No reference type satisfies a kind within
   `Type`, so a `^` over a type parameter of such a kind marks no owner
   whatever fills the parameter (generics.md §3.6). It is reported where it
   is written, and the type is then the plain [t], which is what `^T` stands
   for over a value type, so nothing after it reports the mark again. A body's
   `^T` is wrong even where every instance of the body is accepted, so it is
   reported as a use of a veiled value is ([veiled_error]). A kind
   that failed to resolve, or that no type satisfies, was reported at its
   declaration. *)
let roaming_owner ?declaration env span (t : Ty.t) =
  match t with
  | Ty.Param p | Ty.Veiled p when Ty.kind_sides p.Ty.of_kind = (true, false) && not (Ty.has_error_kind p.Ty.of_kind) ->
      (* `T.Item`, an associated alias reached through [T], is introduced nowhere: a kind requires it. *)
      let introduced = not (String.contains p.Ty.name '.') in
      veiled_error env span
        (Diagnostic.Cite.spec "generics.md" [ "3.6" ] @@ Printf.sprintf
           "%s marks the type parameter %s, whose kind %s no reference type satisfies, and `^` marks \
            only a roaming owner of a reference type; a value is never owned, only copied, so write a \
            bare `%s`%s"
           (quote (Ty.to_string (Ty.Roaming t))) (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind))
           p.Ty.name
           (if introduced then Printf.sprintf ", or introduce it as `^%s Either` to take owners too" p.Ty.name else ""));
      t
  (* Default: any other type, a new one included, keeps its `^`, which [check_marker] checks. *)
  | _ ->
      let marked = Ty.Roaming t in
      check_marker ?declaration env span marked;
      marked

(* A reference-typed result is a roaming owner or a reference, written `^T`
   or `&T`: a bare reference type would hand back a borrow, which is never returned
   (memory.md §2.9, syntax.md §3.1). An abort hands its value to the
   caller's handler as a return hands it to the caller (lifetimes.md §1.7),
   so an abort type follows the same rule. *)
let bare_reference env (t : Ty.t) =
  match t with
  | Ty.Reference _ | Ty.Roaming _ | Ty.Param _ | Ty.Error -> false
  | (Ty.Named _ | Ty.Intrinsic _ | Ty.Concept _ | Ty.Verb _ | Ty.Veiled _) as t -> is_reference env t

let check_result env span what (t : Ty.t) =
  if bare_reference env t then
    error env span
      (Printf.sprintf
         "%s %s, a reference type, bare; a borrow is never returned, so write `^%s` to hand back \
          an owner or `&%s` to hand back a reference"
         what (quote (Ty.to_string t)) (Ty.to_string t) (Ty.to_string t))

(* The same rule for every function type written inside [t], at any depth:
   in a function type's subject, parameters, result and abort type, in a
   type argument, and in the entry types of a concept type. *)
let rec check_function_types env span (t : Ty.t) =
  (match t with
  | Ty.Verb v ->
      check_result env span "this function type returns" v.Ty.ret;
      Option.iter (check_result env span "this function type aborts with") v.Ty.abort
  | Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Param _ | Ty.Veiled _ | Ty.Error ->
      ());
  List.iter (check_function_types env span) (Ty.children t)

(* A misplaced type argument (generics.md §3.6): a reference type,
   or an `&`, that an instance puts where a value mould holds only values
   (memory.md §2.10), or a value type it puts under an `&` written over a
   type parameter (memory.md §2.4). The walk follows what the instance
   builds: the fields of each mould it applies, with the arguments
   substituted, down through the moulds those fields apply in turn, and an
   `@primitives$Array`'s elements. It does not look inside the arguments
   themselves, which were checked where they were written. The walk returns
   the slot that rejects the type, as the path that reaches the slot, and
   the rejected type. *)
type slot = Value_slot | Under_reference | Bare_result | Pool_value | Pool_state_field | Pool_state_handle | Pool_capability

type wrong_kind = { path : string list; bad : Ty.t; slot : slot }

(* A value type under `&`, which `&` cannot mark (memory.md §2.4). *)
let is_value env t = Types.is_value (types env) t

(* The value types [inst] puts where [raw] writes `&` over a type parameter,
   each with the slot that rejects it. An `&` type that fills `^` is that
   `&` type ([Ty.subst]), so it takes nothing here. An `&` or `^` written
   over a concrete type was checked where it was written. *)
let rec filled_references env (raw : Ty.t) (inst : Ty.t) =
  match (raw, inst) with
  | Ty.Reference (Ty.Param _), Ty.Reference x -> if is_value env x then [ (x, Under_reference) ] else []
  (* [inst] is [raw] with its parameters filled in, and an `&` type that
     fills `^` is that `&` type, so a `^` here may meet an `&` there. *)
  (* Default: the remaining modes are listed in the next arm; a mode marker on one side and another
     type on the other has no references to pair. *)
  | (Ty.Reference r | Ty.Roaming r), (Ty.Reference i | Ty.Roaming i) -> filled_references env r i
  (* Every other component keeps the mode it writes: a literal's entries
     are passed in the mode its entry type writes, a binder holds its value
     in the mode the block's type argument writes, and a function type's
     parts are passed as written. A map literal's entry types are walked
     like the others, though no `&T` reaches one: verb_signatures.ml
     rejects a marked `&T` anywhere but a parameter's own type and an
     array literal's element. *)
  (* Default: the first component lists every constructor; [Ty.zip] pairs it with the instance's
     parts and gives none for a head it cannot pair, a new type included. *)
  | (Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error), _ -> (
      match Ty.zip raw inst with
      | Some (pairs, _) -> List.concat_map (fun (r, i) -> filled_references env r i) pairs
      | None -> [])

(* A function type's parts keep their passing modes: a borrow, a take and a
   reference are passed differently, so a function is used only at the
   modes it was written with. The only exception is `^` over a type
   parameter filled with a value type, which is a plain value (memory.md
   §2.9). [expected] is a parameter's type with its arguments filled in;
   [actual] is the argument's. *)
let rec modes_agree env (expected : Ty.t) (actual : Ty.t) =
  let rec erase (t : Ty.t) : Ty.t =
    match t with
    | Ty.Roaming v when Ty.free_params v = [] && not (Ty.unknown v) && not (is_reference env v) -> erase v
    | Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error ->
        Ty.map erase t
  in
  match (Ty.strip_mode expected, Ty.strip_mode actual) with
  | Ty.Verb _, Ty.Verb _ ->
      Ty.contains_error expected || Ty.contains_error actual
      || Ty.agrees (erase (Ty.strip_mode expected)) (erase (Ty.held_as ~dst:expected ~src:actual))
  (* A function type anywhere inside the two types is held to the same
     rule, so each pair of components is compared; two types of different
     heads are unification's to reject, not this check's. *)
  (* Default: the first component lists every constructor; [Ty.zip] pairs it with the other type's
     parts and gives none for a head it cannot pair, a new type included. *)
  | (Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error), _ -> (
      match Ty.zip (Ty.strip_mode expected) (Ty.strip_mode actual) with
      | Some (pairs, _) -> List.for_all (fun (e, a) -> modes_agree env e a) pairs
      | None -> true)

(* The reference types [inst] puts where [raw] writes a bare type parameter
   as a result or abort type: of the verb itself when [top], and of every
   function type inside it. Such a result would hand back a borrow
   (memory.md §2.9), which a written signature is rejected for. *)
let rec bare_results env ~top (raw : Ty.t) (inst : Ty.t) =
  let here (r : Ty.t) i =
    match r with
    | Ty.Param _ when is_reference env i -> [ i ]
    | Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> []
  in
  let inside (r, i) = bare_results env ~top:false r i in
  match (raw, inst) with
  | Ty.Param _, i when top -> here raw i
  (* An `&` type that fills `^` is that `&` type ([Ty.subst]). *)
  | (Ty.Reference r | Ty.Roaming r), (Ty.Reference i | Ty.Roaming i) -> inside (r, i)
  | Ty.Verb r, Ty.Verb i -> (
      match Ty.zip raw inst with
      | Some (pairs, _) ->
          here r.Ty.ret i.Ty.ret
          @ (match (r.Ty.abort, i.Ty.abort) with Some r, Some i -> here r i | _ -> [])
          @ List.concat_map inside pairs
      | None -> [])
  (* Default: the first component lists every constructor; [Ty.zip] pairs it with the instance's
     parts and gives none for a head it cannot pair, a new type included. *)
  | (Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error), _ -> (
      match Ty.zip raw inst with Some (pairs, _) -> List.concat_map inside pairs | None -> [])

(* Whether a value slot of type [ft] holds a reference. *)
let holds_reference env ft = Types.holds_reference (types env) ft

(* Whether [t] is a capability (effects.md §2.2): a foreign handle type of
   [handle_kind] [Capability], or the program's console, runtime or
   filesystem. *)
let is_capability env t = Types.is_capability (types env) t

(* The first `&` a value of [t] reaches, through the fields and elements it
   owns at any depth, that names no capability; [t] itself when it is an
   `&`. A function value captures nothing, so it reaches nothing. A worker
   pool's element may hold such an `&` only to a package constant
   (concurrency.md §6.4, Pool_elements). *)
let stray_reference env (t : Ty.t) =
  (* An `&` is examined, never followed: the owner it names is not what the
     value owns. A named type's arguments are held only through its
     members. *)
  let follow _ (m : Types.member) =
    match m.held with
    | Types.Referent | Types.Type_argument -> false
    | Types.Field _ | Types.Case _ | Types.Wrapped | Types.Element _ | Types.Pool_element | Types.Pool_state
    | Types.Pool_events | Types.Argument | Types.Owned | Types.Entry | Types.Block_value ->
        true
  in
  Types.find_map (types env) ~follow
    (fun ~path:_ (t : Ty.t) ->
      match t with
      | Ty.Reference target -> if is_capability env target then None else Some t
      | Ty.Named _ | Ty.Intrinsic _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> None)
    t

(* Whether a value of [t] reaches such an `&`. *)
let reaches_stray env t = Types.asked (types env) Types.Stray t (fun () -> Option.is_some (stray_reference env t))

(* The first `&` to a capability a value of [t] reaches, through the fields
   and elements it owns at any depth; [t] itself when it is one. A worker
   pool's element holds none (concurrency.md §6.4). *)
let capability_reference env (t : Ty.t) =
  let follow _ (m : Types.member) =
    match m.held with
    | Types.Referent | Types.Type_argument -> false
    | Types.Field _ | Types.Case _ | Types.Wrapped | Types.Element _ | Types.Pool_element | Types.Pool_state
    | Types.Pool_events | Types.Argument | Types.Owned | Types.Entry | Types.Block_value ->
        true
  in
  Types.find_map (types env) ~follow
    (fun ~path:_ (t : Ty.t) ->
      match t with
      | Ty.Reference target -> if is_capability env target then Some t else None
      | Ty.Named _ | Ty.Intrinsic _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> None)
    t

(* The first misplaced type argument a value of [t] holds, through the
   members [Types.members] lists: each field and payload, the type a
   distinct type wraps, a worker pool's three types, a container's elements
   and a block's value, through any `&` or `^` on them. A literal's entries
   and another intrinsic's arguments were checked where they were written.
   [t] itself, when it is an `&` or a `^`, holds no misplaced argument of its
   own: the marker was checked where it was written. *)
let wrong_kind env (t : Ty.t) : wrong_kind option =
  let quoted t = quote (Ty.to_string t) in
  (* The words for one step down, from [parent] by [m]. *)
  let step parent (m : Types.member) =
    match m.held with
    | Types.Field n | Types.Case n -> Some (Printf.sprintf "%s's field %s" (quoted parent) (quote n))
    | Types.Element _ | Types.Pool_element -> Some (Printf.sprintf "the elements of %s" (quoted parent))
    | Types.Pool_state -> Some (Printf.sprintf "the state of %s" (quoted parent))
    | Types.Pool_events -> Some (Printf.sprintf "the events of %s" (quoted parent))
    | Types.Block_value -> Some "the value each run of the block receives"
    | Types.Wrapped | Types.Referent | Types.Owned | Types.Argument | Types.Type_argument | Types.Entry -> None
  in
  let steps path = List.rev (List.filter_map (fun (parent, m) -> step parent m) path) in
  let follow _ (m : Types.member) =
    match m.held with
    | Types.Field _ | Types.Case _ | Types.Wrapped | Types.Element _ | Types.Pool_element | Types.Pool_state
    | Types.Pool_events | Types.Referent | Types.Owned | Types.Block_value ->
        true
    | Types.Argument | Types.Type_argument | Types.Entry -> false
  in
  (* A worker pool's events are values, its state a value or a reference
     type whose every field is a value or an `&`, and its element holds no
     `&` to a capability (concurrency.md §6.1, §6.4), checked before
     anything inside the pool. The places the other `&`s of its element and
     state name are a property of each value, not of its type
     (Pool_elements). *)
  let pool path (t : Ty.t) =
    match Types.pool_args t with
    | Some (el, st, ev) ->
        let at held x = steps ((t, { Types.held; ty = x; written = x }) :: path) in
        let events () =
          if holds_reference env ev then Some { path = at Types.Pool_events ev; bad = ev; slot = Pool_value } else None
        in
        (* A handle, a pool's or a foreign one, has no fields to copy: a
           snapshot of it would be a second owner of its object, and
           `finish` would return an object the pool's end released. *)
        let handle =
          Types.is_pool st
          || match Types.definition (types env) st with Some (Types.Handle _) -> true | _ -> false
        in
        let state () =
          if not (holds_reference env st) then None
          else if handle then Some { path = at Types.Pool_state st; bad = st; slot = Pool_state_handle }
          else
            List.find_map
              (fun (m : Types.member) ->
                match m.Types.ty with
                | Ty.Reference _ -> None
                | x when holds_reference env x -> Some { path = at Types.Pool_state st; bad = x; slot = Pool_state_field }
                (* Default: a field of any other type, a new one included, holds no reference. *)
                | _ -> None)
              (Types.members (types env) st)
        in
        let element () =
          Option.map
            (fun bad -> { path = at Types.Pool_element el; bad; slot = Pool_capability })
            (capability_reference env el)
        in
        List.find_map (fun check -> check ()) [ events; state; element ]
    | None -> None
  in
  (* What arriving at [x] by [m] from [parent] rejects. *)
  let arrive path parent (m : Types.member) (x : Ty.t) =
    match (m.held, parent) with
    | (Types.Field _ | Types.Case _), Ty.Named (tid, _) -> (
        let value_holder =
          match Types.declared (types env) tid with Some { reference = Some false; _ } -> true | _ -> false
        in
        if value_holder && holds_reference env x then Some { path = steps path; bad = x; slot = Value_slot }
        else
          match (filled_references env m.written x, bare_results env ~top:false m.written x) with
          | (bad, slot) :: _, _ -> Some { path = steps path; bad; slot }
          | [], bad :: _ -> Some { path = steps path; bad; slot = Bare_result }
          | [], [] -> None)
    (* An array or a list is a value type, which holds only values. *)
    | Types.Element (Types.Array | Types.List), _ when holds_reference env x ->
        Some { path = steps path; bad = x; slot = Value_slot }
    (* Default: only the slots above hold a misplaced reference; any other step or member type, a
       new one included, is not wrong. *)
    | _ -> None
  in
  match t with
  | Ty.Reference _ | Ty.Roaming _ -> None
  | Ty.Named _ | Ty.Intrinsic _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error ->
      Types.find_map (types env) ~follow
        (fun ~path x ->
          match path with
          | (parent, m) :: _ -> (
              match arrive path parent m x with Some _ as found -> found | None -> pool path x)
          | [] -> pool path x)
        t

let describe_wrong_kind { path; bad; slot } =
  (* Default: an `&` type is a reference, not a reference type (memory.md §2.4); every
     other type is named as a reference type. *)
  let what = match bad with Ty.Reference _ -> "a reference" | _ -> "a reference type" in
  match slot with
  | Under_reference ->
      Printf.sprintf
        "%s is a value type, and it fills an `&`%s; `&` marks only a reference type, since a value \
         is never referenced, only copied"
        (quote (Ty.to_string bad))
        (if path = [] then "" else " at " ^ String.concat ", then " path)
  | Bare_result ->
      Printf.sprintf
        "%s is %s, and it fills %s, written bare; a borrow is never returned or aborted, so \
         that position needs `^` or `&` to take this type"
        (quote (Ty.to_string bad)) what (String.concat ", then " path)
  | Pool_value ->
      Diagnostic.Cite.spec "concurrency.md" [ "6.1" ] @@ Printf.sprintf
        "%s is %s, and it fills %s; a worker pool's events are values, since an event waits in the \
         funnel's queue"
        (quote (Ty.to_string bad)) what (String.concat ", then " path)
  | Pool_state_field ->
      Diagnostic.Cite.spec "concurrency.md" [ "6.1" ] @@ Printf.sprintf
        "%s is %s, and it is a field of %s; a worker pool's state is a value type, or a reference \
         type whose every field is a value or an `&`, since its workers read it by snapshot"
        (quote (Ty.to_string bad)) what (String.concat ", then " path)
  | Pool_state_handle ->
      Diagnostic.Cite.spec "concurrency.md" [ "6.1" ] @@ Printf.sprintf
        "%s is a handle, and it is %s; a worker pool's state is a value type, or a reference type \
         whose every field is a value or an `&`, since its workers read it by snapshot, and a \
         snapshot of a handle would be a second owner of its object"
        (quote (Ty.to_string bad)) (String.concat ", then " path)
  | Pool_capability ->
      Diagnostic.Cite.spec "concurrency.md" [ "6.4" ] @@ Printf.sprintf
        "%s is an `&` to a capability, and it is reached by %s; a worker pool's element holds an \
         `&` only to a package constant, since a step writes its element and nothing else, and \
         reaches a capability only through the shared state"
        (quote (Ty.to_string bad)) (String.concat ", then " path)
  | Value_slot ->
      Printf.sprintf
        "%s is %s, and it reaches %s, a value type's slot; a value type holds only values, \
         all the way down"
        (quote (Ty.to_string bad)) what (String.concat ", then " path)

(* The argument that supplied a type, which a diagnostic about that type is
   reported at (generics.md §3.6): among [candidates], each the span of an
   argument with the types it fills type parameters with, the first that
   fills one with a type for which [holds] holds. A wrong-kind type is
   supplied by the argument whose type mentions it ([Ty.mentions]), and a
   concept type by the argument whose type stores one ([concepts_in]).
   Instances calls it on a call's arguments, and [report_kinds] on a written
   type's arguments. *)
let supplier ~holds (candidates : (Span.t * Ty.t list) list) =
  List.find_map (fun (span, filled) -> if List.exists holds filled then Some span else None) candidates

(* The check of kinds' requirements in this compilation's tables
   ([Env.kind_requirements]). *)
let requirements env = Type_table.requirements (Env.types env)

(* Pass 4 calls this once every requirement is built; the checks that
   waited for them run now. Each reports where its type is written, and
   [Semantics] orders every diagnostic by position, so reporting them from
   inside pass 4 changes nothing a reader sees. *)
let install_requirements env ~missing ~has_requirements ~carried =
  let r = requirements env in
  if r.Env.ready then Diagnostic.bug "a kind's requirements are installed twice in one compilation";
  r.Env.missing <- missing;
  r.Env.has_requirements <- has_requirements;
  r.Env.carried <- carried;
  r.Env.ready <- true;
  Queue.iter (fun run -> run ()) r.Env.pending;
  Queue.clear r.Env.pending

(* Whether a type parameter of kind [inner] carries the declared kind
   [tid]'s requirements: [inner] names [tid] itself, through `and`, or on
   each branch of an `or`, which carries what both branches carry
   (generics.md §3.11). *)
let rec names_kind (inner : Ty.kind_expr) tid =
  match inner with
  | Ty.Declared_kind (t, i) -> t = tid || names_kind i tid
  | Ty.And_kind (a, b) -> names_kind a tid || names_kind b tid
  | Ty.Or_kind (a, b) -> names_kind a tid && names_kind b tid
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> false

(* Whether every requirement [outer] demands is one a type parameter of
   kind [inner] carries (generics.md §3.12): [inner] names [tid], a
   kind [outer] names that declares the requirement, or carries one
   equal to it apart from the name of [tid], which [Requirements] judges. *)
let rec carries env inner (outer : Ty.kind_expr) =
  match outer with
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> true
  | Ty.Declared_kind (tid, o) ->
      let r = requirements env in
      ((not (r.Env.has_requirements tid)) || names_kind inner tid || r.Env.carried inner tid) && carries env inner o
  | Ty.And_kind (a, b) -> carries env inner a && carries env inner b
  | Ty.Or_kind (a, b) -> carries env inner a || carries env inner b

let sides_entail inner outer =
  let iv, ir = Ty.kind_sides inner and ov, or_ = Ty.kind_sides outer in
  ((not iv) || ov) && ((not ir) || or_)

(* Whether a kind [inner] entails [outer]: every side of the axis on
   which a type may satisfy [inner] is one on which [outer] admits it, and
   [inner] carries every requirement [outer] demands. A type parameter
   satisfies another kind by this rule inside a generic body (generics.md
   §3.12). A type satisfies `A or B` by satisfying one of the two, so each
   branch of an `or` must entail [outer]. A kind that failed to resolve
   entails, and is entailed by, every kind: its declaration reported it. *)
let rec entails env inner outer =
  match inner with
  | _ when Ty.has_error_kind inner || Ty.has_error_kind outer -> true
  | Ty.Or_kind (a, b) when not (sides_entail inner outer && carries env inner outer) -> entails env a outer && entails env b outer
  (* Default: any other kind, a new one included, is judged whole. *)
  | _ -> sides_entail inner outer && carries env inner outer

(* Whether the concrete type [t] satisfies [k], with [reference] whether
   it is a reference type. *)
let rec satisfies_kind env (t : Ty.t) ~reference (k : Ty.kind_expr) =
  match k with
  | Ty.Error_kind -> true
  | Ty.Value_kind -> not reference
  | Ty.Reference_kind -> reference
  | Ty.Declared_kind (tid, inner) -> satisfies_kind env t ~reference inner && (requirements env).Env.missing t tid = None
  | Ty.And_kind (a, b) -> satisfies_kind env t ~reference a && satisfies_kind env t ~reference b
  | Ty.Or_kind (a, b) -> satisfies_kind env t ~reference a || satisfies_kind env t ~reference b

(* Whether [t] satisfies a kind [k] (generics.md §3.12): a value type or
   a concept type satisfies `Type`, a reference type `#Type`, a type a
   declared kind when it also declares a match for each of the
   requirements, and a type parameter a kind that its own kind entails. An
   `&X` or `^X` filling a header parameter is checked by [X], the type of
   its objects (§3.10). A type that failed to resolve satisfies every
   kind. *)
let rec satisfies env (t : Ty.t) k =
  match t with
  | Ty.Error -> true
  | Ty.Param p | Ty.Veiled p -> entails env p.Ty.of_kind k
  | Ty.Reference x | Ty.Roaming x -> satisfies env x k
  (* A type written where a value goes has a kind for its type, and a kind
     is not a concept type: it satisfies no kind (generics.md §3.3), so a
     type reaches a verb only through an explicit kind parameter. *)
  | Ty.Concept Ty.Type_value -> Ty.has_error_kind k
  | Ty.Named _ | Ty.Intrinsic _ | Ty.Concept _ | Ty.Verb _ -> satisfies_kind env t ~reference:(is_reference env t) k

(* Why the concrete type [t] has no match for the first requirement of a
   declared kind in [k] that it misses, with a kind declaring it, when [t] is on a side of the axis
   [k] includes. *)
let rec missing_requirement env (t : Ty.t) (k : Ty.kind_expr) =
  match k with
  | Ty.Value_kind | Ty.Reference_kind | Ty.Error_kind -> None
  | Ty.Declared_kind (tid, inner) -> (
      match (requirements env).Env.missing t tid with
      | Some m -> Some (tid, m)
      | None -> missing_requirement env t inner)
  | Ty.And_kind (a, b) -> (
      match missing_requirement env t a with Some _ as found -> found | None -> missing_requirement env t b)
  | Ty.Or_kind (a, b) -> if satisfies env t a || satisfies env t b then None else missing_requirement env t a

(* Whether [t] is a declared type, which has a home package. *)
let declared (t : Ty.t) =
  match t with
  | Ty.Named _ -> true
  (* Default: an intrinsic, a concept or a function type, a new one included, has no package. *)
  | _ -> false

(* Why [t] does not satisfy [k], which a message about a wrong-kind
   argument gives after naming the slot. *)
let unsatisfied_because env (t : Ty.t) k =
  match Ty.strip_mode t with
  | Ty.Param p | Ty.Veiled p ->
      if sides_entail p.Ty.of_kind k then
        Printf.sprintf "the type parameter %s has the kind %s, which does not carry the requirements of %s"
          (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)) (quote (Ty.kind_to_string k))
      else
        Printf.sprintf "the type parameter %s has the kind %s, which a type outside %s satisfies"
          (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)) (quote (Ty.kind_to_string k))
  (* Default: a concrete type, the error type included, is named by its side of the axis, or by
     the requirement it declares no match for. *)
  | o -> (
      let v, r = Ty.kind_sides k in
      match ((if is_reference env o then r else v), missing_requirement env o k) with
      | true, Some (tid, _) when Ty.is_bare_literal o ->
          Printf.sprintf
            "a bare literal fixes the parameter to its concept type, which has no home package \
             to declare what %s requires, and the compiler answers only `@kinds$Equal` for a literal; \
             wrap the literal in a type that satisfies it, as `Int(0)` wraps `0`"
            (quote tid.Ty.name)
      | true, Some (tid, _) when not (declared o) ->
          Printf.sprintf
            "%s has no home package, so it satisfies no kind that carries a requirement, as %s \
             does, and the compiler's own verbs on it are no matches; declare a type around it"
            (quote (Ty.to_string o)) (quote tid.Ty.name)
      | true, Some (tid, m) ->
          Printf.sprintf
            "%s, a requirement of the kind %s"
            m (quote tid.Ty.name)
      | _ ->
          Printf.sprintf "%s is %s, and %s takes only %s" (quote (Ty.to_string o))
            (if is_reference env o then "a reference type" else "a value type")
            (quote (Ty.kind_to_string k))
            (if fst (Ty.kind_sides k) then "value types and concept types" else "reference types"))

(* The first type argument of [t] that does not satisfy the kind of the
   parameter it fills, with that parameter's name and kind, among [t]'s
   own arguments: each argument written inside them was checked where it
   was written. *)
let unsatisfied_argument env (t : Ty.t) =
  let params =
    match t with
    | Ty.Named (tid, args) -> (
        match type_info_of_id env tid with
        | Some info -> List.combine (List.map (fun (p : Ty.param) -> (p.name, p.of_kind, p.kind)) info.params) args
        | None -> [])
    | Ty.Intrinsic { namespace; name; args } -> (
        match Intrinsics.find_type namespace name with
        | Some info when List.length info.params = List.length args ->
            List.combine
              (List.mapi (fun i (k, ok) -> (Printf.sprintf "#%d" (i + 1), ok, k)) (List.combine info.params info.of_kinds))
              args
        | _ -> [])
    (* Default: any other type, a new one included, is applied to no parameters. *)
    | _ -> []
  in
  List.find_map
    (fun ((name, of_kind, kind), arg) ->
      match (kind, arg) with
      | Ty.Type_kind, Ty.Type x when not (satisfies env x of_kind) -> Some (name, of_kind, x)
      (* Default: a number, or a type that satisfies [of_kind], is not wrong. *)
      | _ -> None)
    params

let describe_unsatisfied env (t : Ty.t) (pname, of_kind, x) =
  let holder =
    match t with
    | Ty.Intrinsic { namespace; name; _ } -> quote ("@" ^ namespace ^ "$" ^ name)
    (* Default: a declared type is named as written. *)
    | _ -> quote (Ty.to_string t)
  in
  let param =
    if String.length pname > 0 && pname.[0] = '#' then "type parameter " ^ String.sub pname 1 (String.length pname - 1)
    else "parameter " ^ quote pname
  in
  Diagnostic.Cite.spec "generics.md" [ "3.6"; "3.12" ] @@ Printf.sprintf
    "%s does not satisfy the kind %s of the %s of %s: %s"
    (quote (Ty.to_string x)) (quote (Ty.kind_to_string of_kind)) param holder (unsatisfied_because env x of_kind)

(* Report a wrong-kind type: at the argument written explicitly that
   brought the rejected type in, or at [span]. [wrong_kind] never looks
   inside a function type, and neither does [Ty.mentions]. *)
let report_kinds env span (t : Ty.t) (args : (Ty.arg * Span.t) list) =
  let right () = Option.is_none (unsatisfied_argument env t) && Option.is_none (wrong_kind env t) in
  let right = if (requirements env).Env.ready then Types.asked (types env) Types.Right_kinds t right else right () in
  if not right then
  let candidates () = List.filter_map (function Ty.Type x, s -> Some (s, [ x ]) | Ty.Number _, _ -> None) args in
  match unsatisfied_argument env t with
  | Some ((_, _, x) as found) ->
      let at = Option.value ~default:span (supplier ~holds:(fun y -> Ty.same y x) (candidates ())) in
      error env at (describe_unsatisfied env t found)
  | None ->
  match wrong_kind env t with
  | None -> ()
  | Some ({ bad; _ } as found) ->
      let candidates = List.filter_map (function Ty.Type x, s -> Some (s, [ x ]) | Ty.Number _, _ -> None) args in
      error env (Option.value ~default:span (supplier ~holds:(Ty.mentions bad) candidates)) (describe_wrong_kind found)

(* Kinds are known only once every type is defined, so a type found before
   then is checked afterwards, and a kind's requirements once pass 4 has
   built every signature, so a type found before then is checked when
   [install_requirements] runs. *)
let check_kinds env span (t : Ty.t) (args : (Ty.arg * Span.t) list) =
  match Type_table.deferred (Env.types env) with
  | Some deferred -> Queue.push (t, args, span) deferred.kinds
  | None when not (requirements env).Env.ready -> Queue.push (fun () -> report_kinds env span t args) (requirements env).Env.pending
  | None -> report_kinds env span t args

(* An alias's written arguments against the kinds of its own parameters,
   which its target may drop, as `alias Fixed[T Weapon] = Int;` drops `T`
   (generics.md §3.6); the kinds of the target's parameters are checked
   after, unless one of these was reported, so one argument is reported
   once. *)
let check_alias_kinds env span name (params : Ty.param list) (t : Ty.t) (args : (Ty.arg * Span.t) list) =
  let report () =
    let bad =
      List.find_map
        (fun ((p : Ty.param), (arg, at)) ->
          match (p.Ty.kind, arg) with
          | Ty.Type_kind, Ty.Type x when not (satisfies env x p.Ty.of_kind) -> Some (p, x, at)
          (* Default: a number, or a type that satisfies the kind of its parameter, is not wrong. *)
          | _ -> None)
        (List.combine params args)
    in
    match bad with
    | Some (p, x, at) ->
        error env at
          (Diagnostic.Cite.spec "generics.md" [ "3.6"; "3.12" ] @@ Printf.sprintf
             "%s does not satisfy the kind %s of the parameter %s of the alias %s: %s"
             (quote (Ty.to_string x)) (quote (Ty.kind_to_string p.Ty.of_kind)) (quote p.Ty.name) (quote name)
             (unsatisfied_because env x p.Ty.of_kind))
    | None -> report_kinds env span t args
  in
  if (requirements env).Env.ready then report () else Queue.push report (requirements env).Env.pending

