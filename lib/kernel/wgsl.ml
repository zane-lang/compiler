(* The parts of a kernel's shader that depend only on a type or a scalar
   operation (docs/experiments/gpu-kernels): the shader's name for a type of
   the code-generation tree, the functions that read and write a value of the
   type in the bytes Zane lays it out in, and the shader expression for each
   operation of [Cgt.Machine]. *)

open Cgt.Nodes
module Machine = Cgt.Machine

(* Why a function cannot run as a kernel. *)
exception Refused of string

let refuse fmt = Printf.ksprintf (fun s -> raise (Refused s)) fmt

type t = {
  types : (Ty.t, string) Hashtbl.t;
  (* The functions written so far, by name, and their text, each after the
     functions it calls. *)
  written : (string, unit) Hashtbl.t;
  text : Buffer.t;
  mutable wide_float : bool;
}

let create () = { types = Hashtbl.create 16; written = Hashtbl.create 32; text = Buffer.create 4096; wide_float = false }

(* A type without its [Packed] nodes: packing changes where a value's bytes
   are, which the read and write functions handle, and not its members. *)
let rec plain (t : Ty.t) : Ty.t =
  match t with
  | Ty.Packed t -> plain t
  | Ty.Struct ts -> Ty.Struct (List.map plain ts)
  | Ty.Sum ts -> Ty.Sum (List.map plain ts)
  | Ty.Array (e, n) -> Ty.Array (plain e, n)
  | Ty.Void | Ty.I1 | Ty.I8 | Ty.I32 | Ty.I64 | Ty.F32 | Ty.F64 | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32 -> t

(* Whether a value of the type holds nothing, so that no shader value stands
   for it: a shader has no empty struct and no array of length 0. *)
let rec empty (t : Ty.t) =
  match t with
  | Ty.Void -> true
  | Ty.Struct ts -> List.for_all empty ts
  | Ty.Packed t -> empty t
  | Ty.Array (e, n) -> n = 0 || empty e
  | Ty.Sum _ | Ty.I1 | Ty.I8 | Ty.I32 | Ty.I64 | Ty.F32 | Ty.F64 | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32 ->
      false

(* The members whose types are not empty, each with its index. *)
let held ts = List.filter (fun (_, t) -> not (empty t)) (List.mapi (fun i t -> (i, t)) ts)

(* A shader function or type, written once under [name]. [body] is made first,
   so that what it names is written before it. *)
let once st name body =
  if not (Hashtbl.mem st.written name) then begin
    Hashtbl.replace st.written name ();
    let text = body () in
    Buffer.add_string st.text text;
    Buffer.add_char st.text '\n'
  end;
  name

(* The shader's type for the values of [t], none of which holds an address.
   A struct has a member `m<i>` for each member whose type is not empty, and a
   sum has its tag and a member `p<i>` for each such case. *)
let rec name st (t : Ty.t) =
  match plain t with
  | Ty.I1 -> "bool"
  | Ty.I8 -> "u32"
  | Ty.I32 -> "i32"
  | Ty.I64 -> "i64"
  | Ty.F32 -> "f32"
  | Ty.F64 ->
      st.wide_float <- true;
      "f64"
  | Ty.Array (e, n) -> Printf.sprintf "array<%s, %d>" (name st e) n
  | (Ty.Struct ts | Ty.Sum ts) as t -> (
      match Hashtbl.find_opt st.types t with
      | Some known -> known
      | None ->
          (* Default: only a sum has a tag; a struct is all members. *)
          let letter, first = match t with Ty.Sum _ -> ("p", [ "tag: u32" ]) | _ -> ("m", []) in
          let members = first @ List.map (fun (i, t) -> Printf.sprintf "%s%d: %s" letter i (name st t)) (held ts) in
          let known = Printf.sprintf "T%d" (Hashtbl.length st.types) in
          Hashtbl.replace st.types t known;
          Buffer.add_string st.text (Printf.sprintf "struct %s { %s, }\n" known (String.concat ", " members));
          known)
  | (Ty.Void | Ty.Packed _ | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32) as t ->
      Diagnostic.bug ("kernel: no shader type for " ^ Ty.to_string t)

(* The type's name as part of a function's name. *)
let tag st t = String.map (fun c -> match c with 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' -> c | _ -> '_') (name st t)

(* A layout, told apart from every other in the name of the functions that
   read and write it. *)
let layout_key t = String.sub (Digest.to_hex (Digest.string (Ty.to_string t))) 0 8

let zero st t = name st t ^ "()"

(* ---------------------------------------------------------------------- *)
(* Literals                                                               *)
(* ---------------------------------------------------------------------- *)

(* The shader's compiler computes an operation on literals itself, and
   refuses one that overflows or that it has no 64-bit version of, so
   [Translate] puts a literal in a variable before an operation on literals
   alone. A literal starts with a digit, a sign or a parenthesis, and every
   other operand is an identifier. *)
let is_literal s = s <> "" && match s.[0] with '0' .. '9' | '-' | '(' -> true | _ -> s = "true" || s = "false"

let int (t : Ty.t) i =
  match t with
  | Ty.I8 -> Printf.sprintf "%Ldu" (Machine.wrap Ty.I8 i)
  | Ty.I32 when Int64.equal (Machine.wrap Ty.I32 i) (Int64.of_int32 Int32.min_int) -> "(-2147483647i - 1i)"
  | Ty.I32 -> Printf.sprintf "%Ldi" (Machine.wrap Ty.I32 i)
  | Ty.I64 when Int64.equal i Int64.min_int -> "(i64(0x8000000000000000lu))"
  | Ty.I64 -> Printf.sprintf "%Ldli" i
  (* Default: only the three integer types have integer literals. *)
  | _ -> Diagnostic.bug ("kernel: an integer literal of type " ^ Ty.to_string t)

(* A literal, or nothing for an infinity or a NaN, which a shader has no
   literal for. *)
let float (t : Ty.t) f =
  if not (Float.is_finite f) then None
  (* Default: only [F32] has the short form; the other float type is [F64]. *)
  else Some (match t with Ty.F32 -> Printf.sprintf "%.9ef" f | _ -> Printf.sprintf "%.17elf" f)

(* ---------------------------------------------------------------------- *)
(* Bytes                                                                  *)
(* ---------------------------------------------------------------------- *)

(* A buffer is an array of 32-bit words, and a value lies in it at any byte.
   [rem] is the byte's remainder by 4 when it is known, which picks the words
   a read takes without a test in the shader. *)
type rem = int option

let shifted (rem : rem) k = Option.map (fun r -> (r + k) land 3) rem
let suffix = function Some r -> Printf.sprintf "_%d" r | None -> ""

let read_byte st buffer rem =
  once st (Printf.sprintf "byte_%s%s" buffer (suffix rem)) (fun () ->
      let shift = match rem with Some r -> Printf.sprintf "%du" (8 * r) | None -> "((o & 3u) * 8u)" in
      Printf.sprintf "fn byte_%s%s(o: u32) -> u32 { return (%s[o >> 2u] >> %s) & 255u; }" buffer (suffix rem) buffer shift)

let read_word st buffer rem =
  let f = Printf.sprintf "word_%s%s" buffer (suffix rem) in
  once st f (fun () ->
      match rem with
      | Some 0 -> Printf.sprintf "fn %s(o: u32) -> u32 { return %s[o >> 2u]; }" f buffer
      | Some r ->
          Printf.sprintf "fn %s(o: u32) -> u32 { let w = o >> 2u; return (%s[w] >> %du) | (%s[w + 1u] << %du); }" f buffer (8 * r)
            buffer
            (32 - (8 * r))
      | None ->
          Printf.sprintf
            "fn %s(o: u32) -> u32 { let w = o >> 2u; let s = (o & 3u) * 8u; if (s == 0u) { return %s[w]; } return (%s[w] >> s) | \
             (%s[w + 1u] << (32u - s)); }"
            f buffer buffer buffer)

(* How a sum's bytes give its live case (Nodes.Ty): the case numbers the
   values of one byte stand for, or a tag of its own. *)
type sum = Tag_byte | Tag_word | Spare_byte of Ty.byte_niche

let sum_form (t : Ty.t) =
  match t with
  | Ty.Packed _ -> Tag_byte
  | Ty.Sum ts -> ( match Ty.byte_niche ts with Some n -> Spare_byte n | None -> Tag_word)
  (* Default: only a sum has a form. *)
  | _ -> Diagnostic.bug "kernel: the form of a type that is no sum"

(* Default: only a sum has cases. *)
let cases (t : Ty.t) = match t with Ty.Sum ts | Ty.Packed (Ty.Sum ts) -> ts | _ -> []

(* The cases other than [case], in order: the [k]th is the [k]th unused value
   of the payload's spare byte. *)
let others ts case = List.filter (fun i -> i <> case) (List.init (List.length ts) Fun.id)

(* The function that reads the live case of the sum [t] at a byte. *)
let read_tag st buffer rem (t : Ty.t) =
  let f = Printf.sprintf "tag_%s_%s%s_%s" buffer (tag st t) (suffix rem) (layout_key t) in
  once st f (fun () ->
      let body =
        match sum_form t with
        | Tag_byte -> Printf.sprintf "return %s(o);" (read_byte st buffer rem)
        | Tag_word -> Printf.sprintf "return %s(o);" (read_word st buffer rem)
        | Spare_byte n ->
            Printf.sprintf "let b = %s(o + %du); %s return %du;"
              (read_byte st buffer (shifted rem n.Ty.at))
              n.Ty.at
              (String.concat " "
                 (List.mapi (fun k i -> Printf.sprintf "if (b == %du) { return %du; }" (n.Ty.first + k) i) (others (cases t) n.Ty.case)))
              n.Ty.case
      in
      Printf.sprintf "fn %s(o: u32) -> u32 { %s }" f body)

(* The bytes from one of an array's elements to the next. *)
let stride e =
  let size, align = Ty.size_align e in
  Ty.round_up size align

(* The function that reads a value of [t] from the byte [o] of [buffer]. Two
   types with one shader type may differ in their bytes, so the name carries
   the layout. *)
let rec read st buffer rem (t : Ty.t) =
  let f = Printf.sprintf "read_%s_%s%s_%s" buffer (tag st t) (suffix rem) (layout_key t) in
  let at k = if k = 0 then "o" else Printf.sprintf "o + %du" k in
  let part k t = Printf.sprintf "%s(%s)" (read st buffer (shifted rem k) t) (at k) in
  let word k = Printf.sprintf "%s(%s)" (read_word st buffer (shifted rem k)) (at k) in
  let wide () = Printf.sprintf "u64(%s) | (u64(%s) << 32u)" (word 0) (word 4) in
  once st f (fun () ->
      let body =
        match t with
        | Ty.I1 -> Printf.sprintf "return %s(o) != 0u;" (read_byte st buffer rem)
        | Ty.I8 -> Printf.sprintf "return %s(o);" (read_byte st buffer rem)
        | Ty.I32 -> Printf.sprintf "return bitcast<i32>(%s);" (word 0)
        | Ty.F32 -> Printf.sprintf "return bitcast<f32>(%s);" (word 0)
        | Ty.I64 -> Printf.sprintf "return bitcast<i64>(%s);" (wide ())
        | Ty.F64 -> Printf.sprintf "return bitcast<f64>(%s);" (wide ())
        | Ty.Struct ts | Ty.Packed (Ty.Struct ts) ->
            let offsets = Ty.member_offsets t in
            Printf.sprintf "return %s(%s);" (name st t)
              (String.concat ", " (List.map (fun (i, m) -> part (List.nth offsets i) m) (held ts)))
        | Ty.Sum ts | Ty.Packed (Ty.Sum ts) ->
            let payload = Ty.payload_at t in
            Printf.sprintf "var r = %s; r.tag = %s(o); %s return r;" (zero st t)
              (read_tag st buffer rem t)
              (String.concat " "
                 (List.map (fun (i, m) -> Printf.sprintf "if (r.tag == %du) { r.p%d = %s; }" i i (part payload m)) (held ts)))
        | Ty.Array (e, n) ->
            let size = stride e in
            let each = read st buffer (if size land 3 = 0 then rem else None) e in
            Printf.sprintf "var r = %s; for (var i = 0u; i < %du; i++) { r[i] = %s(o + i * %du); } return r;" (zero st t) n each size
        (* Default: a packed form of any other type is laid out as that type is. *)
        | Ty.Packed t -> Printf.sprintf "return %s(o);" (read st buffer rem t)
        | Ty.Void | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32 ->
            Diagnostic.bug ("kernel: a read of " ^ Ty.to_string t)
      in
      Printf.sprintf "fn %s(o: u32) -> %s { %s }" f (name st t) body)

(* The function that writes a value of [t] at the byte [o] of `element`, the
   words of the one element this invocation makes, which start as zeros. *)
let rec write st (t : Ty.t) =
  let put_byte () = once st "put_byte" (fun () -> "fn put_byte(o: u32, v: u32) { element[o >> 2u] |= v << ((o & 3u) * 8u); }") in
  let put_word () =
    once st "put_word" (fun () ->
        "fn put_word(o: u32, v: u32) { let w = o >> 2u; let s = (o & 3u) * 8u; element[w] |= v << s; if (s != 0u) { element[w + 1u] \
         |= v >> (32u - s); } }")
  in
  let f = Printf.sprintf "write_%s_%s" (tag st t) (layout_key t) in
  let at k = if k = 0 then "o" else Printf.sprintf "o + %du" k in
  let part k t v = Printf.sprintf "%s(%s, %s);" (write st t) (at k) v in
  once st f (fun () ->
      let wide bits = Printf.sprintf "let b = %s; %s(o, u32(b & 4294967295lu)); %s(o + 4u, u32(b >> 32u));" bits (put_word ()) (put_word ()) in
      let body =
        match t with
        | Ty.I1 -> Printf.sprintf "%s(o, select(0u, 1u, v));" (put_byte ())
        | Ty.I8 -> Printf.sprintf "%s(o, v);" (put_byte ())
        | Ty.I32 | Ty.F32 -> Printf.sprintf "%s(o, bitcast<u32>(v));" (put_word ())
        | Ty.I64 | Ty.F64 -> wide "bitcast<u64>(v)"
        | Ty.Struct ts | Ty.Packed (Ty.Struct ts) ->
            let offsets = Ty.member_offsets t in
            String.concat " " (List.map (fun (i, m) -> part (List.nth offsets i) m (Printf.sprintf "v.m%d" i)) (held ts))
        | Ty.Sum ts | Ty.Packed (Ty.Sum ts) ->
            let payload = Ty.payload_at t in
            let mark =
              match sum_form t with
              | Tag_byte -> Printf.sprintf "%s(o, v.tag);" (put_byte ())
              | Tag_word -> Printf.sprintf "%s(o, v.tag);" (put_word ())
              | Spare_byte n ->
                  String.concat " "
                    (List.mapi
                       (fun k i -> Printf.sprintf "if (v.tag == %du) { %s(o + %du, %du); }" i (put_byte ()) n.Ty.at (n.Ty.first + k))
                       (others ts n.Ty.case))
            in
            String.concat " "
              (mark
              :: List.map
                   (fun (i, m) -> Printf.sprintf "if (v.tag == %du) { %s }" i (part payload m (Printf.sprintf "v.p%d" i)))
                   (held ts))
        | Ty.Array (e, n) ->
            Printf.sprintf "var a = v; for (var i = 0u; i < %du; i++) { %s(o + i * %du, a[i]); }" n (write st e) (stride e)
        (* Default: a packed form of any other type is laid out as that type is. *)
        | Ty.Packed t -> Printf.sprintf "%s(o, v);" (write st t)
        | Ty.Void | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32 ->
            Diagnostic.bug ("kernel: a write of " ^ Ty.to_string t)
      in
      Printf.sprintf "fn %s(o: u32, v: %s) { %s }" f (name st t) body)

(* ---------------------------------------------------------------------- *)
(* Scalar operations                                                      *)
(* ---------------------------------------------------------------------- *)

(* A function of the shader over scalars of [t], written once for each type.
   [body] names the parameters `a` and `b`. *)
let helper st what (t : Ty.t) ~params ~gives body =
  let f = Printf.sprintf "%s_%s" what (Ty.to_string t) in
  let params = String.concat ", " (List.map (fun p -> Printf.sprintf "%s: %s" p (name st t)) params) in
  once st f (fun () -> Printf.sprintf "fn %s(%s) -> %s { %s }" f params (name st gives) (body ()))

(* Whether the float [x] of type [t] is a NaN, read from its bits: a shader's
   compiler may assume that no comparison sees a NaN. *)
let is_nan (t : Ty.t) x =
  match t with
  | Ty.F32 -> Printf.sprintf "(bitcast<u32>(%s) & 2147483647u) > 2139095040u" x
  (* Default: the other float type is [F64]. *)
  | _ -> Printf.sprintf "(bitcast<u64>(%s) & 9223372036854775807lu) > 9218868437227405312lu" x

let negative (t : Ty.t) x =
  match t with
  | Ty.F32 -> Printf.sprintf "(bitcast<u32>(%s) >> 31u) == 1u" x
  (* Default: the other float type is [F64]. *)
  | _ -> Printf.sprintf "(bitcast<u64>(%s) >> 63u) == 1lu" x

(* The shader expression for [i] on [args], none of them literals when all
   of them would be. *)
let operation st (i : Machine.instr) args =
  let { Machine.op; on = t; gives } = i in
  let call f = Printf.sprintf "%s(%s)" f (String.concat ", " args) in
  let p = Printf.sprintf in
  let width = Machine.bits t in
  let helper = helper st in
  (* A byte is held in 32 bits, of which only the low 8 are its own. *)
  let kept s = if t = Ty.I8 then p "(%s) & 255u" s else s in
  let count b = p "(u32(%s) & %du)" b (width - 1) in
  (* Default: an integer of at most 32 bits is held in 32. *)
  let unsigned = match t with Ty.I64 -> "u64" | _ -> "u32" in
  let right a n = if t = Ty.I8 then p "(%s >> %s)" a n else p "bitcast<%s>(bitcast<%s>(%s) >> %s)" (name st t) unsigned a n in
  let halves f = helper f t ~params:[ "a" ] ~gives:t in
  let approximate (fn : Cgt.Math.fn) =
    if t <> Ty.F32 then
      refuse "takes a sine, a power or another approximate function of a 64-bit float, which shaders have only for 32-bit floats";
    match fn with
    | Cgt.Math.Sin -> call "sin"
    | Cgt.Math.Cos -> call "cos"
    | Cgt.Math.Tan -> call "tan"
    | Cgt.Math.Asin -> call "asin"
    | Cgt.Math.Acos -> call "acos"
    | Cgt.Math.Atan -> call "atan"
    | Cgt.Math.Atan2 -> call "atan2"
    | Cgt.Math.Exp -> call "exp"
    | Cgt.Math.Log -> call "log"
    | Cgt.Math.Hypot ->
        call (helper "hypot" t ~params:[ "a"; "b" ] ~gives:t (fun () ->
                  "let x = max(abs(a), abs(b)); let y = min(abs(a), abs(b)); if (x == 0.0f) { return 0.0f; } let r = y / x; return x \
                   * sqrt(1.0f + r * r);"))
    | Cgt.Math.Cbrt ->
        call (helper "cbrt" t ~params:[ "a" ] ~gives:t (fun () -> "if (a == 0.0f) { return a; } return sign(a) * pow(abs(a), 0.33333334f);"))
    | Cgt.Math.Pow ->
        (* A shader's `pow` is undefined for a negative base. *)
        call (helper "power" t ~params:[ "a"; "b" ] ~gives:t (fun () ->
                  "if (b == 0.0f) { return 1.0f; } if (a >= 0.0f) { return pow(a, b); } let r = pow(-a, b); if (trunc(b) != b) { let \
                   n = 2143289344u; return bitcast<f32>(n + u32(b == 0.0f)); } if (trunc(b * 0.5f) * 2.0f != b) { return -r; } return r;"))
    | Cgt.Math.Bit_and | Cgt.Math.Bit_or | Cgt.Math.Bit_xor | Cgt.Math.Bit_not | Cgt.Math.Shift_left | Cgt.Math.Shift_right
    | Cgt.Math.Shift_right_logical | Cgt.Math.Rotate_left | Cgt.Math.Rotate_right | Cgt.Math.Pop_count | Cgt.Math.Leading_zeros
    | Cgt.Math.Trailing_zeros | Cgt.Math.Abs | Cgt.Math.Min | Cgt.Math.Max | Cgt.Math.Sqrt | Cgt.Math.Floor | Cgt.Math.Ceil
    | Cgt.Math.Trunc | Cgt.Math.Round_even | Cgt.Math.Fma | Cgt.Math.Copy_sign ->
        Diagnostic.bug "kernel: an exact function named as an approximate one"
  in
  match (op, args) with
  | Machine.Add, [ a; b ] -> p "%s + %s" a b
  | Machine.Mul, [ a; b ] -> p "%s * %s" a b
  | Machine.Div, [ _; _ ] ->
      call (helper "divide" t ~params:[ "a"; "b" ] ~gives:t (fun () ->
                let l i = int t i in
                p "if (b == %s) { return %s; } if (b == %s) { return %s - a; } return a / b;" (l 0L) (l 0L) (l (-1L)) (l 0L)))
  | Machine.Neg, [ a ] -> p "%s - %s" (int t 0L) a
  | Machine.Eq, [ a; b ] | Machine.Feq, [ a; b ] -> p "%s == %s" a b
  | (Machine.Less | Machine.Less_unsigned | Machine.Fless), [ a; b ] -> p "%s < %s" a b
  | Machine.Or, [ a; b ] when t = Ty.I1 -> p "%s || %s" a b
  | Machine.And, [ a; b ] when t = Ty.I1 -> p "%s && %s" a b
  | Machine.Not, [ a ] when t = Ty.I1 -> p "!%s" a
  | Machine.Or, [ a; b ] -> p "%s | %s" a b
  | Machine.And, [ a; b ] -> p "%s & %s" a b
  | Machine.Xor, [ a; b ] -> p "%s ^ %s" a b
  | Machine.Not, [ a ] -> kept (p "~%s" a)
  | Machine.Shl, [ a; b ] -> kept (p "%s << %s" a (count b))
  | Machine.Ashr, [ a; b ] -> p "%s >> %s" a (count b)
  | Machine.Lshr, [ a; b ] -> right a (count b)
  | (Machine.Rotl | Machine.Rotr), [ a; b ] ->
      let back = p "((%du - %s) & %du)" width (count b) (width - 1) in
      let l, r = if op = Machine.Rotl then (count b, back) else (back, count b) in
      kept (p "(%s << %s) | %s" a l (right a r))
  | Machine.Popcount, [ a ] when t <> Ty.I64 -> p "countOneBits(%s)" a
  | Machine.Popcount, [ _ ] ->
      call (halves "ones" (fun () -> "let b = bitcast<u64>(a); return i64(countOneBits(u32(b & 4294967295lu)) + countOneBits(u32(b >> 32u)));"))
  | Machine.Clz, [ a ] when t <> Ty.I64 -> if t = Ty.I8 then p "countLeadingZeros(%s) - 24u" a else p "countLeadingZeros(%s)" a
  | Machine.Clz, [ _ ] ->
      call (halves "leading" (fun () ->
                "let b = bitcast<u64>(a); let h = u32(b >> 32u); if (h != 0u) { return i64(countLeadingZeros(h)); } return i64(32u + \
                 countLeadingZeros(u32(b & 4294967295lu)));"))
  | Machine.Ctz, [ a ] when t <> Ty.I64 -> if t = Ty.I8 then p "min(countTrailingZeros(%s), 8u)" a else p "countTrailingZeros(%s)" a
  | Machine.Ctz, [ _ ] ->
      call (halves "trailing" (fun () ->
                "let b = bitcast<u64>(a); let l = u32(b & 4294967295lu); if (l != 0u) { return i64(countTrailingZeros(l)); } return \
                 i64(32u + countTrailingZeros(u32(b >> 32u)));"))
  | Machine.Abs, [ a ] -> p "select(%s, %s - %s, %s < %s)" a (int t 0L) a a (int t 0L)
  | Machine.Smin, [ a; b ] -> p "select(%s, %s, %s < %s)" b a a b
  | Machine.Smax, [ a; b ] -> p "select(%s, %s, %s < %s)" a b a b
  | Machine.Fadd, [ a; b ] -> p "%s + %s" a b
  | Machine.Fmul, [ a; b ] -> p "%s * %s" a b
  | Machine.Fdiv, [ a; b ] -> p "%s / %s" a b
  | Machine.Fneg, [ a ] -> p "-%s" a
  | Machine.Fabs, [ _ ] -> call "abs"
  | (Machine.Minimum | Machine.Maximum), [ _; _ ] ->
      let what, first = if op = Machine.Minimum then ("minimum", "a < b") else ("maximum", "b < a") in
      let zero = if op = Machine.Minimum then negative t "a" else "!(" ^ negative t "a" ^ ")" in
      call (helper what t ~params:[ "a"; "b" ] ~gives:t (fun () ->
                p "if (%s) { return a; } if (%s) { return b; } if (a == b) { return select(b, a, %s); } return select(b, a, %s);"
                  (is_nan t "a") (is_nan t "b") zero first))
  | Machine.Sqrt, [ _ ] -> call "sqrt"
  | Machine.Floor, [ _ ] -> call "floor"
  | Machine.Ceil, [ _ ] -> call "ceil"
  | Machine.Ftrunc, [ _ ] -> call "trunc"
  | Machine.Rint, [ _ ] -> call "round"
  | Machine.Fma, [ _; _; _ ] -> call "fma"
  | Machine.Copy_sign, [ _; _ ] ->
      call (helper "copy_sign" t ~params:[ "a"; "b" ] ~gives:t (fun () ->
                p "let m = abs(a); if (%s) { return m; } return select(m, -m, %s);" (is_nan t "b") (negative t "b")))
  | Machine.Library fn, _ -> approximate fn
  | (Machine.Sext | Machine.Zext | Machine.Sitofp | Machine.Fpext | Machine.Fptrunc), [ _ ] -> call (name st gives)
  | Machine.Trunc, [ a ] -> if gives = Ty.I8 then p "u32(%s & %s)" a (int t 255L) else call (name st gives)
  | Machine.Fptosi_sat, [ _ ] ->
      let least, greatest = Machine.ends gives in
      let limit = Float.pow 2. (float_of_int (Machine.bits gives - 1)) in
      let l f = Option.get (float t f) in
      call (helper ("whole_" ^ Ty.to_string gives) t ~params:[ "a" ] ~gives (fun () ->
                p "if (%s) { return %s; } if (a >= %s) { return %s; } if (a <= %s) { return %s; } return %s(a);" (is_nan t "a")
                  (int gives 0L) (l limit) (int gives greatest)
                  (l (Float.neg limit))
                  (int gives least) (name st gives)))
  | Machine.Same, [ a ] -> a
  (* Default: the casts between an address and its 32-bit form are no scalar's, and every other
     operation is above with the operands it takes. *)
  | _ -> Diagnostic.bug "kernel: a scalar operation without a shader form"
