(* The machine a scalar node runs on (docs/design/optimization.md opt-O5): one
   definition of what each scalar node computes, read by both the code that
   runs it at compile time (Optimize.Eval) and the code that emits it
   (Codegen.Emit).

   A scalar node -- a [Binary], a [Flip], a [Math] or a [Convert], and a
   literal -- names one machine operation, an [instr]: [binary], [flip],
   [math] and [convert] are the one place that choice is made. Each
   operation then has one meaning on the evaluator's scalars, [apply], and
   one translation into LLVM instructions, Emit's [machine], which builds
   the instruction LLVM defines to compute that meaning. The two are held
   together by tests/unit/agreement.ml, which runs every operation on every
   scalar type both ways on a corpus of edge values. *)

open Nodes

(* ---------------------------------------------------------------------- *)
(* Scalars                                                                *)
(* ---------------------------------------------------------------------- *)

(* A double rounded to the nearest single, ties to even. *)
let single f = Int32.float_of_bits (Int32.bits_of_float f)

(* The bits of an integer type. *)
(* Default: only [I8] and [I32] are narrower than 64 bits; every other integer type is 64 bits wide.
   *)
let bits = function Ty.I8 -> 8 | Ty.I32 -> 32 | _ -> 64

(* An integer as a value of [t] holds it: an [I8] its low 8 bits, read
   unsigned, since a byte is unsigned (types.md §2.9); an [I32] its low 32
   bits, read signed; an [I64] all 64. Every integer the evaluator holds is
   in this form, so two equal values are equal [int64]s. *)
let wrap (t : Ty.t) i =
  (* Default: only [I8] and [I32] wrap narrower than 64 bits; every other integer type keeps its
     bits. *)
  match t with Ty.I8 -> Int64.logand i 0xffL | Ty.I32 -> Int64.of_int32 (Int64.to_int32 i) | _ -> i

(* A NaN's sign and payload are the machine's, and no program can tell one
   NaN from another, so every NaN is one canonical NaN: the same source
   folds the same way on any machine (opt-O6). *)
let canonical f = if Float.is_nan f then Int64.float_of_bits 0x7FF8_0000_0000_0000L else f

(* A float as a value of [t] holds it: an [F32]'s rounded once to a single,
   which is the only rounding the machine's own single operation makes. *)
(* Default: only [F32] rounds to a single; every other float type is a double already. *)
let round (t : Ty.t) f = canonical (match t with Ty.F32 -> single f | _ -> f)

(* The least and the greatest value of the integer type [t]. *)
let ends t =
  match bits t with
  | 8 -> (0L, 255L)
  | 32 -> (Int64.of_int32 Int32.min_int, Int64.of_int32 Int32.max_int)
  | _ -> (Int64.min_int, Int64.max_int)

(* The floats of type [from] that truncate toward zero into the signed
   integer type [t]: those above [lower], or at it when [inclusive], and
   below [upper]. Each bound is exact in [from]. The first float below
   -2^31 that truncates out of an [I32] is -2^31 - 1 when a double holds
   it; an [F32] holds nothing between -2^31 and the next float below, and
   neither holds anything between -2^63 and the next below it. *)
let truncation ~from t =
  let half = Float.pow 2. (float_of_int (bits t - 1)) in
  if bits t = 32 && from = Ty.F64 then (Float.neg half -. 1., false, half) else (Float.neg half, true, half)

let truncates_into ~from t f =
  let lower, inclusive, upper = truncation ~from t in
  (if inclusive then f >= lower else f > lower) && f < upper

(* An integer to the nearest float of [t], rounded once. A double holds
   every [I64] up to 2^53 exactly; above that, an integer is first rounded
   to odd, which keeps a later rounding to an [F32] from rounding twice. *)
let to_float t (i : int64) =
  match t with
  | Ty.F32 ->
      let limit = Int64.shift_left 1L 53 in
      if Int64.compare i (Int64.neg limit) > 0 && Int64.compare i limit < 0 then single (Int64.to_float i)
      else if Int64.equal i Int64.min_int then single (Int64.to_float i)
      else
        let m = Int64.abs i in
        let kept = Int64.logand m (Int64.lognot 0x7FFL) in
        let odd = if Int64.equal kept m then kept else Int64.logor kept 0x800L in
        let f = single (Int64.to_float odd) in
        if Int64.compare i 0L < 0 then Float.neg f else f
  (* Default: only [F32] needs its own rounding; every other float type takes the double as it is.
     *)
  | _ -> Int64.to_float i

(* To nearest, a tie to the even neighbour, as LLVM's `llvm.rint` in the
   default rounding mode. Past 2^52 a double holds only integers. *)
let round_even x =
  if (not (Float.is_finite x)) || Float.abs x >= 0x1p52 then x
  else
    let r = Float.round x in
    if Float.abs (x -. Float.trunc x) = 0.5 then 2. *. Float.round (x /. 2.) else r

(* ---------------------------------------------------------------------- *)
(* Operations                                                             *)
(* ---------------------------------------------------------------------- *)

(* The operations a scalar node can name, each as the instruction LLVM
   defines it, on operands of the [instr]'s type:

   - integers wrap at their type's width: [Add], [Mul], [Neg], the bit
     operations, the shifts (whose count is taken modulo the width) and the
     rotations; [Div] gives zero for a division by zero, and wraps for the
     most negative value over -1 (operators.md §2.6), around LLVM's
     [sdiv];
   - [Eq], and [Less] signed or [Less_unsigned] (a byte's), give a [Bool];
   - [Or], [And] and [Not] are also a [Bool]'s `+`, `*` and `~`;
   - floats are IEEE, each result rounded once to the type: comparisons are
     ordered, so a NaN is neither equal to nor less than anything;
     [Minimum] and [Maximum] are IEEE 754's, which a NaN wins and in which
     a negative zero is the lesser zero; [Copy_sign] takes a NaN's sign as
     positive (math.md §2.5);
   - [Library] is an approximate function of the C math library, whose
     result is that library's where the program runs (math.md §2.6);
   - the casts: an integer widened by its sign ([Sext]) or, a byte, by
     zeros ([Zext]), or wrapped to its low bits ([Trunc]); an integer
     rounded to the nearest float ([Sitofp]); a float widened ([Fpext]) or
     rounded ([Fptrunc]); a float truncated toward zero to an integer,
     saturating at the integer's ends and giving zero for a NaN
     ([Fptosi_sat]); a value kept as it is ([Same]); and the experimental
     encodings of an address in 32 bits (Ref32). *)
type op =
  | Add
  | Mul
  | Div
  | Neg
  | Eq
  | Less
  | Less_unsigned
  | Or
  | And
  | Xor
  | Not
  | Shl
  | Ashr
  | Lshr
  | Rotl
  | Rotr
  | Popcount
  | Clz
  | Ctz
  | Abs
  | Smin
  | Smax
  | Fadd
  | Fmul
  | Fdiv
  | Fneg
  | Feq
  | Fless
  | Fabs
  | Minimum
  | Maximum
  | Sqrt
  | Floor
  | Ceil
  | Ftrunc
  | Rint
  | Fma
  | Copy_sign
  | Library of Math.fn
  | Sext
  | Zext
  | Trunc
  | Sitofp
  | Fpext
  | Fptrunc
  | Fptosi_sat
  | Same
  | Encode_ref
  | Decode_ref
  | Encode_box
  | Decode_box

(* An operation on operands of type [on], giving a value of type [gives]. *)
type instr = { op : op; on : Ty.t; gives : Ty.t }

(* Default: only [I8], [I32] and [I64] are integers here; every other type is not. *)
let integer = function Ty.I8 | Ty.I32 | Ty.I64 -> true | _ -> false
(* Default: only [F32] and [F64] are floats; every other type is not. *)
let float = function Ty.F32 | Ty.F64 -> true | _ -> false

(* The operation `op` names on operands of type [t], when it has one. *)
let binary (op : Expr.binop) (t : Ty.t) =
  let on o gives = Some { op = o; on = t; gives } in
  match (t, op) with
  | (Ty.I64 | Ty.I32), Expr.Add -> on Add t
  | (Ty.I64 | Ty.I32), Expr.Mul -> on Mul t
  | (Ty.I64 | Ty.I32), Expr.Div -> on Div t
  | (Ty.I64 | Ty.I32 | Ty.I8 | Ty.I1), Expr.Eq -> on Eq Ty.I1
  | Ty.I8, Expr.Less -> on Less_unsigned Ty.I1
  | (Ty.I64 | Ty.I32), Expr.Less -> on Less Ty.I1
  | (Ty.F64 | Ty.F32), Expr.Add -> on Fadd t
  | (Ty.F64 | Ty.F32), Expr.Mul -> on Fmul t
  | (Ty.F64 | Ty.F32), Expr.Div -> on Fdiv t
  | (Ty.F64 | Ty.F32), Expr.Eq -> on Feq Ty.I1
  | (Ty.F64 | Ty.F32), Expr.Less -> on Fless Ty.I1
  | Ty.I1, Expr.Add -> on Or t
  | Ty.I1, Expr.Mul -> on And t
  (* Default: an operator on any other type has no machine operation, so the caller does not fold
     it. *)
  | _ -> None

(* `~` on a value of type [t]: an integer negated, a float's sign flipped,
   a [Bool] inverted. *)
let flip (t : Ty.t) =
  let on o = Some { op = o; on = t; gives = t } in
  (* Default: only an integer, a float and a boolean can be flipped; any other type has no
     operation, so the caller does not fold it. *)
  match t with Ty.I64 | Ty.I32 -> on Neg | Ty.F64 | Ty.F32 -> on Fneg | Ty.I1 -> on Not | _ -> None

(* A math function of `@math$` (math.md §2) on operands of type [t], the
   function's result type too. An approximate function is the library's. *)
let math (fn : Math.fn) (t : Ty.t) =
  let f = float t in
  let op =
    match fn with
    | Math.Bit_and -> And
    | Math.Bit_or -> Or
    | Math.Bit_xor -> Xor
    | Math.Bit_not -> Not
    | Math.Shift_left -> Shl
    | Math.Shift_right -> Ashr
    | Math.Shift_right_logical -> Lshr
    | Math.Rotate_left -> Rotl
    | Math.Rotate_right -> Rotr
    | Math.Pop_count -> Popcount
    | Math.Leading_zeros -> Clz
    | Math.Trailing_zeros -> Ctz
    | Math.Abs -> if f then Fabs else Abs
    | Math.Min -> if f then Minimum else Smin
    | Math.Max -> if f then Maximum else Smax
    | Math.Sqrt -> Sqrt
    | Math.Floor -> Floor
    | Math.Ceil -> Ceil
    | Math.Trunc -> Ftrunc
    | Math.Round_even -> Rint
    | Math.Fma -> Fma
    | Math.Copy_sign -> Copy_sign
    | Math.Cbrt | Math.Sin | Math.Cos | Math.Tan | Math.Asin | Math.Acos | Math.Atan | Math.Atan2 | Math.Exp
    | Math.Log | Math.Pow | Math.Hypot ->
        Library fn
  in
  { op; on = t; gives = t }

(* A scalar of type [from] converted to [into] (types.md §2.9), when the
   two have a conversion. *)
let convert (from : Ty.t) (into : Ty.t) =
  let on o = Some { op = o; on = from; gives = into } in
  match (from, into) with
  | Ty.Ptr, Ty.Ref -> on Encode_ref
  | Ty.Ref, Ty.Ptr -> on Decode_ref
  | Ty.Ptr, Ty.Box32 -> on Encode_box
  | Ty.Box32, Ty.Ptr -> on Decode_box
  | (Ty.Ptr | Ty.Ref | Ty.Box32), (Ty.Ptr | Ty.Ref | Ty.Box32) when from = into -> on Same
  | _ when integer from && integer into ->
      if bits from < bits into then on (if from = Ty.I8 then Zext else Sext)
      else if bits from > bits into then on Trunc
      else on Same
  | (Ty.I32 | Ty.I64), (Ty.F32 | Ty.F64) -> on Sitofp
  | Ty.F32, Ty.F64 -> on Fpext
  | Ty.F64, Ty.F32 -> on Fptrunc
  | (Ty.F32 | Ty.F64), (Ty.F32 | Ty.F64) -> on Same
  | (Ty.F32 | Ty.F64), (Ty.I32 | Ty.I64) -> on Fptosi_sat
  (* Default: any other pair of types has no conversion, so the caller does not fold it. *)
  | _ -> None

(* How a fold treats an operation (opt-O3): every one is computed at compile
   time but a library function, whose result is the C library's where the
   program runs, which the compiler's own may not match, and an [F32]
   `fma`, which the evaluator's doubles would round twice. Those give a
   value only the running program has. *)
let folds { op; on; _ } : Runtime.fold =
  (* Default: only a library function and a single-precision fused multiply-add read the running
     machine; every other operation computes the same value at compile time. *)
  match (op, on) with Library _, _ | Fma, Ty.F32 -> Runtime.Input | _ -> Runtime.Computed

(* ---------------------------------------------------------------------- *)
(* Meaning                                                                *)
(* ---------------------------------------------------------------------- *)

(* A scalar as the evaluator holds it: an integer in [wrap]'s form, a
   float as a double, rounded to its type, and a [Bool]. An address is not
   a scalar: the casts between its encodings keep it as it is. *)
type scalar = Int of int64 | Float of float | Bool of bool

exception No_meaning

(* An approximate function of the C math library, computed by the build
   machine's own, through OCaml's, in double precision. Only a `comptime`
   run computes one, since [folds] gives it as an input
   (docs/design/comptime.md ct-K6). *)
let library (fn : Math.fn) args =
  match (fn, args) with
  | Math.Cbrt, [ a ] -> Float.cbrt a
  | Math.Sin, [ a ] -> Float.sin a
  | Math.Cos, [ a ] -> Float.cos a
  | Math.Tan, [ a ] -> Float.tan a
  | Math.Asin, [ a ] -> Float.asin a
  | Math.Acos, [ a ] -> Float.acos a
  | Math.Atan, [ a ] -> Float.atan a
  | Math.Atan2, [ a; b ] -> Float.atan2 a b
  | Math.Exp, [ a ] -> Float.exp a
  | Math.Log, [ a ] -> Float.log a
  | Math.Pow, [ a; b ] -> Float.pow a b
  | Math.Hypot, [ a; b ] -> Float.hypot a b
  | _ -> raise No_meaning

(* What [instr] computes from [args], or [No_meaning] when they are not
   the operands it takes. *)
let apply { op; on = t; gives } args =
  let width = bits t in
  let unsigned a = if width = 64 then a else Int64.logand a (Int64.pred (Int64.shift_left 1L width)) in
  let count c = Int64.to_int (Int64.logand c (Int64.of_int (width - 1))) in
  let rotate a n =
    let u = unsigned a in
    if n = 0 then a else wrap t (Int64.logor (Int64.shift_left u n) (Int64.shift_right_logical u (width - n)))
  in
  let rec ones a n = if Int64.equal a 0L then n else ones (Int64.logand a (Int64.pred a)) (n + 1) in
  let rec length a n = if Int64.equal a 0L then n else length (Int64.shift_right_logical a 1) (n + 1) in
  let rec zeros a n =
    if n = width || Int64.logand a 1L = 1L then n else zeros (Int64.shift_right_logical a 1) (n + 1)
  in
  let least a b =
    if Float.is_nan a || Float.is_nan b then Float.nan
    else if a = b then if Float.sign_bit a then a else b
    else if a < b then a
    else b
  in
  let greatest a b =
    if Float.is_nan a || Float.is_nan b then Float.nan
    else if a = b then if Float.sign_bit a then b else a
    else if a > b then a
    else b
  in
  let int i = Int (wrap t i) and fl f = Float (round gives f) in
  match (op, args) with
  | Add, [ Int a; Int b ] -> int (Int64.add a b)
  | Mul, [ Int a; Int b ] -> int (Int64.mul a b)
  | Div, [ Int _; Int 0L ] -> Int 0L
  | Div, [ Int a; Int -1L ] -> int (Int64.neg a)
  | Div, [ Int a; Int b ] -> int (Int64.div a b)
  | Neg, [ Int a ] -> int (Int64.neg a)
  | Eq, [ Int a; Int b ] -> Bool (Int64.equal a b)
  | Eq, [ Bool a; Bool b ] -> Bool (a = b)
  | Less, [ Int a; Int b ] -> Bool (Int64.compare a b < 0)
  | Less_unsigned, [ Int a; Int b ] -> Bool (Int64.unsigned_compare a b < 0)
  | Or, [ Bool a; Bool b ] -> Bool (a || b)
  | And, [ Bool a; Bool b ] -> Bool (a && b)
  | Not, [ Bool a ] -> Bool (not a)
  | Or, [ Int a; Int b ] -> int (Int64.logor a b)
  | And, [ Int a; Int b ] -> int (Int64.logand a b)
  | Xor, [ Int a; Int b ] -> int (Int64.logxor a b)
  | Not, [ Int a ] -> int (Int64.lognot a)
  | Shl, [ Int a; Int c ] -> int (Int64.shift_left a (count c))
  | Ashr, [ Int a; Int c ] -> int (Int64.shift_right a (count c))
  | Lshr, [ Int a; Int c ] -> int (Int64.shift_right_logical (unsigned a) (count c))
  | Rotl, [ Int a; Int c ] -> Int (rotate a (count c))
  | Rotr, [ Int a; Int c ] -> Int (rotate a ((width - count c) mod width))
  | Popcount, [ Int a ] -> Int (Int64.of_int (ones (unsigned a) 0))
  | Clz, [ Int a ] -> Int (Int64.of_int (width - length (unsigned a) 0))
  | Ctz, [ Int a ] -> Int (Int64.of_int (zeros (unsigned a) 0))
  | Abs, [ Int a ] -> Int (if Int64.compare a 0L < 0 then wrap t (Int64.neg a) else a)
  | Smin, [ Int a; Int b ] -> Int (if Int64.compare a b <= 0 then a else b)
  | Smax, [ Int a; Int b ] -> Int (if Int64.compare a b >= 0 then a else b)
  | Fadd, [ Float a; Float b ] -> fl (a +. b)
  | Fmul, [ Float a; Float b ] -> fl (a *. b)
  | Fdiv, [ Float a; Float b ] -> fl (a /. b)
  | Fneg, [ Float a ] -> fl (Float.neg a)
  | Feq, [ Float a; Float b ] -> Bool (a = b)
  | Fless, [ Float a; Float b ] -> Bool (a < b)
  | Fabs, [ Float a ] -> fl (Float.abs a)
  | Minimum, [ Float a; Float b ] -> fl (least a b)
  | Maximum, [ Float a; Float b ] -> fl (greatest a b)
  | Sqrt, [ Float a ] -> fl (Float.sqrt a)
  | Floor, [ Float a ] -> fl (Float.floor a)
  | Ceil, [ Float a ] -> fl (Float.ceil a)
  | Ftrunc, [ Float a ] -> fl (Float.trunc a)
  | Rint, [ Float a ] -> fl (round_even a)
  | Fma, [ Float a; Float b; Float c ] -> fl (Float.fma a b c)
  | Copy_sign, [ Float m; Float s ] -> fl (if Float.is_nan s then Float.abs m else Float.copy_sign m s)
  | Library fn, args ->
      fl (library fn (List.map (function Float a -> a | _ -> raise No_meaning) args))
  | (Sext | Zext | Trunc | Same), [ Int a ] -> Int (wrap gives a)
  | Sitofp, [ Int a ] -> Float (to_float gives a)
  | (Fpext | Fptrunc | Same), [ Float a ] -> fl a
  | Fptosi_sat, [ Float a ] ->
      let least, most = ends gives in
      if Float.is_nan a then Int 0L
      else if truncates_into ~from:t gives a then Int (Int64.of_float (Float.trunc a))
      else Int (if a < 0. then least else most)
  | Same, [ Bool a ] -> Bool a
  (* Default: an operation given operands of a type it does not take stops
     here on purpose, so the evaluator gives up on the expression rather
     than compute a value the machine would not. *)
  | _ -> raise No_meaning

(* Whether [instr] keeps an address as it is, which the evaluator, holding
   no address's bits, does for every encoding of one. *)
(* Default: only [Ptr], [Ref] and [Box32] hold an address; any other type, a new one included, is a
   scalar the evaluator can compute. *)
let keeps_address { on; _ } = match on with Ty.Ptr | Ty.Ref | Ty.Box32 -> true | _ -> false

(* Every operation, for the tests: each [Library] function once. *)
let all =
  [ Add; Mul; Div; Neg; Eq; Less; Less_unsigned; Or; And; Xor; Not; Shl; Ashr; Lshr; Rotl; Rotr; Popcount; Clz; Ctz;
    Abs; Smin; Smax; Fadd; Fmul; Fdiv; Fneg; Feq; Fless; Fabs; Minimum; Maximum; Sqrt; Floor; Ceil; Ftrunc; Rint; Fma;
    Copy_sign; Sext; Zext; Trunc; Sitofp; Fpext; Fptrunc; Fptosi_sat; Same; Encode_ref; Decode_ref; Encode_box;
    Decode_box ]
  @ List.filter_map (fun fn -> match (math fn Ty.F64).op with Library _ as l -> Some l | _ -> None) Math.all
