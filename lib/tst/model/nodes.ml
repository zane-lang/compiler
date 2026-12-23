(* The typed syntax tree: the SST with every name resolved and every
   expression typed (docs/design/stages.md, docs/design/semantics.md §6).

   Read against lib/sst/nodes.ml. This tree adds a [ty] to every expression
   and a resolved reference wherever the SST held an identifier. It removes every
   ambiguity that resolution settled: which overload a call picked, whether
   `Expr.intLit(x)` is a case or a named constructor, whether `a.b` is a
   field, a case read or an enum-map read. No later stage repeats a
   lookup. *)

module Span = Source.Span

(* A symbol or parameter of the verb being checked. [id] is unique within a
   build, so two locals that share an identifier in different verbs stay apart. *)
module Local = struct
  type t = { id : int; name : string; ty : Ty.t; span : Span.t }
end

(* A parameter of a body, as the body reads it: the signature's parameter,
   its position among the signature's parameters, and the local that holds
   its argument. A parameter that binds a type or a number (generics.md
   §5.3) passes no value, so it has no local and no row. [subject] marks a
   method's or a subscript's `this` (Call.is_subject). *)
module Parameter = struct
  type t = { param : Signature.param; index : int; local : Local.t; subject : bool }
end

(* sem-D8: a call names its callee, the signature the overload resolved to
   (before the instance is applied), and the generic arguments it was
   instantiated at. [Call] reads the two together for the parameter each
   argument fills. *)
module Verb_ref = struct
  type t = {
    owner : Signature.owner;
    name : string;
    signature : Signature.t;
    instance : (Ty.param * Ty.arg) list;
  }
end

(* One step into a literal, toward the entries a [Coerce_elements]
   converts (lib/tst/model/part.ml). *)
module Part = Part

(* sem-D7: an identifier read as a value. *)
module Name_ref = struct
  type t =
    | Local of Local.t
    (* A package constant or lambda-variable, by declaration. *)
    | Global of { decl : int; name : string }
    (* A number parameter read in a body position (generics.md §3.5). Its
       value is known, because a body is checked per instantiation (sem-D12). *)
    | Number_param of { name : string; value : Ty.number }
    (* The one instance of an intrinsic capability type, which a capability
       parameter of an entry point names (effects.md §6.1). *)
    | Intrinsic of string
end

(* A foreign verb (ffi.md §3): the C function that is its body, as its
   package's interface headers declare it, and the state outside the program
   that it reads and writes, which its signature states (§5.2). *)
module Foreign = struct
  type access =
    (* A function, or a method on a data handle or on a context that holds
       no foreign capability and no outside handle: it reads and writes
       nothing outside the program. *)
    | Pure
    (* A method without `mut` on a foreign capability, on an outside
       handle, or on a context that holds either in a field. *)
    | Reads
    (* A `mut` method on one of those. *)
    | Writes

  type t = {
    symbol : string;
    (* The package whose C code the symbol belongs to: the verb's own. *)
    package : string;
    access : access;
    (* The C function's type, as the interface header declares it for the
       build's target. *)
    c_function : C_interface.ctype;
  }
end

module rec Expr : sig
  type t = { node : node; ty : Ty.t; span : Span.t }

  and node =
    | Integer_lit of string
    | Decimal_lit of string
    (* A string literal's literal text and interpolated values, in written
       order (types.md §2.8). *)
    | Text_lit of piece list
    | Bool_lit of bool
    | Array_lit of t list
    (* A map literal's entries in written order, and how they are grouped
       by key (generics.md §8.7, [grouping]). *)
    | Map_lit of { entries : (t * t) list; grouping : grouping }
    | Var of Name_ref.t
    (* A type written where a value goes, passed to an explicit `Type`
       parameter (generics.md §5.3). *)
    | Type_arg of Ty.t
    (* sem-D10: the SST's [TypeMember] and [Constructor], split by whether each
       resolved to an enum member, a case form or a constructor call. *)
    | Enum_member of string
    | Case of { case : string; payload : t }
    | Construct of {
        ctor : Verb_ref.t;
        args : Arg.t list;
        handler : Handler.t option;
      }
    (* Field-constructor entries keep their written order, each tagged with
       the slot it fills: reordering them would reorder their evaluation. An
       entry the call omitted is filled by its default and does not appear. *)
    | Construct_fields of {
        ctor : Verb_ref.t;
        fields : Field_value.t list;
        handler : Handler.t option;
      }
    (* The SST's [DotAccess], resolved. *)
    | Field of { target : t; field : string; slot : int }
    | Case_read of { target : t; case : string; handler : Handler.t }
    | Map_read of { target : t; map : int; property : string }
    | Subscript of { target : t; impl : Verb_ref.t; args : t list }
    | Init of Field_value.t list
    | Spawn of t
    (* A call marked `comptime` (effects.md §5.6): a [Call], [Call_value],
       [Construct] or [Construct_fields], its handler included. It is
       evaluated at compile time, and its value is built into the program;
       the locals it names are computed with it ([Program.comptime]). *)
    | Comptime of t
    | Match of Match.t
    | Call of { callee : Verb_ref.t; args : Arg.t list; handler : Handler.t option }
    (* Calling a lambda-variable: there is no declaration to name (sem-D8). *)
    | Call_value of { callee : t; args : Arg.t list; handler : Handler.t option }
    | Op of {
        op : Sst.Nodes.Operator.node;
        impl : Verb_ref.t;
        left : t;
        right : t;
        swapped : bool;
        handler : Handler.t option;
      }
    | Flip of { impl : Verb_ref.t; value : t; handler : Handler.t option }
    (* sem-D9: an implicit constructor the compiler inserted at a coercion site,
       around the argument it converted and with that argument's span. *)
    | Coerce of { ctor : Verb_ref.t; value : t }
    (* An array or map literal passed on by a concept parameter, with each
       entry that [path] reaches converted by [ctor], the implicit
       constructor a coercion site inserted because the destination fixes
       that entry's type (types.md §4.2). [path] steps into the literal
       from the outside: `[Elements]` is each element, `[Keys]` each key,
       and `[Elements; Elements]` each element of each element of a nested
       literal. Its [ty] is [value]'s with those entries converted, so a
       map literal whose keys and values both convert is two of these. A
       literal written in place has each entry wrapped in a [Coerce]
       instead, except an entry that is itself a literal passed on by a
       concept parameter, which gets a [Coerce_elements] of its own. Where
       [path] ends at a map literal's keys, [regroup] is the comparison that
       groups the literal's kept entries again by the type its keys convert
       to (generics.md §8.7, [grouping]), when that type satisfies `@kinds$Equal`. *)
    | Coerce_elements of { ctor : Verb_ref.t; path : Part.t list; value : t; regroup : t option }
    | Lambda of Lambda.t
    (* A foreign capability's one instance (ffi.md §5.1), which a capability
       parameter of an entry point names: the C global [symbol] of
       [package], the package that declares the capability's type. Its [ty]
       is that type. *)
    | Foreign_global of { symbol : string; package : string }
    (* What an expression that failed to type becomes. Its [ty] is
       [Ty.Error], and the diagnostic has already been reported (sem-D4). *)
    | Invalid

  (* An interpolated value is the `@primitives$String` its site requires: the
     symbol the site names, or that symbol converted by an implicit
     constructor. *)
  and piece = Fragment of string | Interpolation of t

  (* A map literal's grouping by key, which the readers of generics.md §8.7
     read: one entry per key, the first written kept in place and its value
     replaced by each later entry whose key equals it. [By] holds the
     checker's `(left K, right K) => @primitives$Bool`, applying `K`'s `==`,
     on a literal whose `K` satisfies `@kinds$Equal`; lowering groups the entries
     once, where the literal's entries are held, and leaves [Grouped] with
     two locals per entry: [kept], a `@primitives$Bool` true for each entry
     kept, and [source], the position, from 0, of the entry whose value a
     kept entry reads, its own unless a later entry replaced it. A literal
     whose `K` does not satisfy `@kinds$Equal` is [Ungrouped]: no reader takes it.
     [Again] is a literal whose keys a parameter converted, grouped [first]
     and then, among the entries kept, by [by], the comparison of the type
     its keys convert to; lowering reads it from a [Coerce_elements]. *)
  and grouping = Ungrouped | By of t | Grouped of grouped list | Again of { by : t; first : grouping }

  and grouped = { kept : Local.t; source : Local.t }
end =
  Expr

and Arg : sig
  type t = Value of Expr.t | Block of Block.t
end =
  Arg

and Field_value : sig
  type t = { name : string; slot : int; value : Expr.t; span : Span.t }
end =
  Field_value

and Handler : sig
  (* [ok] is the type of the handled expression, which a `resolve` in
     [body] gives its value at (error-handling.md §3.2): an `&T` there takes
     a reference, whatever the resolved expression's own type. *)
  type t = { binder : Local.t option; body : Block.t; ok : Ty.t; span : Span.t }
end =
  Handler

and Block : sig
  (* [binder] is a block argument's `(name);`: the read-only local that
     holds the value the callee passes each run (control-flow.md §2.5).
     Every other block has none. *)
  type t = { binder : Local.t option; stats : Stat.t list; span : Span.t }
end =
  Block

and Stat : sig
  type t = { node : node; span : Span.t }

  and node =
    | Expr of Expr.t
    | Spawn of Expr.t
    | Let of { local : Local.t; value : Expr.t }
    | Assign of { target : Expr.t; value : Expr.t }
    | Abort of Expr.t
    | Return of Expr.t
    | Resolve of Expr.t
end =
  Stat

and Pattern : sig
  type t = { binder : Local.t option; case : string; span : Span.t }
end =
  Pattern

and Arm : sig
  type t = { patterns : Pattern.t list; body : Block.t; span : Span.t }
end =
  Arm

and Match : sig
  type t = {
    scrutinees : Expr.t list;
    arms : Arm.t list;
    handler : Handler.t option;
  }
end =
  Match

and Lambda : sig
  type t = { params : Local.t list; body : Block.t }
end =
  Lambda

(* A foreign handle's declaration (ffi.md §4.1): the C type of the objects
   it refers to, by the name an interface header gives it, and its setter
   and free function. *)
module Handle = Handle

(* A declaration, with everything pass 3 and pass 4 resolved about it and the
   body pass 5 typed. *)
module Decl = struct
  type body =
    | Checked of { params : Parameter.t list; body : Block.t }
    (* A generic verb's body is checked once per instantiation (sem-D12), so the
       declaration itself carries no body; its instances do. *)
    | Per_instance
    (* A foreign verb's body is a C function (ffi.md §3.1): a call to it is
       a call of the C function, made where the call is. *)
    | Foreign of Foreign.t

  (* The kind of storage a foreign handle's values refer to (ffi.md §4.1,
     §4.2): a C global, outside state that is part of the foreign capability
     named, or the program's own state. *)
  type handle_kind = Capability | Outside of Ty.type_id | Data

  type definition =
    | Struct of (string * Ty.t) list
    | Variant of (string * Ty.t) list
    | Enum of string list
    | Distinct of Ty.t
    | Handle of Handle.t * handle_kind

  type node =
    | Type of {
        name : string;
        params : Ty.param list;
        reference : bool;
        definition : definition;
      }
    | Alias of { name : string; params : Ty.param list; target : Ty.t }
    (* [export] is the C symbol of an exported lambda (packages.md §8.2),
       which it has in every build; [Program.exports] lists the exported
       lambdas this build gives C symbols. *)
    | Constant of { name : string; ty : Ty.t; value : Expr.t; export : string option }
    | Verb of { signature : Signature.t; body : body }
    | Subscript of { signature : Signature.t; params : Parameter.t list; value : Expr.t option }
    | Enum_map of {
        enum : Ty.t;
        property : string;
        ty : Ty.t;
        entries : (string * Expr.t) list;
      }

  type t = { id : int; span : Span.t; node : node }
end

(* One body per distinct set of arguments a generic verb or subscript was
   called with (sem-D12). *)
module Instance = struct
  (* A verb's instance holds a block; a subscript's holds the place its body
     names (functions.md §2.9), as a declared subscript does. *)
  type body = Block of Block.t | Place of Expr.t

  type t = {
    decl : int;
    signature : Signature.t;
    args : (Ty.param * Ty.arg) list;
    params : Parameter.t list;
    body : body;
    (* Where the instance came from, for a diagnostic inside it: the chain
       of instances that led to it, each with its arguments and the call that
       required it, reported in place (Provenance). *)
    provenance : Provenance.t;
  }
end

module Package = struct
  type t = { name : string; decls : Decl.t list }
end

(* A field constructor's defaults (types.md §3.3), typed where the
   constructor is declared: per entry slot, the value a call that omits the
   entry passes. A generic constructor has its defaults per instance, which
   [args] identifies; for a declaration, [args] is empty. *)
module Defaults = struct
  type t = { decl : int; args : (Ty.param * Ty.arg) list; values : (int * Expr.t) list }
end

(* An exported lambda this build gives a C symbol (packages.md §8.3): the
   constant [decl] of the package [package], as the C function [symbol]. *)
module Export = struct
  type t = { decl : int; package : string; symbol : string }
end

(* The start-up function of a foreign capability that an entry point of
   the build receives (ffi.md §5.1): the C function [init] of [package],
   called once with the address of its global [symbol] before the first
   entry point runs. *)
module Startup = struct
  type t = { symbol : string; package : string; init : string }
end

module Program = struct
  type t = {
    packages : Package.t list;
    instances : Instance.t list;
    defaults : Defaults.t list;
    (* The root's own exported lambdas, then those of the packages its
       export lines name, in the lines' order; none in a build without a
       root. *)
    exports : Export.t list;
    (* The packages the root's export lines name, in order. *)
    export_lines : string list;
    (* The start-up functions of the foreign capabilities that `main` and
       [exports] receive, each once, in the order first received. *)
    startups : Startup.t list;
    (* For each call marked `comptime` that names a local of the body it is
       in, by the marked expression (the [Comptime] node's call): the
       statements of that body, in order, that compute the locals the call
       depends on (Comptime_locals), where an assignment to a whole local is
       a declaration when the local's own is not among them. Lowering runs them before the call,
       in the function the call is lifted into. *)
    comptime : (Expr.t * Stat.t list) list;
    (* The declared types and their classification ([Types]), as the
       checker classified them: lowering reads the same table. *)
    types : Types.t;
  }
end
