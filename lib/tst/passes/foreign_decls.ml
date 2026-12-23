(* The C interface's declarations, checked once every signature is known
   (spec ffi.md §3, §4, docs/design/ffi.md ffi-F7): each foreign handle's C type
   and C functions, each handle type's [handle_kind], and each foreign verb against
   the declaration of its C function in its package's interface headers, as
   the build's target sees them.

   Pass 4 runs this last, since a handle's [handle_kind] is read from the
   foreign verbs that return it, and a verb's handles are checked against
   their [handle_kind]s. The results go into pass 4's tables: each handle
   type's [handle_kind] and, for an outside handle, the foreign capability
   it belongs to, and each foreign verb's C function and the state outside
   the program it reads and writes (§5.2). A foreign capability's global
   and start-up function are checked with its declaration ([check_handle]). *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module S = Signature
module C = C_interface
module F = Nodes.Foreign

let interface env pkg = Option.value ~default:C.empty (Env.interface env pkg)

(* ---------------------------------------------------------------------- *)
(* Handles                                                                *)
(* ---------------------------------------------------------------------- *)

(* The foreign handle a type names, as written in a foreign verb: bare,
   or the `^` of a result. *)
let handle_of env (t : Ty.t) =
  match Ty.strip_mode t with
  | Ty.Named (tid, []) -> (
      match Type_decls.type_info_of_id env tid with
      | Some { definition = Some (Handle h); _ } -> Some (tid, h)
      | _ -> None)
  (* Default: only a named type can be a foreign handle; any other type, a new one included, is not
     one, and the crossing check rejects it. *)
  | _ -> None

let is_capability = Nodes.Handle.is_capability

(* Whether [t], its mode looked through, is a type whose objects C may hold
   (packages.md §8.5): a reference struct or variant, or a distinct type of
   one, so never a foreign handle. Lowering decides it by the same rule
   (Cgt.Lower_foreign.c_held). An
   exported lambda gives C an owner of one, borrows one C passes, and ends
   one C gives back. *)
let rec c_held ?(seen = []) env (t : Ty.t) =
  let t = Ty.strip_mode t in
  match t with
  | Ty.Named (tid, args) when not (List.mem tid seen) -> (
      match Type_decls.type_info_of_id env tid with
      | Some { definition = Some (Distinct rhs); params; _ } ->
          c_held ~seen:(tid :: seen) env (Ty.instantiate params args rhs)
      | Some { definition = Some (Struct _ | Variant _); _ } -> Type_decls.is_reference env t
      | _ -> false)
  (* Default: only a named type can be a reference type C holds; any other type, a new one included,
     is not held, the answer lowering's [c_held] gives too. *)
  | _ -> false

(* The struct a handle's `cType` names in [iface], by its identity: a typedef
   of a struct, or the tag of a struct, that an interface header declares,
   completely or not, or that a header included by an interface header
   declares (§4.1). *)
let record_of iface c_type =
  match List.assoc_opt c_type iface.C.typedefs with
  | Some (C.Record { union = false; name }) -> Some name
  | Some _ -> None
  | None -> (
      let tagged = "struct " ^ c_type in
      match List.assoc_opt tagged iface.C.records with
      | Some { C.union = false; declared = true; _ } -> Some tagged
      | _ -> (
          match List.assoc_opt c_type iface.C.reached with
          | Some name -> Some name
          | None -> List.assoc_opt tagged iface.C.reached))

(* A pointer to [record], `const` or not. *)
(* Whether [t], its mode looked through, is a reference type that is
   neither a foreign handle nor a foreign capability: the type of a foreign
   method's subject that crosses as a context (ffi.md §3.8). *)
let is_context env (t : Ty.t) = handle_of env t = None && Type_decls.is_reference env (Ty.strip_mode t)

(* The C type a context crosses as (§3.3): `void *` or `const void *`. C
   never reads or writes through a context, so the qualifier changes
   nothing on Zane's side, and the glue hands the callback the pointer
   C passed whichever way C declares it. *)
let void_pointer = function C.Pointer { pointee = C.Void; _ } -> true | _ -> false

let pointer_to ~const record = C.Pointer { const; pointee = C.Record { union = false; name = record } }

(* ---------------------------------------------------------------------- *)
(* The foreign verbs of the build                                         *)
(* ---------------------------------------------------------------------- *)

(* A foreign verb: its declaration, its C symbol, where its parameters and
   result are written, and its signature. *)
type verb = {
  decl : decl;
  symbol : N.Name.t;
  this_span : Span.t option;
  (* The parameters after the subject, as written. *)
  written : N.Param.t list;
  param_spans : Span.t list;
  ret : N.Ret_type.t;
  signature : S.t;
}

let foreign_verbs env =
  List.concat_map
    (fun pkg_name ->
      List.filter_map
        (fun (d : decl) ->
          let found symbol this_span params ret =
            Option.map
              (fun signature ->
                {
                  decl = d;
                  symbol;
                  this_span;
                  written = params;
                  param_spans = List.map (fun (p : N.Param.t) -> p.N.Param.type_.N.Param_type.span) params;
                  ret;
                  signature;
                })
              (Verbs.signature (Env.verbs env) d.id)
          in
          match d.kind with
          | Verb { N.Verb_decl.node = N.Verb_decl.Func { foreign = Some symbol; params; ret_type; _ }; _ } ->
              found symbol None params ret_type
          | Verb { N.Verb_decl.node = N.Verb_decl.Meth { foreign = Some symbol; this_type; params; ret_type; _ }; _ } ->
              found symbol (Some this_type.N.Type_expr.span) params ret_type
          | _ -> None)
        (List.rev (package env pkg_name).decls))
    (Names.package_order (Env.names env))

(* The handle type of the verb's subject, when the verb is a method on a
   handle. *)
let subject_handle env (v : verb) =
  match (v.signature.S.kind, v.signature.S.params) with
  | S.Method, this_ :: _ -> handle_of env this_.S.ty
  | _ -> None

let on_capability env v =
  match subject_handle env v with Some (_, h) -> is_capability h | None -> false

(* The foreign capability whose outside state the verb's subject reaches:
   the capability itself, or the capability an outside handle belongs to (§4.1).
   [owners] gives each outside handle type's capability. *)
let reached_capability env owners v =
  match subject_handle env v with
  | Some (tid, h) when is_capability h -> Some tid
  | Some (tid, _) -> owners tid
  | None -> None

let on_outside env owners v = reached_capability env owners v <> None

(* The type of the verb's context (§3.8), when the verb is a method on one. *)
let context_of env (v : verb) =
  match (v.signature.S.kind, v.signature.S.params) with
  | S.Method, this_ :: _ when is_context env this_.S.ty -> Some this_.S.ty
  | _ -> None

(* Whether the verb is a method on a context whose type holds a foreign
   capability or an outside handle in a field (§5.2). Each handle type's
   [handle_kind] is known by then ([kinds]). A generic verb's context may
   hold one only as an instance's type argument, which lowering tests again
   for each instance (Cgt.Lower_foreign.at_instance). *)
let holds_outside env t =
  let outside tid =
    match Verbs.handle_kind (Env.verbs env) tid with
    | Some (Nodes.Decl.Capability | Nodes.Decl.Outside _) -> true
    | Some Nodes.Decl.Data | None -> false
  in
  Types.holds_outside (Type_decls.types env) ~outside t

(* Whether the C type that [t] crosses as depends on an argument of the
   parameterized package that declares it: [t], or a member it stores,
   however deep, is a type or an array length that the package's parameter
   stands for. Where the package is checked as it is declared (packages.md
   §2.6), such a type is left to each instance, whose types hold the
   arguments. *)
let left_to_instances env t =
  Types.exists (Type_decls.types env) ~follow:Types.stored (fun t -> Ty.contains_error t || Ty.free_params t <> []) t

let on_holding_context env v = match context_of env v with Some t -> holds_outside env t | None -> false

(* ---------------------------------------------------------------------- *)
(* Kinds                                                                  *)
(* ---------------------------------------------------------------------- *)

(* Each handle type's [handle_kind] (§4.1, §4.2): a capability when it is
   declared with `#extern`; otherwise outside state when the foreign verbs
   that make it are methods on a foreign capability or on an outside
   handle, and program state when none of them are. Outside handles are
   found to a fixed point, since one is made from another. An outside
   handle belongs to the capability whose method makes it, or to the
   capability the handle it is made from belongs to; a type that would belong to two,
   or that one foreign verb makes as outside state and another as program
   state, is rejected. *)
let kinds env (tables : verbs) verbs =
  let owners = tables.handle_owners in
  let handles =
    Type_table.fold_type_infos
      (fun _ (info : type_info) acc ->
        match info.definition with
        | Some (Handle h) when is_capability h ->
            Hashtbl.replace tables.handle_kinds info.tid Nodes.Decl.Capability;
            acc
        | Some (Handle _) -> info :: acc
        | _ -> acc)
      (Env.types env) []
    |> List.sort (fun (a : type_info) b -> compare a.decl.id b.decl.id)
  in
  (* A method on a context settles no [handle_kind], since what the context
     reaches follows from the [handle_kind] of each field's type. Such a
     method makes a data handle only ([check_maker]), and a handle type that
     no other foreign verb makes is a data handle. *)
  let makers (info : type_info) =
    List.filter
      (fun v ->
        match handle_of env v.signature.S.ret with
        | Some (tid, _) -> tid = info.tid && context_of env v = None
        | None -> false)
      verbs
  in
  let rec settle () =
    let changed =
      List.fold_left
        (fun changed (info : type_info) ->
          if Hashtbl.mem owners info.tid then changed
          else
            match List.find_map (reached_capability env (Hashtbl.find_opt owners)) (makers info) with
            | Some cap ->
                Hashtbl.replace owners info.tid cap;
                true
            | None -> changed)
        false handles
    in
    if changed then settle ()
  in
  settle ();
  List.iter
    (fun (info : type_info) ->
      let outside, data = List.partition (on_outside env (Hashtbl.find_opt owners)) (makers info) in
      let kind =
        match (outside, data) with
        | _ :: _, [] -> (
            match Hashtbl.find_opt owners info.tid with
            | Some cap -> Nodes.Decl.Outside cap
            | None -> Diagnostic.bug "foreign: an outside handle belongs to no foreign capability")
        | [], _ -> Nodes.Decl.Data
        | o :: _, d :: _ ->
            error env info.decl.span
              (Cite.spec "ffi.md" [ "4.2" ] @@ Printf.sprintf
                 "%s is made by %s, a method on a foreign capability or an outside handle, and by %s, which is not one: \
                  the handle would be outside state and program state at once"
                 (quote info.tid.Ty.name) (quote o.signature.S.name) (quote d.signature.S.name));
            Nodes.Decl.Data
      in
      let is_outside = match kind with Nodes.Decl.Outside _ -> true | Nodes.Decl.Capability | Nodes.Decl.Data -> false in
      if is_outside then begin
        let caps =
          List.sort_uniq compare (List.filter_map (reached_capability env (Hashtbl.find_opt owners)) outside)
        in
        match caps with
        | a :: b :: _ ->
            error env info.decl.span
              (Cite.spec "ffi.md" [ "4.2" ] @@ Printf.sprintf
                 "%s would belong to two foreign capabilities, %s and %s: an outside handle's state is part of one capability's"
                 (quote info.tid.Ty.name) (quote a.Ty.name) (quote b.Ty.name))
        | _ -> ()
      end
      else Hashtbl.remove owners info.tid;
      Hashtbl.replace tables.handle_kinds info.tid kind)
    handles

(* ---------------------------------------------------------------------- *)
(* A handle's C type and C functions                                      *)
(* ---------------------------------------------------------------------- *)

(* `cType` names a struct that an interface header declares, and `free` and
   `set` name C functions of the interface headers that take non-`const`
   pointers to that struct and return nothing (§4.1). *)
let rec check_handle env (info : type_info) (h : Nodes.Handle.t) =
  let iface = interface env info.decl.package in
  let at = info.decl.span in
  match record_of iface h.Nodes.Handle.c_type with
  | Some record when is_capability h -> check_extern env info h record
  | None ->
      (* A `cType` that is not a C identifier is reported where it is written. *)
      if Type_decls.is_c_identifier h.Nodes.Handle.c_type then
        error env at
          (Cite.spec "ffi.md" (if is_capability h then [ "5.1" ] else [ "4.1" ]) @@ Printf.sprintf
             "no interface header of %s, nor a header one includes, declares %s as a struct, or as a typedef of one, which a %s's \
              `cType` names"
             (quote info.decl.package) (quote h.Nodes.Handle.c_type)
             (if is_capability h then "capability" else "handle"))
  | Some record ->
      (* The result is `void` or an integer, such as a status, which Zane
         ignores. *)
      let check role name arity =
        let writable = pointer_to ~const:false record in
        let fits = function
          | C.Function { params; result = C.Void | C.Int _; variadic = false } ->
              params = List.init arity (fun _ -> writable)
          | _ -> false
        in
        match List.assoc_opt name iface.C.functions with
        | None ->
            error env at
              (Cite.spec "ffi.md" [ "4.1" ] @@ Printf.sprintf "no interface header of %s declares the %s %s as a function"
                 (quote info.decl.package) role (quote name))
        | Some f when not (fits f.C.ty) ->
            error env at
              (Cite.spec "ffi.md" [ "4.1" ] @@ Printf.sprintf "the %s %s is %s; it takes %s and returns `void` or an integer, which is ignored"
                 role (quote name) (quote (C.to_string f.C.ty))
                 (if arity = 1 then "one non-`const` pointer to the handle's C type"
                  else "two non-`const` pointers to the handle's C type"))
        | Some _ -> ()
      in
      Option.iter (fun f -> check "free function" f 1) h.Nodes.Handle.free;
      Option.iter (fun s -> check "setter" s 2) h.Nodes.Handle.set

(* A foreign capability's global and start-up function (§5.1): the global
   is defined by the package's C code with external linkage, declared by
   an interface header with the type's C type, and is neither thread-local
   nor `const`; the start-up function takes one non-`const` pointer to the
   C type and returns `void`, since it reports no failure. *)
and check_extern env (info : type_info) (h : Nodes.Handle.t) record =
  let iface = interface env info.decl.package in
  let at = info.decl.span in
  let owner = info.decl.package in
  let fail message = error env at (Cite.spec "ffi.md" [ "5.1" ] message) in
  Option.iter
    (fun { Nodes.Handle.global = name; init } ->
      (match List.assoc_opt name iface.C.variables with
      | (None | Some { C.external_ = false; _ }) when Type_decls.is_c_identifier name ->
          fail (Printf.sprintf "no interface header of %s declares a global %s with external linkage" (quote owner) (quote name))
      | None | Some { C.external_ = false; _ } -> ()
      | Some _ when not (List.mem_assoc name iface.C.defined) ->
          fail
            (Printf.sprintf
               "no C source of %s defines %s, which its interface header declares: a foreign capability names a global the package's C code defines"
               (quote owner) (quote name))
      | Some { C.thread_local = true; _ } ->
          fail
            (Printf.sprintf "%s is thread-local, a separate object on each thread, and a call that reaches it may run on any thread"
               (quote name))
      | Some { C.constant = true; C.ty; _ } ->
          fail
            (Printf.sprintf "%s is a `const` %s, and %s's global is a %s, which a `mut` method writes" (quote name)
               (quote (C.to_string ty)) (quote info.tid.Ty.name) (quote h.Nodes.Handle.c_type))
      | Some { C.ty = C.Record { union = false; name = r }; _ } when r = record -> ()
      | Some { C.ty; _ } ->
          fail
            (Printf.sprintf "%s is a %s, and %s's global is a %s" (quote name) (quote (C.to_string ty)) (quote info.tid.Ty.name)
               (quote h.Nodes.Handle.c_type)));
      Option.iter
        (fun init ->
          let writable = pointer_to ~const:false record in
          match List.assoc_opt init iface.C.functions with
          | None when Type_decls.is_c_identifier init ->
              fail (Printf.sprintf "no interface header of %s declares the start-up function %s as a function" (quote owner) (quote init))
          | None -> ()
          | Some { C.ty = C.Function { params = [ p ]; result = C.Void; variadic = false }; _ } when p = writable -> ()
          | Some f ->
              fail
                (Printf.sprintf
                   "the start-up function %s is %s; it takes one non-`const` pointer to the capability's C type and returns `void`, since it reports no failure"
                   (quote init) (quote (C.to_string f.C.ty))))
        init)
    h.Nodes.Handle.extern

(* Two foreign capability types whose globals are one C object (§5.1): the
   same variable in one package, named directly or through an alias. A
   package's C symbols belong to it (§2.5), so another package's global of
   that name is another object. *)
let check_globals env =
  let seen = Hashtbl.create 8 in
  List.iter
    (fun (info : type_info) ->
      match info.definition with
      | Some (Handle { Nodes.Handle.extern = Some { global; _ }; _ }) -> (
          let defined = (interface env info.decl.package).C.defined in
          let key = (info.tid.Ty.package, Option.value (List.assoc_opt global defined) ~default:global) in
          match Hashtbl.find_opt seen key with
          | Some ((earlier : type_info), earlier_global) when earlier_global = global ->
              error env info.decl.span
                (Cite.spec "ffi.md" [ "5.1" ] @@ Printf.sprintf
                   "%s names the global %s, which the foreign capability %s already names: two capability types would reach one C object"
                   (quote info.tid.Ty.name) (quote global) (quote earlier.tid.Ty.name))
          | Some ((earlier : type_info), earlier_global) ->
              error env info.decl.span
                (Cite.spec "ffi.md" [ "5.1" ] @@ Printf.sprintf
                   "%s names the global %s, and the foreign capability %s names %s, which is the same C object through an alias: two capability types would reach one C object"
                   (quote info.tid.Ty.name) (quote global) (quote earlier.tid.Ty.name) (quote earlier_global))
          | None -> Hashtbl.replace seen key (info, global))
      | _ -> ())
    (Type_table.fold_type_infos (fun _ info acc -> info :: acc) (Env.types env) []
    |> List.sort (fun (a : type_info) b -> compare a.decl.id b.decl.id))

(* ---------------------------------------------------------------------- *)
(* Types at the boundary                                                  *)
(* ---------------------------------------------------------------------- *)

(* The primitives that cross as numbers (§3.3): the scalar primitives and
   [U8], the byte primitive, whose full-width C types are the 8-bit
   integer types. *)
type scalar = U8 | I32 | I64 | F32 | F64

(* The C form a Zane type takes when it is passed to C (§3.3). *)
type crossing =
  | Scalar of scalar
  | Bool
  | Unit
  | Bytes
  | Array of scalar * int
  | Span of Ty.t
  | Value of Ty.type_id * (string * Ty.t) list
  | Handle of Ty.type_id * Nodes.Handle.t
  | Function of Ty.verb

let scalar_of t =
  match Ty.prim t with
  | Some (Intrinsic.U8, []) -> Some U8
  | Some (Intrinsic.I32, []) -> Some I32
  | Some (Intrinsic.I64, []) -> Some I64
  | Some (Intrinsic.F32, []) -> Some F32
  | Some (Intrinsic.F64, []) -> Some F64
  | _ -> None

let scalar_name s =
  Intrinsic.prim_text
    (match s with
    | U8 -> Intrinsic.U8
    | I32 -> Intrinsic.I32
    | I64 -> Intrinsic.I64
    | F32 -> Intrinsic.F32
    | F64 -> Intrinsic.F64)

(* A value type declared with `struct` whose fields are scalars, arrays of
   them, lists of C-compatible element types, or such structs in turn: a
   C-compatible value type (§3.3), with its fields' types.

   A struct that holds itself inline, which [path] finds, has no size and
   so is not C-compatible. A list's elements lie in its block, so a struct
   may hold a list of itself, or of a struct that holds it inline: the walk
   starts a new [path] at a list's element type, and a type it is already
   examining, which [examining] holds, is taken to be C-compatible when it
   is reached past a list. [assumed] counts each such type, so that a
   result reached through one is not kept in [checked], as it holds only
   if the struct being examined turns out C-compatible. Only a struct whose
   arguments grow at each step, as `N[T]` holding a list of `N[Wrap[T]]`,
   never repeats; it has no size either, and the walk gives up on it after
   [budget] types. [checked] holds the result for each type the walk has
   already examined, so a type that a struct holds many times, as when each
   field holds two of the previous field's type, counts once.

   [expansion] holds, for each struct found C-compatible, how many structs
   and fields its value holds inline once each struct field is replaced by
   its own, and whether it holds a list: the glue converts a value that
   holds a list piece by piece (lib/cgt/c_views.ml), so such a struct whose
   expansion exceeds [limit] is refused (docs/design/ffi.md ffi-F10). A
   struct that holds no list crosses as it is, whatever its size, unless
   it is a list's element type. *)
let expansion_limit = 65_536

let rec value_struct env ?(limit = expansion_limit) ?(path = []) ?(examining = []) ?(budget = ref 100_000)
    ?(checked = Hashtbl.create 16) ?(expansion = Hashtbl.create 16) ?(assumed = ref 0) (t : Ty.t) =
  match t with
  | Ty.Named _ when Hashtbl.mem checked t -> Hashtbl.find checked t
  | Ty.Named (tid, _) when (not (List.mem t path)) && !budget > 0 -> (
      decr budget;
      match (Type_decls.type_info_of_id env tid, Types.definition (Type_decls.types env) t) with
      | Some { reference = Some false; _ }, Some (Struct fields) ->
          let path = t :: path and examining = t :: examining in
          let before = !assumed in
          let found =
            if List.for_all (fun (_, f) -> field_compatible env ~limit ~path ~examining ~budget ~checked ~expansion ~assumed f) fields
            then
              let size, lists =
                List.fold_left
                  (fun (n, l) (_, f) ->
                    let f = Ty.strip_mode f in
                    let fn, fl =
                      match Hashtbl.find_opt expansion f with
                      | Some e -> e
                      (* A field that is no struct this walk found: a list holds a list, and a struct
                         reached past one, being examined, is taken to hold one. *)
                      | None -> (1, Option.is_none (scalar_of f) && Option.is_none (array_of f))
                    in
                    (n + fn, l || fl))
                  (1, false) fields
              in
              if size <= limit || not lists then begin
                Hashtbl.replace expansion t (size, lists);
                Some (tid, fields)
              end
              else None
            else None
          in
          if !assumed = before || found = None then Hashtbl.replace checked t found;
          found
      | _ -> None)
  (* Default: only a named value type can be a C-compatible struct; any other type, a new one
     included, is not one, and the crossing check rejects it. *)
  | _ -> None

and field_compatible env ~limit ~path ~examining ~budget ~checked ~expansion ~assumed t =
  Option.is_some (scalar_of t)
  || Option.is_some (array_of t)
  || (List.mem t examining && (not (List.mem t path)) && assume assumed)
  || Option.is_some (value_struct env ~limit ~path ~examining ~budget ~checked ~expansion ~assumed t)
  ||
  match Ty.prim_args Intrinsic.List t with
  | Some [ Ty.Type e ] when List.mem e examining -> assume assumed
  | Some [ Ty.Type e ] -> Option.is_some (scalar_of e) || element env ~limit ~examining ~budget ~checked ~expansion ~assumed e
  | _ -> false

(* Whether [e], a list's element type, is a C-compatible value type that
   a plan can walk: one within [limit] whether or not it holds a list,
   since the glue converts or lends a list's elements by its plan. *)
and element env ~limit ~examining ~budget ~checked ~expansion ~assumed e =
  Option.is_some (value_struct env ~limit ~examining ~budget ~checked ~expansion ~assumed e)
  && match Hashtbl.find_opt expansion e with Some (size, _) -> size <= limit | None -> true

and assume assumed =
  incr assumed;
  true

and array_of t =
  match Ty.prim_args Intrinsic.Array t with
  | Some [ Ty.Type e; Ty.Number (Ty.Known n) ] -> Option.map (fun s -> (s, n)) (scalar_of e)
  | _ -> None

(* Whether [e] is a C-compatible element type within [limit]. *)
let element_of env ?(limit = expansion_limit) e =
  Option.is_some (scalar_of e)
  || element env ~limit ~examining:[] ~budget:(ref 100_000) ~checked:(Hashtbl.create 16) ~expansion:(Hashtbl.create 16)
       ~assumed:(ref 0) e

(* Whether [t], or the element type of the list [t], is a struct that
   would be C-compatible but for [expansion_limit]. *)
let too_large env t =
  let large t = value_struct env t = None && value_struct env ~limit:max_int t <> None in
  large t
  ||
  match Ty.prim_args Intrinsic.List t with
  | Some [ Ty.Type e ] -> large e || ((not (element_of env e)) && element_of env ~limit:max_int e)
  | _ -> false

(* The element type of a list of C-compatible elements (§3.3): a scalar or
   a C-compatible value type. *)
let list_of env t =
  match Ty.prim_args Intrinsic.List t with
  | Some [ Ty.Type e ] when element_of env e -> Some e
  | _ -> None

(* Whether a value of [t] holds a list C reads as a view (§3.3, §3.5): a
   list of C-compatible elements, or a C-compatible value type with such a
   list among its fields at any depth. Only a list breaks a cycle of
   C-compatible value types, so the walk, which stops at a list, ends;
   [seen] keeps each type's answer, so a type held many times counts once. *)
let holds_list env t =
  let seen = Hashtbl.create 16 in
  let rec holds t =
    match Hashtbl.find_opt seen t with
    | Some r -> r
    | None ->
        let r =
          Option.is_some (list_of env t)
          || match value_struct env t with Some (_, fields) -> List.exists (fun (_, f) -> holds f) fields | None -> false
        in
        Hashtbl.replace seen t r;
        r
  in
  holds t

(* The C shape a type other than a primitive or a function type crosses as. *)
let shaped env t =
  match (scalar_of t, array_of t, list_of env t, value_struct env t, handle_of env t) with
  | Some s, _, _, _, _ -> Some (Scalar s)
  | _, Some (s, n), _, _, _ -> Some (Array (s, n))
  | _, _, Some s, _, _ -> Some (Span s)
  | _, _, _, Some (tid, fields), _ -> Some (Value (tid, fields))
  | _, _, _, _, Some (tid, h) -> Some (Handle (tid, h))
  | _ -> None

let crossing env (t : Ty.t) =
  match Ty.prim t with
  | Some (Intrinsic.Bool, []) -> Some Bool
  | Some (Intrinsic.Unit, []) -> Some Unit
  | Some (Intrinsic.String, []) -> Some Bytes
  | _ -> (
      match t with
      | Ty.Verb v -> Some (Function v)
      (* Default: any other type, a new one included, crosses only as one of the shapes
         [shaped] finds, and a type that is none of them does not cross. *)
      | t -> shaped env t)

(* Whether [c] is one of a scalar's full-width C types (§3.3): the C types of
   the scalar's own size, for [U8] each 8-bit one, which are the only C types laid out as the scalar
   is. A standard typedef is matched by its name, so `int64_t` is a
   full-width type even on a target where it is a `long`. *)
let full_width scalar (c : C.ctype) =
  let named standard_names names standard name = (match standard with Some s -> List.mem s standard_names | None -> false) || List.mem name names in
  match (scalar, c) with
  | U8, C.Int { size = 8; width = 8; name; standard; _ } ->
      named [ "int8_t"; "uint8_t" ] [ "char"; "signed char"; "unsigned char" ] standard name
  | I32, C.Int { size = 32; width = 32; name; standard; _ } ->
      named [ "int32_t"; "uint32_t" ] [ "int"; "unsigned int" ] standard name
  | I64, C.Int { size = 64; width = 64; name; standard; _ } ->
      named
        [ "int64_t"; "uint64_t"; "size_t"; "ptrdiff_t"; "intptr_t"; "uintptr_t" ]
        [ "long long"; "unsigned long long" ] standard name
  | F32, C.Float { size = 32; ieee = true; name = "float" } | F64, C.Float { size = 64; ieee = true; name = "double" } -> true
  | _ -> false

(* A C type narrower than 32 bits that `@primitives$I32` may be passed as:
   its low bits are passed, and a returned value is widened by the C type's
   sign. *)
let narrow_i32 (c : C.ctype) =
  match c with
  | C.Int { size; width; name; standard; _ } when size <= 32 && width = size ->
      (match standard with Some s -> List.mem s [ "int8_t"; "uint8_t"; "int16_t"; "uint16_t" ] | None -> false)
      || List.mem name [ "char"; "signed char"; "unsigned char"; "short"; "unsigned short" ]
  | _ -> false

(* The layout of a C-compatible value type as lowering lays it out: each
   field at the next offset its alignment allows, and the whole struct
   rounded up to its largest alignment ([value_struct] has already found
   that every field can be passed to C). Sizes are in bytes. *)
let scalar_layout = function U8 -> (1, 1) | I32 | F32 -> (4, 4) | I64 | F64 -> (8, 8)

let rec layout env (t : Ty.t) =
  match (scalar_of t, array_of t, list_of env t, value_struct env t) with
  | Some s, _, _, _ -> scalar_layout s
  | _, Some (s, n), _, _ ->
      let size, align = scalar_layout s in
      (size * n, align)
  (* A `zane_span`: a pointer and a `size_t`. *)
  | _, _, Some _, _ -> (16, 8)
  | _, _, _, Some (_, fields) ->
      let _, size, align = field_offsets env fields in
      (size, align)
  | _ -> (0, 1)

and field_offsets env fields =
  let round n a = (n + a - 1) / a * a in
  let offsets, next, align =
    List.fold_left
      (fun (offsets, next, align) (_, t) ->
        let size, a = layout env t in
        let at = round next a in
        (at :: offsets, at + size, max align a))
      ([], 0, 1) fields
  in
  (List.rev offsets, round next align, align)

(* Whether [iface]'s struct [name] is a view as `<zane_ffi.h>` declares it
   (§3.4): a `const` pointer to a type [element] accepts, then a `size_t`,
   and nothing else. A header may declare its own struct with the same tag,
   and the tag alone does not determine the struct's layout. *)
let is_view iface name element =
  match List.assoc_opt name iface.C.records with
  | Some { C.union = false; layout = Some { C.size; fields = [ p; n ]; _ }; _ } -> (
      match (p.C.ty, n.C.ty) with
      | C.Pointer { const = true; pointee }, C.Int { signed = false; size = bits; width; _ } ->
          element pointee && width = bits && p.C.offset = 0 && n.C.offset = bits && size = 2 * bits
          && p.C.bit_width = None && n.C.bit_width = None
      | _ -> false)
  | _ -> false

(* Whether a C-compatible value type's fields lay out as [record]'s do: the
   same number of fields, in order, each at the same offset, and each of a
   full-width C type of the Zane field's scalar, an array of such a type, a
   `zane_span` for a list, or a struct that corresponds in turn; and the two structs have the same size
   and alignment. C passes a struct aligned more strictly than its fields,
   as `_Alignas` makes one, differently, and its slot would be
   under-aligned. A struct with a bit-field corresponds to no Zane type
   (docs/design/ffi.md ffi-F6). *)
let rec struct_matches env iface fields record =
  match List.assoc_opt record iface.C.records with
  | Some { C.union = false; layout = Some l; _ } ->
      let offsets, size, align = field_offsets env fields in
      List.length fields = List.length l.C.fields
      && size * 8 = l.C.size
      && align * 8 = l.C.align
      && List.for_all2
           (fun ((_, t), offset) (cf : C.field) ->
             cf.C.bit_width = None && cf.C.offset = offset * 8 && field_matches env iface t cf.C.ty)
           (List.combine fields offsets) l.C.fields
  | _ -> false

and field_matches env iface t (c : C.ctype) =
  match (scalar_of t, array_of t, list_of env t, value_struct env t, c) with
  | Some s, _, _, _, c -> full_width s c
  | _, Some (s, n), _, _, C.Array { count; element } -> count = n && full_width s element
  | _, _, Some _, _, C.Record { union = false; name = "struct zane_span" as r } -> is_view iface r (( = ) C.Void)
  | _, _, _, Some (_, fields), C.Record { union = false; name } -> struct_matches env iface fields name
  | _ -> false

(* ---------------------------------------------------------------------- *)
(* Checking one foreign verb                                              *)
(* ---------------------------------------------------------------------- *)

(* Where a type stands in a foreign verb, which determines what may be passed
   there and how C may use a handle (§3.5, §4.4). *)
type position = Subject | Param | Result

(* A C type with no Zane type at all (§3.3): a type whose size differs
   between targets, a variadic, and every other type the table leaves
   out. *)
let unsupported_hint (c : C.ctype) =
  match c with
  | C.Int { name = "long" | "unsigned long" | "wchar_t"; standard = None; _ } | C.Float { ieee = false; _ } ->
      Printf.sprintf "; %s has a size that differs between targets, so it corresponds to no Zane type: reach it through a C function of the package that converts it"
        (quote (C.to_string c))
  | _ -> ""

(* What C receives for a handle at [position] (§4.2, §4.4): a writable
   pointer or a `const` one, or [Error] when the handle may not stand
   there. *)
let handle_pointer env (v : verb) tid kind position =
  let mut = v.signature.S.is_mut in
  match (kind, position) with
  | Nodes.Decl.Capability, Subject -> Ok (not mut)
  (* Returning a capability is refused separately ([check_maker]). *)
  | Nodes.Decl.Capability, Result -> Ok false
  | Nodes.Decl.Capability, Param ->
      Error (Cite.spec "ffi.md" [ "3.7"; "5.1" ] "a foreign capability stands in a foreign verb only as the subject of a method")
  | Nodes.Decl.Outside _, Subject -> Ok (not mut)
  | Nodes.Decl.Outside owner, Param -> (
      match subject_handle env v with
      | Some (cap, h) when is_capability h && cap = owner -> Ok (not mut)
      | _ ->
          Error
            (Cite.spec "ffi.md" [ "4.4" ] @@ Printf.sprintf
               "an outside handle is passed only to a method on the foreign capability it belongs to, %s, which reaches its state; a method on the handle itself takes it as its subject"
               (quote owner.Ty.name)))
  | (Nodes.Decl.Outside _ | Nodes.Decl.Data), Result -> Ok false
  | Nodes.Decl.Data, Subject -> Ok (not mut)
  | Nodes.Decl.Data, Param -> Ok true

(* The type a string's view points to: bytes, `uint8_t`. *)
let bytes = function C.Int { signed = false; size = 8; width = 8; _ } -> true | _ -> false

(* Whether the Zane type [t] at [position] corresponds to the C type [c],
   or [Error] with the reason when it does not. *)
let rec corresponds env iface (v : verb) position (t : Ty.t) (c : C.ctype) =
  let differ what = Error (Printf.sprintf "C declares %s here, and %s%s" (quote (C.to_string c)) what (unsupported_hint c)) in
  let not_view tag fields =
    Error
      (Cite.spec "ffi.md" [ "3.4" ] @@ Printf.sprintf "the interface header declares its own `struct %s`, laid out otherwise than `<zane_ffi.h>`'s `{ %s }`"
         tag fields)
  in
  match crossing env t with
  | _ when position = Subject && is_context env t ->
      if void_pointer c then Ok ()
      else
        differ
          (Cite.spec "ffi.md" [ "3.8" ] @@ Printf.sprintf
             "the subject %s, a reference type that is no handle, crosses as a context, a `void *` or `const void *` C hands back to the call's function values"
             (quote (Ty.to_string t)))
  | _ when position = Subject && t <> Ty.Error && handle_of env t = None ->
      Error
        (Cite.spec "ffi.md" [ "3.8" ] @@ Printf.sprintf
           "a foreign method's subject is a reference type: a handle, a foreign capability, or a context; %s is a value type, which goes to C only as an ordinary parameter, a copy"
           (quote (Ty.to_string t)))
  | None when (match Ty.prim_args Intrinsic.Array t with Some (Ty.Type e :: _) -> value_struct env e <> None | _ -> false) ->
      Error
        (Printf.sprintf
           "%s is an array of a C-compatible value type, which ffi.md §3.3 lets cross as a `const` pointer to its C structs, and this compiler lends C arrays of scalars only (docs/spec-divergences.md §26)"
           (quote (Ty.to_string t)))
  | None when too_large env t ->
      Error
        (Printf.sprintf
           "%s holds a struct, a list's element type or one that holds a list, with more than %d structs and fields inline, counting each struct field's own; ffi.md §3.3 lets it cross, and this compiler does not convert one so large (docs/design/ffi.md ffi-F10)"
           (quote (Ty.to_string t)) expansion_limit)
  | None ->
      Error
        (Printf.sprintf "%s crosses into C as no C type: the types a foreign verb takes and gives are listed in ffi.md §3.3"
           (quote (Ty.to_string t)))
  | Some (Scalar s) ->
      if full_width s c || (s = I32 && narrow_i32 c) then Ok ()
      else
        Error
          (Printf.sprintf "C declares %s here, which is not one of %s's C types %s%s" (quote (C.to_string c))
             (quote (scalar_name s)) (Cite.ref "ffi.md" [ "3.3" ]) (unsupported_hint c))
  | Some Bool -> if c = C.Bool then Ok () else differ "`@primitives$Bool` crosses as `bool`"
  | Some Unit when position = Result -> if c = C.Void then Ok () else differ "`@primitives$Unit` crosses as `void`"
  | Some Unit -> Error "`@primitives$Unit` crosses into C only as a result, `void`"
  | Some Bytes -> (
      match c with
      | C.Record { union = false; name = "struct zane_bytes" as r } when is_view iface r bytes -> Ok ()
      | C.Record { union = false; name = "struct zane_bytes" } -> not_view "zane_bytes" "const uint8_t *data; size_t size;"
      | _ when position = Param && C.is_c_string c -> Ok ()
      | _ when position = Param ->
          differ (Cite.spec "ffi.md" [ "3.4" ] "`@primitives$String` crosses as a `zane_bytes`, or as a `const char *` to its bytes and a terminating NUL")
      | _ when C.is_c_string c ->
          differ (Cite.spec "ffi.md" [ "3.5" ] "a returned `@primitives$String` crosses as a `zane_bytes`, since a `const char *` gives no length; only a parameter crosses as one")
      | _ -> differ "`@primitives$String` crosses as a `zane_bytes`")
  | Some (Array (s, n)) when position = Param -> (
      match c with
      | C.Pointer { const = true; pointee } when full_width s pointee -> Ok ()
      | _ ->
          differ
            (Printf.sprintf "`@primitives$Array[%s, %d]` crosses as a `const` pointer to a full-width C type of its element"
               (scalar_name s) n))
  | Some (Span _) when position = Param -> (
      match c with
      | C.Record { union = false; name = "struct zane_span" as r } when is_view iface r (( = ) C.Void) -> Ok ()
      | C.Record { union = false; name = "struct zane_span" } -> not_view "zane_span" "const void *data; size_t count;"
      | _ -> differ "a `@primitives$List` crosses as a `zane_span`")
  | Some (Array _ | Span _) -> Error (Cite.spec "ffi.md" [ "3.5" ] "an array and a list cross into C only as parameters")
  | Some (Value _) when position = Result && holds_list env t ->
      Error
        (Cite.spec "ffi.md" [ "3.5" ] @@ Printf.sprintf
           "%s holds a list, and a C-compatible value type that holds a list crosses into C only where a list does, as a parameter"
           (quote (Ty.to_string t)))
  | Some (Value (_, fields)) -> (
      match c with
      | C.Record { union = false; name } when struct_matches env iface fields name -> Ok ()
      | C.Record { union = false; name } ->
          Error
            (Cite.spec "ffi.md" [ "3.3" ] @@ Printf.sprintf "%s and the C type %s are laid out differently: a C-compatible value type's C struct has the same fields, in order, each of a full-width C type of the Zane field's, an array of one, or a `zane_span` for a list, at the same offsets, and the same size and alignment"
               (quote (Ty.to_string t)) (quote name))
      | _ -> differ (Printf.sprintf "%s crosses as a C struct of the same layout" (quote (Ty.to_string t))))
  | Some (Handle (tid, h)) -> handle_corresponds env iface v position tid h c
  | Some (Function f) when position = Param -> function_corresponds env iface v f c
  | Some (Function _) -> Error (Cite.spec "ffi.md" [ "3.5" ] "a function value crosses into C only as a parameter")

and handle_corresponds env iface v position tid (h : Nodes.Handle.t) c =
  let kind = Option.value ~default:Nodes.Decl.Data (Verbs.handle_kind (Env.verbs env) tid) in
  match handle_pointer env v tid kind position with
  | Error why -> Error why
  | Ok const -> (
      let record = record_of (interface env tid.Ty.package) h.Nodes.Handle.c_type in
      let names_it pointee = match (pointee, record) with C.Record { union = false; name }, Some r -> name = r | _ -> false in
      ignore iface;
      match c with
      (* A `cType` no interface header declares is reported once, at the
         handle's declaration, and not again at each verb that passes it. *)
      | _ when record = None -> Ok ()
      | C.Pointer { const = c_const; pointee } when names_it pointee ->
          if c_const = const then Ok ()
          else if const then
            Error
              (Printf.sprintf "C receives a `const` pointer to %s here, since a foreign verb writes the object only as the subject of a `mut` method %s, and C declares %s"
                 (quote h.Nodes.Handle.c_type) (Cite.ref "ffi.md" [ "4.4" ]) (quote (C.to_string c)))
          else
            Error
              (Printf.sprintf "C receives a writable pointer to %s here %s, and C declares %s"
                 (quote h.Nodes.Handle.c_type) (Cite.ref "ffi.md" [ "4.2"; "4.4" ]) (quote (C.to_string c)))
      | _ ->
          Error
            (Printf.sprintf "%s crosses as a pointer to its C type %s, and C declares %s"
               (quote tid.Ty.name) (quote h.Nodes.Handle.c_type) (quote (C.to_string c))))

(* Whether C may pass a value of [t] to a function value (§3.6): a scalar,
   a `Bool`, a C-compatible value type, a string, a list of C-compatible
   elements, an array of scalars, or a data handle, borrowed or as a roaming
   owner. *)
and function_param env (t : Ty.t) =
  let data_handle tid = Verbs.handle_kind (Env.verbs env) tid = Some Nodes.Decl.Data in
  match (t, crossing env t) with
  | Ty.Reference _, _ -> false
  | Ty.Roaming _, Some (Handle (tid, _)) -> data_handle tid
  | Ty.Roaming _, _ -> false
  (* Default: a bare value of these crossings is passed whatever its type's head. *)
  | _, Some (Scalar _ | Bool | Value _ | Bytes | Array _ | Span _) -> true
  (* Default: a bare data handle is passed whatever its type's head. *)
  | _, Some (Handle (tid, _)) -> data_handle tid
  (* Default: any other type, a new one included, is not one C may pass to a function value. *)
  | _ -> false

(* Whether a function value may give C a value of [t] (§3.6): a scalar, a
   `Bool`, a C-compatible value type that holds no list, or `Unit`. *)
and function_result env (t : Ty.t) =
  match crossing env t with
  | Some (Value _) -> not (holds_list env t)
  | Some (Scalar _ | Bool | Unit) -> true
  | _ -> false

(* A function value crosses as a C function pointer (§3.6) when it has no
   abort type and no subject other than the context of the foreign method
   it is passed to (§3.8), and C may pass each of its parameters and take
   its result. A context subject is the C function's first parameter, a
   `void *` or `const void *`. *)
and function_corresponds env iface v (f : Ty.verb) c =
  let context =
    match (v.signature.S.kind, v.signature.S.params) with
    | S.Method, this_ :: _ when is_context env this_.S.ty -> Some (Ty.strip_mode this_.S.ty)
    | _ -> None
  in
  let subject =
    match (f.Ty.this_, context) with
    | None, _ -> Ok ()
    | Some _, None ->
        Error
          (Cite.spec "ffi.md" [ "3.8" ] "a function value C calls declares a subject only when it is passed to a foreign method whose subject is a context, a reference type that is no handle, which C hands back to it")
    | Some t, Some context when not (Ty.same (Ty.strip_mode t) context) ->
        Error
          (Cite.spec "ffi.md" [ "3.8" ] @@ Printf.sprintf "a function value's subject has the type of the context it is handed back, %s, and this one's is %s"
             (quote (Ty.to_string context)) (quote (Ty.to_string t)))
    | Some _, Some _ when f.Ty.is_mut && not v.signature.S.is_mut ->
        Error
          (Cite.spec "ffi.md" [ "3.8" ] "a function value's subject is `this T mut` only when the foreign method it is passed to is `mut`: a method that is not `mut` passes a context its function values only read")
    | Some _, Some _ -> Ok ()
  in
  if f.Ty.abort <> None || not (List.for_all (function_param env) f.Ty.params && function_result env f.Ty.ret) then
    Error
      (Cite.spec "ffi.md" [ "3.6" ] "a function value crosses into C when it has no abort type, takes scalars, `@primitives$Bool`, C-compatible value types, strings, lists of C-compatible elements, arrays of scalars, and data handles, borrowed or as a roaming owner `^`, and gives a scalar, `@primitives$Bool`, a C-compatible value type that holds no list, or `@primitives$Unit`")
  else if Result.is_error subject then subject
  else
    let contexts = if f.Ty.this_ = None then 0 else 1 in
    match c with
    | C.Pointer { pointee = C.Function { params = first :: _; _ }; _ } when contexts = 1 && not (void_pointer first) ->
        Error
          (Cite.spec "ffi.md" [ "3.6"; "3.8" ] @@ Printf.sprintf
             "a function value's context subject is its C function's first parameter, a `void *` or `const void *`, and C declares %s"
             (quote (C.to_string first)))
    | C.Pointer { pointee = C.Function { params; result = r; variadic = false }; _ }
      when List.length params = contexts + List.length f.Ty.params -> (
        let params = List.filteri (fun i _ -> i >= contexts) params in
        (* C calls the function with these types, so a narrow C integer
           type would pass the Zane function bits that C never set. *)
        let check position t p =
          match crossing env t with
          | Some (Scalar s) when not (full_width s p) ->
              Error
                (Cite.spec "ffi.md" [ "3.6" ] @@ Printf.sprintf
                   "C declares %s here, and a function value takes and gives a full-width C type of each scalar, never a narrower one"
                   (quote (C.to_string p)))
          | Some Bytes when position = Param && C.is_c_string p ->
              Error (Cite.spec "ffi.md" [ "3.6" ] "C passes a function value a string as a `zane_bytes`, which it is copied from, not as a `const char *`")
          | Some (Handle (tid, h)) when position = Param -> (
              let record = record_of (interface env tid.Ty.package) h.Nodes.Handle.c_type in
              match (p, record) with
              | _, None -> Ok ()
              | C.Pointer { pointee = C.Record { union = false; name }; _ }, Some r when name = r -> Ok ()
              | _ ->
                  Error
                    (Cite.spec "ffi.md" [ "3.6" ] @@ Printf.sprintf "C passes a function value %s as a pointer to its C type %s, and C declares %s"
                       (quote tid.Ty.name) (quote h.Nodes.Handle.c_type) (quote (C.to_string p))))
          | _ -> corresponds env iface v position (Ty.strip_mode t) p
        in
        let checks = List.map2 (check Param) f.Ty.params params @ [ check Result f.Ty.ret r ] in
        match List.find_opt Result.is_error checks with Some e -> e | None -> Ok ())
    | _ ->
        Error
          (Printf.sprintf "a function value crosses as a pointer to a C function of the same parameters and result, and C declares %s"
             (quote (C.to_string c)))

let ret_span (v : verb) =
  match v.ret.N.Ret_type.node with
  | N.Ret_type.Safe t | N.Ret_type.Abort { ok = t; _ } -> t.N.Type_expr.span
  | N.Ret_type.Introduced _ -> v.ret.N.Ret_type.span

(* §3.1, §3.5: a foreign verb takes no concept-typed parameter and no block
   ([check_parameters] places its type and number parameters); a reference
   type may be a result only as a `^` result, and only a handle result
   declares an abort type, `@primitives$Unit`. *)
let check_form env (v : verb) =
  let s = v.signature in
  List.iter2
    (fun (p : S.param) span ->
      match p.S.ty with
      | Ty.Concept _ -> error env span (Cite.spec "ffi.md" [ "3.1" ] "a foreign verb takes no concept-typed parameter and no block")
      | Ty.Reference _ | Ty.Roaming _ ->
          error env span (Cite.spec "ffi.md" [ "3.4"; "4.4" ] "a foreign verb's parameter is written bare: C borrows what it is passed")
      | Ty.Named _ | Ty.Intrinsic _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> ())
    (match s.S.kind with S.Method -> List.tl s.S.params | _ -> s.S.params)
    v.param_spans;
  let handle_result = Option.is_some (handle_of env s.S.ret) in
  (match (s.S.ret, handle_result) with
  | Ty.Reference _, _ -> error env (ret_span v) (Cite.spec "ffi.md" [ "3.5" ] "a foreign verb returns a handle as a new roaming owner, written `^`")
  (* Default: only an `&` result is rejected here; every other result type, a new one included, is
     checked by its crossing. *)
  | _ -> ());
  match s.S.abort with
  | None -> ()
  | Some t when handle_result && Ty.prim t = Some (Intrinsic.Unit, []) -> ()
  | Some _ when handle_result ->
      error env (ret_span v) (Cite.spec "ffi.md" [ "3.5" ] "a foreign verb that returns a handle aborts with `@primitives$Unit`, when the C function returns a null pointer")
  | Some _ ->
      error env (ret_span v)
        (Cite.spec "ffi.md" [ "3.5" ] "only a foreign verb that returns a handle declares an abort type: a C function signals failure through its result, and the package's Zane code turns that into an abort")

(* The parameters of [pkg], or of its home when [pkg] is an instance, that
   the type [t] names as written, through the package's own aliases: an
   instance's types already hold its arguments, so only what the source
   writes tells a package parameter apart (packages.md §2.6). *)
let package_params_in env pkg (t : N.Type_expr.t) =
  let rec type_expr seen (t : N.Type_expr.t) =
    match t.N.Type_expr.node with
    | N.Type_expr.Path { name; generics } -> name_type seen name @ List.concat_map (generic_arg seen) generics
    | N.Type_expr.Reference t | N.Type_expr.Roaming t -> type_expr seen t
    | N.Type_expr.Verb v -> verb_type seen v
  and name_type seen (n : N.Name_type.t) =
    match n.N.Name_type.node with
    | N.Name_type.Ident name -> ident seen name
    | N.Name_type.Qualified { args; _ } -> List.concat_map (instance_arg seen) args
    | N.Name_type.Intrinsic _ -> []
    | N.Name_type.Member { owner; _ } -> name_type seen owner
  and instance_arg seen (a : N.Name_type.instance_arg) =
    match a.N.Name_type.arg with
    | N.Name_type.Arg_type (n, args) -> name_type seen n @ List.concat_map (instance_arg seen) args
    | N.Name_type.Arg_number _ -> []
    | N.Name_type.Arg_number_ref name -> ident seen name
  and ident seen (name : N.Name.t) =
    let text = name.N.Name.text in
    if Option.is_some (Env.package_param env pkg text) then [ text ]
    else if List.mem text seen then []
    else
      match Hashtbl.find_opt (package env pkg).types text with
      | Some { kind = Type_decl { alias = true; params; value = { N.Type_or_moulded.node = N.Type_or_moulded.Raw t; _ }; _ }; _ } ->
          let own x = List.exists (fun (g : N.Generic_param.t) -> g.N.Generic_param.name.N.Name.text = x) params in
          List.filter (fun x -> not (own x)) (type_expr (text :: seen) t)
      (* Default: a name that is no alias of the package names no parameter
         through it. *)
      | _ -> []
  and generic_arg seen (g : N.Generic_arg.t) =
    match g.N.Generic_arg.node with
    | N.Generic_arg.Type t -> type_expr seen t
    | N.Generic_arg.Number _ -> []
    | N.Generic_arg.NumberRef name -> ident seen name
    | N.Generic_arg.Inferred p -> param_type seen p.N.Param.type_
    | N.Generic_arg.Moded p -> param_type seen p
  and param_type seen (p : N.Param_type.t) =
    match p.N.Param_type.node with
    | N.Param_type.Concrete t -> type_expr seen t
    | N.Param_type.Concept _ | N.Param_type.InferredType _ -> []
  and verb_type seen (v : N.Verb_type.t) =
    match v.N.Verb_type.node with
    | N.Verb_type.Func { params; ret_type } -> List.concat_map (param_type seen) params @ ret_type_ seen ret_type
    | N.Verb_type.Meth { this_type; params; ret_type; _ } ->
        type_expr seen this_type @ List.concat_map (param_type seen) params @ ret_type_ seen ret_type
  and ret_type_ seen (r : N.Ret_type.t) =
    match r.N.Ret_type.node with
    | N.Ret_type.Safe t -> type_expr seen t
    | N.Ret_type.Abort { ok; abort } -> type_expr seen ok @ type_expr seen abort
    | N.Ret_type.Introduced _ -> []
  in
  type_expr [] t

let written_param env pkg (p : N.Param_type.t) =
  match p.N.Param_type.node with
  | N.Param_type.Concrete t -> package_params_in env pkg t
  | N.Param_type.Concept _ | N.Param_type.InferredType _ -> []

let written_ret env pkg (r : N.Ret_type.t) =
  match r.N.Ret_type.node with
  | N.Ret_type.Safe t -> package_params_in env pkg t
  | N.Ret_type.Abort { ok; abort } -> package_params_in env pkg ok @ package_params_in env pkg abort
  | N.Ret_type.Introduced _ -> []

(* §3.1, packages.md §2.6: a type or number parameter, the verb's own or
   its package's, appears in a foreign verb's signature only inside the
   type of the context: the subject's type, and the subject of a function
   value parameter's type. C receives a context as a `void *` whatever
   fills it, so every instance calls the one C function the symbol names;
   anywhere else, the parameter would need a C type for each argument.
   Whether the verb keeps its parameters there: a verb that does not is
   not checked against C, which would report the same mistake again. *)
let check_parameters env (v : verb) =
  let s = v.signature in
  let pkg = v.decl.package in
  let clean = ref true in
  let names ts = List.concat_map (fun t -> List.map (fun (p : Ty.param) -> p.Ty.name) (Ty.free_params t)) ts in
  let report span where ~own ~written =
    List.iter
      (fun name ->
        clean := false;
        error env span
          (Cite.spec "ffi.md" [ "3.1" ] @@ Printf.sprintf
             "%s, a parameter of the foreign verb %s, appears in %s; a type or number parameter appears in a \
              foreign verb's signature only inside the type of the context, the subject's type and the subject \
              of a function value's type, since every instance calls the one C function %s"
             (quote name) (quote s.S.name) where (quote v.symbol.N.Name.text)))
      (List.sort_uniq compare (names own));
    List.iter
      (fun name ->
        clean := false;
        error env span
          (Cite.spec "packages.md" [ "2.6" ] @@ Printf.sprintf
             "%s, a parameter of the package %s, appears in %s; the package's C is compiled once, so a package \
              parameter appears in a foreign verb's signature only inside the type of its context"
             (quote name) (quote (Assembly.home_of pkg)) where))
      (List.sort_uniq compare written)
  in
  let params = match s.S.kind with S.Method -> List.tl s.S.params | _ -> s.S.params in
  List.iter2
    (fun ((p : S.param), (np : N.Param.t)) span ->
      match (p.S.ty, np.N.Param.type_.N.Param_type.node) with
      | Ty.Verb fv, N.Param_type.Concrete { N.Type_expr.node = N.Type_expr.Verb vt; _ } ->
          let ps, ret =
            match vt.N.Verb_type.node with
            | N.Verb_type.Func { params; ret_type } | N.Verb_type.Meth { params; ret_type; _ } -> (params, ret_type)
          in
          let fn = quote p.S.name in
          report span ("a parameter of the function value " ^ fn) ~own:fv.Ty.params
            ~written:(List.concat_map (written_param env pkg) ps);
          report span ("the result of the function value " ^ fn)
            ~own:(fv.Ty.ret :: Option.to_list fv.Ty.abort)
            ~written:(written_ret env pkg ret)
      (* Default: any other parameter's whole type is outside the context. *)
      | _ ->
          report span ("the type of the parameter " ^ quote p.S.name) ~own:[ p.S.ty ]
            ~written:(written_param env pkg np.N.Param.type_))
    (List.combine params v.written) v.param_spans;
  report (ret_span v) "the result" ~own:(s.S.ret :: Option.to_list s.S.abort) ~written:(written_ret env pkg v.ret);
  !clean

(* The error for a foreign method that returns the handle type [tid] though
   its context's type holds a foreign capability or an outside handle in a field
   (§5.2). *)
let holding_maker (tid : Ty.type_id) =
  Cite.spec "ffi.md" [ "5.2" ] @@ Printf.sprintf
    "a foreign method on a context whose type holds a foreign capability or an outside handle in a field returns no handle, \
     and %s is one: a `mut` method on the capability makes an outside handle, and a verb that reaches no outside state makes a data handle"
    (quote tid.Ty.name)

(* The same rule for one instance of a generic foreign verb, whose context may
   hold the capability or the handle as a type argument: [subject] is the
   context's type and [ret] the result's, both at the instance's arguments. *)
let check_instance_maker env span ~subject ~ret =
  match handle_of env ret with
  | Some (tid, _) when holds_outside env subject -> error env span (holding_maker tid)
  | _ -> ()

(* §5.1, §5.2, §5.3: no foreign verb returns a foreign capability, a foreign
   method on a context that holds a foreign capability or an outside handle
   returns no handle, and a foreign verb that returns an outside handle is a
   `mut` method on the foreign capability it belongs to, or on an outside
   handle that belongs to it. *)
let check_maker env (v : verb) =
  match handle_of env v.signature.S.ret with
  | Some (_, h) when is_capability h ->
      error env (ret_span v)
        (Cite.spec "ffi.md" [ "5.1" ] "no foreign verb returns a foreign capability: its one instance is its C global, which an entry point receives")
  | Some (tid, _) when on_holding_context env v -> error env (ret_span v) (holding_maker tid)
  | Some (tid, _) -> (
      match Verbs.handle_kind (Env.verbs env) tid with
      | Some (Nodes.Decl.Outside _) when not (v.signature.S.is_mut && on_outside env (Verbs.handle_owner (Env.verbs env)) v) ->
          error env v.decl.span
            (Cite.spec "ffi.md" [ "5.3" ] @@ Printf.sprintf
               "%s is an outside handle, which only a `mut` method on the foreign capability it belongs to, or on an outside handle that belongs to it, makes: opening one is a write to outside state"
               (quote tid.Ty.name))
      | _ -> ())
  | None -> ()

(* The verb against its C function's declaration (§3.7). *)
let check_against_c env (v : verb) =
  let iface = interface env v.decl.package in
  let s = v.signature in
  let symbol = v.symbol.N.Name.text in
  let at = v.symbol.N.Name.span in
  if not (Type_decls.is_c_identifier symbol) then begin
    error env at (Printf.sprintf "%s is not a C name: a foreign verb names its C function's symbol" (quote symbol));
    None
  end
  else
    match List.assoc_opt symbol iface.C.functions with
    | None ->
        error env at
          (Cite.spec "ffi.md" [ "3.7" ] @@ Printf.sprintf "no interface header of %s declares %s as a function: a foreign verb names a C function its package's `.h` files declare"
             (quote v.decl.package) (quote symbol));
        None
    | Some { C.ty = C.Unprototyped _; _ } ->
        error env at
          (Printf.sprintf "%s is declared without a prototype, which gives no parameter types to check; declare it as `(void)` or with its parameters"
             (quote symbol));
        None
    | Some { C.ty = C.Function { variadic = true; _ }; _ } ->
        error env at
          (Cite.spec "ffi.md" [ "3.3" ] @@ Printf.sprintf "%s is variadic: reach it through a C function of the package that takes its arguments" (quote symbol));
        None
    | Some { C.ty = C.Function { params; result; _ } as c_function; _ } ->
        if List.length params <> List.length s.S.params then begin
          error env at
            (Cite.spec "ffi.md" [ "3.2" ] @@ Printf.sprintf "%s takes %d parameters, and the foreign verb passes %d" (quote symbol)
               (List.length params) (List.length s.S.params));
          None
        end
        else begin
          let spans =
            match (s.S.kind, v.this_span) with S.Method, Some this_span -> this_span :: v.param_spans | _ -> v.param_spans
          in
          let position i _ = if Call.is_subject s i then Subject else Param in
          let positions = List.mapi position s.S.params in
          let template = Env.is_template env v.decl.package in
          let report span t = function
            | Ok () -> ()
            | Error _ when template && left_to_instances env t -> ()
            | Error why -> error env span why
          in
          List.iteri
            (fun i ((p : S.param), c) ->
              report (List.nth spans i) p.S.ty (corresponds env iface v (List.nth positions i) p.S.ty c))
            (List.combine s.S.params params);
          report (ret_span v) s.S.ret (corresponds env iface v Result s.S.ret result);
          Some c_function
        end
    | Some { C.ty; _ } ->
        error env at (Printf.sprintf "%s is declared as %s, not as a function" (quote symbol) (quote (C.to_string ty)));
        None

(* The state outside the program that the verb reads and writes (§5.2). *)
let access env v =
  if not (on_outside env (Verbs.handle_owner (Env.verbs env)) v || on_holding_context env v) then F.Pure
  else if v.signature.S.is_mut then F.Writes
  else F.Reads

(* A handle is made only by a foreign verb that returns it, and a
   capability's one instance is its C global (§4.2, §5.1), so no
   constructor builds either. *)
let check_constructors env =
  Names.fold_decls
    (fun _ (d : decl) () ->
      match (d.kind, Verbs.signature (Env.verbs env) d.id) with
      | Verb { N.Verb_decl.node = N.Verb_decl.Constructor _; _ }, Some s when Option.is_some (handle_of env s.S.ret) ->
          error env d.span
            (Cite.spec "ffi.md" [ "4.2"; "5.1" ] "a foreign handle has no constructor: one is made only by a foreign verb that returns it, and a \
             foreign capability's one instance is its C global")
      | _ -> ())
    (Env.names env) ()

(* What the C interface's part of pass 4 reads of the environment
   (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Interfaces
  | `Names
  | `Types
  | `Verbs ]

let run (env : reads Env.t) (tables : verbs) =
  check_constructors env;
  let verbs = foreign_verbs env in
  kinds env tables verbs;
  Type_table.fold_type_infos
    (fun _ (info : type_info) () -> match info.definition with Some (Handle h) -> check_handle env info h | _ -> ())
    (Env.types env) ();
  check_globals env;
  List.iter
    (fun v ->
      check_form env v;
      let placed = check_parameters env v in
      check_maker env v;
      match if placed then check_against_c env v else None with
      | Some c_function ->
          Hashtbl.replace tables.foreign_verbs v.decl.id
            { F.symbol = v.symbol.N.Name.text; package = v.decl.package; access = access env v; c_function }
      | None -> ())
    verbs

(* ---------------------------------------------------------------------- *)
(* A foreign capability's one instance                                    *)
(* ---------------------------------------------------------------------- *)

(* The one instance of the foreign capability type [tid] (§5.1): its C
   global, of the package that declares the type. An entry point's
   capability parameter names it (effects.md §6.1). *)
let instance (tid : Ty.type_id) (h : Nodes.Handle.t) ~ty ~span : Nodes.Expr.t =
  match h.Nodes.Handle.extern with
  | Some { Nodes.Handle.global; _ } ->
      { Nodes.Expr.node = Nodes.Expr.Foreign_global { symbol = global; package = tid.Ty.package }; ty; span }
  | None -> Diagnostic.bug ~span "semantics: a foreign handle has no one instance"
