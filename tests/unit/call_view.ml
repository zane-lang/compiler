(* Tst.Call, the one view of a call that every analysis and lowering reads,
   on calls the checker resolved: each argument with the parameter it fills,
   that parameter's type at the call's instance, and the argument's role. A
   method's subject is the [Subject]; an argument at a `T Type` parameter
   [Picks] the instance and [Call.passed] drops it; a field constructor's
   entries are each passed at the field they name. The two paths of issue
   #451 are here too: a value pushed into a `List<Int>`, through the
   intrinsic `push` and through a generic verb that pushes for it, passes at
   `Int`, not at the generic `T`. A body's parameter rows (Nodes.Parameter)
   are numbered by the same signature positions as the view, and a call
   whose counts differ is a compiler bug. *)

open Support
module Ty = Tst.Ty
module T = Tst.Nodes
module S = Tst.Signature
module Call = Tst.Call

let source =
  {|package app;

alias Int = @primitives$I64;
alias Unit = @primitives$Unit;
alias List<T Type> = @primitives$List<T>;

type Bag = #struct { items List<Int>; }
type Point = #struct { x Int; y Int; }

Bag() => init{ items = @primitives$List(Int); }
Point{ x Int; y Int; } => init{ x; y; }

Int twice(n Int) => @operators$add(n, n);
T pick(T Type, value T) => value;
Unit shake(this Bag) mut => Unit();

Unit add(this Bag, h Int) mut {
	this.items!push(h);
	this!shake();
	return Unit();
}

Unit append(this List<T Type>, v T) mut {
	this!push(v);
	return Unit();
}

Unit addThrough(this Bag, h Int) mut {
	this.items!append(h);
	return Unit();
}

Int run() {
	p Point = Point{ y = Int(2); x = Int(1); }
	b Bag = Bag();
	b!add(twice(Int(3)));
	b!addThrough(Int(4));
	return pick(Int, p.x);
}
|}

(* The program [source] checks to, from a fresh directory. *)
let checked () =
  let dir = Filename.concat (Filename.get_temp_dir_name ()) (Printf.sprintf "zane-call-view-%d" (Unix.getpid ())) in
  let app = Filename.concat dir "app" in
  (try Unix.mkdir dir 0o755 with Unix.Unix_error (Unix.EEXIST, _, _) -> ());
  (try Unix.mkdir app 0o755 with Unix.Unix_error (Unix.EEXIST, _, _) -> ());
  write_all (Filename.concat app "main.zn") source;
  let result =
    match Tst.Assembly.assemble [ app ] with
    | Error _ -> None
    | Ok packages -> (
        match Tst.check packages with
        | { Tst.Semantics.diagnostics = []; program } -> Some program
        | { Tst.Semantics.diagnostics; _ } ->
            Printf.printf "the call-view source reports %d diagnostics\n" (List.length diagnostics);
            None)
  in
  remove_tree dir;
  result

(* Every expression of a block, its lambdas', handlers' and block
   arguments' included, outermost first. *)
let rec block_exprs (b : T.Block.t) = List.concat_map (fun s -> List.concat_map expr_all (Tst.Traverse.stat_exprs s)) b.T.Block.stats

and expr_all (e : T.Expr.t) =
  e
  :: List.concat_map
       (function
         | Tst.Traverse.Same x -> expr_all x
         | Tst.Traverse.Arm b | Tst.Traverse.Handler b | Tst.Traverse.Block b | Tst.Traverse.Lambda b -> block_exprs b)
       (Tst.Traverse.parts e)

(* The checked bodies of [p], each with the name of its verb and, for an
   instance, its parameter rows. *)
let bodies (p : T.Program.t) =
  let decls =
    List.concat_map
      (fun (pkg : T.Package.t) ->
        List.filter_map
          (fun (d : T.Decl.t) ->
            match d.T.Decl.node with
            | T.Decl.Verb { signature; body = T.Decl.Checked { params; body } } -> Some (signature.S.name, params, body)
            | _ -> None)
          pkg.T.Package.decls)
      p.T.Program.packages
  in
  decls
  @ List.map
      (fun (i : T.Instance.t) -> (i.T.Instance.signature.S.name, i.T.Instance.params, i.T.Instance.body))
      p.T.Program.instances

let callee (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Call { callee = r; _ }
  | T.Expr.Construct { ctor = r; _ }
  | T.Expr.Construct_fields { ctor = r; _ }
  | T.Expr.Op { impl = r; _ }
  | T.Expr.Subscript { impl = r; _ } ->
      Some r.T.Verb_ref.signature.S.name
  | _ -> None

(* The view of the first call named [name] in the body of [verb]. *)
let view p ~verb name =
  List.find_map
    (fun (v, _, body) ->
      if v <> verb then None
      else
        List.find_map
          (fun e -> if callee e = Some name then Call.of_expr e else None)
          (block_exprs body))
    (bodies p)

let roles passes = List.map (fun (q : Call.pass) -> q.Call.role) passes
let types passes = List.map (fun (q : Call.pass) -> Ty.to_string q.Call.ty) passes
let names passes = List.map (fun (q : Call.pass) -> q.Call.param.S.name) passes
let int = "@primitives$I64"

let run () =
  match checked () with
  | None -> check "the call-view source checks cleanly" false
  | Some p ->
      let expect what got want = check what (got = want) in
      (match view p ~verb:"run" "twice" with
      | Some passes ->
          expect "a function's argument is a value" (roles passes) [ Call.Value ];
          expect "a function's argument passes at its parameter's type" (types passes) [ int ]
      | None -> check "run calls twice" false);
      (match view p ~verb:"run" "add" with
      | Some passes ->
          expect "a method's subject comes first" (roles passes) [ Call.Subject; Call.Value ];
          expect "a method's indices are the signature's" (List.map (fun (q : Call.pass) -> q.Call.index) passes) [ 0; 1 ]
      | None -> check "run calls add" false);
      (match view p ~verb:"run" "pick" with
      | Some passes ->
          expect "a type argument picks the instance" (roles passes) [ Call.Picks; Call.Value ];
          expect "a generic call passes at its instance's types" (List.nth (types passes) 1) int;
          expect "Call.passed drops a type argument" (List.map (fun (q : Call.pass) -> q.Call.index) (Call.passed passes))
            [ 1 ]
      | None -> check "run calls pick" false);
      (match view p ~verb:"run" "Point" with
      | Some passes ->
          expect "a field constructor passes each entry at the field it names" (names passes) [ "y"; "x" ];
          expect "a field constructor's entries keep their field's position"
            (List.map (fun (q : Call.pass) -> q.Call.index) passes)
            [ 1; 0 ]
      | None -> check "run constructs a Point" false);
      (match view p ~verb:"run" "Bag" with
      | Some passes -> expect "a constructor with no parameters passes nothing" passes []
      | None -> check "run constructs a Bag" false);
      (* Issue #451, through the intrinsic `push`: `h` passes at `Int`. *)
      (match view p ~verb:"add" "push" with
      | Some passes ->
          expect "#451: push's subject is the list" (roles passes) [ Call.Subject; Call.Value ];
          expect "#451: push on a List<Int> takes an Int" (List.nth (types passes) 1) ("^" ^ int)
      | None -> check "add pushes" false);
      (* Issue #451, through the generic `append`: its instance takes `Int`. *)
      (match view p ~verb:"addThrough" "append" with
      | Some passes -> expect "#451: append on a List<Int> takes an Int" (List.nth (types passes) 1) int
      | None -> check "addThrough appends" false);
      (match view p ~verb:"append" "push" with
      | Some passes -> expect "#451: the instance of append pushes an Int" (List.nth (types passes) 1) ("^" ^ int)
      | None -> check "the instance of append pushes" false);
      (* A body's rows follow the signature's positions: `pick`'s instance
         has a row for `value` at position 1 and none for `T`. *)
      (match List.find_opt (fun (v, _, _) -> v = "pick") (bodies p) with
      | Some (_, params, _) ->
          expect "a body has a row for each parameter that passes a value"
            (List.map (fun (q : T.Parameter.t) -> (q.T.Parameter.index, q.T.Parameter.subject)) params)
            [ (1, false) ]
      | None -> check "pick's instance is checked" false);
      (match List.find_opt (fun (v, _, _) -> v = "shake") (bodies p) with
      | Some (_, params, _) ->
          expect "a method's body marks its subject's row"
            (List.map (fun (q : T.Parameter.t) -> (q.T.Parameter.index, q.T.Parameter.subject)) params)
            [ (0, true) ]
      | None -> check "shake is checked" false);
      (* A call whose arguments and parameters differ in count is a bug. *)
      match List.concat_map (fun (_, _, b) -> block_exprs b) (bodies p) |> List.find_opt (fun e -> callee e = Some "twice") with
      | Some ({ T.Expr.node = T.Expr.Call { callee = r; _ }; _ }) ->
          raises_bug "a call with more arguments than parameters is a compiler bug" (fun () -> Call.of_ref r [])
      | _ -> check "a call to twice is found" false
