%{
(* The tokens, the precedence table and the productions are below. Everything
   their actions call lives beside this file: [Parser_nodes] for the
   spanned-node constructors, [Parser_actions] for the actions that build or
   reject a larger node, and [Statement_shape] for where a statement ends and
   whether it was spelled to match. *)
module Span = Source.Span
open Parser_nodes
open Parser_actions
open Statement_shape
%}

(* @generated-tokens *)

(* The precedence table of operators.md §3, loosest first -- which is Menhir's
   order, so the declarations below read as that table upside down. The numbered
   lines are that table exactly, and are every operator the language has. The
   unnumbered ones carry no level in the spec because they are not operators:
   they are abort handling and the postfix chain, placed where each has to be
   for the chain to thread. *)
%right THICK_ARROW
%left OR                                        /* 6 -- union */
%left AND                                       /* 5 -- intersection */
%left EQEQ NOTEQ LESSEQ MOREEQ LESS MORE        /* 4 -- comparisons */
%left PLUS MINUS                                /* 3 */
%left STAR SLASH                                /* 2 */
%nonassoc QSTNMARK QSTNQSTN                    /* abort handling */
%nonassoc TILDE                                 /* 1 -- prefix ~ */
%left DOT                                       /* field access */
%left LBRACKET                                  /* subscript */
%left LPAREN                                    /* function application */

%start <Nodes.Package.t> package

(*************************)
(*     grammar rules     *)
(*************************)
%%

(* A package-scope declaration ends the way a statement does: with a `;`,
   unless it ends in a `}`, which closes it instead (lexical.md §6.3). So a
   declaration is spelled the same at package scope and inside a body, and
   [top_decl] takes the declaration forms of [stat] and no others.

   The defects a statement records travel the same way here: a `;` after a
   declaration that already ended in a brace has one parse, so it is noted on
   the package and [Statement_check] reports it. *)
package:
  | decls=list(top_decl) EOF {
      ({
         Nodes.Package.decls = List.map fst decls;
         defects = List.filter_map snd decls;
         span = Span.of_loc $loc;
       }
        : Nodes.Package.t)
    }

top_decl:
  | decl=block_decl {
      ( decl,
        defect ~ends_in_brace:false ~ends_at:$endpos
          ~continued:(decl_continues_past_trailing decl) )
    }
  | decl=header_decl SEMICOLON { (decl, None) }
  (* A kind's requirement (generics.md §3.11): a verb with no body, closed
     by its `;`. Only package scope declares one. *)
  | decl=body_decl(required_body) SEMICOLON { (decl, None) }
  | decl=simple_decl SEMICOLON {
      ( decl,
        defect
          ~ends_in_brace:(decl_ends_in_brace decl)
          ~ends_at:$endpos
          ~continued:(decl_continues_past_trailing decl) )
    }
  | decl=simple_decl_braced {
      ( decl,
        defect ~ends_in_brace:false ~ends_at:$endpos
          ~continued:(decl_continues_past_trailing decl) )
    }

(* An identifier, carrying where it was written.

   Every name position in the grammar goes through one of these rather than
   reading the token directly, so no production can build a node with a name
   the reader cannot be pointed at. Both are `%inline`, so they expand back
   into their caller and the automaton is the same one the bare tokens built --
   the conflict census in docs/ambiguity/README.md is unchanged by their introduction.

   [import_member] is the one name position that does not use them: it is
   already a record whose own span is exactly the name. *)
%inline lname:
  | text=LIDENT { mk_name $loc text }

%inline uname:
  | text=UIDENT { mk_name $loc text }

%inline func_lambda(body_form):
  | ret_type=ret_type LPAREN params=separated_list(COMMA, verb_param) RPAREN body=body_form {
      ({ Nodes.Func_lambda.params; ret_type; body; span = Span.of_loc $loc }
        : Nodes.Func_lambda.t)
    }

%inline meth_lambda(body_form):
  | ret_type=ret_type LPAREN THIS this_type=type_expr
    params=loption(preceded(COMMA, separated_nonempty_list(COMMA, verb_param)))
    RPAREN is_mut=boption(MUT) body=body_form {
      ({
        Nodes.Meth_lambda.this_type;
        params;
        ret_type;
        is_mut;
        body;
        span = Span.of_loc $loc;
      } : Nodes.Meth_lambda.t)
    }

%inline concept:
  | UTYPE {
      concept $loc (Nodes.Concept.Kind (kind $loc Nodes.Kind.Value))
    }

(* A kind expression (generics.md §3.3, syntax.md §1.6): `Type`, `#Type` or a
   kind's name, `Either` and a declared kind's alike, joined by `and`, which
   binds tighter, and `or`. Only a `kind` declaration's right-hand side
   combines kinds; every other position names one, so where a kind follows a
   parameter's name the grammar reads an expression only to report it
   ([Parser_nodes.kind_concept]). Its first operand is never parenthesized
   there: `x T(` already opens a field constructor's default. *)
%inline kind_atom:
  | UTYPE { kind $loc Nodes.Kind.Value }
  | HASH UTYPE { kind $loc Nodes.Kind.Reference }
  | name=name_type { kind $loc (Nodes.Kind.Named name) }

%inline kind_atom_any:
  | k=kind_atom { k }
  | LPAREN k=kind_any RPAREN { k }

kind_lead:
  | k=kind_and_lead { k }
  | l=kind_lead OR r=kind_and_any { kind $loc (Nodes.Kind.Or (l, r)) }

kind_and_lead:
  | k=kind_atom { k }
  | l=kind_and_lead AND r=kind_atom_any { kind $loc (Nodes.Kind.And (l, r)) }

kind_any:
  | k=kind_and_any { k }
  | l=kind_any OR r=kind_and_any { kind $loc (Nodes.Kind.Or (l, r)) }

kind_and_any:
  | k=kind_atom_any { k }
  | l=kind_and_any AND r=kind_atom_any { kind $loc (Nodes.Kind.And (l, r)) }

%inline generic_arg:
  | type_expr=type_expr {
      generic_arg $loc (Nodes.Generic_arg.Type type_expr)
    }
  | number=INT {
      generic_arg $loc (Nodes.Generic_arg.Number number)
    }
  | name=lname {
      generic_arg $loc (Nodes.Generic_arg.NumberRef name)
    }
  | param=param {
      generic_arg $loc (Nodes.Generic_arg.Inferred param)
    }
  | CARET name=uname k=kind_lead {
      generic_arg $loc
        (Nodes.Generic_arg.Moded
           (param_type $loc
              (Nodes.Param_type.InferredType
                 { name; concept = kind_concept k; mode = Nodes.Mode.Roaming })))
    }
  | AMPERSAND name=uname k=kind_lead {
      generic_arg $loc
        (Nodes.Generic_arg.Moded
           (param_type $loc
              (Nodes.Param_type.InferredType
                 { name; concept = kind_concept k; mode = Nodes.Mode.Reference })))
    }

(* A type argument list follows a type's name in `[ ]` (generics.md §4). A
   `[` after a type opens one; after a value it opens a subscript, which only
   an [app] takes, and a type is never an [app] -- so the casing of the name
   to its left settles which (lexical.md §5). The one exception is a
   package's name before an instance's arguments, `clap[synth$Synth]$name`,
   which the `$` after the `]` settles ([instance_args]). *)
%inline generics:
  | LBRACKET generics=separated_nonempty_list(COMMA, generic_arg) RBRACKET {
      generics
    }

%inline named_type_expr:
  | name=name_type generics=loption(generics) {
      type_expr $loc (Nodes.Type_expr.Path { name; generics })
    }

%inline type_base:
  | type_=named_type_expr {
      type_
    }

(* A function type's parameter slot: a type, a bare concept, or an
   introduction written as a verb parameter's own is, `T Type`, `^T Either` or
   `&T #Type` (generics.md §3.2). *)
%inline verb_type_param:
  | type_=param_type { type_ }
  | name=uname k=kind_lead {
      param_type $loc
        (Nodes.Param_type.InferredType
           { name; concept = kind_concept k; mode = Nodes.Mode.Plain })
    }
  | CARET name=uname k=kind_lead {
      param_type $loc
        (Nodes.Param_type.InferredType
           { name; concept = kind_concept k; mode = Nodes.Mode.Roaming })
    }
  | AMPERSAND name=uname k=kind_lead {
      param_type $loc
        (Nodes.Param_type.InferredType
           { name; concept = kind_concept k; mode = Nodes.Mode.Reference })
    }

(* What follows a function type's `|`: the parameter slots, either all
   plain or led by `this` and the subject's type, in which case a `mut`
   after the closing `]` marks the subject as mutated (syntax.md §2.13). The
   `|` stays when there are no parameters, so `[Unit|]` is a function type
   and `[Unit]` an array literal. *)
%inline verb_type_tail(ret_form):
  | LBRACKET ret=ret_form PIPE params=separated_list(COMMA, verb_type_param) RBRACKET {
      fun span ->
        ({
          Nodes.Type_expr.span;
          node =
            Nodes.Type_expr.Verb
              { Nodes.Verb_type.span; node = Nodes.Verb_type.Func { params; ret_type = ret } };
        } : Nodes.Type_expr.t)
    }
  | LBRACKET ret=ret_form PIPE THIS this_type=type_expr
    params=loption(preceded(COMMA, separated_nonempty_list(COMMA, verb_type_param)))
    RBRACKET is_mut=boption(MUT) {
      fun span ->
        ({
          Nodes.Type_expr.span;
          node =
            Nodes.Type_expr.Verb
              {
                Nodes.Verb_type.span;
                node = Nodes.Verb_type.Meth { this_type; params; ret_type = ret; is_mut };
              };
        } : Nodes.Type_expr.t)
    }

(* A function type: `[ReturnType|ParamType, ...]`, the return type first as
   in a verb's declaration (syntax.md §2.13). The abort type stays inside the
   brackets with the return type it belongs to, so `[Int?Error|Int]` returns
   `Int?Error`, while a `?` outside the brackets belongs to an enclosing
   return type: `Unit?[Unit|]` aborts with a function type. *)
verb_type:
  | value=verb_type_tail(ret_type) { value (Span.of_loc $loc) }

(* A function type whose return slot introduces its type parameter, as
   `make [^T Either|Int]` does (generics.md §3.2): the introduction is the
   return slot's type, marked with its passing mode. Written only as a
   parameter's own type ([field_type]), and as the return slot of another
   such type, `[[^T Either|Int]|Int]`. *)
introducing_verb_type:
  | value=verb_type_tail(introduced_ret) { value (Span.of_loc $loc) }

introduced_ret:
  | name=uname k=kind_lead {
      ret_type $loc
        (Nodes.Ret_type.Introduced
           { name; concept = kind_concept k; mode = Nodes.Mode.Plain })
    }
  | CARET name=uname k=kind_lead {
      ret_type $loc
        (Nodes.Ret_type.Introduced
           { name; concept = kind_concept k; mode = Nodes.Mode.Roaming })
    }
  | AMPERSAND name=uname k=kind_lead {
      ret_type $loc
        (Nodes.Ret_type.Introduced
           { name; concept = kind_concept k; mode = Nodes.Mode.Reference })
    }
  | value=introducing_verb_type {
      ret_type $loc (Nodes.Ret_type.Safe value)
    }

(* An abort type is a [type_atom] rather than a whole [type_expr] only
   because no other form exists: a function type is an atom of its own. *)
%inline type_atom:
  | type_=type_base {
      type_
    }
  | AMPERSAND type_=type_base {
      type_expr $loc (Nodes.Type_expr.Reference type_)
    }
  | CARET type_=type_base {
      type_expr $loc (Nodes.Type_expr.Roaming type_)
    }
  | type_=verb_type {
      type_
    }

type_expr:
  | type_=type_atom {
      type_
    }
%inline generic_param:
  | name=uname k=kind_lead {
      ({
        Nodes.Generic_param.name;
        type_ = kind_concept k;
        span = Span.of_loc $loc;
      } : Nodes.Generic_param.t)
    }
  (* A number parameter is declared with a named concept,
     `n @concepts$Int` (generics.md §3.3). Any name parses here; that it
     names that concept is checked where names are resolved. *)
  | name=lname type_=name_type {
      ({
        Nodes.Generic_param.name;
        type_ = concept $loc(type_) (Nodes.Concept.Named type_);
        span = Span.of_loc $loc;
      } : Nodes.Generic_param.t)
    }

%inline constructor_name:
  | type_=name_type member=ioption(preceded(DOT, lname)) {
      ({ Nodes.Constructor_name.type_; member; span = Span.of_loc $loc }
        : Nodes.Constructor_name.t)
    }

%inline field_arg:
  | name=lname value=ioption(preceded(EQUAL, expr)) {
      ({ Nodes.Field_arg.name; value; span = Span.of_loc $loc }
        : Nodes.Field_arg.t)
    }

(* A braced run of statements handed to a call and run by the callee. It is not
   an expression: it may be written only where a call takes arguments, which is
   what keeps a block from being stored, returned, or bound to a symbol. *)
%inline block_arg:
  | LCURLY stats=list(stat) RCURLY {
      call_arg $loc (Nodes.Call_arg.Block stats)
    }

(* A `{ }` body of `;`-terminated `key, value` entries. It stands in a value
   position behind no introducing token, which is also true of a block
   argument, so in argument position the two can meet. The mark
   after the first expression distinguishes them: a `,` opens an entry's value, a `;`
   ends a statement. A literal is never empty, so a bare `{}` is a block. *)
%inline map_entry:
  | key=expr COMMA value=expr {
      (key, value)
    }

map_lit:
  | LCURLY entries=nonempty_list(terminated(map_entry, SEMICOLON)) RCURLY {
      expr $loc (Nodes.Expr.MapLit entries)
    }

(* A positional argument of any call -- a constructor, a function, a method
   or a verb-typed value -- is any expression, a whole type included, which a
   `T Type` parameter receives (generics.md §5.3). *)
%inline argument_value:
  | value=expr { value }

%inline call_arg:
  | value=argument_value { call_arg $loc (Nodes.Call_arg.Value value) }
  | block=block_arg { block }

%inline call_args:
  | args=separated_list(COMMA, call_arg) { args }

(* The empty positional list is a production of its own rather than a
   [call_args] that happens to be empty, so that the non-empty list is written
   once and both spellings of a constructor call -- with a trailing argument
   and without -- read it through the same production. Written as one list
   either way, the parser has to pick between them while reducing the list, at
   the `)`; written like this it shifts the `)` and chooses on the token that
   settles the choice, the `{` or its absence. The state count is the same
   twelve; what changes is which fork they are, and this one is the fork
   docs/ambiguity/README.md already carries for a call's trailing argument against an
   enclosing brace. *)
%inline constructor_field_arg:
  | name=lname value=ioption(preceded(EQUAL, expr)) {
      ({ Nodes.Field_arg.name; value; span = Span.of_loc $loc }
        : Nodes.Field_arg.t)
    }

%inline positional_constructor_args:
  | LPAREN RPAREN {
      constructor_args $loc (Nodes.Constructor_args.Positional [])
    }
  | LPAREN args=separated_nonempty_list(COMMA, call_arg) RPAREN {
      constructor_args $loc (Nodes.Constructor_args.Positional args)
    }

(* The field form closes on its own `}`, so a statement ending in one is closed
   by it; see [stat]. It is named apart from the positional form for that
   reason alone. *)
%inline field_constructor_args:
  | LCURLY args=list(terminated(constructor_field_arg, SEMICOLON)) RCURLY {
      constructor_args $loc (Nodes.Constructor_args.Fields args)
    }

%inline constructor_args:
  | args=positional_constructor_args { args }
  | args=field_constructor_args { args }

(* A method's subject: its type, or `this S Type`, which introduces the type
   parameter `S` as the subject's whole type (spec generics.md §3.7). Two
   productions rather than an optional `Type`, whose empty match would meet
   the empty parameter list in one state. *)
%inline method_subject:
  | THIS this_type=type_expr { (this_type, None) }
  | THIS this_type=type_expr k=kind_lead { (this_type, Some (kind_concept k)) }

(* A named type after the binder either is the field's own type or introduces an
   inferred type parameter. Constructor fields and parameters spell that pair the
   same way, so both take it from here. *)
%inline field_type:
  | type_=type_expr {
      param_type $loc (Nodes.Param_type.Concrete type_)
    }
  (* A function type whose return introduces its type parameter, as
     `make [^T Either|Int]` does (generics.md §3.2). *)
  | type_=introducing_verb_type {
      param_type $loc (Nodes.Param_type.Concrete type_)
    }
  | name=uname k=kind_lead {
      param_type $loc
        (Nodes.Param_type.InferredType
           { name; concept = kind_concept k; mode = Nodes.Mode.Plain })
    }
  | CARET name=uname k=kind_lead {
      param_type $loc
        (Nodes.Param_type.InferredType
           { name; concept = kind_concept k; mode = Nodes.Mode.Roaming })
    }
  | AMPERSAND name=uname k=kind_lead {
      param_type $loc
        (Nodes.Param_type.InferredType
           { name; concept = kind_concept k; mode = Nodes.Mode.Reference })
    }

%inline constructor_field:
  | name=lname type_=field_type default=ioption(preceded(EQUAL, expr)) {
      ({ Nodes.Constructor_field.name; type_; default; span = Span.of_loc $loc }
        : Nodes.Constructor_field.t)
    }
  (* The field's type is not written: it is the constructor being called, read
     as a type. It stands for the *type* part of that name and not the whole of
     it -- `x Span.point(0)` declares a field of type `Span`, so the type node
     takes the span of `Span` rather than of `Span.point`, which is wider than
     anything it represents.

     The default is the call, so it runs from the constructor name through the
     arguments. The production's own span would start at the field binder,
     which is not part of the call. *)
  | name=lname constructor=constructor_name args=constructor_args {
      let type_span =
        constructor.Nodes.Constructor_name.type_.Nodes.Name_type.span
      in
      let type_ =
        ({
          Nodes.Type_expr.node =
            Nodes.Type_expr.Path
              { name = constructor.Nodes.Constructor_name.type_; generics = [] };
          span = type_span;
        } : Nodes.Type_expr.t)
      in
      let default =
        constructor_expr ($startpos(constructor), $endpos(args)) constructor args
      in
      ({
        Nodes.Constructor_field.name;
        type_ =
          { Nodes.Param_type.node = Nodes.Param_type.Concrete type_; span = type_span };
        default = Some default;
        span = Span.of_loc $loc;
      } : Nodes.Constructor_field.t)
    }

%inline constructor_params:
  | LPAREN params=separated_list(COMMA, verb_param) RPAREN {
      constructor_params $loc (Nodes.Constructor_params.Positional params)
    }
  | LCURLY fields=list(terminated(constructor_field, SEMICOLON)) RCURLY {
      constructor_params $loc (Nodes.Constructor_params.Fields fields)
    }

%inline constructor_decl_name:
  | type_=named_type_expr member=ioption(preceded(DOT, lname)) {
      (type_, member)
    }

%inline enum_map_entry:
  | member=lname EQUAL value=expr {
      (member, value)
    }

(* An enum map's entries are a `{ }` body, so they no longer share a bracket
   with the verb-type suffixes of the property's own type. The type is an
   ordinary [type_expr] again and the entries follow it, which is what the
   earlier shift-every-group-then-classify shape existed to work around: with
   `[ ]` on both, whether a group was a suffix or the entry list depended on
   what came after its closing bracket. `{ }` settles that at the opening
   bracket, so the run of groups, the two rejected orders, and the classifier
   carrying a group's kind are all gone. *)
%inline enum_map_body:
  | LCURLY entries=list(terminated(enum_map_entry, SEMICOLON)) RCURLY {
      entries
    }

(* A name taken from a package, in either casing class. *)
%inline import_member:
  | name=LIDENT {
      ({ Nodes.Import_member.name; is_type = false; span = Span.of_loc $loc }
        : Nodes.Import_member.t)
    }
  | name=UIDENT {
      ({ Nodes.Import_member.name; is_type = true; span = Span.of_loc $loc }
        : Nodes.Import_member.t)
    }

(* An import path (packages.md §3.1): a package of the importing project by
   its name alone, or a dependency's shelf by the key its project's manifest
   gives the dependency's library, a `.`, and the shelf's name. A path holds
   at most one `.`, so a dependency's subpackage has no path. An argument
   list in `[ ]` after the package's name names an instance of a
   parameterized package (packages.md §3.10); a `[` there opens nothing
   else, since every import form continues with `$`, `as` or the `;`. *)
%inline import_path:
  | package=lname args=loption(generics) {
      (None, package, args)
    }
  | library=lname DOT package=lname args=loption(generics) {
      (Some library, package, args)
    }

(* The import forms. What the file writes at the use site is what the
   import wrote after `import`, so each form is its own production rather than
   one shape with optional parts.

   `import pkg$` takes everything past the separator and so ends on the `$`
   itself. What follows the `$` is settled by the terminator [header_decl]
   requires, not by reading on: see there. A `hide` list is the one thing
   that may follow it: `hide` is not a reserved word (lexical.md §4.4), so it
   is an ordinary name that a `[` after it tells from an imported member,
   which a `;` or an `as` follows instead. *)
import_decl:
  | IMPORT path=import_path alias=ioption(preceded(AS, lname)) {
      let library, package, args = path in
      (import $loc (Nodes.Import.Package { library; package; alias }), args)
    }
  | IMPORT path=import_path DOLLAR member=import_member
    alias=ioption(preceded(AS, import_member)) {
      let library, package, args = path in
      ( import $loc
          (Nodes.Import.Member {
            library;
            package;
            member;
            alias = Option.map (import_alias member) alias;
          }),
        args )
    }
  | IMPORT path=import_path DOLLAR
    LBRACKET members=separated_nonempty_list(COMMA, import_member) RBRACKET {
      let library, package, args = path in
      (import $loc (Nodes.Import.Members { library; package; members }), args)
    }
  | IMPORT path=import_path DOLLAR {
      let library, package, args = path in
      (import $loc (Nodes.Import.All { library; package; hidden = [] }), args)
    }
  | IMPORT path=import_path DOLLAR word=LIDENT
    LBRACKET hidden=separated_nonempty_list(COMMA, import_member) RBRACKET {
      let library, package, args = path in
      (import $loc (Nodes.Import.All { library; package; hidden = import_hidden word hidden }), args)
    }

(* The two declarations that end in a bare name. Like every declaration that
   does not end in a brace they take a `;`, and they never end in one, so they
   have no braced form; for these two the `;` also keeps the grammar
   unambiguous, which is why they are kept apart from [simple_decl].

   These two stop at a name, and `import pkg$` stops before one: after the `$` a name is
   either the member being imported or the first token of the next
   declaration, and nothing in either shape tells the reader -- or the parser
   -- which. Carrying both readings until one fails to be a declaration is not
   enough, because both can succeed: `import core$ main Unit() { }` is a
   whole-package import followed by a lambda-valued declaration, and also a
   member import of `main` followed by a constructor declaration for `Unit`.
   That was an ambiguity the search found, not a fork that resolves.

   So the `;` is required here and the grammar carries the rule, which is
   where docs/ambiguity/README.md says a rule belongs when the grammar can hold it. A
   terminator after the `$` leaves the name nowhere to go but the next
   declaration, and the same `;` is what ends `package pkg` and the three
   import forms that do end in a name. *)
header_decl:
  (* A parameterized package's declaration carries its parameter list, in
     the `[ ]` form a type's header uses (packages.md §2.6). *)
  | PACKAGE name=lname
    params=loption(delimited(LBRACKET, separated_nonempty_list(COMMA, generic_param), RBRACKET)) {
      decl $loc (Nodes.Decl.Package { name; params })
    }
  | value=import_decl {
      let import, args = value in
      decl $loc (Nodes.Decl.Import { import; args })
    }
  (* An export line (syntax.md §8.3, packages.md §8.3): a library package
     whose exported lambdas this build gives C symbols, named by its import
     path, with an instance's arguments when the package is parameterized.
     It ends in a name or a `]`, so it takes the `;` the other header
     declarations take. *)
  | EXPORT path=import_path {
      let library, package, args = path in
      decl $loc (Nodes.Decl.ExportLine { library; package; args })
    }

(* A verb declaration and the declaration wrapping it span the same tokens:
   there is nothing in a `Decl.Verb` but the verb. Both take `$loc`. *)
body_decl(body_form):
  | ret_type=ret_type name=lname LPAREN params=separated_list(COMMA, verb_param) RPAREN body=body_form {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Func { name; params; ret_type; body })))
    }
  | ret_type=ret_type name=lname LPAREN subject=method_subject
    params=loption(preceded(COMMA, separated_nonempty_list(COMMA, verb_param)))
    RPAREN is_mut=boption(MUT) body=body_form {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Meth {
                name;
                this_type = fst subject;
                this_introduces = snd subject;
                params;
                ret_type;
                is_mut;
                body;
              })))
    }
  | type_=constructor_decl_name params=constructor_params body=body_form {
      let type_, member = type_ in
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Constructor {
                type_;
                member;
                params;
                body;
                is_implicit = false;
                returns = None;
              })))
    }
  (* An associated function that writes a return type (types.md §3.4): it
     is called on its type as a named constructor is, and is not one. *)
  | returns=ret_type type_=named_type_expr DOT member=lname open_=LPAREN
    params=separated_list(COMMA, verb_param) close=RPAREN body=body_form {
      ignore open_;
      ignore close;
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Constructor {
                type_;
                member = Some member;
                params =
                  constructor_params
                    ($startpos(open_), $endpos(close))
                    (Nodes.Constructor_params.Positional params);
                body;
                is_implicit = false;
                returns = Some returns;
              })))
    }
  (* The parameter list is `( param )`, brackets included, so its node spans
     them: the sole parameter's own span would leave the parentheses out of the
     thing that is precisely a parenthesized list. *)
  | IMPLICIT type_=named_type_expr open_=LPAREN param=param close=RPAREN
    body=body_form {
      ignore open_;
      ignore close;
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Constructor {
                type_;
                member = None;
                params =
                  constructor_params
                    ($startpos(open_), $endpos(close))
                    (Nodes.Constructor_params.Positional [param]);
                body;
                is_implicit = true;
                returns = None;
              })))
    }
  | ret_type=ret_type op=operator LPAREN params=separated_list(COMMA, verb_param) RPAREN body=body_form {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc (Nodes.Verb_decl.Op { op; params; ret_type; body })))
    }
  | ret_type=ret_type TILDE LPAREN params=separated_list(COMMA, verb_param) RPAREN body=body_form {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc (Nodes.Verb_decl.Flip { params; ret_type; body })))
    }

(* Ends in a `{ }` block, which closes the construct on its own. *)
type_decl(value_form):
  | LTYPE name=uname params=loption(delimited(LBRACKET, separated_nonempty_list(COMMA, generic_param), RBRACKET))
    EQUAL value=value_form {
      decl $loc (Nodes.Decl.Type { name; params; value })
    }
  | ALIAS name=uname params=loption(delimited(LBRACKET, separated_nonempty_list(COMMA, generic_param), RBRACKET))
    EQUAL value=value_form {
      decl $loc (Nodes.Decl.Alias { name; params; value })
    }

(* `kind Name = KindExpr` names a kind expression (syntax.md §1.6). It may
   end in a name, so it takes the `;` of a [simple_decl]. *)
kind_decl:
  | LKIND name=uname EQUAL value=kind_any {
      decl $loc (Nodes.Decl.Kind { name; value })
    }

(* A foreign verb (syntax.md §3.11): a function or method whose body is a
   C function, written as `foreign` and the C symbol where another verb
   writes its body, after `mut` when the verb has it. Only these two forms
   take one: a foreign verb is never a constructor, an operator or a
   subscript (ffi.md §3.1). *)
foreign_decl:
  | ret_type=ret_type name=lname LPAREN params=separated_list(COMMA, verb_param) RPAREN body=foreign_body {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Func { name; params; ret_type; body })))
    }
  | ret_type=ret_type name=lname LPAREN THIS this_type=type_expr
    params=loption(preceded(COMMA, separated_nonempty_list(COMMA, verb_param)))
    RPAREN is_mut=boption(MUT) body=foreign_body {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Meth {
                name;
                this_type;
                this_introduces = None;
                params;
                ret_type;
                is_mut;
                body;
              })))
    }

foreign_body:
  | FOREIGN symbol=STRING {
      body $loc (Nodes.Body.Foreign (mk_name $loc(symbol) symbol))
    }

block_decl:
  | value=body_decl(block_body) { value }
  | value=type_decl(moulded_value) { value }

(* Every declaration that is not closed by its own `{ }` body. Each is closed by
   a `;`, at package scope and in a body alike, and the ones that can end in a
   brace are written again in [simple_decl_braced] for the declaration that
   closes on it instead. *)
simple_decl:
  | value=body_decl(shorthand_body) { value }
  | value=foreign_decl { value }
  | value=type_decl(raw_value) { value }
  | value=type_decl(enum_moulded_value) { value }
  | value=kind_decl { value }
  | name=lname type_=type_expr EQUAL value=expr {
      decl $loc (Nodes.Decl.Var { name; type_; value })
    }
  (* An associated alias (syntax.md §1.6, types.md §3.4): `alias
     Synth.Dsp = SynthDsp;`, and, after a kind, a requirement whose
     right-hand side may name a kind. *)
  | ALIAS owner=uname DOT name=uname EQUAL value=type_expr {
      decl $loc (Nodes.Decl.AssociatedAlias { owner; name; value = Nodes.Alias_value.Type value })
    }
  | ALIAS owner=uname DOT name=uname EQUAL UTYPE {
      decl $loc (Nodes.Decl.AssociatedAlias
        { owner; name; value = Nodes.Alias_value.Kind (kind $loc($6) Nodes.Kind.Value) })
    }
  | ALIAS owner=uname DOT name=uname EQUAL HASH UTYPE {
      decl $loc (Nodes.Decl.AssociatedAlias
        { owner; name; value = Nodes.Alias_value.Kind (kind ($startpos($6), $endpos($7)) Nodes.Kind.Reference) })
    }
  (* An associated constant (syntax.md §1.2, types.md §3.4): a package
     constant in the instantiation form, its name qualified by its type. *)
  | owner=named_type_expr DOT name=lname constructor=constructor_name
    args=positional_constructor_args {
      decl $loc (Nodes.Decl.AssociatedVar { owner; name; constructor; args })
    }
  (* A kind's associated constant requirement (syntax.md §1.6,
     generics.md §3.11): the constant's type where a value would follow. *)
  | owner=named_type_expr DOT name=lname type_=type_expr {
      decl $loc (Nodes.Decl.AssociatedRequirement { owner; name; type_ })
    }
  | name=lname roaming=roaming_mark constructor=constructor_name
    args=positional_constructor_args {
      decl $loc
        (Nodes.Decl.VarShorthand
           { name; roaming; constructor; args; trailing = false })
    }
  | value=fields_var_shorthand { value }
  | value=trailing_var_shorthand { value }
  | name=lname func_lambda=func_lambda(body) {
      decl $loc
        (Nodes.Decl.Var {
          name;
          type_ = Nodes.func_type_of_lambda func_lambda;
          value = expr $loc(func_lambda) (Nodes.Expr.FuncLambda func_lambda);
        })
    }
  | name=lname meth_lambda=meth_lambda(body) {
      decl $loc
        (Nodes.Decl.Var {
          name;
          type_ = Nodes.meth_type_of_lambda meth_lambda;
          value = expr $loc(meth_lambda) (Nodes.Expr.MethLambda meth_lambda);
        })
    }
  (* An exported lambda (syntax.md §3.8, packages.md §8.2): a
     lambda-variable followed by `export` and the C symbol it becomes. The
     declaration ends in the string, not in the lambda's `}`, so it takes a
     `;` (lexical.md §6.3) whichever body the lambda has. *)
  | name=lname func_lambda=func_lambda(body) EXPORT symbol=STRING {
      decl $loc
        (Nodes.Decl.ExportedVar {
          name;
          type_ = Nodes.func_type_of_lambda func_lambda;
          value = expr $loc(func_lambda) (Nodes.Expr.FuncLambda func_lambda);
          symbol = mk_name $loc(symbol) symbol;
        })
    }
  | name=lname meth_lambda=meth_lambda(body) EXPORT symbol=STRING {
      decl $loc
        (Nodes.Decl.ExportedVar {
          name;
          type_ = Nodes.meth_type_of_lambda meth_lambda;
          value = expr $loc(meth_lambda) (Nodes.Expr.MethLambda meth_lambda);
          symbol = mk_name $loc(symbol) symbol;
        })
    }
  | value=enum_map_decl { value }
  | LPAREN THIS this_type=type_expr RPAREN
    LBRACKET params=separated_list(COMMA, param) RBRACKET THICK_ARROW value=expr {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Subscript { this_type; params; value })))
    }

(* The declarations that can end on a `}`, and so the ones that take no
   terminator when they do; see [stat] and [top_decl]. *)
simple_decl_braced:
  | value=body_decl(shorthand_body_braced) { value }
  | name=lname type_=type_expr EQUAL value=expr_braced {
      decl $loc (Nodes.Decl.Var { name; type_; value })
    }
  | value=fields_var_shorthand { value }
  | value=trailing_var_shorthand { value }
  | name=lname func_lambda=func_lambda(body_braced) {
      decl $loc
        (Nodes.Decl.Var {
          name;
          type_ = Nodes.func_type_of_lambda func_lambda;
          value = expr $loc(func_lambda) (Nodes.Expr.FuncLambda func_lambda);
        })
    }
  | name=lname meth_lambda=meth_lambda(body_braced) {
      decl $loc
        (Nodes.Decl.Var {
          name;
          type_ = Nodes.meth_type_of_lambda meth_lambda;
          value = expr $loc(meth_lambda) (Nodes.Expr.MethLambda meth_lambda);
        })
    }
  | value=enum_map_decl { value }
  | LPAREN THIS this_type=type_expr RPAREN
    LBRACKET params=separated_list(COMMA, param) RBRACKET THICK_ARROW value=expr_braced {
      decl $loc
        (Nodes.Decl.Verb
           (verb_decl $loc
              (Nodes.Verb_decl.Subscript { this_type; params; value })))
    }

(* The `^` that makes an instantiation shorthand declare a roaming owner rather
   than a settled one (syntax.md §1.1): `car ^Car(Int(1))` is
   `car ^Car = Car(Int(1))`. Inline, so the unmarked form stays the production
   it was and no empty reduction stands between the binder and the type. *)
%inline roaming_mark:
  | { None }
  | CARET { Some (Span.of_loc $loc) }

fields_var_shorthand:
  | name=lname roaming=roaming_mark constructor=constructor_name
    args=field_constructor_args {
      decl $loc
        (Nodes.Decl.VarShorthand
           { name; roaming; constructor; args; trailing = false })
    }

(* The same instantiation with the call's last argument trailing, under the
   same restriction the call itself is under: what stays inside the `( )` may
   not be empty, or `name Foo() { ... }` would read both as this and as the
   lambda-variable shorthand in [simple_decl]. *)
trailing_var_shorthand:
  | name=lname roaming=roaming_mark constructor=constructor_name
    open_=LPAREN args=separated_nonempty_list(COMMA, call_arg) RPAREN
    tail=trailing_arg {
      ignore open_;
      decl $loc
        (Nodes.Decl.VarShorthand {
          name;
          roaming;
          constructor;
          (* The arguments run from the `(` through the trailing argument. The
             production's own span would start at the binder and the
             constructor name, neither of which is an argument. *)
          args =
            constructor_args
              ($startpos(open_), $endpos(tail))
              (Nodes.Constructor_args.Positional (args @ tail));
          trailing = true;
        })
    }

(* Its entries are a `{ }` body, so it always closes on a `}`. *)
enum_map_decl:
  | enum=named_type_expr DOT property=lname type_=type_expr
    entries=enum_map_body {
      decl $loc (Nodes.Decl.EnumMap { enum; property; type_; entries })
    }

%inline moulded_value:
  | value=moulded(braced_mould) {
      type_or_moulded $loc (Nodes.Type_or_moulded.Moulded value)
    }

%inline enum_moulded_value:
  | value=moulded(enum_mould) {
      type_or_moulded $loc (Nodes.Type_or_moulded.Moulded value)
    }

%inline raw_value:
  | value=type_expr {
      type_or_moulded $loc (Nodes.Type_or_moulded.Raw value)
    }

(* The moulds that close on a brace. A declaration ending in one is closed by
   it and takes no terminator, which is why they and the peer mould below are
   reached through different declaration rules. *)
%inline braced_mould:
  | STRUCT LCURLY fields=list(body_field) RCURLY {
      mould $loc (Nodes.Mould.Struct fields)
    }
  | VARIANT LCURLY fields=list(body_field) RCURLY {
      mould $loc (Nodes.Mould.Variant fields)
    }
  (* A foreign handle (syntax.md §2.16): named string entries, written like
     a field-constructor call. Semantics holds it to `type` and to `#`, and
     determines which entries it takes. *)
  | HANDLE LCURLY entries=list(handle_entry) RCURLY {
      mould $loc (Nodes.Mould.Handle entries)
    }
  (* A foreign capability (syntax.md §2.16, ffi.md §5.1): the same entries'
     form, naming a C global. *)
  | EXTERN LCURLY entries=list(handle_entry) RCURLY {
      mould $loc (Nodes.Mould.Extern entries)
    }

(* The peer mould's contents are a flat list of names, so it takes `[ ]` and
   closes on a `]`. Which delimiter a mould uses is decided by its contents,
   and only a brace ends a statement -- so a declaration cast from this one is
   terminated like any other that does not end in a brace. *)
%inline enum_mould:
  | ENUM LBRACKET members=separated_nonempty_list(COMMA, lname) RBRACKET {
      mould $loc (Nodes.Mould.Enum members)
    }

(* The value axis is written by the absence of a `#`, so it has no tokens of
   its own; it takes the mould's span, which is what a reader would be pointed
   at anyway. The reference axis takes the `#`. *)
%inline moulded(mould_form):
  | mould=mould_form {
      ({
        Nodes.Moulded.mould;
        axis = type_axis $loc(mould) Nodes.Type_axis.Value;
        span = Span.of_loc $loc;
      } : Nodes.Moulded.t)
    }
  | hash=HASH mould=mould_form {
      ignore hash;
      ({
        Nodes.Moulded.mould;
        axis = type_axis $loc(hash) Nodes.Type_axis.Reference;
        span = Span.of_loc $loc;
      } : Nodes.Moulded.t)
    }

%inline handle_entry:
  | name=lname EQUAL value=STRING SEMICOLON {
      (name, mk_name $loc(value) value)
    }
  (* A foreign capability's start-up function (syntax.md §2.16), whose key
     is spelled as the keyword `init`. *)
  | INIT EQUAL value=STRING SEMICOLON {
      (mk_name $loc($1) "init", mk_name $loc(value) value)
    }

%inline body_field:
  | name=lname type_=type_expr SEMICOLON {
      ({ Nodes.Body_field.name; type_; span = Span.of_loc $loc }
        : Nodes.Body_field.t)
    }

block_body:
  | LCURLY stats=list(stat) RCURLY {
      body $loc (Nodes.Body.Longhand stats)
    }

required_body:
  | {
      body $loc Nodes.Body.Required
    }

shorthand_body:
  | THICK_ARROW value=expr {
      body $loc (Nodes.Body.Shorthand value)
    }

body:
  | value=block_body { value }
  | value=shorthand_body { value }

(* A body that closes on a `}`: its own block, or a shorthand whose expression
   does. See [expr_braced]. *)
shorthand_body_braced:
  | THICK_ARROW value=expr_braced {
      body $loc (Nodes.Body.Shorthand value)
    }

body_braced:
  | value=block_body { value }
  | value=shorthand_body_braced { value }

ret_type:
  | value=type_expr {
      ret_type $loc (Nodes.Ret_type.Safe value)
    }
  | value=abort_ret_type {
      value
    }

abort_ret_type:
  | ok=type_expr QSTNMARK abort=type_atom {
      ret_type $loc (Nodes.Ret_type.Abort { ok; abort })
    }

%inline meth_part:
  | is_mut=mut_marker name=primary {
      (is_mut, name)
    }

%inline mut_marker:
  | COLON { false }
  | EXCL { true }

(* At most one of a call's arguments may trail its closing `)`, where it still
   reads as the last argument. Only a `{ }` may take the position -- a block or
   a map literal -- because `{` is the one opening bracket that cannot also be
   read as a postfix on what precedes it: a trailing `[ ]` would collide with
   the subscript syntax. The two spellings are the same call, so the
   productions below take the tail as a parameter and build one node, recording
   only whether the argument was written outside the `)`, since that
   determines where the statement ends.

   A constructor call takes the same tail, but not through this rule: its
   callee is a [constructor_name] rather than an [app], so it is written out
   in [block_call] instead of being parameterized here. *)
%inline no_trailing_arg:
  | { ([] : Nodes.Call_arg.t list) }

%inline trailing_arg:
  | block=block_arg { [ block ] }
  | lit=map_lit { [ call_arg $loc (Nodes.Call_arg.Value lit) ] }

(* These build a function of the abort handler, because the handler is written
   to the call's right and reaches it through [attach_abort_handle]. The span
   captured here is the call's own -- through the `)` or the trailing argument,
   without the handler. The handler extends the enclosing [Expr], which is
   where [attach_abort_handle] re-spans. *)
computed_call(trailer):
  | receiver=func_callee LPAREN args=call_args RPAREN tail=trailer {
      let span = Span.of_loc $loc in
      fun abort_handle ->
        ({
          Nodes.Verb_call.span;
          node =
            Nodes.Verb_call.Func {
              callee = receiver;
              args = args @ tail;
              abort_handle;
              trailing = tail <> [];
            };
        } : Nodes.Verb_call.t)
    }
  | receiver=member_target part=meth_part LPAREN args=call_args RPAREN tail=trailer {
      let is_mut, callee = part in
      let span = Span.of_loc $loc in
      fun abort_handle ->
        ({
          Nodes.Verb_call.span;
          node =
            Nodes.Verb_call.Meth {
              callee;
              this = receiver;
              args = args @ tail;
              abort_handle;
              is_mut;
              trailing = tail <> [];
            };
        } : Nodes.Verb_call.t)
    }

%inline verb_call:
  | call=unbraced_verb_call { call }
  | call=braced_verb_call { call }

(* The [verb_call]s that close on a `)`, and so the ones a postfix may follow. *)
unbraced_verb_call:
  | call=computed_call(no_trailing_arg) { call }
  | name=constructor_name args=positional_constructor_args {
      let span = Span.of_loc $loc in
      fun abort_handle ->
        ({
          Nodes.Verb_call.span;
          node =
            Nodes.Verb_call.Constructor
              { name; args; abort_handle; trailing = false };
        } : Nodes.Verb_call.t)
    }

(* The one [verb_call] that closes on a `}`: a constructor call by fields. It
   takes `.`, `:` and `!` but no call or subscript (see [app_braced]). *)
braced_verb_call:
  | name=constructor_name args=field_constructor_args {
      let span = Span.of_loc $loc in
      fun abort_handle ->
        ({
          Nodes.Verb_call.span;
          node =
            Nodes.Verb_call.Constructor
              { name; args; abort_handle; trailing = false };
        } : Nodes.Verb_call.t)
    }

(* A call closed by a trailing block. It is an expression rather than a postfix
   base, so a further postfix reaches what such a call produces only through
   parentheses. `spawn` takes a bare [verb_call] and so cannot reach one at all,
   which is where "a verb declaring a block parameter is never spawned" falls
   out of the grammar rather than being written as a rule. *)
block_call:
  | call=computed_call(trailing_arg) { call }
  (* A constructor call trails its last argument the same way, with two
     restrictions the casing rule puts on it and on nothing else.

     Only the positional form takes a tail: trailing elides the `)`, and the
     field form has none to elide -- it already closes on the `}` of its own
     field body.

     And what stays inside the `( )` may not be empty. `Foo() { ... }` is a
     nullary lambda literal whose return type is `Foo` (syntax.md §3.8), and
     in statement position a constructor declaration as well; both are written
     with an upper-case name in front of an empty bracket and a `{ }`, which
     is exactly the trailing form's own shape. A lower-case callee has no such
     reading, which is why `do() { ... }` is unambiguous and `Foo() { ... }`
     is not. A constructor call whose only argument is a block writes it
     inside the list (syntax.md §4.8). *)
  | name=constructor_name
    open_=LPAREN args=separated_nonempty_list(COMMA, call_arg) RPAREN
    tail=trailing_arg {
      ignore open_;
      let span = Span.of_loc $loc in
      (* As above: the call spans the whole production, its arguments only the
         `( )` list and the trailing argument -- not the callee. *)
      let args_span = ($startpos(open_), $endpos(tail)) in
      fun abort_handle ->
        ({
          Nodes.Verb_call.span;
          node =
            Nodes.Verb_call.Constructor {
              name;
              args =
                constructor_args args_span
                  (Nodes.Constructor_args.Positional (args @ tail));
              abort_handle;
              trailing = true;
            };
        } : Nodes.Verb_call.t)
    }

(* The operators a program may declare: the primitive set of operators.md
   §2.1, which is "implementable and define[s] the operator surface area".

   The five the use sites below also admit -- `-`, `~=`, `>`, `<=` and `>=` --
   are derived (§2.3): each is a fixed desugaring into this set and "**not**
   independently implementable". They are rejected here rather than accepted
   and ignored, because the SST rewrites every use of one into its primitive
   form (docs/design/desugaring.md §2.3), so a declaration of `>` would parse, check,
   and then never be reached by any call.

   `~` is primitive too and has its own production, since it is the one unary
   operator and takes one parameter rather than two. *)
%inline operator:
  | EQEQ { operator $loc Nodes.Operator.Eq }
  | LESS  { operator $loc Nodes.Operator.Less }
  | PLUS  { operator $loc Nodes.Operator.Add }
  | STAR  { operator $loc Nodes.Operator.Mul }
  | SLASH  { operator $loc Nodes.Operator.Div }
  | AND  { operator $loc Nodes.Operator.And }
  | OR  { operator $loc Nodes.Operator.Or }

%inline comparison_op:
  | EQEQ { operator $loc Nodes.Operator.Eq }
  | LESSEQ { operator $loc Nodes.Operator.LessEq }
  | MOREEQ { operator $loc Nodes.Operator.MoreEq }
  | LESS  { operator $loc Nodes.Operator.Less }
  | MORE  { operator $loc Nodes.Operator.More }
  | NOTEQ { operator $loc Nodes.Operator.NotEq }

%inline additive_op:
  | PLUS { operator $loc Nodes.Operator.Add }
  | MINUS { operator $loc Nodes.Operator.Sub }

%inline multiplicative_op:
  | STAR { operator $loc Nodes.Operator.Mul }
  | SLASH { operator $loc Nodes.Operator.Div }

(* Intersection and union (operators.md §2.4), each a level of its own below
   every comparison. *)
%inline and_op:
  | AND { operator $loc Nodes.Operator.And }

%inline or_op:
  | OR { operator $loc Nodes.Operator.Or }

%inline match_selector:
  | case=lname {
      [case]
    }
  | LBRACKET cases=separated_nonempty_list(COMMA, lname) RBRACKET {
      cases
    }

%inline match_pattern:
  | cases=match_selector {
      ({ Nodes.Match_pattern.binder = None; cases; span = Span.of_loc $loc }
        : Nodes.Match_pattern.t)
    }
  | binder=lname cases=match_selector {
      ({
        Nodes.Match_pattern.binder = Some binder;
        cases;
        span = Span.of_loc $loc;
      } : Nodes.Match_pattern.t)
    }

(* An arm follows the same rule as a declaration body: `=> expr` needs the
   terminator, a `{ }` block closes itself (lexical.md §6.1). *)
%inline match_arm:
  | patterns=separated_nonempty_list(COMMA, match_pattern) body=block_body {
      ({ Nodes.Match_arm.patterns; body; span = Span.of_loc $loc }
        : Nodes.Match_arm.t)
    }
  | patterns=separated_nonempty_list(COMMA, match_pattern) body=shorthand_body SEMICOLON {
      ({ Nodes.Match_arm.patterns; body; span = Span.of_loc $loc }
        : Nodes.Match_arm.t)
    }

(* The scrutinee list is parenthesized, and that is what keeps the arms' `{`
   attached to the `match` rather than to whatever the last scrutinee turned out
   to be. Written bare, the brace after the scrutinee has two owners: an `expr`
   may itself end in a brace -- a constructor's field body, a map literal, a
   call's trailing argument -- so `match A { } <= B { }` reads both as
   `(match A { }) <= (B { })` and as `match (A { } <= B) { }`. Both are complete
   derivations, which is the one thing docs/ambiguity/README.md does not allow; the `)`
   ends the scrutinee before the brace is read and neither reading survives it.

   The parentheses delimit the list; they do not build a value out of it. The
   scrutinees stay independent values matched jointly on their tags, exactly as
   before -- Zane has no `(a, b)` expression form for them to collapse into. *)
%inline match_expr:
  | MATCH LPAREN scrutinees=separated_nonempty_list(COMMA, expr) RPAREN
    LCURLY arms=list(match_arm) RCURLY {
      expr $loc
        (Nodes.Expr.Match
           ({
             Nodes.Match_expr.scrutinees;
             arms;
             abort_handle = None;
             span = Span.of_loc $loc;
           } : Nodes.Match_expr.t))
    }

(* `spawn` takes the whole call, so it is an expression rather than a postfix
   base: `spawn false()()` spawns the outer call. Were it a `primary`, a
   trailing `(` could attach outside it as well as inside, giving the same
   tokens two readings. Parenthesize to call what a spawn produces. *)
%inline spawn_expr:
  | SPAWN call=verb_call {
      expr $loc (Nodes.Expr.Spawn (call None))
    }

(* `comptime` marks a call as `spawn` does (spec effects.md §5.6), and takes
   the whole call for the same reason: `comptime f()()` marks the outer
   call. *)
%inline comptime_expr:
  | COMPTIME call=verb_call {
      expr $loc (Nodes.Expr.Comptime (call None))
    }

(* Postfix bases are deliberately limited so that an uppercase `Type.member`
   has exactly one reading. Bare `Type.member` is a type-member value; when it
   is immediately followed by constructor arguments it is a named constructor
   or variant-case call, never a generic function call. *)
primary:
  | i=INT    { expr $loc (Nodes.Expr.IntLit i) }
  | d=DECIMAL { expr $loc (Nodes.Expr.DecimalLit d) }
  | s=STRING { expr $loc (Nodes.Expr.StrLit s) }
  | TRUE     { expr $loc (Nodes.Expr.BoolLit true) }
  | FALSE    { expr $loc (Nodes.Expr.BoolLit false) }
  | LBRACKET items=separated_list(COMMA, expr) RBRACKET {
      expr $loc (Nodes.Expr.CollectionLit items)
    }
  | THIS     {
      expr $loc
        (Nodes.Expr.NameExpr
           (name_expr $loc (Nodes.Name_expr.Ident (mk_name $loc "this"))))
    }
  | name_expr=name_expr { expr $loc (Nodes.Expr.NameExpr name_expr) }
  | LPAREN e=expr RPAREN { expr $loc (Nodes.Expr.Parenthized e) }

(* The values other than a map literal that close on a `}` without being a
   call. They are not [primary], for the reason [app_braced] gives. *)
primary_braced:
  | INIT LCURLY fields=list(terminated(field_arg, SEMICOLON)) RCURLY {
      expr $loc (Nodes.Expr.Init fields)
    }
  | value=match_expr { value }

%inline type_member:
  | type_=name_type DOT member=lname {
      expr $loc (Nodes.Expr.TypeMember { type_; member })
    }

(* `func_callee` excludes a bare type member. This is what keeps
   `Vector2.zeros()` out of the ordinary computed-call production while still
   allowing postfixes on the value produced by `Colors.red`. *)
func_callee:
  | primary=primary { primary }
  | call=unbraced_verb_call { expr $loc (Nodes.Expr.VerbCall (call None)) }
  | target=member_target DOT field=lname {
      expr $loc (Nodes.Expr.DotAccess { target; field; abort_handle = None })
    }
  | target=app LBRACKET args=separated_list(COMMA, expr) RBRACKET {
      expr $loc (Nodes.Expr.Subscript { target; args })
    }

app:
  | value=func_callee { value }
  | value=type_member { value }

(* What a `.` field access or a `:`/`!` method call may follow: any [app], and
   also a value that closes on a `}` ([member_braced]). None of `.`, `:` or `!`
   can open a statement, so after such a brace the next token alone shows
   whether the value goes on or its statement has ended (syntax.md §4.9). A
   `(` call and a `[` subscript can open one, and stay with [app]. *)
%inline member_target:
  | value=app { value }
  | value=member_braced { value }

(* A type is an expression of its own rather than an [app]: it may be an
   operand (operators.md §2.8) or an argument, but takes no `.`, call or
   subscript, so a `[` after it can only be its type argument list. *)
expr:
  | app=app { app }
  | type_=type_expr { expr $loc (Nodes.Expr.TypeValue type_) }
  | value=app_braced { value }
  | call=block_call { expr $loc (Nodes.Expr.VerbCall (call None)) }
  | value=spawn_expr { value }
  | value=comptime_expr { value }
  | func_lambda=func_lambda(body) {
      expr $loc (Nodes.Expr.FuncLambda func_lambda)
    }
  | meth_lambda=meth_lambda(body) {
      expr $loc (Nodes.Expr.MethLambda meth_lambda)
    }
  | left=expr op=comparison_op right=expr %prec EQEQ {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=additive_op right=expr %prec PLUS {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=multiplicative_op right=expr %prec STAR {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=or_op right=expr %prec OR {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=and_op right=expr %prec AND {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | TILDE value=expr %prec TILDE {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Flip { value; abort_handle = None })))
    }
  | value=expr abort_handle=abort_handle %prec QSTNQSTN {
      attach_abort_handle abort_handle (Span.of_loc $loc) value
    }

abort_handle:
  | QSTNMARK binder=lname body=body %prec THICK_ARROW {
      abort_handle_node $loc (Nodes.Abort_handle.Longhand { binder; body })
    }
  | QSTNQSTN value=expr %prec THICK_ARROW {
      abort_handle_node $loc (Nodes.Abort_handle.Shorthand value)
    }

(* An expression whose last token is a `}` -- the ones a statement may end on
   without a `;` (lexical.md §6.3).

   Whether an expression ends in a brace is decided by its rightmost part:
   `a + match (e) { }` does because its right operand does. So this is the
   right spine of [expr] again, each form with its tail restricted to one that
   closes on a brace, and every left operand still a plain [expr].

   It is a parallel rule rather than a half of [expr]. Splitting [expr] into
   two flavours joined by unit productions would put a reduce/reduce conflict
   between `a + b` and the `b` of `a + b * c`, where precedence cannot reach,
   and GLR would keep both groupings. Beside [expr], the only new decision is
   the one that should exist: at the `}`, whether the statement ends. *)
expr_braced:
  | value=app_braced { value }
  | call=block_call { expr $loc (Nodes.Expr.VerbCall (call None)) }
  | SPAWN call=braced_verb_call {
      expr $loc (Nodes.Expr.Spawn (call None))
    }
  | COMPTIME call=braced_verb_call {
      expr $loc (Nodes.Expr.Comptime (call None))
    }
  | func_lambda=func_lambda(body_braced) {
      expr $loc (Nodes.Expr.FuncLambda func_lambda)
    }
  | meth_lambda=meth_lambda(body_braced) {
      expr $loc (Nodes.Expr.MethLambda meth_lambda)
    }
  | left=expr op=comparison_op right=expr_braced {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=additive_op right=expr_braced {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=multiplicative_op right=expr_braced {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=or_op right=expr_braced {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | left=expr op=and_op right=expr_braced {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Op { op; left; right; abort_handle = None })))
    }
  | TILDE value=expr_braced {
      expr $loc
        (Nodes.Expr.VerbCall
           (verb_call $loc
              (Nodes.Verb_call.Flip { value; abort_handle = None })))
    }
  | value=expr abort_handle=abort_handle_braced {
      attach_abort_handle abort_handle (Span.of_loc $loc) value
    }

(* The values other than a [block_call] that close on a `}`. None takes a call
   or a subscript (syntax.md §4.9): the brace that closes one may close its
   statement too (lexical.md §6.3), and `(` and `[` are two tokens a statement
   can open with. Were `match (x) { } (y)()` a call on the match, it would also
   be the match's statement followed by the statement `(y)()`. Parenthesize one
   to call or subscript its value. *)
app_braced:
  | value=member_braced { value }
  | value=map_lit { value }

(* The [app_braced] values that take a `.` field access and a `:` or `!`
   method call ([member_target]): all but a map literal. A postfix base opens
   the statement it is written first in, and a map literal there would open
   the statement with a `{` (lexical.md §6.3.1), where it reads as the body of
   whatever declaration the previous statement could still be. *)
member_braced:
  | value=primary_braced { value }
  | call=braced_verb_call { expr $loc (Nodes.Expr.VerbCall (call None)) }

abort_handle_braced:
  | QSTNMARK binder=lname body=body_braced {
      abort_handle_node $loc (Nodes.Abort_handle.Longhand { binder; body })
    }
  | QSTNQSTN value=expr_braced {
      abort_handle_node $loc (Nodes.Abort_handle.Shorthand value)
    }

(* A `;` terminates a statement, unless the statement ends in a `}` -- then that
   brace closes it and nothing else may (lexical.md §6.3). So every statement
   is closed by exactly one of the two, and the grammar determines which: each form
   below comes once with a `;` and, where its tail can close on a brace, once
   more ending in a [_braced] tail with none.

   Neither mark is optional. A statement that could end on any token would
   leave a `[` or `(` after it -- the two tokens a statement can open with --
   with two owners, and both readings would reach the end of the input. GLR
   has no way to choose between two finished parses, so that would be a
   program the compiler cannot parse rather than a fork.

   What the grammar still admits is a `;` after a statement that ends in a
   brace. That spelling has one parse -- nothing can begin with the `;` -- so
   [Statement_check] reads it off the tree and rejects it there.

   A binder `(name);` is a statement of its own, which names the value a
   block argument's callee passes (control-flow.md §2.5). The grammar
   accepts it wherever a statement goes; [Statement_check] rejects it
   anywhere but first in a block argument, since a check there sees the
   finished tree.

   Note what is *not* here: a bare `{ }` is not a statement. Scoping a run of
   work is a call taking a block argument, so the only braces that open
   anything at this level belong to a declaration. *)
stat:
  | LPAREN name=lname RPAREN SEMICOLON {
      terminated_statement ~loc:$loc (Nodes.Stat.Binder name)
    }
  | target=app EQUAL value=expr SEMICOLON {
      expr_statement ~ends_at:$endpos ~loc:$loc
        (fun value -> Nodes.Stat.Assign { target; value }) value
    }
  | target=app EQUAL value=expr_braced {
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(continues_past_trailing value)
        (Nodes.Stat.Assign { target; value })
    }
  (* Ends in its own `{ }` body, so there was no terminator to get wrong. *)
  | decl=block_decl {
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(decl_continues_past_trailing decl)
        (Nodes.Stat.Decl decl)
    }
  (* The grammar requires this one's `;` (see [header_decl]), so there was no
     terminator to get wrong here either. A statement is where the ambiguity
     reaches too -- a body holds `import pkg$` and the declaration after it on
     the same terms package scope does -- so the requirement has to hold at
     both levels to close it at either. *)
  | decl=header_decl SEMICOLON {
      terminated_statement ~loc:$loc (Nodes.Stat.Decl decl)
    }
  | decl=simple_decl SEMICOLON {
      statement
        ~ends_in_brace:(decl_ends_in_brace decl)
        ~ends_at:$endpos ~loc:$loc
        ~continued:(decl_continues_past_trailing decl)
        (Nodes.Stat.Decl decl)
    }
  | decl=simple_decl_braced {
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(decl_continues_past_trailing decl)
        (Nodes.Stat.Decl decl)
    }
  | call=verb_call SEMICOLON {
      let call = call None in
      statement
        ~ends_in_brace:(verb_call_ends_in_brace call)
        ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.VerbCall call)
    }
  | call=verb_call abort_handle=abort_handle SEMICOLON {
      let call = call (Some abort_handle) in
      statement
        ~ends_in_brace:(verb_call_ends_in_brace call)
        ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.VerbCall call)
    }
  | call=braced_verb_call {
      let call = call None in
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.VerbCall call)
    }
  | call=verb_call abort_handle=abort_handle_braced {
      let call = call (Some abort_handle) in
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.VerbCall call)
    }
  (* Closed by its own trailing argument, so it takes no terminator and admits
     no abort handler -- nothing may continue the call past that brace. *)
  | call=block_call {
      let call = call None in
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.VerbCall call)
    }
  | SPAWN call=verb_call SEMICOLON {
      let call = call None in
      statement
        ~ends_in_brace:(verb_call_ends_in_brace call)
        ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Spawn call)
    }
  | SPAWN call=verb_call abort_handle=abort_handle SEMICOLON {
      let call = call (Some abort_handle) in
      statement
        ~ends_in_brace:(verb_call_ends_in_brace call)
        ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Spawn call)
    }
  | SPAWN call=braced_verb_call {
      let call = call None in
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Spawn call)
    }
  | SPAWN call=verb_call abort_handle=abort_handle_braced {
      let call = call (Some abort_handle) in
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Spawn call)
    }
  (* A marked call whose value is dropped: evaluated at compile time all the
     same, so a call that cannot be evaluated is still an error. *)
  | COMPTIME call=verb_call SEMICOLON {
      let call = call None in
      statement
        ~ends_in_brace:(verb_call_ends_in_brace call)
        ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Comptime call)
    }
  | COMPTIME call=verb_call abort_handle=abort_handle SEMICOLON {
      let call = call (Some abort_handle) in
      statement
        ~ends_in_brace:(verb_call_ends_in_brace call)
        ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Comptime call)
    }
  | COMPTIME call=braced_verb_call {
      let call = call None in
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Comptime call)
    }
  | COMPTIME call=verb_call abort_handle=abort_handle_braced {
      let call = call (Some abort_handle) in
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(verb_call_continues_past_trailing call)
        (Nodes.Stat.Comptime call)
    }
  | ABORT value=expr SEMICOLON {
      expr_statement ~ends_at:$endpos ~loc:$loc
        (fun value -> Nodes.Stat.Abort value) value
    }
  | ABORT value=expr_braced {
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(continues_past_trailing value)
        (Nodes.Stat.Abort value)
    }
  | RETURN value=expr SEMICOLON {
      expr_statement ~ends_at:$endpos ~loc:$loc
        (fun value -> Nodes.Stat.Ret value) value
    }
  | RETURN value=expr_braced {
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(continues_past_trailing value)
        (Nodes.Stat.Ret value)
    }
  | RESOLVE value=expr SEMICOLON {
      expr_statement ~ends_at:$endpos ~loc:$loc
        (fun value -> Nodes.Stat.Resolve value) value
    }
  | RESOLVE value=expr_braced {
      braced_statement ~ends_at:$endpos ~loc:$loc
        ~continued:(continues_past_trailing value)
        (Nodes.Stat.Resolve value)
    }

%inline param_type:
  | type_=type_expr {
      param_type $loc (Nodes.Param_type.Concrete type_)
    }
  | type_=concept {
      param_type $loc (Nodes.Param_type.Concept type_)
    }

%inline param:
  | name=lname type_=field_type {
      ({ Nodes.Param.name; type_; span = Span.of_loc $loc } : Nodes.Param.t)
    }
  | name=uname k=kind_lead {
      ({
        Nodes.Param.name;
        type_ =
          param_type $loc(k)
            (Nodes.Param_type.Concept
               (kind_concept k));
        span = Span.of_loc $loc;
      } : Nodes.Param.t)
    }

(* A declared verb's parameter: a value parameter, or an explicit type
   parameter written with a passing mode, `^T #Type` or `&T #Type`, whose
   argument names a `^` or `&` type and fills `T` with its object type
   (generics.md §3.10). *)
%inline verb_param:
  | p=param { p }
  | CARET name=uname k=kind_lead {
      ({
        Nodes.Param.name;
        type_ =
          param_type $loc
            (Nodes.Param_type.InferredType
               { name; concept = kind_concept k; mode = Nodes.Mode.Roaming });
        span = Span.of_loc $loc;
      } : Nodes.Param.t)
    }
  | AMPERSAND name=uname k=kind_lead {
      ({
        Nodes.Param.name;
        type_ =
          param_type $loc
            (Nodes.Param_type.InferredType
               { name; concept = kind_concept k; mode = Nodes.Mode.Reference });
        span = Span.of_loc $loc;
      } : Nodes.Param.t)
    }

%inline name_expr:
  | name=lname { name_expr $loc (Nodes.Name_expr.Ident name) }
  | pkg=lname DOLLAR name=lname {
      name_expr $loc (Nodes.Name_expr.Qualified { package = pkg; args = []; ident = name })
    }
  | pkg=lname args=instance_args DOLLAR name=lname {
      name_expr $loc (Nodes.Name_expr.Qualified { package = pkg; args; ident = name })
    }
  | AT pkg=lname DOLLAR name=lname {
      name_expr $loc (Nodes.Name_expr.Intrinsic { package = pkg; ident = name })
    }

(* `Synth.Dsp` and `T.Rifle`: an associated alias named after its type
   (types.md §3.4). Its uppercase member tells it from a constant or a
   function, which are lowercase. *)
name_type:
  | name=name_type_base { name }
  | owner=name_type DOT member=uname {
      name_type $loc (Nodes.Name_type.Member { owner; member })
    }

%inline name_type_base:
  | name=uname { name_type $loc (Nodes.Name_type.Ident name) }
  | pkg=lname DOLLAR name=uname {
      name_type $loc (Nodes.Name_type.Qualified { package = pkg; args = []; ident = name })
    }
  (* `clap[synth$Synth]$Instance`: a member of a package instance, after the
     instance's full name (packages.md §3.10). The `$` after the `]` tells it
     from a subscript of the value `clap`. *)
  | pkg=lname args=instance_args DOLLAR name=uname {
      name_type $loc (Nodes.Name_type.Qualified { package = pkg; args; ident = name })
    }
  | AT pkg=lname DOLLAR name=uname {
      name_type $loc (Nodes.Name_type.Intrinsic { package = pkg; ident = name })
    }

(* The arguments of an instance's full name: a type name with its own such
   arguments, a compile-time integer, or a number parameter, all an import's
   arguments may be (packages.md §3.10). *)
%inline instance_args:
  | LBRACKET args=separated_nonempty_list(COMMA, instance_arg) RBRACKET { args }

instance_arg:
  | name=name_type args=loption(instance_args) {
      ({ Nodes.Name_type.arg = Nodes.Name_type.Arg_type (name, args); arg_span = Span.of_loc $loc }
        : Nodes.Name_type.instance_arg)
    }
  | number=INT {
      ({ Nodes.Name_type.arg = Nodes.Name_type.Arg_number number; arg_span = Span.of_loc $loc }
        : Nodes.Name_type.instance_arg)
    }
  | name=lname {
      ({ Nodes.Name_type.arg = Nodes.Name_type.Arg_number_ref name; arg_span = Span.of_loc $loc }
        : Nodes.Name_type.instance_arg)
    }
