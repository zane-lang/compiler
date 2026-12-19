(* The agreement test: each CGT node the compile-time evaluator computes
   (lib/optimize/eval.ml) against the code codegen emits for it
   (lib/codegen/emit.ml), on whole programs. The evaluator runs a program's
   `main` with no budget (Eval.start ~bounded:false) and gives the text the
   program prints; the program's native build must print the same text.

   Two corpora feed it.
   - Scalar programs, generated here: every operator, `@math$` function and
     conversion on every scalar type it takes, over all pairs of about 24
     edge values per type (and triples of 12 for `fma`). The operands are
     parsed from string literals at run time, so neither build knows them
     while it compiles. Each program is built twice, unoptimized and with
     LLVM's optimizing pipeline but without stage 5, so LLVM's own folds are
     held to the evaluator too, and both outputs must equal the evaluator's.
     The values are edges rather than random draws, because the drift this
     test exists to catch sits at the edges: wrapping, the ends of each type,
     zero and its sign, NaN and the infinities, rounding midpoints, shift
     counts at and past the width. The four programs print about 36,000
     results; lowering, evaluating, building and running them takes about
     3.5 seconds. The I64 program runs a third time with each Repeat
     rewritten as a While ([whiles]), since no program reaches a While on
     its own.
   - The codegen fixtures (tests/codegen/fixtures/), for storage and control:
     lists, strings, structs, variants, boxes, copies, moves, overwrites,
     borrowed values, loops, spawned calls and package constants. Their golden
     files hold what their unoptimized and optimized builds print, which
     tests/codegen checks, so the evaluator's text is compared with the
     golden file. A fixture whose run the evaluator stops at (an input, a
     call into C, an abort) or that spends the evaluator's step budget is
     reported and left out. Of the 105 fixtures, 62 agree and 43 stop; their
     lowering and evaluation take about 10 seconds, which is why this test
     has a directory of its own rather than a place in tests/unit.

   The coverage gate: the evaluator must have evaluated every Expr and Stat
   constructor, and every machine operation (Cgt.Machine.all), in some run
   whose output matched the native output, apart from [not_reached], each
   with the reason. A node in a branch or function that no run reached
   does not count. A constructor or an operation added later fails the
   gate until the corpus reaches it. *)

module C = Cgt.Nodes
module Machine = Cgt.Machine
module Value = Optimize__Value
module Eval = Optimize__Eval

let failures = ref 0

let check what ok =
  if not ok then begin
    incr failures;
    Printf.printf "FAIL %s\n%!" what
  end

(* ---------------------------------------------------------------------- *)
(* The scalar programs                                                     *)
(* ---------------------------------------------------------------------- *)

(* A finite double's exact digits as a number text the runtime's
   `parseF64` reads: digits, an optional `-` and `.`, and no exponent. 17
   significant digits read back as the same double, and as the same single
   for a double that is one. *)
let plain f =
  let s = Printf.sprintf "%.16e" (Float.abs f) in
  let e = String.index s 'e' in
  let digits = String.sub s 0 1 ^ String.sub s 2 (e - 2) in
  let power = int_of_string (String.sub s (e + 1) (String.length s - e - 1)) in
  let point = power + 1 and n = String.length digits in
  let text =
    if point <= 0 then "0." ^ String.make (-point) '0' ^ digits
    else if point >= n then digits ^ String.make (point - n) '0'
    else String.sub digits 0 point ^ "." ^ String.sub digits point (n - point)
  in
  (if Float.sign_bit f then "-" else "") ^ text

type operand = Text of string | Infinity | Minus_infinity | Nan

let integers =
  [ "0"; "1"; "-1"; "2"; "-2"; "3"; "7"; "31"; "32"; "63"; "64"; "65"; "-100"; "1000000007";
    "9223372036854775807"; "-9223372036854775808"; "9223372036854775806"; "-9223372036854775807";
    "2147483647"; "-2147483648"; "4294967296"; "6148914691236517205"; "-6148914691236517206"; "81985529216486895" ]

let i32s =
  [ "0"; "1"; "-1"; "2"; "-2"; "3"; "7"; "31"; "32"; "33"; "63"; "64"; "-100"; "65536"; "1000000007";
    "2147483647"; "-2147483648"; "2147483646"; "-2147483647"; "1431655765"; "-1431655766"; "305419896"; "255"; "256" ]

let f64s =
  List.map (fun f -> Text (plain f))
    [ 0.; -0.; 1.; -1.; 0.5; -0.5; 1.5; 2.5; -2.5; 0.1; 3.7; -3.7; Float.max_float; Float.min_float;
      Int64.float_of_bits 1L; Float.ldexp 1. 53; Float.ldexp 1. 53 +. 2.; Float.ldexp 1. 63; -.Float.ldexp 1. 63;
      2147483647.5; -2147483648.5 ]
  @ [ Infinity; Minus_infinity; Nan ]

let f32s =
  let single f = Int32.float_of_bits (Int32.bits_of_float f) in
  List.map (fun f -> Text (plain (single f)))
    [ 0.; -0.; 1.; -1.; 0.5; 1.5; 2.5; -2.5; 0.1; 3.7; -3.7; Int32.float_of_bits 0x7f7fffffl;
      Int32.float_of_bits 0x00800000l; Int32.float_of_bits 1l; 16777216.; 16777218.; Float.ldexp 1. 31;
      -.Float.ldexp 1. 31; Float.ldexp 1. 63; 1e10; 1e-10 ]
  @ [ Infinity; Minus_infinity; Nan ]

type scalar = {
  name : string;
  operands : operand list;
  (* The operand as an expression of the type. *)
  value : operand -> string;
  unary : string list;
  binary : string list;
  (* Results that are a `Bool`, of [a] and [b]. *)
  truths : string list;
  ternary : string list;
}

let number = function
  | Text t -> Printf.sprintf "number(String(%S))" t
  | Infinity -> "@operators$divide(number(String(\"1\")), number(String(\"0\")))"
  | Minus_infinity -> "@operators$divide(number(String(\"-1\")), number(String(\"0\")))"
  | Nan -> "@operators$divide(number(String(\"0\")), number(String(\"0\")))"

let integer = function Text t -> Printf.sprintf "integer(String(%S))" t | _ -> assert false

let shown e = Printf.sprintf "this!show(String(%s));" e
let byte e = Printf.sprintf "this!show(String(I64(%s)));" e

let integer_ops =
  ( List.map (fun f -> shown (Printf.sprintf "@%s(a, b)" f))
      [ "operators$add"; "operators$multiply"; "operators$divide"; "math$bitAnd"; "math$bitOr"; "math$bitXor";
        "math$shiftLeft"; "math$shiftRight"; "math$shiftRightLogical"; "math$rotateLeft"; "math$rotateRight";
        "math$min"; "math$max" ],
    [ "@operators$equal(a, b)"; "@operators$lessThan(a, b)"; "@operators$equal(U8.wrap(a), U8.wrap(b))";
      "@operators$lessThan(U8.wrap(a), U8.wrap(b))"; "@operators$conjoin(@operators$lessThan(a, b), @operators$lessThan(b, a))";
      "@operators$disjoin(@operators$lessThan(a, b), @operators$equal(a, b))";
      "@operators$equal(@operators$lessThan(a, b), @operators$not(@operators$lessThan(b, a)))" ] )

let i64 =
  let binary, truths = integer_ops in
  {
    name = "I64";
    operands = List.map (fun t -> Text t) integers;
    value = integer;
    unary =
      List.map (fun f -> shown (Printf.sprintf "@%s(a)" f))
        [ "operators$negate"; "math$bitNot"; "math$popCount"; "math$leadingZeros"; "math$trailingZeros"; "math$abs" ]
      @ [ shown "I32.wrap(a)"; shown "F64.round(a)"; shown "F32.round(a)"; byte "U8.wrap(a)" ];
    binary;
    truths;
    ternary = [];
  }

let i32 =
  let binary, truths = integer_ops in
  {
    i64 with
    name = "I32";
    operands = List.map (fun t -> Text t) i32s;
    value = (fun o -> Printf.sprintf "I32.wrap(%s)" (integer o));
    unary =
      List.map (fun f -> shown (Printf.sprintf "@%s(a)" f))
        [ "operators$negate"; "math$bitNot"; "math$popCount"; "math$leadingZeros"; "math$trailingZeros"; "math$abs" ]
      @ [ shown "I64(a)"; shown "F64(a)"; shown "F32.round(a)"; byte "U8.wrap(a)"; shown "I32(U8.wrap(a))" ];
    binary;
    truths;
  }

let float_unary =
  List.map (fun f -> shown (Printf.sprintf "@%s(a)" f))
    [ "operators$negate"; "math$abs"; "math$sqrt"; "math$floor"; "math$ceil"; "math$trunc"; "math$roundEven" ]
  @ [ shown "I64.truncate(a)"; shown "I32.truncate(a)" ]

let float_binary =
  List.map (fun f -> shown (Printf.sprintf "@%s(a, b)" f))
    [ "operators$add"; "operators$multiply"; "operators$divide"; "math$min"; "math$max"; "math$copySign" ]

let float_truths =
  [ "@operators$equal(a, b)"; "@operators$lessThan(a, b)"; "@operators$not(@operators$equal(a, a))" ]

let f64 =
  {
    name = "F64";
    operands = f64s;
    value = number;
    unary = float_unary @ [ shown "F32.round(a)" ];
    binary = float_binary;
    truths = float_truths;
    ternary = [ shown "@math$fma(a, b, c)" ];
  }

let f32 =
  {
    f64 with
    name = "F32";
    operands = f32s;
    value = (fun o -> Printf.sprintf "F32.round(%s)" (number o));
    unary = float_unary @ [ shown "F64(a)" ];
    (* An `F32` `fma` folds as an input (Cgt.Machine.folds), so the evaluator
       stops at it: tests/codegen/fixtures/math holds it. *)
    ternary = [];
  }

let scalars = [ i64; i32; f64; f32 ]

let source s =
  let b = Buffer.create 4096 in
  let add fmt = Printf.bprintf b (fmt ^^ "\n") in
  add "package agree%s;" s.name;
  add "";
  List.iter (fun t -> add "alias %s = @primitives$%s;" t t) [ "I32"; "I64"; "F32"; "F64"; "U8"; "Bool"; "Unit"; "String" ];
  add "alias Values = @primitives$ListRef[%s];" s.name;
  add "";
  add "type Out = #struct {";
  add "\tconsole &@capabilities$Console;";
  add "}";
  add "";
  add "Out(console &@capabilities$Console) => init{ console; }";
  add "";
  add "Unit show(this Out, value String) mut {";
  add "\tthis.console!print(@operators$concat(value, String.escaped(\"\\n\")));";
  add "\treturn Unit();";
  add "}";
  add "";
  add "Unit flag(this Out, value Bool) mut {";
  add "\t@controlflow$branch(value, { this!show(String(\"true\")); });";
  add "\t@controlflow$branch(@operators$not(value), { this!show(String(\"false\")); });";
  add "\treturn Unit();";
  add "}";
  add "";
  add "I64 integer(text String) => text:parseI64() ? e {";
  add "\tresolve I64(0);";
  add "}";
  add "";
  add "F64 number(text String) => text:parseF64() ? e {";
  add "\tresolve F64(0.0);";
  add "}";
  add "";
  (* One loop per arity, over the values in the list [vs], each loop
     counting with an I64 of its own. *)
  let loop depth count body =
    let names = [| "a"; "b"; "c" |] and counters = [| "i"; "j"; "k" |] in
    let rec go d indent =
      if d = depth then List.iter (fun line -> add "%s%s" indent line) body
      else begin
        add "%s%s I64(1);" indent counters.(d);
        add "%s@controlflow$repeat(%s, {" indent count;
        add "%s\t%s %s = vs[%s];" indent names.(d) s.name counters.(d);
        go (d + 1) (indent ^ "\t");
        add "%s\t%s = @operators$add(%s, I64(1));" indent counters.(d) counters.(d);
        add "%s});" indent
      end
    in
    go 0 "\t"
  in
  let func name depth count body =
    add "Unit %s(this Out, vs &Values) mut {" name;
    loop depth count body;
    add "\treturn Unit();";
    add "}";
    add ""
  in
  func "unary" 1 "vs:size()" s.unary;
  func "binary" 2 "vs:size()" (s.binary @ List.map (fun t -> Printf.sprintf "this!flag(%s);" t) s.truths);
  if s.ternary <> [] then func "ternary" 3 "I64(12)" s.ternary;
  add "Unit main(out Out) {";
  add "\tvs Values = @primitives$ListRef(%s);" s.name;
  List.iter (fun o -> add "\tvs!push(%s);" (s.value o)) s.operands;
  add "\tout!unary(vs);";
  add "\tout!binary(vs);";
  if s.ternary <> [] then add "\tout!ternary(vs);";
  add "\treturn Unit();";
  add "}";
  Buffer.contents b

(* ---------------------------------------------------------------------- *)
(* Lowering, evaluating and building                                       *)
(* ---------------------------------------------------------------------- *)

let ( let* ) = Result.bind

let lowered dir =
  let request = { Tst.Assembly.manifest_name = None; directory = dir; stamp = None } in
  let result =
    let* packages = Driver.assemble ~root:true [ request ] in
    let* program = Driver.check packages in
    let* cgt = Driver.lower ~root:true packages program in
    let* cgt, _ = Driver.comptime ~arguments:[] packages cgt in
    Ok cgt
  in
  Result.map_error (fun f -> String.concat "\n" (Driver.render f)) result

(* What the evaluator gives for the program's run: the text it prints, or
   why it stopped. *)
(* What the executable at [exe] prints, and whether it ended normally. *)
let printed exe =
  let out_read, out_write = Unix.pipe ~cloexec:true () in
  let null = Unix.openfile Filename.null [ Unix.O_RDWR ] 0 in
  let pid = Unix.create_process exe [| exe |] null out_write Unix.stderr in
  Unix.close out_write;
  Unix.close null;
  let ic = Unix.in_channel_of_descr out_read in
  set_binary_mode_in ic true;
  let out = In_channel.input_all ic in
  close_in ic;
  let _, status = Unix.waitpid [] pid in
  (out, status = Unix.WEXITED 0)

(* The first line where the evaluator's text and a build's differ. *)
let first_difference expected actual =
  let e = String.split_on_char '\n' expected and a = String.split_on_char '\n' actual in
  let rec go i e a =
    match (e, a) with
    | x :: e, y :: a -> if x = y then go (i + 1) e a else Printf.sprintf "line %d: evaluator %S, build %S" i x y
    | _ -> "the outputs differ in length"
  in
  go 1 e a

(* ---------------------------------------------------------------------- *)
(* Coverage                                                                *)
(* ---------------------------------------------------------------------- *)

let stat_kind : C.Stat.t -> string = function
  | C.Stat.Let _ -> "Let"
  | C.Stat.Hold _ -> "Hold"
  | C.Stat.Scope _ -> "Scope"
  | C.Stat.Assign _ -> "Assign"
  | C.Stat.Eval _ -> "Eval"
  | C.Stat.Return _ -> "Return"
  | C.Stat.If _ -> "If"
  | C.Stat.Repeat { pass = Some _; _ } -> "Repeat with a pass counter"
  | C.Stat.Repeat { pass = None; _ } -> "Repeat"
  | C.Stat.While _ -> "While"
  | C.Stat.Switch _ -> "Switch"
  | C.Stat.Leave _ -> "Leave"
  | C.Stat.Store _ -> "Store"
  | C.Stat.Overwrite _ -> "Overwrite"
  | C.Stat.Place _ -> "Place"
  | C.Stat.Reserve _ -> "Reserve"
  | C.Stat.Spawn _ -> "Spawn"
  | C.Stat.Join _ -> "Join"

(* The constructors the gate requires, as one sample of each: [expr_tag]
   and [stat_tag] number every constructor without a wildcard, so a
   constructor added later does not compile here until it has a number, and
   the test checks that the samples hold each number once. The gate then
   requires the name [C.Expr.kind] or [stat_kind] gives each sample. *)
let expr_tag : C.Expr.node -> int = function
  | C.Expr.Int _ -> 0 | C.Expr.Float _ -> 1 | C.Expr.Bool _ -> 2 | C.Expr.Text _ -> 3 | C.Expr.Unit -> 4
  | C.Expr.Local _ -> 5 | C.Expr.Address _ -> 6 | C.Expr.Deref _ -> 7 | C.Expr.Call _ -> 8
  | C.Expr.Call_value _ -> 9 | C.Expr.Runtime _ -> 10 | C.Expr.Foreign_call _ -> 11 | C.Expr.Math _ -> 12
  | C.Expr.Binary _ -> 13 | C.Expr.Flip _ -> 14 | C.Expr.Convert _ -> 15 | C.Expr.Expand _ -> 16
  | C.Expr.Record _ -> 17 | C.Expr.Member _ -> 18 | C.Expr.Case _ -> 19 | C.Expr.Payload _ -> 20
  | C.Expr.Offset _ -> 21 | C.Expr.Take _ -> 22 | C.Expr.Copy _ -> 23 | C.Expr.Box _ -> 24
  | C.Expr.Layout _ -> 25 | C.Expr.Function _ -> 26 | C.Expr.Global _ -> 27 | C.Expr.Snapshot _ -> 28
  | C.Expr.Escape _ -> 29 | C.Expr.Make_list _ -> 30 | C.Expr.Push _ -> 31 | C.Expr.Held _ -> 32

let expr_count = 33

(* A Repeat counts twice, with and without a pass counter, since the
   evaluator runs the two forms differently ([Stat.explicit]). *)
let stat_tag : C.Stat.t -> int = function
  | C.Stat.Let _ -> 0 | C.Stat.Hold _ -> 1 | C.Stat.Scope _ -> 2 | C.Stat.Assign _ -> 3 | C.Stat.Eval _ -> 4
  | C.Stat.Return _ -> 5 | C.Stat.If _ -> 6 | C.Stat.Repeat { pass = Some _; _ } -> 7
  | C.Stat.Repeat { pass = None; _ } -> 8 | C.Stat.While _ -> 9 | C.Stat.Switch _ -> 10 | C.Stat.Leave _ -> 11
  | C.Stat.Store _ -> 12 | C.Stat.Overwrite _ -> 13 | C.Stat.Place _ -> 14 | C.Stat.Reserve _ -> 15
  | C.Stat.Spawn _ -> 16 | C.Stat.Join _ -> 17

let stat_count = 18

let expr_samples =
  let a = { C.Expr.node = C.Expr.Int 0L; ty = C.Ty.I64 } in
  C.Expr.
    [ Int 0L; Float 0.; Bool true; Text ""; Unit; Local 1; Address 1; Deref a; Call { fn = "f"; args = [] };
      Call_value { fn = a; args = [] }; Runtime { fn = Cgt.Runtime.Print; args = [] };
      Foreign_call { thunk = "f"; args = [] }; Math { fn = Cgt.Math.Bit_and; args = [] };
      Binary { op = Add; left = a; right = a }; Flip a; Convert a; Expand { label = 1; body = []; result = None };
      Record []; Member { value = a; index = 0 }; Case { index = 0; payload = a }; Payload { value = a; index = 0 };
      Offset { base = a; within = C.Ty.I64; path = [] }; Take { address = a; layout = "l" };
      Copy { value = a; layout = "l" }; Box { value = a; layout = "l" }; Layout "l"; Function "f"; Global "g";
      Snapshot a; Escape { value = a; layout = "l"; exit = None }; Make_list { list = 1; body = [] };
      Push { list = a; value = a; stride = 8; layout = None }; Held { id = 1; scope = 2; value = a; layout = "l" } ]

let stat_samples =
  let a = { C.Expr.node = C.Expr.Int 0L; ty = C.Ty.I64 } in
  let place = { C.Expr.local = 1; deref = false; ty = C.Ty.I64; path = [] } in
  C.Stat.
    [ Let { id = 1; value = a }; Hold { id = 1; scope = 2; value = a; layout = "l" }; Scope { id = 1; body = [] };
      Assign { place; value = a }; Eval a; Return a; If { cond = a; body = [] };
      Repeat { count = a; pass = Some 1; body = [] }; Repeat { count = a; pass = None; body = [] };
      While { cond = a; body = [] }; Switch { value = a; cases = [] }; Leave 1; Store { address = a; value = a };
      Overwrite { address = a; value = a; layout = "l"; setters = false }; Place { address = a; value = a; layout = "l" };
      Reserve { id = 1; scope = 2; ty = C.Ty.I64; layout = "l" };
      Spawn { task = 1; scope = 2; thunk = "t"; frame = C.Ty.I64; args = []; dest = None; layout = "l"; island = None };
      Join 1 ]

let every_expr = List.map C.Expr.kind expr_samples
let every_stat = List.map stat_kind stat_samples

(* Whether [samples] hold each number [tag] gives once. *)
let each_once tag count samples = List.sort compare (List.map tag samples) = List.init count Fun.id

let op_name : Machine.op -> string = function
  | Library fn -> "Library " ^ Cgt.Math.name fn
  | Add -> "Add" | Mul -> "Mul" | Div -> "Div" | Neg -> "Neg" | Eq -> "Eq" | Less -> "Less"
  | Less_unsigned -> "Less_unsigned" | Or -> "Or" | And -> "And" | Xor -> "Xor" | Not -> "Not" | Shl -> "Shl"
  | Ashr -> "Ashr" | Lshr -> "Lshr" | Rotl -> "Rotl" | Rotr -> "Rotr" | Popcount -> "Popcount" | Clz -> "Clz"
  | Ctz -> "Ctz" | Abs -> "Abs" | Smin -> "Smin" | Smax -> "Smax" | Fadd -> "Fadd" | Fmul -> "Fmul"
  | Fdiv -> "Fdiv" | Fneg -> "Fneg" | Feq -> "Feq" | Fless -> "Fless" | Fabs -> "Fabs" | Minimum -> "Minimum"
  | Maximum -> "Maximum" | Sqrt -> "Sqrt" | Floor -> "Floor" | Ceil -> "Ceil" | Ftrunc -> "Ftrunc"
  | Rint -> "Rint" | Fma -> "Fma" | Copy_sign -> "Copy_sign" | Sext -> "Sext" | Zext -> "Zext"
  | Trunc -> "Trunc" | Sitofp -> "Sitofp" | Fpext -> "Fpext" | Fptrunc -> "Fptrunc"
  | Fptosi_sat -> "Fptosi_sat" | Same -> "Same" | Encode_ref -> "Encode_ref" | Decode_ref -> "Decode_ref"
  | Encode_box -> "Encode_box" | Decode_box -> "Decode_box"

(* What the corpus does not reach, and why. *)
let not_reached =
  [ ("Foreign_call", "a call into C, which tests/unit/c_eval.ml and tests/ffi/ hold to C's own code");
    ( "Same",
      "a conversion of a value to its own type, which no program can write (types.md §2.9 gives no type a \
       constructor from itself)" ) ]
  @ List.filter_map
      (fun op ->
        match op with
        | Machine.Library _ ->
            Some (op_name op, "an approximate math function, which folds as an input (math.md §2.6)")
        | _ -> None)
      Machine.all

let covered = Hashtbl.create 128

(* A visitor for [Eval.start] that records in [seen] the constructor of
   each node the run evaluates, and the machine operation of each scalar
   node. *)
let visitor seen =
  let see k = Hashtbl.replace seen k () in
  let see_op i = Option.iter (fun (i : Machine.instr) -> see (op_name i.Machine.op)) i in
  ( (fun (e : C.Expr.t) ->
      see (C.Expr.kind e.C.Expr.node);
      match e.C.Expr.node with
      | C.Expr.Binary { op; left; _ } -> see_op (Machine.binary op left.C.Expr.ty)
      | C.Expr.Flip v -> see_op (Machine.flip v.C.Expr.ty)
      | C.Expr.Convert v -> see_op (Machine.convert v.C.Expr.ty e.C.Expr.ty)
      | C.Expr.Math { fn; _ } -> see_op (Some (Machine.math fn e.C.Expr.ty))
      | _ -> ()),
    fun s -> see (stat_kind s) )

(* Count what a run evaluated as covered, once its output matched the
   native output. *)
let cover seen = Hashtbl.iter (fun k () -> Hashtbl.replace covered k ()) seen

(* What the evaluator prints for [cgt]'s main, and the node constructors
   and machine operations the run evaluated. *)
let evaluated ~bounded (cgt : C.Program.t) =
  let prog = Eval.program_of cgt in
  let seen = Hashtbl.create 64 in
  let run = Eval.start ~bounded ~visit:(visitor seen) prog in
  match cgt.C.Program.entry with
  | None -> Error "no entry"
  | Some main -> (
      match Eval.call run main [] with
      | exception Value.Stop why -> Error why
      | exception Eval.Writes why -> Error why
      | exception Stack_overflow -> Error "the evaluator's own stack"
      | _ ->
          let printed (o : Eval.output) =
            match (o.Eval.fn, o.Eval.args) with
            | Cgt.Runtime.Print, [ (Value.Text s, _) ] -> s
            | _ -> ""
          in
          Ok (String.concat "" (List.rev_map printed run.Eval.outputs), seen))

(* [cgt] with each Repeat written as the While it computes the same as:
   the count taken once into a local, and a pass while 0 is less than what
   is left. Lowering makes a While only for a worker's timed loop, whose
   timer is an input the evaluator stops at, so no program reaches a While
   on its own; this form puts the scalar programs' loops through it. *)
let whiles (cgt : C.Program.t) =
  let func (f : C.Func.t) =
    let next = ref (List.fold_left (fun m (id, _) -> max m id) (Cgt.Traverse.largest_id f.C.Func.body) f.C.Func.params) in
    let fresh () = incr next; !next in
    let i64 node = { C.Expr.node; ty = C.Ty.I64 } in
    let rec stat (s : C.Stat.t) =
      match s with
      | C.Stat.Repeat { pass = Some _; _ } -> Some (List.concat_map (fun s -> Option.value (stat s) ~default:[ s ]) (C.Stat.explicit s))
      | C.Stat.Repeat { count; pass = None; body } ->
          let left = fresh () in
          let body = Cgt.Traverse.map_stats (fun _ -> None) stat body in
          let less = C.Expr.Binary { op = C.Expr.Less; left = i64 (C.Expr.Int 0L); right = i64 (C.Expr.Local left) } in
          let step = C.Expr.Binary { op = C.Expr.Add; left = i64 (C.Expr.Local left); right = i64 (C.Expr.Int (-1L)) } in
          Some
            [ C.Stat.Let { id = left; value = count };
              C.Stat.While { cond = { C.Expr.node = less; ty = C.Ty.I1 }; body = body @ [ C.Stat.assign left (i64 step) ] } ]
      | _ -> None
    in
    { f with C.Func.body = Cgt.Traverse.map_stats (fun _ -> None) stat f.C.Func.body }
  in
  { cgt with C.Program.funcs = List.map func cgt.C.Program.funcs }

(* ---------------------------------------------------------------------- *)

let scratch = Filename.concat (Filename.get_temp_dir_name ()) (Printf.sprintf "agreement-%d" (Unix.getpid ()))

let rec remove path =
  if Sys.is_directory path then begin
    Array.iter (fun f -> remove (Filename.concat path f)) (Sys.readdir path);
    Sys.rmdir path
  end
  else Sys.remove path

(* [f ()], and how long it took when AGREEMENT_TIMES is set. *)
let time what f =
  let t = Unix.gettimeofday () in
  let r = f () in
  if Sys.getenv_opt "AGREEMENT_TIMES" <> None then Printf.printf "  %s: %.2f s\n%!" what (Unix.gettimeofday () -. t);
  r

let scalar_program s =
  let dir = Filename.concat scratch ("agree" ^ s.name) in
  Sys.mkdir dir 0o755;
  Out_channel.with_open_bin (Filename.concat dir "main.zn") (fun oc -> output_string oc (source s));
  match time (s.name ^ " lowered") (fun () -> lowered dir) with
  | Error why -> check (s.name ^ " program is lowered: " ^ why) false
  | Ok cgt -> (
      match time (s.name ^ " evaluated") (fun () -> evaluated ~bounded:false cgt) with
      | Error why -> check (s.name ^ " program is evaluated to the end: it stops at " ^ why) false
      | Ok (expected, seen) ->
          let agreed = ref true in
          List.iter
            (fun optimize ->
              let exe = Filename.concat scratch (Printf.sprintf "%s%s.exe" s.name (if optimize then ".optimized" else "")) in
              match time (s.name ^ " built") (fun () -> Driver.executable ~optimize ~link:[] cgt exe) with
              | Error f -> check (s.name ^ " program builds: " ^ String.concat "\n" (Driver.render f)) false
              | Ok () ->
                  let out, ok = time (s.name ^ " run") (fun () -> printed exe) in
                  let build = if optimize then "optimized" else "unoptimized" in
                  check (Printf.sprintf "%s program's %s build ends normally" s.name build) ok;
                  if not ok then agreed := false;
                  if out <> expected then begin
                    agreed := false;
                    check
                      (Printf.sprintf "%s program's %s build agrees with the evaluator: %s" s.name build
                         (first_difference expected out))
                      false
                  end)
            [ false; true ];
          if !agreed then cover seen;
          if s.name = "I64" then begin
            let rewritten = whiles cgt in
            match evaluated ~bounded:false rewritten with
            | Error why -> check ("I64 program with While loops is evaluated to the end: it stops at " ^ why) false
            | Ok (text, seen) ->
                check "I64 program with While loops evaluates as with Repeat" (text = expected);
                let exe = Filename.concat scratch "I64.whiles.exe" in
                match Driver.executable ~optimize:false ~link:[] rewritten exe with
                | Error f -> check ("I64 program with While loops builds: " ^ String.concat "\n" (Driver.render f)) false
                | Ok () ->
                    let out, ok = printed exe in
                    check "I64 program with While loops ends normally" ok;
                    check ("I64 program with While loops agrees with the evaluator: " ^ first_difference text out) (out = text);
                    if ok && out = text then cover seen
          end;
          Printf.printf "%s: %d results\n%!" s.name (List.length (String.split_on_char '\n' expected) - 1))

let fixtures = "../codegen/fixtures" and goldens = "../codegen/golden"

let fixture name =
  let golden = Filename.concat goldens (name ^ ".out") in
  if not (Sys.file_exists golden) then `Skipped "no golden output"
  else
    match lowered (Filename.concat fixtures name) with
    | Error why -> `Failed ("it is not lowered: " ^ why)
    | Ok cgt -> (
        match time name (fun () -> evaluated ~bounded:true cgt) with
        | Error why -> `Skipped why
        | Ok (text, seen) ->
            let expected = In_channel.with_open_bin golden In_channel.input_all in
            if text = expected then begin
              cover seen;
              `Agreed
            end
            else `Failed (first_difference text expected))

let () =
  Sys.mkdir scratch 0o755;
  Fun.protect
    ~finally:(fun () -> remove scratch)
    (fun () ->
      List.iter scalar_program scalars;
      let t = Unix.gettimeofday () in
      let names = Array.to_list (Sys.readdir fixtures) |> List.sort compare in
      let agreed = ref 0 and skipped = ref [] in
      List.iter
        (fun name ->
          match fixture name with
          | `Agreed -> incr agreed
          | `Skipped why -> skipped := (name, why) :: !skipped
          | `Failed why -> check ("fixture " ^ name ^ " agrees with the evaluator: " ^ why) false)
        names;
      Printf.printf "fixtures: %d agreed, %d stopped, %.1f s\n" !agreed (List.length !skipped) (Unix.gettimeofday () -. t);
      List.iter (fun (n, why) -> Printf.printf "  %s: %s\n" n why) (List.rev !skipped));
  check "every Expr constructor has a sample in the gate" (each_once expr_tag expr_count expr_samples);
  check "every Stat constructor has a sample in the gate" (each_once stat_tag stat_count stat_samples);
  let excused = List.map fst not_reached in
  List.iter
    (fun k ->
      if List.mem k excused then check (k ^ " is reached, so it is no longer excused") (not (Hashtbl.mem covered k))
      else check (k ^ " is reached by a program whose run agreed") (Hashtbl.mem covered k))
    (every_expr @ every_stat @ List.map op_name Machine.all);
  if !failures > 0 then exit 1
