(* The CST represents the parsed source, valid or not. *)

(* The span type lives below the stages, in [Source], because a source
   location is not CST-specific: SST and everything after it point at the same
   text. Aliased rather than spelled out at each mention. *)
module Span = Source.Span

(* Every node carries the span where it was written.

   A node takes one of two shapes, depending on whether its [t] is a variant
   or a record. A node whose [t] is a variant becomes a record
   [{ node; span }] whose [node] is that variant; a node whose [t] is already
   a record gains a [span] field. Either way [t] is the spanned type, so a
   reference to [Expr.t] cannot accidentally be the unspanned type -- the
   alternative, a generic [`a spanned`] wrapper applied at
   each reference site, makes that a decision to get wrong once per mention.
   This is the shape OCaml's own Parsetree uses, for the same reason.

   [Statement_defect] is the one type here that is not a node: it is a note
   about a statement rather than a construct written in the source, and it is
   already paired with the position it points at. It stays bare. *)

(* An identifier as it was written, and its span.

   Every identifier in the tree is one of these rather than a bare [string],
   because an identifier is the text a diagnostic most often has to point at and it
   is usually smaller than the node holding it: "no field `foo`" wants the
   `foo` in `target.foo`, and "case not covered" wants the one case name inside
   `[a, b, c]`, not the whole selector. A [string] cannot carry that, and the
   enclosing node's span is the wrong answer.

   Where a node's span is already exactly the name -- [Name_type.Ident], say --
   the two spans coincide. That is not worth a special case: a consumer that
   wants an identifier's position reads it off the identifier, whichever variant it came
   from, rather than case-splitting on whether this one happens to be
   redundant.

   Literals are not names and stay bare. [Expr.IntLit], [DecimalLit], [StrLit]
   and [Generic_arg.Number] each sit in a node whose span is exactly that
   token, and none of them refers to anything a later pass resolves. *)
module Name = struct
  type t = {
    text : string;
    span : Span.t;
  }
end

(* ---------------------------------------------------------------------- *)
(* Leaf types: no back-references into the recursive core, so they live   *)
(* outside the [module rec] chain as ordinary modules.                    *)
(* ---------------------------------------------------------------------- *)

module Operator = struct
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Add
    | Sub
    | Mul
    | Div
    | Eq
    | NotEq
    | LessEq
    | MoreEq
    | Less
    | More
    | And
    | Or
end

module Type_axis = struct
  type t = {
    node : node;
    span : Span.t;
  }

  and node = Value | Reference
end

(* How a statement broke the rules about where it ends.

   The grammar requires every statement to be closed by a `;` or by a `}`, so a
   missing terminator is a parse error and has no defect here. The grammar
   still accepts the two spellings below, each with a single parse, so they are
   recorded on the statement and read back afterwards rather than rejected in
   an action.

   Not a node: it records a fact about a statement rather than a construct
   written, and it already travels with the position it points at. *)
module Statement_defect = struct
  type t =
    (* The statement ends in `}`, which closes it, and still carries a `;`
       that terminates nothing. *)
    | Stray_semicolon
    (* A trailing argument's `}` closes the call and the statement together, so
       nothing may continue it -- `run() { } + Int(1)` writes an operand after
       the statement has already ended. The parenthesized form, `(run() { })
       + Int(1)`, is how that value is continued. *)
    | Continued_trailing_argument
    (* A binder `(name);` written anywhere but as the first statement of a
       block argument, the one place a value arrives to be named
       (control-flow.md §2.5). *)
    | Misplaced_binder
end

module Name_type = struct
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Ident of Name.t
    (* `pkg$Ident`, or `clap[synth$Synth]$Ident`, a member of a package
       instance written after the instance's full name (packages.md §3.10);
       [args] is empty for a package that takes no parameters. *)
    | Qualified of { package : Name.t; args : instance_arg list; ident : Name.t }
    (* intrinsic namespace, spelled @package$Ident, e.g. @primitives$I32 *)
    | Intrinsic of { package : Name.t; ident : Name.t }
    (* `Synth.Dsp`: an associated alias of the type [owner] names. *)
    | Member of { owner : t; member : Name.t }

  (* An argument of an instance's full name: a type name with its own
     arguments, a compile-time integer, or a number parameter of the
     importing package. These are all an import's arguments may be
     (packages.md §3.10), so the form needs nothing from the recursive core
     below, and the CST and the SST share it. *)
  and instance_arg = {
    arg : instance_arg_node;
    arg_span : Span.t;
  }

  and instance_arg_node =
    | Arg_type of t * instance_arg list
    | Arg_number of string
    | Arg_number_ref of Name.t
end

module Constructor_name = struct
  type t = {
    type_ : Name_type.t;
    member : Name.t option;
    span : Span.t;
  }
end

(* What a parameter is declared with when it is not a value's type: a kind,
   the concept of a type parameter, or -- in a type's `[ ]` header only -- the
   named concept a number parameter is declared with, `n @concepts$Int`
   (generics.md §3.3). The header takes a qualified name rather than a keyword because
   the spec spells the number concept as an ordinary intrinsic type; which
   names a header may hold is semantics' question, not the grammar's. *)
(* A kind expression (generics.md §3.3): `Type`, every value type; `#Type`,
   every reference type; a declared kind's name; or two kinds joined by `and`
   or `or`. *)
module Kind = struct
  type t = {
    node : node;
    span : Span.t;
  }

  and node = Value | Reference | Named of Name_type.t | And of t * t | Or of t * t
end

module Concept = struct
  type t = {
    node : node;
    span : Span.t;
  }

  and node = Kind of Kind.t | Named of Name_type.t
end

(* One name taken from a package. The casing class is kept rather than
   recomputed, because an `as` alias must preserve it: a value may not be
   renamed to a type-shaped name, or the reverse. *)
module Import_member = struct
  type t = {
    name : string;
    is_type : bool;
    span : Span.t;
  }
end

(* The form written after `import` determines how the file writes the imported
   names at each use site, so the form is the declaration itself rather than a
   detail of it. An alias belongs only to the two forms that import a single
   name to rename: a list holds several names, and the whole-package `pkg$`
   form qualifies nothing. An alias on either of those two forms is therefore
   unrepresentable here rather than rejected later.

   Every form names its package by an import path (packages.md §3.1):
   [package] alone for a package of the importing project, or after
   [library], the key a project's manifest gives a dependency's library, for
   one of that library's shelves, as `std.core`. The key never reaches a use
   site: the members are spelled after [package], whichever library it came
   from. *)
module Import = struct
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    (* import pkg           -> pkg$member
       import pkg as alias  -> alias$member *)
    | Package of { library : Name.t option; package : Name.t; alias : Name.t option }
    (* import pkg$member           -> member
       import pkg$member as alias  -> alias *)
    | Member of {
        library : Name.t option;
        package : Name.t;
        member : Import_member.t;
        alias : Import_member.t option;
      }
    (* import pkg$[memberA, memberB] -> memberA, memberB *)
    | Members of { library : Name.t option; package : Name.t; members : Import_member.t list }
    (* import pkg$                  -> every accessible member, unqualified
       import pkg$ hide [a, b]      -> every accessible member but [a] and [b] *)
    | All of { library : Name.t option; package : Name.t; hidden : Import_member.t list }

  (* The import path's library key and package name, whatever the form. *)
  let path = function
    | Package { library; package; _ }
    | Member { library; package; _ }
    | Members { library; package; _ }
    | All { library; package; _ } ->
        (library, package)
end

module Generic_param = struct
  type t = {
    name : Name.t;
    type_ : Concept.t;
    span : Span.t;
  }
end

(* ---------------------------------------------------------------------- *)
(* Recursive core. Every node is its own module with a [t], so the         *)
(* constructor names no longer need disambiguating suffixes:               *)
(*   FuncCallStat -> Stat.VerbCall,  FuncDecl -> Decl.Func,                 *)
(*   NormalType   -> Type_expr.Normal,  SafeRet -> Ret_type.Safe, ...       *)
(* The [: sig .. end = Name] wrapper is required for recursive modules.     *)
(* ---------------------------------------------------------------------- *)

module Name_expr = struct
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Ident of Name.t
    (* `pkg$ident`, or `clap[synth$Synth]$ident` for an instance's member. *)
    | Qualified of { package : Name.t; args : Name_type.instance_arg list; ident : Name.t }
    (* intrinsic namespace, spelled @package$ident, e.g. @funcs$strToI32 *)
    | Intrinsic of { package : Name.t; ident : Name.t }
end

module rec Expr : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | IntLit of string
    | DecimalLit of string
    | StrLit of string
    | BoolLit of bool
    | CollectionLit of t list
    | NameExpr of Name_expr.t
    | TypeMember of { type_ : Name_type.t; member : Name.t }
    (* A type used as a value, as in Array(Int, 10000), Slots(&Port, 2),
       emptyOf(Pair[Int]), registry!add([Int|Int]) or count * Int
       (generics.md §5.3, operators.md §2.8). A type is an expression: an
       argument, an operand or an initial value. It never takes `.`, a call
       or a subscript; see docs/ambiguity/proof-obligations.md. *)
    | TypeValue of Type_expr.t
    (* [abort_handle] because a member read can fail: reading a member of a
       variant "is **partial**: the case may not be the live one", so it is
       "an **abortable** access (`?` / `??`)" (adt.md §3). Whether a read is of
       a variant is a question about [target]'s type, which this tree does not
       hold, so every member read may carry one and the typing pass checks
       whether it must. *)
    | DotAccess of {
        target : t;
        field : Name.t;
        abort_handle : Abort_handle.t option;
      }
    | Subscript of { target : t; args : t list }
    | Parenthized of t
    | Init of Field_arg.t list
    (* A `{ }` body of `;`-terminated `key, value` entries. Never empty: an
       empty `{ }` in a value position is a block, so the two never compete. *)
    | MapLit of (t * t) list
    | Spawn of Verb_call.t
    (* A call marked `comptime` (spec effects.md §5.6). *)
    | Comptime of Verb_call.t
    | Match of Match_expr.t
    | VerbCall of Verb_call.t
    | FuncLambda of Func_lambda.t
    | MethLambda of Meth_lambda.t
end = Expr

and Abort_handle : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Shorthand of Expr.t
    | Longhand of { binder: Name.t; body: Body.t }
end = Abort_handle

and Field_arg : sig
  type t = {
    name : Name.t;
    value : Expr.t option;
    span : Span.t;
  }
end = Field_arg

(* An argument written at a call site. A block argument is a run of statements
   the callee runs, and it is spelled here rather than in [Expr.t] because it is
   never a value: the grammar accepts one only in an argument position. *)
and Call_arg : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Value of Expr.t
    | Block of Statement.t list
end = Call_arg

and Constructor_args : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Positional of Call_arg.t list
    | Fields of Field_arg.t list
end = Constructor_args

(* Function, method, constructor, operator and flip calls are grouped into one
   verb-call node, so that their abort handling can be unified.

   [trailing] records whether the call's last argument was written after the
   `)` rather than inside it. The two spellings write the same call, so nothing
   downstream of the parser reads [trailing], but they do not end the same way:
   a trailing argument's `}` closes the statement, so no `;` follows it and no
   abort handler may come after it. That is surface information, and a CST
   that could not tell the two spellings apart could not apply either rule. *)
and Verb_call : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Func        of { callee: Expr.t; args: Call_arg.t list; abort_handle: Abort_handle.t option; trailing: bool; }
    | Meth        of { callee: Expr.t; this: Expr.t; args: Call_arg.t list; abort_handle: Abort_handle.t option; is_mut: bool; trailing: bool; }
    | Constructor of { name: Constructor_name.t; args: Constructor_args.t; abort_handle: Abort_handle.t option; trailing: bool; }
    | Op          of { op: Operator.t; left: Expr.t; right: Expr.t; abort_handle: Abort_handle.t option; }
    | Flip        of { value: Expr.t; abort_handle: Abort_handle.t option; }
end = Verb_call

and Body_field : sig
  type t = {
    name : Name.t;
    type_ : Type_expr.t;
    span : Span.t;
  }
end = Body_field

and Mould : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Struct of Body_field.t list
    | Variant of Body_field.t list
    | Enum of Name.t list
    (* A foreign handle's entries, each a name and the string written for
       it, without its quotes. *)
    | Handle of (Name.t * Name.t) list
    (* A foreign capability's entries, written as a handle's are. *)
    | Extern of (Name.t * Name.t) list
end = Mould

and Moulded : sig
  type t = {
    mould : Mould.t;
    axis : Type_axis.t;
    span : Span.t;
  }
end = Moulded

and Generic_arg : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Type of Type_expr.t
    | Number of string
    | NumberRef of Name.t
    | Inferred of Param.t
    (* A marked introduction, `^T Either` or `&T #Type`, as the element of a
       parameter's `@concepts$Array`: the mode each element is passed in
       (generics.md §8.4). Always a [Param_type.InferredType]. *)
    | Moded of Param_type.t
end = Generic_arg

and Verb_type : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Func of {
        params: Param_type.t list;
        ret_type: Ret_type.t
      }
    | Meth of {
        this_type: Type_expr.t;
        params: Param_type.t list;
        ret_type: Ret_type.t;
        is_mut: bool
      }
end = Verb_type

and Type_expr : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Path of { name : Name_type.t; generics : Generic_arg.t list }
    | Reference of t
    | Roaming of t
    | Verb of Verb_type.t
end = Type_expr

and Mode : sig
  type t = Plain | Roaming | Reference
end = Mode

and Param_type : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Concrete of Type_expr.t
    | Concept of Concept.t
    (* [mode] is the passing mode written before the introduction: `^T Either`
       takes an owner when [name] is filled with a reference type, and `&T #Type`
       takes a reference (memory.md §2.9). *)
    | InferredType of { name : Name.t; concept : Concept.t; mode : Mode.t }
end = Param_type

and Param : sig
  type t = {
    name : Name.t;
    type_ : Param_type.t;
    span : Span.t;
  }
end = Param

and Constructor_field : sig
  type t = {
    name : Name.t;
    type_ : Param_type.t;
    default : Expr.t option;
    span : Span.t;
  }
end = Constructor_field

and Constructor_params : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Positional of Param.t list
    | Fields of Constructor_field.t list
end = Constructor_params

and Match_pattern : sig
  type t = {
    binder : Name.t option;
    cases : Name.t list;
    span : Span.t;
  }
end = Match_pattern

and Match_arm : sig
  type t = {
    patterns : Match_pattern.t list;
    body : Body.t;
    span : Span.t;
  }
end = Match_arm

and Match_expr : sig
  type t = {
    scrutinees : Expr.t list;
    arms : Match_arm.t list;
    abort_handle : Abort_handle.t option;
    span : Span.t;
  }
end = Match_expr

and Stat : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | VerbCall of Verb_call.t
    | Spawn of Verb_call.t
    | Comptime of Verb_call.t
    | Decl of Decl.t
    | Assign of { target : Expr.t; value : Expr.t }
    | Abort of Expr.t
    | Ret of Expr.t
    | Resolve of Expr.t
    (* `(name);`, a block argument's binder (syntax.md §4.8). *)
    | Binder of Name.t
end = Stat

(* A statement together with any defect in how it ends.

   The grammar closes every statement with a `;` or its own `}`, so the only
   remaining defects are a `;` after that brace, or a trailing argument's `}`
   with more code written after it. Either is recorded here rather than raised.

   Recorded, because the parser is GLR and a semantic action runs on every
   live branch -- including the branch that reads `ran Bool = if(ready)` as a
   whole statement, one token before the `{` that continues it. Raising there
   ends the parse rather than that branch, so a valid program dies on a
   reading it was never going to keep. What reaches the finished tree is what
   was really parsed, so the check runs over that instead. *)
and Statement : sig
  type t = {
    stat : Stat.t;
    (* [None] when the statement is well formed. Otherwise the defect, and the
       position its report points at. *)
    defect : (Statement_defect.t * Lexing.position) option;
    span : Span.t;
  }
end = Statement

and Body : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Shorthand of Expr.t
    | Longhand of Statement.t list
    (* A foreign verb's C symbol, as the string literal wrote it. *)
    | Foreign of Name.t
    (* No body: a kind's requirement (generics.md §3.11), a declaration at
       package scope that ends with `;` where a body would follow. *)
    | Required
end = Body

and Ret_type : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Safe of Type_expr.t
    | Abort of { ok : Type_expr.t; abort : Type_expr.t }
    (* A function type's return slot that introduces its type parameter,
       `[^T Either|Int]` (generics.md §3.2): written only there. *)
    | Introduced of { name : Name.t; concept : Concept.t; mode : Mode.t }
end = Ret_type

and Func_lambda : sig
  type t = {
    params : Param.t list;
    ret_type : Ret_type.t;
    body : Body.t;
    span : Span.t;
  }
end = Func_lambda

and Meth_lambda : sig
  type t = {
    this_type : Type_expr.t;
    params : Param.t list;
    ret_type : Ret_type.t;
    is_mut : bool;
    body : Body.t;
    span : Span.t;
  }
end = Meth_lambda

and Type_or_moulded : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Raw of Type_expr.t
    | Moulded of Moulded.t
end = Type_or_moulded

and Verb_decl : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    | Func of {
        name : Name.t;
        params : Param.t list;
        ret_type : Ret_type.t;
        body : Body.t;
      }
    | Meth of {
        name : Name.t;
        this_type : Type_expr.t;
        (* `this S Type`: [this_type] is the bare name of a type parameter
           the subject introduces (generics.md §3.7). *)
        this_introduces : Concept.t option;
        params : Param.t list;
        ret_type : Ret_type.t;
        is_mut : bool;
        body : Body.t;
      }
    | Op of {
        op : Operator.t;
        params : Param.t list;
        ret_type : Ret_type.t;
        body : Body.t;
      }
    | Constructor of {
        type_ : Type_expr.t;
        member : Name.t option;
        params : Constructor_params.t;
        body : Body.t;
        is_implicit : bool;
        (* An associated function's return type (types.md §3.4); a
           constructor writes none. *)
        returns : Ret_type.t option;
      }
    | Subscript of {
        this_type : Type_expr.t;
        params : Param.t list;
        value : Expr.t;
      }
    | Flip of {
        params : Param.t list;
        ret_type : Ret_type.t;
        body : Body.t;
      }
end = Verb_decl

(* The right-hand side of an associated alias: a type, or, in a requirement,
   `Type` or `#Type`, which no type expression spells (generics.md §3.11).
   A declared kind's name is a [Type] here until names are resolved. *)
and Alias_value : sig
  type t = Type of Type_expr.t | Kind of Kind.t
end = Alias_value

and Decl : sig
  type t = {
    node : node;
    span : Span.t;
  }

  and node =
    (* `package name;`, or for a parameterized package `package name[P K];`
       with its parameter list (packages.md §2.4, §2.6). *)
    | Package of { name : Name.t; params : Generic_param.t list }
    (* An import, with the argument list written after its path's package
       name when it names an instance of a parameterized package
       (packages.md §3.10); empty otherwise. *)
    | Import of { import : Import.t; args : Generic_arg.t list }
    | Var of { name : Name.t; type_ : Type_expr.t; value : Expr.t }
    (* [roaming] is the span of the `^` that declares a roaming owner. *)
    | VarShorthand of {
        name : Name.t;
        roaming : Span.t option;
        constructor : Constructor_name.t;
        args : Constructor_args.t;
        trailing : bool;
      }
    | Type of {
        name : Name.t;
        params : Generic_param.t list;
        value : Type_or_moulded.t;
      }
    | Alias of {
        name : Name.t;
        params : Generic_param.t list;
        value : Type_or_moulded.t;
      }
    (* `kind Name = KindExpr` (generics.md §3.3). *)
    | Kind of { name : Name.t; value : Kind.t }
    | EnumMap of {
        enum : Type_expr.t;
        property : Name.t;
        type_ : Type_expr.t;
        entries : (Name.t * Expr.t) list;
      }
    | Verb of Verb_decl.t
    (* An associated constant, `Synth.name String("Synth")` (types.md
       §3.4): a package constant named after its [owner] type. *)
    | AssociatedVar of {
        owner : Type_expr.t;
        name : Name.t;
        constructor : Constructor_name.t;
        args : Constructor_args.t;
      }
    (* A kind's associated constant requirement, `Shooter.name String;`
       (generics.md §3.11). *)
    | AssociatedRequirement of { owner : Type_expr.t; name : Name.t; type_ : Type_expr.t }
    (* `alias Synth.Dsp = SynthDsp;`: an associated alias, or after a kind a requirement. *)
    | AssociatedAlias of { owner : Name.t; name : Name.t; value : Alias_value.t }
    (* An exported lambda: a lambda-variable [value] that a build exporting
       it gives the C symbol [symbol] (packages.md §8.2). *)
    | ExportedVar of { name : Name.t; type_ : Type_expr.t; value : Expr.t; symbol : Name.t }
    (* An export line: the library [package], after its [library] key when
       it is a dependency's shelf, and with [args] when it names an instance
       of a parameterized package (packages.md §8.3). *)
    | ExportLine of { library : Name.t option; package : Name.t; args : Generic_arg.t list }
end = Decl

(* ---------------------------------------------------------------------- *)
(* Root + helpers. These are not part of the recursion, so they stay out   *)
(* of the [module rec] block and just reference the modules above.         *)
(* ---------------------------------------------------------------------- *)

module Package = struct
  type t = {
    decls : Decl.t list;
    (* How each package-scope declaration breaks the rules about where
       it ends, in written order. A declaration there ends the way a statement
       does, so these are the defects a [Statement] records, kept beside the
       declarations rather than wrapping each one. *)
    defects : (Statement_defect.t * Lexing.position) list;
    span : Span.t;
  }
end

(* The type a lambda's own shape gives it. The written lambda is the only
   source for this type, so the type node and its parts take the lambda's
   span: nothing narrower was written for them to point at. *)
let func_type_of_lambda (x : Func_lambda.t) : Type_expr.t =
  let span = x.Func_lambda.span in
  {
    Type_expr.span;
    node =
      Type_expr.Verb
        {
          Verb_type.span;
          node =
            Verb_type.Func
              {
                params =
                  List.map (fun (p : Param.t) -> p.Param.type_)
                    x.Func_lambda.params;
                ret_type = x.Func_lambda.ret_type;
              };
        };
  }

let meth_type_of_lambda (x : Meth_lambda.t) : Type_expr.t =
  let span = x.Meth_lambda.span in
  {
    Type_expr.span;
    node =
      Type_expr.Verb
        {
          Verb_type.span;
          node =
            Verb_type.Meth
              {
                this_type = x.Meth_lambda.this_type;
                params =
                  List.map (fun (p : Param.t) -> p.Param.type_)
                    x.Meth_lambda.params;
                ret_type = x.Meth_lambda.ret_type;
                is_mut = x.Meth_lambda.is_mut;
              };
        };
  }
