(* Tst.Types, the one owner of the members a value of a type holds and of
   each type's classification.

   [members] on one sample of each constructor of [Ty.t] and [Ty.concept],
   and of each form of definition: every member is a value of its own,
   compared by identity, so a member left out, given twice, given out of
   order or tagged wrongly fails here rather than in a walk. [tag] matches
   every constructor, so a new one does not compile here until it has a
   sample.

   The traversal: each type's members are expanded once however many paths
   reach it, [visit] sees the path it came by, and a growing type, which
   pass 3 would have rejected, stops the walk with an internal error rather
   than a false answer.

   One source: the checker and lowering read one table. A program is checked
   and lowered; the table lowering's state holds is the typed program's, the
   very value the checker classified with, and every declared type's
   reference flag in the typed tree (which the checker computed through the
   same table) agrees with what lowering reads from it. *)

module Ty = Tst.Ty
module Types = Tst.Types
module T = Tst.Nodes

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
let leaf () = Ty.Param (Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind)
let id name = { Ty.package = "app"; name }

let table entries =
  let infos = Hashtbl.create 8 in
  List.iter
    (fun (name, params, definition, reference) ->
      let tid = id name in
      Hashtbl.replace infos tid { Types.tid; decl = (); params; definition = Some definition; reference })
    entries;
  let t = Types.create infos in
  Types.freeze t;
  t

(* The members' tags and types, the types compared by identity. *)
let is (members : Types.member list) (expected : (Types.held * Ty.t) list) =
  List.length members = List.length expected
  && List.for_all2 (fun (m : Types.member) (h, x) -> m.Types.held = h && m.Types.ty == x) members expected

let constructors check =
  let types = table [] in
  let a = leaf () and b = leaf () and c = leaf () in
  let prim p args = Ty.prim_ty ~args p in
  let n = Ty.Number (Ty.Known 2) in
  let samples : (Ty.t * (Types.held * Ty.t) list) list =
    [
      (* A type nobody declared has only its arguments. *)
      (Ty.Named (id "Nowhere", [ Ty.Type a ]), [ (Types.Type_argument, a) ]);
      (prim Tst.Intrinsic.List [ Ty.Type a ], [ (Types.Element Types.List, a) ]);
      (Ty.Reference a, [ (Types.Referent, a) ]);
      (Ty.Roaming a, [ (Types.Owned, a) ]);
      (Ty.Concept Ty.Integer_lit, []);
      (Ty.Concept Ty.Decimal_lit, []);
      (Ty.Concept Ty.Text_lit, []);
      (Ty.Concept (Ty.Array_lit (a, Ty.Known 2)), [ (Types.Entry, a) ]);
      (Ty.Concept (Ty.Mixed_lit (a, Ty.Known 2)), [ (Types.Entry, a) ]);
      (Ty.Concept (Ty.Map_lit (a, b)), [ (Types.Entry, a); (Types.Entry, b) ]);
      (Ty.Concept (Ty.Mixed_map_lit (a, b)), [ (Types.Entry, a); (Types.Entry, b) ]);
      (Ty.Concept (Ty.Block a), [ (Types.Block_value, a) ]);
      (Ty.Concept Ty.Block_arg, []);
      (Ty.Concept Ty.Type_value, []);
      (* A function value captures nothing. *)
      (Ty.Verb { this_ = Some a; params = [ b ]; ret = c; abort = None; is_mut = false }, []);
      (leaf (), []);
      (Ty.Veiled (Ty.fresh_param Test_params.counter ~name:"V" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind), []);
      (Ty.Error, []);
    ]
  in
  let seen = Array.make count 0 in
  List.iter (fun (t, _) -> seen.(tag t) <- seen.(tag t) + 1) samples;
  check "Types.members has a sample of every constructor" (Array.for_all (fun k -> k > 0) seen);
  List.iter
    (fun (t, expected) ->
      check ("Types.members of " ^ Ty.to_string t) (is (Types.members types t) expected))
    samples;
  (* Each container's elements, and a worker pool's three types. *)
  List.iter
    (fun (name, args, expected) ->
      let t = prim name args in
      check ("Types.members of " ^ Ty.to_string t) (is (Types.members types t) expected))
    [
      (Tst.Intrinsic.List_ref, [ Ty.Type a ], [ (Types.Element Types.List_ref, a) ]);
      (Tst.Intrinsic.Array, [ Ty.Type a; n ], [ (Types.Element Types.Array, a) ]);
      (Tst.Intrinsic.Array_ref, [ Ty.Type a; n ], [ (Types.Element Types.Array_ref, a) ]);
      (Tst.Intrinsic.Worker_pool,
        [ Ty.Type a; Ty.Type b; Ty.Type c ],
        [ (Types.Pool_element, a); (Types.Pool_state, b); (Types.Pool_events, c) ] );
      (Tst.Intrinsic.I64, [], []);
    ]

let definitions check =
  let p = Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let i64 = Ty.i64_primitive and str = Ty.string_primitive in
  let types =
    table
      [
        ("S", [ p ], Types.Struct [ ("x", Ty.Param p); ("r", Ty.Reference (Ty.Named (id "R", []))) ], Some false);
        ("V", [], Types.Variant [ ("one", i64); ("two", str) ], Some false);
        ("D", [ p ], Types.Distinct (Ty.Param p), None);
        ("E", [], Types.Enum [ "a"; "b" ], Some false);
        ("R", [], Types.Struct [], Some true);
        ("H", [], Types.Handle { Tst.Handle.c_type = "FILE"; set = None; free = Some "fclose"; extern = None }, Some true);
        ( "C",
          [],
          Types.Handle
            { Tst.Handle.c_type = "log_t"; set = None; free = None; extern = Some { Tst.Handle.global = "log"; init = None } },
          Some true );
      ]
  in
  let s = Ty.Named (id "S", [ Ty.Type i64 ]) in
  (match Types.members types s with
  | [ { held = Types.Type_argument; ty = arg; _ }; { held = Types.Field "x"; ty = x; written = Ty.Param q }; { held = Types.Field "r"; ty = Ty.Reference _; _ } ] ->
      check "a struct's members: its arguments, then each field instantiated, with the type it writes"
        (arg == i64 && Ty.same x i64 && q == p)
  | _ -> check "a struct's members: its arguments, then each field instantiated, with the type it writes" false);
  check "a variant's members are its cases"
    (match Types.members types (Ty.Named (id "V", [])) with
    | [ { held = Types.Case "one"; _ }; { held = Types.Case "two"; _ } ] -> true
    | _ -> false);
  check "a distinct type's member is the type it wraps"
    (match Types.members types (Ty.Named (id "D", [ Ty.Type str ])) with
    | [ { held = Types.Type_argument; _ }; { held = Types.Wrapped; ty; _ } ] -> Ty.same ty str
    | _ -> false);
  check "an enum and a foreign handle hold nothing"
    (Types.members types (Ty.Named (id "E", [])) = [] && Types.members types (Ty.Named (id "H", [])) = []);
  (* What a type is. *)
  check "a `#` mould is a reference type and a plain one is not"
    (Types.is_reference types (Ty.Named (id "R", [])) && not (Types.is_reference types s));
  check "a distinct type is a reference type when the type it wraps is one"
    (Types.is_reference types (Ty.Named (id "D", [ Ty.Type (Ty.Named (id "R", [])) ]))
    && not (Types.is_reference types (Ty.Named (id "D", [ Ty.Type i64 ]))));
  check "an `&` is a reference, and a value type is a value"
    (Types.is_reference types (Ty.Reference i64) && Types.is_value types i64 && not (Types.is_value types (Ty.Reference i64)));
  check "an `#extern` type is a capability, and a handle is not"
    (Types.is_capability types (Ty.Named (id "C", [])) && not (Types.is_capability types (Ty.Named (id "H", []))));
  check "a distinct type's underlying type"
    (Ty.same (Types.underlying types (Ty.Named (id "D", [ Ty.Type s ]))) s);
  (* One declaration may appear on a chain of distinct types more than once,
     with different arguments: the chain ends where an instantiated type
     repeats, not where a declaration does. *)
  let twice x = Ty.Named (id "D", [ Ty.Type (Ty.Named (id "D", [ Ty.Type x ])) ]) in
  check "a distinct type of a distinct type of one declaration reaches the type both wrap"
    (Ty.same (Types.underlying types (twice s)) s);
  check "a distinct type of a distinct type of a reference type is a reference type"
    (Types.is_reference types (twice (Ty.Named (id "R", []))) && not (Types.is_reference types (twice i64)));
  (* The owning members of S: x, but not the `&` member r. *)
  check "a reference member is not an owning member"
    (List.map (Types.owning s) (Types.members types s) = [ false; true; false ])

let traversal check =
  let p = Ty.fresh_param Test_params.counter ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let i64 = Ty.i64_primitive in
  let pair e = Ty.prim_ty Tst.Intrinsic.Array ~args:[ Ty.Type e; Ty.Number (Ty.Known 2) ] in
  let types =
    table
      [
        (* Two fields of one type, and a type that holds itself. *)
        ("Two", [], Types.Struct [ ("a", Ty.Named (id "Leaf", [])); ("b", Ty.Named (id "Leaf", [])) ], Some false);
        ("Leaf", [], Types.Struct [ ("n", i64) ], Some false);
        ("Loop", [], Types.Struct [ ("next", Ty.prim_ty Tst.Intrinsic.List ~args:[ Ty.Type (Ty.Named (id "Loop", [])) ]) ], Some false);
        ("Grow", [ p ], Types.Struct [ ("more", Ty.Named (id "Grow", [ Ty.Type (pair (Ty.Param p)) ])) ], Some false);
      ]
  in
  let all _ (m : Types.member) = m.Types.held <> Types.Type_argument in
  let arrivals = ref [] in
  ignore
    (Types.find_map types ~follow:all
       (fun ~path t ->
         arrivals := (t, List.length path) :: !arrivals;
         None)
       (Ty.Named (id "Two", [])));
  let leaf = Ty.Named (id "Leaf", []) in
  check "the walk arrives at a type by every path, and expands it once"
    (List.length (List.filter (fun (t, _) -> Ty.same t leaf) !arrivals) = 2
    && List.length (List.filter (fun (t, _) -> Ty.same t i64) !arrivals) = 1);
  check "the walk sees the path it came by"
    (List.exists (fun (t, depth) -> Ty.same t i64 && depth = 2) !arrivals);
  check "a type that holds itself ends the walk"
    (Types.reached types ~follow:all (Ty.Named (id "Loop", [])) |> List.length = 2);
  (* Pass 3 may ask for the growth bound before it has defined every type;
     the bound [freeze] keeps counts every member defined by then. *)
  let infos = Hashtbl.create 2 in
  let info : unit Types.info = { tid = id "Late"; decl = (); params = []; definition = None; reference = Some false } in
  Hashtbl.replace infos info.tid info;
  let late = Types.create infos in
  let early = Types.growth_limit late in
  info.definition <- Some (Types.Struct (List.init 50 (fun k -> (Printf.sprintf "f%d" k, i64))));
  Types.freeze late;
  check "the growth bound counts the members defined before freeze, not when it was first asked for"
    (early = Ty.Growth.limit && Types.growth_limit late = Ty.Growth.limit + 50);
  check "a growing type stops the walk with an internal error"
    (match Types.exists types ~follow:all (fun _ -> false) (Ty.Named (id "Grow", [ Ty.Type i64 ])) with
    | _ -> false
    | exception Diagnostic.Internal _ -> true);
  (* One declaration may grow along a path as often as members pass it a
     larger argument that names no parameter: a long chain of such members,
     each its own declaration, is a checked program's, and the walk goes to
     its end. *)
  let hop t = Ty.Named (id "Hop", [ Ty.Type t ]) in
  let rec nest n t = if n = 0 then t else nest (n - 1) (pair t) in
  let levels = 40 in
  let level k = Ty.Named (id (Printf.sprintf "L%d" k), []) in
  let chain =
    table
      (( "Hop", [ p ], Types.Struct [ ("next", Ty.Param p) ], Some false )
      :: List.init levels (fun k ->
             let next = if k + 1 = levels then Ty.Named (id "End", []) else level (k + 1) in
             ( Printf.sprintf "L%d" k,
               [],
               Types.Struct [ ("tag", nest k i64); ("hop", hop (Ty.Named (id "Wrap", [ Ty.Type next; Ty.Type (nest k i64) ]))) ],
               Some false ))
      @ [ ("Wrap", [ p; Ty.fresh_param Test_params.counter ~name:"U" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind ], Types.Struct [ ("x", Ty.Param p) ], Some false) ])
  in
  check "a long chain of members with closed, ever larger arguments is walked to its end"
    (Types.exists chain ~follow:all (Ty.same (Ty.Named (id "End", []))) (level 0));
  check "that chain grows one declaration past the fixed limit of Ty.Growth"
    (match List.fold_left (fun path t -> Option.bind path (fun path -> Ty.Growth.step path t)) (Some Ty.Growth.start)
             (List.init levels (fun k -> hop (Ty.Named (id "Wrap", [ Ty.Type (level k); Ty.Type (nest k i64) ])))) with
    | None -> true
    | Some _ -> false)

(* Every declared type of a checked program, as a type with no arguments
   where it takes none. *)
let declared (p : T.Program.t) =
  List.concat_map
    (fun (pkg : T.Package.t) ->
      List.filter_map
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Type { name; params = []; reference; _ } ->
              Some (Ty.Named ({ Ty.package = pkg.T.Package.name; name }, []), reference)
          | _ -> None)
        pkg.T.Package.decls)
    p.T.Program.packages

let one_source check =
  List.iter
    (fun fixture ->
      match Tst.Assembly.assemble [ fixture ] with
      | Error _ -> check (fixture ^ " assembles") false
      | Ok packages -> (
          match Tst.check packages with
          | { Tst.Semantics.diagnostics = []; program } ->
              let st, _, _ =
                Cgt__Program.prepare ~library:false ~import_bodies:false
                  ~fixed_region:Cgt.Runtime.default_fixed_region ~program_write_backs:None program
              in
              check (fixture ^ ": lowering reads the checker's table") (st.Cgt__State.types == program.T.Program.types);
              let types = declared program in
              check (fixture ^ " declares types") (types <> []);
              List.iter
                (fun (t, reference) ->
                  check
                    (Printf.sprintf "%s: the checker and lowering agree that `%s` is %sa reference type" fixture
                       (Ty.to_string t) (if reference then "" else "not "))
                    (Types.is_reference st.Cgt__State.types t = reference))
                types
          | _ -> check (fixture ^ " checks cleanly") false))
    [ "../codegen/fixtures/distinctTypes"; "../codegen/fixtures/boxes" ]

let run check =
  constructors check;
  definitions check;
  traversal check;
  one_source check
