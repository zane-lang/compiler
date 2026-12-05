(* The entries of an array or map literal, reached by [Nodes.Part]: an array
   literal's elements, or a map literal's keys or values. Every pass that
   steps from a literal, or from its concept type, to its entries goes
   through this module, so that one place pairs each part with the entries
   and the entry type it reaches (types.md §4.2). *)

module T = Nodes

(* An entry of [part], as a message names it. *)
let noun = function T.Part.Elements -> "element" | T.Part.Keys -> "key" | T.Part.Values -> "value"

(* The type of the entries [part] reaches in a literal of type [t], when [t]
   is an array or map concept type. *)
let ty part (t : Ty.t) =
  match (part, t) with
  | T.Part.Elements, Ty.Concept (Ty.Array_lit (e, _) | Ty.Mixed_lit (e, _)) -> Some e
  | T.Part.Keys, Ty.Concept (Ty.Map_lit (k, _)) -> Some k
  | T.Part.Values, Ty.Concept (Ty.Map_lit (_, v)) -> Some v
  | _ -> None

(* [t] with the type of the entries [part] reaches replaced by [f] of it;
   [t] itself when it has no such entries. *)
let map_ty part f (t : Ty.t) =
  match (part, t) with
  | T.Part.Elements, Ty.Concept (Ty.Array_lit (e, n)) -> Ty.Concept (Ty.Array_lit (f e, n))
  | T.Part.Elements, Ty.Concept (Ty.Mixed_lit (e, n)) -> Ty.Concept (Ty.Mixed_lit (f e, n))
  | T.Part.Keys, Ty.Concept (Ty.Map_lit (k, v)) -> Ty.Concept (Ty.Map_lit (f k, v))
  | T.Part.Values, Ty.Concept (Ty.Map_lit (k, v)) -> Ty.Concept (Ty.Map_lit (k, f v))
  | _ -> t

(* [t] with the entry type at the end of [path] replaced by [leaf]. *)
let rec replace_ty path leaf (t : Ty.t) =
  match path with [] -> leaf | part :: rest -> map_ty part (replace_ty rest leaf) t

(* The parts a literal of type [t] has entries in. *)
let parts (t : Ty.t) =
  match t with
  | Ty.Concept (Ty.Array_lit _ | Ty.Mixed_lit _) -> [ T.Part.Elements ]
  | Ty.Concept (Ty.Map_lit _) -> [ T.Part.Keys; T.Part.Values ]
  | _ -> []

(* The entries of the literal [e], each with its part and its entry type
   in the literal's type, in written order, a map entry's key before its
   value; none when [e] is not an array or map literal. An entry whose
   part the type lacks has the type [Error]. *)
let typed (e : T.Expr.t) =
  let typed part x = (part, Option.value ~default:Ty.Error (ty part e.T.Expr.ty), x) in
  match e.T.Expr.node with
  | T.Expr.Array_lit items -> List.map (typed T.Part.Elements) items
  | T.Expr.Map_lit entries -> List.concat_map (fun (k, v) -> [ typed T.Part.Keys k; typed T.Part.Values v ]) entries
  | _ -> []

(* The literal [e] with each entry [part] reaches replaced by [f] of it, or
   [None] when [e] is not a literal with such entries. The result keeps
   [e]'s type, which a caller that changes the entries' type replaces. *)
let map part f (e : T.Expr.t) =
  let node node = Some { e with T.Expr.node } in
  match (part, e.T.Expr.node) with
  | T.Part.Elements, T.Expr.Array_lit items -> node (T.Expr.Array_lit (List.map f items))
  | T.Part.Keys, T.Expr.Map_lit entries -> node (T.Expr.Map_lit (List.map (fun (k, v) -> (f k, v)) entries))
  | T.Part.Values, T.Expr.Map_lit entries -> node (T.Expr.Map_lit (List.map (fun (k, v) -> (k, f v)) entries))
  | _ -> None

(* The literal [e] rebuilt from [f part entry] for each entry, in written
   order, a map entry's key before its value, together with the lists [f]
   returns, joined in that order. A lowering pass uses this to run each
   entry once where the literal is written. [None] when [e] is not an array
   or map literal. *)
let fold_map (f : T.Part.t -> T.Expr.t -> 'a list * T.Expr.t) (e : T.Expr.t) =
  let rebuilt held node = Some (List.concat_map fst held, { e with T.Expr.node = node (List.map snd held) }) in
  match e.T.Expr.node with
  | T.Expr.Array_lit items -> rebuilt (List.map (f T.Part.Elements) items) (fun items -> T.Expr.Array_lit items)
  | T.Expr.Map_lit entries ->
      let entry (k, v) =
        let a, k = f T.Part.Keys k in
        let b, v = f T.Part.Values v in
        (a @ b, (k, v))
      in
      rebuilt (List.map entry entries) (fun entries -> T.Expr.Map_lit entries)
  | _ -> None

(* The literal [e] rebuilt from [f part entry] for each entry, or [None]
   when [e] is not an array or map literal or [f] gives [None] for an
   entry. A map entry whose key gives [None] skips its value. *)
let map_opt (f : T.Part.t -> T.Expr.t -> T.Expr.t option) (e : T.Expr.t) =
  let all xs = List.fold_right (fun x acc -> Option.bind acc (fun acc -> Option.map (fun x -> x :: acc) x)) xs (Some []) in
  let rebuilt xs node = Option.map (fun xs -> { e with T.Expr.node = node xs }) (all xs) in
  match e.T.Expr.node with
  | T.Expr.Array_lit items -> rebuilt (List.map (f T.Part.Elements) items) (fun items -> T.Expr.Array_lit items)
  | T.Expr.Map_lit entries ->
      let entry (k, v) = Option.bind (f T.Part.Keys k) (fun k -> Option.map (fun v -> (k, v)) (f T.Part.Values v)) in
      rebuilt (List.map entry entries) (fun entries -> T.Expr.Map_lit entries)
  | _ -> None
