(* The interface of [Entries] (lib/tst/model/entries.ml): the values the other modules of
   the compiler use. Each is described where entries.ml defines it. *)

module T = Nodes

val noun : T.Part.t -> string

val rows :
  T.Expr.t ->
  (T.Part.t list * (T.Part.t * T.Expr.t) list list * (T.Expr.t list list -> T.Expr.t)) option

type concept = Ty.literal

val concept : Ty.t -> concept option
val entry_types : Ty.t -> (Part.t * Ty.t) list
val count : Ty.t -> Ty.number option
val ty : Part.t -> Ty.t -> Ty.t option
val map_ty : Part.t -> (Ty.t -> Ty.t) -> Ty.t -> Ty.t
val replace_ty : Part.t list -> Ty.t -> Ty.t -> Ty.t
val parts : Ty.t -> Part.t list
val entries : T.Expr.t -> (T.Part.t * T.Expr.t) list
val entry_rows : T.Expr.t -> T.Expr.t list list
val typed : T.Expr.t -> (Part.t * Ty.t * T.Expr.t) list

val fold_map :
  (T.Part.t -> T.Expr.t -> 'a list * T.Expr.t) -> T.Expr.t -> ('a list * T.Expr.t) option

val map_opt : (T.Part.t -> T.Expr.t -> T.Expr.t option) -> T.Expr.t -> T.Expr.t option
val array : T.Expr.t -> T.Expr.t list -> T.Expr.t
val map : T.Part.t -> (T.Expr.t -> T.Expr.t) -> T.Expr.t -> T.Expr.t option
val map_literal : (T.Expr.t * T.Expr.t) list -> T.Expr.grouping -> T.Expr.node
val grouping : T.Expr.t -> T.Expr.grouping
val regrouped : T.Expr.t -> T.Expr.grouping -> T.Expr.t
val pairs : T.Expr.t -> (T.Expr.t * T.Expr.t) list
