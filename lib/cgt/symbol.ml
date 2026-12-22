(* The names a program's verbs and types carry in the IR and the binary
   (docs/design/generics.md). A symbol name is the declaration as written, fully
   qualified, so it is unique across the program without being encoded. The
   spelling is defined here rather than by the TST's printer, because a
   symbol is an ABI: it changes only when this module does. *)

module S = Tst.Signature
module Tty = Tst.Ty

(* An intrinsic namespace is written with `%` where the source writes `@`:
   linkers read `@` in an exported symbol as the start of a symbol version
   (`name@VERSION`), and `%` means nothing to them. *)
let namespace n = "%" ^ n

(* A verb's own name. A constructor of an intrinsic type is named by that type
   as the source writes it, `@primitives$I64`, so its `@` becomes `%` too. *)
let verb_name = String.map (function '@' -> '%' | c -> c)

(* The prefix before a package's name in a symbol: `!` for the library an
   object is built for, whose symbols fetching rewrites, a dependency's
   version and identity hash, or nothing
   (docs/design/separate-compilation.md sep-C5, sep-C6). A type a package declares
   carries the prefix as the package's verbs do, so that two versions of one
   library give an instance of the same generic two names. *)
type stamp = string -> string

(* A 64-bit FNV-1a hash of a symbol, which names what it does in every
   object alike. *)
let identity symbol =
  let h = ref 0xcbf29ce484222325L in
  String.iter (fun c -> h := Int64.mul (Int64.logxor !h (Int64.of_int (Char.code c))) 0x100000001b3L) symbol;
  !h

let unstamped : stamp = fun _ -> ""

(* A type's name: its package or namespace, its name, and its arguments,
   `geometry$List[%primitives$Int]`. A symbol only ever names a concrete type,
   so a parameter or an ill-typed spot reaching here is a bug in lowering. *)
let rec ty_ stamp = function
  | Tty.Named ({ Tty.package; name }, args) ->
      stamp package ^ package ^ "$" ^ name ^ args_ stamp args
  | Tty.Intrinsic { namespace = ns; name; args } -> namespace ns ^ "$" ^ name ^ args_ stamp args
  | Tty.Reference t -> "&" ^ ty_ stamp t
  | Tty.Roaming t -> "^" ^ ty_ stamp t
  | Tty.Concept c -> concept stamp c
  | Tty.Verb v -> verb_type stamp v
  | Tty.Param p -> Diagnostic.bug ("Symbol.ty: the type parameter " ^ p.Tty.name ^ " is not concrete")
  | Tty.Error | Tty.Veiled _ -> Diagnostic.bug "Symbol.ty: an ill-typed type has no symbol"

and args_ stamp = function
  | [] -> ""
  | args -> "[" ^ String.concat ", " (List.map (arg stamp) args) ^ "]"

and arg stamp = function
  | Tty.Type t -> ty_ stamp t
  | Tty.Number n -> number n

and number = function
  | Tty.Known n -> string_of_int n
  | Tty.Number_param p ->
      Diagnostic.bug ("Symbol.number: the number parameter " ^ p.Tty.name ^ " is not concrete")

and concept stamp = function
  | Tty.Integer_lit -> namespace "concepts" ^ "$Int"
  | Tty.Decimal_lit -> namespace "concepts" ^ "$Float"
  | Tty.Text_lit -> namespace "concepts" ^ "$String"
  | Tty.Array_lit (t, n) ->
      namespace "concepts" ^ "$Array[" ^ ty_ stamp t ^ ", " ^ number n ^ "]"
  | Tty.Mixed_lit _ -> Diagnostic.bug "Symbol.concept: a mixed array literal is never a parameter's type"
  | Tty.Map_lit (k, v) ->
      namespace "concepts" ^ "$Map[" ^ ty_ stamp k ^ ", " ^ ty_ stamp v ^ "]"
  | Tty.Mixed_map_lit _ -> Diagnostic.bug "Symbol.concept: a mixed map literal is never a parameter's type"
  | Tty.Block _ | Tty.Block_arg -> namespace "concepts" ^ "$Block"
  | Tty.Type_value -> "Type"

(* A verb type: in brackets, its result, `?` and its abort type when the verb type has
   one, then `|` and its parameters, `[%primitives$Int|this pkg$Player, pkg$Weapon] mut`. *)
and verb_type stamp (v : Tty.verb) =
  let ty = ty_ stamp in
  let this_ = match v.Tty.this_ with None -> [] | Some t -> [ "this " ^ ty t ] in
  "[" ^ ty v.Tty.ret
  ^ (match v.Tty.abort with Some a -> "?" ^ ty a | None -> "")
  ^ "|" ^ String.concat ", " (this_ @ List.map ty v.Tty.params) ^ "]"
  ^ if v.Tty.is_mut then " mut" else ""

let ty ?(stamp = unstamped) t = ty_ stamp t

(* A verb's name: its package, its name, a generic instance's arguments, and
   its parameter types, with `this` before a method's subject:

     pkg$swapWeapon(this pkg$Player, pkg$Weapon)
     pkg$first[%primitives$Int](this pkg$List[%primitives$Int])

   A field constructor writes its entries in braces, each with its name, as
   it is declared, so it is not taken for a positional constructor of the
   same types: `geometry$Point{x %primitives$Int; y %primitives$Int}`.

   Two overloads never take the same parameter types (functions.md §4.1), and
   two instances of one generic never take the same arguments, so no two verbs
   share a symbol name. An explicit `T Type` or number parameter is written as its
   concept; the argument it was given is among the instance's arguments. *)
let verb ?(stamp = unstamped) (s : S.t) (instance : (Tty.param * Tty.arg) list) =
  let sub = Tty.subst (List.map (fun ((p : Tty.param), a) -> (p.Tty.id, a)) instance) in
  let param (p : S.param) =
    match p.S.binds with
    | Some { Tty.kind = Tty.Type_kind; _ } -> "Type"
    | Some { Tty.kind = Tty.Number_kind; _ } -> namespace "concepts" ^ "$Int"
    | None ->
        (if S.is_method s && p.S.name = "this" then "this " else "") ^ ty_ stamp (sub p.S.ty)
  in
  let params =
    match s.S.kind with
    | S.Constructor { fields = true; _ } ->
        let entry (p : S.param) = p.S.name ^ " " ^ param p in
        "{" ^ String.concat "; " (List.map entry s.S.params) ^ "}"
    | _ -> "(" ^ String.concat ", " (List.map param s.S.params) ^ ")"
  in
  (match s.S.home with S.Package p -> stamp p ^ p | S.Namespace n -> namespace n)
  ^ "$" ^ verb_name s.S.name
  ^ args_ stamp (List.map snd instance)
  ^ params
