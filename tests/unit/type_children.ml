(* Tst.Ty.components, the one list of the types and numbers a type directly
   holds, on one type of each constructor: its components are exactly the
   type's parts, in written order. Every part is a value of its own,
   compared by identity, so a part left out, given twice or given out of
   order fails here rather than in a walk over types. [map_parts] rebuilds
   each sample from replacements in the same positions, and [zip] pairs a
   sample with itself and with no sample of another head. [tag] numbers
   the constructors of [Ty.t] and [Ty.concept]; it matches every one, so a
   new constructor does not compile here until it has a number, and [tags]
   then fails until it has a sample. *)

module Ty = Tst.Ty

let tag : Ty.t -> int = function
  | Ty.Named _ -> 0
  | Ty.Intrinsic _ -> 1
  | Ty.Reference _ -> 2
  | Ty.Roaming _ -> 3
  | Ty.Concept Ty.Integer_lit -> 4
  | Ty.Concept Ty.Decimal_lit -> 5
  | Ty.Concept Ty.Text_lit -> 6
  | Ty.Concept (Ty.Array_lit _) -> 7
  | Ty.Concept (Ty.Mixed_lit _) -> 8
  | Ty.Concept (Ty.Map_lit _) -> 9
  | Ty.Concept (Ty.Block _) -> 10
  | Ty.Concept Ty.Block_arg -> 11
  | Ty.Concept Ty.Type_value -> 12
  | Ty.Verb _ -> 13
  | Ty.Param _ -> 14
  | Ty.Veiled _ -> 15
  | Ty.Error -> 16
  | Ty.Concept (Ty.Mixed_map_lit _) -> 17

let count = 18

(* A type of its own, told apart from every other by identity. *)
let leaf () = Ty.Param (Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind)

let number () = Ty.Number_param (Ty.fresh_param Test_params.counter ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind)

let same_arg a b =
  match (a, b) with
  | Ty.Type x, Ty.Type y -> x == y
  | Ty.Number x, Ty.Number y -> x == y
  | (Ty.Type _ | Ty.Number _), _ -> false

let same_args a b = List.compare_lengths a b = 0 && List.for_all2 same_arg a b

(* One type of each constructor, with the components it is made of. *)
let samples () =
  let t () = Ty.Type (leaf ()) in
  let n () = Ty.Number (number ()) in
  let ty = function Ty.Type x -> x | Ty.Number _ -> invalid_arg "ty" in
  let num = function Ty.Number x -> x | Ty.Type _ -> invalid_arg "num" in
  let id = { Ty.package = "p"; name = "Box" } in
  let named =
    let a, b, c = (t (), n (), t ()) in
    (Ty.Named (id, [ a; b; c ]), [ a; b; c ])
  in
  let intrinsic =
    let a, b = (t (), n ()) in
    (Ty.prim_ty Tst.Intrinsic.Array ~args:[ a; b ], [ a; b ])
  in
  let one f =
    let a = t () in
    (f (ty a), [ a ])
  in
  let array =
    let a, b = (t (), n ()) in
    (Ty.Concept (Ty.Array_lit (ty a, num b)), [ a; b ])
  in
  let mixed =
    let a, b = (t (), n ()) in
    (Ty.Concept (Ty.Mixed_lit (ty a, num b)), [ a; b ])
  in
  let map =
    let k, v = (t (), t ()) in
    (Ty.Concept (Ty.Map_lit (ty k, ty v)), [ k; v ])
  in
  let mixed_map =
    let k, v = (t (), t ()) in
    (Ty.Concept (Ty.Mixed_map_lit (ty k, ty v)), [ k; v ])
  in
  let verb =
    let s, p, q, r, a = (t (), t (), t (), t (), t ()) in
    ( Ty.Verb { this_ = Some (ty s); params = [ ty p; ty q ]; ret = ty r; abort = Some (ty a); is_mut = true },
      [ s; p; q; r; a ] )
  in
  let none t = (t, []) in
  [
    named;
    intrinsic;
    one (fun x -> Ty.Reference x);
    one (fun x -> Ty.Roaming x);
    none (Ty.Concept Ty.Integer_lit);
    none (Ty.Concept Ty.Decimal_lit);
    none (Ty.Concept Ty.Text_lit);
    array;
    mixed;
    map;
    mixed_map;
    one (fun x -> Ty.Concept (Ty.Block x));
    none (Ty.Concept Ty.Block_arg);
    none (Ty.Concept Ty.Type_value);
    verb;
    none (leaf ());
    none (Ty.Veiled (Ty.fresh_param Test_params.counter ~name:"V" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind));
    none Ty.Error;
  ]

let tags samples = List.sort compare (List.map (fun (t, _) -> tag t) samples) = List.init count Fun.id

let types args = List.filter_map (function Ty.Type x -> Some x | Ty.Number _ -> None) args
let numbers args = List.filter_map (function Ty.Number x -> Some x | Ty.Type _ -> None) args

let run check =
  let samples = samples () in
  check "every constructor of Ty.t and Ty.concept has a sample" (tags samples);
  List.iter
    (fun (t, expected) ->
      let name = Printf.sprintf "Ty.components on constructor %d" (tag t) in
      check (name ^ ": components") (same_args (Ty.components t) expected);
      check (name ^ ": children") (same_args (List.map (fun x -> Ty.Type x) (Ty.children t)) (List.map (fun x -> Ty.Type x) (types expected)));
      check (name ^ ": numbers")
        (List.compare_lengths (Ty.numbers t) (numbers expected) = 0
        && List.for_all2 ( == ) (Ty.numbers t) (numbers expected));
      (* Each part replaced by a part of its own, in its position. *)
      let replaced = List.map (function Ty.Type _ -> Ty.Type (leaf ()) | Ty.Number _ -> Ty.Number (number ())) expected in
      let pairs = List.combine expected replaced in
      let find a = snd (List.find (fun (x, _) -> same_arg x a) pairs) in
      let rebuilt =
        Ty.map_parts
          ~ty:(fun x -> match find (Ty.Type x) with Ty.Type y -> y | Ty.Number _ -> x)
          ~number:(fun n -> match find (Ty.Number n) with Ty.Number m -> m | Ty.Type _ -> n)
          t
      in
      check (name ^ ": map_parts keeps the head") (tag rebuilt = tag t && Ty.zip t rebuilt <> None);
      (* [zip] puts each part of its first type on the left and the part of
         its second type in the same position on the right. *)
      (match Ty.zip t rebuilt with
      | Some (ts, ns) ->
          check (name ^ ": zip pairs each part with its replacement")
            (List.for_all2 ( == ) (List.map fst ts) (Ty.children t)
            && List.for_all2 ( == ) (List.map snd ts) (Ty.children rebuilt)
            && List.for_all2 ( == ) (List.map fst ns) (Ty.numbers t)
            && List.for_all2 ( == ) (List.map snd ns) (Ty.numbers rebuilt))
      | None -> check (name ^ ": zip pairs each part with its replacement") false);
      check (name ^ ": map_parts replaces every part in its position") (same_args (Ty.components rebuilt) replaced);
      (match Ty.zip t t with
      | Some (ts, ns) ->
          check (name ^ ": zip pairs a type with itself")
            (List.for_all (fun (a, b) -> a == b) ts
            && List.for_all (fun (a, b) -> a == b) ns
            && List.map fst ts = Ty.children t
            && List.map fst ns = Ty.numbers t)
      | None -> check (name ^ ": zip pairs a type with itself") false);
      List.iter
        (fun (u, _) ->
          if tag u <> tag t then
            check (Printf.sprintf "%s: zip refuses constructor %d" name (tag u)) (Ty.zip t u = None))
        samples)
    samples;
  (* For two types of one constructor whose heads differ in one field,
     [zip] returns [None]; for the base type with itself, it pairs the
     parts. *)
  let x = leaf () and y = leaf () in
  let box = { Ty.package = "p"; name = "Box" } and bag = { Ty.package = "p"; name = "Bag" } in
  let other_package = { Ty.package = "q"; name = "Box" } in
  let intrinsic ?(namespace = "primitives") ?(name = "List") args = Ty.Intrinsic { namespace; name; args } in
  let verb ?this_ ?abort ?(is_mut = false) params = Ty.Verb { this_; params; ret = y; abort; is_mut } in
  let p1 = Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind and p2 = Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let n1 = Ty.Known 1 in
  List.iter
    (fun (what, a, b) ->
      check ("Ty.zip accepts the base of: " ^ what) (Ty.zip a a <> None);
      check ("Ty.zip refuses " ^ what) (Ty.zip a b = None))
    [
      ("Named types with different identifiers", Ty.Named (box, [ Ty.Type x ]), Ty.Named (bag, [ Ty.Type x ]));
      ("Named types from different packages", Ty.Named (box, [ Ty.Type x ]), Ty.Named (other_package, [ Ty.Type x ]));
      ("Named types with different argument counts", Ty.Named (box, [ Ty.Type x ]), Ty.Named (box, [ Ty.Type x; Ty.Type y ]));
      ("a type argument against a number argument", Ty.Named (box, [ Ty.Type x ]), Ty.Named (box, [ Ty.Number n1 ]));
      ("Intrinsic types with different names", intrinsic [ Ty.Type x ], intrinsic ~name:"ListRef" [ Ty.Type x ]);
      ("Intrinsic types with different namespaces", intrinsic [ Ty.Type x ], intrinsic ~namespace:"runtime" [ Ty.Type x ]);
      ("Intrinsic types with different argument counts", intrinsic [ Ty.Type x ], intrinsic [ Ty.Type x; Ty.Type y ]);
      ("Intrinsic types with a type against a number", intrinsic [ Ty.Type x ], intrinsic [ Ty.Number n1 ]);
      ("function types with different parameter counts", verb [ x ], verb [ x; x ]);
      ("a function type with a subject against one without", verb [ x ], verb ~this_:x [ x ]);
      ("a function type with an abort type against one without", verb [ x ], verb ~abort:x [ x ]);
      ("a mut function type against one that is not", verb [ x ], verb ~is_mut:true [ x ]);
      ("different parameters", Ty.Param p1, Ty.Param p2);
      ("different veiled parameters", Ty.Veiled p1, Ty.Veiled p2);
    ];
  (* The deep walks visit a type before its children, children in written
     order. *)
  let a = leaf () and b = leaf () and c = leaf () in
  let inner = Ty.Reference b in
  let outer = Ty.Verb { this_ = None; params = [ a; inner ]; ret = c; abort = None; is_mut = false } in
  let order = ref [] in
  Ty.iter (fun x -> order := x :: !order) outer;
  check "Ty.iter visits a type first, then its children in written order"
    (List.length !order = 5 && List.for_all2 ( == ) (List.rev !order) [ outer; a; inner; b; c ]);
  let folded = List.rev (Ty.fold (fun seen x -> x :: seen) [] outer) in
  check "Ty.fold visits as Ty.iter does"
    (List.length folded = 5 && List.for_all2 ( == ) folded [ outer; a; inner; b; c ]);
  check "Ty.exists reaches a nested type" (Ty.exists (fun x -> x == b) outer);
  (* A block's type argument counts toward a type's size, as every other
     component does. *)
  check "Ty.size counts a block's type argument"
    (Ty.size (Ty.Concept (Ty.Block (Ty.Reference Ty.i64_primitive))) = 3);
  (* Parameters come out in the order they are written, a number argument
     before a type argument that follows it. *)
  let p = Ty.fresh_param Test_params.counter ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind and q = Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let id = { Ty.package = "p"; name = "Box" } in
  check "Ty.free_params keeps written order across numbers and types"
    (List.map (fun (x : Ty.param) -> x.Ty.id) (Ty.free_params (Ty.Named (id, [ Ty.Number (Ty.Number_param p); Ty.Type (Ty.Param q) ])))
    = [ p.Ty.id; q.Ty.id ])
