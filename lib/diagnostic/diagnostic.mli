(** The report a stage returns for an input the compiler refuses, how a report is
    rendered for a person, and the internal error a broken invariant
    raises. *)

include module type of struct
  include Report
end

(** The citation a diagnostic carries: the section of the specification, or
    the label of a design note, that states the rule it enforces. *)
module Cite : sig
  (** [ref "ffi.md" [ "3.3" ]] is "(ffi.md §3.3)", for a message that cites
      a rule in its middle. *)
  val ref : string -> string list -> string

  (** [spec "types.md" [ "2.3" ] message] is [message] ending in
      "(types.md §2.3)". *)
  val spec : string -> string list -> string -> string

  (** [message] ending in a citation of several documents, in order:
      "(packages.md §8.2, §8.5, ffi.md §3.6)". *)
  val specs : (string * string list) list -> string -> string

  (** [design "ffi.md" "ffi-F9" message] is [message] ending in
      "(docs/design/ffi.md ffi-F9)". *)
  val design : string -> string -> string -> string
end

(** A text for a person, with the stamp left out of each package name:
    `v0.8%f35c10ff8d86c042%core$String` becomes `core$String`. When the text
    names one package under two different stamps, both stay, so that a reader
    can tell the versions apart. [render] already applies it. *)
val unstamped : string -> string

(** A report as a person reads it at a terminal, against [source], the text
    of the file it points into. *)
val render : source:string -> t -> string

(** A report rendered against the files a build read. *)
val render_in : Source.Files.t -> t -> string

(** A broken invariant: a property an earlier stage guarantees did not hold.
    The compiler's fault, never the program's. *)
exception Internal of { span : Source.Span.t option; message : string }

(** Raises [Internal]. *)
val bug : ?span:Source.Span.t -> string -> 'a

(** The one line that names an internal error, for a log or a status bar:
    "internal compiler error: " and [message]. *)
val headline : string -> string

(** The message of the internal error a program reports when the compiler's
    stack overflows. *)
val stack_overflow : string

(** The message of a build that could not write the file [what], for the
    system's reason [reason]: "cannot write [what]: [reason]". *)
val cannot_write : string -> string -> string

(** An internal error as a person reads it, with a request to report it. *)
val render_internal : ?span:Source.Span.t -> string -> string
