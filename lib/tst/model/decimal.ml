(* A decimal's value as an `@primitives$F32` (types.md §2.9): the single
   nearest the decimal, ties to even, as C's `strtof` reads it.
   [float_of_string] rounds the decimal to a double first, and rounding that
   double to a single again is wrong in exactly one case: when the double
   lands on the midpoint between two singles, the decimal may lie to one side
   of that midpoint, and the second rounding then breaks a tie the decimal
   never had. The exact comparison below settles that case; every other
   double rounds to the same single as the decimal.
   The text is either a literal's digits with its `.`, or a candidate text of
   the runtime's `zane_text_f32` (runtime/block.c): an optional `-`, digits
   with an optional `.`, and an optional `e` exponent with an optional sign.
   The compile-time evaluator reads its F32 candidates through [to_single],
   so its round-trip check matches the runtime's. *)

(* A double rounded to the nearest single, ties to even. *)
let single f = Int32.float_of_bits (Int32.bits_of_float f)

(* A natural number as its decimal digits, most significant first, times a
   small factor. *)
let times digits k =
  let n = String.length digits in
  let out = Bytes.make (n + 2) '0' in
  let carry = ref 0 in
  for i = n - 1 downto 0 do
    let d = ((Char.code digits.[i] - 48) * k) + !carry in
    Bytes.set out (i + 2) (Char.chr (48 + (d mod 10)));
    carry := d / 10
  done;
  Bytes.set out 1 (Char.chr (48 + (!carry mod 10)));
  Bytes.set out 0 (Char.chr (48 + (!carry / 10)));
  Bytes.to_string out

let strip_leading s =
  let n = String.length s in
  let rec go i = if i < n - 1 && s.[i] = '0' then go (i + 1) else i in
  String.sub s (go 0) (n - go 0)

let strip_trailing s =
  let rec go n = if n > 0 && s.[n - 1] = '0' then go (n - 1) else n in
  String.sub s 0 (go (String.length s))

(* A finite, non-negative double as its exact decimal: the integer part and
   the fraction's digits. A double is m * 2^e, which is m * 5^-e / 10^-e when
   e is negative. *)
let exact f =
  let fraction, e = Float.frexp f in
  let m = Int64.of_float (Float.ldexp fraction 53) and e = e - 53 in
  let digits = ref (Int64.to_string m) in
  if e >= 0 then begin
    for _ = 1 to e do digits := times !digits 2 done;
    (strip_leading !digits, "")
  end
  else begin
    for _ = 1 to -e do digits := times !digits 5 done;
    let d = String.make (-e) '0' ^ !digits in
    let cut = String.length d - -e in
    (strip_leading (String.sub d 0 cut), strip_trailing (String.sub d cut (-e)))
  end

(* Which side of [f] the decimal [text] lies on, as [compare] returns it. *)
let compare_decimal text f =
  let whole, fraction =
    match String.index_opt text '.' with
    | Some i -> (String.sub text 0 i, String.sub text (i + 1) (String.length text - i - 1))
    | None -> (text, "")
  in
  let whole = strip_leading (if whole = "" then "0" else whole) and fraction = strip_trailing fraction in
  let f_whole, f_fraction = exact f in
  let by_length = compare (String.length whole) (String.length f_whole) in
  if by_length <> 0 then by_length
  else
    let by_whole = compare whole f_whole in
    if by_whole <> 0 then by_whole
    else
      let width = max (String.length fraction) (String.length f_fraction) in
      let pad s = s ^ String.make (width - String.length s) '0' in
      compare (pad fraction) (pad f_fraction)

(* An unsigned decimal with an exponent as the same decimal without one:
   "1.25e2" is "125", and "1.5e-3" is "0.0015". *)
let plain text =
  match String.index_opt text 'e' with
  | None -> text
  | Some at ->
      let power = int_of_string (String.sub text (at + 1) (String.length text - at - 1)) in
      let mantissa = String.sub text 0 at in
      let whole, fraction =
        match String.index_opt mantissa '.' with
        | Some i -> (String.sub mantissa 0 i, String.sub mantissa (i + 1) (String.length mantissa - i - 1))
        | None -> (mantissa, "")
      in
      let digits = whole ^ fraction and point = String.length whole + power in
      let n = String.length digits in
      if point <= 0 then "0." ^ String.make (-point) '0' ^ digits
      else if point >= n then digits ^ String.make (point - n) '0'
      else String.sub digits 0 point ^ "." ^ String.sub digits point (n - point)

(* The single nearest an unsigned decimal. *)
let unsigned text =
  let d = float_of_string text in
  let r = single d in
  if (not (Float.is_finite d)) || d = r then r
  else
    (* The single on d's other side, and whether d sits halfway between the
       two singles. The text here has no sign, so both singles are non-negative,
       and the next single up is one more in the bits; one past the largest
       finite single is infinity, which is where rounding up from that
       midpoint goes. *)
    let step = if d > r then 1l else -1l in
    let other = Int32.float_of_bits (Int32.add (Int32.bits_of_float r) step) in
    let midpoint =
      if Float.is_finite other && Float.is_finite r then (r +. other) /. 2.
      else Float.ldexp 1. 128 -. Float.ldexp 1. 103
    in
    if midpoint <> d then r
    else
      match compare_decimal (plain text) d with
      | 0 -> r
      | c -> if c > 0 then Float.max r other else Float.min r other

(* Rounding to nearest, ties to even, is symmetric about zero, so a `-`
   negates the unsigned result; "-0" is negative zero. *)
let to_single text =
  if String.length text > 0 && text.[0] = '-' then
    Float.neg (unsigned (String.sub text 1 (String.length text - 1)))
  else unsigned text
