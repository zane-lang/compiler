(* The interface of [Env] (lib/tst/model/env.ml): the values the other modules of
   the compiler use. Each is described where env.ml defines it. *)

module Cite = Diagnostic.Cite
module N = Sst.Nodes
module Span = Source.Span

val where : Source.Span.t -> string
val quote : string -> string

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
  | Constant of {
      name : N.Name.t;
      type_ : N.Type_expr.t;
      value : N.Expr.t;
      export : N.Name.t option;
      owner : N.Name.t option;
    }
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

type file = {
  path : string;
  package : string;
  qualifiers : (string, string * Span.t) Hashtbl.t;
  bare : (string, bare) Hashtbl.t;
  hidden : (string, string) Hashtbl.t;
  bound : (string * Ty.arg) list;
  (* The parameters of the package's header, by name: in a file of an instance
     too, where [bound] holds the arguments, these are the parameters of the
     package it is an instance of, which the language server's index names
     ([Uses.parameter]). *)
  header : (string * Ty.param) list;
}

and bare = { from : string; member : string; at : Span.t }

type decl = { id : int; package : string; file : file; span : Span.t; kind : kind }

type package = {
  name : string;
  declared : string;
  imports : (string * string) list;
  keyed : bool;
  is_root : bool;
  mutable export_lines : (string * Span.t) list;
  files : file list;
  mutable decls : decl list;
  types : (string, decl) Hashtbl.t;
  values : (string, decl list) Hashtbl.t;
  method_names : (string, unit) Hashtbl.t;
  any_methods : (string, decl) Hashtbl.t;
  params : N.Generic_param.t list;
  instance_of : instance option;
  mutable instance_uses : instance_use list;
}

and instance = { home : string; args : Ty.arg list }
and instance_use = { use_file : file; written : N.Generic_arg.t list; use_instance : string; use_at : Span.t }

val decl_name : decl -> string
val name_span : decl -> Cst.Nodes.Span.t option
val is_private : string -> bool
val is_upper : string -> bool
val is_function : decl -> bool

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

type type_key = Declared_type of Ty.type_id | Intrinsic_type of string * string
type enum_map = { map_decl : decl; map_enum : Ty.type_id; map_ty : Ty.t }

type pending = {
  p_decl : decl;
  p_sig : Signature.t;
  p_subst : Ty.subst;
  p_at : Span.t;
  p_provenance : Provenance.t;
}

type names = {
  packages : (string, package) Hashtbl.t;
  package_order : string list ref;
  decls : (int, decl) Hashtbl.t;
  header_params : header_param list ref;
}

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

type types = {
  type_infos : (int, type_info) Hashtbl.t;
  type_infos_by_id : (Ty.type_id, type_info) Hashtbl.t;
  alias_infos : (int, alias_info) Hashtbl.t;
  table : Types.t;
  requirements : kind_requirements;
  kinds : (int, Ty.kind_expr * int * bool) Hashtbl.t;
}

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
  associated_constants : (Ty.type_id * string, Signature.t) Hashtbl.t;
}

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
type choice = { chosen_verb : chosen; chosen_params : (string * int) list }

type instances = {
  requests : requests option;
  checked : Nodes.Instance.t list ref;
  subscript_results : (string, Ty.t option) Hashtbl.t;
  subscript_instances :
    ( string,
      Signature.t * Ty.subst * Nodes.Parameter.t list * Nodes.Expr.t * Provenance.t )
    Hashtbl.t;
  defaults : Nodes.Defaults.t list ref;
  (* The spans of the `==` operators a generic body applies through
     `@kinds$Equal`'s requirement, what each call to a constructor, an
     associated function or an operator chose in a generic body, by the
     body's package and the call's form and span ([Chosen]), and the generic
     declarations whose body was read for them ([Program.read_ahead]). *)
  equal_operators : (Span.t, unit) Hashtbl.t;
  chosen : (string * chosen_form * Span.t, choice) Hashtbl.t;
  read_ahead : (int, unit) Hashtbl.t;
}

type deferred_block = {
  deferred_id : int;
  finish : Ty.t -> Nodes.Block.t;
  mutable typed : Nodes.Block.t option;
}

type counters = {
  decl_ids : Fresh.t;
  param_ids : Fresh.t;
  local_ids : Fresh.t;
  block_ids : Fresh.t;
}

module Names : sig
  type t

  val view : names -> t
  val package : t -> string -> package
  val package_order : t -> string list
  val decl : t -> int -> decl
  val fold_decls : (int -> decl -> 'a -> 'a) -> t -> 'a -> 'a
  val header_params : t -> header_param list
end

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

  (* The associated constant [member] of a declared type, as a signature
     with no parameters whose result is its type (types.md §3.4). *)
  val associated_constant : t -> Ty.type_id -> string -> Signature.t option
end

type report = { diagnostic : Diagnostic.t; about : Span.t option; veiled : bool }

type per_check = {
  reports : report list ref;
  pending_blocks : deferred_block list ref;
  uses : Uses.t;
}

val empty_names : unit -> names
val empty_types : unit -> types
val empty_verbs : unit -> verbs
val requests : unit -> requests
val empty_instances : unit -> instances

type base =
  [ `Block_ids
  | `Constant_values
  | `Decl_ids
  | `Diagnostics
  | `Interfaces
  | `Local_ids
  | `Param_ids
  | `Pending_blocks
  | `Provenance
  | `Uses ]

type named =
  [ `Block_ids
  | `Constant_values
  | `Decl_ids
  | `Diagnostics
  | `Interfaces
  | `Local_ids
  | `Names
  | `Param_ids
  | `Pending_blocks
  | `Provenance
  | `Uses ]

type typed =
  [ `Block_ids
  | `Constant_values
  | `Decl_ids
  | `Diagnostics
  | `Interfaces
  | `Local_ids
  | `Names
  | `Param_ids
  | `Pending_blocks
  | `Provenance
  | `Types
  | `Uses ]

type signed =
  [ `Block_ids
  | `Constant_values
  | `Decl_ids
  | `Diagnostics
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

type all =
  [ `Block_ids
  | `Constant_values
  | `Decl_ids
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

module Core : sig
  type -'caps t

  val start : ?uses:Uses.t -> ?interfaces:(string * C_interface.t) list -> unit -> base t
  val with_names : base t -> names -> named t
  val with_types : named t -> Type_table.t -> typed t
  val with_verbs : typed t -> verbs -> signed t
  val with_instances : signed t -> instances -> all t
  val names : [> `Names ] t -> Names.t
  val types : [> `Types ] t -> Type_table.t
  val types_defined : ([> `Types ] as 'c) t -> 'c t
  val verbs : [> `Verbs ] t -> Verbs.t
  val set_constant_type : [> `Set_constant_types ] t -> int -> Ty.t -> unit
  val instances : [> `Instances ] t -> instances
  val without_requests : ([> `Instances ] as 'c) t -> 'c t
  val reports : [> `Diagnostics ] t -> report list ref
  val diagnostics : [> `Diagnostics ] t -> Diagnostic.t list
  val uses : [> `Uses ] t -> Uses.t
  val pending_blocks : [> `Pending_blocks ] t -> deferred_block list ref
  val produced : [> `Diagnostics | `Pending_blocks | `Uses ] t -> per_check
  val provenance : [> `Provenance ] t -> Provenance.t
  val within : ([> `Provenance ] as 'c) t -> Provenance.t -> 'c t
  val error : [> `Diagnostics ] t -> Span.t -> string -> unit
  val veiled_error : [> `Diagnostics ] t -> Span.t -> string -> unit
  val error_here : [> `Diagnostics | `Provenance ] t -> Span.t -> string -> unit
  val fresh_decl_id : [> `Decl_ids ] t -> int
  val fresh_param :
    ?of_package:string -> [> `Param_ids ] t -> name:string -> kind:Ty.kind -> of_kind:Ty.kind_expr -> Ty.param
  val fresh_local_id : [> `Local_ids ] t -> int
  val fresh_block_id : [> `Block_ids ] t -> int
  val next_block_id : [> `Block_ids ] t -> int
  val interface : [> `Interfaces ] t -> string -> C_interface.t option
  val constant_values : [> `Constant_values ] t -> (int, Nodes.Expr.t option) Hashtbl.t
  val quietly : ?uses:Uses.t -> 'c t -> ('c t -> 'a) -> 'a
  val outermost : 'c t -> 'c t
end

type 'caps t = 'caps Core.t

val start : ?uses:Uses.t -> ?interfaces:(string * C_interface.t) list -> unit -> base t
val with_names : base t -> names -> named t
val with_types : named t -> Type_table.t -> typed t
val with_verbs : typed t -> verbs -> signed t
val with_instances : signed t -> instances -> all t
val names : [> `Names ] t -> Names.t
val types : [> `Types ] t -> Type_table.t
val types_defined : ([> `Types ] as 'c) t -> 'c t
val verbs : [> `Verbs ] t -> Verbs.t
val set_constant_type : [> `Set_constant_types ] t -> int -> Ty.t -> unit
val instances : [> `Instances ] t -> instances
val without_requests : ([> `Instances ] as 'c) t -> 'c t
val reports : [> `Diagnostics ] t -> report list ref
val diagnostics : [> `Diagnostics ] t -> Diagnostic.t list
val uses : [> `Uses ] t -> Uses.t
val pending_blocks : [> `Pending_blocks ] t -> deferred_block list ref
val produced : [> `Diagnostics | `Pending_blocks | `Uses ] t -> per_check
val provenance : [> `Provenance ] t -> Provenance.t
val within : ([> `Provenance ] as 'c) t -> Provenance.t -> 'c t
val error : [> `Diagnostics ] t -> Span.t -> string -> unit
val veiled_error : [> `Diagnostics ] t -> Span.t -> string -> unit
val error_here : [> `Diagnostics | `Provenance ] t -> Span.t -> string -> unit
val fresh_decl_id : [> `Decl_ids ] t -> int
val fresh_param :
    ?of_package:string -> [> `Param_ids ] t -> name:string -> kind:Ty.kind -> of_kind:Ty.kind_expr -> Ty.param
val fresh_local_id : [> `Local_ids ] t -> int
val fresh_block_id : [> `Block_ids ] t -> int
val next_block_id : [> `Block_ids ] t -> int
val interface : [> `Interfaces ] t -> string -> C_interface.t option
val constant_values : [> `Constant_values ] t -> (int, Nodes.Expr.t option) Hashtbl.t
val quietly : ?uses:Uses.t -> 'c t -> ('c t -> 'a) -> 'a
val outermost : 'c t -> 'c t
val create : ?uses:Uses.t -> unit -> all t
val in_instance : ([> `Provenance ] as 'c) t -> Nodes.Instance.t -> 'c t
val home_of : string -> string
val package : [> `Names ] t -> string -> package
val is_template : [> `Names ] t -> string -> bool
val program_packages : [> `Names ] t -> string list

(* The span of the parameter [name] of a package, or of its home when the
   package is an instance (packages.md §2.6). *)
val package_param : [> `Names ] t -> string -> string -> Span.t option

type key =
  | Found of string
  | Own
  | Unknown
  | Not_given
  | Ambiguous of string list
  | No_libraries
  | No_library of string
  | No_shelf of string * string

val resolve_key : [> `Names ] t -> file -> String.t -> key
val key_message : string -> key -> string option
val accessible : from:String.t -> decl -> bool
val package_types : [> `Names ] t -> string -> string -> decl list
val package_values : [> `Names ] t -> string -> string -> decl list
val importable_names : [> `Names ] t -> string -> string list
val lookup_types : [> `Names ] t -> file -> string -> decl list
val lookup_values : [> `Names ] t -> file -> string -> decl list
val bare_values : [> `Names ] t -> file -> string -> decl list
val qualified_package : [> `Names ] t -> file -> String.t -> (string, string) result

val qualified :
  [> `Names ] t ->
  file ->
  String.t ->
  'a ->
  members:(string -> 'a -> decl list) ->
  (string * decl list * decl list, string) result

val missing_import_hint :
  [> `Names ] t -> file -> string -> members:(String.t -> string -> decl list) -> string
