(* The shared traversals, Tst.Traverse and Cgt.Traverse, on one node of each
   constructor, and Tst.Bodies on one declaration of each form: the parts they report for the node are exactly its children, in
   the order they run. Every child is a node of its own, compared by identity,
   so a child left out, given twice or given in the wrong context fails here
   rather than in an analysis. The flow analyses' coverage of the shared
   walk's events is checked against the same samples. [tag] numbers the constructors; it matches
   every one, so a new constructor does not compile here until it has a
   number, and [tags] then fails until it has a sample. A CGT sample also
   lists the ids its node names in fields of its own and the ids it defines,
   which every pass that copies code renames through Cgt.Traverse
   ([expr_ids], [stat_ids], [renamed_expr], [renamed_stat]): a new node
   that names an id fails here until those list it. *)

module T = Tst.Nodes
module P = Tst.Traverse
module C = Cgt.Nodes
module CP = Cgt.Traverse

let span = Source.Span.of_loc (Lexing.dummy_pos, Lexing.dummy_pos)

(* Whether the samples cover every number [tag] gives, each once. *)
let tags tag count samples = List.sort compare (List.map tag samples) = List.init count Fun.id

(* ---------------------------------------------------------------------- *)
(* The typed syntax tree                                                  *)
(* ---------------------------------------------------------------------- *)

let tst_tag : T.Expr.node -> int = function
  | T.Expr.Integer_lit _ -> 0
  | T.Expr.Decimal_lit _ -> 1
  | T.Expr.Text_lit _ -> 2
  | T.Expr.Bool_lit _ -> 3
  | T.Expr.Array_lit _ -> 4
  | T.Expr.Map_lit _ -> 5
  | T.Expr.Var _ -> 6
  | T.Expr.Type_arg _ -> 7
  | T.Expr.Enum_member _ -> 8
  | T.Expr.Case _ -> 9
  | T.Expr.Construct _ -> 10
  | T.Expr.Construct_fields _ -> 11
  | T.Expr.Field _ -> 12
  | T.Expr.Case_read _ -> 13
  | T.Expr.Map_read _ -> 14
  | T.Expr.Subscript _ -> 15
  | T.Expr.Init _ -> 16
  | T.Expr.Spawn _ -> 17
  | T.Expr.Match _ -> 18
  | T.Expr.Call _ -> 19
  | T.Expr.Call_value _ -> 20
  | T.Expr.Op _ -> 21
  | T.Expr.Flip _ -> 22
  | T.Expr.Coerce _ -> 23
  | T.Expr.Lambda _ -> 24
  | T.Expr.Invalid -> 25
  | T.Expr.Foreign_global _ -> 26
  | T.Expr.Comptime _ -> 27
  | T.Expr.Coerce_elements _ -> 28

let tst_count = 29

let tst_stat_tag : T.Stat.node -> int = function
  | T.Stat.Expr _ -> 0
  | T.Stat.Spawn _ -> 1
  | T.Stat.Let _ -> 2
  | T.Stat.Assign _ -> 3
  | T.Stat.Abort _ -> 4
  | T.Stat.Return _ -> 5
  | T.Stat.Resolve _ -> 6

let tst_stat_count = 7

let fresh = ref 0

let leaf () =
  incr fresh;
  { T.Expr.node = T.Expr.Integer_lit (string_of_int !fresh); ty = Tst.Ty.Error; span }

let block () = { T.Block.binder = None; stats = [ { T.Stat.node = T.Stat.Expr (leaf ()); span } ]; span }
let verb =
  {
    T.Verb_ref.owner = Tst.Signature.Intrinsic (Tst.Intrinsic.stand_in "@test$verb");
    name = "verb";
    signature = Tst.Intrinsics.negate_signature;
    instance = [];
  }
let local = { T.Local.id = 1; name = "x"; ty = Tst.Ty.Error; span }
let field value = { T.Field_value.name = "f"; slot = 0; value; span }

let same_part a b =
  match (a, b) with
  | P.Same x, P.Same y -> x == y
  | P.Arm x, P.Arm y | P.Handler x, P.Handler y | P.Block x, P.Block y | P.Lambda x, P.Lambda y -> x == y
  | _ -> false

(* One expression of each constructor, with the parts it is made of. *)
let tst_samples () =
  let x () =
    let e = leaf () in
    (e, P.Same e)
  in
  let h () =
    let b = block () in
    ({ T.Handler.binder = None; body = b; ok = Tst.Ty.Error; span }, P.Handler b)
  in
  let b () =
    let b = block () in
    (b, P.Block b)
  in
  let none node = (node, []) in
  let (a, pa), (c, pc), (k, pk), (v, pv) = (x (), x (), x (), x ()) in
  let (hh, ph), (bb, pb) = (h (), b ()) in
  let arm = block () in
  let lam = block () in
  [
    none (T.Expr.Integer_lit "1");
    none (T.Expr.Decimal_lit "1.5");
    (T.Expr.Text_lit [ T.Expr.Fragment "t"; T.Expr.Interpolation a; T.Expr.Interpolation c ], [ pa; pc ]);
    none (T.Expr.Bool_lit true);
    (T.Expr.Array_lit [ a; c ], [ pa; pc ]);
    (T.Expr.Map_lit { entries = [ (a, c); (k, v) ]; grouping = T.Expr.Ungrouped }, [ pa; pc; pk; pv ]);
    none (T.Expr.Var (T.Name_ref.Intrinsic "x"));
    none (T.Expr.Type_arg Tst.Ty.Error);
    none (T.Expr.Enum_member "e");
    (T.Expr.Case { case = "c"; payload = a }, [ pa ]);
    ( T.Expr.Construct { ctor = verb; args = [ T.Arg.Value a; T.Arg.Block bb ]; handler = Some hh },
      [ pa; pb; ph ] );
    ( T.Expr.Construct_fields { ctor = verb; fields = [ field a; field c ]; handler = Some hh },
      [ pa; pc; ph ] );
    (T.Expr.Field { target = a; field = "f"; slot = 0 }, [ pa ]);
    (T.Expr.Case_read { target = a; case = "c"; handler = hh }, [ pa; ph ]);
    (T.Expr.Map_read { target = a; map = 0; property = "p" }, [ pa ]);
    (T.Expr.Subscript { target = a; impl = verb; args = [ c; k ] }, [ pa; pc; pk ]);
    (T.Expr.Init [ field a; field c ], [ pa; pc ]);
    (T.Expr.Spawn a, [ pa ]);
    (T.Expr.Comptime a, [ pa ]);
    ( T.Expr.Match
        {
          scrutinees = [ a; c ];
          arms = [ { T.Arm.patterns = []; body = arm; span } ];
          handler = Some hh;
        },
      [ pa; pc; P.Arm arm; ph ] );
    ( T.Expr.Call { callee = verb; args = [ T.Arg.Value a; T.Arg.Block bb ]; handler = Some hh },
      [ pa; pb; ph ] );
    (T.Expr.Call_value { callee = a; args = [ T.Arg.Value c; T.Arg.Block bb ]; handler = Some hh }, [ pa; pc; pb; ph ]);
    ( T.Expr.Op { op = Sst.Nodes.Operator.Add; impl = verb; left = a; right = c; swapped = false; handler = Some hh },
      [ pa; pc; ph ] );
    (T.Expr.Flip { impl = verb; value = a; handler = Some hh }, [ pa; ph ]);
    (T.Expr.Coerce { ctor = verb; value = a }, [ pa ]);
    (T.Expr.Coerce_elements { ctor = verb; path = [ T.Part.Elements ]; value = a; regroup = None }, [ pa ]);
    (T.Expr.Lambda { params = []; body = lam }, [ P.Lambda lam ]);
    none T.Expr.Invalid;
    none (T.Expr.Foreign_global { symbol = "zane_fs"; package = "fs" });
  ]

let tst_stat_samples () =
  let a = leaf () and c = leaf () in
  [
    (T.Stat.Expr a, [ a ]);
    (T.Stat.Spawn a, [ a ]);
    (T.Stat.Let { local; value = a }, [ a ]);
    (T.Stat.Assign { target = a; value = c }, [ a; c ]);
    (T.Stat.Abort a, [ a ]);
    (T.Stat.Return a, [ a ]);
    (T.Stat.Resolve a, [ a ]);
  ]

let tst check =
  let samples = tst_samples () in
  check "every TST expression constructor has a sample" (tags (fun (n, _) -> tst_tag n) tst_count samples);
  List.iter
    (fun (node, expected) ->
      let got = P.parts { T.Expr.node; ty = Tst.Ty.Error; span } in
      check
        (Printf.sprintf "Tst.Traverse.parts of expression constructor %d" (tst_tag node))
        (List.length got = List.length expected && List.for_all2 same_part got expected))
    samples;
  let stats = tst_stat_samples () in
  check "every TST statement constructor has a sample" (tags (fun (n, _) -> tst_stat_tag n) tst_stat_count stats);
  List.iter
    (fun (node, expected) ->
      let got = P.stat_exprs { T.Stat.node; span } in
      check
        (Printf.sprintf "Tst.Traverse.stat_exprs of statement constructor %d" (tst_stat_tag node))
        (List.length got = List.length expected && List.for_all2 ( == ) got expected))
    stats

(* ---------------------------------------------------------------------- *)
(* The code-generation tree                                               *)
(* ---------------------------------------------------------------------- *)

let cgt_tag : C.Expr.node -> int = function
  | C.Expr.Int _ -> 0
  | C.Expr.Float _ -> 1
  | C.Expr.Bool _ -> 2
  | C.Expr.Text _ -> 3
  | C.Expr.Unit -> 4
  | C.Expr.Local _ -> 5
  | C.Expr.Address _ -> 6
  | C.Expr.Deref _ -> 7
  | C.Expr.Call _ -> 8
  | C.Expr.Call_value _ -> 9
  | C.Expr.Runtime _ -> 10
  | C.Expr.Math _ -> 11
  | C.Expr.Binary _ -> 12
  | C.Expr.Flip _ -> 13
  | C.Expr.Convert _ -> 14
  | C.Expr.Expand _ -> 15
  | C.Expr.Record _ -> 16
  | C.Expr.Member _ -> 17
  | C.Expr.Case _ -> 18
  | C.Expr.Payload _ -> 19
  | C.Expr.Offset _ -> 20
  | C.Expr.Take _ -> 21
  | C.Expr.Copy _ -> 22
  | C.Expr.Box _ -> 23
  | C.Expr.Layout _ -> 24
  | C.Expr.Function _ -> 25
  | C.Expr.Global _ -> 26
  | C.Expr.Snapshot _ -> 27
  | C.Expr.Escape _ -> 28
  | C.Expr.Foreign_call _ -> 29
  | C.Expr.Make_list _ -> 30
  | C.Expr.Push _ -> 31
  | C.Expr.Held _ -> 32

let cgt_count = 33

let cgt_stat_tag : C.Stat.t -> int = function
  | C.Stat.Let _ -> 0
  | C.Stat.Hold _ -> 1
  | C.Stat.Scope _ -> 2
  | C.Stat.Assign _ -> 3
  | C.Stat.Eval _ -> 4
  | C.Stat.Return _ -> 5
  | C.Stat.If _ -> 6
  | C.Stat.Repeat _ -> 7
  | C.Stat.Switch _ -> 8
  | C.Stat.Leave _ -> 9
  | C.Stat.Store _ -> 10
  | C.Stat.Overwrite _ -> 11
  | C.Stat.Place _ -> 12
  | C.Stat.Reserve _ -> 13
  | C.Stat.Spawn _ -> 14
  | C.Stat.Join _ -> 15
  | C.Stat.While _ -> 16

let cgt_stat_count = 17

let cleaf () =
  incr fresh;
  { C.Expr.node = C.Expr.Int (Int64.of_int !fresh); ty = C.Ty.I64 }

let cbody () = [ C.Stat.Eval (cleaf ()) ]

let cgt_samples () =
  let a = cleaf () and c = cleaf () and k = cleaf () in
  let body = cbody () in
  let none node = (node, ([], []), [], []) in
  let parts node p = (node, p, [], []) in
  [
    none (C.Expr.Int 1L);
    none (C.Expr.Float 1.5);
    none (C.Expr.Bool true);
    none (C.Expr.Text "t");
    none C.Expr.Unit;
    (C.Expr.Local 1, ([], []), [ 1 ], []);
    (C.Expr.Address 1, ([], []), [ 1 ], []);
    parts (C.Expr.Deref a) ([ a ], []);
    parts (C.Expr.Call { fn = "f"; args = [ a; c ]; from = None }) ([ a; c ], []);
    parts (C.Expr.Call_value { fn = a; args = [ c; k ] }) ([ a; c; k ], []);
    parts (C.Expr.Runtime { fn = Cgt.Runtime.Print; args = [ a; c ] }) ([ a; c ], []);
    parts (C.Expr.Math { fn = Cgt.Math.Bit_and; args = [ a; c ] }) ([ a; c ], []);
    parts (C.Expr.Foreign_call { thunk = "f.ffi"; args = [ a; c ] }) ([ a; c ], []);
    parts (C.Expr.Binary { op = C.Expr.Add; left = a; right = c }) ([ a; c ], []);
    parts (C.Expr.Flip a) ([ a ], []);
    parts (C.Expr.Convert a) ([ a ], []);
    (C.Expr.Expand { label = 1; body; result = Some 2 }, ([], [ body ]), [ 1; 2 ], [ 1; 2 ]);
    parts (C.Expr.Record [ (0, a); (1, c) ]) ([ a; c ], []);
    parts (C.Expr.Member { value = a; index = 0 }) ([ a ], []);
    parts (C.Expr.Case { index = 0; payload = a }) ([ a ], []);
    parts (C.Expr.Payload { value = a; index = 0 }) ([ a ], []);
    parts (C.Expr.Offset { base = a; within = C.Ty.I64; path = [] }) ([ a ], []);
    parts (C.Expr.Take { address = a; layout = "l" }) ([ a ], []);
    parts (C.Expr.Copy { value = a; layout = "l" }) ([ a ], []);
    parts (C.Expr.Box { value = a; layout = "l" }) ([ a ], []);
    none (C.Expr.Layout "l");
    none (C.Expr.Function "f");
    none (C.Expr.Global "g");
    parts (C.Expr.Snapshot a) ([ a ], []);
    (C.Expr.Escape { value = a; layout = "l"; exit = Some 3 }, ([ a ], []), [ 3 ], []);
    (C.Expr.Make_list { list = 1; body }, ([], [ body ]), [ 1 ], [ 1 ]);
    (* The value runs before the list makes room for it. *)
    parts (C.Expr.Push { list = a; value = c; stride = 8; layout = Some "l" }) ([ c; a ], []);
    (C.Expr.Held { id = 1; scope = 2; value = a; layout = "l" }, ([ a ], []), [ 1; 2 ], [ 1 ]);
  ]

let cgt_stat_samples () =
  let a = cleaf () and c = cleaf () and k = cleaf () in
  let b1 = cbody () and b2 = cbody () in
  let place = { C.Expr.local = 1; deref = false; ty = C.Ty.I64; path = [] } in
  let none s ids binds = (s, ([], []), ids, binds) in
  let parts s p = (s, p, [], []) in
  [
    (C.Stat.Let { id = 1; value = a }, ([ a ], []), [ 1 ], [ 1 ]);
    (C.Stat.Hold { id = 1; scope = 2; value = a; layout = "l" }, ([ a ], []), [ 1; 2 ], [ 1 ]);
    (C.Stat.Scope { id = 1; body = b1 }, ([], [ b1 ]), [ 1 ], [ 1 ]);
    (C.Stat.Assign { place; value = a }, ([ a ], []), [ 1 ], []);
    parts (C.Stat.Eval a) ([ a ], []);
    parts (C.Stat.Return a) ([ a ], []);
    parts (C.Stat.If { cond = a; body = b1 }) ([ a ], [ b1 ]);
    (C.Stat.Repeat { count = a; pass = Some 1; independent = false; at = None; body = b1 }, ([ a ], [ b1 ]), [ 1 ], [ 1 ]);
    parts (C.Stat.While { cond = a; body = b1 }) ([ a ], [ b1 ]);
    parts (C.Stat.Switch { value = a; cases = [ (0, b1); (1, b2) ] }) ([ a ], [ b1; b2 ]);
    none (C.Stat.Leave 1) [ 1 ] [];
    parts (C.Stat.Store { address = a; value = c }) ([ a; c ], []);
    parts (C.Stat.Overwrite { address = a; value = c; layout = "l"; setters = false }) ([ a; c ], []);
    parts (C.Stat.Place { address = a; value = c; layout = "l" }) ([ a; c ], []);
    none (C.Stat.Reserve { id = 1; scope = 2; ty = C.Ty.I64; layout = "l" }) [ 1; 2 ] [ 1 ];
    ( C.Stat.Spawn
        { task = 1; scope = 2; thunk = "t"; frame = C.Ty.I64; args = [ a; c; k ]; dest = Some 3; layout = "l"; island = None },
      ([ a; c; k ], []),
      [ 1; 2; 3 ],
      [ 1; 3 ] );
    none (C.Stat.Join 1) [ 1 ] [];
  ]

let same_list a b = List.length a = List.length b && List.for_all2 ( == ) a b

let same_parts (es, bs) (es', bs') = same_list es es' && same_list bs bs'

(* What a one-level rewrite visits, in the order it visits it, and whether
   the rebuilt node is made of what the rewrite gave back. *)
let mapped map_parts parts node =
  let seen_e = ref [] and seen_b = ref [] in
  let me x =
    seen_e := x :: !seen_e;
    cleaf ()
  in
  let ms b =
    seen_b := b :: !seen_b;
    cbody ()
  in
  let rebuilt = map_parts me ms node in
  let visited = (List.rev !seen_e, List.rev !seen_b) in
  (visited, parts rebuilt)

let cgt check =
  let samples = cgt_samples () in
  check "every CGT expression constructor has a sample" (tags (fun (n, _, _, _) -> cgt_tag n) cgt_count samples);
  List.iter
    (fun (node, expected, ids, binds) ->
      let e = { C.Expr.node; ty = C.Ty.I64 } in
      let name = Printf.sprintf "Cgt.Traverse on expression constructor %d" (cgt_tag node) in
      check (name ^ ": parts") (same_parts (CP.expr_parts e) expected);
      let visited, rebuilt = mapped CP.map_expr_parts CP.expr_parts e in
      check (name ^ ": map visits its parts in order") (same_parts visited expected);
      check (name ^ ": map rebuilds every part")
        (List.length (fst rebuilt) = List.length (fst expected)
        && List.length (snd rebuilt) = List.length (snd expected)
        && not (List.exists (fun x -> List.memq x (fst expected)) (fst rebuilt))
        && not (List.exists (fun b -> List.memq b (snd expected)) (snd rebuilt)));
      check (name ^ ": ids") (CP.expr_ids e = ids);
      check (name ^ ": the ids it defines") (CP.expr_binds e = binds);
      check (name ^ ": a rename maps each id and keeps the parts")
        (let r = CP.renamed_expr (fun i -> i + 100) e in
         CP.expr_ids r = List.map (fun i -> i + 100) ids && same_parts (CP.expr_parts r) expected))
    samples;
  let stats = cgt_stat_samples () in
  check "every CGT statement constructor has a sample" (tags (fun (s, _, _, _) -> cgt_stat_tag s) cgt_stat_count stats);
  List.iter
    (fun (s, expected, ids, binds) ->
      let name = Printf.sprintf "Cgt.Traverse on statement constructor %d" (cgt_stat_tag s) in
      check (name ^ ": parts") (same_parts (CP.stat_parts s) expected);
      let visited, rebuilt = mapped CP.map_stat_parts CP.stat_parts s in
      check (name ^ ": map visits its parts in order") (same_parts visited expected);
      check (name ^ ": map rebuilds every part")
        (List.length (fst rebuilt) = List.length (fst expected)
        && List.length (snd rebuilt) = List.length (snd expected)
        && not (List.exists (fun x -> List.memq x (fst expected)) (fst rebuilt))
        && not (List.exists (fun b -> List.memq b (snd expected)) (snd rebuilt)));
      check (name ^ ": ids") (CP.stat_ids s = ids);
      check (name ^ ": the ids it defines") (CP.stat_binds s = binds);
      check (name ^ ": a rename maps each id and keeps the parts")
        (let r = CP.renamed_stat (fun i -> i + 100) s in
         CP.stat_ids r = List.map (fun i -> i + 100) ids && same_parts (CP.stat_parts r) expected))
    stats;
  (* [CP.expanded] writes out every new list, push, held value and loop
     with a step between passes, wherever it sits, so a pass that reads
     expanded code (Interleave, Cgt.Traverse's measures) meets none of
     them. Every part of each sample is replaced by a new list, and every
     body by one that evaluates a new list, so the check covers each
     constructor as the holder of one, in an operand and in a body. *)
  let next = ref 1000 in
  let fresh () =
    incr next;
    !next
  in
  let unexpanded =
    CP.exists_in
      ~expr:(fun e ->
        match e.C.Expr.node with
        | C.Expr.Make_list _ | C.Expr.Push _ | C.Expr.Held _ -> true
        | _ -> false)
      ~stat:(function C.Stat.Repeat { pass = Some _; _ } -> true | _ -> false)
  in
  let made () = { C.Expr.node = C.Expr.Make_list { list = 1; body = cbody () }; ty = C.Ty.Handle } in
  let held_body _ = [ C.Stat.Eval (made ()) ] in
  List.iter
    (fun (node, _, _, _) ->
      let e = CP.map_expr_parts (fun _ -> made ()) held_body { C.Expr.node; ty = C.Ty.I64 } in
      check
        (Printf.sprintf "Cgt.Traverse.expanded writes out expression constructor %d" (cgt_tag node))
        (not (unexpanded (CP.expanded ~fresh [ C.Stat.Eval e ]))))
    (cgt_samples ());
  List.iter
    (fun (s, _, _, _) ->
      let s = CP.map_stat_parts (fun _ -> made ()) held_body s in
      check
        (Printf.sprintf "Cgt.Traverse.expanded writes out statement constructor %d" (cgt_stat_tag s))
        (not (unexpanded (CP.expanded ~fresh [ s ]))))
    (cgt_stat_samples ());
  (* A walk reaches every node once, outermost first. *)
  let inner = cleaf () in
  let body = [ C.Stat.If { cond = inner; body = [ C.Stat.Eval { inner with C.Expr.node = C.Expr.Deref inner } ] } ] in
  let order = ref [] in
  CP.walk_stats
    (fun e -> order := `E (cgt_tag e.C.Expr.node) :: !order)
    (fun s -> order := `S (cgt_stat_tag s) :: !order)
    body;
  check "Cgt.Traverse.walk_stats visits every node outermost first"
    (List.rev !order = [ `S 6; `E 0; `S 4; `E 7; `E 0 ])

(* ---------------------------------------------------------------------- *)
(* The bodies of a program                                                *)
(* ---------------------------------------------------------------------- *)

(* [decl_tag] numbers the declaration forms, each body form of a verb and a
   subscript apart, so a new form of [Decl.node] or [Decl.body] does not
   compile here until it has a number, and [bodies] then fails until it has
   a sample that states whether Tst.Bodies gives it a body. *)
let decl_tag : T.Decl.node -> int = function
  | T.Decl.Type _ -> 0
  | T.Decl.Alias _ -> 1
  | T.Decl.Constant _ -> 2
  | T.Decl.Verb { body = T.Decl.Checked _; _ } -> 3
  | T.Decl.Verb { body = T.Decl.Per_instance; _ } -> 4
  | T.Decl.Verb { body = T.Decl.Foreign _; _ } -> 5
  | T.Decl.Subscript { value = Some _; _ } -> 6
  | T.Decl.Subscript { value = None; _ } -> 7
  | T.Decl.Enum_map _ -> 8

let decl_count = 9

module B = Tst.Bodies

(* Whether two codes are the same nodes, by identity. *)
let same_code a b =
  match (a, b) with
  | B.Block x, B.Block y -> x == y
  | B.Value x, B.Value y -> x == y
  | B.Entries xs, B.Entries ys -> List.length xs = List.length ys && List.for_all2 (fun (_, x) (_, y) -> x == y) xs ys
  | _ -> false

(* One declaration of each form, with the code Tst.Bodies gives it: none for
   a form that holds no code of its own. *)
let decl_samples () =
  let signature = Tst.Intrinsics.negate_signature in
  let body = block () and place = leaf () and value = leaf () in
  let entries = [ ("a", leaf ()); ("b", leaf ()) ] in
  let foreign =
    { T.Foreign.symbol = "zane_f"; package = "p"; access = T.Foreign.Pure; c_function = C_interface.Void }
  in
  [
    (T.Decl.Type { name = "T"; params = []; reference = false; definition = T.Decl.Struct [] }, None);
    (T.Decl.Alias { name = "A"; params = []; target = Tst.Ty.Error }, None);
    (T.Decl.Constant { name = "c"; ty = Tst.Ty.Error; value; export = None }, Some (B.Value value));
    (T.Decl.Verb { signature; body = T.Decl.Checked { params = []; body } }, Some (B.Block body));
    (T.Decl.Verb { signature; body = T.Decl.Per_instance }, None);
    (T.Decl.Verb { signature; body = T.Decl.Foreign foreign }, None);
    (T.Decl.Subscript { signature; params = []; value = Some place }, Some (B.Value place));
    (T.Decl.Subscript { signature; params = []; value = None }, None);
    ( T.Decl.Enum_map { enum = Tst.Ty.Error; property = "p"; ty = Tst.Ty.Error; entries },
      Some (B.Entries entries) );
  ]

let bodies check =
  let samples = decl_samples () in
  check "every declaration form has a sample" (tags (fun (n, _) -> decl_tag n) decl_count samples);
  let decls = List.mapi (fun id (node, _) -> { T.Decl.id; span; node }) samples in
  List.iter2
    (fun (d : T.Decl.t) (_, expected) ->
      let got = Option.map B.code (B.of_decl d) in
      check
        (Printf.sprintf "Tst.Bodies.of_decl on declaration form %d" (decl_tag d.T.Decl.node))
        (match (got, expected) with Some g, Some e -> same_code g e | None, None -> true | _ -> false))
    decls samples;
  (* The declarations' bodies come first, in the order declared, then each
     instance with its wrapper, then each default. *)
  let instance_body = block () and default = leaf () in
  let instance =
    {
      T.Instance.decl = 4;
      signature = Tst.Intrinsics.negate_signature;
      args = [];
      params = [];
      body = T.Instance.Block instance_body;
      provenance = Tst.Provenance.Plain;
    }
  in
  (* A generic subscript's instance holds its place, as a declared
     subscript does, and its body is that place. *)
  let place = leaf () in
  let subscript = B.of_instance { instance with T.Instance.body = T.Instance.Place place } in
  check "Tst.Bodies.of_instance gives a subscript's instance its place"
    ((match subscript.B.form with B.Subscript _ -> true | _ -> false) && same_code (B.code subscript) (B.Value place));
  let program =
    {
      T.Program.packages = [ { T.Package.name = "p"; decls } ];
      instances = [ instance ];
      defaults = [ { T.Defaults.decl = 3; args = []; values = [ (0, default) ] } ];
      exports = [];
      export_lines = [];
      startups = [];
      comptime = [];
      types = Tst.Types.create (Hashtbl.create 1);
    }
  in
  let all = B.all program in
  check "Tst.Bodies.all lists the declarations' bodies, then the instances, then the defaults"
    (List.map (fun (b : B.t) -> b.B.decl) all = [ 2; 3; 6; 8; 4; 3 ]);
  check "Tst.Bodies.all gives an instance its wrapper"
    (List.exists (fun (b : B.t) -> match b.B.instance with Some i -> i == instance | None -> false) all);
  check "Tst.Bodies.all gives a default its value"
    (List.exists (fun (b : B.t) -> same_code (B.code b) (B.Value default)) all);
  check "Tst.Bodies.verbs keeps the verbs' bodies"
    (List.map (fun (b : B.t) -> b.B.decl) (B.verbs all) = [ 3; 4 ]);
  check "Tst.Bodies.signed keeps the verbs' and subscripts' bodies"
    (List.map (fun (b : B.t) -> b.B.decl) (B.signed all) = [ 3; 6; 4 ])

(* Tst.Bindings: one verb body holding every binding form, and the row
   the table gives each local. *)
let bindings check =
  let module Bi = Tst.Bindings in
  let next = ref 100 in
  let local ?(ty = Tst.Ty.Error) name =
    incr next;
    { T.Local.id = !next; name; ty; span }
  in
  let expr node = { T.Expr.node; ty = Tst.Ty.Error; span } in
  let stat node = { T.Stat.node; span } in
  let this = local "this" and owner = local ~ty:(Tst.Ty.Roaming Tst.Ty.Error) "owner" in
  let lent = local ~ty:(Tst.Ty.Reference Tst.Ty.Error) "lent" in
  let declared = local "declared" and arg_binder = local "it" and handler_binder = local "failure" in
  let pattern_binder = local "payload" and lambda_this = local "self" and lambda_param = local "y" in
  let param index l = { T.Parameter.param = Tst.Signature.param l.T.Local.name l.T.Local.ty; index; local = l; subject = index = 0 } in
  let block_arg = { T.Block.binder = Some arg_binder; stats = []; span } in
  let handler = { T.Handler.binder = Some handler_binder; body = block (); ok = Tst.Ty.Error; span } in
  let call = expr (T.Expr.Call { callee = verb; args = [ T.Arg.Block block_arg ]; handler = Some handler }) in
  let arm =
    { T.Arm.patterns = [ { T.Pattern.binder = Some pattern_binder; case = "c"; span } ]; body = block (); span }
  in
  let match_ = expr (T.Expr.Match { scrutinees = [ leaf () ]; arms = [ arm ]; handler = None }) in
  let lambda_ty = Tst.Ty.Verb { this_ = Some Tst.Ty.Error; params = [ Tst.Ty.Error ]; ret = Tst.Ty.Error; abort = None; is_mut = false } in
  let lambda =
    { (expr (T.Expr.Lambda { params = [ lambda_this; lambda_param ]; body = block () })) with T.Expr.ty = lambda_ty }
  in
  let body =
    {
      T.Block.binder = None;
      stats =
        [ stat (T.Stat.Let { local = declared; value = leaf () }); stat (T.Stat.Expr call); stat (T.Stat.Expr match_); stat (T.Stat.Expr lambda) ];
      span;
    }
  in
  let params = [ param 0 this; param 1 owner; param 2 lent ] in
  let decl = { T.Decl.id = 7; span; node = T.Decl.Verb { signature = Tst.Intrinsics.negate_signature; body = T.Decl.Checked { params; body } } } in
  let program =
    {
      T.Program.packages = [ { T.Package.name = "p"; decls = [ decl ] } ];
      instances = [];
      defaults = [];
      exports = [];
      export_lines = [];
      startups = [];
      comptime = [];
      types = Tst.Types.create (Hashtbl.create 1);
    }
  in
  let table = Bi.of_program program in
  let row name l expected =
    check (Printf.sprintf "Tst.Bindings gives %s its row" name)
      (match Hashtbl.find_opt table l.T.Local.id with Some r -> r.Bi.kind = expected && r.Bi.body = 7 | None -> false)
  in
  row "the subject" this (Bi.Param { index = 0; subject = true });
  row "a `^T` parameter" owner (Bi.Param { index = 1; subject = false });
  row "an `&T` parameter" lent (Bi.Param { index = 2; subject = false });
  row "a `let` local" declared Bi.Let;
  row "a block argument's binder" arg_binder Bi.Block_binder;
  row "a handler's binder" handler_binder Bi.Handler_binder;
  row "a pattern's binder" pattern_binder Bi.Pattern_binder;
  row "a lambda's subject" lambda_this (Bi.Lambda_param { index = 0; subject = true });
  row "a lambda's parameter" lambda_param (Bi.Lambda_param { index = 1; subject = false });
  check "Tst.Bindings gives each local a mode from its type"
    (Bi.mode this = Bi.Bare && Bi.mode owner = Bi.Roaming && Bi.mode lent = Bi.Reference);
  check "Tst.Bindings.bound_by lists the locals a call's own node binds"
    (List.map (fun (l : T.Local.t) -> l.T.Local.id) (Bi.bound_by call) = [ handler_binder.T.Local.id; arg_binder.T.Local.id ]);
  check "Tst.Bindings has a row for every local"
    (Hashtbl.length table = 9)

(* ---------------------------------------------------------------------- *)
(* The flow analyses' coverage of the shared walk's events                *)
(* ---------------------------------------------------------------------- *)

let tst_name : T.Expr.node -> string = function
  | T.Expr.Integer_lit _ -> "Integer_lit"
  | T.Expr.Decimal_lit _ -> "Decimal_lit"
  | T.Expr.Text_lit _ -> "Text_lit"
  | T.Expr.Bool_lit _ -> "Bool_lit"
  | T.Expr.Array_lit _ -> "Array_lit"
  | T.Expr.Map_lit _ -> "Map_lit"
  | T.Expr.Var _ -> "Var"
  | T.Expr.Type_arg _ -> "Type_arg"
  | T.Expr.Enum_member _ -> "Enum_member"
  | T.Expr.Case _ -> "Case"
  | T.Expr.Construct _ -> "Construct"
  | T.Expr.Construct_fields _ -> "Construct_fields"
  | T.Expr.Field _ -> "Field"
  | T.Expr.Case_read _ -> "Case_read"
  | T.Expr.Map_read _ -> "Map_read"
  | T.Expr.Subscript _ -> "Subscript"
  | T.Expr.Init _ -> "Init"
  | T.Expr.Spawn _ -> "Spawn"
  | T.Expr.Match _ -> "Match"
  | T.Expr.Call _ -> "Call"
  | T.Expr.Call_value _ -> "Call_value"
  | T.Expr.Op _ -> "Op"
  | T.Expr.Flip _ -> "Flip"
  | T.Expr.Coerce _ -> "Coerce"
  | T.Expr.Lambda _ -> "Lambda"
  | T.Expr.Invalid -> "Invalid"
  | T.Expr.Foreign_global _ -> "Foreign_global"
  | T.Expr.Comptime _ -> "Comptime"
  | T.Expr.Coerce_elements _ -> "Coerce_elements"

let tst_stat_name : T.Stat.node -> string = function
  | T.Stat.Expr _ -> "Expr"
  | T.Stat.Spawn _ -> "Spawn"
  | T.Stat.Let _ -> "Let"
  | T.Stat.Assign _ -> "Assign"
  | T.Stat.Abort _ -> "Abort"
  | T.Stat.Return _ -> "Return"
  | T.Stat.Resolve _ -> "Resolve"

(* Each flow analysis states, for every constructor whose nodes produce
   events on the shared walk, whether its hooks act on them or why they do
   not concern it (Flow.coverage). A node produces events when it has parts,
   which the walk visits, or reads a local; every statement produces
   events. The samples above cover every constructor, so a new constructor
   fails here until every flow analysis lists it. *)
let coverage check =
  let names l = List.sort_uniq compare (List.map fst l) in
  let exprs =
    List.sort_uniq compare
      (List.filter_map
         (fun (node, parts) -> if parts <> [] || tst_tag node = tst_tag (T.Expr.Var (T.Name_ref.Local local)) then Some (tst_name node) else None)
         (tst_samples ()))
  in
  let stats = List.sort_uniq compare (List.map (fun (node, _) -> tst_stat_name node) (tst_stat_samples ())) in
  check "the event-producing expression constructors are named once each"
    (List.length exprs = List.length (List.filter (fun (_, parts) -> parts <> []) (tst_samples ())) + 1);
  List.iter
    (fun (analysis, (c : Tst__Flow.coverage)) ->
      check
        (Printf.sprintf "%s lists every event-producing expression constructor once" analysis)
        (names c.Tst__Flow.exprs = exprs && List.length c.Tst__Flow.exprs = List.length exprs);
      check
        (Printf.sprintf "%s lists every statement constructor once" analysis)
        (names c.Tst__Flow.stats = stats && List.length c.Tst__Flow.stats = List.length stats);
      check
        (Printf.sprintf "%s gives a reason for every constructor it leaves out" analysis)
        (List.for_all
           (function _, Tst__Flow.Irrelevant why -> String.trim why <> "" | _, Tst__Flow.Acts -> true)
           (c.Tst__Flow.exprs @ c.Tst__Flow.stats)))
    [
      ("moves", Tst__Moves.coverage);
      ("references", Tst__References.coverage);
      ("read_only", Tst__Read_only.coverage);
      ("scopes", Tst__Scopes.coverage);
    ]

let run check =
  tst check;
  bodies check;
  bindings check;
  coverage check;
  cgt check
