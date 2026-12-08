(* Generic instances (D12): the instances pass 5 records as calls resolve to
   generic verbs, how many instances of one declaration count as endless
   recursion, and the rule that a concept type is never storage. *)

open Env
module T = Nodes
module S = Signature

open Context


(* How many instances of one declaration along one chain of instantiations
   are enough to call it recursion without end: `f<T>` calling `f<Pair<T>>`,
   which no program can finish instantiating. Instances are deduplicated by
   their arguments, so a chain that only revisits a fixed set of arguments
   stops growing; only a chain that keeps reaching new arguments gets this
   deep. Uses on separate chains, however many, are not counted together. *)
let instance_limit = 64

(* The first few links of a chain, outermost first, by the names of their
   declarations. *)
let describe_chain env chain =
  let rec take n = function x :: rest when n > 0 -> x :: take (n - 1) rest | _ -> [] in
  let links = List.rev chain in
  let shown = take 4 links in
  let name id =
    match Verbs.signature env.verbs id with Some (s : S.t) -> quote s.name | None -> "?"
  in
  String.concat ", " (List.map name shown) ^ if List.length links > List.length shown then ", ..." else ""

let binding_args (s : S.t) (subst : Ty.subst) =
  List.map
    (fun (p : Ty.param) ->
      ( p,
        match List.assoc_opt p.id subst with
        | Some a -> a
        | None -> Type_decls.param_arg p ))
    s.generics

let describe_link (s : S.t) subst =
  Printf.sprintf "in %s with %s" (quote s.name)
    (String.concat ", "
       (List.map (fun ((p : Ty.param), a) -> p.name ^ " = " ^ Ty.arg_to_string a) (binding_args s subst)))

let describe_instance (s : S.t) subst at = Printf.sprintf "%s, required at %s" (describe_link s subst) (where at)

(* Where an instance requested at [at] reports its errors, and the path
   from there: the origin of the chain it extends, or outside every
   instance [origin], the argument a concept type was read from, falling
   back to [at] itself (generics.md §3.6, §3.8). *)
let origin_and_path ?origin requests (s : S.t) subst at =
  match !(requests.current_path) with
  | Some (origin, path) ->
      (origin, path @ [ Printf.sprintf "which calls %s at %s, %s" (quote s.name) (where at) (describe_link s subst) ])
  | None -> (Option.value ~default:at origin, [ describe_link s subst ])

(* The span of the argument that [s]'s type parameter [bad] was read from,
   given the call's converted arguments, one for each of [s]'s parameters: a
   `T Type` argument for it, or a value or block whose parameter's type
   writes it (generics.md §3.6). [None] when no argument of this call fixes
   it, as when a generic verb forwards its own parameter, and when the
   request comes from no call's arguments, as an implicit constructor's or a
   literal's does. *)
let origin_of (s : S.t) (args : T.Arg.t option list) (reads : S.param -> bool) =
  match args with
  | [] -> None
  | _ ->
      if List.length args <> List.length s.params then Call.mismatch s.S.name s.S.params args;
      List.find_map
        (fun ((p : S.param), a) ->
          match a with
          | Some (T.Arg.Value e) when reads p -> Some e.T.Expr.span
          | Some (T.Arg.Block b) when reads p -> Some b.T.Block.span
          | _ -> None)
        (List.combine s.params args)

(* Whether [p]'s argument fixes a type parameter of [s] that [subst] fills
   with a type for which [bad] holds, among the parameters [within]
   mentions when it is given. *)
let reads_bad ?within (s : S.t) subst bad (p : S.param) =
  let considered (q : Ty.param) =
    match within with
    | None -> true
    | Some ts -> List.exists (fun t -> List.exists (fun (r : Ty.param) -> r.Ty.id = q.Ty.id) (Ty.free_params t)) ts
  in
  List.exists
    (fun (q : Ty.param) ->
      considered q
      &&
      match List.assoc_opt q.id subst with
      | Some (Ty.Type x) ->
          bad x && (p.S.binds = Some q || List.exists (fun r -> r.Ty.id = q.id) (Ty.free_params p.S.pattern))
      | _ -> false)
    s.generics

(* Where an instance of [s] reports a concept type it stores: the argument
   the concept type was read from, among the parameters [within] mentions
   when it is given. With [concept], the argument that supplied that
   concept type, or else any argument that supplied one. *)
let concept_origin ?within ?concept (s : S.t) subst args =
  let any = origin_of s args (reads_bad ?within s subst (fun t -> Option.is_some (Type_decls.concept_in t))) in
  match concept with
  | None -> any
  | Some c -> (
      let supplies t = List.exists (Ty.same c) (Type_decls.concepts_in t) in
      match origin_of s args (reads_bad ?within s subst supplies) with Some o -> Some o | None -> any)

(* Runs [f], which types an instance at once instead of from the queue, as a
   generic subscript's body is typed where a call reaches it: the instance
   extends the chain it is asked for in, and reports its errors at that
   chain's origin. The declaration-site check runs without requests, so
   there the checker notes the instance only. *)
let in_instance env ?(args = []) (s : S.t) subst at f =
  match env.instances.requests with
  | None -> with_note env (describe_instance s subst at) f
  | Some requests ->
      let origin, path = origin_and_path ?origin:(concept_origin s subst args) requests s subst at in
      let saved = !(requests.current_path) in
      requests.current_path := Some (origin, path);
      Fun.protect ~finally:(fun () -> requests.current_path := saved) @@ fun () ->
      at_origin env origin @@ fun () -> with_note env (describe_path path) f

let verb_ref (s : S.t) subst =
  { T.Verb_ref.owner = s.owner; name = s.name; signature = s; instance = binding_args s subst }


(* A concept type is never storage (syntax.md §2.8), and a concept type may
   fill a type parameter (generics.md §3.6), so a generic call can make a
   concept type into storage without any written type showing it: `Vector(2,
   3)` builds a `Vector<@concepts$Int>`, and `echo(body)` returns a block.
   The result and the abort type are storage, and so is a storage type in a
   parameter, such as a function value that returns `T`, so an instance
   whose result, abort type or parameter stores a concept type is
   ill-formed, reported at the argument the concept type was read from. *)
let check_result env ?(args = []) (s : S.t) subst at =
  (* A declared type that stores a concept type was reported where the verb
     is declared (Verb_signatures.check_concepts). *)
  if s.generics = [] then true
  else
  let stored t = List.map (fun c -> (t, c)) (Type_decls.concepts_in t) in
  let slots =
    (Printf.sprintf "the result of %s is" (quote s.name), s.ret, stored)
    :: Option.fold ~none:[] ~some:(fun a -> [ (Printf.sprintf "the abort type of %s is" (quote s.name), a, stored) ]) s.abort
    @ List.map (fun (p : S.param) -> (Printf.sprintf "the parameter %s holds" (quote p.S.name), p.S.ty, Type_decls.param_concepts)) s.params
  in
  let failing (slot, raw, found) =
    match found (Ty.subst subst raw) with (t, c) :: _ -> Some (slot, raw, t, c) | [] -> None
  in
  match List.find_map failing slots with
  | None -> true
  | Some (slot, raw, t, c) ->
      let held =
        if Ty.same t c then Printf.sprintf "%s the concept type %s, which" slot (quote (Ty.to_string c))
        else
          Printf.sprintf "%s %s, which holds the concept type %s, and a concept type" slot
            (quote (Ty.to_string t)) (quote (Ty.to_string c))
      in
      let origin = concept_origin ~within:[ raw ] ~concept:c s subst args in
      error env (Option.value ~default:at origin)
        (Printf.sprintf "%s is never storage (%s)" held (describe_link s subst));
      false

(* generics.md §3.6: an instance that puts a reference type where a value
   mould holds only values, or a value type under an `&`, is reported at the
   type's origin, the argument the type was read from: a type passed as a
   value, or the value an inferred type was inferred from. A generic verb that
   only forwards its parameter is never the origin, so the instance is not
   made, and nothing inside it reports the same mistake again. *)
let check_kinds env (s : S.t) subst at (args : T.Arg.t option list) =
  let instantiated = List.map (fun (p : S.param) -> (p, Ty.subst subst p.S.ty)) s.params in
  (* A subscript's result is a place, and a constructor's is the value it
     builds: neither hands back a borrow. *)
  let returns = match s.kind with S.Subscript | S.Constructor _ -> false | _ -> true in
  let found =
    List.find_map
      (fun (slot, top, raw, t) ->
        match Type_decls.filled_references env raw t with
        | (bad, kind) :: _ -> Some { Type_decls.path = [ slot ]; bad; slot = kind }
        | [] -> (
            match Type_decls.bare_results env ~top raw t with
            | bad :: _ -> Some { Type_decls.path = [ slot ]; bad; slot = Type_decls.Bare_result }
            | [] -> Type_decls.wrong_kind env (Ty.strip_mode t)))
      (((Printf.sprintf "the result of %s" (quote s.name), returns, s.ret, Ty.subst subst s.ret)
       :: Option.fold ~none:[]
            ~some:(fun a -> [ (Printf.sprintf "the abort type of %s" (quote s.name), true, a, Ty.subst subst a) ])
            s.abort)
      @ List.map
          (fun ((p : S.param), t) ->
            (Printf.sprintf "the parameter %s" (quote p.S.name), false, p.S.ty, t))
          instantiated)
  in
  match found with
  | None -> true
  | Some ({ Type_decls.bad; _ } as f) ->
      let origin =
        origin_of s args (reads_bad s subst (fun x -> Ty.same (Ty.strip_mode x) (Ty.strip_mode bad)))
      in
      error env (Option.value ~default:at origin) (Type_decls.describe_wrong_kind f);
      false

(* [request] returns false for an ill-formed instance. A call that builds
   storage out of a concept was already reported, and its instance would
   only report the same error again. A body checked without requests, as a
   generic verb that nothing instantiates is, asks for no instances. *)
let request env ?(args = []) (s : S.t) subst at =
  match (s.owner, env.instances.requests) with
  | _ when not (check_result env ~args s subst at) -> false
  | _ when s.generics <> [] && not (check_kinds env s subst at args) -> false
  | S.Declared id, Some requests when s.generics <> [] ->
      let bound = binding_args s subst in
      if List.exists (fun (_, a) -> Ty.arg_contains_error a) bound then true
      else
        let key =
          string_of_int id ^ ":"
          ^ String.concat "," (List.map (fun (_, a) -> Ty.arg_to_string a) bound)
        in
        if not (Hashtbl.mem requests.instance_keys key || Hashtbl.mem requests.runaway id) then begin
          Hashtbl.add requests.instance_keys key ();
          Hashtbl.replace requests.instantiated id ();
          let chain = id :: !(requests.current_chain) in
          let count = List.length (List.filter (Int.equal id) chain) in
          if count > instance_limit then begin
            (* Reported once: the instances still waiting on this
               declaration request no more instances of it. *)
            Hashtbl.replace requests.runaway id ();
            error_here env at
              (Printf.sprintf
                 "%s is instantiated more than %d times along one chain of instantiations, \
                  which begins %s; its calls to itself never reach a fixed set"
                 (quote s.name) instance_limit (describe_chain env chain));
            true
          end
          else
            let origin, path = origin_and_path ?origin:(concept_origin s subst args) requests s subst at in
            Stack.push
              {
                p_decl = Names.decl env.names id;
                p_sig = s;
                p_subst = subst;
                p_at = at;
                p_chain = !(requests.current_chain);
                p_origin = origin;
                p_path = path;
              }
              requests.pending;
            true
        end
        else true
  | _ -> true
