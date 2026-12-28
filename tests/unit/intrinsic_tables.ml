(* The intrinsic tables against what they describe: each intrinsic's row
   (Tst.Intrinsic) against its signature, and the runtime functions' rows
   (Cgt.Runtime.facts) against `type fn`, against each other and against
   the checker's `mut`. *)

open Support
module Ty = Tst.Ty
module S = Tst.Signature
module I = Tst.Intrinsic
module TIntrinsics = Tst.Intrinsics

(* Each intrinsic's row fits its signature: each index on the row names a
   parameter of the type the row gives it (a block, a function), every math function and
   machine operation has a row, and every primitive has one entry in
   [Intrinsics.types]. *)
let rows () =
  List.iter
    (fun (s : S.t) ->
      match s.S.owner with
      | S.Declared _ -> check (s.S.name ^ " is an intrinsic") false
      | S.Intrinsic r ->
          let name = r.I.spelling ^ " (" ^ s.S.name ^ ")" in
          let params = Array.of_list s.S.params in
          let n = Array.length params in
          let ty i = params.(i).S.ty in
          let block i = match ty i with Ty.Concept (Ty.Block t) -> Some t | _ -> None in
          List.iter
            (fun (i, passes) ->
              check (name ^ ": block " ^ string_of_int i ^ " is a parameter") (i >= 0 && i < n);
              if i >= 0 && i < n then
                check
                  (name ^ ": block " ^ string_of_int i ^ " takes what the row passes")
                  (match (block i, passes) with
                  | Some t, I.Passes_unit -> Ty.is_prim I.Unit t
                  | Some t, I.Pass_number -> Ty.is_prim I.I64 t
                  | Some t, I.Passes_argument j -> j >= 0 && j < n && j <> i && Ty.same t (ty j)
                  | None, _ -> false))
            r.I.blocks;
          List.iter
            (fun i ->
              check
                (name ^ ": parameter " ^ string_of_int i ^ " runs often and is a block or a function")
                (i >= 0 && i < n && match ty i with Ty.Concept (Ty.Block _) | Ty.Verb _ -> true | _ -> false))
            r.I.often;
          Array.iteri
            (fun i _ ->
              if block i <> None then
                check (name ^ ": block parameter " ^ string_of_int i ^ " has an entry") (List.mem_assoc i r.I.blocks))
            params;
          let supplied = List.length r.I.supplied in
          check (name ^ ": the supplied parameters fit") (supplied <= n);
          List.iteri
            (fun k _ ->
              let i = n - supplied + k in
              check
                (name ^ ": supplied parameter " ^ string_of_int i ^ " is a function")
                (i >= 0 && match ty i with Ty.Verb _ -> true | _ -> false))
            r.I.supplied;
          List.iteri
            (fun k what ->
              let i = n - supplied + k in
              let expected = match what with I.Test -> "test" | I.Publish_value -> "publish" | I.Position_index -> "index" in
              check (name ^ ": supplied parameter " ^ string_of_int i ^ " is " ^ expected)
                (i >= 0 && params.(i).S.name = expected))
            r.I.supplied;
          check (name ^ ": the supplied parameters and Intrinsics.supplied_count agree")
            (TIntrinsics.supplied_count s = supplied);
          check (name ^ ": an exit takes no parameters") ((not r.I.exits) || n = 0);
          List.iter
            (fun (a, b) ->
              check (name ^ ": rests name parameters") (a >= 0 && a < n && b >= 0 && b < n && a <> b))
            r.I.rests;
          (match I.pool_start r with
          | Some (stateful, sources) ->
              let named x = Array.exists (fun (p : S.param) -> p.S.name = x) params in
              check (name ^ ": a stateful start supplies publish")
                (stateful = List.mem I.Publish_value r.I.supplied && stateful = named "publish");
              check (name ^ ": a start with sources takes them") (sources = named "sources");
              check (name ^ ": a start supplies test") (List.mem I.Test r.I.supplied)
          | None -> ());
          if I.is_worker r then check (name ^ ": a worker supplies test") (r.I.supplied = [ I.Test ]);
          check (name ^ ": only fill, map with positions and the kernels of a position supply an index")
            (List.mem I.Position_index r.I.supplied
            = List.mem r.I.lowering
                (I.Construct I.Fill :: I.Construct I.Kernel
                :: List.concat_map
                     (fun stateful ->
                       [ I.Construct (I.Map { indexed = true; stateful }); I.Construct (I.Map_kernel { indexed = true; stateful }) ])
                     [ false; true ])))
    TIntrinsics.every_verb;
  let lowered l = List.exists (fun (s : S.t) -> match s.S.owner with S.Intrinsic r -> r.I.lowering = l | _ -> false) TIntrinsics.every_verb in
  List.iter (fun m -> check ("@math$" ^ I.math_name m ^ " has a row") (lowered (I.Math m))) I.maths;
  List.iter (fun o -> check (I.operation_name o ^ " has a row") (lowered (I.Operation o))) I.operations;
  List.iter
    (fun p ->
      let text = I.prim_text p in
      check
        (text ^ " has one entry in Intrinsics.types")
        (List.length (List.filter (fun (t : TIntrinsics.type_info) -> t.TIntrinsics.prim = p) TIntrinsics.types) = 1);
      check (text ^ " is its own type") (Ty.is_prim p (Ty.prim_ty p)))
    I.prims

(* The runtime table (Cgt.Runtime): [all] names each constructor of
   [type fn] once, each function's C name is its own, and the test checks
   the effects against each other and against the checker. A function that writes
   capability-backed state folds as [Output] or [Input], and every
   [Output] function writes; a function that reads capability-backed state
   is [Input], and writes nothing. An intrinsic method on a capability is
   `mut` exactly when a runtime function it lowers to writes
   (Lower_intrinsics.runtime_fns), and reads that state exactly when it is
   not `mut`. *)
let runtime () =
  let module R = Cgt.Runtime in
  let source = In_channel.with_open_text "../../lib/cgt/runtime.ml" In_channel.input_all in
  let find ?(from = 0) part =
    let n = String.length part in
    let rec at i = if String.sub source i n = part then i else at (i + 1) in
    at from
  in
  let start = find "type fn =" in
  let stop = find ~from:(start + 1) "\ntype " in
  (* The constructors are each `|` outside a comment followed by an
     upper-case identifier. *)
  let ctors = ref [] and depth = ref 0 and i = ref start in
  while !i < stop do
    let two = String.sub source !i 2 in
    if two = "(*" then (incr depth; i := !i + 2)
    else if two = "*)" then (decr depth; i := !i + 2)
    else if source.[!i] = '|' && !depth = 0 then begin
      let j = ref (!i + 1) in
      while source.[!j] = ' ' || source.[!j] = '\n' do incr j done;
      let k = ref !j in
      while match source.[!k] with 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' | '_' -> true | _ -> false do incr k done;
      if !k > !j then ctors := String.sub source !j (!k - !j) :: !ctors;
      i := !k
    end
    else incr i
  done;
  let names = List.map R.name R.all in
  check "runtime.ml's type fn has constructors" (List.length !ctors > 50);
  check "Runtime.all names each constructor of type fn once" (List.length R.all = List.length !ctors);
  check "each runtime function has its own C name" (List.length (List.sort_uniq compare names) = List.length names);
  List.iter
    (fun fn ->
      let f = R.facts fn in
      if f.R.writes <> None then
        check (R.name fn ^ " writes, so a fold stops at it or replays it") (f.R.fold <> R.Computed);
      if f.R.fold = R.Output then check (R.name fn ^ " folds as output, so it writes") (f.R.writes <> None);
      if f.R.reads <> None then
        check (R.name fn ^ " reads, so it is an input and writes nothing") (f.R.fold = R.Input && f.R.writes = None))
    R.all;
  List.iter
    (fun (s : S.t) ->
      match (s.S.owner, s.S.params) with
      | S.Intrinsic { I.lowering = I.Runtime_call rt; spelling; _ }, subject :: _
        when match Ty.prim (Ty.strip_mode subject.S.ty) with
             | Some (p, _) -> (TIntrinsics.type_info p).TIntrinsics.capability
             | None -> false ->
          let fns = Cgt__Lower_intrinsics.runtime_fns rt in
          let writes = List.exists (fun fn -> (R.facts fn).R.writes <> None) fns in
          let reads = List.exists (fun fn -> (R.facts fn).R.reads <> None) fns in
          check (spelling ^ " is mut exactly when it writes") (s.S.is_mut = writes);
          check (spelling ^ " reads exactly when it is not mut") (reads = not s.S.is_mut)
      | _ -> ())
    TIntrinsics.every_verb
