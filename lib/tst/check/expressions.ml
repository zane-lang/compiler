(* Pass 5: an expression, sent to the module that types its form. [Check]
   installs [expr] as [Walk.expr]. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Name_values
open Literals
open Members
open Subscripts
open Calls
open Matches
open Lambdas

let expr env ?(flow = false) ctx (e : N.Expr.t) : T.Expr.t =
  let span = e.N.Expr.span in
  match e.N.Expr.node with
  | N.Expr.IntLit s -> mk (T.Expr.Integer_lit s) (Ty.Concept Ty.Integer_lit) span
  | N.Expr.DecimalLit s -> mk (T.Expr.Decimal_lit s) (Ty.Concept Ty.Decimal_lit) span
  | N.Expr.StrLit s -> text_literal env ctx span s
  (* Desugaring makes a foreign global only as a declaration's value, which
     [Statements.local_declaration] and package constants type before reaching here. *)
  | N.Expr.Foreign_global _ -> Diagnostic.bug ~span "a foreign variable's value outside its declaration"
  | N.Expr.BoolLit b -> mk (T.Expr.Bool_lit b) Ty.bool_primitive span
  | N.Expr.CollectionLit items -> array_literal env ctx span items
  | N.Expr.MapLit entries -> map_literal env ctx span entries
  | N.Expr.NameExpr n -> name_value env ctx n
  | N.Expr.TypeMember { type_; member } -> type_member env ctx span type_ member
  | N.Expr.TypeValue te -> (
      (* Checked where it is written, as a declared type is. A type with
         an error anywhere in it is not passed on, so neither the call nor
         an instance reports the error again: `&Missing` is not also
         reported as a reference filling a `ListRef`. *)
      let before = !(env.diagnostics) in
      let failed () = !(env.diagnostics) != before in
      match Type_decls.resolve env (type_scope ctx) te with
      | Ty.Error -> invalid span
      | _ when failed () -> invalid span
      (* A passed type fills a type parameter, as a `< >` argument does, and
         is held to the same rule (syntax.md §2.3). *)
      | t when Ty.is_roaming t ->
          error env span
            (Printf.sprintf
               "%s is a roaming owner, and `^` is written only on a local, a parameter or a \
                return type, never on a type passed as an argument"
               (quote (Ty.to_string t)));
          invalid span
      | t ->
          Type_decls.check_function_types env span t;
          if failed () then invalid span
          else mk (T.Expr.Type_arg t) (Ty.Concept Ty.Type_value) span)
  | N.Expr.DotAccess { target; field; abort_handle } -> member env ~flow ctx span target field abort_handle
  | N.Expr.Subscript { target; args } -> subscript env ctx span target args
  | N.Expr.Init fields -> init env ctx span fields
  | N.Expr.Spawn call -> spawn env ctx call
  | N.Expr.Comptime call -> comptime env ctx span call
  | N.Expr.Match m -> match_ env ~flow ctx m
  | N.Expr.VerbCall call -> fst (verb_call env ~flow ctx call)
  | N.Expr.FuncLambda l ->
      lambda env ctx span ~this_type:None ~params:l.N.Func_lambda.params ~ret_type:l.N.Func_lambda.ret_type
        ~is_mut:false ~body:l.N.Func_lambda.body
  | N.Expr.MethLambda l ->
      lambda env ctx span ~this_type:(Some l.N.Meth_lambda.this_type) ~params:l.N.Meth_lambda.params
        ~ret_type:l.N.Meth_lambda.ret_type ~is_mut:l.N.Meth_lambda.is_mut ~body:l.N.Meth_lambda.body
