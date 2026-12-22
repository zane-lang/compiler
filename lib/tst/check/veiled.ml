(* The uses of a veiled value that generics.md §3.8 forbids, each reported
   where a generic body writes it. A veiled value is one whose type is a type
   parameter, [Ty.Veiled] in the check a generic body gets where it is
   declared (docs/design/semantics.md sem-D12). *)

module Cite = Diagnostic.Cite

open Env

(* `x.value`, read or written, and `x.colorName`, an enum map read. *)
let member env span field (p : Ty.param) =
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8" ] @@ Printf.sprintf
       "this reaches %s of a veiled value, whose type is the type parameter %s; a generic body \
        reaches such a value only through the methods, functions, operators and constructors \
        the kind of its type requires, never a field or an enum map"
       (quote field) (quote p.Ty.name))

(* `T.red`: an enum member, or a constant the kind of the parameter does
   not require, named through the parameter. *)
let type_member env span member (p : Ty.param) =
  (* A kind that failed to resolve was reported at its declaration. *)
  if not (Ty.has_error_kind p.Ty.of_kind) then
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8"; "3.11" ] @@ Printf.sprintf
       "`%s.%s` names a member through the type parameter %s, whose kind requires no associated \
        constant %s; a generic body reads only the constants the kind of a parameter requires, \
        never an enum member, and `%s.%s(...)` would call a named constructor of the type that \
        fills it"
       p.Ty.name member (quote p.Ty.name) (quote member) p.Ty.name member)

(* `match (x) { ... }`. *)
let scrutinee env span (p : Ty.param) =
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8" ] @@ Printf.sprintf
       "a match dispatches on a variant or an enum, and this is a veiled value, whose type is the \
        type parameter %s; a generic body never depends on the mould of the type that fills it"
       (quote p.Ty.name))

(* `x[i]`: no kind requires a subscript (generics.md §3.11). *)
let subscript env span (p : Ty.param) =
  (* A kind that failed to resolve was reported at its declaration. *)
  if not (Ty.has_error_kind p.Ty.of_kind) then
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8"; "3.11" ] @@ Printf.sprintf
       "this subscripts a veiled value, whose type is the type parameter %s; no kind requires a \
        subscript, so a generic body subscripts no such value"
       (quote p.Ty.name))

(* `x(1)`. *)
let call env span (p : Ty.param) =
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8" ] @@ Printf.sprintf
       "this calls a veiled value, whose type is the type parameter %s, as a function value; a \
        generic body calls methods, functions, operators and constructors on such a value, never \
        the value itself"
       (quote p.Ty.name))

(* `T(...)` or `T.name(...)` on a type parameter, where the kind of the
   parameter requires no such constructor. *)
let unrequired_constructor env span (p : Ty.param) member =
  (* A kind that failed to resolve was reported at its declaration. *)
  if not (Ty.has_error_kind p.Ty.of_kind) then
  let written = p.Ty.name ^ Option.fold ~none:"" ~some:(fun m -> "." ^ m) member in
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8"; "3.11" ] @@ Printf.sprintf
       "this calls %s on the type parameter %s, and its kind %s requires no such constructor; a \
        generic body builds a value of a type parameter only through a constructor the kind of \
        the parameter requires, never one the type that fills it declares"
       (quote (written ^ "(...)")) (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)))

(* `String(x)` or `String.quoted(x)` with a veiled argument, where neither the
   home package of the type built nor the kind of the argument's type gives
   such a constructor. *)
let unreached_constructor env span (p : Ty.param) called =
  (* A kind that failed to resolve was reported at its declaration. *)
  if not (Ty.has_error_kind p.Ty.of_kind) then
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8"; "3.11" ] @@ Printf.sprintf
       "this calls the constructor %s with a veiled value, whose type is the type parameter %s, and neither \
        the home package of the type it belongs to declares one nor the kind %s requires one; a generic body \
        never calls one that the package of the type that fills %s declares"
       called (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)) (quote p.Ty.name))

(* `x:level()` or `x + y` on a veiled value, where the kind of its type
   requires no such verb, and no verb generic over a type parameter takes
   it. *)
let unrequired env span ~form ~name (p : Ty.param) =
  (* A kind that failed to resolve was reported at its declaration. *)
  if not (Ty.has_error_kind p.Ty.of_kind) then
  veiled_error env span
    (Cite.spec "generics.md" [ "3.8"; "3.11" ] @@ Printf.sprintf
       "this applies the %s %s to a veiled value, whose type is the type parameter %s, and its kind \
        %s requires no %s %s; a generic body applies to such a value only what the kind of its type \
        requires, never a verb the type that fills it declares"
       form name (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)) form name)
