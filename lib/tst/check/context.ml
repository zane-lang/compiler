(* Pass 5's context (docs/design/semantics.md §3): the state the walk
   carries through a body -- its scopes, locals, return and resolve targets --
   and the queries the walk makes of a declaration's definition. None of this
   is part of the recursive walk itself. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

(* [Binder] names a `match` arm's payload or a handler's abort value;
   [Block_binder] names the value a block argument receives, which is
   read-only as a parameter is (control-flow.md §2.5). *)
type role = Symbol | Parameter | This | Binder | Block_binder

type binding = { local : T.Local.t; role : role }

(* Where a `return` and an `abort` go. An arm of a `match` is its own target:
   `=> expr` is `{ return expr }` (adt.md §5.1), so a `return` in an arm is
   the arm's value, and an arm that aborts makes the whole `match` abortable
   (§5.4). *)
type arm_results = {
  mutable results : (Ty.t * Span.t) list;
  mutable aborts : (Ty.t * Span.t) list;
}

type ret_target =
  | To_verb of { ret : Ty.t; abort : Ty.t option }
  | To_arm of arm_results
  | No_return

(* Where a `resolve` goes: the handler it finishes. *)
type resolve_target = To_handler of Ty.t | No_resolve

(* What pass 5 reads and writes of the environment (docs/design/semantics.md
   §3). The walk's two entry points take it, so every module of the walk
   runs in it. *)
type reads =
  [ `Block_ids
  | `Constant_values
  | `Diagnostics
  | `Instances
  | `Interfaces
  | `Local_ids
  | `Names
  | `Param_ids
  | `Pending_blocks
  | `Provenance
  | `Set_constant_types
  | `Types
  | `Uses
  | `Verbs ]

(* What an identifier an entry point's body binds to a capability type's
   one instance reads as: [value], the instance, or the call that makes a
   wrapper of it, and [parameter], the
   parameter as the language server shows it, which no checked code reads.
   A wrapper's hidden identifier, which no program writes, has none. *)
type instance = { value : Nodes.Expr.t; parameter : Nodes.Local.t option }

type ctx = {
  file : Env.file;
  package : string;
  (* The names this body binds to a capability type's one instance: an
     entry point's capability parameters (effects.md §6.1), and a wrapper
     parameter's hidden names, for each instance its constructor takes and
     for the object that constructor makes. *)
  instances : (string * instance) list;
  (* Whether this body may write the capabilities [instances] names: an
     entry point's own body may (effects.md §3), and a lambda written in it,
     which reads them as it reads a package constant, may not. *)
  writes_instances : bool;
  (* In the body of an entry point of the root package, `main` or an
     exported lambda, the capability types its capability parameters
     resolve to; such a body alone calls an exported lambda (packages.md
     §8.4). *)
  holds : Ty.t list option;
  (* Whether the lambda this context types next is an exported lambda's
     own, whose capability parameters the start-up code fills. *)
  exported : bool;
  (* Generic parameters in scope and the types or numbers they stand for; in
     an instance, the arguments it was instantiated at. *)
  params : (string * Ty.arg) list;
  (* The generic parameters the signature declares, by identifier. *)
  generics : (string * Ty.param) list;
  (* The identifiers in scope ([Scope]): the file's package members and
     imported names, the signature's generic parameters, and the frames of
     parameters and locals, each bound to its local. *)
  scope : binding Scope.t;
  ret_target : ret_target;
  resolve_target : resolve_target;
  is_mut : bool;
  (* In a constructor: the type that `init{ }` builds. *)
  building : Ty.t option;
  (* Pass 5's two recursive entry points ([Walk]). *)
  walk : walk;
}

(* The walk's recursion, carried as a value: typing an expression, and
   typing a nested block. [Check] builds it from [Expressions] and
   [Statements], which every other module of the walk comes before, and
   hands it to the first context of each body. *)
and walk = {
  expr : reads Env.t -> ?flow:bool -> ctx -> N.Expr.t -> T.Expr.t;
  block_in : reads Env.t -> ?binder:Ty.t -> ctx -> N.Block.t -> T.Block.t;
}


let type_scope ctx = Type_decls.scope ~params:ctx.params ~generics:ctx.generics ctx.file

let find_local ctx name = Scope.find ctx.scope name

let push ctx = { ctx with scope = Scope.push ctx.scope }

let fresh_local env name ty span =
  { T.Local.id = Env.fresh_local_id env; name; ty; span }

(* lexical.md §4.5: a local, a binder or a block's binder may not reuse an
   identifier in scope -- an enclosing local or parameter, a type or number
   parameter of the signature, or a package member or imported name of the
   file ([Scope.declare]). *)
let declare env ctx role (name : N.Name.t) ty =
  let what = match role with Block_binder -> "block's binder" | Binder -> "binder" | _ -> "local" in
  let local = fresh_local env name.N.Name.text ty name.N.Name.span in
  Scope.declare env ctx.scope ~what name { local; role };
  (* A block's binder receives its value as a parameter receives its argument
     (control-flow.md §2.5), so the language server reports it as one. *)
  Uses.local (Env.uses env) ~declaration:true ~parameter:(role = Block_binder) local;
  local

(* Every local in scope, innermost first: what a completion of a bare name
   offers. *)
let locals_in_scope ctx = List.map (fun b -> b.local) (Scope.values ctx.scope)

(* A list of field entries, in a field-constructor call `Type{ f = x; }` or in
   an `init{ f = x; }`, gives each field once. [seen] holds the fields the
   list gave before [name]; this records [name] in it. *)
let note_field env seen (name : Sst.Nodes.Name.t) =
  let text = name.Sst.Nodes.Name.text in
  if Hashtbl.mem seen text then
    error env name.Sst.Nodes.Name.span (Printf.sprintf "the field %s is given twice" (quote text))
  else Hashtbl.add seen text ()

(* The target of a call that resolved to [s]. The checker's own stand-ins,
   spelled `<value>` and `<case>`, are no name a program wrote. *)
let record_callee env at (s : S.t) =
  match s.S.owner with
  | S.Declared id -> Uses.add (Env.uses env) at (Uses.Decl id)
  | S.Intrinsic { Intrinsic.lowering = Intrinsic.Stand_in; _ } -> ()
  | S.Intrinsic r -> Uses.add (Env.uses env) at (Uses.Intrinsic r.Intrinsic.spelling)

(* `^` marks how a place holds its owner, not what type the value has (memory.md
   §2.1), so no expression's type carries it: a `^T` local read, and a call
   that returns `^T`, are values of type `T`. Whether a place holds a roaming
   owner is read from the local's or the signature's declared type. *)
let mk node ty span =
  (* Default: only the roaming mode is removed; a reference type keeps its `&`, which is part of
     the value's type, and every other type, a new one included, is kept as it is. *)
  let ty = match ty with Ty.Roaming t -> t | t -> t in
  { T.Expr.node; ty; span }
let invalid span = mk T.Expr.Invalid Ty.Error span

(* A declared type's definition with its arguments applied. A distinct type
   reads through to the type it was defined as, since it is "structurally
   equal to its right-hand side" (types.md §5.1); one that leads back to
   itself has none. *)
let definition env (t : Ty.t) : (Ty.type_id * definition) option =
  let types = Type_decls.types env in
  (* A distinct type's right-hand side may put a mode on the type it
     stands for, as `Wrap[&Obj]` does, so each step looks through it. *)
  let rec go chain (t : Ty.t) =
    let t = Ty.strip_mode t in
    match Types.distinct_step types chain t with
    | Some (chain, u) -> go chain u
    | None -> (
        match (t, Types.definition types t) with
        | Ty.Named (tid, _), Some ((Struct _ | Variant _ | Enum _ | Handle _) as d) -> Some (tid, d)
        (* Default: only a named type with a definition has one; any other type, a new one included,
           has none. *)
        | _ -> None)
  in
  go Types.distinct_start t

let accessible_sig_from package (s : S.t) =
  let hidden =
    match s.kind with
    (* `Point._hidden` is private by its member's name, `_Point` by its type's. *)
    | S.Constructor { member = Some m; _ } -> is_private m || is_private s.name
    (* Default: any other verb is private by its own name. *)
    | _ -> is_private s.name
  in
  match s.home with
  | S.Package p -> String.equal p package || not hidden
  | S.Namespace _ -> true

let accessible_sig ctx s = accessible_sig_from ctx.package s

(* Whether a constructor or an associated function belongs to [t] as a call
   writes it. One declared on an applied type, as `Int Box[Int].tag()`, belongs
   only to a type it fits (types.md §3.4); [open_], the parameters of a generic
   type written bare, fits each. *)
let belongs_to_type ~open_ (s : S.t) t =
  match s.S.kind with
  | S.Constructor { associated = Some owner; _ } when open_ = [] -> Option.is_some (Ty.unify ~open_:s.S.generics [] owner t)
  (* Default: any other constructor is selected by its arguments. *)
  | _ -> true
