(* The intrinsics as closed variants (syntax.md §2.7): the primitive types,
   each intrinsic's lowering and its row. A row of [Intrinsics] pairs a
   signature with a [t] of this module, and a
   call's [Signature.owner] carries that [t], so every pass that needs an
   intrinsic's behaviour reads it from the row of the intrinsic the call
   resolved to. No pass compares a spelling: a new intrinsic gets a variant
   here, and each exhaustive match over the variant (lowering's dispatch
   above all) does not compile until it handles the new case.

   This module names no type of the checker, so [Ty] and [Signature] can
   read it. *)

(* ---------------------------------------------------------------------- *)
(* The primitive types                                                    *)
(* ---------------------------------------------------------------------- *)

(* Each type an intrinsic namespace holds, one constructor per row of
   [Intrinsics.types]. [Ty.prim] finds a type's constructor. *)
type prim =
  | U8
  | I32
  | I64
  | F32
  | F64
  | Bool
  | Unit
  | String
  | Array
  | Array_ref
  | List
  | List_ref
  | Worker_pool
  | Event_source
  | Byte_set
  | Console
  | Arguments
  | Clock
  | Threads
  | Filesystem

(* The namespace and name a program writes for [p], as `@primitives$List`. *)
let prim_spelling = function
  | U8 -> ("primitives", "U8")
  | I32 -> ("primitives", "I32")
  | I64 -> ("primitives", "I64")
  | F32 -> ("primitives", "F32")
  | F64 -> ("primitives", "F64")
  | Bool -> ("primitives", "Bool")
  | Unit -> ("primitives", "Unit")
  | String -> ("primitives", "String")
  | Array -> ("primitives", "Array")
  | Array_ref -> ("primitives", "ArrayRef")
  | List -> ("primitives", "List")
  | List_ref -> ("primitives", "ListRef")
  | Worker_pool -> ("primitives", "WorkerPool")
  | Event_source -> ("primitives", "EventSource")
  | Byte_set -> ("primitives", "ByteSet")
  | Console -> ("capabilities", "Console")
  | Arguments -> ("capabilities", "Arguments")
  | Clock -> ("capabilities", "Clock")
  | Threads -> ("capabilities", "Threads")
  | Filesystem -> ("capabilities", "Filesystem")

(* `@primitives$I64`, as a message writes it. *)
let prim_text p =
  let namespace, name = prim_spelling p in
  "@" ^ namespace ^ "$" ^ name

let prims =
  [
    U8; I32; I64; F32; F64; Bool; Unit; String; Array; Array_ref; List; List_ref; Worker_pool; Event_source;
    Byte_set; Console; Arguments; Clock; Threads; Filesystem;
  ]

let prim_table =
  let table = Hashtbl.create 32 in
  List.iter (fun p -> Hashtbl.replace table (prim_spelling p) p) prims;
  table

(* The type a program spells `@namespace$name`, if it is one. *)
let prim_of namespace name = Hashtbl.find_opt prim_table (namespace, name)

(* The concepts `@concepts$` names as types (types.md §2.7). *)
type concept = Int_concept | Float_concept | String_concept | Array_concept | Map_concept | Block_concept

(* The name after `@concepts$`. *)
let concept_name = function
  | Int_concept -> "Int"
  | Float_concept -> "Float"
  | String_concept -> "String"
  | Array_concept -> "Array"
  | Map_concept -> "Map"
  | Block_concept -> "Block"

(* `@concepts$Int`, as a message writes it. *)
let concept_spelling c = "@concepts$" ^ concept_name c

let concepts = [ Int_concept; Float_concept; String_concept; Array_concept; Map_concept; Block_concept ]

(* The concept a program spells `@namespace$name`, if it is one. *)
let concept_of namespace name =
  if namespace = "concepts" then List.find_opt (fun c -> concept_name c = name) concepts else None

(* ---------------------------------------------------------------------- *)
(* The operations and functions                                           *)
(* ---------------------------------------------------------------------- *)

(* The machine operations of `@operators$` (operators.md §2.1). *)
type operation = Add | Multiply | Divide | Equal | Less_than | Negate | Conjoin | Disjoin | Not | Concat

(* The name after `@operators$`. *)
let operation_name = function
  | Add -> "add"
  | Multiply -> "multiply"
  | Divide -> "divide"
  | Equal -> "equal"
  | Less_than -> "lessThan"
  | Negate -> "negate"
  | Conjoin -> "conjoin"
  | Disjoin -> "disjoin"
  | Not -> "not"
  | Concat -> "concat"

let operations = [ Add; Multiply; Divide; Equal; Less_than; Negate; Conjoin; Disjoin; Not; Concat ]

(* The math functions of `@math$` (math.md §2). A function keeps its name
   across the scalars it takes: `abs`, `min` and `max` are one variant each
   for integers and floats alike, and codegen picks the instruction by the
   operands' type. [Cgt.Math] reads these. *)
type math =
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

let maths =
  [
    Bit_and; Bit_or; Bit_xor; Bit_not; Shift_left; Shift_right; Shift_right_logical;
    Rotate_left; Rotate_right; Pop_count; Leading_zeros; Trailing_zeros; Abs; Min; Max;
    Sqrt; Floor; Ceil; Trunc; Round_even; Fma; Copy_sign; Cbrt; Sin; Cos; Tan; Asin; Acos;
    Atan; Atan2; Exp; Log; Pow; Hypot;
  ]

(* The name after `@math$`. *)
let math_name = function
  | Bit_and -> "bitAnd"
  | Bit_or -> "bitOr"
  | Bit_xor -> "bitXor"
  | Bit_not -> "bitNot"
  | Shift_left -> "shiftLeft"
  | Shift_right -> "shiftRight"
  | Shift_right_logical -> "shiftRightLogical"
  | Rotate_left -> "rotateLeft"
  | Rotate_right -> "rotateRight"
  | Pop_count -> "popCount"
  | Leading_zeros -> "leadingZeros"
  | Trailing_zeros -> "trailingZeros"
  | Abs -> "abs"
  | Min -> "min"
  | Max -> "max"
  | Sqrt -> "sqrt"
  | Floor -> "floor"
  | Ceil -> "ceil"
  | Trunc -> "trunc"
  | Round_even -> "roundEven"
  | Fma -> "fma"
  | Copy_sign -> "copySign"
  | Cbrt -> "cbrt"
  | Sin -> "sin"
  | Cos -> "cos"
  | Tan -> "tan"
  | Asin -> "asin"
  | Acos -> "acos"
  | Atan -> "atan"
  | Atan2 -> "atan2"
  | Exp -> "exp"
  | Log -> "log"
  | Pow -> "pow"
  | Hypot -> "hypot"

(* ---------------------------------------------------------------------- *)
(* How lowering compiles a call                                           *)
(* ---------------------------------------------------------------------- *)

(* The control-flow intrinsics (syntax.md §5.1, control-flow.md §4.1). *)
type control = Branch | Repeat | Run | Exit_from_call | Work | Register

(* The program's filesystem (effects.md §6.7). *)
type file =
  | Read_file
  | Write_file
  | Append_file
  | File_kind
  | Remove_file
  | Make_directory
  | Remove_directory
  | List_directory
  | Rename

(* The methods the runtime performs for a program: the console's and the
   runtime's (effects.md §6.6), the filesystem's, and the storage
   primitives' own methods. *)
type runtime =
  | Print
  | Set_threads
  | Set_threads_auto
  | Arguments
  | Monotonic_nanoseconds
  | File of file
  | Parse_i64
  | Parse_f64
  | Parse_f64_at
  | Byte_count
  | Byte_at
  | Hash_bytes
  | Text
  | Byte_set_of
  | Find_pair
  | Find_any
  | Append_range
  | Append_own
  | Copy_range
  | Sort_by
  | Sort
  | Same_range
  | Hash_range
  | Push
  | Size
  | Remove
  | Swap_remove

(* A worker pool's operations (concurrency.md §6.2, §6.5, §6.6, §6.8).
   `start`'s four overloads differ in two flags: whether the step takes the
   pool's state and a publish function, and whether the call names event
   sources. `finish` is a function, which takes the pool. *)
type pool = Start of { stateful : bool; sources : bool } | State | Elements | Publish | Finish

(* A storage primitive's constructors (types.md §2.7, generics.md §8). *)
type construct =
  (* A scalar or `U8` from its concept, which embeds its literal. *)
  | Scalar of prim
  (* A scalar from another scalar (types.md §2.9). *)
  | Convert
  (* A string formatted from a scalar. *)
  | Text_of_scalar
  (* A string from its literal, with its escapes read when [escaped]. *)
  | Text_literal of { escaped : bool }
  | Unit_value
  (* `Array`, `ArrayRef`, `ArrayRef.refs` and `ArrayRef.roaming` of an array
     literal. *)
  | Array_literal
  (* `List`, `ListRef`, `ListRef.refs` and `ListRef.roaming` of an array
     literal. *)
  | List_literal
  (* An empty `List` or `ListRef` of a type argument. *)
  | New_list
  (* `Array.fill` and `ArrayRef.fill`. *)
  | Fill
  (* `Array.map` and `ArrayRef.map`: whether `make` takes each element's
     position after the element, and whether it takes a state last. *)
  | Map of { indexed : bool; stateful : bool }
  (* `List.keys`, and `List.values`, `ListRef.values` and
     `ListRef.refValues`, of a map literal. *)
  | Keys
  | Values
  | New_pool
  (* `EventSource.every`, a timer. *)
  | Every
  (* Experimental (docs/experiments/gpu-kernels), present only with
     `ZANE_GPU=1`: `String.kernel`, the WGSL of a function of a position;
     `String.mapKernel`, the WGSL of a function of a list's element, with the
     position when [indexed] and a state when [stateful], as `map` has;
     `@primitives$toBytes`, the bytes a value or a list's elements are stored
     in; and `@primitives$fromBytes`, the value or list such bytes hold. *)
  | Kernel
  | Map_kernel of { indexed : bool; stateful : bool }
  | To_bytes
  | From_bytes

(* How lowering compiles a call to the intrinsic. *)
type lowering =
  | Operation of operation
  | Math of math
  | Control of control
  | Runtime_call of runtime
  | Pool of pool
  | Construct of construct
  (* `@primitives$[]`, the element access of the container primitives. *)
  | Subscript
  (* `@concepts$negate`, which lowering folds into its literal. *)
  | Negate_literal
  (* `@concepts$equal`, `==` over two literals of one concept type, which
     lowering folds when both are known and compares as text otherwise. *)
  | Equal_literal
  (* A signature the checker or lowering makes for a call that names no
     verb: a function value's call (`<value>`), a case's construction
     (`<case>`) and a lambda's own verb (`<lambda>`). No program names one,
     and no call to one is lowered as an intrinsic. *)
  | Stand_in

(* ---------------------------------------------------------------------- *)
(* The row                                                                *)
(* ---------------------------------------------------------------------- *)

(* What a block parameter's binder receives (control-flow.md §4.1):
   `@primitives$Unit`, the pass's number counted from 1, or the argument
   at the parameter's index [i]. *)
type passes = Passes_unit | Pass_number | Passes_argument of int

(* A trailing parameter that the checker supplies and no call writes: a
   worker's or a pool step's `test` (Supplied.worker_test), a stateful pool
   step's `publish` (Supplied.pool_publish) and the `index` of a `fill` or of
   a `map` whose `make` takes the position (Supplied.position_index). *)
type supplied = Test | Publish_value | Position_index

type t = {
  (* `@namespace$name`, as diagnostics, the catalogue and the language
     server write it. No pass compares it. *)
  spelling : string;
  lowering : lowering;
  (* Each block parameter, by its index in the signature, and what its
     binder receives. *)
  blocks : (int * passes) list;
  (* The parameters, by index, whose argument may run more than once: a
     block or a function value the intrinsic calls again and again
     (docs/design/semantics.md §9). *)
  often : int list;
  (* The parameters the checker supplies, in order: the signature's last
     parameters. *)
  supplied : supplied list;
  (* Whether a call ends the verb whose body holds it
     (`@controlflow$exitFromCall`). *)
  exits : bool;
  (* For Scopes (lifetimes.md §1.11): each parameter that comes to rest in a
     place reached from another, as the pair of their indices. `push` keeps
     its value, parameter 1, in its subject, parameter 0. *)
  rests : (int * int) list;
}

let make ?(blocks = []) ?(often = []) ?(supplied = []) ?(exits = false) ?(rests = []) spelling lowering =
  { spelling; lowering; blocks; often; supplied; exits; rests }

(* The row of a stand-in such as `<value>`. *)
let stand_in spelling = make spelling Stand_in

(* Whether a call is one of a worker pool's `start` overloads, and its flags. *)
let pool_start r = match r.lowering with Pool (Start { stateful; sources }) -> Some (stateful, sources) | _ -> None

(* Whether a call runs a worker (`@controlflow$work`, `@controlflow$register`). *)
let is_worker r = match r.lowering with Control (Work | Register) -> true | _ -> false
