(* A local held in a scope's arena whose value folded to a string literal
   bound by a plain [Let], and the scope it leaves empty dropped.

   `lut String=String(".-+*XM")` is a `String`, a type that can own a
   block, so it is held (Build.bind) and its function places a frame for
   the scope that holds it, zeroes it, links it and drains it on each
   call, before the fold has seen that the value is constant bytes, which
   own nothing. A literal never assigned, moved or lent by address needs
   no slot: its reads already read the constant.

   The scope then holds nothing. Regions dropped such scopes before the
   fold, except one a fresh owner passed to a callee that may drop it
   needs (its wants, which are gone by now); a scope whose body makes no
   call but to runtime functions that only read, and to functions given
   nothing that can hold a handle or an address, can need it for no such
   owner, so only those go. *)

open Cgt.Nodes
open Cgt.Traverse


(* Runtime functions that read and check, and take or drop no owner. *)
let reads =
  Cgt.Runtime.[ Array_at; List_at; Out_of_range; Text_equal; Text_hash; Text_find_pair; Text_find_any; Too_deep ]

let func (f : Func.t) =
  (* Locals whose slot is lent, moved out of or stored to. *)
  let barred = Hashtbl.create 16 in
  walk_stats
    (fun e ->
      match e.Expr.node with
      | Expr.Address v -> Hashtbl.replace barred v ()
      | Expr.Take { address = { Expr.node = Expr.Address v; _ }; _ } -> Hashtbl.replace barred v ()
      (* Default: only an address and a take from a slot bar a local; any other expression bars
         none. *)
      | _ -> ())
    (* Default: only an address and a take from a slot bar a local; any other expression bars none.
       *)
    (function Stat.Assign { place; _ } -> Hashtbl.replace barred place.Expr.local () | _ -> ())
    f.Func.body;
  let freed = Hashtbl.create 4 in
  let top = ref (largest_id f.Func.body) in
  let fresh () =
    incr top;
    !top
  in
  let body =
    map_stats
      (fun e ->
        match e.Expr.node with
        (* A borrowed text becomes a `let` in the expansion it stands for. *)
        | Expr.Held { id; scope; value = { Expr.node = Expr.Text _; _ } as value; _ } when not (Hashtbl.mem barred id) ->
            Hashtbl.replace freed scope ();
            let label = fresh () and result = fresh () in
            let body = [ Stat.Let { id; value }; Stat.assign result { Expr.node = Expr.Local id; ty = value.Expr.ty } ] in
            Some { e with Expr.node = Expr.Expand { label; body; result = Some result } }
        (* Default: only a borrowed text whose slot nothing lends, moves or stores becomes a let;
           any other expression keeps its form. *)
        | _ -> None)
      (function
        | Stat.Hold { id; scope; value = { Expr.node = Expr.Text _; _ } as value; _ } when not (Hashtbl.mem barred id) ->
            Hashtbl.replace freed scope ();
            Some [ Stat.Let { id; value } ]
        (* Default: only a held text whose slot nothing lends, moves or stores becomes a let; any
           other statement keeps its form. *)
        | _ -> None)
      f.Func.body
  in
  if Hashtbl.length freed = 0 then f
  else
    let calls body =
      exists_in body
        ~expr:(fun e ->
          match (Expr.runtime_call e, e.Expr.node) with
          (* Default: a node that calls the runtime calls out only when the runtime function is not
             one that reads. *)
          | Some fn, _ -> not (List.mem fn reads)
          (* An argument that holds an address can be an owner moved into
             the callee. *)
          | None, Expr.Call { args; _ } -> List.exists (fun (a : Expr.t) -> Ty.holds_address a.Expr.ty) args
          | None, (Expr.Call_value _ | Expr.Foreign_call _) -> true
          (* [Expr.runtime_call] names a runtime function for each of
             these, so the first arm takes them. *)
          | None, (Expr.Runtime _ | Expr.Push _ | Expr.Make_list _) -> true
          | ( None,
              ( Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _ | Expr.Address _
              | Expr.Deref _ | Expr.Math _ | Expr.Binary _ | Expr.Flip _ | Expr.Convert _ | Expr.Expand _
              | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _ | Expr.Take _
              | Expr.Copy _ | Expr.Box _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ | Expr.Snapshot _
              | Expr.Escape _ | Expr.Held _ ) ) ->
              false)
        ~stat:(function
          | Stat.Spawn _ | Stat.Reserve _ -> true
          | Stat.Let _ | Stat.Hold _ | Stat.Scope _ | Stat.Assign _ | Stat.Eval _ | Stat.Return _ | Stat.If _
          | Stat.Repeat _ | Stat.While _ | Stat.Switch _ | Stat.Leave _ | Stat.Store _ | Stat.Overwrite _
          | Stat.Place _ | Stat.Join _ ->
              false)
    in
    let holds id body =
      exists_in body
        (* Default: only [Held] can hold a value in the arena; any other expression holds none. *)
        ~expr:(fun e -> match e.Expr.node with Expr.Held { scope; _ } -> scope = id | _ -> false)
        ~stat:(function
        | Stat.Hold { scope; _ } | Stat.Reserve { scope; _ } | Stat.Spawn { scope; _ } -> scope = id
        (* Default: only a hold, a reservation and a spawn can use the arena; any other statement
           uses none. *)
        | _ -> false)
    in
    let rec drop (s : Stat.t) =
      match s with
      | Stat.Scope { id; body } when Hashtbl.mem freed id && (not (holds id body)) && not (calls body) ->
          Some (map_stats (fun _ -> None) drop body)
      (* Default: only a freed scope that holds nothing and calls nothing is dropped; any other
         statement keeps its scope. *)
      | _ -> None
    in
    { f with Func.body = map_stats (fun _ -> None) drop body }

let program (p : Program.t) = { p with Program.funcs = List.map func p.Program.funcs }
