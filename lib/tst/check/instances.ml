(* Generic instances (sem-D12): the instances pass 5 records as calls resolve to
   generic verbs, how many instances of one declaration count as endless
   recursion, and the rule that a concept type is never storage. *)

open Env
module T = Nodes
module S = Signature

open Context


(* How many instances of one declaration along one chain of instantiations
   are enough to call it recursion without end: `f[T]` calling `f[Pair[T]]`,
   which no program can finish instantiating. Instances are deduplicated by
   their arguments, so a chain that only revisits a fixed set of arguments
   stops growing; only a chain that keeps reaching new arguments gets this
   deep. Uses on separate chains, however many, are not counted together. *)
let instance_limit = 64

(* The first few links of a chain of declarations, outermost first, by
   their names. *)
let describe_chain env links =
  let rec take n = function x :: rest when n > 0 -> x :: take (n - 1) rest | _ -> [] in
  let shown = take 4 links in
  let name id =
    match Verbs.signature (Env.verbs env) id with Some (s : S.t) -> quote s.name | None -> "?"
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

(* The link of a chain that an instance of [s] at [subst], required at
   [at], adds (Provenance). *)
let link (s : S.t) subst at =
  let decl = match s.owner with S.Declared id -> Some id | _ -> None in
  { Provenance.decl; name = s.name; args = binding_args s subst; at }

(* The types that [p]'s argument fills [s]'s type parameters with under
   [subst]: the parameter [p] binds as `T Type`, and each parameter its
   pattern writes, among the parameters [within] mentions when it is given
   (generics.md §3.6). *)
let filled ?within (s : S.t) subst (p : S.param) =
  let mentioned (q : Ty.param) ts = List.exists (fun t -> List.exists (fun (r : Ty.param) -> r.Ty.id = q.Ty.id) (Ty.free_params t)) ts in
  List.filter_map
    (fun (q : Ty.param) ->
      match List.assoc_opt q.id subst with
      | Some (Ty.Type x)
        when Option.fold ~none:true ~some:(mentioned q) within
             && (p.S.binds = Some q || mentioned q [ p.S.pattern ]) ->
          Some x
      | _ -> None)
    s.generics

(* The span of the argument of a call to [s] that supplied a type for which
   [holds] holds ([Type_decls.supplier]), given the call's converted
   arguments, one for each of [s]'s parameters. [None] when no argument of
   this call supplies it, as when a generic verb forwards its own parameter,
   and when the request comes from no call's arguments, as an implicit
   constructor's or a literal's does. *)
let supplier ?within (s : S.t) subst (args : T.Arg.t option list) holds =
  match args with
  | [] -> None
  | _ ->
      if List.length args <> List.length s.params then Call.mismatch s.S.name s.S.params args;
      Type_decls.supplier ~holds
        (List.filter_map
           (fun ((p : S.param), a) ->
             match a with
             | Some (T.Arg.Value e) -> Some (e.T.Expr.span, filled ?within s subst p)
             | Some (T.Arg.Block b) -> Some (b.T.Block.span, filled ?within s subst p)
             | None -> None)
           (List.combine s.params args))

(* Where an instance of [s] reports a concept type it stores: the argument
   the concept type was read from, among the parameters [within] mentions
   when it is given. With [concept], the argument that supplied that
   concept type, or else any argument that supplied one. *)
let concept_origin ?within ?concept (s : S.t) subst args =
  let any = supplier ?within s subst args (fun t -> Option.is_some (Type_decls.concept_in t)) in
  match concept with
  | None -> any
  | Some c -> (
      match supplier ?within s subst args (fun t -> List.exists (Ty.same c) (Type_decls.concepts_in t)) with
      | Some o -> Some o
      | None -> any)

(* The provenance inside an instance of [s] at [subst], required at [at]
   from [env]'s provenance ([Provenance.enter]). A chain begun outside every
   instance has its origin at [origin] when given, else at the argument that
   supplied a concept type, else at [at]. The declaration-site check runs
   without requests, so there the instance is reported in place. *)
let instance_provenance env ?origin ?(args = []) (s : S.t) subst at =
  let l = link s subst at in
  match (Env.instances env).requests with
  | None -> Provenance.Instance { origin = None; chain = [ l ] }
  | Some _ ->
      let origin =
        match origin with Some o -> o | None -> Option.value ~default:at (concept_origin s subst args)
      in
      Provenance.enter (Env.provenance env) l ~origin

let verb_ref (s : S.t) subst =
  { T.Verb_ref.owner = s.owner; name = s.name; signature = s; instance = binding_args s subst }


(* A concept type is never storage (syntax.md §2.8), and a concept type may
   fill a type parameter (generics.md §3.6), so a generic call can make a
   concept type into storage without any written type showing it: `Vector(2,
   3)` builds a `Vector[@concepts$Int]`, and `echo(body)` returns a block.
   The result and the abort type are storage, and so is a storage type in a
   parameter, such as a function value that returns `T`, so an instance
   whose result, abort type or parameter stores a concept type is
   ill-formed, reported at the argument the concept type was read from. *)
let check_result env ?(args = []) (s : S.t) subst at =
  (* A declared type that stores a concept type was reported where the verb
     is declared (Verb_signatures.value_param). *)
  if s.generics = [] then true
  else
  let slots =
    (Type_decls.Stored (Printf.sprintf "the result of %s" (quote s.name)), s.ret)
    :: Option.fold ~none:[]
         ~some:(fun a -> [ (Type_decls.Stored (Printf.sprintf "the abort type of %s" (quote s.name)), a) ])
         s.abort
    @ List.map (fun (p : S.param) -> (Type_decls.Parameter p.S.name, p.S.ty)) s.params
  in
  match List.find_opt (fun (place, raw) -> Option.is_some (Type_decls.rejected place (Ty.subst subst raw))) slots with
  | None -> true
  | Some (place, raw) -> (
      let t = Ty.subst subst raw in
      let concept = Option.map snd (Type_decls.rejected place t) in
      let origin = concept_origin ~within:[ raw ] ?concept s subst args in
      let site = Option.value ~default:at origin in
      let env = Env.within env (instance_provenance env ~origin:site s subst at) in
      match Type_decls.storage env ~roaming:true site place t with
      | Ty.Error -> false
      (* Default: any storage type other than the error type, a new one included, is accepted. *)
      | _ -> true)

(* generics.md §3.6: an instance that puts a reference type where a value
   mould holds only values, or a value type under an `&`, is reported at the
   type's origin, the argument the type was read from: a type passed as a
   value, or the value an inferred type was inferred from. A generic verb that
   only forwards its parameter is never the origin, so the instance is not
   made, and nothing inside it reports the same mistake again. *)
(* generics.md §3.6, §3.12: a type that fills one of [s]'s type
   parameters satisfies the kind of the parameter. A concrete type that does not
   is reported at its origin, the argument it was read from, naming the
   value parameter that reads it and the requirement it lacks. A type parameter of
   the calling body that does not is the body's own mistake, reported where
   the body passes it on, whether or not anything instantiates the body.
   [Some ()] once reported. *)
let unsatisfied env (s : S.t) subst args at =
  List.find_map
    (fun ((p : Ty.param), a) ->
      match (p.Ty.kind, a) with
      | Ty.Type_kind, Ty.Type t when not (Type_decls.satisfies env t p.Ty.of_kind) -> (
          let kind = quote (Ty.kind_to_string p.Ty.of_kind) in
          match t with
          | Ty.Param q | Ty.Veiled q ->
              veiled_error env at
                (Cite.spec "generics.md" [ "3.6"; "3.12" ] @@ Printf.sprintf
                   "this passes the type parameter %s, of kind %s, on to the type parameter %s of \
                    %s, of kind %s, which %s does not satisfy: %s"
                   (quote q.Ty.name) (quote (Ty.kind_to_string q.Ty.of_kind)) (quote p.Ty.name)
                   (quote s.S.name) kind (quote q.Ty.name)
                   (if Type_decls.sides_entail q.Ty.of_kind p.Ty.of_kind then
                      match Requirements.uncarried env q p.Ty.of_kind with
                      | Some ((tid : Ty.type_id), r) ->
                          Printf.sprintf "%s requires no %s, a requirement of the kind %s"
                            (quote (Ty.kind_to_string q.Ty.of_kind)) (quote r) (quote tid.Ty.name)
                      | None ->
                          Printf.sprintf "%s does not carry the requirements of %s"
                            (quote (Ty.kind_to_string q.Ty.of_kind)) kind
                    else Printf.sprintf "a type outside %s satisfies %s" kind (quote (Ty.kind_to_string q.Ty.of_kind))));
              Some ()
          (* Default: a concrete type, a new one included, is reported at its origin. *)
          | _ ->
              let origin = supplier s subst args (fun x -> Ty.same x t) in
              let through =
                List.find_map
                  (fun (sp : S.param) ->
                    if List.exists (fun x -> Ty.same x t) (filled s subst sp) then
                      Some (Printf.sprintf ", read from the argument for the parameter %s" (quote sp.S.name))
                    else None)
                  s.S.params
              in
              error env (Option.value ~default:at origin)
                (Cite.spec "generics.md" [ "3.6"; "3.12" ] @@ Printf.sprintf
                   "%s fills the type parameter %s of %s%s, and does not satisfy its kind %s: %s"
                   (quote (Ty.to_string t)) (quote p.Ty.name) (quote s.S.name)
                   (Option.value ~default:"" through) kind
                   (Type_decls.unsatisfied_because env t p.Ty.of_kind));
              Some ())
      (* Default: a number, or a type that satisfies the kind of the parameter, is not wrong. *)
      | _ -> None)
    (binding_args s subst)

let check_kinds env (s : S.t) subst at (args : T.Arg.t option list) =
  match unsatisfied env s subst args at with
  | Some () -> false
  | None ->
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
      let origin = supplier s subst args (Ty.mentions bad) in
      error env (Option.value ~default:at origin) (Type_decls.describe_wrong_kind f);
      false

(* [request] returns false for an ill-formed instance. A call that builds
   storage out of a concept was already reported, and its instance would
   only report the same error again. A body checked without requests, as a
   generic verb that nothing instantiates is, asks for no instances. *)
let request env ?(args = []) (s : S.t) subst at =
  match (s.owner, (Env.instances env).requests) with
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
          let chain = Provenance.decls (Env.provenance env) @ [ id ] in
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
          else begin
            Stack.push
              {
                p_decl = Names.decl (Env.names env) id;
                p_sig = s;
                p_subst = subst;
                p_at = at;
                p_provenance = instance_provenance env ~args s subst at;
              }
              requests.pending;
            true
          end
        end
        else true
  | _ -> true
