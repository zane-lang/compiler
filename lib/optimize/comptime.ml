(* Calls marked `comptime` (spec effects.md §5.6, docs/design/comptime.md),
   evaluated in every build, between lowering and stage 5. Lowering lifted
   each marked call into a function of no parameters (Cgt.Lower_comptime);
   each is run here, to completion, and the value it gives is written as
   code in place of every call of it. A call that can write
   capability-backed state, on any path (Comptime_writes), or that cannot be
   evaluated, is a compile-time error naming the call. The runs take nothing
   from stage 5's budgets (optimization.md opt-O6), and no budget of their own
   ends them. *)

open Cgt.Nodes
module V = Value

(* The call of a lifted function at its site: through its address, with no
   arguments. *)
let site (e : Expr.t) =
  match e.Expr.node with
  | Expr.Call_value { fn = { Expr.node = Expr.Function s; _ }; args = [] } -> Some s
  (* Default: only a call of a function of no parameters is a lifted comptime site; any other node,
     a new one included, is not. *)
  | _ -> None

let failed span message = Diagnostic.error span message

(* The message a run that could not finish gives the program's author. *)
let why_not span = function
  | V.Stop why ->
      failed span
        ("this `comptime` call cannot be evaluated at compile time: it reaches " ^ why)
  | Eval.Writes what ->
      failed span
        ("a `comptime` call writes no capability-backed state, and this one does: " ^ what)
  | Stack_overflow ->
      failed span "this `comptime` call nests calls deeper than the compiler can evaluate"
  | e -> raise e

(* The value [symbol] gives, run with the build's [arguments] and reading
   the monotonic clock through [clock], and whether the run read the
   arguments. *)
let evaluate prog ~arguments ~clock (symbol, span) =
  let explicit = { Eval.arguments; reads = 0; read_arguments = false; clock } in
  let run = Eval.start ~explicit prog in
  match Eval.call run symbol [] with
  | exception ((V.Stop _ | Eval.Writes _ | Stack_overflow) as e) -> Error (why_not span e)
  | v -> (
      match V.export v with
      | Some c -> Ok (c, explicit.Eval.read_arguments)
      | None ->
          Error
            (failed span
               "this `comptime` call gives a value that holds an address, which cannot be built \
                into the program"))

(* The code that builds [c], a value of [t], in a function whose locals and
   labels [fresh] numbers. *)
let built ~fresh span t c =
  match Materialize.expr ~fresh t c with
  | Some e -> e
  | None -> Diagnostic.bug ~span "a `comptime` call's value that cannot be written as code"

(* [f] with every call of a lifted function in [values] replaced by the code
   that builds the value it gave. Each list the code makes takes locals and a
   label [f] does not use yet. *)
let replace values (f : Func.t) =
  let next = ref (Fold.largest f) in
  let fresh () =
    incr next;
    !next
  in
  let value (e : Expr.t) =
    Option.bind (site e) (Hashtbl.find_opt values)
    |> Option.map (fun (c, span) -> built ~fresh span e.Expr.ty c)
  in
  { f with Func.body = Cgt.Traverse.map_stats value (fun _ -> None) f.Func.body }

let run ?(c = []) ?(clock = Eval.Live) ~arguments (p : Program.t) =
  if p.Program.comptime = [] then Ok (p, false)
  else
    let prog = Eval.program_of ~c p in
    ignore (Constants.register prog p);
    (* In the order lowering reached them. Once one is evaluated, its
       function gives its value at once, to a later one that calls it. *)
    let values = Hashtbl.create 16 in
    let read_arguments = ref false in
    (* A marked call that can write is refused before it runs, since the
       spec judges its writes from the code it reaches (ct-K7). *)
    let writes = Hashtbl.of_seq (List.to_seq (Comptime_writes.find p)) in
    let errors =
      List.filter_map
        (fun ((symbol, span) as marked) ->
          let result =
            match Hashtbl.find_opt writes symbol with
            | Some d -> Error d
            | None -> evaluate prog ~arguments ~clock marked
          in
          match result with
          | Error d -> Some d
          | Ok (c, read) ->
              if read then read_arguments := true;
              Hashtbl.replace values symbol (c, span);
              (match Eval.Funcs.find_opt prog.Eval.funcs symbol with
              | Some e ->
                  let n = ref 0 in
                  let fresh () =
                    incr n;
                    !n
                  in
                  let body = [ Stat.Return (built ~fresh span e.Eval.func.Func.ret c) ] in
                  Eval.Funcs.replace prog.Eval.funcs symbol
                    (Eval.entry { e.Eval.func with Func.body })
              | None -> ());
              None)
        p.Program.comptime
    in
    if errors <> [] then Error errors
    else
      let lifted = Hashtbl.create 16 in
      List.iter (fun (s, _) -> Hashtbl.replace lifted s ()) p.Program.comptime;
      let evaluated =
        {
          p with
          Program.funcs =
            List.filter_map
              (fun (f : Func.t) ->
                if Hashtbl.mem lifted f.Func.symbol then None else Some (replace values f))
              p.Program.funcs;
          comptime = [];
        }
      in
      Ok (evaluated, !read_arguments)
