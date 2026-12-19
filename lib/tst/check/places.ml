(* Pass 5: the places a verb writes (effects.md §4.1) -- the binding a
   place is reached through, and whether a verb may write it -- and the
   subject a `!` call writes. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Overloads
open Handlers

(* The binding a place is reached through. A field, an element or a case
   payload of a read-only binding is read-only too (effects.md §4.1). A `!`
   call may name a case read as its subject, but an assignment may not write
   a case read, so only [~cases] follows a case read. *)
let rec place_root ?(cases = false) (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> `Local l
  | T.Expr.Var (T.Name_ref.Global _) -> `Global
  | T.Expr.Var (T.Name_ref.Intrinsic _) | T.Expr.Foreign_global _ -> `Instance
  | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } -> place_root ~cases target
  | T.Expr.Case_read { target; _ } when cases -> place_root ~cases target
  | T.Expr.Invalid -> `Invalid
  (* Default: any other node, a new one included, is not a place. *)
  | _ -> `Not_place

(* effects.md §4.1: a verb writes a place by assigning to it or by making it
   the subject of a `!` call, and a read-only binding admits neither. The
   read-only bindings are every parameter other than `this`, and `this` in a
   method without `mut`. [bang] is true when the write is a `!` call. *)
let check_writable env ctx (e : T.Expr.t) ~bang =
  let say plain because =
    error env e.T.Expr.span
      (if bang then "a `!` call writes its subject, and " ^ because else plain)
  in
  match place_root ~cases:bang e with
  | `Invalid | `Not_place -> ()
  | `Instance when not ctx.writes_instances ->
      say
        "a capability's one instance is written only by an entry point's own body, which holds it as a capability parameter"
        "a capability's one instance is written only by an entry point's own body"
  | `Instance -> ()
  | `Global ->
      say "a package constant is immutable: package scope holds no mutable state"
        "a package constant is immutable"
  | `Local l -> (
      let name = quote l.T.Local.name in
      match find_local ctx l.T.Local.name with
      | Some { role = Parameter; _ } ->
          say
            (Printf.sprintf "%s is a parameter, and a parameter is read-only" name)
            (Printf.sprintf "%s is a parameter, which is read-only" name)
      | Some { role = Block_binder; _ } ->
          say
            (Printf.sprintf "%s is a block's binder, and a binder is read-only" name)
            (Printf.sprintf "%s is a block's binder, which is read-only" name)
      | Some { role = This; _ } when not ctx.is_mut ->
          say "a method that is not `mut` may not write through `this`"
            "`this` is read-only in a method that is not `mut`"
      | _ -> ())

(* The capabilities whose outside handles a `!` call on a value of [t]
   writes, each once (ffi.md §4.1): those it owns, through the fields and
   elements it owns at any depth ([Types.find_map]), and those it reaches
   through an `&`, since a write through a reference writes what it names
   (effects.md §4.4). Ownership is not changed: following an `&` here
   determines only what the call can write. [Types.find_map] expands each type once, so a cycle of
   references ends. *)
let written_handles env (t : Ty.t) =
  let found = ref [] in
  let follow _ (m : Types.member) =
    match m.Types.held with
    | Types.Type_argument -> false
    | Types.Referent -> true
    | Types.Field _ | Types.Case _ | Types.Wrapped | Types.Element _ | Types.Pool_element | Types.Pool_state
    | Types.Pool_events | Types.Argument | Types.Owned | Types.Entry | Types.Block_value ->
        true
  in
  ignore
    (Types.find_map (Type_decls.types env) ~follow
       (fun ~path:_ (t : Ty.t) ->
         (match t with
         | Ty.Named (tid, _) -> (
             match Verbs.handle_owner (Env.verbs env) tid with
             | Some cap when not (List.mem cap !found) -> found := cap :: !found
             | Some _ | None -> ())
         | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error ->
             ());
         None)
       t);
  List.rev !found

(* Whether a `mut` method's `this` of type [t] may write the capability
   [cap] (effects.md §3, §6.2): when it is the capability, or reaches an `&`
   to it through its fields and the references they hold, at any depth.
   [Types.find_map] expands each type once, so a cycle of references ends. *)
let reaches_capability env (t : Ty.t) cap =
  let follow _ (m : Types.member) =
    match m.Types.held with
    | Types.Type_argument -> false
    | Types.Referent -> true
    | Types.Field _ | Types.Case _ | Types.Wrapped | Types.Element _ | Types.Pool_element | Types.Pool_state
    | Types.Pool_events | Types.Argument | Types.Owned | Types.Entry | Types.Block_value ->
        true
  in
  Option.is_some
    (Types.find_map (Type_decls.types env) ~follow
       (fun ~path:_ (t : Ty.t) ->
         match t with
         | Ty.Named (tid, _) when tid = cap -> Some ()
         (* Default: only the capability type itself, `this` or the referent of an `&`, reaches
            it; any other type, a new one included, does not, and [find_map] follows what it
            holds. *)
         | Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _
         | Ty.Veiled _ | Ty.Error ->
             None)
       t)

(* effects.md §3: an outside handle a verb holds, in a local, in a
   temporary a call made, or in an object either owns, it writes only where
   it may write the capability the handle belongs to: in an entry point's
   body holding that capability as a capability parameter, or in a `mut`
   method whose `this` reaches it. A handle reached through `this` is
   written as everything there is, by [check_writable]. *)
let check_handles env ctx (e : T.Expr.t) =
  let held cap =
    (ctx.writes_instances
    && List.exists
         (fun (_, { value = (i : T.Expr.t); _ }) ->
           match Ty.strip_mode i.T.Expr.ty with
           | Ty.Named (tid, _) -> tid = cap
           (* Default: an instance of any other type, a new one included, is not the
              capability's. *)
           | _ -> false)
         ctx.instances)
    ||
    match find_local ctx "this" with
    | Some { role = This; local } when ctx.is_mut -> reaches_capability env local.T.Local.ty cap
    (* Default: outside a `mut` method no `this` reaches a capability writably. *)
    | _ -> false
  in
  (* [holder] names what holds the handles: a local, or the temporary a call
     made, which the verb owns as it owns a local. *)
  let check holder =
    List.iter
      (fun cap ->
        if not (held cap) then
          error env e.T.Expr.span
            (Diagnostic.Cite.spec "effects.md" [ "3" ] @@ Printf.sprintf
               "a `!` call writes its subject, and %s reaches an outside handle of the capability %s, \
                which a verb writes only where it may write that capability: in an entry point's \
                body holding it as a capability parameter, or in a `mut` method whose `this` \
                reaches it"
               holder
               (quote (Ty.to_string (Ty.Named (cap, []))))))
      (written_handles env e.T.Expr.ty)
  in
  match place_root ~cases:true e with
  | `Local l -> (
      match find_local ctx l.T.Local.name with
      | Some { role = This | Parameter | Block_binder; _ } -> ()
      | _ -> check (quote l.T.Local.name))
  | `Not_place -> check "the temporary it is called on"
  | `Instance | `Global | `Invalid -> ()

(* A `!` call runs a `mut` method, which writes its subject: the call is a
   write, exactly as an assignment is (effects.md §4.1). A temporary is no
   binding, so writing one is legal unless it reaches an outside handle
   ([check_handles]). *)
let write_subject env ctx (subject : actual) =
  match subject.arg with
  | Pending.Value e ->
      check_writable env ctx e ~bang:true;
      check_handles env ctx e
  | Pending.Deferred_block _ -> ()
