(* The types an expression can have. See docs/design/semantics.md §4.

   A [Named] type is a `type` declaration applied to its arguments; an `alias`
   never appears here, because it is expanded where it is written (sem-D5), so two
   spellings of one type are one [t], and [same] compares two types
   structurally. A check of an actual type against an expected one calls
   [agrees], which also accepts [Error] at any depth.

   The intrinsic namespaces supply types too. Those are [Intrinsic], carrying
   the namespace they live in -- `primitives` or `capabilities` -- rather than a
   package, since the namespace is also where their operators and methods are
   found (functions.md §6.1). The concept types of `@concepts$` and the `Type`
   parameter concept are [Concept]: they type literals, blocks and explicit
   type arguments, and are never storage (syntax.md §2.8).

   [components] lists what a type holds, in component order, and every walk
   over a type's own structure goes through it: [children], [map],
   [exists], [iter], [fold] and [zip]. A walk that leaves a child out
   matches that constructor itself and states why. A walk that also
   follows a declared type's members walks [Types.members] instead, with
   [Types]' one stopping rule. [to_string] and [canonical] spell each
   constructor their own way, so they keep their own recursion. *)

type kind = Type_kind | Number_kind

(* A declared type is identified by its defining package and its name, which
   a compiled symbol also carries (packages.md §3.3). A declared kind is
   identified the same way. *)
type type_id = { package : string; name : string }

(* The kind of a type parameter (generics.md §3.3): `Type`, every value type
   and concept type; `#Type`, every reference type; a declared kind, by its
   identity and the kind expression it names; or two kinds joined by `and`
   or `or`. A declared kind's requirements (§3.11) are found by its
   identity. [Error_kind] stands for a kind that failed to resolve, which
   its declaration reports once; every type satisfies it, and it entails,
   and is entailed by, every kind, as [Error] does for a type. *)
type kind_expr =
  | Value_kind
  | Reference_kind
  | Declared_kind of type_id * kind_expr
  | And_kind of kind_expr * kind_expr
  | Or_kind of kind_expr * kind_expr
  | Error_kind

(* A type or number parameter, introduced by a type's header or at its first
   marked occurrence in a verb signature (generics.md §3.2). [id] is unique
   across the build, so the parameters of two verbs that both call their
   parameter `T` are never confused. [of_kind] is a type parameter's kind;
   a number parameter's is [Value_kind] and is never read. [of_package] is
   the parameterized package whose header declares the parameter
   (packages.md §2.6), and [None] for every other parameter. Pass 1 makes a
   package's parameters before any kind resolves, so pass 3 sets their
   [of_kind] ([Type_decls.resolve_headers]) before it reads one. *)
type param = { id : int; name : string; kind : kind; mutable of_kind : kind_expr; of_package : string option }

type t =
  | Named of type_id * arg list
  | Intrinsic of { namespace : string; name : string; args : arg list }
  (* `&T`: a reference to a settled owner (memory.md §2.4). *)
  | Reference of t
  (* `^T`: a roaming owner (memory.md §2.1). *)
  | Roaming of t
  | Concept of concept
  | Verb of verb
  | Param of param
  (* The type of a veiled value (generics.md §3.8) in the check a generic
     body gets where it is declared: what a type parameter stands for there.
     Every check accepts it as it accepts [Error], except the uses of a
     veiled value that §3.8 forbids, which report it. No instance has it. *)
  | Veiled of param
  (* The type of an expression that failed to type. Every check accepts it
     silently, so one mistake is one diagnostic (sem-D4). *)
  | Error

and arg = Type of t | Number of number

and number = Known of int | Number_param of param

and concept =
  (* `@concepts$Int`: the type of an integer literal, and the concept a
     number parameter is declared with and has as its type in a body
     (generics.md §3.3). *)
  | Integer_lit
  | Decimal_lit
  | Text_lit
  | Array_lit of t * number
  (* An array literal whose elements are owners of [t] and references to
     [t]: only `&t` elements accept both (generics.md §8.4), so nothing
     reads an element type off this literal. *)
  | Mixed_lit of t * number
  | Map_lit of t * t
  (* A map literal whose keys are of the first type and whose values are
     owners of the second and references to it: only an `&V` parameter
     accepts both (generics.md §8.7, syntax.md §2.10), so nothing reads a
     value type off this literal. *)
  | Mixed_map_lit of t * t
  (* `@concepts$Block[T]`, a block parameter: statements the callee runs,
     each run receiving one value of type [T] (control-flow.md §2.1, §2.5). *)
  | Block of t
  (* A block argument as a call site wrote it. It writes no type, so it
     fixes no parameter and matches every `@concepts$Block[T]`: the selected
     callee's [T] types its binder (generics.md §5.5). *)
  | Block_arg
  (* The type of a type written where a value goes, which a `T Type` value
     parameter accepts (generics.md §5.3). *)
  | Type_value

and verb = {
  this_ : t option;
  params : t list;
  ret : t;
  abort : t option;
  is_mut : bool;
}

(* A type parameter with the next id of [counter]. The intrinsic
   namespaces number theirs as Intrinsics loads, and a check numbers its
   own after [Intrinsics.last_param], through [Env.fresh_param]. *)
let fresh_param ?of_package counter ~name ~kind ~of_kind = { id = Fresh.next counter; name; kind; of_kind; of_package }

(* The namespace of `@kinds$Either` and `@kinds$Equal`, which the
   compiler provides beside `Type` and `#Type` (syntax.md §2.7, generics.md §3.3). *)
let kinds_namespace = "kinds"

(* `@kinds$Either` (generics.md §3.3): every type, `Type or #Type`, and no
   requirement. It belongs to no package, so its id's package is empty,
   and its name is its spelling, which messages print. `core` declares
   `kind Either = @kinds$Either;`, which adds nothing to it. *)
let either_id = { package = ""; name = "@kinds$Either" }
let either_kind = Declared_kind (either_id, Or_kind (Value_kind, Reference_kind))

(* `@kinds$Equal` (generics.md §3.3): a value type whose home package
   declares `==` over two values of it, returning `@primitives$Bool` or a
   type with an implicit constructor to it. Unlike `@kinds$Either`, `Type`
   and `#Type`, it carries a requirement, which [Verb_signatures] files
   under [equal_id]. `core`'s `kind Equal = @kinds$Equal;` adds none, so a
   type satisfies `core`'s `Equal` exactly when it satisfies `@kinds$Equal`. *)
let equal_id = { package = ""; name = "@kinds$Equal" }
let equal_kind = Declared_kind (equal_id, Value_kind)

(* The members of `@kinds$`, each with its [Declared_kind]. *)
let intrinsic_kinds = [ ("Either", either_kind); ("Equal", equal_kind) ]

(* The kind `@kinds$name` spells, if `@kinds$` has a member [name]. *)
let intrinsic_kind ~namespace name = if namespace = kinds_namespace then List.assoc_opt name intrinsic_kinds else None

(* Whether a value type, and whether a reference type, can satisfy [k]:
   `and` keeps what both sides can, `or` what either can (§3.3). *)
let rec kind_sides = function
  | Error_kind -> (false, false)
  | Value_kind -> (true, false)
  | Reference_kind -> (false, true)
  | Declared_kind (_, k) -> kind_sides k
  | And_kind (a, b) ->
      let va, ra = kind_sides a and vb, rb = kind_sides b in
      (va && vb, ra && rb)
  | Or_kind (a, b) ->
      let va, ra = kind_sides a and vb, rb = kind_sides b in
      (va || vb, ra || rb)

(* Whether only value types and concept types can satisfy [k], and whether
   only reference types can (§3.3). A kind no type satisfies is within
   both. *)
(* Whether [k] contains the kind of a declaration that failed (Error_kind),
   which every check accepts after its declaration reports it. *)
let rec has_error_kind = function
  | Error_kind -> true
  | Declared_kind (_, k) -> has_error_kind k
  | And_kind (a, b) | Or_kind (a, b) -> has_error_kind a || has_error_kind b
  | Value_kind | Reference_kind -> false

let within_value k = not (snd (kind_sides k))
let within_reference k = not (fst (kind_sides k))

let rec kind_to_string = function
  | Error_kind -> "<error>"
  | Value_kind -> "Type"
  | Reference_kind -> "#Type"
  | Declared_kind (id, _) -> id.name
  | And_kind (a, b) -> kind_operand a ^ " and " ^ kind_operand b
  | Or_kind (a, b) -> kind_to_string a ^ " or " ^ kind_to_string b

and kind_operand = function Or_kind _ as k -> "(" ^ kind_to_string k ^ ")" | k -> kind_to_string k

(* The primitive type [p] (Intrinsic.prim) with the arguments [args]. *)
let prim_ty ?(args = []) p =
  let namespace, name = Intrinsic.prim_spelling p in
  Intrinsic { namespace; name; args }

(* The primitive [t] is, with its arguments: every pass asks this instead
   of comparing a type's namespace and name. *)
let prim = function
  | Intrinsic { namespace; name; args } -> Option.map (fun p -> (p, args)) (Intrinsic.prim_of namespace name)
  (* Default: only [Intrinsic] names a primitive, so every other type has none. *)
  | _ -> None

(* Whether [t] is the primitive [p], with any arguments. *)
let is_prim p t = match prim t with Some (q, _) -> q = p | None -> false

(* The arguments of [t] when it is the primitive [p]. *)
let prim_args p t = match prim t with Some (q, args) when q = p -> Some args | _ -> None

let unit_primitive = prim_ty Intrinsic.Unit
let bool_primitive = prim_ty Intrinsic.Bool
let i64_primitive = prim_ty Intrinsic.I64
let string_primitive = prim_ty Intrinsic.String

(* Whether every check accepts a value of [t] silently: the type of an
   expression that failed to type, or of a veiled value where a generic body
   is declared. *)
(* Default: only [Error] and [Veiled], bare or under a mode marker, are accepted silently; every
   other type, a new one included, gets every check. *)
let unknown t = match t with Error | Veiled _ | Reference (Error | Veiled _) | Roaming (Error | Veiled _) -> true | _ -> false

(* ---------------------------------------------------------------------- *)
(* Structure                                                              *)
(* ---------------------------------------------------------------------- *)

(* The shape of an array or map concept type: its entry types, each with
   the part of a literal it types, in written order, a map's key type
   before its value type; the number of entries an array literal of the
   type has, which a map literal type does not fix; and a function that
   rebuilds the type with each entry type replaced by [ty part] of it and
   the count by [number] of it. Tst.Entries reads a concept type's entries
   through this record, and [components] reads it here, so a new literal
   kind is one row in [literal_concept] (and one in [Entries.rows] for its
   expression). *)
type literal = {
  types : (Part.t * t) list;
  count : number option;
  rebuild : ty:(Part.t -> t -> t) -> number:(number -> number) -> t;
}

let literal_concept (c : concept) : literal option =
  match c with
  | Array_lit (e, n) ->
      Some
        {
          types = [ (Part.Elements, e) ];
          count = Some n;
          rebuild = (fun ~ty ~number -> Concept (Array_lit (ty Part.Elements e, number n)));
        }
  | Mixed_lit (e, n) ->
      Some
        {
          types = [ (Part.Elements, e) ];
          count = Some n;
          rebuild = (fun ~ty ~number -> Concept (Mixed_lit (ty Part.Elements e, number n)));
        }
  | Map_lit (k, v) ->
      Some
        {
          types = [ (Part.Keys, k); (Part.Values, v) ];
          count = None;
          rebuild = (fun ~ty ~number:_ -> Concept (Map_lit (ty Part.Keys k, ty Part.Values v)));
        }
  | Mixed_map_lit (k, v) ->
      Some
        {
          types = [ (Part.Keys, k); (Part.Values, v) ];
          count = None;
          rebuild = (fun ~ty ~number:_ -> Concept (Mixed_map_lit (ty Part.Keys k, ty Part.Values v)));
        }
  | Integer_lit | Decimal_lit | Text_lit | Block _ | Block_arg | Type_value -> None

(* The shape of [t], or [None] when [t] is not an array or map concept
   type. *)
let literal (t : t) =
  match t with
  | Concept c -> literal_concept c
  | Named _ | Intrinsic _ | Reference _ | Roaming _ | Verb _ | Param _ | Veiled _ | Error -> None

(* The types and numbers [t] directly contains, in component order: a
   declared or intrinsic type's arguments; the target of `&` and `^`; a
   literal concept's entry types, then an array literal's count; a block's
   type argument; and a function type's subject, parameters, result and
   abort type. Component order is written order for every constructor but
   a function type, which a program writes result first:
   `[Int?Error|Bool]` has the components `Bool`, `Int`, `Error`. A function type's `mut` is part of its head, not a
   component ([zip]). This is the one list of what a type holds: every
   walk over types reaches the inner types through it, through [children],
   [numbers], [map_parts] or [zip], and names only the constructors where
   it acts differently. *)
let components (t : t) : arg list =
  match t with
  | Named (_, args) | Intrinsic { args; _ } -> args
  | Reference x | Roaming x -> [ Type x ]
  | Concept (Block x) -> [ Type x ]
  | Concept ((Array_lit _ | Mixed_lit _ | Map_lit _ | Mixed_map_lit _) as c) -> (
      match literal_concept c with
      | Some l -> List.map (fun (_, x) -> Type x) l.types @ List.map (fun n -> Number n) (Option.to_list l.count)
      | None -> [])
  | Concept (Integer_lit | Decimal_lit | Text_lit | Block_arg | Type_value) -> []
  | Verb v -> List.map (fun x -> Type x) (Option.to_list v.this_ @ v.params @ [ v.ret ] @ Option.to_list v.abort)
  | Param _ | Veiled _ | Error -> []

(* The types [t] directly contains, in component order. *)
let children t = List.filter_map (function Type x -> Some x | Number _ -> None) (components t)

(* The numbers [t] directly contains, in component order. *)
let numbers t = List.filter_map (function Number n -> Some n | Type _ -> None) (components t)

(* [t] with each type it directly contains replaced by [ty] of it, and each
   number by [number] of it. *)
let map_parts ~ty ~number (t : t) =
  let arg = function Type x -> Type (ty x) | Number n -> Number (number n) in
  match t with
  | Named (id, args) -> Named (id, List.map arg args)
  | Intrinsic i -> Intrinsic { i with args = List.map arg i.args }
  | Reference x -> Reference (ty x)
  | Roaming x -> Roaming (ty x)
  | Concept (Block x) -> Concept (Block (ty x))
  | Concept ((Array_lit _ | Mixed_lit _ | Map_lit _ | Mixed_map_lit _) as c) -> (
      match literal_concept c with Some l -> l.rebuild ~ty:(fun _ x -> ty x) ~number | None -> t)
  | Concept (Integer_lit | Decimal_lit | Text_lit | Block_arg | Type_value) -> t
  | Verb v ->
      Verb
        {
          v with
          this_ = Option.map ty v.this_;
          params = List.map ty v.params;
          ret = ty v.ret;
          abort = Option.map ty v.abort;
        }
  | Param _ | Veiled _ | Error -> t

(* [t] with each type it directly contains replaced by [f] of it. A walk
   that rebuilds a type maps itself over the children, so the
   constructors it leaves alone are rebuilt unchanged. *)
let map f t = map_parts ~ty:f ~number:Fun.id t

(* Whether [p] holds for [t] or any type inside it, [t] first, then its
   children in component order. *)
let rec exists p t = p t || List.exists (exists p) (children t)

(* [f] on [t] and on every type inside it, [t] first, then its children in
   component order. *)
let rec iter f t =
  f t;
  List.iter (iter f) (children t)

(* [f] folded over [t] and every type inside it, in the order [iter]
   visits them. *)
let rec fold f acc t = List.fold_left (fold f) (f acc t) (children t)

(* Whether two concept types have one constructor. *)
let same_concept_head (x : concept) (y : concept) =
  match (x, y) with
  | Array_lit _, Array_lit _
  | Mixed_lit _, Mixed_lit _
  | Map_lit _, Map_lit _
  | Mixed_map_lit _, Mixed_map_lit _
  | Block _, Block _
  | Integer_lit, Integer_lit
  | Decimal_lit, Decimal_lit
  | Text_lit, Text_lit
  | Block_arg, Block_arg
  | Type_value, Type_value ->
      true
  | ( ( Array_lit _ | Mixed_lit _ | Map_lit _ | Mixed_map_lit _ | Block _ | Integer_lit | Decimal_lit | Text_lit
      | Block_arg | Type_value ),
      _ ) ->
      false

(* The children and the numbers of [a] and [b], paired in component order,
   when the two types have the same head: one constructor, with what it
   carries besides its components alike (a declaration's identifier, an
   intrinsic's namespace and name, a type or a number at each argument, a
   parameter's identifier, and a function type's parameter count, `mut`,
   and whether it has a subject and an abort type). [None] when the heads
   differ. [compare_with] and [unify] check the heads of two types and
   pair the components through [zip]. *)
let zip (a : t) (b : t) =
  let args_alike xs ys =
    List.compare_lengths xs ys = 0
    && List.for_all2
         (fun x y -> match (x, y) with Type _, Type _ | Number _, Number _ -> true | (Type _ | Number _), _ -> false)
         xs ys
  in
  let same_head =
    match (a, b) with
    | Named (x, xs), Named (y, ys) -> x = y && args_alike xs ys
    | Intrinsic x, Intrinsic y -> x.namespace = y.namespace && x.name = y.name && args_alike x.args y.args
    | Reference _, Reference _ | Roaming _, Roaming _ -> true
    | Concept x, Concept y -> same_concept_head x y
    | Verb x, Verb y ->
        List.compare_lengths x.params y.params = 0
        && Option.is_some x.this_ = Option.is_some y.this_
        && Option.is_some x.abort = Option.is_some y.abort
        && x.is_mut = y.is_mut
    | Param x, Param y | Veiled x, Veiled y -> x.id = y.id
    | Error, Error -> true
    (* Default: the first component lists every constructor, and two types with different heads, or
       a head against a new type, are different types. *)
    | (Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _ | Param _ | Veiled _ | Error), _ -> false
  in
  if same_head then Some (List.combine (children a) (children b), List.combine (numbers a) (numbers b)) else None

(* ---------------------------------------------------------------------- *)
(* Errors                                                                 *)
(* ---------------------------------------------------------------------- *)

(* Whether [t] holds an [Error] anywhere, and with [veiled] a [Veiled]
   parameter too. *)
let contains ~veiled =
  exists (function
    | Error -> true
    | Veiled _ -> veiled
    | Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _ | Param _ -> false)

let arg_contains ~veiled = function Type t -> contains ~veiled t | Number _ -> false

let contains_error = contains ~veiled:true
let arg_contains_error = arg_contains ~veiled:true

(* Whether [a] holds a veiled type or a number parameter: an argument that a
   parameterized package's own check writes, where its parameters stand for
   themselves (packages.md §2.6). *)
let arg_veiled = function
  | Type t ->
      exists
        (fun t ->
          List.exists (function Number_param _ -> true | Known _ -> false) (numbers t)
          || match t with
             | Veiled _ -> true
             | Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _ | Param _ | Error -> false)
        t
  | Number (Number_param _) -> true
  | Number (Known _) -> false

(* Whether [t] holds the type of an expression that failed to type. A veiled
   parameter is not such a failure: a call can still resolve with it. *)
let contains_failure = contains ~veiled:false

(* ---------------------------------------------------------------------- *)
(* Printing                                                               *)
(* ---------------------------------------------------------------------- *)

(* [to_string] and [canonical] below keep their own recursion: spelling a
   type needs each constructor's punctuation around each component and the
   position each one has (`this` before the parameters, `?` before an
   abort type, ` and &` inside a mixed literal), which a list of children
   does not carry. Both match every constructor. *)
(* Whether a type is a reference type, so that a list of owners is written
   as its program writes it. Only the type table holds that, so pass 3 installs
   its table's answer here once every type is defined, and clears it at the
   start of each compilation (Type_decls.run); until then every list is
   written without the mark. A flag on the type itself would keep printing
   pure, at the price of a field every [type_id] would have to agree on. *)
let reference_type : (t -> bool) ref = ref (fun _ -> false)

(* Whether a list's element is the owner form of a reference type, which
   is written with its `^`. *)
let owners_element e =
  match e with
  | Named _ | Intrinsic _ -> !reference_type e
  (* Default: a parameter, a mode, a concept or a new form is written as it is. *)
  | _ -> false

let rec to_string = function
  | Named ({ package; name }, args) -> package ^ "$" ^ name ^ args_to_string args
  (* A list of owners holds its owners under the type of its objects, and
     is written `ListRef[^X]` (generics.md §8.5). *)
  | Intrinsic { namespace = "primitives"; name = "ListRef"; args = [ Type e ] }
    when owners_element e ->
      "@primitives$ListRef[^" ^ to_string e ^ "]"
  | Intrinsic { namespace; name; args } ->
      "@" ^ namespace ^ "$" ^ name ^ args_to_string args
  | Reference t -> "&" ^ to_string t
  | Roaming t -> "^" ^ to_string t
  | Concept c -> concept_to_string c
  | Verb v -> verb_to_string v
  | Param p | Veiled p -> p.name
  | Error -> "<error>"

and args_to_string = function
  | [] -> ""
  | args -> "[" ^ String.concat ", " (List.map arg_to_string args) ^ "]"

and arg_to_string = function
  | Type t -> to_string t
  | Number n -> number_to_string n

and number_to_string = function
  | Known n -> string_of_int n
  | Number_param p -> p.name

and concept_to_string = function
  | Integer_lit -> "@concepts$Int"
  | Decimal_lit -> "@concepts$Float"
  | Text_lit -> "@concepts$String"
  | Array_lit (t, n) ->
      "@concepts$Array[" ^ to_string t ^ ", " ^ number_to_string n ^ "]"
  | Mixed_lit (t, n) ->
      "@concepts$Array[" ^ to_string t ^ " and &" ^ to_string t ^ ", " ^ number_to_string n ^ "]"
  | Map_lit (k, v) -> "@concepts$Map[" ^ to_string k ^ ", " ^ to_string v ^ "]"
  | Mixed_map_lit (k, v) -> "@concepts$Map[" ^ to_string k ^ ", " ^ to_string v ^ " and &" ^ to_string v ^ "]"
  | Block t -> "@concepts$Block[" ^ to_string t ^ "]"
  | Block_arg -> "@concepts$Block"
  | Type_value -> "Type"

and ret_to_string ret abort =
  match abort with
  | None -> to_string ret
  | Some a -> to_string ret ^ "?" ^ to_string a

and verb_to_string v =
  let this_ =
    match v.this_ with None -> [] | Some t -> [ "this " ^ to_string t ]
  in
  "["
  ^ ret_to_string v.ret v.abort
  ^ "|"
  ^ String.concat ", " (this_ @ List.map to_string v.params)
  ^ "]"
  ^ if v.is_mut then " mut" else ""

(* ---------------------------------------------------------------------- *)
(* Substitution                                                           *)
(* ---------------------------------------------------------------------- *)

(* The type or number each parameter stands for, by [param.id]. *)
type subst = (int * arg) list

let is_ref_type = function
  | Reference _ -> true
  | Named _ | Intrinsic _ | Roaming _ | Concept _ | Verb _ | Param _ | Veiled _ | Error -> false

(* `T.Rifle`, an associated alias reached through a type parameter `T`
   (generics.md §3.8), is a type parameter of its own, reached through [T]
   ([member_of]). Filling [T] fills it with the alias of the type that
   fills [T] ([member_type]), which needs the program's aliases, so
   [Type_decls.run] sets both at the start of each compilation. *)
let member_of : (param -> (param * string) option) ref = ref (fun _ -> None)
let member_type : (t -> string -> t) ref = ref (fun _ _ -> Error)

let rec subst (s : subst) t =
  if s = [] then t
  else
    match t with
    | Param p -> (
        match List.assoc_opt p.id s with
        | Some (Type t) -> t
        | Some (Number _) -> t
        | None -> (
            match !member_of p with
            | Some (owner, m) -> (
                match subst s (Param owner) with
                | Param o when o.id = owner.id -> t
                (* Default: [owner] filled with any other type, a new one included. *)
                | filled -> !member_type filled m)
            | None -> t))
    (* No reference is roaming: a reference has no owner to hand over, so
       `^T` filled with an `&` type is that `&` type (memory.md §2.9). *)
    | Roaming x ->
        let x = subst s x in
        if is_ref_type x then x else Roaming x
    | Named _ | Intrinsic _ ->
        owner_args (map_parts ~ty:(subst s) ~number:(subst_number s) t)
    | Reference _ | Concept _ | Verb _ | Veiled _ | Error -> map_parts ~ty:(subst s) ~number:(subst_number s) t

(* A type argument written `^X` marks the objects a type holds as roaming
   owners (generics.md §3.10), which is how a reference type's objects are
   held wherever a type keeps them: `ListRef[^Enemy]` holds what the
   compiler writes `ListRef[Enemy]`, and `ArrayRef[^X, n]` is `ArrayRef[X,
   n]` (§8.4). The mark stays only over a parameter, `ListRef[^T]`, whose
   instances it then leaves. *)
and owner_args t =
  let arg = function
    | Type (Roaming x) when free_params_of x = [] && not (has_veiled x) -> Type x
    (* Default: any other argument, a new type included, stands as written. *)
    | a -> a
  in
  match t with
  | Named (tid, args) -> Named (tid, List.map arg args)
  | Intrinsic i -> Intrinsic { i with args = List.map arg i.args }
  (* Default: only a named or intrinsic type has type arguments. *)
  | t -> t

and free_params_of t =
  match t with
  | Param p -> [ p ]
  (* Default: any other type, a new one included, mentions what its parts mention. *)
  | _ -> List.concat_map (function Type t -> free_params_of t | Number (Number_param p) -> [ p ] | Number (Known _) -> []) (components t)

and has_veiled t =
  match t with
  | Veiled _ -> true
  (* Default: any other type, a new one included, is veiled where a part is. *)
  | _ -> List.exists (function Type t -> has_veiled t | Number _ -> false) (components t)

and subst_arg s = function
  | Type t -> Type (subst s t)
  | Number n -> Number (subst_number s n)

and subst_number s = function
  | Known n -> Known n
  | Number_param p as n -> (
      match List.assoc_opt p.id s with Some (Number m) -> m | _ -> n)

(* [t] with every occurrence of a type parameter in [bare] replaced by
   [Error], which [unify] accepts against any type; a bare `&T` or `^T`
   becomes [Error] whole, its mode dropped. This is a parameter's type as inference
   reads it: an argument at a marked occurrence fixes the parameter, and one
   at a bare occurrence takes the type fixed elsewhere (generics.md §5.2). *)
let rec wildcard (bare : param list) t =
  let is_bare p = List.exists (fun q -> q.id = p.id) bare in
  match t with
  | Param p | Reference (Param p) | Roaming (Param p) when is_bare p -> Error
  (* A block's type argument keeps its parameters. A block is never
     converted (generics.md §5.5), so its argument stays a marked
     occurrence: [Signature.marks] then counts the block parameter, and
     [Overloads.exact] drops a candidate whose block argument carries
     another type argument instead of taking the block as a conversion.
     The parameters inside it are also marked at a value parameter, since
     a block's type argument introduces none, so inference reads the same
     type either way. *)
  | Concept (Block _) -> t
  (* Default: a type other than a block concept is walked part by part by [map], which reaches a new
     constructor's parts through [Ty.children]. *)
  | Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _ | Param _ | Veiled _ | Error ->
      map (wildcard bare) t

and wildcard_arg bare = function Type t -> Type (wildcard bare t) | Number n -> Number n

(* The type or number each of a generic's [params] stands for, given its
   [args]. The counts
   always match: [Type_decls.apply_args] reports a wrong count in the program
   and builds no type from it, so a [Named] type with the wrong number of
   arguments is a compiler bug. *)
let bindings (params : param list) (args : arg list) : subst =
  if List.compare_lengths params args <> 0 then
    Diagnostic.bug
      (Printf.sprintf "Ty.bindings: %d arguments for %d parameters" (List.length args)
         (List.length params))
  else List.map2 (fun p a -> (p.id, a)) params args

(* [t], a generic's member, at the generic's [args]. *)
let instantiate params args t = subst (bindings params args) t

(* The parameters a type still mentions, first occurrence first. *)
let free_params t =
  let seen = ref [] in
  let add p = if not (List.exists (fun q -> q.id = p.id) !seen) then seen := p :: !seen in
  let rec go t =
    (match t with
    | Param p -> add p
    | Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _ | Veiled _ | Error -> ());
    List.iter go_arg (components t)
  and go_arg = function Type t -> go t | Number (Known _) -> () | Number (Number_param p) -> add p in
  go t;
  List.rev !seen

(* The number of type constructors a type is built from: one for the type
   itself, and one for each number it holds. *)
let rec size t = 1 + args_size (components t)

and args_size args = List.fold_left (fun n a -> n + match a with Type t -> size t | Number _ -> 1) 0 args

(* How far a walk down types' members has grown along its path: for each
   declaration on the path, the size of the arguments it last appeared with
   and how many times it reappeared with larger ones. Type_decls rejects a
   type that holds itself at a growing argument (generics.md §2.4), so in a
   checked program a declaration reappears larger only through an argument
   that names no parameter, a bounded number of times, and a chain of
   distinct declarations, however long, never grows. A declaration that grew
   more than [limit] times is a type that Type_decls missed. *)
module Growth = struct
  module Decls = Map.Make (struct
    type t = type_id

    let compare = compare
  end)

  type nonrec t = (int * int) Decls.t

  let start : t = Decls.empty
  let limit = 32

  (* The path gone down to [t], or [None] when it grew past [limit]. *)
  let step ?(limit = limit) (path : t) t =
    match t with
    | Named (id, args) | Reference (Named (id, args)) | Roaming (Named (id, args)) ->
        let now = args_size args in
        let grown =
          match Decls.find_opt id path with
          | Some (before, grown) when now > before -> grown + 1
          | Some (_, grown) -> grown
          | None -> 0
        in
        if grown > limit then None else Some (Decls.add id (now, grown) path)
    (* Default: only a named type grows the path; any other type, a new one included, leaves the path
       unchanged. *)
    | _ -> Some path
end

(* ---------------------------------------------------------------------- *)
(* Comparison                                                           *)
(* ---------------------------------------------------------------------- *)

(* The passing mode is not part of a value's type: a `&T` value, a `^T` value
   and a `T` value carry the same type, and the lifetime analysis, not typing,
   settles which mode a position may take (docs/design/semantics.md sem-D1). So the
   comparisons below look through a mode marker, `&` or `^`, at the top of either side. *)
(* Default: only [Reference] and [Roaming] are mode markers; every other type is its own unmarked
   type. *)
let strip_mode = function Reference t | Roaming t -> t | t -> t
(* Default: only [Reference] marks a reference; every other type is held as an owner. *)
let is_ref = function Reference _ -> true | _ -> false
(* Default: only [Roaming] marks a roaming value; every other type is not one. *)
let is_roaming = function Roaming _ -> true | _ -> false

(* Two comparisons, one walk. [same] is structural identity: [Error]
   and [Veiled] equal only themselves. A check that searches for a type,
   deduplicates types or looks one up calls [same], since an [Error] there
   would match every type it is compared with. [agrees] checks an actual
   type against an expected one:
   [Error], on either side and at any depth, agrees with every type, so an
   expression that failed to type draws no second diagnostic (sem-D4). [agrees]
   accepts a [Veiled] type, a type parameter's in a generic body, only
   where that same [Veiled] type is expected (generics.md §3.8). *)
let rec compare_with ~tolerant a b =
  let unknown_leaf = function
    | Error -> true
    | Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _ | Param _ | Veiled _ -> false
  in
  (tolerant && (unknown_leaf a || unknown_leaf b))
  ||
  match zip a b with
  | Some (types, numbers) ->
      List.for_all (fun (x, y) -> compare_with ~tolerant x y) types
      && List.for_all (fun (x, y) -> number_equal x y) numbers
  | None -> false

and arg_with ~tolerant a b =
  match (a, b) with
  | Type x, Type y -> compare_with ~tolerant x y
  | Number x, Number y -> number_equal x y
  | (Type _ | Number _), _ -> false

and number_equal a b =
  match (a, b) with
  | Known x, Known y -> x = y
  | Number_param x, Number_param y -> x.id = y.id
  | (Known _ | Number_param _), _ -> false

let same a b = compare_with ~tolerant:false a b
let agrees a b = compare_with ~tolerant:true a b
let arg_agrees a b = arg_with ~tolerant:true a b

(* Whether [t] is [x], or holds [x] as a type it is built from, the passing
   mode ignored on both sides. A function type is never searched: a type
   inside one is the type of a value the function takes or returns, not a
   part of [t]. *)
let rec mentions x t =
  same (strip_mode t) (strip_mode x)
  ||
  match t with
  | Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ -> List.exists (mentions x) (children t)
  | Verb _ | Param _ | Veiled _ | Error -> false

(* [src] as storage of type [dst] holds it. This is the only relaxation the
   spec gives function values: a lambda that does not declare `mut` may be
   held by a `mut` function type (functions.md §7.2), and is then held as a
   `mut` function. An argument is held the same way (§4.1 keeps such an
   argument from matching two overloads). *)
(* Whether [k] is `@kinds$Either`, or a declared kind over it alone, as
   `core`'s `kind Either = @kinds$Either;` is (generics.md §3.3). *)
let rec spans_either k = k = either_kind || match k with Declared_kind (_, inner) -> spans_either inner | _ -> false

let held_as ~dst ~src =
  match (strip_mode dst, strip_mode src) with
  | Verb d, Verb s when d.is_mut && not s.is_mut -> Verb { s with is_mut = true }
  (* An array literal passed as `&T` elements holds each element as an `&T`
     parameter would: an owner as a reference to that owner, and a reference
     as the reference itself. *)
  | Concept (Array_lit (Reference _, _)), Concept (Array_lit (s, n) | Mixed_lit (s, n))
    when not (is_ref s) ->
      Concept (Array_lit (Reference s, n))
  (* A map literal whose values are passed as `&V` holds each value the same
     way (generics.md §8.7). *)
  | Concept (Map_lit (_, Reference _)), Concept (Map_lit (k, s) | Mixed_map_lit (k, s)) when not (is_ref s) ->
      Concept (Map_lit (k, Reference s))
  (* A map whose values are passed as `&X` fills a `V` of either kind, as
     `List.keys` writes it, with the reference type `X`, since a verb's `V`
     is never an `&` type (generics.md §3.10, §8.7). Such a verb can only
     read the keys or pass the map on to another verb of either kind. *)
  | Concept (Map_lit (_, Param p)), Concept (Map_lit (k, Reference x)) when spans_either p.of_kind ->
      Concept (Map_lit (k, x))
  (* Default: only an `&T` array literal, an `&V` map literal, and a map of `&` values against an
     `@kinds$Either` value change how the source is held; any other pair, a new type included, keeps the
     source type, which [agrees] then compares exactly. *)
  | _, s -> s

(* Whether a value of [src] may be stored where [dst] is declared, at a
   position that is not a coercion site: a declaration, an assignment, a
   `return`. Exact, up to the passing mode and [held_as]. *)
let assignable ~dst ~src = agrees (strip_mode dst) (held_as ~dst ~src)

(* A function type without its `mut`, which overload identity ignores
   (functions.md §4.1). *)
(* Default: only a function type carries `mut`; every other type is unchanged. *)
let without_mut = function Verb v -> Verb { v with is_mut = false } | t -> t

(* ---------------------------------------------------------------------- *)
(* Inference                                                              *)
(* ---------------------------------------------------------------------- *)

(* A literal's concept type: an integer, float or string literal. *)
let is_bare_literal = function
  | Concept (Integer_lit | Decimal_lit | Text_lit) -> true
  (* Default: only the three literal concepts are bare literals; every other type is not one. *)
  | _ -> false

(* Whether a value of type [t] fixes no type for a parameter to take: an
   array literal whose elements are owners and references both, or a map
   literal whose values are, whose type only a named `&T` or `&V`
   determines (generics.md §8.4, §8.7), a literal that holds one, or a block
   (generics.md §5.5). Every
   other type fixes a parameter to itself, a literal's concept type
   included (generics.md §5.4). *)
let rec fixes_no_type = function
  | Concept (Mixed_lit _ | Mixed_map_lit _) -> true
  (* A block is no value, and fixes no parameter (generics.md §5.5). *)
  | Concept (Block _ | Block_arg) -> true
  | Concept (Array_lit (e, _)) -> fixes_no_type e
  | Concept (Map_lit (_, v)) -> fixes_no_type v
  | Concept (Integer_lit | Decimal_lit | Text_lit | Type_value) -> false
  | Named _ | Intrinsic _ | Reference _ | Roaming _ | Verb _ | Param _ | Veiled _ | Error -> false

(* Match [pattern], which mentions the parameters in [open_], against
   [actual], extending [s]. [None] when they cannot be made equal. *)
(* The type parameter a parameter such as `T.Rifle.Sight` is reached
   through at the end of its chain: `T`. *)
let rec root_of q = match !member_of q with Some (owner, _) -> Some (Option.value ~default:owner (root_of owner)) | None -> None

let rec unify ~open_ (s : subst) pattern actual : subst option =
  let is_open p = List.exists (fun q -> q.id = p.id) open_ in
  match (pattern, actual) with
  (* Default: a pattern that failed to resolve matches whatever the argument is, a new type included. *)
  | Error, _ -> Some s
  (* An open parameter binds even to [Error], so a type that failed to
     resolve -- or a generic body checked with its parameters unknown -- still
     fixes the parameter, and code that depends on the parameter is accepted
     rather than left unbound. *)
  (* A verb's type parameter is never filled with an `&` or `^` type
     (generics.md §3.10): nested in a type, `ListRef[T]` does not match a
     `ListRef[&Enemy]`, which only `ListRef[&T]` matches. A value argument
     reaches here without its own mode ([held_as]). *)
  (* `T.Rifle` with [T] open: the alias of the type [T] is fixed to, once
     it is; an argument met before then is held against the parameter's
     type once every argument has fixed [T] (Overloads). *)
  | Param q, _ when (match root_of q with Some r -> is_open r | None -> false) -> (
      match subst s pattern with
      | Param q' when q'.id = q.id -> Some s
      (* Default: [T] is fixed, to any type, a new one included. *)
      | filled -> unify ~open_ s filled actual)
  | Param p, (Reference _ | Roaming _) when is_open p -> None
  | Param p, _ when is_open p -> (
      match List.assoc_opt p.id s with
      | Some (Type bound) -> if agrees bound actual then Some s else None
      | Some (Number _) -> None
      | None -> (
          if fixes_no_type actual then None else Some ((p.id, Type actual) :: s)))
  (* Default: an argument that failed to type matches whatever the pattern is, a new type included. *)
  | _, Error -> Some s
  (* A veiled value is of its own type parameter, which no other type
     equals (generics.md §3.8). *)
  | Veiled x, Veiled y -> if x.id = y.id then Some s else None
  (* Default: a veiled pattern against any other argument, a new type included, matches nothing. *)
  | Veiled _, _ -> None
  (* `^T` over a type parameter takes an owner when it is filled with a
     reference type and borrows a value otherwise (memory.md §2.9), so a
     function type's `^T` is filled from a value type's result written bare.
     Only a value type may fill `^T` that way, and whether a type is a
     value type depends on its definition: the caller checks the filled type
     ([Type_decls.modes_agree]). *)
  | Roaming (Param p), actual when is_open p && not (is_roaming actual) ->
      unify ~open_ s (Param p) actual
  (* A written block fixes no parameter and fits any block parameter
     (generics.md §5.5). A block parameter handed on must carry the type
     argument the callee declares, which the other arguments have fixed by
     now: [zip] pairs the two type arguments below. A binder receives its
     value as a parameter of the block's type argument does
     (control-flow.md §2.5), so `Block[&T]`, whose binder holds a
     reference, is not `Block[T]`, whose binder borrows. *)
  | Concept (Block _), Concept Block_arg -> Some s
  (* A parameter this match does not solve for matches only itself: an
     explicit slot pairs `U K` with `T K`, so `U.Item` and `T.Item` are one
     derived parameter. *)
  | Param p, Param q when p.id = q.id -> Some s
  (* Default: a parameter this match does not solve for is fixed elsewhere, so no
     other argument matches it here, whatever the argument's type. *)
  | Param _, _ -> None
  (* Default: the pattern's head is listed; when [zip] cannot pair it with the argument, a new type
     included, the arm falls back to [agrees], which compares exactly. *)
  | (Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _), _ -> (
      match zip pattern actual with
      | Some (types, numbers) ->
          let s =
            List.fold_left (fun acc (a, b) -> Option.bind acc (fun s -> unify ~open_ s a b)) (Some s) types
          in
          List.fold_left (fun acc (n, m) -> Option.bind acc (fun s -> unify_number ~open_ s n m)) s numbers
      | None -> if agrees pattern actual && free_params pattern = [] then Some s else None)

and unify_number ~open_ s pattern actual =
  match pattern with
  | Number_param p when List.exists (fun q -> q.id = p.id) open_ -> (
      match List.assoc_opt p.id s with
      | Some (Number bound) -> if number_equal bound actual then Some s else None
      | Some (Type _) -> None
      | None -> Some ((p.id, Number actual) :: s))
  | _ -> if number_equal pattern actual then Some s else None

(* A signature's parameter list, spelled so that two lists that differ only
   in the identifiers of their type parameters read the same: each type
   parameter becomes its position of first occurrence. This spelling is
   overload identity (functions.md §4.1), and two generic overloads are
   compared by it. *)
let canonical ts =
  let order = ref [] in
  let index p =
    match List.assoc_opt p.id !order with
    | Some i -> i
    | None ->
        let i = List.length !order in
        order := (p.id, i) :: !order;
        i
  in
  let rec go = function
    | Param p -> "$" ^ string_of_int (index p)
    | Named ({ package; name }, args) -> package ^ "$" ^ name ^ go_args args
    | Intrinsic { namespace; name; args } -> "@" ^ namespace ^ "$" ^ name ^ go_args args
    | Reference t -> "&" ^ go t
    | Roaming t -> "^" ^ go t
    | Concept c -> (
        match c with
        | Array_lit (t, n) -> "@concepts$Array<" ^ go t ^ "," ^ go_number n ^ ">"
        | Mixed_lit (t, n) -> "@concepts$Array<" ^ go t ^ " and &" ^ go t ^ "," ^ go_number n ^ ">"
        | Map_lit (k, v) -> "@concepts$Map<" ^ go k ^ "," ^ go v ^ ">"
        | Mixed_map_lit (k, v) -> "@concepts$Map<" ^ go k ^ "," ^ go v ^ " and &" ^ go v ^ ">"
        (* A block's type argument takes no part in overload identity
           (functions.md §4.1). *)
        | Block _ | Block_arg -> "@concepts$Block"
        (* These concepts hold no type, so no parameter name reaches the
           spelling. *)
        | (Integer_lit | Decimal_lit | Text_lit | Type_value) as c -> concept_to_string c)
    | Verb v ->
        (match v.this_ with Some t -> "this " ^ go t ^ ";" | None -> "")
        ^ String.concat "," (List.map go v.params)
        ^ "->" ^ go v.ret
        ^ (match v.abort with Some a -> "?" ^ go a | None -> "")
        ^ if v.is_mut then " mut" else ""
    | Veiled p -> "<veiled " ^ p.name ^ ">"
    | Error -> "<error>"
  and go_args = function
    | [] -> ""
    | args -> "<" ^ String.concat "," (List.map go_arg args) ^ ">"
  and go_arg = function Type t -> go t | Number n -> go_number n
  and go_number = function
    | Known n -> string_of_int n
    | Number_param p -> "$" ^ string_of_int (index p)
  in
  String.concat ", " (List.map go ts)
