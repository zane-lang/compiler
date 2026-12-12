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

(* The file and line of a second location, for a message that points at
   two places. *)
let where (span : Span.t) =
  Printf.sprintf "%s:%d" span.Span.start_.Lexing.pos_fname
    span.Span.start_.Lexing.pos_lnum

let quote s = "`" ^ s ^ "`"

(* ---------------------------------------------------------------------- *)
(* Declarations                                                           *)
(* ---------------------------------------------------------------------- *)

type kind =
  | Type_decl of {
      name : N.Name.t;
      params : N.Generic_param.t list;
      value : N.Type_or_moulded.t;
      alias : bool;
    }
  (* [export] is the C symbol an exported lambda names (packages.md §8.2). *)
  | Constant of { name : N.Name.t; type_ : N.Type_expr.t; value : N.Expr.t; export : N.Name.t option }
  | Verb of N.Verb_decl.t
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
}

let decl_name d =
  match d.kind with
  | Type_decl { name; _ } | Constant { name; _ } -> name.N.Name.text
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
  | Type_decl { name; _ } | Constant { name; _ } -> Some name.N.Name.span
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

(* A generic instance that pass 5 still has to check (D12), with the
   declarations of the instances being checked when it was requested,
   innermost first: the chain of instantiations that led to it. *)
type pending = {
  p_decl : decl;
  p_sig : Signature.t;
  p_subst : Ty.subst;
  p_at : Span.t;
  p_chain : int list;
  (* The call outside every instance that began this instance's chain: the
     origin of its type arguments, where an error the instance exposes is
     reported (generics.md §3.6, §3.8). *)
  p_origin : Span.t;
  (* The path from [p_origin] to this instance: each instance along the
     chain, with its arguments and where the previous instance calls it. *)
  p_path : string list;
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
}

(* The checks pass 3 holds back while it runs, in the order they were
   requested: whether a type is a reference type may depend on a definition
   not yet resolved, so the check of a marker, and the check of a type's
   explicitly written arguments against their [Ty.kind]s, wait until every type is
   defined. *)
type deferred = {
  marks : (Ty.t * Span.t) Queue.t;
  kinds : (Ty.t * (Ty.arg * Span.t) list * Span.t) Queue.t;
}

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
  foreign_verbs : (int, Nodes.Foreign.t) Hashtbl.t;
}

(* Pass 5 ([Program]) requests generic instances while it checks bodies: the
   instances recorded, by key, the declarations instantiated at all, the
   declarations whose chain of instantiations ran past the limit, the
   instances still to check, and the chain of the instance being checked
   (empty outside an instance). *)
type requests = {
  instance_keys : (string, unit) Hashtbl.t;
  instantiated : (int, unit) Hashtbl.t;
  runaway : (int, unit) Hashtbl.t;
  pending : pending Stack.t;
  current_chain : int list ref;
  (* The origin and path of the instance being checked, which an instance it
     requests extends. *)
  current_path : (Span.t * string list) option ref;
}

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
  subscript_instances : (string, Signature.t * Ty.subst * Nodes.Parameter.t list * Nodes.Expr.t) Hashtbl.t;
  defaults : Nodes.Defaults.t list ref;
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

(* The next numbers for a declaration, a type parameter and a local.
   [Intrinsics] made its own type parameters when it loaded, so a check
   numbers its type parameters after those. *)
type counters = {
  next_decl : int ref;
  next_param : int ref;
  next_local : int ref;
  next_block : int ref;
}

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
end = struct
  type t = names

  let view names = names
  let package t name = Hashtbl.find t.packages name
  let package_order t = !(t.package_order)
  let decl t id = Hashtbl.find t.decls id
  let fold_decls f t acc = Hashtbl.fold f t.decls acc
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
  val type_info : t -> int -> type_info option
  val type_info_of_id : t -> Ty.type_id -> type_info option
  val alias_info : t -> int -> alias_info option
  val fold_type_infos : (int -> type_info -> 'a -> 'a) -> t -> 'a -> 'a
  val fold_alias_infos : (int -> alias_info -> 'a -> 'a) -> t -> 'a -> 'a
end = struct
  type t = { tables : types; deferred : deferred option }

  let defining tables = { tables; deferred = Some { marks = Queue.create (); kinds = Queue.create () } }
  let defined t = { t with deferred = None }
  let view tables = { tables; deferred = None }
  let deferred t = t.deferred
  let table t = t.tables.table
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
  val foreign_verb : t -> int -> Nodes.Foreign.t option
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
  let foreign_verb t id = Hashtbl.find_opt t.foreign_verbs id
end

(* What one check produces for its caller, as opposed to the context it runs
   in: the diagnostics, the errors relocated to an origin, the uses of veiled
   values, the block arguments still waiting for their call, and the names
   the check resolved. A speculative check ([quietly]) gets a fresh one, so a
   field added here is reset by every speculative check without any caller
   naming it. *)
type per_check = {
  diagnostics : Diagnostic.t list ref;
  (* Each error reported at an origin, with the place in the body it is
     about. *)
  relocated : (Diagnostic.t * Span.t) list ref;
  (* The forbidden uses of veiled values (generics.md §3.8), kept apart from
     [diagnostics] until the check a generic body gets where it is declared
     has run: that check keeps only these for an instantiated body, whose
     instances report every other error, and an instance's error at the
     span of one of these is the same mistake (Program). *)
  veiled_diagnostics : Diagnostic.t list ref;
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
  { diagnostics = ref []; relocated = ref []; veiled_diagnostics = ref []; pending_blocks = ref []; uses }

(* The parameters [Intrinsics] made when it loaded. *)
let intrinsic_params = !Ty.next_param

(* Each group's tables, empty except for the entries the intrinsic namespaces
   supply. *)
let empty_names () = { packages = Hashtbl.create 16; package_order = ref []; decls = Hashtbl.create 256 }

let empty_types () =
  let type_infos_by_id = Hashtbl.create 64 in
  { type_infos = Hashtbl.create 64; type_infos_by_id; alias_infos = Hashtbl.create 16; table = Types.create type_infos_by_id }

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
      foreign_verbs = Hashtbl.create 16;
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
    current_chain = ref [];
    current_path = ref None;
  }

(* Pass 5's tables as the pass starts: instances may be requested. *)
let empty_instances () =
  {
    requests = Some (requests ());
    checked = ref [];
    subscript_results = Hashtbl.create 16;
    subscript_instances = Hashtbl.create 16;
    defaults = ref [];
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
     rewrite what has been reported. Reporting reads the origin and the note:
     the origin holds the span an error is reported at, and the note holds
     the text added to its message.
   - [`Uses]: record the names the check resolves ([uses]).
   - [`Pending_blocks]: queue and type the block arguments of the calls
     being checked ([pending_blocks]).
   - [`Origin], [`Note]: set the origin errors are reported at
     ([at_origin], [error_here]) and the note they carry ([with_note],
     [in_instance]).
   - [`Decl_ids], [`Param_ids], [`Local_ids], [`Block_ids]: number a new
     declaration, type parameter, local or deferred block.
   - [`Interfaces]: read each package's C interface ([interface]).
   - [`Foreign_locals], [`Set_foreign_locals]: read and write which locals
     are foreign variables.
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
  | `Origin
  | `Note
  | `Decl_ids
  | `Param_ids
  | `Local_ids
  | `Block_ids
  | `Interfaces
  | `Foreign_locals
  | `Set_foreign_locals
  | `Constant_values ]

type named = [ base | `Names ]
type typed = [ named | `Types ]
type signed = [ typed | `Verbs | `Set_constant_types ]
type all = [ signed | `Instances ]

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

  (* Pass 5 closes its queue of instance requests before it checks the
     generic verbs nothing instantiates. *)
  val without_requests : ([> `Instances ] as 'c) t -> 'c t
  val diagnostics : [> `Diagnostics ] t -> Diagnostic.t list ref
  val relocated : [> `Diagnostics ] t -> (Diagnostic.t * Span.t) list ref
  val veiled_diagnostics : [> `Diagnostics ] t -> Diagnostic.t list ref
  val uses : [> `Uses ] t -> Uses.t
  val pending_blocks : [> `Pending_blocks ] t -> deferred_block list ref

  (* Everything a check has produced, for a test that inspects it. *)
  val produced : [> `Diagnostics | `Uses | `Pending_blocks ] t -> per_check
  val origin : [> `Origin ] t -> Span.t option
  val note : [> `Note ] t -> string option

  (* The error a check reports at [span]: relocated to the origin, with the
     note, inside an instance. *)
  val error : [> `Diagnostics ] t -> Span.t -> string -> unit
  val veiled_error : [> `Diagnostics ] t -> Span.t -> string -> unit
  val at_origin : [> `Origin ] t -> Span.t -> (unit -> 'a) -> 'a
  val error_here : [> `Origin | `Diagnostics ] t -> Span.t -> string -> unit
  val with_note : [> `Note ] t -> string -> (unit -> 'a) -> 'a
  val fresh_decl_id : [> `Decl_ids ] t -> int
  val fresh_param : [> `Param_ids ] t -> name:string -> kind:Ty.kind -> Ty.param
  val fresh_local_id : [> `Local_ids ] t -> int
  val fresh_block_id : [> `Block_ids ] t -> int

  (* The id the next deferred block will get. *)
  val next_block_id : [> `Block_ids ] t -> int
  val interface : [> `Interfaces ] t -> string -> C_interface.t option
  val is_foreign_local : [> `Foreign_locals ] t -> int -> bool
  val set_foreign_local : [> `Set_foreign_locals ] t -> int -> unit
  val constant_values : [> `Constant_values ] t -> (int, Nodes.Expr.t option) Hashtbl.t
  val quietly : 'c t -> ('c t -> 'a) -> 'a
end = struct
  (* The group slots are [None] until a [with_] function installs them, and
     the type parameter shows which are installed, so [group] never finds
     one missing. *)
  type -'caps t = {
    per_check : per_check;
    (* Set while a generic instance's body is typed: the origin of its type
       arguments, where its errors are reported, each naming the path from
       there to the place in the body it is about (generics.md §3.8). *)
    origin : Span.t option ref;
    (* The note an error carries: set while a generic instance is being
       checked, so an error inside the instance's body names the
       instantiation that exposed it (D12). *)
    note : string option ref;
    counters : counters;
    (* The declarations and definitions in each package's C code, by package
       identity (docs/design/ffi.md F6), which foreign verbs are checked
       against. *)
    interfaces : (string, C_interface.t) Hashtbl.t;
    (* Each local declared as a foreign variable (ffi.md §5.1), by id: its
       value is a capability fixed where it is declared, which a call marked
       `comptime` may name without computing it again (Comptime_locals). *)
    foreign_locals : (int, unit) Hashtbl.t;
    (* Each package constant's typed value, by declaration id, once pass 5
       has typed it, and [None] while pass 5 is typing it, so a constant
       whose type comes from its value is not typed forever when its value
       names it ([Constants]). *)
    constant_values : (int, Nodes.Expr.t option) Hashtbl.t;
    names : names option;
    types : Type_table.t option;
    verbs : verbs option;
    instances : instances option;
  }

  let group what = function
    | Some g -> g
    | None -> Diagnostic.bug ("the environment's " ^ what ^ " group is read before the pass that fills it")

  let start ?uses ?(interfaces = []) () =
    {
      per_check = fresh_per_check ?uses ();
      origin = ref None;
      note = ref None;
      counters = { next_decl = ref 0; next_param = ref intrinsic_params; next_local = ref 0; next_block = ref 0 };
      interfaces = Hashtbl.of_seq (List.to_seq interfaces);
      foreign_locals = Hashtbl.create 4;
      constant_values = Hashtbl.create 16;
      names = None;
      types = None;
      verbs = None;
      instances = None;
    }

  let with_names env names = { env with names = Some names }
  let with_types env types = { env with types = Some types }
  let with_verbs env verbs = { env with verbs = Some verbs }
  let with_instances env instances = { env with instances = Some instances }
  let names env = Names.view (group "names" env.names)
  let types env = group "types" env.types
  let types_defined env = { env with types = Some (Type_table.defined (types env)) }
  let verbs env = Verbs.view (group "verbs" env.verbs)
  let set_constant_type env id ty = Hashtbl.replace (group "verbs" env.verbs).constant_types id ty
  let instances env = group "instances" env.instances
  let without_requests env = { env with instances = Some { (instances env) with requests = None } }
  let diagnostics env = env.per_check.diagnostics
  let relocated env = env.per_check.relocated
  let veiled_diagnostics env = env.per_check.veiled_diagnostics
  let uses env = env.per_check.uses
  let pending_blocks env = env.per_check.pending_blocks
  let produced env = env.per_check
  let origin env = !(env.origin)
  let note env = !(env.note)

  let error env span message =
    let c = env.per_check in
    match (!(env.origin), !(env.note)) with
    | Some origin, Some n ->
        let d = Diagnostic.error origin (message ^ " (" ^ n ^ ", at " ^ where span ^ ")") in
        c.relocated := (d, span) :: !(c.relocated);
        c.diagnostics := d :: !(c.diagnostics)
    | _ ->
        let message = match !(env.note) with None -> message | Some n -> message ^ " (" ^ n ^ ")" in
        c.diagnostics := Diagnostic.error span message :: !(c.diagnostics)

  (* A use of a veiled value that generics.md §3.8 forbids: reported where
     the generic body writes it, whether or not anything instantiates it. *)
  let veiled_error env span message =
    let message = match !(env.note) with None -> message | Some n -> message ^ " (" ^ n ^ ")" in
    env.per_check.veiled_diagnostics := Diagnostic.error span message :: !(env.per_check.veiled_diagnostics)

  (* Runs [f] while an instance whose type arguments come from [origin] is
     typed, so its errors are reported there. *)
  let at_origin env origin f =
    let saved = !(env.origin) in
    env.origin := Some origin;
    Fun.protect ~finally:(fun () -> env.origin := saved) f

  (* An error reported where [span] is even inside an instance: one about
     the chain of instantiations itself (D12). *)
  let error_here env span message =
    let saved = !(env.origin) in
    env.origin := None;
    Fun.protect ~finally:(fun () -> env.origin := saved) (fun () -> error env span message)

  (* Runs [f] with [note] set, and restores the previous note however [f]
     ends. *)
  let with_note env n f =
    let saved = !(env.note) in
    env.note := Some n;
    Fun.protect ~finally:(fun () -> env.note := saved) f

  let next c =
    incr c;
    !c

  let fresh_decl_id env = next env.counters.next_decl
  let fresh_param env ~name ~kind = { Ty.id = next env.counters.next_param; name; kind }
  let fresh_local_id env = next env.counters.next_local
  let fresh_block_id env = next env.counters.next_block
  let next_block_id env = !(env.counters.next_block) + 1
  let interface env pkg = Hashtbl.find_opt env.interfaces pkg
  let is_foreign_local env id = Hashtbl.mem env.foreign_locals id
  let set_foreign_local env id = Hashtbl.replace env.foreign_locals id ()
  let constant_values env = env.constant_values

  (* Runs [f] on a fork of [env] whose [per_check] is fresh, so nothing [f]
     produces reaches the caller: its diagnostics, relocated errors, uses of
     veiled values and deferred blocks stay in the fork, and it records no
     names. The fork has the capabilities of [env], no more. The fork writes
     nothing the caller's [per_check] holds, so the caller's [per_check] is
     the same afterwards however [f] ends, and a fork inside a fork leaves
     the outer fork's [per_check] as it was. Two forks of one [env] on two
     domains at once keep their own [per_check] too, but they share
     [origin] and [note] (below), so they must not set either one at the
     same time. A caller that keeps part of the fork's [per_check] reads it
     from the fork [f] is given (Program passes on the uses of veiled
     values).

     The fork shares the rest of [env], each for its own reason:
     - [origin] and [note] are where [f] runs, not what it produces: an error
       [f] reports names the instance [f] is checked in, and every function
       that sets one ([at_origin], [error_here], [with_note]) restores it with
       [Fun.protect].
     - [counters]: a declaration, parameter, local or deferred block numbered
       inside [f] stays distinct from every one numbered outside it, so an id
       [f] makes can never stand for another; [Overloads.with_call_blocks],
       for one, tells the blocks of the calls around [f] apart by their ids.
     - [interfaces], [foreign_locals], [constant_values] and the groups are
       facts about the program, the same whichever check computes them: a
       constant [f] types keeps its type. In particular a fork requests
       instances when [env] does; a check that must request none runs with
       [without_requests]. *)
  let quietly env f = f { env with per_check = fresh_per_check () }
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

(* Runs [f] with an instance's note, if it has one. *)
let in_instance env (i : Nodes.Instance.t) f =
  match i.Nodes.Instance.note with Some n -> with_note env n f | None -> f ()

(* A path of instances as a note: its first links and its last, when it is
   long. *)
let describe_path links =
  let shown =
    match List.length links with
    | n when n > 4 -> List.filteri (fun i _ -> i < 3) links @ [ "..."; List.nth links (n - 1) ]
    | _ -> links
  in
  String.concat "; " shown

let package env name = Names.package (names env) name

(* The package that a key in an import, or a qualifier, names from a file
   (dependencies.md §8). When the driver gave the build's imports, a package
   imports through its keys alone, and a package given no keys imports
   nothing (packages.md §4.3); otherwise a package imports another package by
   its declared name, which then has to name one package of the build. *)
type key = Found of string | Own | Unknown | Not_given | Ambiguous of string list

let resolve_key env (file : file) key =
  let own = package env file.package in
  match own.keyed with
  | true -> (
      match List.assoc_opt key own.imports with
      | Some id when String.equal id own.name -> Own
      | Some id -> Found id
      | None -> if String.equal key own.declared then Own else Not_given)
  | false -> (
      if String.equal key own.declared then Own
      else
        match List.filter (fun id -> String.equal (package env id).declared key) (Names.package_order (names env)) with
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
  | Found _ | Own -> None

(* ---------------------------------------------------------------------- *)
(* Plain-name lookup                                                      *)
(* ---------------------------------------------------------------------- *)

(* Whether another package may reach a declaration: every declaration except
   those named with a leading `_` (packages.md §4.1). *)
let accessible ~from (d : decl) =
  String.equal d.package from || not (is_private (decl_name d))

let package_types env pkg name =
  Option.to_list (Hashtbl.find_opt (package env pkg).types name)

let package_values env pkg name =
  Option.value ~default:[] (Hashtbl.find_opt (package env pkg).values name)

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
      && List.exists (fun d -> not (is_private (decl_name d))) (members pkg name))
    (Names.package_order (names env))

let missing_import_hint env file name ~members =
  match declared_elsewhere env file name ~members with
  | Some pkg ->
      Printf.sprintf "; the package %s declares one, and like every package it needs an import"
        (quote pkg)
  | None -> ""
