(* Everything the passes share about one build: the declarations of every
   package, each file's import map, and the tables each later pass fills in.
   [start] makes one environment per check, and every pass takes it as an
   argument, so two checks share nothing.

   The passes run in order (docs/design/semantics.md §3). The tables are
   grouped by the pass that fills them: [names], [types], [verbs] and
   [instances], with the counters kept separately. [Semantics.check] installs
   a group's empty tables before the pass that fills them runs, and the
   passes after it read them through a view that has no way to write
   ([Names], [Type_table], [Verbs]). The type of an environment, ['caps t],
   lists what the pass holding it may read and write ([Core], below), so a
   pass's [reads] type states its read set and the type checker holds the
   pass to it. The tables are mutable because a pass fills
   them as it runs, revising some entries on the way (a subscript's result is
   [None] while it is computed, and a verb's promoted parameters grow until a
   fixed point settles). *)

module Cite = Diagnostic.Cite

module N = Sst.Nodes
module Span = Source.Span

(* ---------------------------------------------------------------------- *)
(* Diagnostics                                                            *)
(* ---------------------------------------------------------------------- *)

let where = Messages.where

let quote = Messages.quote

(* ---------------------------------------------------------------------- *)
(* Declarations                                                           *)
(* ---------------------------------------------------------------------- *)

type kind =
  | Type_decl of {
      name : N.Name.t;
      params : N.Generic_param.t list;
      value : N.Type_or_moulded.t;
      alias : bool;
      (* The type an associated alias is declared on (types.md §3.4); [name]
         is then the qualified `Type.Member`. *)
      owner : N.Name.t option;
    }
  (* [export] is the C symbol an exported lambda names (packages.md §8.2). *)
  (* [owner] names the type an associated constant is declared on
     (types.md §3.4), and [name] is then the qualified `Type.member`. *)
  | Constant of {
      name : N.Name.t;
      type_ : N.Type_expr.t;
      value : N.Expr.t;
      export : N.Name.t option;
      owner : N.Name.t option;
    }
  (* `Kind.member Type;`, a kind's associated constant requirement
     (generics.md §3.11); [name] is the bare member. *)
  | Constant_requirement of { owner : N.Name.t; name : N.Name.t; type_ : N.Type_expr.t }
  (* `alias Kind.Member = Right;`, a kind's associated alias requirement
     (generics.md §3.11); [name] is the bare member, and [value] names a
     kind or exactly one type. *)
  | Alias_requirement of { owner : N.Name.t; name : N.Name.t; value : N.Alias_value.t }
  | Verb of N.Verb_decl.t
  (* `kind Name = KindExpr` (generics.md §3.3), filed among the types: a
     kind's name is uppercase-initial and lives in the types' namespace. *)
  | Kind_decl of { name : N.Name.t; value : N.Kind.t }
  | Enum_map of {
      enum : N.Type_expr.t;
      property : N.Name.t;
      type_ : N.Type_expr.t;
      entries : (N.Name.t * N.Expr.t) list;
    }

(* The qualifiers and bare identifiers a file may write, and the packages and
   members they stand for (packages.md §3.3). *)
type file = {
  path : string;
  package : string;
  (* `import pkg` and `import pkg as alias`: the spelling before `$` and the
     package it names. *)
  qualifiers : (string, string * Span.t) Hashtbl.t;
  (* Every other form: a bare spelling and the members it brings, each as
     the package and the member's own name. An identifier that more than one
     import brings is either a legal overload set of functions or an error at
     the import (§3.8). *)
  bare : (string, bare) Hashtbl.t;
  (* The members an `import pkg$ hide [...]` leaves out, each with the
     package it leaves it out of (packages.md §3.3). *)
  hidden : (string, string) Hashtbl.t;
  (* In a file of a parameterized package, each of the package's parameters
     by name, standing for itself: a type parameter as its veiled type
     (packages.md §2.6). In a file of an instance, each with the argument the
     instance fills it with. Every scope of the file holds them. *)
  bound : (string * Ty.arg) list;
  header : (string * Ty.param) list;
}

and bare = { from : string; member : string; at : Span.t }

type decl = { id : int; package : string; file : file; span : Span.t; kind : kind }

type package = {
  (* The package's identity in the build: its name, after its stamp when it
     has one (Assembly). Declarations, types and symbols name the package by
     this identity. *)
  name : string;
  (* The name the package's files declare and its manifest gives it. *)
  declared : string;
  (* The package that each of this package's import keys names, by identity,
     when the driver gave the keys. *)
  imports : (string * string) list;
  (* Whether the package imports through those keys alone, which it does
     whenever the driver gave the build's imports; otherwise an import names
     a package by its name. *)
  keyed : bool;
  is_root : bool;
  (* The library packages the package's export lines name, by identity,
     each with the line's span (packages.md §8.3). *)
  mutable export_lines : (string * Span.t) list;
  files : file list;
  mutable decls : decl list;
  (* Plain-name lookup reads these two and nothing else. *)
  types : (string, decl) Hashtbl.t;
  values : (string, decl list) Hashtbl.t;
  (* Identifiers reached only by method lookup, kept so that an import of
     such an identifier can be told apart from an import of nothing
     (§3.6). *)
  method_names : (string, unit) Hashtbl.t;
  (* The methods whose subject is a type parameter (generics.md §3.7). No
     subject type leads to such a method, so it is found by its name, as a
     function is, and an import may bring it (packages.md §3.6). Each
     declaration of the name is bound to it. *)
  any_methods : (string, decl) Hashtbl.t;
  (* A parameterized package's parameters (packages.md §2.6), and [] for any
     other package, an instance included. A parameterized package is checked
     as it is declared, with each parameter standing for itself, and once
     more for each of its instances, which hold what the program runs
     ([is_template]). *)
  params : N.Generic_param.t list;
  (* For an instance of a parameterized package, the package it is an
     instance of and its arguments. *)
  instance_of : instance option;
  (* The instances this package's imports and export lines name, each as
     written, for pass 4 to check whether each argument satisfies its
     parameter ([Package_args]). *)
  mutable instance_uses : instance_use list;
}

and instance = { home : string; args : Ty.arg list }

(* An import or export line of the file [use_file] that names the instance
   [use_instance] with the arguments [written], whose path is at [use_at]. *)
and instance_use = { use_file : file; written : N.Generic_arg.t list; use_instance : string; use_at : Span.t }

let decl_name d =
  match d.kind with
  | Type_decl { name; _ } | Constant { name; _ } | Kind_decl { name; _ } -> name.N.Name.text
  | Constant_requirement { owner; name; _ } | Alias_requirement { owner; name; _ } ->
      owner.N.Name.text ^ "." ^ name.N.Name.text
  | Enum_map { property; _ } -> property.N.Name.text
  | Verb v -> (
      match v.N.Verb_decl.node with
      | N.Verb_decl.Func { name; _ } | N.Verb_decl.Meth { name; _ } -> name.N.Name.text
      | N.Verb_decl.Op { op; _ } -> Intrinsics.operator_token op.N.Operator.node
      | N.Verb_decl.Flip _ -> "~"
      | N.Verb_decl.Constructor _ -> "constructor"
      | N.Verb_decl.Subscript _ -> "[]")

(* The span of the identifier a declaration declares, when it writes one:
   an operator's token for an operator, and the member's identifier for a
   named constructor such as `Box.make`; none for an unnamed constructor, a
   flip or a subscript, which declare no identifier of their own. *)
let name_span d =
  match d.kind with
  | Type_decl { name; _ } | Constant { name; _ } | Kind_decl { name; _ } | Constant_requirement { name; _ }
  | Alias_requirement { name; _ } ->
      Some name.N.Name.span
  | Enum_map { property; _ } -> Some property.N.Name.span
  | Verb v -> (
      match v.N.Verb_decl.node with
      | N.Verb_decl.Func { name; _ } | N.Verb_decl.Meth { name; _ } -> Some name.N.Name.span
      | N.Verb_decl.Op { op; _ } -> Some op.N.Operator.span
      | N.Verb_decl.Constructor { member = Some m; _ } -> Some m.N.Name.span
      | N.Verb_decl.Flip _ | N.Verb_decl.Constructor { member = None; _ } | N.Verb_decl.Subscript _ -> None)

let is_private name = String.length name > 0 && name.[0] = '_'

let is_upper name =
  let name =
    if is_private name then String.sub name 1 (String.length name - 1) else name
  in
  String.length name > 0 && Char.uppercase_ascii name.[0] = name.[0]
  && Char.lowercase_ascii name.[0] <> name.[0]

let is_function d =
  match d.kind with
  | Verb { N.Verb_decl.node = N.Verb_decl.Func _; _ } -> true
  | _ -> false

(* ---------------------------------------------------------------------- *)
(* Tables the later passes fill in                                        *)
(* ---------------------------------------------------------------------- *)

(* A declared type's definition and its entry in pass 3's table live in
   [Types], which lowering reads too; these re-export them with their
   constructors and fields. *)
type definition = Types.definition =
  | Struct of (string * Ty.t) list
  | Variant of (string * Ty.t) list
  | Enum of string list
  | Distinct of Ty.t
  | Handle of Handle.t

type 'decl info = 'decl Types.info = {
  tid : Ty.type_id;
  decl : 'decl;
  params : Ty.param list;
  mutable definition : definition option;
  mutable reference : bool option;
}

type type_info = decl info

type alias_info = {
  alias_decl : decl;
  alias_params : Ty.param list;
  mutable target : Ty.t option;
  mutable resolving : bool;
}

(* Pass 4 files every verb where a call site finds it: constructors under the
   type they build, methods under their name, operators under their token,
   subscripts under nothing -- a subscript is found by its subject. *)
type type_key = Declared_type of Ty.type_id | Intrinsic_type of string * string

(* Enum maps by the enum they range over and the property they name. *)
type enum_map = {
  map_decl : decl;
  map_enum : Ty.type_id;
  map_ty : Ty.t;
}

(* A generic instance that pass 5 still has to check (sem-D12), with its
   provenance: the chain of instances that led to it, this one last, and
   the origin of their type arguments, where an error the instance exposes
   is reported (generics.md §3.6, §3.8). *)
type pending = {
  p_decl : decl;
  p_sig : Signature.t;
  p_subst : Ty.subst;
  p_at : Span.t;
  p_provenance : Provenance.t;
}

(* ---------------------------------------------------------------------- *)
(* One check's tables                                                     *)
(* ---------------------------------------------------------------------- *)

(* Passes 1 and 2 ([Collect]): the packages, in the order given, and every
   declaration by id. *)
type names = {
  packages : (string, package) Hashtbl.t;
  package_order : string list ref;
  decls : (int, decl) Hashtbl.t;
  (* The type parameters of the parameterized packages' headers, and the
     associated aliases that imports reach through them, in the order pass 1
     made them. *)
  header_params : header_param list ref;
}

(* A type parameter that pass 1 made for a package's header, or for an
   associated alias reached through one, `App.Params` in `import
   gui[App.Params] as g;`. [kind_written] holds the `AppKind` that its
   header or the alias's requirement writes, and the file that writes it, which pass 3
   resolves; [kind_repeated] holds the copies of `AppKind` in the headers of
   the package's other files; [reached] is the parameter and the alias's bare name. *)
and header_param = {
  header_param : Ty.param;
  kind_written : file * N.Kind.t;
  kind_repeated : N.Kind.t list;
  reached : (Ty.param * string) option;
}

(* A declared kind's requirements (generics.md §3.11) are signatures, which
   pass 4 builds after pass 3 has run. Until pass 4 installs the check of
   them ([Type_decls.install_requirements]), a kind's requirements are taken
   as met, and each check of a written type's arguments waits in [pending]
   to be run once more, with them. One compilation's tables hold its own, so
   no check of one program runs against another's requirements. *)
(* `alias K.Member = Right;`, a kind's associated alias requirement
   (generics.md §3.11), resolved in pass 3 so that a type's definition may
   name `T.Member`: under `alias Shooter.Ammo = Int;` the exact type `Int`,
   and `Weapon` in [satisfying] under `alias Shooter.Rifle =
   Weapon;`, with [Ty.Error] for [exactly]. [exactly] is resolved when first
   read, once every requirement is registered, since an alias it names may
   itself read `T.Member` ([Type_decls.exact_type]). *)
type alias_requirement = {
  alias_member : string;
  satisfying : Ty.kind_expr option;
  exactly : Ty.t Lazy.t;
  requirement_decl : decl;
  (* The type that satisfies `Shooter`, as the requirement reads. *)
  alias_self : Ty.param;
}

type kind_requirements = {
  (* The first requirement of the kind [tid] that a concrete type declares
     no match for, in words. *)
  mutable missing : Ty.t -> Ty.type_id -> string option;
  (* Whether a declared kind has requirements of its own. *)
  mutable has_requirements : Ty.type_id -> bool;
  (* Whether a type parameter of a kind carries a requirement matching each
     of the declared kind [tid]'s, whatever kind declares it. *)
  mutable carried : Ty.kind_expr -> Ty.type_id -> bool;
  (* `T.Rifle`, the associated alias [member] reached through the type
     parameter [T], by the requirement of it that `Shooter`, the kind of
     [T], carries (generics.md §3.8, §3.11): `Int` for `T.Ammo`, or a type
     parameter of kind `Weapon` for `T.Rifle`. [None] when `Shooter` carries
     no such requirement, or before pass 3 has built them. *)
  mutable member_param : Ty.param -> string -> Ty.t option;
  (* Each declared kind's alias requirements. *)
  alias_requirements : (Ty.type_id, alias_requirement) Hashtbl.t;
  mutable ready : bool;
  pending : (unit -> unit) Queue.t;
}

(* Pass 3 ([Type_decls]): each type and alias declaration, and each type by
   the id it declares. *)
type types = {
  type_infos : (int, type_info) Hashtbl.t;
  type_infos_by_id : (Ty.type_id, type_info) Hashtbl.t;
  alias_infos : (int, alias_info) Hashtbl.t;
  (* [type_infos_by_id] as [Types] reads it, with what it keeps about each
     type once pass 3 is done. *)
  table : Types.t;
  (* The check of kinds' requirements, which pass 4 installs. *)
  requirements : kind_requirements;
  (* Each kind declaration's expansion, by the declaration's id, with its
     size, and whether it is the first in its chain past the limit
     ([Type_decls.kind_expr]). *)
  kinds : (int, Ty.kind_expr * int * bool) Hashtbl.t;
}

(* The checks pass 3 holds back while it runs, in the order they were
   requested: whether a type is a reference type may depend on a definition
   not yet resolved, so the check of a marker, and the check of a type's
   explicitly written arguments against their [Ty.kind]s, wait until every type is
   defined. *)
type deferred = {
  marks : (Ty.t * Span.t) Queue.t;
  kinds : (Ty.t * (Ty.arg * Span.t) list * Span.t) Queue.t;
  (* Checks of type arguments as written, `^` included, against the
     storage they reach (generics.md §3.10), run once every type is
     defined. *)
  marked_args : (unit -> unit) Queue.t;
}

(* A kind's requirement (generics.md §3.11): a declaration without a body
   in the home package of the kind of [self], whose [signature] writes
   [self] wherever it writes the name of the kind of [self]. *)
type requirement = { self : Ty.param; signature : Signature.t; span : Span.t }

(* Pass 4 ([Verb_signatures]): every verb's signature, each enum map's type
   (pass 5 records each constant's type in the same table, [Constants]),
   every verb where a call site finds it -- constructors under the type they
   build, methods under their name, operators under their token, subscripts
   under nothing, since a subscript is found by its subject -- the enum maps,
   and each verb's number parameters: those it declares, and those promoted
   to number parameters because a call hands them to a number parameter. *)
type verbs = {
  signatures : (int, Signature.t) Hashtbl.t;
  constant_types : (int, Ty.t) Hashtbl.t;
  constructors : (type_key, Signature.t) Hashtbl.t;
  methods : (string, Signature.t) Hashtbl.t;
  operators : (N.Operator.node, Signature.t) Hashtbl.t;
  flips : Signature.t list ref;
  subscripts : Signature.t list ref;
  enum_maps : (Ty.type_id * string, enum_map list) Hashtbl.t;
  promoted : (int, string list) Hashtbl.t;
  own_numbers : (int, string list) Hashtbl.t;
  (* Each foreign handle type's [handle_kind], once every foreign verb that makes a
     handle of that type is known (ffi.md §4.2), and each foreign verb's C
     function, by declaration ([Foreign_decls]). *)
  handle_kinds : (Ty.type_id, Nodes.Decl.handle_kind) Hashtbl.t;
  (* The foreign capability each outside handle type belongs to (ffi.md
     §4.1). *)
  handle_owners : (Ty.type_id, Ty.type_id) Hashtbl.t;
  (* The capability parameters of the root package's `main` (effects.md
     §6.1), which its signature leaves out: the start-up code fills them,
     and its body binds them ([Verb_context]). *)
  entry_params : (int, Signature.param list) Hashtbl.t;
  foreign_verbs : (int, Nodes.Foreign.t) Hashtbl.t;
  (* Each declared kind's requirements, keyed by its type id; kept apart from
     [signatures], so lookup on a concrete type never finds one. *)
  requirements : (Ty.type_id, requirement) Hashtbl.t;
  (* Each associated constant (types.md §3.4) by its type and member, read
     as a requirement of one reads it ([Signature.Associated_constant]),
     which [Requirements] matches against. *)
  associated_constants : (Ty.type_id * string, Signature.t) Hashtbl.t;
}

(* Pass 5 ([Program]) requests generic instances while it checks bodies: the
   instances recorded, by key, the declarations instantiated at all, the
   declarations whose chain of instantiations ran past the limit, and the
   instances still to check. The instance being checked is the environment's
   provenance ([Core.within]). *)
type requests = {
  instance_keys : (string, unit) Hashtbl.t;
  instantiated : (int, unit) Hashtbl.t;
  runaway : (int, unit) Hashtbl.t;
  pending : pending Stack.t;
}

(* The verb a call in a generic body resolved to: a declared verb, by its owner, or a
   requirement of the kind of one of the body's type parameters. *)
type chosen_form = Construction | Operation | Flipped
type chosen = Declared_verb of Signature.owner | Requirement of Signature.t

(* What pass 5 resolved a call to, with the parameters in scope of the
   body that holds the call, each by its name and its id: the body's own type and number parameters, and
   those of its parameterized package. *)
type choice = { chosen_verb : chosen; chosen_params : (string * int) list }

(* Pass 5 ([Program] and [Check]): the instance requests, while instances may
   be requested -- a generic verb that nothing instantiates is checked where
   it is declared without requests, and requests no instances -- and the
   instances checked; a subscript's result type per set of arguments, which
   is [None] while it is computed so that a subscript that depends on itself
   is caught, and the body typed for it; and the field-constructor defaults
   the program carries. *)
type instances = {
  requests : requests option;
  checked : Nodes.Instance.t list ref;
  subscript_results : (string, Ty.t option) Hashtbl.t;
  subscript_instances :
    (string, Signature.t * Ty.subst * Nodes.Parameter.t list * Nodes.Expr.t * Provenance.t) Hashtbl.t;
  defaults : Nodes.Defaults.t list ref;
  (* The spans of the `==` operators a generic body applies through
     `@kinds$Equal`'s requirement, what each call to a constructor, an
     associated function or an operator chose in a generic body or in a
     parameterized package, by the home package and the call's form and span
     ([Chosen]), and the generic declarations whose body was read for them
     ([Program.read_ahead]). *)
  equal_operators : (Span.t, unit) Hashtbl.t;
  chosen : (string * chosen_form * Span.t, choice) Hashtbl.t;
  read_ahead : (int, unit) Hashtbl.t;
}

(* A block argument whose call has not resolved yet. A block fixes no type
   parameter and drives no overload (generics.md §5.5), so the checker types
   it only once its call has resolved: until then the call's argument names
   it by [deferred_id] ([Overloads.Pending.Deferred_block]), and [finish]
   types the block with its binder at a given type, once; [typed] keeps the
   result, in case a resolution is repeated. *)
type deferred_block = {
  deferred_id : int;
  finish : Ty.t -> Nodes.Block.t;
  mutable typed : Nodes.Block.t option;
}

(* The counters of a check's declarations, type parameters, locals and
   deferred blocks. [Intrinsics] made its own type parameters when it
   loaded, so a check numbers its type parameters after those. *)
type counters = { decl_ids : Fresh.t; param_ids : Fresh.t; local_ids : Fresh.t; block_ids : Fresh.t }

(* ---------------------------------------------------------------------- *)
(* What the passes after one read of it                                   *)
(* ---------------------------------------------------------------------- *)

(* A pass reads the groups of the passes before it through these read-only
   views. *)
module Names : sig
  type t

  val view : names -> t
  val package : t -> string -> package
  val package_order : t -> string list
  val decl : t -> int -> decl
  val fold_decls : (int -> decl -> 'a -> 'a) -> t -> 'a -> 'a
  val header_params : t -> header_param list
end = struct
  type t = names

  let view names = names
  let package t name = Hashtbl.find t.packages name
  let package_order t = !(t.package_order)
  let decl t id = Hashtbl.find t.decls id
  let fold_decls f t acc = Hashtbl.fold f t.decls acc
  let header_params t = !(t.header_params)
end

(* Pass 3 has run exactly when the view no longer holds the checks pass 3
   defers: [defining] makes the view pass 3 reads while it runs, and [view]
   makes the view pass 3 hands on. *)
module Type_table : sig
  type t

  val defining : types -> t
  val defined : t -> t
  val view : types -> t
  val deferred : t -> deferred option
  val table : t -> Types.t
  val requirements : t -> kind_requirements
  val kinds : t -> (int, Ty.kind_expr * int * bool) Hashtbl.t
  val type_info : t -> int -> type_info option
  val type_info_of_id : t -> Ty.type_id -> type_info option
  val alias_info : t -> int -> alias_info option
  val fold_type_infos : (int -> type_info -> 'a -> 'a) -> t -> 'a -> 'a
  val fold_alias_infos : (int -> alias_info -> 'a -> 'a) -> t -> 'a -> 'a
end = struct
  type t = { tables : types; deferred : deferred option }

  let defining tables = { tables; deferred = Some { marks = Queue.create (); kinds = Queue.create (); marked_args = Queue.create () } }
  let defined t = { t with deferred = None }
  let view tables = { tables; deferred = None }
  let deferred t = t.deferred
  let table t = t.tables.table
  let requirements t = t.tables.requirements
  let kinds t = t.tables.kinds
  let type_info t id = Hashtbl.find_opt t.tables.type_infos id
  let type_info_of_id t tid = Hashtbl.find_opt t.tables.type_infos_by_id tid
  let alias_info t id = Hashtbl.find_opt t.tables.alias_infos id
  let fold_type_infos f t acc = Hashtbl.fold f t.tables.type_infos acc
  let fold_alias_infos f t acc = Hashtbl.fold f t.tables.alias_infos acc
end

module Verbs : sig
  type t

  val view : verbs -> t
  val signature : t -> int -> Signature.t option
  val constant_type : t -> int -> Ty.t option

  val constructors : t -> type_key -> Signature.t list
  val methods : t -> string -> Signature.t list
  val fold_methods : (string -> Signature.t -> 'a -> 'a) -> t -> 'a -> 'a
  val operators : t -> N.Operator.node -> Signature.t list
  val flips : t -> Signature.t list
  val subscripts : t -> Signature.t list
  val enum_maps : t -> Ty.type_id * string -> enum_map list option
  val handle_kind : t -> Ty.type_id -> Nodes.Decl.handle_kind option
  val handle_owner : t -> Ty.type_id -> Ty.type_id option
  val entry_params : t -> int -> Signature.param list
  val foreign_verb : t -> int -> Nodes.Foreign.t option
  val requirements : t -> Ty.type_id -> requirement list
  val fold_signatures : (int -> Signature.t -> 'a -> 'a) -> t -> 'a -> 'a
  val associated_constant : t -> Ty.type_id -> string -> Signature.t option
end = struct
  type t = verbs

  let view verbs = verbs
  let signature t id = Hashtbl.find_opt t.signatures id
  let constant_type t id = Hashtbl.find_opt t.constant_types id
  let constructors t key = Hashtbl.find_all t.constructors key
  let methods t name = Hashtbl.find_all t.methods name
  let fold_methods f t acc = Hashtbl.fold f t.methods acc
  let operators t op = Hashtbl.find_all t.operators op
  let flips t = !(t.flips)
  let subscripts t = !(t.subscripts)
  let enum_maps t key = Hashtbl.find_opt t.enum_maps key
  let handle_kind t tid = Hashtbl.find_opt t.handle_kinds tid
  let handle_owner t tid = Hashtbl.find_opt t.handle_owners tid
  let entry_params t id = Option.value ~default:[] (Hashtbl.find_opt t.entry_params id)
  let foreign_verb t id = Hashtbl.find_opt t.foreign_verbs id
  let requirements t tid = List.rev (Hashtbl.find_all t.requirements tid)
  let fold_signatures f t acc = Hashtbl.fold f t.signatures acc
  let associated_constant t tid member = Hashtbl.find_opt t.associated_constants (tid, member)
end

(* One diagnostic a check reported. [about] is the place the error is about
   when the diagnostic is reported elsewhere, at an instance's origin
   ([Provenance.report]). [veiled] marks a forbidden use of a veiled value
   (generics.md §3.8): the check a generic body gets where it is declared
   keeps only these for an instantiated body, whose instances report every
   other error, and an instance's error about the place of one of these is
   the same mistake (Program). *)
type report = { diagnostic : Diagnostic.t; about : Span.t option; veiled : bool }

(* What one check produces for its caller, as opposed to the context it runs
   in: the diagnostics, the block arguments still waiting for their call,
   and the names the check resolved. A speculative check ([quietly]) gets a
   fresh one, so a field added here is reset by every speculative check
   without any caller naming it. *)
type per_check = {
  (* Newest first. *)
  reports : report list ref;
  (* The block arguments deferred by calls still being checked, newest
     first ([Overloads.defer_block]). *)
  pending_blocks : deferred_block list ref;
  (* The names this check resolved, when the caller asked for them
     (docs/design/language-server.md). *)
  uses : Uses.t;
}

(* What a check produces, before it has produced anything. It records the
   names it resolves only when given a recording [uses]. *)
let fresh_per_check ?(uses = Uses.create false) () =
  { reports = ref []; pending_blocks = ref []; uses }

(* Each group's tables, empty except for the entries the intrinsic namespaces
   supply. *)
let empty_names () =
  { packages = Hashtbl.create 16; package_order = ref []; decls = Hashtbl.create 256; header_params = ref [] }

let empty_types () =
  let type_infos_by_id = Hashtbl.create 64 in
  {
    type_infos = Hashtbl.create 64;
    type_infos_by_id;
    alias_infos = Hashtbl.create 16;
    table = Types.create type_infos_by_id;
    requirements =
      {
        missing = (fun _ _ -> None);
        has_requirements = (fun _ -> false);
        carried = (fun _ _ -> false);
        member_param = (fun _ _ -> None);
        alias_requirements = Hashtbl.create 8;
        ready = false;
        pending = Queue.create ();
      };
    kinds = Hashtbl.create 16;
  }

let empty_verbs () =
  let verbs =
    {
      signatures = Hashtbl.create 256;
      constant_types = Hashtbl.create 32;
      constructors = Hashtbl.create 64;
      methods = Hashtbl.create 64;
      operators = Hashtbl.create 32;
      flips = ref [];
      subscripts = ref Intrinsics.subscripts;
      enum_maps = Hashtbl.create 16;
      promoted = Hashtbl.create 64;
      own_numbers = Hashtbl.create 64;
      handle_kinds = Hashtbl.create 8;
      handle_owners = Hashtbl.create 8;
      entry_params = Hashtbl.create 1;
      foreign_verbs = Hashtbl.create 16;
      requirements = Hashtbl.create 16;
      associated_constants = Hashtbl.create 16;
    }
  in
  List.iter
    (fun (key, s) -> Hashtbl.add verbs.constructors (Intrinsic_type (fst key, snd key)) s)
    Intrinsics.constructors;
  List.iter (fun (name, s) -> Hashtbl.add verbs.methods name s) Intrinsics.methods;
  verbs

let requests () =
  {
    instance_keys = Hashtbl.create 32;
    instantiated = Hashtbl.create 32;
    runaway = Hashtbl.create 4;
    pending = Stack.create ();
  }

(* Pass 5's tables as the pass starts: instances may be requested. *)
let empty_instances () =
  {
    requests = Some (requests ());
    checked = ref [];
    subscript_results = Hashtbl.create 16;
    subscript_instances = Hashtbl.create 16;
    defaults = ref [];
    equal_operators = Hashtbl.create 16;
    chosen = Hashtbl.create 16;
    read_ahead = Hashtbl.create 16;
  }

(* ---------------------------------------------------------------------- *)
(* The environment, and what each pass may read and write of it           *)
(* ---------------------------------------------------------------------- *)

(* The environment a pass is given is ['caps t]: its type parameter lists the
   capabilities the pass holds, as tags, and every function that reads or
   writes a field of the environment requires the tag for that field. A pass
   annotates its entry point with a closed list of tags (its [reads] type),
   so a read the list does not name is a type error, and [Semantics.check]
   hands each pass the environment coerced to exactly that list
   (docs/design/semantics.md §3). The tags:

   - [`Names], [`Types], [`Verbs], [`Instances]: read the group of pass 1
     and 2, 3, 4 and 5 through its view ([Names], [Type_table], [Verbs]) or,
     for pass 5's own group, read and write [instances]. Passes 1 to 4 write
     their own group through the tables [Semantics.check] hands them as an
     argument, not through the environment.
   - [`Diagnostics]: report an error ([error], [veiled_error]) and read or
     rewrite what has been reported. Reporting renders the error through the
     environment's provenance ([Provenance.report]), which determines the
     span it is reported at and the note added to its message.
   - [`Uses]: record the names the check resolves ([uses]).
   - [`Pending_blocks]: queue and type the block arguments of the calls
     being checked ([pending_blocks]).
   - [`Provenance]: read the provenance ([provenance]) and make an
     environment with another ([within], [error_here]), as a check does
     when it enters a generic body or instance.
   - [`Decl_ids], [`Param_ids], [`Local_ids], [`Block_ids]: number a new
     declaration, type parameter, local or deferred block.
   - [`Interfaces]: read each package's C interface ([interface]).
   - [`Constant_values]: read and write each constant's typed value.
   - [`Set_constant_types]: record a constant's type in pass 4's table,
     which the [Verbs] view only reads. [with_verbs] adds it with [`Verbs],
     since the table exists only from then on.

   The type parameter is contravariant: an environment with more
   capabilities can be coerced to one with fewer ([:>]), never the other
   way. Only [start] and the [with_] functions below make an environment,
   and each adds the tag of the group it installs only once that group's
   tables exist, so a pass whose list names a group runs after the pass
   that fills it. *)
type base =
  [ `Diagnostics
  | `Uses
  | `Pending_blocks
  | `Provenance
  | `Decl_ids
  | `Param_ids
  | `Local_ids
  | `Block_ids
  | `Interfaces
  | `Constant_values ]

type named = [ base | `Names ]
type typed = [ named | `Types ]
type signed = [ typed | `Verbs | `Set_constant_types ]
type all = [ signed | `Instances ]

(* The identity of the home package of an instance, `clap` for
   `clap[synth$Synth]`, or of the package itself when it is no instance. *)
let home_of id = match String.index_opt id '[' with Some i -> String.sub id 0 i | None -> id

module Core : sig
  type -'caps t

  val start : ?uses:Uses.t -> ?interfaces:(string * C_interface.t) list -> unit -> base t
  val with_names : base t -> names -> named t
  val with_types : named t -> Type_table.t -> typed t
  val with_verbs : typed t -> verbs -> signed t
  val with_instances : signed t -> instances -> all t
  val names : [> `Names ] t -> Names.t
  val types : [> `Types ] t -> Type_table.t

  (* Pass 3 hands on the view of its tables with no deferred check once it
     has drained them. *)
  val types_defined : ([> `Types ] as 'c) t -> 'c t
  val verbs : [> `Verbs ] t -> Verbs.t
  val set_constant_type : [> `Set_constant_types ] t -> int -> Ty.t -> unit
  val instances : [> `Instances ] t -> instances

  (* [env] for a check whose result no program holds, as the check of a
     generic body or a parameterized package where it is declared is: it
     requests no instances, and what it types stays in tables of its own. *)
  val without_requests : ([> `Instances ] as 'c) t -> 'c t
  val reports : [> `Diagnostics ] t -> report list ref

  (* The diagnostics reported so far. *)
  val diagnostics : [> `Diagnostics ] t -> Diagnostic.t list
  val uses : [> `Uses ] t -> Uses.t
  val pending_blocks : [> `Pending_blocks ] t -> deferred_block list ref

  (* Everything a check has produced, for a test that inspects it. *)
  val produced : [> `Diagnostics | `Uses | `Pending_blocks ] t -> per_check
  val provenance : [> `Provenance ] t -> Provenance.t

  (* [env] running at the provenance [p], sharing everything else. *)
  val within : ([> `Provenance ] as 'c) t -> Provenance.t -> 'c t

  (* The error a check reports at [span], rendered through the provenance:
     inside an instance, at its origin and with the chain as a note. *)
  val error : [> `Diagnostics ] t -> Span.t -> string -> unit
  val veiled_error : [> `Diagnostics ] t -> Span.t -> string -> unit
  val error_here : [> `Provenance | `Diagnostics ] t -> Span.t -> string -> unit
  val fresh_decl_id : [> `Decl_ids ] t -> int
  val fresh_param :
    ?of_package:string -> [> `Param_ids ] t -> name:string -> kind:Ty.kind -> of_kind:Ty.kind_expr -> Ty.param
  val fresh_local_id : [> `Local_ids ] t -> int
  val fresh_block_id : [> `Block_ids ] t -> int

  (* The id the next deferred block will get. *)
  val next_block_id : [> `Block_ids ] t -> int
  val interface : [> `Interfaces ] t -> string -> C_interface.t option
  val constant_values : [> `Constant_values ] t -> (int, Nodes.Expr.t option) Hashtbl.t
  val quietly : ?uses:Uses.t -> 'c t -> ('c t -> 'a) -> 'a

  (* The environment of the check that every fork and every check without
     requests around [env] was made from: what a package constant's value is
     typed in, whichever check reads the constant first ([Constants]). *)
  val outermost : 'c t -> 'c t
end = struct
  (* The group slots are [None] until a [with_] function installs them, and
     the type parameter shows which are installed, so [group] never finds
     one missing. *)
  type -'caps t = {
    per_check : per_check;
    (* Where the check is running: in a generic body or instance, an error
       is reported at the instance's origin or names the body
       ([Provenance.report], sem-D12). *)
    provenance : Provenance.t;
    counters : counters;
    (* The declarations and definitions in each package's C code, by package
       identity (docs/design/ffi.md ffi-F6), which foreign verbs are checked
       against. *)
    interfaces : (string, C_interface.t) Hashtbl.t;
    (* Each package constant's typed value, by declaration id, once pass 5
       has typed it, and [None] while pass 5 is typing it, so a constant
       whose type comes from its value is not typed forever when its value
       names it ([Constants]). *)
    constant_values : (int, Nodes.Expr.t option) Hashtbl.t;
    names : names option;
    types : Type_table.t option;
    verbs : verbs option;
    instances : instances option;
    (* [None] in an environment no fork made. *)
    outer : 'caps t option;
  }

  let outermost env = Option.value ~default:env env.outer
  let group what = function
    | Some g -> g
    | None -> Diagnostic.bug ("the environment's " ^ what ^ " group is read before the pass that fills it")

  let start ?uses ?(interfaces = []) () =
    {
      per_check = fresh_per_check ?uses ();
      provenance = Provenance.Plain;
      counters =
        {
          decl_ids = Fresh.start ();
          param_ids = Fresh.start ~after:Intrinsics.last_param ();
          local_ids = Fresh.start ();
          block_ids = Fresh.start ();
        };
      interfaces = Hashtbl.of_seq (List.to_seq interfaces);
      constant_values = Hashtbl.create 16;
      names = None;
      types = None;
      verbs = None;
      instances = None;
      outer = None;
    }

  (* An environment gains a group, and a fork is never made of one that is
     still to gain one, so each starts with no [outer]. *)
  let with_names env names = { env with names = Some names; outer = None }
  let with_types env types = { env with types = Some types; outer = None }
  let with_verbs env verbs = { env with verbs = Some verbs; outer = None }
  let with_instances env instances = { env with instances = Some instances; outer = None }
  let names env = Names.view (group "names" env.names)
  let types env = group "types" env.types
  let types_defined env = { env with types = Some (Type_table.defined (types env)); outer = None }
  let verbs env = Verbs.view (group "verbs" env.verbs)
  let set_constant_type env id ty = Hashtbl.replace (group "verbs" env.verbs).constant_types id ty
  let instances env = group "instances" env.instances
  (* The results of the subscripts such a check types record no instance, so
     they stay out of the program's: a call the program makes types the
     subscript again. *)
  let without_requests env =
    let shared = instances env in
    let own =
      {
        shared with
        requests = None;
        checked = ref [];
        defaults = ref [];
        subscript_results = Hashtbl.copy shared.subscript_results;
      }
    in
    { env with instances = Some own; outer = Some (outermost env) }
  let reports env = env.per_check.reports
  let diagnostics env = List.map (fun r -> r.diagnostic) !(env.per_check.reports)
  let uses env = env.per_check.uses
  let pending_blocks env = env.per_check.pending_blocks
  let produced env = env.per_check
  let provenance env = env.provenance
  let within env p = { env with provenance = p }

  let add env ?(veiled = false) p span message =
    let diagnostic, about = Provenance.report p span message in
    env.per_check.reports := { diagnostic; about; veiled } :: !(env.per_check.reports)

  let error env span message = add env env.provenance span message

  (* A use of a veiled value that generics.md §3.8 forbids: reported where
     the generic body writes it, whether or not anything instantiates it. *)
  let veiled_error env span message = add env ~veiled:true (Provenance.in_place env.provenance) span message

  (* An error reported where [span] is even inside an instance: one about
     the chain of instantiations itself (sem-D12). *)
  let error_here env span message = add env (Provenance.in_place env.provenance) span message

  let fresh_decl_id env = Fresh.next env.counters.decl_ids
  let fresh_param ?of_package env ~name ~kind ~of_kind =
    Ty.fresh_param ?of_package env.counters.param_ids ~name ~kind ~of_kind
  let fresh_local_id env = Fresh.next env.counters.local_ids
  let fresh_block_id env = Fresh.next env.counters.block_ids
  let next_block_id env = Fresh.peek env.counters.block_ids
  (* An instance, `clap[synth$Synth]`, reads its home package's C
     interface, since it shares its home's files (packages.md §2.6). *)
  let interface env pkg = Hashtbl.find_opt env.interfaces (home_of pkg)
  let constant_values env = env.constant_values

  (* Runs [f] on a fork of [env] whose [per_check] is fresh, so nothing [f]
     produces reaches the caller: its diagnostics, uses of veiled values and
     deferred blocks stay in the fork, and it records no
     names. The fork has the capabilities of [env], no more. The fork writes
     nothing the caller's [per_check] holds, so the caller's [per_check] is
     the same afterwards however [f] ends, and a fork inside a fork leaves
     the outer fork's [per_check] as it was. Two forks of one [env] on two
     domains at once keep their own [per_check] too. A caller that keeps
     part of the fork's [per_check] reads it from the fork [f] is given
     (Program passes on the uses of veiled values). A caller that wants the
     names [f] resolves, without its diagnostics, passes its own [uses], and
     the fork records them there ([Type_decls.resolve_headers]).

     The fork shares the rest of [env], each for its own reason:
     - [provenance] is where [f] runs, not what it produces: an error [f]
       reports names the instance [f] is checked in. It is immutable, and
       [within] makes a new environment with another, so no fork changes
       the provenance of another.
     - [counters]: a declaration, parameter, local or deferred block numbered
       inside [f] stays distinct from every one numbered outside it, so an id
       [f] makes can never stand for another; [Overloads.with_call_blocks],
       for one, tells the blocks of the calls around [f] apart by their ids.
     - [interfaces], [constant_values] and the groups are
       facts about the program, the same whichever check computes them: a
       constant [f] types keeps its type. In particular a fork requests
       instances when [env] does; a check that must request none runs with
       [without_requests]. A constant's value is typed in the [outermost]
       environment, so its diagnostics and the instances it requests are
       kept even when a fork reads the constant first. *)
  let quietly ?uses env f = f { env with per_check = fresh_per_check ?uses (); outer = Some (outermost env) }
end

include Core

(* A check whose every group is filled but empty, as pass 5 sees it: a test
   of one of pass 5's parts runs against this check. *)
let create ?uses () =
  let env = start ?uses () in
  let env = with_names env (empty_names ()) in
  let env = with_types env (Type_table.view (empty_types ())) in
  let env = with_verbs env (empty_verbs ()) in
  with_instances env (empty_instances ())

(* ---------------------------------------------------------------------- *)
(* Reading them                                                           *)
(* ---------------------------------------------------------------------- *)

(* [env] inside an instance the tree holds, at the instance's provenance,
   which reports in place. *)
let in_instance env (i : Nodes.Instance.t) = within env i.Nodes.Instance.provenance

let package env name = Names.package (names env) name

(* Whether the package [name] is checked for its declarations alone, and
   holds nothing the program runs: a parameterized package, whose
   parameters stand for themselves, or an instance that such a package's
   files import with parameters of their own, `gui[App]` in the files of
   `clap` (packages.md §2.6). *)
let is_template env name =
  let p = package env name in
  p.params <> [] || match p.instance_of with Some i -> List.exists Ty.arg_veiled i.args | None -> false

(* The build's packages without its templates, in order. *)
let program_packages env = List.filter (fun name -> not (is_template env name)) (Names.package_order (names env))

(* The span of the parameter [name] of [pkg], or of its home when [pkg] is an
   instance: a name in scope in every file of the package (packages.md
   §2.6). *)
let package_param env pkg name =
  let p = package env pkg in
  let params = match p.instance_of with Some i -> (package env i.home).params | None -> p.params in
  List.find_map
    (fun (g : N.Generic_param.t) ->
      if String.equal g.N.Generic_param.name.N.Name.text name then Some g.N.Generic_param.name.N.Name.span else None)
    params

(* The package that a key in an import, or a qualifier, names from a file
   (dependencies.md §8). A key is an import path (packages.md §3.1): `pkg`
   for a package of the importing project, or `lib.pkg` for the shelf `pkg`
   of the dependency whose library its project's manifest keys `lib`. When
   the driver gave the build's imports, a package imports through its keys
   alone, and a package given no keys imports nothing (packages.md §4.3);
   otherwise a package imports another package by its declared name, which
   then has to name one package of the build, and a build that was given no
   keys knows no library a path could name. *)
type key =
  | Found of string
  | Own
  | Unknown
  | Not_given
  | Ambiguous of string list
  | No_libraries
  | No_library of string
  | No_shelf of string * string

(* A path's library key and shelf name, when it names a dependency's
   shelf. *)
let library_path key =
  match String.index_opt key '.' with
  | Some i -> Some (String.sub key 0 i, String.sub key (i + 1) (String.length key - i - 1))
  | None -> None

(* A path a key the driver gave does not hold: a dependency's shelf names its
   library, which the package may reach through no key at all, or which
   offers it no such shelf. *)
let not_given (own : package) key =
  match library_path key with
  | None -> Not_given
  | Some (library, shelf) ->
      let prefix = library ^ "." in
      if List.exists (fun (k, _) -> String.starts_with ~prefix k) own.imports then No_shelf (library, shelf)
      else No_library library

let resolve_key env (file : file) key =
  let own = package env file.package in
  match own.keyed with
  | true -> (
      match List.assoc_opt key own.imports with
      | Some id when String.equal id own.name -> Own
      | Some id -> Found id
      | None -> if String.equal key own.declared then Own else not_given own key)
  | false -> (
      if library_path key <> None then No_libraries
      else if String.equal key own.declared then Own
      else
        (* An instance shares its home package's name, and is named only
           through an import of its home with its arguments. *)
        let named id =
          let p = package env id in
          p.instance_of = None && String.equal p.declared key
        in
        match List.filter named (Names.package_order (names env)) with
        | [ id ] -> Found id
        | [] -> Unknown
        | ids -> Ambiguous ids)

let key_message key = function
  | Ambiguous ids ->
      Some
        (Printf.sprintf
           "%s could be %s; the driver says which one this package imports with \
            `--import`"
           (quote key)
           (String.concat " or " (List.map quote ids)))
  | Unknown -> Some (Printf.sprintf "no package named %s is part of this build" (quote key))
  | Not_given ->
      Some
        (Cite.spec "packages.md" [ "4.3" ] @@ Printf.sprintf
           "this package may not import %s, which is not among the packages its place in \
            its project lets it import"
           (quote key))
  | No_library library ->
      Some
        (Cite.spec "packages.md" [ "3.1" ] @@ Printf.sprintf
           "this package reaches no library keyed %s, so it cannot import %s; a key names a \
            dependency in its project's manifest"
           (quote library) (quote key))
  | No_shelf (library, shelf) ->
      Some
        (Cite.spec "packages.md" [ "4.3" ] @@ Printf.sprintf
           "the library keyed %s offers this package no shelf %s"
           (quote library) (quote shelf))
  | No_libraries ->
      Some
        (Cite.spec "packages.md" [ "3.1" ] @@ Printf.sprintf
           "%s names a dependency's shelf through its library's key, and this build was given \
            no library keys; the driver gives them with `--import`"
           (quote key))
  | Found _ | Own -> None

(* ---------------------------------------------------------------------- *)
(* Plain-name lookup                                                      *)
(* ---------------------------------------------------------------------- *)

(* Whether another package may reach a declaration: every declaration except
   those named with a leading `_` (packages.md §4.1). A kind a parameterized
   package declares is one declaration of the package, which its instances
   share, so each of them reaches it. *)
let accessible ~from (d : decl) =
  let home = match d.kind with Kind_decl _ -> home_of from | _ -> from in
  String.equal d.package from || String.equal d.package home || not (is_private (decl_name d))

let package_types env pkg name =
  Option.to_list (Hashtbl.find_opt (package env pkg).types name)

let package_values env pkg name =
  Option.value ~default:[] (Hashtbl.find_opt (package env pkg).values name)

(* The names of the members that `import pkg$` brings: the public types and
   values, and the public methods of a subject of any type. A method of
   another subject is found through its subject's type (functions.md §6.1). *)
let importable_names env pkg =
  let target = package env pkg in
  let names table acc = Hashtbl.fold (fun n _ acc -> n :: acc) table acc in
  names target.types (names target.values (names target.any_methods []))
  |> List.filter (fun n -> not (is_private n))
  |> List.sort_uniq String.compare

(* The declarations a bare identifier stands for in a file: its own package's
   declarations of that identifier, and every member its imports bring under
   that spelling (packages.md §3.2–§3.3). *)
let bare_entries (file : file) name ~members =
  let own = members file.package name in
  let imported =
    Hashtbl.find_all file.bare name
    |> List.concat_map (fun b -> members b.from b.member)
    |> List.filter (accessible ~from:file.package)
  in
  own @ imported

let lookup_types env file name = bare_entries file name ~members:(package_types env)
let lookup_values env file name = bare_entries file name ~members:(package_values env)

(* The value declarations a file writes by a bare identifier: functions and
   package constants. A method is reached only after `:` or `!`, so a
   symbol may share a method's identifier (lexical.md §4.5). [Scope] checks
   every declaration against these. *)
let bare_values env file name =
  List.filter
    (fun d ->
      match d.kind with
      | Constant _ | Verb { N.Verb_decl.node = N.Verb_decl.Func _; _ } -> true
      | _ -> false)
    (lookup_values env file name)

(* `q$name`: the package the file spells `q`, and its members named
   [name]. [Error] carries the diagnostic's text. *)
let qualified_package env (file : file) q =
  match Hashtbl.find_opt file.qualifiers q with
  | Some (pkg, _) -> Ok pkg
  | None -> (
      match resolve_key env file q with
      | Own ->
          Error
            (Printf.sprintf
               "%s is this file's own package, whose members are written \
                unqualified"
               (quote q))
      | Found id when Hashtbl.fold (fun _ (p, _) acc -> acc || p = id) file.qualifiers false ->
          Error (Printf.sprintf "this file spells the package %s another way" (quote q))
      | _ -> Error (Printf.sprintf "no import in this file spells a package %s" (quote q)))

let qualified env (file : file) q name ~members =
  Result.map
    (fun pkg ->
      let found = members pkg name in
      let reachable = List.filter (accessible ~from:file.package) found in
      (pkg, found, reachable))
    (qualified_package env file q)

(* For an identifier that is not in scope: another package of the build that
   declares an accessible declaration of that identifier, which is almost
   always the import the file is missing. *)
let declared_elsewhere env (file : file) name ~members =
  List.find_opt
    (fun pkg ->
      (not (String.equal pkg file.package))
      && (package env pkg).instance_of = None
      && List.exists (fun d -> not (is_private (decl_name d))) (members pkg name))
    (Names.package_order (names env))

let missing_import_hint env (file : file) name ~members =
  match declared_elsewhere env file name ~members with
  | Some pkg when Hashtbl.find_all file.hidden name |> List.mem pkg ->
      Printf.sprintf "; this file's import of %s hides it" (quote pkg)
  | Some pkg ->
      Printf.sprintf "; the package %s declares one, and like every package it needs an import"
        (quote pkg)
  | None -> ""
