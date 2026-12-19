(* Every node of the parsed tree, with the source text its span covers.

   The span-side counterpart of [To_tree_graph]: that one renders the tree's
   structure, this one renders where each node was written. Both are stage
   adapters -- they pattern-match on this stage's nodes and hand the result to
   a shared renderer, [Tree_graph] there and [Source.Span_text] here.

   One line per node: its variant label, indented by depth, and the text
   between its span's two positions. A span that covers the wrong tokens then
   shows the wrong text, which is the whole point -- the five span bugs found
   in review on #86,
   and the two after them, were all invisible to a suite that only checks whether
   a file parses. `tests/parser/golden/` checks the output on every run, so a
   grammar change that moves a span shows the move as a diff.

   [render] makes the printer, and every function below is handed it with the
   depth of the lines it writes, so no state outlives a call. *)

(* Where a line goes: the printer [render] made, and how deep the line is.
   Every function below takes a [cursor] and hands a [deeper] one to the parts
   of its node. *)
type cursor = { printer : Source.Span_text.t; depth : int }

let deeper d = { d with depth = d.depth + 1 }
let line d kind span = Source.Span_text.line d.printer d.depth kind span

open Nodes

let name d label (n : Name.t) = line d (label ^ " " ^ n.Name.text) n.Name.span
let opt d f = function None -> () | Some x -> f d x
let each d f xs = List.iter (f d) xs

let rec name_type d (x : Name_type.t) =
  line d "name_type" x.Name_type.span;
  match x.Name_type.node with
  | Name_type.Ident n -> name (deeper d) "ident" n
  | Name_type.Qualified { package; args; ident } ->
      name (deeper d) "package" package;
      each (deeper d) instance_arg args;
      name (deeper d) "ident" ident
  | Name_type.Intrinsic { package; ident } ->
      name (deeper d) "package" package;
      name (deeper d) "ident" ident
  | Name_type.Member { owner; member } ->
      name_type (deeper d) owner;
      name (deeper d) "member" member

(* An argument of an instance's full name (packages.md §3.10). *)
and instance_arg d (a : Name_type.instance_arg) =
  line d "instance_arg" a.Name_type.arg_span;
  match a.Name_type.arg with
  | Name_type.Arg_type (t, args) ->
      name_type (deeper d) t;
      each (deeper d) instance_arg args
  | Name_type.Arg_number n -> line (deeper d) ("number " ^ n) a.Name_type.arg_span
  | Name_type.Arg_number_ref n -> name (deeper d) "number_ref" n


let rec kind d (x : Kind.t) =
  match x.Kind.node with
  | Kind.Value -> line d "kind Type" x.Kind.span
  | Kind.Reference -> line d "kind #Type" x.Kind.span
  | Kind.Named n ->
      line d "kind Named" x.Kind.span;
      name_type (deeper d) n
  | Kind.And (l, r) ->
      line d "kind and" x.Kind.span;
      kind (deeper d) l;
      kind (deeper d) r
  | Kind.Or (l, r) ->
      line d "kind or" x.Kind.span;
      kind (deeper d) l;
      kind (deeper d) r

let concept d (x : Concept.t) =
  match x.Concept.node with
  | Concept.Kind { Kind.node = Kind.Value; _ } -> line d "concept Type" x.Concept.span
  | Concept.Kind k ->
      line d "concept Kind" x.Concept.span;
      kind (deeper d) k
  | Concept.Named n ->
      line d "concept Named" x.Concept.span;
      name_type (deeper d) n

let name_expr d (x : Name_expr.t) =
  line d "name_expr" x.Name_expr.span;
  match x.Name_expr.node with
  | Name_expr.Ident n -> name (deeper d) "ident" n
  | Name_expr.Qualified { package; args; ident } ->
      name (deeper d) "package" package;
      each (deeper d) instance_arg args;
      name (deeper d) "ident" ident
  | Name_expr.Intrinsic { package; ident } ->
      name (deeper d) "package" package;
      name (deeper d) "ident" ident

let operator d (x : Operator.t) = line d "operator" x.Operator.span

let import_member d (x : Import_member.t) =
  line d ("import_member " ^ x.Import_member.name) x.Import_member.span

let import d (x : Import.t) =
  line d "import" x.Import.span;
  let path library package =
    opt (deeper d) (fun d l -> name d "library" l) library;
    name (deeper d) "package" package
  in
  match x.Import.node with
  | Import.Package { library; package; alias } ->
      path library package;
      opt (deeper d) (fun d a -> name d "alias" a) alias
  | Import.Member { library; package; member; alias } ->
      path library package;
      import_member (deeper d) member;
      opt (deeper d) import_member alias
  | Import.Members { library; package; members } ->
      path library package;
      each (deeper d) import_member members
  | Import.All { library; package; hidden } ->
      path library package;
      each (deeper d) (fun d (m : Import_member.t) -> line d ("hide " ^ m.Import_member.name) m.Import_member.span) hidden

let generic_param d (x : Generic_param.t) =
  line d "generic_param" x.Generic_param.span;
  name (deeper d) "name" x.Generic_param.name;
  concept (deeper d) x.Generic_param.type_

let rec type_expr d (x : Type_expr.t) =
  line d "type_expr" x.Type_expr.span;
  let d = deeper d in
  match x.Type_expr.node with
  | Type_expr.Path { name = n; generics } ->
      name_type d n;
      each d generic_arg generics
  | Type_expr.Reference t | Type_expr.Roaming t -> type_expr d t
  | Type_expr.Verb v -> verb_type d v

and verb_type d (x : Verb_type.t) =
  line d "verb_type" x.Verb_type.span;
  let d = deeper d in
  match x.Verb_type.node with
  | Verb_type.Func { params; ret_type } ->
      each d param_type params;
      ret_type_ d ret_type
  | Verb_type.Meth { this_type; params; ret_type; _ } ->
      type_expr d this_type;
      each d param_type params;
      ret_type_ d ret_type

and ret_type_ d (x : Ret_type.t) =
  line d "ret_type" x.Ret_type.span;
  let d = deeper d in
  match x.Ret_type.node with
  | Ret_type.Safe t -> type_expr d t
  | Ret_type.Abort { ok; abort } ->
      type_expr d ok;
      type_expr d abort
  | Ret_type.Introduced { name = n; concept = c; _ } ->
      name d "name" n;
      concept d c

and generic_arg d (x : Generic_arg.t) =
  line d "generic_arg" x.Generic_arg.span;
  let d = deeper d in
  match x.Generic_arg.node with
  | Generic_arg.Type t -> type_expr d t
  | Generic_arg.Number _ -> ()
  | Generic_arg.NumberRef n -> name d "number_ref" n
  | Generic_arg.Inferred p -> param d p
  | Generic_arg.Moded t -> param_type d t

and param_type d (x : Param_type.t) =
  line d "param_type" x.Param_type.span;
  let d = deeper d in
  match x.Param_type.node with
  | Param_type.Concrete t -> type_expr d t
  | Param_type.Concept c -> concept d c
  | Param_type.InferredType { name = n; concept = c; _ } ->
      name d "name" n;
      concept d c

and param d (x : Param.t) =
  line d "param" x.Param.span;
  name (deeper d) "name" x.Param.name;
  param_type (deeper d) x.Param.type_

and constructor_field d (x : Constructor_field.t) =
  line d "constructor_field" x.Constructor_field.span;
  let d = deeper d in
  name d "name" x.Constructor_field.name;
  param_type d x.Constructor_field.type_;
  opt d expr x.Constructor_field.default

and constructor_params d (x : Constructor_params.t) =
  line d "constructor_params" x.Constructor_params.span;
  let d = deeper d in
  match x.Constructor_params.node with
  | Constructor_params.Positional ps -> each d param ps
  | Constructor_params.Fields fs -> each d constructor_field fs

and constructor_name d (x : Constructor_name.t) =
  line d "constructor_name" x.Constructor_name.span;
  name_type (deeper d) x.Constructor_name.type_;
  opt (deeper d) (fun d m -> name d "member" m) x.Constructor_name.member

and field_arg d (x : Field_arg.t) =
  line d "field_arg" x.Field_arg.span;
  name (deeper d) "name" x.Field_arg.name;
  opt (deeper d) expr x.Field_arg.value

and call_arg d (x : Call_arg.t) =
  line d "call_arg" x.Call_arg.span;
  let d = deeper d in
  match x.Call_arg.node with
  | Call_arg.Value v -> expr d v
  | Call_arg.Block stats -> each d statement stats

and constructor_args d (x : Constructor_args.t) =
  line d "constructor_args" x.Constructor_args.span;
  let d = deeper d in
  match x.Constructor_args.node with
  | Constructor_args.Positional args -> each d call_arg args
  | Constructor_args.Fields fs -> each d field_arg fs

and abort_handle d (x : Abort_handle.t) =
  line d "abort_handle" x.Abort_handle.span;
  let d = deeper d in
  match x.Abort_handle.node with
  | Abort_handle.Shorthand e -> expr d e
  | Abort_handle.Longhand { binder; body = b } ->
      name d "binder" binder;
      body d b

and verb_call d (x : Verb_call.t) =
  line d "verb_call" x.Verb_call.span;
  let d = deeper d in
  match x.Verb_call.node with
  | Verb_call.Func { callee; args; abort_handle = h; _ } ->
      expr d callee;
      each d call_arg args;
      opt d abort_handle h
  | Verb_call.Meth { callee; this; args; abort_handle = h; _ } ->
      expr d callee;
      expr d this;
      each d call_arg args;
      opt d abort_handle h
  | Verb_call.Constructor { name = n; args; abort_handle = h; _ } ->
      constructor_name d n;
      constructor_args d args;
      opt d abort_handle h
  | Verb_call.Op { op; left; right; abort_handle = h } ->
      operator d op;
      expr d left;
      expr d right;
      opt d abort_handle h
  | Verb_call.Flip { value; abort_handle = h } ->
      expr d value;
      opt d abort_handle h

and match_pattern d (x : Match_pattern.t) =
  line d "match_pattern" x.Match_pattern.span;
  opt (deeper d) (fun d n -> name d "binder" n) x.Match_pattern.binder;
  List.iter (name (deeper d) "case") x.Match_pattern.cases

and match_arm d (x : Match_arm.t) =
  line d "match_arm" x.Match_arm.span;
  each (deeper d) match_pattern x.Match_arm.patterns;
  body (deeper d) x.Match_arm.body

and match_expr d (x : Match_expr.t) =
  line d "match_expr" x.Match_expr.span;
  let d = deeper d in
  each d expr x.Match_expr.scrutinees;
  each d match_arm x.Match_expr.arms;
  opt d abort_handle x.Match_expr.abort_handle

and func_lambda d (x : Func_lambda.t) =
  line d "func_lambda" x.Func_lambda.span;
  let d = deeper d in
  each d param x.Func_lambda.params;
  ret_type_ d x.Func_lambda.ret_type;
  body d x.Func_lambda.body

and meth_lambda d (x : Meth_lambda.t) =
  line d "meth_lambda" x.Meth_lambda.span;
  let d = deeper d in
  type_expr d x.Meth_lambda.this_type;
  each d param x.Meth_lambda.params;
  ret_type_ d x.Meth_lambda.ret_type;
  body d x.Meth_lambda.body

and expr d (x : Expr.t) =
  line d "expr" x.Expr.span;
  let d = deeper d in
  match x.Expr.node with
  | Expr.IntLit _ | Expr.DecimalLit _ | Expr.StrLit _ | Expr.BoolLit _ -> ()
  | Expr.CollectionLit items -> each d expr items
  | Expr.NameExpr n -> name_expr d n
  | Expr.TypeMember { type_; member } ->
      name_type d type_;
      name d "member" member
  | Expr.TypeValue t -> type_expr d t
  | Expr.DotAccess { target; field; abort_handle = h } ->
      expr d target;
      name d "field" field;
      opt d abort_handle h
  | Expr.Subscript { target; args } ->
      expr d target;
      each d expr args
  | Expr.Parenthized v -> expr d v
  | Expr.Init fs -> each d field_arg fs
  | Expr.MapLit entries ->
      List.iter
        (fun (k, v) ->
          expr d k;
          expr d v)
        entries
  | Expr.Spawn c | Expr.Comptime c | Expr.VerbCall c -> verb_call d c
  | Expr.Match m -> match_expr d m
  | Expr.FuncLambda l -> func_lambda d l
  | Expr.MethLambda l -> meth_lambda d l

and body d (x : Body.t) =
  line d "body" x.Body.span;
  let d = deeper d in
  match x.Body.node with
  | Body.Shorthand e -> expr d e
  | Body.Longhand stats -> each d statement stats
  | Body.Foreign symbol -> name d "symbol" symbol
  | Body.Required -> ()

and statement d (x : Statement.t) =
  line d "statement" x.Statement.span;
  stat (deeper d) x.Statement.stat

and stat d (x : Stat.t) =
  line d "stat" x.Stat.span;
  let d = deeper d in
  match x.Stat.node with
  | Stat.VerbCall c | Stat.Spawn c | Stat.Comptime c -> verb_call d c
  | Stat.Decl dl -> decl d dl
  | Stat.Assign { target; value } ->
      expr d target;
      expr d value
  | Stat.Abort e | Stat.Ret e | Stat.Resolve e -> expr d e
  | Stat.Binder n -> name d "block_binder" n

and mould d (x : Mould.t) =
  line d "mould" x.Mould.span;
  let d = deeper d in
  match x.Mould.node with
  | Mould.Struct fs | Mould.Variant fs -> each d body_field fs
  | Mould.Enum members -> List.iter (name d "member") members
  | Mould.Handle entries | Mould.Extern entries ->
      List.iter
        (fun (key, value) ->
          name d "entry" key;
          name d "value" value)
        entries

and body_field d (x : Body_field.t) =
  line d "body_field" x.Body_field.span;
  name (deeper d) "name" x.Body_field.name;
  type_expr (deeper d) x.Body_field.type_

and moulded d (x : Moulded.t) =
  line d "moulded" x.Moulded.span;
  mould (deeper d) x.Moulded.mould;
  line (deeper d) "type_axis" x.Moulded.axis.Type_axis.span

and type_or_moulded d (x : Type_or_moulded.t) =
  line d "type_or_moulded" x.Type_or_moulded.span;
  let d = deeper d in
  match x.Type_or_moulded.node with
  | Type_or_moulded.Raw t -> type_expr d t
  | Type_or_moulded.Moulded m -> moulded d m

and verb_decl d (x : Verb_decl.t) =
  line d "verb_decl" x.Verb_decl.span;
  let d = deeper d in
  match x.Verb_decl.node with
  | Verb_decl.Func { name = n; params; ret_type; body = b } ->
      name d "name" n;
      each d param params;
      ret_type_ d ret_type;
      body d b
  | Verb_decl.Meth { name = n; this_type; this_introduces; params; ret_type; body = b; _ } ->
      name d "name" n;
      type_expr d this_type;
      (match this_introduces with
      | None -> ()
      | Some { Concept.node = Concept.Kind { Kind.node = Kind.Value; _ }; _ } ->
          line d "this_introduces" this_type.Type_expr.span
      | Some c ->
          line d "this_introduces" this_type.Type_expr.span;
          concept (deeper d) c);
      each d param params;
      ret_type_ d ret_type;
      body d b
  | Verb_decl.Op { op; params; ret_type; body = b } ->
      operator d op;
      each d param params;
      ret_type_ d ret_type;
      body d b
  | Verb_decl.Constructor { type_; member; params; body = b; _ } ->
      type_expr d type_;
      opt d (fun d m -> name d "member" m) member;
      constructor_params d params;
      body d b
  | Verb_decl.Subscript { this_type; params; value } ->
      type_expr d this_type;
      each d param params;
      expr d value
  | Verb_decl.Flip { params; ret_type; body = b } ->
      each d param params;
      ret_type_ d ret_type;
      body d b

and decl d (x : Decl.t) =
  line d "decl" x.Decl.span;
  let d = deeper d in
  match x.Decl.node with
  | Decl.Package { name = n; params } ->
      name d "name" n;
      each d generic_param params
  | Decl.Import { import = i; args } ->
      import d i;
      each d generic_arg args
  | Decl.Var { name = n; type_; value } ->
      name d "name" n;
      type_expr d type_;
      expr d value
  | Decl.VarShorthand { name = n; roaming; constructor; args; _ } ->
      name d "name" n;
      opt d (fun d span -> line d "roaming" span) roaming;
      constructor_name d constructor;
      constructor_args d args
  | Decl.AssociatedVar { owner; name = n; constructor; args } ->
      type_expr d owner;
      name d "name" n;
      constructor_name d constructor;
      constructor_args d args
  | Decl.AssociatedRequirement { owner; name = n; type_ } ->
      type_expr d owner;
      name d "name" n;
      type_expr d type_
  | Decl.AssociatedAlias { owner; name = n; value } -> (
      name d "owner" owner;
      name d "name" n;
      match value with Alias_value.Type t -> type_expr d t | Alias_value.Kind k -> kind d k)
  | Decl.Type { name = n; params; value } | Decl.Alias { name = n; params; value } ->
      name d "name" n;
      each d generic_param params;
      type_or_moulded d value
  | Decl.Kind { name = n; value } ->
      name d "name" n;
      kind d value
  | Decl.EnumMap { enum; property; type_; entries } ->
      type_expr d enum;
      name d "property" property;
      type_expr d type_;
      List.iter
        (fun (member, value) ->
          name d "entry" member;
          expr d value)
        entries
  | Decl.Verb v -> verb_decl d v
  | Decl.ExportedVar { name = n; type_; value; symbol } ->
      name d "name" n;
      type_expr d type_;
      expr d value;
      name d "symbol" symbol
  | Decl.ExportLine { library; package; args } ->
      opt d (fun d l -> name d "library" l) library;
      name d "package" package;
      each d generic_arg args

(* [source] is the text the spans index into, which is the text that was
   parsed. Handing it in rather than re-reading the file keeps this honest for
   a caller that parsed standard input. *)
let render ~source (package : Package.t) =
  let d = { printer = Source.Span_text.create source; depth = 0 } in
  line d "package" package.Package.span;
  each (deeper d) decl package.Package.decls;
  Source.Span_text.contents d.printer
