(* The math functions of `@math$` (math.md §2), as a call names them: the
   intrinsic rows' own variant (Tst.Intrinsic.math), which the CGT and the
   back end read under this name. A function keeps its name across the
   scalars it takes: `abs`, `min` and `max` are one variant each for
   integers and floats alike, and codegen picks the instruction by the
   operands' type. *)

type fn = Tst.Intrinsic.math =
  | Bit_and
  | Bit_or
  | Bit_xor
  | Bit_not
  | Shift_left
  | Shift_right
  | Shift_right_logical
  | Rotate_left
  | Rotate_right
  | Pop_count
  | Leading_zeros
  | Trailing_zeros
  | Abs
  | Min
  | Max
  | Sqrt
  | Floor
  | Ceil
  | Trunc
  | Round_even
  | Fma
  | Copy_sign
  | Cbrt
  | Sin
  | Cos
  | Tan
  | Asin
  | Acos
  | Atan
  | Atan2
  | Exp
  | Log
  | Pow
  | Hypot

let all = Tst.Intrinsic.maths

(* The name after `@math$`. *)
let name = Tst.Intrinsic.math_name

(* An approximate function's result is whatever the C math library returns
   where the program runs (math.md §2.6), so no such result is computed ahead
   of time. *)
let exact = function
  | Cbrt | Sin | Cos | Tan | Asin | Acos | Atan | Atan2 | Exp | Log | Pow | Hypot -> false
  | Bit_and | Bit_or | Bit_xor | Bit_not | Shift_left | Shift_right | Shift_right_logical
  | Rotate_left | Rotate_right | Pop_count | Leading_zeros | Trailing_zeros | Abs | Min | Max
  | Sqrt | Floor | Ceil | Trunc | Round_even | Fma | Copy_sign ->
      true
