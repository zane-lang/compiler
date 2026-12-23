(* The interface of [Ty] (lib/tst/model/ty.ml): the values the other modules of
   the compiler use. Each is described where ty.ml defines it. *)

type kind = Type_kind | Number_kind
type type_id = { package : string; name : string }

type kind_expr =
  | Value_kind
  | Reference_kind
  | Declared_kind of type_id * kind_expr
  | And_kind of kind_expr * kind_expr
  | Or_kind of kind_expr * kind_expr
  | Error_kind

type param = { id : int; name : string; kind : kind; mutable of_kind : kind_expr; of_package : string option }

type t =
  | Named of type_id * arg list
  | Intrinsic of { namespace : string; name : string; args : arg list }
  | Reference of t
  | Roaming of t
  | Concept of concept
  | Verb of verb
  | Param of param
  | Veiled of param
  | Error

and arg = Type of t | Number of number
and number = Known of int | Number_param of param

and concept =
  | Integer_lit
  | Decimal_lit
  | Text_lit
  | Array_lit of t * number
  | Mixed_lit of t * number
  | Map_lit of t * t
  | Mixed_map_lit of t * t
  | Block of t
  | Block_arg
  | Type_value

and verb = { this_ : t option; params : t list; ret : t; abort : t option; is_mut : bool }

val either_kind : kind_expr
val equal_id : type_id
val equal_kind : kind_expr
val kinds_namespace : string
val intrinsic_kinds : (string * kind_expr) list
val intrinsic_kind : namespace:string -> string -> kind_expr option
val kind_sides : kind_expr -> bool * bool
val has_error_kind : kind_expr -> bool
val within_value : kind_expr -> bool
val within_reference : kind_expr -> bool
val kind_to_string : kind_expr -> string
val fresh_param : ?of_package:string -> Fresh.t -> name:string -> kind:kind -> of_kind:kind_expr -> param
val prim_ty : ?args:arg list -> Intrinsic.prim -> t
val prim : t -> (Intrinsic.prim * arg list) option
val is_prim : Intrinsic.prim -> t -> bool
val prim_args : Intrinsic.prim -> t -> arg list option
val unit_primitive : t
val bool_primitive : t
val i64_primitive : t
val string_primitive : t
val unknown : t -> bool

type literal = {
  types : (Part.t * t) list;
  count : number option;
  rebuild : ty:(Part.t -> t -> t) -> number:(number -> number) -> t;
}

val literal : t -> literal option
val components : t -> arg list
val children : t -> t list
val numbers : t -> number list
val map_parts : ty:(t -> t) -> number:(number -> number) -> t -> t
val map : (t -> t) -> t -> t
val exists : (t -> bool) -> t -> bool
val iter : (t -> 'a) -> t -> unit
val fold : ('a -> t -> 'a) -> 'a -> t -> 'a
val same_concept_head : concept -> concept -> bool
val zip : t -> t -> ((t * t) list * (number * number) list) option
val contains : veiled:bool -> t -> bool
val contains_error : t -> bool
val arg_contains_error : arg -> bool
val contains_failure : t -> bool
val arg_veiled : arg -> bool
val to_string : t -> string
val arg_to_string : arg -> string
val number_to_string : number -> string
val ret_to_string : t -> t option -> string

type subst = (int * arg) list

val member_of : (param -> (param * string) option) ref
val member_type : (t -> string -> t) ref
val subst : subst -> t -> t
val root_of : param -> param option
val wildcard : param list -> t -> t
val bindings : param list -> arg list -> subst
val instantiate : param list -> arg list -> t -> t
val free_params : t -> param list
val owner_args : t -> t
val reference_type : (t -> bool) ref
val size : t -> int

module Growth : sig
  type ty := t

  module Decls : Map.S with type key = type_id

  type nonrec t = (int * int) Decls.t

  val start : t
  val limit : int
  val step : ?limit:int -> t -> ty -> t option
end

val strip_mode : t -> t
val is_ref : t -> bool
val is_roaming : t -> bool
val number_equal : number -> number -> bool
val same : t -> t -> bool
val agrees : t -> t -> bool
val arg_agrees : arg -> arg -> bool
val mentions : t -> t -> bool
val held_as : dst:t -> src:t -> t
val assignable : dst:t -> src:t -> bool
val without_mut : t -> t
val is_bare_literal : t -> bool
val unify : open_:param list -> subst -> t -> t -> subst option
val unify_number : open_:param list -> subst -> number -> number -> subst option
val canonical : t list -> string
val subst_arg : subst -> arg -> arg
val wildcard_arg : param list -> arg -> arg
