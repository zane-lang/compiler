(* Entry points' capability parameters (effects.md §6.1): which parameter
   of `main` or of an exported lambda is one, the capability types it
   resolves to, and the one instance of each, which the start-up code
   passes. A wrapper parameter's object is made at the top of the body,
   by its type's one capability constructor ([Entry_bodies]). *)

module Cite = Diagnostic.Cite

open Env
module S = Signature

(* The kind of parameter of an entry point its type gives. *)
type resolution =
  (* A capability type: the parameter names its one instance. *)
  | Capability of Ty.t
  (* A wrapper: a type with exactly one capability constructor,
     [constructor]. [capabilities] are the capability types it takes an `&`
     to, one for each of its parameters, in order. *)
  | Wrapper of { capabilities : Ty.t list; constructor : S.t }
  (* A type with several capability constructors, which determines none. *)
  | Ambiguous of S.t list
  | Not_capability

let is_capability env t = Types.is_capability (Type_decls.types env) t

(* The capability type the parameter [p] of a constructor takes an `&` to. *)
let taken env (p : S.param) =
  match p.S.ty with
  | Ty.Reference target when is_capability env target -> Some (Ty.strip_mode target)
  (* Default: an `&` to a type that is no capability, or a parameter of any other type, a new one
     included, takes no capability. *)
  | _ -> None

(* The capability types [s], a constructor of the type [tid], takes, when it
   is a capability constructor: an anonymous one, positional or with fields,
   declared in the home package of its type, with no abort type and at least
   one parameter, whose every parameter is an `&` to a capability type. *)
let capabilities_taken env (tid : Ty.type_id) (s : S.t) =
  match s.S.kind with
  | S.Constructor { member = None; associated = None; _ }
    when s.S.home = S.Package tid.Ty.package && s.S.abort = None && s.S.params <> [] ->
      let taken = List.map (taken env) s.S.params in
      if List.for_all Option.is_some taken then Some (List.filter_map Fun.id taken) else None
  (* Default: a named or a foreign package's constructor, one that aborts or takes nothing, or any other
     verb, a new kind included, makes no wrapper. *)
  | _ -> None

let resolve env (t : Ty.t) =
  match t with
  | (Ty.Named _ | Ty.Intrinsic _) when is_capability env t -> Capability t
  | Ty.Named (tid, []) -> (
      let found =
        List.filter_map
          (fun s -> Option.map (fun taken -> (s, taken)) (capabilities_taken env tid s))
          (Verbs.constructors (Env.verbs env) (Declared_type tid))
      in
      match found with
      | [] -> Not_capability
      | [ (constructor, capabilities) ] -> Wrapper { capabilities; constructor }
      | several -> Ambiguous (List.map fst several))
  (* Default: an `&`, a `^`, a function value, a type with arguments or any other type, a new one
     included, is no capability parameter. *)
  | _ -> Not_capability

(* The capability types a parameter resolves to, each once: none for a
   parameter that is no capability parameter. *)
let resolves_to = function
  | Capability t -> [ t ]
  | Wrapper { capabilities; _ } ->
      List.fold_left (fun kept t -> if List.exists (Ty.same t) kept then kept else kept @ [ t ]) [] capabilities
  | Ambiguous _ | Not_capability -> []

(* The one instance of the capability type [t] (effects.md §2.2): one of
   the compiler's capabilities (§6.6), or a foreign capability's C global
   (ffi.md §5.1). *)
let instance env (t : Ty.t) span : Nodes.Expr.t =
  match Ty.strip_mode t with
  | Ty.Named (tid, []) as named -> (
      match Type_decls.type_info_of_id env tid with
      | Some { definition = Some (Handle h); _ } -> Foreign_decls.instance tid h ~ty:named ~span
      | _ -> Diagnostic.bug ~span "semantics: a capability type has no instance")
  | Ty.Intrinsic _ as i -> (
      match Option.bind (Ty.prim i) (fun (p, _) -> Intrinsics.instance p) with
      | Some spelling -> { Nodes.Expr.node = Nodes.Expr.Var (Nodes.Name_ref.Intrinsic spelling); ty = i; span }
      | None -> Diagnostic.bug ~span "semantics: a capability type has no instance")
  (* Default: only a named or an intrinsic type is a capability type. *)
  | _ -> Diagnostic.bug ~span "semantics: a capability type has no instance"

(* The capability parameters of an entry point whose parameters are
   [params], each with its name, type and the span it was written at, after
   reporting a parameter whose type has several capability constructors
   (effects.md §6.1). Several parameters may resolve to one capability type:
   each then reaches its one instance.
   Each comes back with its index and resolution. [what] names the entry
   point. *)
let classify env ~what (params : (string * Ty.t * Span.t) list) =
  let classified = List.mapi (fun i (name, t, span) -> (i, name, t, span, resolve env t)) params in
  List.iter
    (fun (_, name, _, span, r) ->
      match r with
      | Ambiguous constructors ->
          error env span
            (Cite.spec "effects.md" [ "6.1" ] @@ Printf.sprintf
               "the parameter %s of %s has a type with several constructors that take only `&`s to capability types, %s, so nothing selects one"
               (quote name) what
               (String.concat " and " (List.sort String.compare (List.map (fun s -> quote (S.to_string s)) constructors))))
      | Capability _ | Wrapper _ | Not_capability -> ())
    classified;
  List.map (fun (i, name, t, _, r) -> (i, name, t, r)) classified
