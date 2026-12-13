(* The interface of [States] (lib/tst/analyses/states.ml): the values the other modules of
   the compiler use. Each is described where states.ml defines it. *)

module T = Nodes
module S = Signature

type state = Settled | Roaming | Borrowed | Contingent | Fresh
type t = { bindings : Bindings.t; projections : (int, int * T.Expr.t) Hashtbl.t }

val fixed : state -> state
val state : ?inside:(int * state) list -> t -> T.Expr.t -> state
val described : t -> T.Expr.t -> state * T.Expr.node
val field_path : T.Expr.t -> (Nodes.Local.t * string list) option
val of_program : T.Program.t -> t
