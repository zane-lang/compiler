(* The runtime differential test: each runtime function the compile-time
   evaluator computes (lib/optimize/eval.ml, [Eval.runtime]) against its C
   body in runtime/, on one corpus of calls. runtime_driver.c makes each
   call in C, one per line of its input, and this test makes the same calls
   with the evaluator and requires byte-for-byte equal outputs. The corpus holds the edges where two implementations of the same
   function drift apart: wrapping integers and the ends of each type,
   both zeros, subnormals, the infinities and NaN, the shortest text of a
   float, numbers past Clinger's fast path and past the largest double,
   every malformed number text the runtime refuses, empty texts and texts
   with a zero byte or bytes over 127, and lists and arrays of 0 to 1,000
   elements read at their ends.

   The corpus size: about 2,000 seeded random bit patterns of each float
   width exercise the shortest-text search, which no list of edges covers.
   Every power of two of each width is in the corpus, because the next float
   below one is nearer than the next above, and runtime/ryu.c treats those
   floats apart;
   every other part is an edge list, or all pairs of one. The whole corpus
   is about 23,900 calls, which both sides make in about 0.3 seconds, so
   the test stays fast enough for every CI run.

   A call with an index or range out of bounds makes the runtime stop the
   program, so each such call runs in a process of its own, and the test
   requires the evaluator to stop at it too.

   The test is also exhaustive over Cgt.Runtime.all: every function whose
   fold is not [Input] is either in the corpus or in [node_functions],
   which codegen calls only while emitting a node whose meaning the
   evaluator computes as that node, and the evaluator has no arm for it as
   a call. Every [Input] function without [reads] stops a `comptime` run.
   A runtime function added later fails the test until it is in one of
   the lists. *)

module R = Cgt.Runtime
module Ty = Cgt.Nodes.Ty
module Value = Optimize__Value
module Eval = Optimize__Eval

let failures = ref 0

let check what ok =
  if not ok then begin
    incr failures;
    Printf.printf "FAIL %s\n%!" what
  end

let program () =
  {
    Eval.funcs = Eval.functions [];
    layouts = Hashtbl.create 1;
    globals = Hashtbl.create 1;
    constants = Hashtbl.create 1;
    memo = Value.Key.create 8;
    left = Eval.total;
    c = Optimize__C_cross.program None [] [];
    holding = Hashtbl.create 1;
  }

(* A foreign handle's pointer, as C_cross would hold it. *)
type Value.foreign += Object

(* ---------------------------------------------------------------------- *)
(* The corpus                                                              *)
(* ---------------------------------------------------------------------- *)

let hex s =
  if s = "" then "-" else String.concat "" (List.init (String.length s) (fun i -> Printf.sprintf "%02x" (Char.code s.[i])))

let pow10 k =
  let rec go n k = if k = 0 then n else go (Int64.mul n 10L) (k - 1) in
  go 1L k

let integers =
  let base =
    [ 0L; 1L; 2L; 7L; 10L; Int64.max_int; Int64.min_int; Int64.pred Int64.max_int; Int64.succ Int64.min_int;
      0x7fffffffL; 0x80000000L; 0xffffffffL; 0x100000000L; 0x80000001L; 0x5555555555555555L;
      0x2aaaaaaaaaaaaaaaL; 0x0123456789abcdefL; 0xffL; 0x100L ]
    @ List.concat_map (fun k -> [ pow10 k; Int64.pred (pow10 k) ]) (List.init 18 succ)
  in
  List.sort_uniq compare (List.concat_map (fun n -> [ n; Int64.neg n ]) base)

let random = Random.State.make [| 14; 22 |]

let doubles =
  let edges =
    [ 0.; 1.; 0.5; 1.5; 2.5; 0.1; 0.2; 0.3; 1. /. 3.; 2. /. 3.; 10.; 100.; 1e15; 1e16; 1e17; 1e21; 1e22; 1e23;
      123456789.125; Float.max_float; Float.min_float; Int64.float_of_bits 1L; Int64.float_of_bits 0x000fffffffffffffL;
      Float.ldexp 1. 24; Float.ldexp 1. 53; Float.ldexp 1. 53 +. 2.; Float.ldexp 1. 63; Float.ldexp 1. 64;
      Float.infinity; Float.nan; Int64.float_of_bits 0x7ff0000000000001L; Float.pred 1.; Float.succ 1.;
      9007199254740993.; 4.9406564584124654e-324; 2.2250738585072009e-308 ]
    @ List.init 61 (fun k -> 10. ** float_of_int (k - 30))
  in
  let edges = List.concat_map (fun f -> [ f; Float.neg f ]) edges in
  edges @ List.init 2000 (fun _ -> Int64.float_of_bits (Random.State.bits64 random))

let singles =
  let single f = Int32.float_of_bits (Int32.bits_of_float f) in
  let edges =
    [ 0.; 1.; 0.5; 1.5; 0.1; 0.2; 1. /. 3.; 10.; 1e7; 1e8; 1e9; 16777216.; 16777217.; 3.4028234663852886e38;
      Int32.float_of_bits 0x00800000l; Int32.float_of_bits 1l; Int32.float_of_bits 0x007fffffl;
      Float.ldexp 1. 24; Float.ldexp 1. 31; Float.ldexp 1. 63; Float.infinity; Float.nan;
      Int32.float_of_bits 0x7f800001l; 1.00000005960464477539062 ]
    @ List.init 61 (fun k -> 10. ** float_of_int (k - 30))
  in
  let edges = List.concat_map (fun f -> [ single f; Float.neg (single f) ]) edges in
  edges @ List.init 2000 (fun _ -> Int32.float_of_bits (Random.State.bits32 random))

let powers_of_two least greatest = List.init (greatest - least + 1) (fun k -> Float.ldexp 1. (least + k))

(* Decimal ties, which round to the even digit, and integers whose fixed
   notation has more digits than their shortest text. *)
let tied_singles = [ 446295.125; 446295.375; 123456792.; 999999936.; 1000000000. ]
let tied_doubles = [ 9007199254740994.; 12345678901234568.; 99999999999999984.; 4503599627370497.5 ]

let numeric_texts =
  let malformed =
    [ ""; "-"; "+5"; " 5"; "5 "; "1_000"; "0x10"; "3."; ".5"; "1e5"; "1E5"; "nan"; "inf"; "-inf"; "--1"; "1-";
      "1..2"; "1.2.3"; "-.5"; "\0001"; "1\000"; "\xff"; "0x1p3"; "١" ]
  in
  let well_formed =
    [ "0"; "-0"; "-0.0"; "007"; "00.5"; "3.25"; "-7"; "9223372036854775807"; "-9223372036854775808";
      "9223372036854775808"; "-9223372036854775809"; "99999999999999999999"; "9007199254740991";
      "9007199254740992"; "9007199254740993"; "9007199254740995"; "1234567890123456789";
      "12345678901234567890"; "123456789012345678.9"; "1234567890123456789.01"; "0.1000000000000000055511151231257827";
      "2.2250738585072011e-308"; "1" ^ String.make 400 '0'; "1" ^ String.make 308 '0'; "17976931348623157" ^ String.make 292 '0';
      "17976931348623159" ^ String.make 292 '0'; "0." ^ String.make 323 '0' ^ "5"; "0." ^ String.make 400 '0' ^ "1";
      String.make 400 '9'; "0." ^ String.make 400 '9'; "1.00000000000000011102230246251565404236316680908203125";
      "1.00000000000000011102230246251565404236316680908203124"; "1.00000000000000011102230246251565404236316680908203126" ]
  in
  let printed = List.map Int64.to_string integers @ List.map (Printf.sprintf "%.17g") (List.filter Float.is_finite doubles) in
  malformed @ well_formed @ printed

let texts =
  [ ""; "a"; "\000"; "\xff\x80"; "ab"; "abc"; "abd"; "a\000b"; "\n"; String.make 63 'x'; String.make 64 'x';
    String.make 64 'x' ^ "y"; String.init 1000 (fun i -> Char.chr (i mod 256)) ]

let sizes = [ 0; 1; 3; 4; 5; 17; 100; 1000 ]

type call =
  | Text_i32 of int64
  | Text_i64 of int64
  | Text_f32 of float
  | Text_f64 of float
  | Parse_i64 of string
  | Parse_f64 of string
  | Parse_f64_at of string * int64 * int64
  | Join of string * string
  | Equal of string * string
  | Taken of string
  | Expect
  | In_list of int * [ `None | `Remove | `Swap | `At ] * int
  | Array of int * int
  | Threads of int64
  | Auto
  | Constant of int64
  | Handle of bool
  | Writeback of int64
  | Print of string

let corpus =
  List.concat
    [
      List.map (fun n -> Text_i32 (Cgt.Machine.wrap Ty.I32 n)) integers;
      List.map (fun n -> Text_i64 n) integers;
      List.map (fun f -> Text_f32 f) (singles @ tied_singles @ powers_of_two (-149) 127);
      List.map (fun f -> Text_f64 f) (doubles @ tied_doubles @ powers_of_two (-1074) 1023);
      List.map (fun s -> Parse_i64 s) numeric_texts;
      List.map (fun s -> Parse_f64 s) numeric_texts;
      List.concat_map
        (fun s ->
          let n = Int64.of_int (String.length s) in
          let ranges = [ (1L, n); (2L, Int64.pred n); (1L, 0L); (Int64.succ n, 0L); (1L, Int64.div n 2L) ] in
          List.filter_map
            (fun (start, count) ->
              if start >= 1L && count >= 0L && Int64.add (Int64.pred start) count <= n then
                Some (Parse_f64_at ("x" ^ s ^ "y", Int64.succ start, count))
              else None)
            ranges)
        numeric_texts;
      List.concat_map (fun l -> List.map (fun r -> Join (l, r)) texts) texts;
      List.concat_map (fun l -> List.map (fun r -> Equal (l, r)) texts) texts;
      List.map (fun s -> Taken s) texts;
      [ Expect ];
      List.concat_map
        (fun n ->
          let inside = List.sort_uniq compare (List.filter (fun i -> i >= 1 && i <= n) [ 1; 2; n / 2; n - 1; n ]) in
          In_list (n, `None, 0)
          :: List.concat_map (fun i -> [ In_list (n, `Remove, i); In_list (n, `Swap, i); In_list (n, `At, i) ]) inside)
        sizes;
      List.concat_map (fun n -> List.map (fun i -> Array (n, i)) (List.sort_uniq compare [ 1; n; (n + 1) / 2 ])) [ 1; 3; 17; 1000 ];
      List.map (fun n -> Threads n) [ Int64.min_int; -1L; 0L; 1L; 2L; 8L; 1_000_000L ];
      [ Auto ];
      [ Constant (-1L); Constant 0L ];
      List.map (fun b -> Handle b) [ false; true; true; false; true ];
      List.map (fun n -> Writeback n) [ 0L; 1L; -1L; Int64.min_int; Int64.max_int ];
      List.map (fun s -> Print s) texts;
    ]

(* Calls out of bounds, which stop the program. *)
let out_of_bounds =
  List.concat_map (fun n -> [ In_list (n, `At, 0); In_list (n, `At, n + 1) ]) [ 0; 1; 17 ]
  @ List.concat_map (fun n -> [ Array (n, 0); Array (n, n + 1) ]) [ 1; 17 ]
  @ [ Parse_f64_at ("1.5", 0L, 1L); Parse_f64_at ("1.5", 1L, -1L); Parse_f64_at ("1.5", 5L, 0L);
      Parse_f64_at ("1.5", 2L, 3L) ]

let kind = function `None -> "none" | `Remove -> "remove" | `Swap -> "swap" | `At -> "at"

let line = function
  | Text_i32 n -> Printf.sprintf "ti32 %Ld" n
  | Text_i64 n -> Printf.sprintf "ti64 %Ld" n
  | Text_f32 f -> Printf.sprintf "tf32 %08lx" (Int32.bits_of_float f)
  | Text_f64 f -> Printf.sprintf "tf64 %016Lx" (Int64.bits_of_float f)
  | Parse_i64 s -> "pi64 " ^ hex s
  | Parse_f64 s -> "pf64 " ^ hex s
  | Parse_f64_at (s, start, count) -> Printf.sprintf "pfat %s %Ld %Ld" (hex s) start count
  | Join (l, r) -> Printf.sprintf "join %s %s" (hex l) (hex r)
  | Equal (l, r) -> Printf.sprintf "eq %s %s" (hex l) (hex r)
  | Taken s -> "taken " ^ hex s
  | Expect -> "expect"
  | In_list (n, k, i) -> Printf.sprintf "list %d %s %d" n (kind k) i
  | Array (n, i) -> Printf.sprintf "array %d %d" n i
  | Threads n -> Printf.sprintf "threads %Ld" n
  | Auto -> "auto"
  | Constant s -> Printf.sprintf "const %Ld" s
  | Handle b -> Printf.sprintf "handle %d" (Bool.to_int b)
  | Writeback n -> Printf.sprintf "writeback %Ld" n
  | Print s -> "print " ^ hex s

(* ---------------------------------------------------------------------- *)
(* The evaluator's side                                                    *)
(* ---------------------------------------------------------------------- *)

let text_of = function Value.VText s -> s | _ -> Value.stop "not a text"
let int_of = function Value.VInt n -> n | _ -> Value.stop "not an integer"
let ptr_of = function Value.VPtr p -> p | _ -> Value.stop "not an address"

let parsed fn ty zero args =
  fun run ->
    let out = Value.cell ty zero in
    match int_of (Eval.runtime run fn (List.hd args :: Value.at out :: List.tl args)) with
    | 0L -> "0\n"
    | _ -> (
        match out.Value.value with
        | Value.VInt n -> Printf.sprintf "1 %Ld\n" n
        | Value.VFloat f -> Printf.sprintf "1 %016Lx\n" (Int64.bits_of_float f)
        | _ -> Value.stop "a parse that wrote nothing")

let hex_line s = hex s ^ "\n"

let list_ run n k i =
  let l = Value.cell Ty.Handle (Eval.runtime run R.List_new []) in
  for k = 1 to n do
    let p = ptr_of (Eval.runtime run R.List_push [ Value.at l; Value.VInt 8L ]) in
    Value.store p Ty.I64 (Value.VInt (Int64.of_int ((k * k * 31) + 7)))
  done;
  let at i = int_of (Value.load (ptr_of (Eval.runtime run R.List_at [ Value.at l; Value.VInt (Int64.of_int i); Value.VInt 8L ]))) in
  let index = Value.VInt (Int64.of_int i) in
  match k with
  | `At -> Printf.sprintf "%Ld\n" (at i)
  | (`None | `Remove | `Swap) as k ->
      (match k with
      | `Remove -> ignore (Eval.runtime run (R.List_remove { scalars = true }) [ Value.at l; index; Value.VInt 8L ])
      | `Swap -> ignore (Eval.runtime run (R.List_swap_remove { scalars = true }) [ Value.at l; index; Value.VInt 8L ])
      | `None -> ());
      let count = match l.Value.value with Value.VList l -> l.Value.count | _ -> Value.stop "not a list" in
      String.concat " " (string_of_int count :: List.init count (fun i -> Int64.to_string (at (i + 1)))) ^ "\n"

let evaluate run call =
  let rt fn args = Eval.runtime run fn args in
  match call with
  | Text_i32 n -> text_of (rt R.Text_i32 [ Value.VInt n ]) ^ "\n"
  | Text_i64 n -> text_of (rt R.Text_i64 [ Value.VInt n ]) ^ "\n"
  | Text_f32 f -> text_of (rt R.Text_f32 [ Value.VFloat f ]) ^ "\n"
  | Text_f64 f -> text_of (rt R.Text_f64 [ Value.VFloat f ]) ^ "\n"
  | Parse_i64 s -> parsed R.Parse_i64 Ty.I64 (Value.VInt 0L) [ Value.VText s ] run
  | Parse_f64 s -> parsed R.Parse_f64 Ty.F64 (Value.VFloat 0.) [ Value.VText s ] run
  | Parse_f64_at (s, start, count) ->
      parsed R.Parse_f64_at Ty.F64 (Value.VFloat 0.) [ Value.VText s; Value.VInt start; Value.VInt count ] run
  | Join (l, r) -> hex_line (text_of (rt R.Text_join [ Value.VText l; Value.VText r ]))
  | Equal (l, r) -> Printf.sprintf "%Ld\n" (int_of (rt R.Text_equal [ Value.VText l; Value.VText r ]))
  | Taken s ->
      let mark = rt R.Text_expect [] in
      hex_line (text_of (rt R.Text_taken [ Value.VText s; mark ]))
  | Expect -> Printf.sprintf "%Ld\n" (int_of (rt R.Text_expect []))
  | In_list (n, k, i) -> list_ run n k i
  | Array (n, i) -> (
      let array = Value.cell (Ty.Array (Ty.I64, n)) Value.VNull in
      let p = ptr_of (rt R.Array_at [ Value.at array; Value.VInt (Int64.of_int i); Value.VInt (Int64.of_int n); Value.VInt 8L ]) in
      match List.rev p.Value.path with Value.Member m :: _ -> Printf.sprintf "%d\n" m | _ -> Value.stop "no element")
  | Threads n -> Printf.sprintf "%Ld\n" (int_of (rt R.Set_threads [ Value.VInt n ]))
  | Auto -> (
      match rt R.Set_threads_auto [] with Value.VUnit -> "unit\n" | _ -> Value.stop "a result where none is")
  | Constant s ->
      let state = Value.cell Ty.I64 (Value.VInt s) in
      let made = int_of (rt R.Constant_begin [ Value.at state ]) in
      if made = 1L then begin
        ignore (rt R.Constant_end [ Value.at state; Value.VNull; Value.VNull ]);
        Printf.sprintf "%Ld %Ld\n" made (int_of (rt R.Constant_begin [ Value.at state ]))
      end
      else Printf.sprintf "%Ld %Ld\n" made (int_of state.Value.value)
  | Handle b -> Printf.sprintf "%Ld\n" (int_of (rt R.Handle_made [ (if b then Value.VForeign Object else Value.VNull) ]))
  | Writeback n ->
      let target = Value.cell Ty.I64 (Value.VInt 0L) and copy = Value.cell Ty.I64 (Value.VInt n) in
      ignore (rt R.Writeback [ Value.at target; Value.at copy; Value.VInt 8L; Value.VNull ]);
      Printf.sprintf "%Ld\n" (int_of target.Value.value)
  | Print s -> (
      (* The evaluator records the call as an output with its text, which
         the running program prints as the bytes of that text. *)
      match rt R.Print [ Value.VText s ] with Value.VUnit -> s ^ "\n" | _ -> Value.stop "a result where none is")

(* A run that makes a package constant, so that [Constant_begin] runs as a
   call, unbounded, so that no budget stops the corpus. *)
let fresh () = Eval.start ~making:"corpus.state" ~bounded:false (program ())

(* ---------------------------------------------------------------------- *)
(* The runtime's side                                                      *)
(* ---------------------------------------------------------------------- *)

let driver = Filename.concat (Sys.getcwd ()) "runtime_driver.exe"

(* The driver's output and stderr for [input], and how it ended. The
   input and stderr go through files, so neither pipe can fill while the
   test reads the other; the test removes both files even when a step
   raises. *)
let run_driver input =
  let file = Filename.temp_file "corpus" ".in" and err = Filename.temp_file "corpus" ".err" in
  Fun.protect
    ~finally:(fun () ->
      Sys.remove file;
      Sys.remove err)
    (fun () ->
      Out_channel.with_open_bin file (fun oc -> output_string oc input);
      let stdin = Unix.openfile file [ Unix.O_RDONLY ] 0
      and stderr = Unix.openfile err [ Unix.O_WRONLY; Unix.O_TRUNC ] 0 in
      let out_read, out_write = Unix.pipe ~cloexec:true () in
      let pid = Unix.create_process driver [| driver |] stdin out_write stderr in
      Unix.close out_write;
      Unix.close stdin;
      Unix.close stderr;
      let ic = Unix.in_channel_of_descr out_read in
      set_binary_mode_in ic true;
      let out = Fun.protect ~finally:(fun () -> close_in ic) (fun () -> In_channel.input_all ic) in
      let _, status = Unix.waitpid [] pid in
      let stderr = In_channel.with_open_bin err In_channel.input_all in
      (out, stderr, status))

(* The first line where two outputs differ, with the call that made it. *)
let first_difference calls expected actual =
  let e = String.split_on_char '\n' expected and a = String.split_on_char '\n' actual in
  let rec go i calls e a =
    match (calls, e, a) with
    | c :: calls, x :: e, y :: a -> if x = y then go (i + 1) calls e a else Printf.sprintf "line %d, %s: evaluator %S, runtime %S" i (line c) x y
    | _ -> "the outputs differ in length"
  in
  go 1 calls e a

(* ---------------------------------------------------------------------- *)
(* Exhaustiveness                                                          *)
(* ---------------------------------------------------------------------- *)

let in_corpus =
  [ R.Print; R.Text_join; R.Text_expect; R.Text_taken; R.Text_equal; R.Text_i32; R.Text_i64; R.Text_f32; R.Text_f64;
    R.List_new; R.List_push; R.List_at; R.List_remove { scalars = false }; R.List_swap_remove { scalars = false };
    R.Array_at; R.Set_threads; R.Set_threads_auto; R.Constant_begin; R.Constant_end; R.Writeback; R.Parse_i64;
    R.Parse_f64; R.Parse_f64_at; R.Handle_made ]

(* The functions codegen calls only while it emits a node, with that node.
   The evaluator computes each node itself, over its value algebra, so it
   has no arm for any of these as a call; agreement.ml holds
   each node to the emitted code. *)
let node_functions =
  [ (R.Scope_enter, "a function's or a scope's frame (Stat.Scope), lib/codegen/emit_frames.ml");
    (R.Scope_drain, "the end of a scope (Stat.Scope)");
    (R.Hold, "a held slot (Expr.Held)");
    (R.Too_deep, "a call's depth check, which the evaluator's own depth replaces");
    (R.Arrive, "a value arriving in its place (Stat.Set)");
    (R.Promote, "a value promoted to an outer region (Stat.Set)");
    (R.Copy, "a copy (Expr.Copy)");
    (R.Overwrite, "an overwrite in place (Stat.Overwrite)");
    (R.Overwrite_handles, "an overwrite of a value holding foreign handles (Stat.Overwrite)");
    (R.Overwrite_settled, "an overwrite whose old value is settled (Stat.Overwrite)");
    (R.Box, "a boxed member (Expr.Box), lib/codegen/walks.ml");
    (R.Box_held, "a boxed member in a held region (Expr.Box)");
    (R.Box_in, "a boxed member in a given region (Expr.Box)");
    (R.Region_at, "the region a value's block is in, for a move");
    (R.Alloc, "a block for a value, for a move");
    (R.Alloc_held, "a block in a held region, for a move");
    (R.Relocate, "a block moved to another region");
    (R.Free, "a block returned to its region");
    (R.Leaves, "whether a value leaves its region, for a move");
    (R.Defer, "a deferred move of a value's blocks");
    (R.Defer_return, "a deferred move of a returned value's blocks");
    (R.Handle_end, "a foreign handle's end, at the end of its scope");
    (R.Handle_set, "a foreign handle's stamp, where a value holding it moves");
    (R.List_reserve, "the room a list push makes first (Expr.Push), lib/codegen/emit_lists.ml");
    (R.List_room, "the room a loop's pushes make before it (Stat.Repeat), and the room for the list `@primitives$fromBytes` gives, which the evaluator refuses");
    (R.Prefetch, "a prefetch codegen interleaves into a loop");
    (R.Out_of_range, "the bounds check of an index (Expr.Index), where the evaluator stops");
    (R.Snapshot, "a snapshot of a borrowed value (Stat.Snapshot)");
    (R.Spawn, "a spawned call (Stat.Spawn)");
    (R.Join, "the join of spawned calls (Stat.Spawn)");
    (R.Island, "an island region for a spawned call (Stat.Spawn)") ]

let named fns = List.map R.name fns

(* Arguments of the right count for [fn]: an address where it takes a
   pointer, and a number elsewhere. *)
let blank_args fn =
  let _, params = (R.facts fn).R.signature in
  List.map (function R.Ptr -> Value.VNull | R.F32 | R.F64 -> Value.VFloat 0. | _ -> Value.VInt 0L) params

let exhaustive () =
  let corpus = named in_corpus and nodes = named (List.map fst node_functions) in
  List.iter
    (fun fn ->
      let f = R.facts fn and name = R.name fn in
      let listed = List.mem name corpus || List.mem name nodes in
      if f.R.fold <> R.Input then begin
        check (name ^ " folds, so it is in the corpus or a node's function") listed;
        check (name ^ " is in one list only") (not (List.mem name corpus && List.mem name nodes))
      end
      else begin
        check (name ^ " is an input, so it is in neither list") (not listed);
        if f.R.reads = None then begin
          let explicit = { Eval.arguments = []; reads = 0; read_arguments = false; clock = Eval.Live } in
          let run = Eval.start ~explicit (program ()) in
          check (name ^ " reads nothing a comptime run may read, so it stops one")
            (match Eval.runtime run fn (blank_args fn) with
            | _ -> false
            | exception Value.Stop _ -> true
            | exception Eval.Writes _ -> f.R.writes <> None)
        end
      end)
    R.all;
  List.iter
    (fun (fn, node) ->
      check (R.name fn ^ " is for " ^ node ^ ", so the evaluator has no arm for it as a call")
        (match Eval.runtime (fresh ()) fn (blank_args fn) with
        | _ -> false
        | exception Value.Stop why -> why = "a runtime call the tree does not make"))
    node_functions

(* ---------------------------------------------------------------------- *)

let () =
  exhaustive ();
  let run = fresh () in
  let expected = Buffer.create 65536 in
  List.iter
    (fun c ->
      match evaluate run c with
      | s -> Buffer.add_string expected s
      | exception Value.Stop why ->
          check (line c ^ ": the evaluator stops (" ^ why ^ ")") false;
          Buffer.add_string expected "stopped\n")
    corpus;
  let expected = Buffer.contents expected in
  let input = String.concat "" (List.map (fun c -> line c ^ "\n") corpus) in
  let actual, stderr, status = run_driver input in
  check ("the runtime ends normally: " ^ stderr) (status = Unix.WEXITED 0);
  if expected <> actual then check ("the runtime agrees with the evaluator: " ^ first_difference corpus expected actual) false;
  List.iter
    (fun c ->
      let stops = match evaluate (fresh ()) c with _ -> false | exception Value.Stop _ -> true in
      check (line c ^ ": the evaluator stops") stops;
      let _, stderr, status = run_driver (line c ^ "\n") in
      check (line c ^ ": the runtime stops the program") (status = Unix.WEXITED 1 && stderr = "index out of range\n"))
    out_of_bounds;
  Printf.printf "%d calls, %d out of bounds\n" (List.length corpus) (List.length out_of_bounds);
  if !failures > 0 then exit 1
