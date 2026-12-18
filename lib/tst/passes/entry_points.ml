(* Entry points' capability parameters (effects.md §6.1): which parameter
   of `main` or of an exported lambda is one, the capability type it
   resolves to, and the one instance of that type, which the start-up code
   passes. A wrapper parameter's object is made at the top of the body,
   by its type's one constructor ([Program] and [Lambdas] place it). *)

module Cite = Diagnostic.Cite

open Env
module S = Signature

(* The kind of parameter of an entry point its type gives. *)
type resolution =
  (* A capability type: the parameter names its one instance. *)
  | Capability of Ty.t
  (* A wrapper of a capability type: a type with exactly one constructor
     that is not an associated function, whose only parameter is an `&` to
     the capability type and which declares no abort type. [constructor] is
     that constructor, which the body's start calls in the form it is
     declared in. *)
  | Wrapper of { wrapper : Ty.t; capability : Ty.t; constructor : S.t }
  (* A type with constructors from `&`s to two capability types, which
     resolves to neither. *)
  | Ambiguous of Ty.t * Ty.t
  | Not_capability

let is_capability env t = Types.is_capability (Type_decls.types env) t

(* The capability type a constructor takes an `&` to as its only parameter. *)
let from_capability env (s : S.t) =
  match s.S.params with
  | [ { S.ty = Ty.Reference target; _ } ] when is_capability env target -> Some (Ty.strip_mode target)
  (* Default: any other parameter list, an `&` to a type that is no capability or a new kind
     of type included, makes no wrapper's constructor. *)
  | _ -> None

let constructors env (t : Ty.t) =
  match t with
  | Ty.Named (tid, []) ->
      List.filter
        (fun (s : S.t) -> match s.S.kind with S.Constructor { associated = None; _ } -> true | _ -> false)
        (Verbs.constructors (Env.verbs env) (Declared_type tid))
  (* Default: only a named type without arguments declares the constructors a wrapper has; any other
     type, a new one included, is no wrapper. *)
  | _ -> []

let resolve env (t : Ty.t) =
  match t with
  | (Ty.Named _ | Ty.Intrinsic _) when is_capability env t -> Capability t
  | Ty.Named _ -> (
      let ctors = constructors env t in
      match (ctors, List.sort_uniq compare (List.filter_map (from_capability env) ctors)) with
      | [ ({ S.abort = None; _ } as s) ], _ -> (
          match from_capability env s with Some c -> Wrapper { wrapper = t; capability = c; constructor = s } | None -> Not_capability)
      | _, a :: b :: _ -> Ambiguous (a, b)
      | _ -> Not_capability)
  (* Default: an `&`, a `^`, a function value or any other type, a new one included, is no capability
     parameter. *)
  | _ -> Not_capability

(* The capability type a parameter resolves to, if it is a capability
   parameter. *)
let resolves_to = function
  | Capability t | Wrapper { capability = t; _ } -> Some t
  | Ambiguous _ | Not_capability -> None

(* The one instance of the capability type [t] (effects.md §2.2): the
   console's, the runtime's or the filesystem's, or a foreign capability's
   C global (ffi.md §5.1). *)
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
   reporting two that resolve to the same capability type, at the second,
   and a parameter whose type resolves to neither of two (effects.md §6.1).
   Each comes back with its index and resolution. [what] names the entry
   point. *)
let classify env ~what (params : (string * Ty.t * Span.t) list) =
  let classified = List.mapi (fun i (name, t, span) -> (i, name, t, span, resolve env t)) params in
  List.iter
    (fun (_, name, _, span, r) ->
      match r with
      | Ambiguous (a, b) ->
          error env span
            (Cite.spec "effects.md" [ "6.1" ] @@ Printf.sprintf
               "the parameter %s of %s has a type with constructors from `&`s to two capability types, %s and %s, so it resolves to neither"
               (quote name) what (quote (Ty.to_string a)) (quote (Ty.to_string b)))
      | Capability _ | Wrapper _ | Not_capability -> ())
    classified;
  let seen = Hashtbl.create 4 in
  List.iter
    (fun (_, name, _, span, r) ->
      Option.iter
        (fun c ->
          let key = Ty.to_string c in
          match Hashtbl.find_opt seen key with
          | Some earlier ->
              error env span
                (Cite.spec "effects.md" [ "6.1" ] @@ Printf.sprintf
                   "the parameters %s and %s of %s both resolve to the capability type %s, which has one instance"
                   (quote earlier) (quote name) what (quote key))
          | None -> Hashtbl.replace seen key name)
        (resolves_to r))
    classified;
  List.map (fun (i, name, t, _, r) -> (i, name, t, r)) classified
