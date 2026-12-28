(* The intrinsic namespaces (syntax.md §2.7): what `@primitives$`,
   `@concepts$`, `@operators$`, `@math$`, `@controlflow$` and `@capabilities$`
   hold, and the one instance of each capability type. `@kinds$` holds two
   kinds, which [Ty] defines beside `Type` and `#Type`; this module lists the
   namespace and its members for the language server.

   They are not packages, so they are not read from source. Most intrinsic
   operations have exactly one signature. The overloads the spec states are
   the exceptions: methods that share a verb name on different subjects, the
   machine operations of `@operators$` and the math functions of `@math$`,
   one per operand type, and a scalar's constructors, which take the scalar's
   concept and each scalar that converts into it exactly (syntax.md §2.7,
   types.md §2.7). No intrinsic is an operator:
   a primitive has no home package, so an operator over one is declared
   nowhere (operators.md §2.2).

   The spec names the intrinsics its examples need and leaves the rest of each
   namespace open. The intrinsics here beyond those are this compiler's
   choice, made so that `core` can be written over them: the element access on
   the container primitives and the capability types' methods.

   This module owns what the namespaces hold as data: each primitive type
   with its parameters, reference flag and capability flag ([types]), and
   each intrinsic's signature together with its row ([Intrinsic.t]). The
   row records the intrinsic's behaviour: which parameters are blocks, how
   often each block runs and what it passes, which trailing parameters the
   checker supplies, whether the call exits, which arguments rest, and the
   lowering variant. The checker types a call to an intrinsic by the
   signature this module gives for its spelling, and the call's
   [Signature.owner] carries the row, so every later pass reads the row and
   none compares a spelling. `just check-central-modules` holds the checker,
   the analyses and lowering to that rule, and
   [tests/unit/unit.ml] checks each row against its signature.
   [Ty.to_string] and [Cgt.Symbol] spell intrinsic types by design: they
   write a type the way a program or a symbol spells it. *)

module S = Signature
module I = Intrinsic

type type_info = {
  prim : I.prim;
  namespace : string;
  name : string;
  params : Ty.kind list;
  (* The kind of each type parameter, as declared (generics.md §3.3), in
     [params]' order; a number parameter's entry is unused. *)
  of_kinds : Ty.kind_expr list;
  reference : bool;
  (* A capability type (effects.md §2.2): the program's console, runtime
     and filesystem, each with one instance ([instance]). *)
  capability : bool;
}

let types =
  let t ?(params = []) ?of_kinds ?(reference = false) ?(capability = false) prim =
    let namespace, name = I.prim_spelling prim in
    let of_kinds =
      match of_kinds with
      | Some ks -> ks
      | None -> List.map (function Ty.Type_kind -> Ty.either_kind | Ty.Number_kind -> Ty.Value_kind) params
    in
    { prim; namespace; name; params; of_kinds; reference; capability }
  in
  [
    (* The byte primitive (syntax.md §2.7): an unsigned byte with no
       arithmetic of its own, which converts to and from the integer
       scalars (types.md §2.9) and compares (operators.md §2.6). *)
    t I.U8;
    t I.I32;
    t I.I64;
    t I.F32;
    t I.F64;
    t I.Bool;
    t I.Unit;
    (* The storage behind `core`'s `String`: a value type whose handle owns
       its bytes, so a copy owns bytes of its own (types.md §2.7). *)
    t I.String;
    t ~params:[ Ty.Type_kind; Ty.Number_kind ] ~of_kinds:[ Ty.Value_kind; Ty.Value_kind ] I.Array;
    (* Array's layout as a reference type, whose elements are fixed storage
       (generics.md §8.4). *)
    t ~params:[ Ty.Type_kind; Ty.Number_kind ] ~reference:true I.Array_ref;
    (* The dynamically sized counterparts (generics.md §8.3, §8.5): `List`
       a value type, which is copied whole, and `ListRef` a reference type,
       whose elements are owners. Both are a handle to one block. *)
    t ~params:[ Ty.Type_kind ] ~of_kinds:[ Ty.Value_kind ] I.List;
    t ~params:[ Ty.Type_kind ] ~reference:true I.List_ref;
    (* A worker pool (concurrency.md §6.1): its elements `T`, its shared
       state `S` and the events `E` its steps publish. A reference type,
       which only a scope's local or an owner's field holds. `S` may be a
       reference type whose fields are values and `&`s (Type_kinds). *)
    t ~params:[ Ty.Type_kind; Ty.Type_kind; Ty.Type_kind ]
      ~of_kinds:[ Ty.either_kind; Ty.either_kind; Ty.Value_kind ]
      ~reference:true I.Worker_pool;
    (* A worker's event source (§6.3): a timer, its interval in
       nanoseconds. *)
    t I.Event_source;
    (* A set of bytes (types.md §2.12), made by its constructor and read by
       `findAny` and `findPair`. A value type whose handle owns the block
       the runtime lays the set out in, as a `List`'s owns its elements. *)
    t I.Byte_set;
    (* The capability types of `@capabilities$` (effects.md §6.6, §6.7),
       each its own resource. *)
    t ~reference:true ~capability:true I.Console;
    t ~reference:true ~capability:true I.Arguments;
    t ~reference:true ~capability:true I.Clock;
    t ~reference:true ~capability:true I.Threads;
    t ~reference:true ~capability:true I.Filesystem;
  ]

let find_type namespace name =
  List.find_opt (fun t -> t.namespace = namespace && t.name = name) types

(* The row of [p]. Every primitive has one (tests/unit/unit.ml). *)
let type_info p = List.find (fun t -> t.prim = p) types

let prim ?(args = []) p = Ty.prim_ty ~args p
let runtime p = Ty.prim_ty p
let filesystem = Ty.prim_ty I.Filesystem
let pool t s e = prim I.Worker_pool ~args:[ Ty.Type t; Ty.Type s; Ty.Type e ]

(* The one instance of each capability type the compiler supplies
   (effects.md §6.6, §6.7).
   No program names one: an entry point receives it as a capability
   parameter (§6.1), and the name here is the instance's spelling inside
   the compiler, which lowering makes the symbol of its place. *)
let instance = function
  | I.Console -> Some "@instance$console"
  | I.Arguments -> Some "@instance$arguments"
  | I.Clock -> Some "@instance$clock"
  | I.Threads -> Some "@instance$threads"
  | I.Filesystem -> Some "@instance$filesystem"
  | _ -> None

let param ?binds name ty = S.param ?binds name ty

(* An intrinsic marks each type parameter where generics.md §8 writes it
   marked: at its explicit `T Type` parameter when it has one, and
   otherwise at the first parameter whose type mentions it, such as the
   subject of `push(this @primitives$List[T Type], value T)`. Every other
   occurrence is bare, so its argument converts to the type fixed there.
   A declared verb finds the same parameters with [Introductions], which
   scans written syntax and sits in passes/, above this module; an
   intrinsic has no syntax, so it picks them here, and both hand the result
   to [Signature.marking]. *)
let mark_params (generics : Ty.param list) (params : S.param list) =
  let has (q : Ty.param) = List.exists (fun (r : Ty.param) -> r.id = q.id) in
  let explicit = List.filter_map (fun (p : S.param) -> p.S.binds) params in
  let _, params =
    List.fold_left
      (fun (seen, acc) (p : S.param) ->
        let mentioned =
          List.filter (fun (q : Ty.param) -> q.kind = Ty.Type_kind && has q generics) (Ty.free_params p.S.ty)
        in
        let marked = List.filter (fun q -> not (has q explicit || has q seen)) mentioned in
        let p = S.marking ?binds:p.S.binds ~has_default:p.S.has_default ~marked p.S.name p.S.ty in
        (seen @ mentioned, acc @ [ p ]))
      ([], []) params
  in
  params

let verb ?(generics = []) ?(abort = None) ?(is_mut = false) ~namespace ~kind
    ~name ~(row : I.t) params ret =
  let params = mark_params generics params in
  {
    S.owner = S.Intrinsic row;
    name;
    home = S.Namespace namespace;
    kind;
    generics;
    params;
    ret;
    abort;
    is_mut;
  }

(* The scalar primitives (syntax.md §2.7). The byte primitive `U8` is not
   one: it has no arithmetic, no `@math$` function and no float
   conversion. *)
let integers = [ I.I32; I.I64 ]
let floats = [ I.F32; I.F64 ]
let scalars = integers @ floats
let name_of p = snd (I.prim_spelling p)

(* The concept each scalar is built from (types.md §2.7): an integer from
   `@concepts$Int`, a float from `@concepts$Float`. *)
let concept s = if List.mem s floats then Ty.Decimal_lit else Ty.Integer_lit

(* An operator's token, which diagnostics and declaration names use. *)
let operator_token : Sst.Nodes.Operator.node -> string = function
  | Add -> "+"
  | Mul -> "*"
  | Div -> "/"
  | Eq -> "=="
  | Less -> "<"
  | And -> "and"
  | Or -> "or"

(* A flipped numeric literal is the literal of the opposite sign
   (operators.md §2.7), and no operator is called. [negated_digits] flips a
   literal's text; a literal parameter's text is known only where its verb is
   written out, so `~n` is a call to [negate_literal], which no program can
   name and lowering folds once it has the literal. *)
let negate_literal = "@concepts$negate"

(* The signature a call to [negate_literal] records: it takes an integer
   literal and gives an integer literal. *)
let negate_signature =
  verb ~namespace:"concepts" ~kind:S.Function ~name:"~" ~row:(I.make negate_literal I.Negate_literal)
    [ param "value" (Ty.Concept Ty.Integer_lit) ]
    (Ty.Concept Ty.Integer_lit)

(* The concept types `==` compares (operators.md §2.7): two integer
   literals, two decimal literals or two string literals. *)
let compared_concepts = [ Ty.Integer_lit; Ty.Decimal_lit; Ty.Text_lit ]

(* `==` over two literals of one concept type, as [equal_literal] spells
   it: each signature takes two literals of its concept type and gives
   `@primitives$Bool`. No program names it; `a == b` over two literals of
   one concept type calls it. *)
let equal_literal = "@concepts$equal"

let equal_signatures =
  List.map
    (fun c ->
      ( c,
        verb ~namespace:"concepts" ~kind:S.Operator ~name:"==" ~row:(I.make equal_literal I.Equal_literal)
          [ param "left" (Ty.Concept c); param "right" (Ty.Concept c) ]
          (prim I.Bool) ))
    compared_concepts

(* A numeric literal's digits as one spelling per value: no digit
   separator or leading zero before the `.`, no trailing zero after it,
   and a `-` only on a value other than zero, so `~0'010.50` and `~10.5`
   give one spelling. *)
let canonical_digits s =
  let s = String.concat "" (String.split_on_char '\'' s) in
  let negative = String.length s > 0 && s.[0] = '-' in
  let s = if negative then String.sub s 1 (String.length s - 1) else s in
  let whole, fraction =
    match String.index_opt s '.' with
    | Some i -> (String.sub s 0 i, String.sub s (i + 1) (String.length s - i - 1))
    | None -> (s, "")
  in
  let rec drop_lead w = if String.length w > 1 && w.[0] = '0' then drop_lead (String.sub w 1 (String.length w - 1)) else w in
  let rec drop_trail f = if f <> "" && f.[String.length f - 1] = '0' then drop_trail (String.sub f 0 (String.length f - 1)) else f in
  let whole = drop_lead whole and fraction = drop_trail fraction in
  let magnitude = if fraction = "" then whole else whole ^ "." ^ fraction in
  if negative && magnitude <> "0" then "-" ^ magnitude else magnitude

let negated_digits s =
  if String.length s > 0 && s.[0] = '-' then String.sub s 1 (String.length s - 1) else "-" ^ s

(* `@operators$` (syntax.md §2.7): the machine operations the primitive
   operators of operators.md §2.1 are written over, one overload per operand
   type, both operands of that one type. There is no subtraction, since
   `a - b` is `a + ~b` (operators.md §4.2). `Bool` has its own three
   operations, named for their operation rather than for the operators `core`
   spells them with, and `String` has its join; equality is one operation on
   every type. *)
let operator_functions =
  let f op params ret =
    let name = I.operation_name op in
    let spelling = "@operators$" ^ name in
    ( ("operators", name),
      verb ~namespace:"operators" ~kind:S.Function ~name:spelling ~row:(I.make spelling (I.Operation op)) params ret )
  in
  let binary op operand ret = f op [ param "left" (prim operand); param "right" (prim operand) ] ret in
  List.concat_map
    (fun s ->
      [
        binary I.Add s (prim s);
        binary I.Multiply s (prim s);
        binary I.Divide s (prim s);
        binary I.Equal s (prim I.Bool);
        binary I.Less_than s (prim I.Bool);
        f I.Negate [ param "value" (prim s) ] (prim s);
      ])
    scalars
  @ [
      binary I.Conjoin I.Bool (prim I.Bool);
      binary I.Disjoin I.Bool (prim I.Bool);
      f I.Not [ param "value" (prim I.Bool) ] (prim I.Bool);
      binary I.Equal I.Bool (prim I.Bool);
      binary I.Equal I.U8 (prim I.Bool);
      binary I.Less_than I.U8 (prim I.Bool);
      binary I.Concat I.String (prim I.String);
      binary I.Equal I.String (prim I.Bool);
    ]

(* The conversions between scalars (types.md §2.9), as the target, the name
   of the constructor that converts, and the source. A conversion that is
   exact for every value is a plain constructor; a conversion that can lose a
   value is named for how it loses it: `wrap` keeps an integer's low bits,
   `truncate` drops a float's fraction, takes the target's nearest end when
   the remaining integer does not fit, and gives zero for a NaN, and `round`
   takes the nearest value the target holds. *)
let conversions =
  [
    (I.I64, None, I.I32);
    (I.I64, None, I.U8);
    (I.I32, None, I.U8);
    (I.U8, Some "wrap", I.I64);
    (I.U8, Some "wrap", I.I32);
    (I.F64, None, I.F32);
    (I.F64, None, I.I32);
    (I.I32, Some "wrap", I.I64);
    (I.I32, Some "truncate", I.F32);
    (I.I32, Some "truncate", I.F64);
    (I.I64, Some "truncate", I.F32);
    (I.I64, Some "truncate", I.F64);
    (I.F32, Some "round", I.F64);
    (I.F32, Some "round", I.I32);
    (I.F32, Some "round", I.I64);
    (I.F64, Some "round", I.I64);
  ]

(* Constructors, keyed by the type they build. A storage primitive has a
   constructor from its concept, and a scalar has a constructor from each
   scalar it converts from (types.md §2.9). No intrinsic constructor is
   implicit: a concept becomes a primitive only where the constructor is
   written, or inside a type's own implicit conversion. *)
(* The counter the intrinsic namespaces' own type parameters are numbered
   by, once, as this module loads. It stays private: other modules read
   [last_param], the id it stopped at. *)
let params = Fresh.start ()

let constructors =
  let ctor ?(implicit = false) ?(generics = []) ?member ?supplied p lowering params ret =
    let name = name_of p in
    let spelling =
      "@primitives$" ^ name ^ match member with Some m -> "." ^ m | None -> ""
    in
    ( ("primitives", name),
      verb ~generics ~namespace:"primitives"
        ~kind:(S.Constructor { implicit; member; fields = false; associated = None })
        ~name:spelling ~row:(I.make ?supplied spelling (I.Construct lowering)) params ret )
  in
  let element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let list_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
  let list_ref_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
  let fixed p e n = prim p ~args:[ Ty.Type (Ty.Param e); Ty.Number (Ty.Number_param n) ] in
  let elements e n = Ty.Concept (Ty.Array_lit (Ty.Param e, Ty.Number_param n)) in
  let ref_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let ref_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let refs_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let refs_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let roaming_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let roaming_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let moded mode e n = Ty.Concept (Ty.Array_lit (mode (Ty.Param e), Ty.Number_param n)) in
  let fill_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let literal_list_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let literal_list_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let literal_ref_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
  let literal_ref_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let literal_refs_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let literal_refs_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let literal_roaming_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
  let literal_roaming_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let keys_key = Ty.fresh_param params ~name:"K" ~kind:Ty.Type_kind ~of_kind:Ty.equal_kind in
  let keys_value = Ty.fresh_param params ~name:"V" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let values_key = Ty.fresh_param params ~name:"K" ~kind:Ty.Type_kind ~of_kind:Ty.equal_kind in
  let values_value = Ty.fresh_param params ~name:"V" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let owners_key = Ty.fresh_param params ~name:"K" ~kind:Ty.Type_kind ~of_kind:Ty.equal_kind in
  let owners_value = Ty.fresh_param params ~name:"V" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
  let entries k v = Ty.Concept (Ty.Map_lit (Ty.Param k, Ty.Param v)) in
  let fill_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let fill_index = Ty.fresh_param params ~name:"I" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  List.map (fun s -> ctor s (I.Scalar s) [ param "value" (Ty.Concept (concept s)) ] (prim s)) (I.U8 :: scalars)
  @ List.map
      (fun (target, member, source) -> ctor ?member target I.Convert [ param "value" (prim source) ] (prim target))
      conversions
  @ List.map
      (fun scalar -> ctor I.String I.Text_of_scalar [ param "value" (prim scalar) ] (prim I.String))
      scalars
  @ [
      ctor I.String (I.Text_literal { escaped = false }) [ param "value" (Ty.Concept Ty.Text_lit) ] (prim I.String);
      (* The literal with its text escapes read (types.md §2.7): escapes are
         read only in its literal text, never in a value interpolated into
         it. *)
      ctor ~member:"escaped" I.String (I.Text_literal { escaped = true }) [ param "text" (Ty.Concept Ty.Text_lit) ] (prim I.String);
      ctor I.Unit I.Unit_value [] (prim I.Unit);
      ctor ~generics:[ element; length ] I.Array I.Array_literal
        [ param "values" (elements element length) ]
        (fixed I.Array element length);
      (* An `ArrayRef` is built from an array literal, by `map` (below), or by
         `fill`, which calls `make` once per position, in order, with the position counted
         from 1 (generics.md §8.4). A literal's elements are passed in the
         mode its constructor writes: `ArrayRef` borrows them, so each is a
         value or an `&` value, copied into its place; `ArrayRef.roaming`
         takes them, so an owner moves in; and `ArrayRef.refs` takes them as
         references, so a settled owner mints a reference and an `&` value
         is copied. *)
      ctor ~generics:[ ref_element; ref_length ] I.Array_ref I.Array_literal
        [ param "values" (elements ref_element ref_length) ]
        (fixed I.Array_ref ref_element ref_length);
      ctor ~generics:[ refs_element; refs_length ] ~member:"refs" I.Array_ref I.Array_literal
        [ param "values" (moded (fun t -> Ty.Reference t) refs_element refs_length) ]
        (prim I.Array_ref
           ~args:[ Ty.Type (Ty.Reference (Ty.Param refs_element)); Ty.Number (Ty.Number_param refs_length) ]);
      (* A map literal's keys and its values, one element per key: the
         entries are grouped once, where the literal is written, and an
         entry whose key equals, by `K`'s `==`, one kept before it replaces
         that entry's value in its place (generics.md §8.7). Every entry is
         evaluated, once, where the literal is written. *)
      ctor ~generics:[ keys_key; keys_value ] ~member:"keys" I.List I.Keys
        [ param "values" (entries keys_key keys_value) ]
        (prim I.List ~args:[ Ty.Type (Ty.Param keys_key) ]);
      ctor ~generics:[ values_key; values_value ] ~member:"values" I.List I.Values
        [ param "values" (entries values_key values_value) ]
        (prim I.List ~args:[ Ty.Type (Ty.Param values_value) ]);
      (* The values as a `ListRef[V]` for a value type `V`, copied in, and
         as a `ListRef[^V]` for a reference type, whose owners move in
         (generics.md §8.7). *)
      (let k = Ty.fresh_param params ~name:"K" ~kind:Ty.Type_kind ~of_kind:Ty.equal_kind
       and v = Ty.fresh_param params ~name:"V" ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
       ctor ~generics:[ k; v ] ~member:"values" I.List_ref I.Values
         [ param "values" (entries k v) ]
         (prim I.List_ref ~args:[ Ty.Type (Ty.Param v) ]));
      ctor ~generics:[ owners_key; owners_value ] ~member:"values" I.List_ref I.Values
        [ param "values" (entries owners_key owners_value) ]
        (prim I.List_ref ~args:[ Ty.Type (Ty.Roaming (Ty.Param owners_value)) ]);
      (* The values as a `ListRef[&V]` for a reference type `V`: the
         parameter writes `&` on `V`, so each value is passed as an
         `ArrayRef.refs` element is, a settled place minting a reference
         and an `&V` value copied (generics.md §8.7). *)
      (let k = Ty.fresh_param params ~name:"K" ~kind:Ty.Type_kind ~of_kind:Ty.equal_kind
       and v = Ty.fresh_param params ~name:"V" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
       ctor ~generics:[ k; v ] ~member:"refValues" I.List_ref I.Values
         [ param "values" (Ty.Concept (Ty.Map_lit (Ty.Param k, Ty.Reference (Ty.Param v)))) ]
         (prim I.List_ref ~args:[ Ty.Type (Ty.Reference (Ty.Param v)) ]));
      ctor ~generics:[ roaming_element; roaming_length ] ~member:"roaming" I.Array_ref I.Array_literal
        [ param "values" (moded (fun t -> Ty.Roaming t) roaming_element roaming_length) ]
        (fixed I.Array_ref roaming_element roaming_length);
    ]
  (* `ArrayRef.fill` and `Array.fill`. `make` takes the position as an `I`:
     `@primitives$I64`, or a type with an implicit constructor from it, as
     a worker's step result reaches `@primitives$Bool` (generics.md §8.4).
     The last parameter, `index`, is the checker's: a lambda converting each
     position to an `I` (Supplied.position_index). *)
  @ List.map
      (fun (container, fill_element, fill_length, fill_index) ->
        ctor ~generics:[ fill_element; fill_length; fill_index ] ~member:"fill" ~supplied:[ I.Position_index ] container I.Fill
          [
            param ~binds:fill_length "n" (Ty.Concept Ty.Integer_lit);
            param "make"
              (Ty.Verb
                 {
                   Ty.this_ = None;
                   params = [ Ty.Param fill_index ];
                   ret = Ty.Roaming (Ty.Param fill_element);
                   abort = None;
                   is_mut = false;
                 });
            param "index"
              (Ty.Verb
                 { Ty.this_ = None; params = [ prim I.I64 ]; ret = Ty.Param fill_index; abort = None; is_mut = false });
          ]
          (fixed container fill_element fill_length))
      [
        (I.Array_ref, fill_element, fill_length, fill_index);
        ( I.Array,
          Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind,
          Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind,
          Ty.fresh_param params ~name:"I" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind );
      ]
  (* `Array.map` and `ArrayRef.map`: `make` takes each element, then its
     position as an `I` when [indexed], as `fill`'s does, then the state when
     [stateful]. An `ArrayRef` of `&` elements has overloads of its own,
     because a type parameter is never an `&` type, and lends each element to
     `make` as the owner the reference names. *)
  @ List.concat_map
      (fun (container, of_kind, passed) ->
        List.map
          (fun (indexed, stateful) ->
            let generic ?(kind = Ty.Type_kind) ?(of_kind = Ty.either_kind) name = Ty.fresh_param params ~name ~kind ~of_kind in
            let source = generic ~of_kind "T" and length = generic ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind "n" in
            let made = generic "R" and index = generic "I" and state = generic "S" in
            let given present x = if present then [ x ] else [] in
            let step params ret = Ty.Verb { Ty.this_ = None; params; ret; abort = None; is_mut = false } in
            ctor
              ~generics:([ source; length; made ] @ given indexed index @ given stateful state)
              ~member:"map" ~supplied:(given indexed I.Position_index) container
              (I.Map { indexed; stateful })
              ([ param "values" (prim container ~args:[ Ty.Type (passed (Ty.Param source)); Ty.Number (Ty.Number_param length) ]) ]
              @ given stateful (param "state" (Ty.Param state))
              @ [
                  param "make"
                    (step
                       ((Ty.Param source :: given indexed (Ty.Param index)) @ given stateful (Ty.Param state))
                       (Ty.Roaming (Ty.Param made)));
                ]
              @ given indexed (param "index" (step [ prim I.I64 ] (Ty.Param index))))
              (fixed container made length))
          [ (false, false); (true, false); (false, true); (true, true) ])
      [
        (I.Array, Ty.either_kind, Fun.id);
        (I.Array_ref, Ty.either_kind, Fun.id);
        (I.Array_ref, Ty.Reference_kind, fun t -> Ty.Reference t);
      ]
  @ [
      ctor ~generics:[ list_element ] I.List I.New_list
        [ param ~binds:list_element "T" (Ty.Concept Ty.Type_value) ]
        (prim I.List ~args:[ Ty.Type (Ty.Param list_element) ]);
      (* A list of an array literal's elements, in written order, each
         passed in the mode the constructor writes on it, as `ArrayRef`'s
         literal constructors pass theirs (generics.md §8.4): `List` and
         `ListRef` borrow and so copy, `ListRef.refs` takes references, and
         `ListRef.roaming` takes owners. *)
      ctor ~generics:[ literal_list_element; literal_list_length ] I.List I.List_literal
        [ param "values" (elements literal_list_element literal_list_length) ]
        (prim I.List ~args:[ Ty.Type (Ty.Param literal_list_element) ]);
      ctor ~generics:[ literal_ref_element; literal_ref_length ] I.List_ref I.List_literal
        [ param "values" (elements literal_ref_element literal_ref_length) ]
        (prim I.List_ref ~args:[ Ty.Type (Ty.Param literal_ref_element) ]);
      ctor ~generics:[ literal_refs_element; literal_refs_length ] ~member:"refs" I.List_ref I.List_literal
        [ param "values" (moded (fun t -> Ty.Reference t) literal_refs_element literal_refs_length) ]
        (prim I.List_ref ~args:[ Ty.Type (Ty.Reference (Ty.Param literal_refs_element)) ]);
      ctor ~generics:[ literal_roaming_element; literal_roaming_length ] ~member:"roaming" I.List_ref I.List_literal
        [ param "values" (moded (fun t -> Ty.Roaming t) literal_roaming_element literal_roaming_length) ]
        (prim I.List_ref ~args:[ Ty.Type (Ty.Roaming (Ty.Param literal_roaming_element)) ]);
      (* A worker pool (concurrency.md §6.1), with shared state, which it
         takes as `start` takes an element, and the funnel that writes it, or
         with none. `E` is read off the funnel's parameter. The funnel's result is any `F`, so that `core` can pass
         a funnel returning its own `Unit`; the runtime drops it. *)
      (let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
       and st = Ty.fresh_param params ~name:"S" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
       and e = Ty.fresh_param params ~name:"E" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
       and f = Ty.fresh_param params ~name:"F" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
       ctor ~generics:[ t; st; e; f ] I.Worker_pool I.New_pool
         [
           param ~binds:t "T" (Ty.Concept Ty.Type_value);
           param "state" (Ty.Roaming (Ty.Param st));
           param "funnel"
             (Ty.Verb
                { Ty.this_ = Some (Ty.Param st); params = [ Ty.Param e ]; ret = Ty.Param f; abort = None; is_mut = true });
         ]
         (pool (Ty.Param t) (Ty.Param st) (Ty.Param e)));
      (let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
       ctor ~generics:[ t ] I.Worker_pool I.New_pool
         [ param ~binds:t "T" (Ty.Concept Ty.Type_value) ]
         (pool (Ty.Param t) (prim I.Unit) (prim I.Unit)));
      (* A timer (§6.3), ready each time `interval` nanoseconds have passed
         since it was last ready, and always when the interval is below
         1. *)
      ctor ~member:"every" I.Event_source I.Every [ param "interval" (prim I.I64) ] (prim I.Event_source);
      ctor ~generics:[ list_ref_element ] I.List_ref I.New_list
        [ param ~binds:list_ref_element "T" (Ty.Concept Ty.Type_value) ]
        (prim I.List_ref ~args:[ Ty.Type (Ty.Param list_ref_element) ]);
      (* An empty list of owners, `@primitives$ListRef(^Enemy)`: the explicit
         `^T #Type` parameter takes a `^` type and fills `T` with its object
         type (generics.md §3.10, §8.6). *)
      (let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
       ctor ~generics:[ t ] I.List_ref I.New_list
         [ param ~binds:t "T" (Ty.Roaming (Ty.Concept Ty.Type_value)) ]
         (prim I.List_ref ~args:[ Ty.Type (Ty.Roaming (Ty.Param t)) ]));
      (* An empty list of references, `@primitives$ListRef(&Enemy)`: the
         explicit `&T #Type` parameter takes an `&` type and fills `T` with
         its object type (generics.md §3.10, §8.6). *)
      (let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
       ctor ~generics:[ t ] I.List_ref I.New_list
         [ param ~binds:t "T" (Ty.Reference (Ty.Concept Ty.Type_value)) ]
         (prim I.List_ref ~args:[ Ty.Type (Ty.Reference (Ty.Param t)) ]));
      (* The set of the bytes whose flags are true, byte b's at position
         b + 1 of 256 (types.md §2.12). A set's layout is the compiler's, so
         this constructor is the only way to make one; the runtime builds
         it, so its row is a runtime call rather than a primitive's
         construction. *)
      ( ("primitives", "ByteSet"),
        verb ~namespace:"primitives"
          ~kind:(S.Constructor { implicit = false; member = None; fields = false; associated = None })
          ~name:"@primitives$ByteSet"
          ~row:(I.make "@primitives$ByteSet" (I.Runtime_call I.Byte_set_of))
          [ param "flags" (prim I.Array_ref ~args:[ Ty.Type (prim I.Bool); Ty.Number (Ty.Known 256) ]) ]
          (prim I.Byte_set) );
    ]
  (* Experimental (docs/experiments/gpu-kernels). `String.kernel(make)` gives
     the WGSL of a compute shader that calls `make` once per invocation with
     the invocation's position, counted from 1, as an `I`, as `fill` does, and
     up to four further arguments, each read from a buffer. None of its rules
     names a type of any package: each is about the layout of `R` or of an
     argument, and Kernel.Program checks it. *)
  @
  if not (Switches.get Switches.gpu) then []
  else
    (* An element, an input and a result move between memories, so each is a
       value. A position never leaves its call. *)
    let generic name = Ty.fresh_param params ~name ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
    let position () = Ty.fresh_param params ~name:"I" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
    let function_ params ret = Ty.Verb { Ty.this_ = None; params; ret; abort = None; is_mut = false } in
    let kernel arguments =
      let made = generic "R" and index = position () in
      let given = List.map generic arguments in
      ctor
        ~generics:(made :: index :: given)
        ~member:"kernel" ~supplied:[ I.Position_index ] I.String I.Kernel
        [
          param "make" (function_ (List.map (fun p -> Ty.Param p) (index :: given)) (Ty.Param made));
          param "index" (function_ [ prim I.I64 ] (Ty.Param index));
        ]
        (prim I.String)
    in
    (* `String.mapKernel(make)` calls `make` once for each element of the
       list in the first buffer, with the element, then its position when
       [indexed], then the state in the second buffer when [stateful], as
       `Array.map` does. The type of a state is an argument of its own, since
       `make`'s type alone does not tell a state from a position. *)
    let map_kernel (indexed, stateful) =
      let made = generic "R" and source = generic "T" and index = position () and state = generic "S" in
      let given present x = if present then [ x ] else [] in
      ctor
        ~generics:([ source; made ] @ given indexed index @ given stateful state)
        ~member:"mapKernel" ~supplied:(given indexed I.Position_index) I.String
        (I.Map_kernel { indexed; stateful })
        (given stateful (param ~binds:state "S" (Ty.Concept Ty.Type_value))
        @ [
            param "make"
              (function_ ((Ty.Param source :: given indexed (Ty.Param index)) @ given stateful (Ty.Param state)) (Ty.Param made));
          ]
        @ given indexed (param "index" (function_ [ prim I.I64 ] (Ty.Param index))))
        (prim I.String)
    in
    List.map kernel [ []; [ "A" ]; [ "A"; "B" ]; [ "A"; "B"; "C" ]; [ "A"; "B"; "C"; "D" ] ]
    @ List.map map_kernel [ (false, false); (true, false); (false, true); (true, true) ]

(* Experimental (docs/experiments/gpu-kernels): `@primitives$toBytes(value)`
   gives the bytes that a value, or each element of a list, is stored in, and
   `@primitives$fromBytes(T, bytes)` the `T` that such bytes hold. `T` is any
   value type whose layout names no memory but its own, a list of such
   values, or a struct of both, a package's own wrapper included; lowering checks it
   (Lower_data.stored). *)
let byte_functions =
  if not (Switches.get Switches.gpu) then []
  else
    let f name lowering generic params ret =
      let spelling = "@primitives$" ^ name in
      ( ("primitives", name),
        verb ~generics:[ generic ] ~namespace:"primitives" ~kind:S.Function ~name:spelling
          ~row:(I.make spelling (I.Construct lowering)) params ret )
    in
    let stored () = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
    let from = stored () and into = stored () in
    [
      f "toBytes" I.To_bytes from [ param "value" (Ty.Param from) ] (prim I.String);
      f "fromBytes" I.From_bytes into
        [ param ~binds:into "T" (Ty.Concept Ty.Type_value); param "bytes" (prim I.String) ]
        (Ty.Param into);
    ]

let subscripts =
  let element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let ref_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let ref_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
  let list_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
  let list_ref_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Value_kind in
  let owners_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
  let subscript generics subject element =
    verb ~generics ~namespace:"primitives" ~kind:S.Subscript ~name:"[]"
      ~row:(I.make "@primitives$[]" I.Subscript)
      [ param "this" subject; param "index" (prim I.I64) ]
      element
  in
  [
    subscript [ element; length ]
      (prim I.Array ~args:[ Ty.Type (Ty.Param element); Ty.Number (Ty.Number_param length) ])
      (Ty.Param element);
    subscript [ ref_element; ref_length ]
      (prim I.Array_ref
         ~args:[ Ty.Type (Ty.Param ref_element); Ty.Number (Ty.Number_param ref_length) ])
      (Ty.Param ref_element);
    subscript [ list_element ]
      (prim I.List ~args:[ Ty.Type (Ty.Param list_element) ])
      (Ty.Param list_element);
    subscript [ list_ref_element ]
      (prim I.List_ref ~args:[ Ty.Type (Ty.Param list_ref_element) ])
      (Ty.Param list_ref_element);
    (* A list of owners, `ListRef[^T #Type]`: the element is the owner the
       list holds (generics.md §8.6). *)
    subscript [ owners_element ]
      (prim I.List_ref ~args:[ Ty.Type (Ty.Roaming (Ty.Param owners_element)) ])
      (Ty.Param owners_element);
  ]
  (* A container of references has a subscript of its own, since a verb's
     `T` is never an `&` type (generics.md §3.10, §8.6): its element is the
     `&T` the container holds. *)
  @ (let ref_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
     let ref_length = Ty.fresh_param params ~name:"n" ~kind:Ty.Number_kind ~of_kind:Ty.Value_kind in
     let list_ref_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
     [
       subscript [ ref_element; ref_length ]
         (prim I.Array_ref
            ~args:[ Ty.Type (Ty.Reference (Ty.Param ref_element)); Ty.Number (Ty.Number_param ref_length) ])
         (Ty.Reference (Ty.Param ref_element));
       subscript [ list_ref_element ]
         (prim I.List_ref ~args:[ Ty.Type (Ty.Reference (Ty.Param list_ref_element)) ])
         (Ty.Reference (Ty.Param list_ref_element));
     ])

(* Methods, keyed by name. A runtime type's methods are stated over storage
   primitives (effects.md §6.6). *)
let methods =
  let meth ?(generics = []) ?abort ?(is_mut = false) ?rests namespace name lowering params ret =
    let spelling = "@" ^ namespace ^ "$" ^ name in
    ( name,
      verb ~generics ?abort ~is_mut ~namespace ~kind:S.Method ~name
        ~row:(I.make ?rests spelling (I.Runtime_call lowering)) params ret )
  in
  [
    meth ~is_mut:true "capabilities" "print" I.Print
      [ param "this" (runtime I.Console); param "text" (prim I.String) ]
      (prim I.Unit);
    (* The thread pool's size (concurrency.md §2.2). *)
    meth ~abort:(Some (prim I.Unit)) ~is_mut:true "capabilities" "setThreads" I.Set_threads
      [ param "this" (runtime I.Threads); param "count" (prim I.I64) ]
      (prim I.Unit);
    meth ~is_mut:true "capabilities" "setThreadsAuto" I.Set_threads_auto [ param "this" (runtime I.Threads) ] (prim I.Unit);
    (* The program's arguments, a read of capability-backed state
       (effects.md §6.6). *)
    meth "capabilities" "arguments" I.Arguments
      [ param "this" (runtime I.Arguments) ]
      (prim I.List ~args:[ Ty.Type (prim I.String) ]);
    (* The monotonic clock in nanoseconds, a read (effects.md §6.6): it never
       goes back, and a program uses only the difference of two readings. *)
    meth "capabilities" "monotonicNanoseconds" I.Monotonic_nanoseconds [ param "this" (runtime I.Clock) ] (prim I.I64);
  ]
  (* The program's filesystem (effects.md §6.7). A path is a string's bytes. An
     operation that fails aborts with a code, the same on every system: 1
     nothing at the path, 2 permission denied, 3 a file or directory already
     there, 4 a file where a directory was named or a directory where a
     file was, 5 a directory that is not empty, and 6 any other failure.
     `readFile`, `fileKind` and `listDirectory` are reads of capability-backed
     state, as `arguments` is; the rest are writes, so `mut`. *)
  @ (let files = param "this" filesystem and path = param "path" (prim I.String) in
     let fails = Some (prim I.I64) in
     [
       meth ~abort:fails "capabilities" "readFile" (I.File I.Read_file) [ files; path ] (prim I.String);
       meth ~abort:fails ~is_mut:true "capabilities" "writeFile" (I.File I.Write_file) [ files; path; param "bytes" (prim I.String) ] (prim I.Unit);
       meth ~abort:fails ~is_mut:true "capabilities" "appendFile" (I.File I.Append_file) [ files; path; param "bytes" (prim I.String) ] (prim I.Unit);
       (* 0 when nothing is at the path, 1 a file, 2 a directory, 3 anything
          else. *)
       meth "capabilities" "fileKind" (I.File I.File_kind) [ files; path ] (prim I.I64);
       meth ~abort:fails ~is_mut:true "capabilities" "removeFile" (I.File I.Remove_file) [ files; path ] (prim I.Unit);
       meth ~abort:fails ~is_mut:true "capabilities" "makeDirectory" (I.File I.Make_directory) [ files; path ] (prim I.Unit);
       meth ~abort:fails ~is_mut:true "capabilities" "removeDirectory" (I.File I.Remove_directory) [ files; path ] (prim I.Unit);
       (* The names in a directory, in bytewise order. *)
       meth ~abort:fails "capabilities" "listDirectory" (I.File I.List_directory) [ files; path ] (prim I.List ~args:[ Ty.Type (prim I.String) ]);
       meth ~abort:fails ~is_mut:true "capabilities" "rename" (I.File I.Rename)
         [ files; param "from" (prim I.String); param "to" (prim I.String) ]
         (prim I.Unit);
     ])
  @ [
    (* A number read from a string's text (types.md §2.10). *)
    meth ~abort:(Some (prim I.Unit)) "primitives" "parseI64" I.Parse_i64
      [ param "this" (prim I.String) ]
      (prim I.I64);
    meth ~abort:(Some (prim I.Unit)) "primitives" "parseF64" I.Parse_f64
      [ param "this" (prim I.String) ]
      (prim I.F64);
    (* `parseF64` on the [count]
       bytes from byte [start], counted from 1 as `byteAt` counts. *)
    meth ~abort:(Some (prim I.Unit)) "primitives" "parseF64At" I.Parse_f64_at
      [ param "this" (prim I.String); param "start" (prim I.I64); param "count" (prim I.I64) ]
      (prim I.F64);
    (* A string's length in bytes, and the byte at an index counted from 1
       (types.md §2.12). *)
    meth "primitives" "byteCount" I.Byte_count [ param "this" (prim I.String) ] (prim I.I64);
    meth "primitives" "byteAt" I.Byte_at [ param "this" (prim I.String); param "index" (prim I.I64) ] (prim I.U8);
    (* A hash of a string's bytes, the same for equal strings within one
       run of the program and not specified beyond that. *)
    meth "primitives" "hashBytes" I.Hash_bytes [ param "this" (prim I.String) ] (prim I.I64);
  ]
  @ (let bytes_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
     (* A string made from a list's bytes (generics.md §8.6). Generic so
        that `core`'s `List[U8]`, a list of `core`'s own `U8`, is accepted;
        lowering checks that each element is one byte. *)
     [
       meth ~generics:[ bytes_element ] "primitives" "text" I.Text
         [ param "this" (prim I.List ~args:[ Ty.Type (Ty.Param bytes_element) ]) ]
         (prim I.String);
     ]
     @ [
    (* The first of the [count] positions from [from], counted from 1,
       whose byte is in [first] and the byte [gap] after it in [second],
       or 0 when there is no such position. *)
    meth "primitives" "findPair" I.Find_pair
      [
        param "this" (prim I.String);
        param "from" (prim I.I64);
        param "count" (prim I.I64);
        param "first" (prim I.Byte_set);
        param "gap" (prim I.I64);
        param "second" (prim I.Byte_set);
      ]
      (prim I.I64);
    (* The same search for one set: the first of the [count] positions from
       [from] whose byte is in [set], or 0. *)
    meth "primitives" "findAny" I.Find_any
      [
        param "this" (prim I.String);
        param "from" (prim I.I64);
        param "count" (prim I.I64);
        param "set" (prim I.Byte_set);
      ]
      (prim I.I64);
        ])
  (* `count` elements of a list, from
     its element `start`, copied onto the end of a list, as one copy: of
     another list, or of the list itself. Only for elements that own no
     blocks, which lowering checks. *)
  @ (let list () =
       let element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
       (element, prim I.List ~args:[ Ty.Type (Ty.Param element) ])
     in
     let range, ranged = list () and own, owned = list () and sorts, sorted = list () in
     let copied, copies = list () in
     let ordered, orders = list () and keyed, keys = list () in
     let compared, compares = list () and hashed, hashes = list () in
     [
       meth ~generics:[ range ] ~is_mut:true "primitives" "appendRange" I.Append_range
         [ param "this" ranged; param "from" ranged; param "start" (prim I.I64); param "count" (prim I.I64) ]
         (prim I.Unit);
       meth ~generics:[ own ] ~is_mut:true "primitives" "appendOwn" I.Append_own
         [ param "this" owned; param "start" (prim I.I64); param "count" (prim I.I64) ]
         (prim I.Unit);
       (* `count` elements of a list from its element `start` copied over
          the list's own from its element `at`, as one copy. *)
       meth ~generics:[ copied ] ~is_mut:true "primitives" "copyRange" I.Copy_range
         [ param "this" copies; param "at" (prim I.I64); param "from" copies; param "start" (prim I.I64); param "count" (prim I.I64) ]
         (prim I.Unit);
       (* A list of `I32` indices into a list of `I64` keys, sorted
          stably by the key each names. *)
       meth ~generics:[ ordered; keyed ] ~is_mut:true "primitives" "sortBy" I.Sort_by
         [ param "this" orders; param "keys" keys ]
         (prim I.Unit);
       (* A list of integers sorted in place, ascending. *)
       meth ~generics:[ sorts ] ~is_mut:true "primitives" "sort" I.Sort [ param "this" sorted ] (prim I.Unit);
       (* Whether a range of the list holds the same elements as a range
          of another; and a hash of a range, the same for equal ranges
          within one run (generics.md §8.6). *)
       meth ~generics:[ compared ] "primitives" "sameRange" I.Same_range
         [
           param "this" compares;
           param "start" (prim I.I64);
           param "other" compares;
           param "otherStart" (prim I.I64);
           param "count" (prim I.I64);
         ]
         (prim I.Bool);
       meth ~generics:[ hashed ] "primitives" "hashRange" I.Hash_range
         [ param "this" hashes; param "start" (prim I.I64); param "count" (prim I.I64) ]
         (prim I.I64);
     ])
  (* A list's own methods, the same on a `List` of values, a `ListRef` of
     values and a `ListRef` of owners, one overload per subject: a verb's
     `T` is never a `^` type, so a list of owners is written
     `ListRef[^T #Type]` (generics.md §3.10, §8.6). An element is taken and
     given back as the list's type argument writes it: a value as a bare
     `T`, which copies it in, and an owner as a `^T`, which moves it. *)
  @ List.concat_map
      (fun (name, of_kind, held) ->
        let list_element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind in
        let element = held (Ty.Param list_element) in
        let list = prim name ~args:[ Ty.Type element ] in
        [
          meth ~generics:[ list_element ] ~is_mut:true ~rests:[ (1, 0) ] "primitives" "push" I.Push
            [ param "this" list; param "value" element ]
            (prim I.Unit);
          meth ~generics:[ list_element ] "primitives" "size" I.Size [ param "this" list ] (prim I.I64);
          (* The element at an index moves out and the list closes over its place
             (lifetimes.md §2.1): `remove` shifts the later elements down, keeping
             their order, and `swapRemove` moves the last element into the
             freed place. *)
          meth ~generics:[ list_element ] ~is_mut:true "primitives" "remove" I.Remove
            [ param "this" list; param "index" (prim I.I64) ]
            element;
          meth ~generics:[ list_element ] ~is_mut:true "primitives" "swapRemove" I.Swap_remove
            [ param "this" list; param "index" (prim I.I64) ]
            element;
        ])
      [
        (I.List, Ty.Value_kind, Fun.id);
        (I.List_ref, Ty.Value_kind, Fun.id);
        (I.List_ref, Ty.Reference_kind, fun t -> Ty.Roaming t);
      ]
  (* A `ListRef` of references takes each new element as an `&T` and gives
     one back, since a verb's `T` is never an `&` type (generics.md §3.10,
     §8.6). *)
  @
  let element = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
  let list = prim I.List_ref ~args:[ Ty.Type (Ty.Reference (Ty.Param element)) ] in
  let held = Ty.Reference (Ty.Param element) in
  [
    meth ~generics:[ element ] ~is_mut:true ~rests:[ (1, 0) ] "primitives" "push" I.Push
      [ param "this" list; param "value" held ]
      (prim I.Unit);
    meth ~generics:[ element ] "primitives" "size" I.Size [ param "this" list ] (prim I.I64);
    meth ~generics:[ element ] ~is_mut:true "primitives" "remove" I.Remove
      [ param "this" list; param "index" (prim I.I64) ]
      held;
    meth ~generics:[ element ] ~is_mut:true "primitives" "swapRemove" I.Swap_remove
      [ param "this" list; param "index" (prim I.I64) ]
      held;
  ]

(* A worker pool's methods (concurrency.md §6.2, §6.6). `start` has four
   overloads, with state or without and with event sources or without,
   each spelled apart so that the checker finds the whole signature again
   once it has resolved a call without the parameters it supplies itself
   (Supplied.pool_view). As a worker's does, the step returns any `R`, and
   the checker supplies `test`, its conversion to `@primitives$Bool`. A
   stateful step's publish function returns any `P`, and the checker
   supplies `publish`, the function value itself, which calls
   [publish_function] and converts its `@primitives$Unit` to `P`. The
   stateless overloads take any pool; `core` keeps them to a pool whose
   state and events are its `Unit`. *)
let pool_methods =
  let start ~stateful ~sources spelling =
    let row =
      I.make ~often:[ (if sources then 3 else 2) ]
        ~supplied:(I.Test :: if stateful then [ I.Publish_value ] else [])
        spelling (I.Pool (I.Start { stateful; sources }))
    in
    let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
    and st = Ty.fresh_param params ~name:"S" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
    and e = Ty.fresh_param params ~name:"E" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
    and r = Ty.fresh_param params ~name:"R" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
    and pr = Ty.fresh_param params ~name:"P" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
    let publish = Ty.Verb { Ty.this_ = None; params = [ Ty.Param e ]; ret = Ty.Param pr; abort = None; is_mut = false } in
    let step =
      Ty.Verb
        {
          Ty.this_ = Some (Ty.Param t);
          params = (if stateful then [ Ty.Param st; publish ] else []);
          ret = Ty.Param r;
          abort = None;
          is_mut = true;
        }
    in
    let test = Ty.Verb { Ty.this_ = None; params = [ Ty.Param r ]; ret = prim I.Bool; abort = None; is_mut = false } in
    ( "start",
      verb
        ~generics:([ t; st; e; r ] @ if stateful then [ pr ] else [])
        ~is_mut:true ~namespace:"primitives" ~kind:S.Method ~name:"start" ~row
        ([ param "this" (pool (Ty.Param t) (Ty.Param st) (Ty.Param e)); param "element" (Ty.Roaming (Ty.Param t)) ]
        @ (if sources then [ param "sources" (prim I.List ~args:[ Ty.Type (prim I.Event_source) ]) ] else [])
        @ [ param "step" step; param "test" test ]
        @ if stateful then [ param "publish" publish ] else [])
        (prim I.Unit) )
  in
  let read name lowering ret =
    let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
    and st = Ty.fresh_param params ~name:"S" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
    and e = Ty.fresh_param params ~name:"E" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
    ( name,
      verb ~generics:[ t; st; e ] ~namespace:"primitives" ~kind:S.Method ~name ~row:(I.make ("@primitives$" ^ name) (I.Pool lowering))
        [ param "this" (pool (Ty.Param t) (Ty.Param st) (Ty.Param e)) ]
        (ret t st) )
  in
  [
    start ~stateful:true ~sources:false "@primitives$start";
    start ~stateful:true ~sources:true "@primitives$startOn";
    start ~stateful:false ~sources:false "@primitives$startAlone";
    start ~stateful:false ~sources:true "@primitives$startAloneOn";
    read "state" I.State (fun _ st -> Ty.Param st);
    read "elements" I.Elements (fun t _ -> prim I.List ~args:[ Ty.Type (Ty.Param t) ]);
  ]

let methods = methods @ pool_methods

(* The row of [s], when an intrinsic namespace supplies it. *)
let row (s : S.t) = match s.S.owner with S.Intrinsic r -> Some r | S.Declared _ -> None

(* How many of [s]'s last parameters the checker supplies, which no call
   writes: `start`'s `test` and `publish`, `fill`'s `index` and a worker's
   `test`. *)
let supplied_count (s : S.t) = match row s with Some r -> List.length r.I.supplied | None -> 0

(* Whether [s] is one of `start`'s overloads, and how many of its last
   parameters the checker supplies. *)
let pool_start_hidden (s : S.t) =
  match row s with Some r when Option.is_some (I.pool_start r) -> Some (supplied_count s) | _ -> None

(* The intrinsic a publish function value calls (§6.5): the event goes to the
   funnel of the pool whose work is running. No program names it; the
   checker writes the call (Supplied.pool_publish). *)
let publish_function =
  let e = Ty.fresh_param params ~name:"E" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  verb ~generics:[ e ] ~namespace:"primitives" ~kind:S.Function ~name:"@primitives$publish"
    ~row:(I.make "@primitives$publish" (I.Pool I.Publish)) [ param "event" (Ty.Param e) ] (prim I.Unit)

(* `finish` (concurrency.md §6.8): a function, since a subject is always a
   borrow, which takes the pool, waits for its workers and its funnel, and
   returns the shared state, of either kind, moved out of it. *)
let finish_function =
  let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
  and st = Ty.fresh_param params ~name:"S" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind
  and e = Ty.fresh_param params ~name:"E" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  ( ("primitives", "finish"),
    verb ~generics:[ t; st; e ] ~namespace:"primitives" ~kind:S.Function ~name:"@primitives$finish"
      ~row:(I.make "@primitives$finish" (I.Pool I.Finish))
      [ param "pool" (Ty.Roaming (pool (Ty.Param t) (Ty.Param st) (Ty.Param e))) ]
      (Ty.Roaming (Ty.Param st)) )

(* `@math$` (math.md §2): the math functions on scalar primitives, one
   overload per scalar each function takes, with every operand of that one
   type. The integer functions take `I32` and `I64`, and the float functions
   `F32` and `F64`. The CGT records which functions are exact and which
   approximate (Cgt.Nodes.Math). *)
let math_functions =
  let f fn params ret =
    let name = I.math_name fn in
    let spelling = "@math$" ^ name in
    (("math", name), verb ~namespace:"math" ~kind:S.Function ~name:spelling ~row:(I.make spelling (I.Math fn)) params ret)
  in
  let over fns s =
    List.map (fun (fn, params) -> f fn (List.map (fun p -> param p (prim s)) params) (prim s)) fns
  in
  let unary = [ "value" ] and binary = [ "left"; "right" ] in
  let integer =
    [
      (I.Bit_and, binary); (I.Bit_or, binary); (I.Bit_xor, binary); (I.Bit_not, unary);
      (I.Shift_left, [ "value"; "count" ]); (I.Shift_right, [ "value"; "count" ]);
      (I.Shift_right_logical, [ "value"; "count" ]); (I.Rotate_left, [ "value"; "count" ]);
      (I.Rotate_right, [ "value"; "count" ]); (I.Pop_count, unary); (I.Leading_zeros, unary);
      (I.Trailing_zeros, unary); (I.Abs, unary); (I.Min, binary); (I.Max, binary);
    ]
  in
  let float =
    [
      (I.Sqrt, unary); (I.Abs, unary); (I.Floor, unary); (I.Ceil, unary); (I.Trunc, unary);
      (I.Round_even, unary); (I.Fma, [ "left"; "right"; "addend" ]);
      (I.Copy_sign, [ "magnitude"; "sign" ]); (I.Min, binary); (I.Max, binary);
      (I.Cbrt, unary); (I.Sin, unary); (I.Cos, unary); (I.Tan, unary); (I.Asin, unary);
      (I.Acos, unary); (I.Atan, unary); (I.Atan2, [ "y"; "x" ]); (I.Exp, unary);
      (I.Log, unary); (I.Pow, [ "base"; "exponent" ]); (I.Hypot, [ "x"; "y" ]);
    ]
  in
  List.concat_map (over integer) integers @ List.concat_map (over float) floats

(* The two intrinsics that run a worker (control-flow.md §4.1): `mut`
   methods of a subject of any type, called as `subject!@controlflow$work(step)`.
   `step` is called on the subject until its result, converted to
   `@primitives$Bool`, is false; `register` calls it again only once its
   event source is ready. Every check and analysis that follows a `!`
   call's write follows the worker's write too. The step's result `R` reaches
   `@primitives$Bool` through the implicit constructor its package
   declares, as a condition reaches `branch`; a call cannot write a
   conversion of a function value's result, so the checker supplies it as
   a last argument, `test`, a lambda that converts (Supplied.worker_test). *)
let worker (name, control, leading) =
  let s = Ty.fresh_param params ~name:"S" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let r = Ty.fresh_param params ~name:"R" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  let step = Ty.Verb { this_ = Some (Ty.Param s); params = []; ret = Ty.Param r; abort = None; is_mut = true } in
  let test = Ty.Verb { this_ = None; params = [ Ty.Param r ]; ret = prim I.Bool; abort = None; is_mut = false } in
  ( ("controlflow", name),
    verb ~generics:[ s; r ] ~is_mut:true ~namespace:"controlflow" ~kind:S.Method
      ~name:("@controlflow$" ^ name)
      ~row:
        (I.make ~often:[ List.length leading + 1 ] ~supplied:[ I.Test ] ("@controlflow$" ^ name) (I.Control control))
      ((param "this" (Ty.Param s) :: leading) @ [ param "step" step; param "test" test ])
      (prim I.Unit) )

(* The control-flow intrinsics (syntax.md §5.1). `branch` passes its block
   `@primitives$Unit`, `repeat` passes each pass its number, `1` through
   `count`, and `run` passes its value once; `run` introduces `T` at
   `value`, so the block it is given takes that `T` (control-flow.md §4.1). *)
let control_functions =
  let f ?(generics = []) ?blocks ?often ?exits name control params =
    let spelling = "@controlflow$" ^ name in
    ( ("controlflow", name),
      verb ~generics ~namespace:"controlflow" ~kind:S.Function ~name:spelling
        ~row:(I.make ?blocks ?often ?exits spelling (I.Control control)) params (prim I.Unit) )
  in
  let t = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.either_kind in
  [
    f ~blocks:[ (1, I.Passes_unit) ] "branch" I.Branch [ param "condition" (prim I.Bool); param "body" (Ty.Concept (Ty.Block (prim I.Unit))) ];
    f ~blocks:[ (1, I.Pass_number) ] ~often:[ 1 ] "repeat" I.Repeat [ param "count" (prim I.I64); param "body" (Ty.Concept (Ty.Block (prim I.I64))) ];
    f ~generics:[ t ] ~blocks:[ (1, I.Passes_argument 0) ] "run" I.Run [ param "value" (Ty.Param t); param "body" (Ty.Concept (Ty.Block (Ty.Param t))) ];
    (* `T` is never an `&` type, so a second overload passes the block a
       reference: chosen when the argument's type is an `&` type
       (control-flow.md §4.1). *)
    (let r = Ty.fresh_param params ~name:"T" ~kind:Ty.Type_kind ~of_kind:Ty.Reference_kind in
     f ~generics:[ r ] ~blocks:[ (1, I.Passes_argument 0) ] "run" I.Run
       [ param "value" (Ty.Reference (Ty.Param r)); param "body" (Ty.Concept (Ty.Block (Ty.Reference (Ty.Param r)))) ]);
    f ~exits:true "exitFromCall" I.Exit_from_call [];
  ]
  @ List.map worker [ ("work", I.Work, []); ("register", I.Register, [ param "source" (prim I.Event_source) ]) ]

(* Whether [s] calls its `make` with positions, as `@primitives$Array.fill`
   does, so its call takes the checker's [index] last. *)
let takes_position (s : S.t) = match row s with Some r -> List.mem I.Position_index r.I.supplied | None -> false

(* Whether [s] runs a worker, so its call takes the checker's [test]. *)
let is_worker (s : S.t) = match row s with Some r -> I.is_worker r | None -> false

(* Every intrinsic function, keyed by namespace and name. A key that several
   operator overloads share holds one entry per overload. *)
let functions = control_functions @ operator_functions @ math_functions @ [ finish_function ] @ byte_functions

let find_functions namespace name =
  List.filter_map (fun (key, s) -> if key = (namespace, name) then Some s else None) functions

let namespaces = [ "primitives"; "concepts"; "operators"; "math"; "controlflow"; "capabilities"; Ty.kinds_namespace ]

(* The concepts `@concepts$` names as types (types.md §2.7). *)
let concept_names = List.map I.concept_name I.concepts

(* ---------------------------------------------------------------------- *)
(* The catalogue the language server reads                                *)
(* ---------------------------------------------------------------------- *)

(* Every intrinsic verb, the hidden verbs included. *)
let every_verb =
  List.map snd constructors @ List.map snd methods @ List.map snd functions @ subscripts @ [ publish_function ]

(* [s]'s parameters as a call writes them. *)
let written_params (s : S.t) =
  let n = List.length s.S.params - supplied_count s in
  List.filteri (fun i _ -> i < n) s.S.params

(* [s] as its declaration would be written, with each parameter's name and
   only the parameters a call writes. *)
let signature_text (s : S.t) =
  let param (p : S.param) =
    match p.S.binds with
    | Some b -> S.explicit_text p b
    | None -> p.S.name ^ " " ^ Ty.to_string p.S.ty
  in
  let list ps = String.concat ", " (List.map param ps) in
  let ps = written_params s in
  match (s.S.kind, ps) with
  | S.Constructor _, _ -> s.S.name ^ "(" ^ list ps ^ ")"
  | S.Subscript, this_ :: rest -> "(" ^ param this_ ^ ")[" ^ list rest ^ "] => " ^ Ty.to_string s.S.ret
  | _ -> Ty.ret_to_string s.S.ret s.S.abort ^ " " ^ s.S.name ^ "(" ^ list ps ^ ")" ^ (if s.S.is_mut then " mut" else "")

(* Every verb whose calls resolve to [spelling], as a use's target names
   it. *)
let signatures spelling =
  List.filter (fun (s : S.t) -> match row s with Some r -> r.I.spelling = spelling | None -> false) every_verb

(* The signature of a call that lowering writes itself, such as a `push` or
   an `I64` built from an index: the first of the overloads lowered as
   [lowering] for which [where] holds. *)
let signature ?(where = fun _ -> true) (lowering : I.lowering) =
  match
    List.find_opt (fun (s : S.t) -> match row s with Some r -> r.I.lowering = lowering && where s | None -> false) every_verb
  with
  | Some s -> s
  | None -> Diagnostic.bug "no intrinsic signature for a call lowering writes"

(* What a program writes after `@namespace$`, and how. *)
type entry_kind =
  | Type_entry  (** a type, which also names the type's constructors *)
  | Function_entry
  | Method_entry  (** called on a subject, as `subject:@namespace$name()` *)

type entry = { namespace : string; name : string; kind : entry_kind; signatures : S.t list }

let spelling_of (e : entry) = "@" ^ e.namespace ^ "$" ^ e.name

(* Every name a program can write in an intrinsic namespace. A name that
   several overloads share is one entry. The verbs no program names, the
   flip of a literal and a publish function's call, are not entries. *)
let entries =
  let home (s : S.t) = match s.S.home with S.Namespace ns -> ns | S.Package p -> p in
  let named kind (verbs : S.t list) name_of =
    let order = ref [] and table = Hashtbl.create 64 in
    List.iter
      (fun (s : S.t) ->
        let key = (home s, name_of s) in
        if not (Hashtbl.mem table key) then order := key :: !order;
        Hashtbl.add table key s)
      verbs;
    List.rev_map
      (fun ((namespace, name) as key) -> { namespace; name; kind; signatures = List.rev (Hashtbl.find_all table key) })
      !order
  in
  let after_dollar (s : S.t) =
    match String.index_opt s.S.name '$' with
    | Some i -> String.sub s.S.name (i + 1) (String.length s.S.name - i - 1)
    | None -> s.S.name
  in
  let unnamed_constructors =
    List.filter_map
      (fun (_, (s : S.t)) -> match s.S.kind with S.Constructor { member = None; _ } -> Some s | _ -> None)
      constructors
  in
  let type_entry namespace name =
    {
      namespace;
      name;
      kind = Type_entry;
      signatures =
        List.filter (fun (s : S.t) -> s.S.name = "@" ^ namespace ^ "$" ^ name) unnamed_constructors;
    }
  in
  List.map (fun (t : type_info) -> type_entry t.namespace t.name) types
  @ List.map (fun name -> { namespace = "concepts"; name; kind = Type_entry; signatures = [] }) concept_names
  (* A kind is written where a type parameter's concept goes, so it is
     offered where a type is. *)
  @ List.map (fun (name, _) -> { namespace = Ty.kinds_namespace; name; kind = Type_entry; signatures = [] }) Ty.intrinsic_kinds
  @ named Function_entry
      (List.filter (fun (s : S.t) -> s.S.kind <> S.Method) (List.map snd functions))
      after_dollar
  @ named Method_entry
      (List.filter (fun (s : S.t) -> s.S.kind = S.Method) (List.map snd functions) @ List.map snd methods)
      (fun s -> if s.S.name.[0] = '@' then after_dollar s else s.S.name)

let find_entries namespace = List.filter (fun e -> e.namespace = namespace) entries

(* The named constructors of `@namespace$name`, as `@primitives$ArrayRef.fill`,
   by member. *)
let named_constructors namespace name =
  let order = ref [] and table = Hashtbl.create 8 in
  List.iter
    (fun ((ns, n), (s : S.t)) ->
      match s.S.kind with
      | S.Constructor { member = Some m; _ } when ns = namespace && n = name ->
          if not (Hashtbl.mem table m) then order := m :: !order;
          Hashtbl.add table m s
      | _ -> ())
    constructors;
  List.rev_map (fun m -> (m, List.rev (Hashtbl.find_all table m))) !order

(* The last id the intrinsic namespaces' type parameters took, fixed once
   every intrinsic is built; a check numbers its own type parameters after
   it ([Env.start]). *)
let last_param = Fresh.last params

(* `~` over `@primitives$Bool`, which the compiler provides (operators.md
   §2.2): `~b` and the `~` of a derived operator over a `@primitives$Bool`
   result both find it, and it is lowered as `@operators$not`, whose row it
   shares. No other operator over a storage primitive is provided. *)
let flip_bool =
  let is_not (_, s) =
    match row s with
    | Some { I.lowering = I.Operation I.Not; _ } -> true
    (* Default: every other function is not `~`'s. *)
    | Some _ | None -> false
  in
  let s = snd (List.find is_not functions) in
  { s with S.name = "~"; kind = S.Flip; home = S.Namespace "primitives" }
