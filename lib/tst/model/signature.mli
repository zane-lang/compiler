(* The interface of [Signature] (lib/tst/model/signature.ml): the values the other modules of
   the compiler use. Each is described where signature.ml defines it. *)

type owner = Declared of int | Intrinsic of Intrinsic.t
type home = Package of string | Namespace of string

type kind =
  | Function
  | Method
  | Operator
  | Flip
  (* [associated]: for an associated function (types.md §3.4), the type it
     is declared on, which it need not return. *)
  | Constructor of { implicit : bool; member : string option; fields : bool; associated : Ty.t option }
  | Subscript
  | Associated_constant of { member : string; associated : Ty.t }
  (* `alias K.Member = Right;`, seen only by requirement matching: [ret] is
     the exact type, or [Ty.Error] when [satisfying] names a kind. *)
  | Associated_alias of { member : string; associated : Ty.t; satisfying : Ty.kind_expr option }

type param = {
  name : string;
  ty : Ty.t;
  pattern : Ty.t;
  binds : Ty.param option;
  has_default : bool;
}

type t = {
  owner : owner;
  name : string;
  home : home;
  kind : kind;
  generics : Ty.param list;
  params : param list;
  ret : Ty.t;
  abort : Ty.t option;
  is_mut : bool;
}

val marking :
  ?binds:Ty.param -> ?has_default:bool -> marked:Ty.param list -> string -> Ty.t -> param

val param : ?binds:Ty.param -> ?has_default:bool -> string -> Ty.t -> param
val marks : param -> bool
val home_to_string : home -> string
val is_method : t -> bool
val takes_any_subject : t -> bool
val belongs_to : t -> Ty.t
val is_implicit : t -> bool
val explicit_text : param -> Ty.param -> string
val to_string : t -> string
val block_params : t -> int list
