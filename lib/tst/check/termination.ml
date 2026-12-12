module T = Nodes

(* Whether a run of statements ends on every path: some statement in it
   leaves for good. A call never counts -- a signature does not record which
   calls exit their caller -- and neither does a `match`, whose arms `return`
   to the `match` rather than out of the verb. *)
let ends ~resolve (stats : T.Stat.t list) =
  List.exists
    (fun (s : T.Stat.t) ->
      match s.T.Stat.node with
      | T.Stat.Return _ | T.Stat.Abort _ -> true
      | T.Stat.Resolve _ -> resolve
      | T.Stat.Expr _ | T.Stat.Spawn _ | T.Stat.Let _ | T.Stat.Assign _ -> false)
    stats
