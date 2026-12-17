(* Cgt.Capture, the one capture plan of a literal given to a concept-typed
   parameter (docs/design/lowering.md §4, low-L11). Each call in [source]'s
   `main` passes a literal to a verb that expands, once as an ordinary call
   and once spawned. For every literal, the test lowers it through both
   paths and checks that each gives the plan's leaves, in written order:

   - [Capture.leaves] lists the plan: each leaf's local name, type and
     source expression;
   - an ordinary call (Lower_calls.captured) holds each leaf in a slot and
     rewrites the literal to read the slots, whose locals the plan of the
     rewritten literal lists again, each held already;
   - a spawned call (Lower_spawn.specialized) makes each leaf a parameter
     of the function it runs, whose argument is the leaf's source.

   The literals are the cases the review of #457 found: arrays nested in a
   map's value down to stored elements, interpolated text as a map key and
   as an array element, and a lone interpolated string. A mixed array
   literal (an owner and an `&` element) has no plan: both paths make it
   into an array of `&` elements, which the test checks, and the checker
   refuses one nested in another literal. *)

open Support
module T = Tst.Nodes
module S = Tst.Signature
module Ty = Tst.Ty
module Capture = Cgt__Capture
module State = Cgt__State

let source =
  {|package app;

alias Int = @primitives$I64;
alias Unit = @primitives$Unit;
alias String = @primitives$String;

type Big = #struct { value Int; }
Big(value Int) => init{ value; }

Int counted() => Int(1);

Unit nested(rows @concepts$Map[Int, @concepts$Array[@concepts$Array[Int, 2], 2]]) => Unit();
Unit mixed(rows @concepts$Array[&Big, 2]) => Unit();
Unit keyed(values @concepts$Map[@concepts$String, Int]) => Unit();
Unit texts(values @concepts$Array[@concepts$String, n @concepts$Int]) => Unit();
Unit tagged(text @concepts$String) => Unit();

Unit main() {
	who String("x");
	big Big(Int(1));
	other Big(Int(2));
	r &Big = other;
	nested({ Int(1), [[counted(), Int(2)], [Int(3), counted()]]; });
	mixed([big, r]);
	keyed({ "a \%who", counted(); "b", Int(5); });
	texts(["c \%who", "d"]);
	tagged("e \%who \%who");
	a Unit = spawn nested({ Int(1), [[counted(), Int(2)], [Int(3), counted()]]; });
	b Unit = spawn mixed([big, r]);
	c Unit = spawn keyed({ "a \%who", counted(); "b", Int(5); });
	d Unit = spawn texts(["c \%who", "d"]);
	e Unit = spawn tagged("e \%who \%who");
	return Unit();
}
|}

(* The number of leaves each verb's literal has: a map's key and the four
   stored elements of its nested arrays; an interpolated key and two
   values; one interpolated element; two interpolated values. *)
let expected = [ ("nested", 5); ("mixed", 0); ("keyed", 3); ("texts", 1); ("tagged", 2) ]

(* The program [source] checks to, from a fresh directory. *)
let checked () =
  let dir = Filename.concat (Filename.get_temp_dir_name ()) (Printf.sprintf "zane-capture-plans-%d" (Unix.getpid ())) in
  let app = Filename.concat dir "app" in
  (try Unix.mkdir dir 0o755 with Unix.Unix_error (Unix.EEXIST, _, _) -> ());
  (try Unix.mkdir app 0o755 with Unix.Unix_error (Unix.EEXIST, _, _) -> ());
  write_all (Filename.concat app "main.zn") source;
  Fun.protect
    ~finally:(fun () -> remove_tree dir)
    (fun () ->
      match Tst.Assembly.assemble [ app ] with
      | Error _ -> None
      | Ok packages -> (
          match Tst.check packages with
          | { Tst.Semantics.diagnostics = []; program } -> Some program
          | { Tst.Semantics.diagnostics; _ } ->
              Printf.printf "the capture-plan source reports %d diagnostics\n" (List.length diagnostics);
              None))

(* Every expression under [e], [e] first. *)
let rec exprs (e : T.Expr.t) =
  e :: List.concat_map (function Tst.Traverse.Same x -> exprs x | _ -> []) (Tst.Traverse.parts e)

(* `main`'s calls to the verbs that take a literal, each with whether it is
   spawned, in written order. *)
let calls (p : T.Program.t) =
  let main =
    List.find_map
      (fun (b : Tst.Bodies.t) ->
        match b.Tst.Bodies.form with
        | Tst.Bodies.Verb { signature; body; _ } when signature.S.name = "main" -> Some body
        | _ -> None)
      (Tst.Bodies.all p)
  in
  let call spawned (c : T.Expr.t) =
    match c.T.Expr.node with
    | T.Expr.Call { callee = { owner = S.Declared id; instance; _ } as r; args; _ }
      when List.mem_assoc r.T.Verb_ref.signature.S.name expected ->
        [ (r.T.Verb_ref.signature.S.name, spawned, id, instance, r, args, c.T.Expr.span) ]
    | _ -> []
  in
  (* A spawned call is found once, as spawned. *)
  let rec of_expr (e : T.Expr.t) =
    match e.T.Expr.node with
    | T.Expr.Spawn inner -> call true inner
    | _ -> call false e @ List.concat_map (function Tst.Traverse.Same x -> of_expr x | _ -> []) (Tst.Traverse.parts e)
  in
  match main with
  | None -> []
  | Some body -> List.concat_map (fun s -> List.concat_map of_expr (Tst.Traverse.stat_exprs s)) body.T.Block.stats

(* A leaf as both paths can be compared on: its local's name and its type. *)
let shape (l : Capture.leaf) = (l.Capture.name, l.Capture.ty)

(* The leaves of the written literal [e], in written order, read without
   [Capture]: an entry of an array or map literal whose own type is not a
   concept type, and the value of each interpolation in text. *)
let rec written_leaves (e : T.Expr.t) =
  match (e.T.Expr.node, Tst.Entries.rows e) with
  | T.Expr.Text_lit pieces, _ ->
      List.filter_map (function T.Expr.Interpolation v -> Some v | T.Expr.Fragment _ -> None) pieces
  | _, Some (_, rows, _) ->
      List.concat_map
        (List.concat_map (fun (_, (x : T.Expr.t)) ->
             match x.T.Expr.ty with Ty.Concept _ -> written_leaves x | _ -> [ x ]))
        rows
  | _, None -> []

let same_shapes a b =
  List.length a = List.length b && List.for_all2 (fun (n, t) (m, u) -> n = m && Ty.same t u) a b

let run () =
  match checked () with
  | None -> check "the capture-plan source checks" false
  | Some program ->
      let st, _, _ =
        Cgt__Program.prepare ~library:false ~import_bodies:false ~fixed_region:Cgt.Runtime.default_fixed_region
          ~program_write_backs:None program
      in
      let ctx = Cgt__Build.constant_ctx () in
      let found = calls program in
      (* `main`'s locals, which the literals read, each in a slot of its own. *)
      List.iter
        (fun (_, _, _, _, _, args, _) ->
          List.iter
            (function
              | T.Arg.Value a ->
                  List.iter
                    (fun (e : T.Expr.t) ->
                      match e.T.Expr.node with
                      | T.Expr.Var (T.Name_ref.Local l) when not (Hashtbl.mem ctx.State.env l.T.Local.id) ->
                          Hashtbl.replace ctx.State.env l.T.Local.id (State.Slot (State.fresh st))
                      | _ -> ())
                    (exprs a)
              | T.Arg.Block _ -> ())
            args)
        found;
      check "main calls each verb, plainly and spawned" (List.length found = 2 * List.length expected);
      List.iter
        (fun (name, spawned, id, instance, r, args, span) ->
          match Cgt__Verbs.verb_of st id instance with
          | None -> check (name ^ ": lowering has the verb") false
          | Some v ->
              let args = State.passed r args in
              let literal =
                List.find_map
                  (fun ((p : T.Parameter.t), a) ->
                    match Capture.classify ctx span p.T.Parameter.local a with
                    | Capture.Written lit -> Some lit
                    | Capture.Value _ | Capture.Block | Capture.Array _ | Capture.Held _ -> None)
                  (State.bound span v args)
              in
              let plan = match literal with Some lit -> Capture.leaves ctx span lit | None -> [] in
              let label = Printf.sprintf "%s%s" (if spawned then "spawn " else "") name in
              check (label ^ ": the plan's leaves") (List.length plan = List.assoc name expected);
              (* An array literal of stored elements: the array, of the
                 parameter's element type and count, is made on both
                 paths. *)
              let array =
                List.find_map
                  (fun ((p : T.Parameter.t), a) ->
                    match Capture.classify ctx span p.T.Parameter.local a with
                    | Capture.Array { elem; count; _ } -> Some (p.T.Parameter.local, a, Cgt__Build.array_type elem count)
                    | Capture.Value _ | Capture.Block | Capture.Held _ | Capture.Written _ -> None)
                  (State.bound span v args)
              in
              check (label ^ ": an array literal of stored elements only where expected")
                (Option.is_some array = (name = "mixed"));
              (match array with
              | Some (p, a, arr) ->
                  check (label ^ ": the array holds `&Big` elements")
                    (match Ty.prim_args Tst.Intrinsic.Array arr with
                    | Some [ Ty.Type (Ty.Reference _); Ty.Number (Ty.Known 2) ] -> true
                    | _ -> false);
                  if spawned then begin
                    let v', _ = Cgt__Lower_spawn.specialized st ctx span v args in
                    check (label ^ ": the function takes the array")
                      (List.exists
                         (fun (q : T.Parameter.t) ->
                           q.T.Parameter.local.T.Local.id = p.T.Local.id && Ty.same q.T.Parameter.local.T.Local.ty arr)
                         v'.Cgt__State.params)
                  end
                  else begin
                    let lets, passed = Cgt__Lower_calls.held_argument Cgt__Lower.walk st ctx span v p a in
                    check (label ^ ": the call makes the array once") (List.length lets = 1);
                    check (label ^ ": the argument reads the array's slot")
                      (match passed with
                      | T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Local l); _ } -> (
                          match Hashtbl.find_opt ctx.State.env l.T.Local.id with Some (State.Slot _) -> true | _ -> false)
                      | _ -> false)
                  end
              | None -> ());
              if spawned then begin
                (* Each leaf a parameter of the spawned function, its source
                   the argument, in the plan's order. *)
                let v', args' = Cgt__Lower_spawn.specialized st ctx span v args in
                let added =
                  List.filter_map
                    (fun ((p : T.Parameter.t), a) ->
                      let l = p.T.Parameter.local in
                      if l.T.Local.name = Cgt__Literals.entry_name || l.T.Local.name = Cgt__Literals.interpolated_name
                      then Some ((l.T.Local.name, l.T.Local.ty), a)
                      else None)
                    (List.combine v'.Cgt__State.params args')
                in
                check (label ^ ": a parameter per leaf, of the leaf's name and type")
                  (same_shapes (List.map fst added) (List.map shape plan));
                check (label ^ ": each parameter's argument is the leaf's source")
                  (List.length added = List.length plan
                  && List.for_all2
                       (fun (_, a) (l : Capture.leaf) -> a = T.Arg.Value l.Capture.source)
                       added plan)
              end
              else begin
                (* Each leaf held in a slot, which the rewritten literal reads. *)
                let into = Hashtbl.create 4 in
                let held = ref [] in
                let w =
                  {
                    Cgt__Lower.walk with
                    State.moved =
                      (fun st ctx span t e ->
                        held := e :: !held;
                        Cgt__Lower.walk.State.moved st ctx span t e);
                  }
                in
                let lets, rewritten =
                  match literal with
                  | Some lit -> Cgt__Lower_calls.captured w st ctx span ~into lit
                  | None -> ([], { T.Expr.node = T.Expr.Integer_lit "0"; ty = Ty.Error; span })
                in
                let read = if literal = None then [] else Capture.leaves ctx span rewritten in
                (* A map literal grouped by key also holds two locals per
                   entry, after its entries (Lower_calls.grouped). *)
                let grouping (l : Capture.leaf) =
                  l.Capture.name = Cgt__Literals.kept_name || l.Capture.name = Cgt__Literals.source_name
                in
                let entries_read = List.filter (fun l -> not (grouping l)) read in
                let slot_lets =
                  List.filter (function Cgt__Nodes.Stat.Hold _ | Cgt__Nodes.Stat.Let _ -> true | _ -> false) lets
                in
                check (label ^ ": a slot per leaf")
                  (List.length slot_lets = List.length plan + List.length (List.filter grouping read));
                check (label ^ ": the literal reads the slots, of the leaves' names and types")
                  (same_shapes (List.map shape entries_read) (List.map shape plan));
                check (label ^ ": each slot holds its leaf's source, in written order")
                  (let written = match literal with Some lit -> written_leaves lit | None -> [] in
                   List.length written = List.length plan
                   && List.for_all2 (fun a (l : Capture.leaf) -> a = l.Capture.source) written plan
                   && List.rev !held = written);
                check (label ^ ": each leaf of the literal reads the slot its own source is in")
                  (let slots =
                     List.filter_map
                       (function
                         | Cgt__Nodes.Stat.Hold { id; _ } | Cgt__Nodes.Stat.Let { id; _ } -> Some id | _ -> None)
                       lets
                   in
                   List.length slots = List.length read
                   && List.for_all2
                        (fun id (l : Capture.leaf) ->
                          match l.Capture.held with
                          | Some h -> Hashtbl.find_opt into h.T.Local.id = Some (State.Slot id)
                          | None -> false)
                        slots read);
                check (label ^ ": every slot read is held")
                  (List.for_all
                     (fun (l : Capture.leaf) ->
                       match l.Capture.held with Some h -> Hashtbl.mem into h.T.Local.id | None -> false)
                     read)
              end)
        found
