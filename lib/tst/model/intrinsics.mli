(* The interface of [Intrinsics] (lib/tst/model/intrinsics.ml): the values the other modules of
   the compiler use. Each is described where intrinsics.ml defines it. *)

module S = Signature
module I = Intrinsic

type type_info = {
  prim : I.prim;
  namespace : string;
  name : string;
  params : Ty.kind list;
  of_kinds : Ty.kind_expr list;
  reference : bool;
  capability : bool;
}

val types : type_info list
val find_type : string -> string -> type_info option
val type_info : I.prim -> type_info
val prim : ?args:Ty.arg list -> Intrinsic.prim -> Ty.t
val runtime : Intrinsic.prim -> Ty.t
val filesystem : Ty.t
val pool : Ty.t -> Ty.t -> Ty.t -> Ty.t
val values : (string * string * Ty.t) list
val find_value : string -> string -> Ty.t option
val param : ?binds:Ty.param -> string -> Ty.t -> S.param
val mark_params : Ty.param list -> S.param list -> S.param list

val verb :
  ?generics:Ty.param list ->
  ?abort:Ty.t option ->
  ?is_mut:bool ->
  namespace:string ->
  kind:S.kind ->
  name:string ->
  row:I.t ->
  S.param list ->
  Ty.t ->
  S.t

val integers : I.prim list
val floats : I.prim list
val scalars : I.prim list
val name_of : I.prim -> string
val concept : I.prim -> Ty.concept
val operator_token : Sst.Nodes.Operator.node -> string
val negate_signature : S.t

(* `~` over `@primitives$Bool` (operators.md §2.2), lowered as `@operators$not`. *)
val flip_bool : S.t
val negated_digits : string -> string
val compared_concepts : Ty.concept list
val equal_signatures : (Ty.concept * S.t) list
val canonical_digits : string -> string
val conversions : (I.prim * string option * I.prim) list
val constructors : ((string * string) * S.t) list
val subscripts : S.t list
val pool_methods : (string * S.t) list
val methods : (string * S.t) list
val row : S.t -> Intrinsic.t option
val supplied_count : S.t -> int
val pool_start_hidden : S.t -> int option
val publish_function : S.t
val worker : string * I.control * S.param list -> (string * string) * S.t
val is_fill : S.t -> bool
val is_worker : S.t -> bool
val functions : ((string * string) * S.t) list
val find_functions : string -> string -> S.t list
val namespaces : string list
val concept_names : string list
val every_verb : S.t list
val signature_text : S.t -> string
val signatures : string -> S.t list
val signature : ?where:(S.t -> bool) -> I.lowering -> S.t

type entry_kind = Type_entry | Value_entry | Function_entry | Method_entry
type entry = { namespace : string; name : string; kind : entry_kind; signatures : S.t list }

val spelling_of : entry -> string
val entries : entry list
val find_entries : string -> entry list
val named_constructors : string -> string -> (string * S.t list) list
val last_param : int
