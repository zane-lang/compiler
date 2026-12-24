(** Stage 3: semantics, packages of SSTs to the typed syntax tree
    (docs/design/semantics.md). *)

(** The packages of a build, read from their directories. *)
module Assembly = Assembly

module Ty = Ty

(** A counter of fresh ids, carried in the state of the pass that numbers
    with it. *)
module Fresh = Fresh

(** A foreign handle's declaration (ffi.md §4.1). *)
module Handle = Handle

(** The declared types of a build: the table pass 3 fills, the members a
    value of a type holds, and the classification of each type, which the
    checker and lowering both read ([Nodes.Program.types]). *)
module Types = Types

module Signature = Signature
module Nodes = Nodes

(** The view of a call that every analysis and lowering reads: each argument
    with the parameter it fills, its type at the call's instance and its
    role, from the signature the checker recorded on the call. *)
module Call = Call

(** A decimal literal's single, which lowering embeds as checked here. *)
module Decimal = Decimal

(** The parts of each expression and statement of the tree, which the
    collecting analyses and lowering's searches walk it by; the four flow
    analyses run on the shared walk in [lib/tst/analyses/flow.ml] instead
    (the module's header lists every walk). *)
module Traverse = Traverse

(** The bodies of the tree, each with its declaration, signature,
    parameters, code and instance: the one list of the code an analysis
    walks and lowering lowers. *)
module Bodies = Bodies

(** The entries of an array or map literal, by the part each falls in, and
    the entry types of its concept type. *)
module Entries = Entries

(** Which verbs can exit, which lowering asks about a verb's body. *)
module Exits = Exits

(** The binding table: every local of every body, with the construct that
    binds it, which [States] reads and the unit tests check. *)
module Bindings = Bindings

(** The state of the place an expression denotes, which lowering asks for
    an overwritten place holding a foreign handle (docs/design/ffi.md
    ffi-F12). *)
module States = States

(** The intrinsics as closed variants: the primitive
    types, how lowering compiles a call, and the row a call's owner carries,
    which the analyses and lowering read instead of a spelling. *)
module Intrinsic = Intrinsic

(** The intrinsic namespaces' verbs, in which lowering looks up methods, and
    the catalogue of the names a program writes in them, which the language
    server offers. *)
module Intrinsics = Intrinsics

(** A description of each intrinsic, which the language server shows. *)
module Intrinsic_docs = Intrinsic_docs

(** The passes, run in order, and the result a check returns. *)
module Semantics = Semantics

(** Every pass over the assembled packages: the program, and every problem
    found, in source order. With [record], the check records each name it
    resolves, and what it finds where a completion wrote [placeholder], in a
    recorder of its own; the result's [index] reads that record. With
    [ahead], the analyses that only report problems may still be running when
    this returns: [diagnostics] may then be empty although they find a problem,
    and the result's [settle] waits for them and gives every problem. *)
val check :
  ?interfaces:(string * C_interface.t) list ->
  ?record:bool ->
  ?placeholder:string ->
  ?ahead:bool ->
  Assembly.package list ->
  Semantics.result

(** The names a check resolved, which a check records when it is given
    [record] (docs/design/language-server.md). *)
module Uses = Uses

(** What the names of a build mean, built from a check that recorded its
    uses. *)
module Index = Index

(** The diagnostic messages that the front end and lowering both report. *)
module Messages = Messages

(** Where a diagnostic about generic code is reported, and the note it
    carries: the chain of instances an instance body came from. *)
module Provenance = Provenance

(** The program as `zanec --decls` (without [bodies]) and `--tst` print it. *)
val to_node : bodies:bool -> Nodes.Program.t -> Tree_graph.node

(** Every node with the text its span covers, as `span_dump --tst` prints
    it. *)
val to_span_text : Assembly.package list -> Nodes.Program.t -> string
