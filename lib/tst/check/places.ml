(* Pass 5: the places a verb writes (effects.md §4.1) -- the binding a
   place is reached through, and whether a verb may write it -- and the
   subject a `!` call writes. *)

open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Overloads
open Handlers

(* The binding a place is reached through. A field, an element or a case
   payload of a read-only binding is read-only too (effects.md §4.1). A `!`
   call may name a case read as its subject, but an assignment may not write
   a case read, so only [~cases] follows a case read. *)
let rec place_root ?(cases = false) (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> `Local l
  | T.Expr.Var (T.Name_ref.Global _) -> `Global
  | T.Expr.Field { target; _ } | T.Expr.Subscript { target; _ } -> place_root ~cases target
  | T.Expr.Case_read { target; _ } when cases -> place_root ~cases target
  | T.Expr.Invalid -> `Invalid
  (* Default: any other node, a new one included, is not a place. *)
  | _ -> `Not_place

(* effects.md §4.1: a verb writes a place by assigning to it or by making it
   the subject of a `!` call, and a read-only binding admits neither. The
   read-only bindings are every parameter other than `this`, and `this` in a
   method without `mut`. [bang] is true when the write is a `!` call. *)
let check_writable env ctx (e : T.Expr.t) ~bang =
  let say plain because =
    error env e.T.Expr.span
      (if bang then "a `!` call writes its subject, and " ^ because else plain)
  in
  match place_root ~cases:bang e with
  | `Invalid | `Not_place -> ()
  | `Global ->
      say "a package constant is immutable: package scope holds no mutable state"
        "a package constant is immutable"
  | `Local l -> (
      let name = quote l.T.Local.name in
      match find_local ctx l.T.Local.name with
      | Some { role = Parameter; _ } ->
          say
            (Printf.sprintf "%s is a parameter, and a parameter is read-only" name)
            (Printf.sprintf "%s is a parameter, which is read-only" name)
      | Some { role = Block_binder; _ } ->
          say
            (Printf.sprintf "%s is a block's binder, and a binder is read-only" name)
            (Printf.sprintf "%s is a block's binder, which is read-only" name)
      | Some { role = This; _ } when not ctx.is_mut ->
          say "a method that is not `mut` may not write through `this`"
            "`this` is read-only in a method that is not `mut`"
      | _ -> ())

(* A `!` call runs a `mut` method, which writes its subject: the call is a
   write, exactly as an assignment is (effects.md §4.1). A temporary is no
   binding, so writing one is always legal. *)
let write_subject env ctx (subject : actual) =
  match subject.arg with
  | Pending.Value e -> check_writable env ctx e ~bang:true
  | Pending.Deferred_block _ -> ()
