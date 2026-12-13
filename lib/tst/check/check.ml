(* Pass 5 (docs/design/semantics.md §3): every verb body, subscript value,
   field-constructor default, constant and enum-map entry, typed against the
   signatures pass 4 settled.

   Typing is bottom-up (sem-D6): an expression's type comes from its parts, and
   the only place a destination type matters is a coercion site, where the
   destination is the parameter of the candidate being tried. So a call types
   its arguments first and then resolves its overloads in the three phases of
   functions.md §5.

   A generic verb's body is checked once per instantiation (sem-D12). Resolving a
   call to a generic verb records the instance; [Program] checks each instance
   once, with its parameters replaced by the arguments it was called with, and
   checking an instance may request more instances.

   The recursive walk is split into one module per kind of construct, listed
   here with each module before the modules that read it:

   - [Arguments], [Handlers], [Call_sites], [Places], [Verb_context],
     [Declarations] and [Constants]: what the walk shares across kinds of
     construct, [Call_sites] among them, the one resolution every form of
     call goes through;
   - [Name_values], [Literals], [Members] and [Subscripts];
   - [Function_calls], [Method_calls], [Constructor_calls] and
     [Operator_calls], with [Calls] sending a verb call to one of them;
   - [Matches] and [Lambdas];
   - [Expressions], which sends an expression to the module that types it,
     and [Statements].

   A module earlier in the list types a subexpression or a nested block
   through [Walk], since [Expressions] and [Statements] come last. [Walk]
   calls the two functions the context carries ([Context.walk]): this
   module builds that record, and every entry point below that starts a body
   hands it to the body's first context. [Program], which runs the walk over
   every body of the build, starts each body through this module. The
   modules the walk reads but that are not part of it sit beside it:
   [Context], [Instances], [Overloads], [Termination], [Coverage] and
   [Supplied]. *)

let walk = { Context.expr = Expressions.expr; block_in = Statements.block_in }
let expr = Expressions.expr
let block_in = Statements.block_in
let verb_context env = Verb_context.verb_context ~walk env
let package_context env = Constants.package_context ~walk env
let constant_type env = Constants.constant_type ~walk env
let constant_value env = Constants.value ~walk env
let subscript_key = Subscripts.subscript_key
let subscript_result env = Subscripts.subscript_result ~walk env
let subscript_body env = Subscripts.subscript_body ~walk env
