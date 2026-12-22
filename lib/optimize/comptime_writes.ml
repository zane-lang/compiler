(* The writes a call marked `comptime` can make (spec effects.md §5.6,
   docs/design/comptime.md ct-K7), found from the code before the call is
   evaluated. A marked expression, its arguments and handler included, writes
   no capability-backed state. Whether an expression writes depends on the
   bodies of every verb it can reach, so a write on a path one evaluation
   never takes is still an error. Lowering lifted each marked expression into a
   function of no parameters (Cgt.Lower_comptime), so the functions that
   function can reach hold every write the expression can make. *)

open Cgt.Nodes

(* A write of capability-backed state, as the code-generation tree makes one. *)
type write = Writes of Cgt.Runtime.write | Calls_mut of string

let describe = function
  | Writes Cgt.Runtime.Prints -> "prints to the console"
  | Writes Cgt.Runtime.Sets_threads -> "sets the runtime's threads"
  | Writes Cgt.Runtime.Writes_files -> "writes the program's files"
  | Calls_mut c -> Printf.sprintf "writes outside state through the C function `%s`" c

(* The C function [thunk] calls, when a call of it writes capability-backed
   state: a `mut` method on a foreign capability, on an outside handle, or on
   a context that holds either in a field. Ending or overwriting an outside
   handle writes too (spec ffi.md §5.2), but only a `mut` method on a
   capability or on an outside handle makes one (§5.3), so an expression that can end one can already make that
   call. *)
let writes_capability ~foreign thunk =
  match Hashtbl.find_opt foreign thunk with
  | Some (f : Foreign.t) when f.Foreign.capability && f.Foreign.writes -> Some f.Foreign.c_function
  | _ -> None

(* The first write [stats] make themselves, in the order they are written.
   [foreign] gives each thunk's glue (Cgt.Lower_foreign). *)
let own ~foreign stats =
  let found = ref None in
  let note w = if Option.is_none !found then found := Some w in
  Cgt.Traverse.walk_stats
    (fun (e : Expr.t) ->
      match (Expr.runtime_call e, e.Expr.node) with
      (* Default: the runtime's facts record the writes of every runtime function, so the node
         beside one needs no test. *)
      | Some fn, _ -> Option.iter (fun w -> note (Writes w)) (Cgt.Runtime.facts fn).Cgt.Runtime.writes
      | None, Expr.Foreign_call { thunk; _ } ->
          Option.iter (fun c -> note (Calls_mut c)) (writes_capability ~foreign thunk)
      (* A runtime call, a push and a new list are listed with [None] only
         to keep the match exhaustive: [Expr.runtime_call] names a runtime
         function for each of them, so the first row takes them. *)
      | None, (Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _
        | Expr.Address _ | Expr.Deref _ | Expr.Call _ | Expr.Call_value _ | Expr.Runtime _
        | Expr.Math _ | Expr.Binary _ | Expr.Flip _ | Expr.Convert _ | Expr.Expand _ | Expr.Record _
        | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _ | Expr.Take _ | Expr.Copy _
        | Expr.Box _ | Expr.Layout _ | Expr.Function _ | Expr.Global _ | Expr.Snapshot _
        | Expr.Escape _ | Expr.Make_list _ | Expr.Push _ | Expr.Held _) -> ())
    (fun _ -> ())
    stats;
  !found

(* Each function [stats] can pass control to: one they call, a spawned
   call's thunk, and one whose value they take. A call through a function
   value calls a function whose value some reachable code took, so taking
   the value counts as reaching the function, whether or not a call is ever
   made through it. *)
let reached stats =
  let found = ref [] in
  Cgt.Traverse.walk_stats
    (fun (e : Expr.t) ->
      match e.Expr.node with
      | Expr.Call { fn; _ } | Expr.Function fn -> found := fn :: !found
      | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _
        | Expr.Address _ | Expr.Deref _ | Expr.Call_value _ | Expr.Runtime _ | Expr.Foreign_call _
        | Expr.Math _ | Expr.Binary _ | Expr.Flip _ | Expr.Convert _ | Expr.Expand _ | Expr.Record _
        | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _ | Expr.Take _ | Expr.Copy _
        | Expr.Box _ | Expr.Layout _ | Expr.Global _ | Expr.Snapshot _ | Expr.Escape _
        | Expr.Make_list _ | Expr.Push _ | Expr.Held _ -> ())
    (function
      | Stat.Spawn { thunk; _ } -> found := thunk :: !found
      | Stat.Let _ | Stat.Hold _ | Stat.Scope _ | Stat.Assign _ | Stat.Eval _ | Stat.Return _
        | Stat.If _ | Stat.Repeat _ | Stat.While _ | Stat.Switch _ | Stat.Leave _ | Stat.Store _
        | Stat.Overwrite _ | Stat.Place _ | Stat.Reserve _ | Stat.Join _ -> ())
    stats;
  List.rev !found

(* The first write that a function in [funcs] reachable from [root] holds,
   with the function that holds it, searched breadth first so that the
   function named is as few calls from [root] as any. The driver lowers a
   build with every dependency's bodies (Cgt.lower's [import_bodies]), so a
   symbol missing from [funcs] names no Zane function with a body to
   search. *)
let first ~funcs ~foreign root =
  let seen = Hashtbl.create 64 in
  let queue = Queue.create () in
  let visit s =
    if not (Hashtbl.mem seen s) then begin
      Hashtbl.add seen s ();
      Queue.add s queue
    end
  in
  visit root;
  let rec next () =
    match Queue.take_opt queue with
    | None -> None
    | Some s -> (
        match Hashtbl.find_opt funcs s with
        | None -> next ()
        | Some (f : Func.t) -> (
            match own ~foreign f.Func.body with
            | Some w -> Some (s, w)
            | None ->
                List.iter visit (reached f.Func.body);
                next ()))
  in
  next ()

(* [symbol] as its source names it: a verb's name without its package or
   parameter types, an intrinsic type's constructor with the `@` a symbol
   writes as `%`, and a lifted lambda by the verb it is written in. *)
let named symbol =
  let symbol = String.map (function '%' -> '@' | c -> c) symbol in
  let from i s = String.sub s i (String.length s - i) in
  let after =
    match String.index_opt symbol '$' with Some i -> from (i + 1) symbol | None -> symbol
  in
  let verb = match String.index_opt after '(' with Some i -> String.sub after 0 i | None -> after in
  let lambda =
    match String.rindex_opt after ')' with
    | Some i -> String.starts_with ~prefix:"$lambda" (from (i + 1) after)
    | None -> false
  in
  if lambda then Printf.sprintf "a lambda in `%s`" verb else Printf.sprintf "`%s`" verb

(* An error at [span] for each marked call of [p] that can write, keyed by
   the lifted function's symbol. *)
let find (p : Program.t) =
  let funcs = Hashtbl.create 256 in
  List.iter (fun (f : Func.t) -> Hashtbl.replace funcs f.Func.symbol f) p.Program.funcs;
  let foreign = Hashtbl.create 16 in
  List.iter (fun (f : Foreign.t) -> Hashtbl.replace foreign f.Foreign.thunk f) p.Program.foreign;
  List.filter_map
    (fun (symbol, span) ->
      Option.map
        (fun (holder, w) ->
          let where =
            if holder = symbol then "it " ^ describe w
            else Printf.sprintf "it can call %s, which %s" (named holder) (describe w)
          in
          ( symbol,
            Diagnostic.error span
              ("a `comptime` call writes no capability-backed state, and this one can: " ^ where) ))
        (first ~funcs ~foreign symbol))
    p.Program.comptime
