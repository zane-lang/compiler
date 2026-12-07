(* The types an expression can have. See docs/design/semantics.md §4.

   A [Named] type is a `type` declaration applied to its arguments; an `alias`
   never appears here, because it is expanded where it is written (D5), so two
   spellings of one type are one [t], and [same] compares two types
   structurally. A check of an actual type against an expected one calls
   [agrees], which also accepts [Error] and [Veiled] at any depth.

   The intrinsic namespaces supply types too. Those are [Intrinsic], carrying
   the namespace they live in -- `primitives` or `runtime` -- rather than a
   package, since the namespace is also where their operators and methods are
   found (functions.md §6.1). The concept types of `@concepts$` and the `Type`
   parameter concept are [Concept]: they type literals, blocks and explicit
   type arguments, and are never storage (syntax.md §2.8). *)

type kind = Type_kind | Number_kind

(* A type or number parameter, introduced by a type's header or at its first
   marked occurrence in a verb signature (generics.md §3.2). [id] is unique
   across the build, so the parameters of two verbs that both call their
   parameter `T` are never confused. *)
type param = { id : int; name : string; kind : kind }

(* A declared type is identified by its defining package and its name, which
   a compiled symbol also carries (packages.md §3.3). *)
type type_id = { package : string; name : string }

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
     silently, so one mistake is one diagnostic (D4). *)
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
  (* `@concepts$Block<T>`, a block parameter: statements the callee runs,
     each run receiving one value of type [T] (control-flow.md §2.1, §2.5). *)
  | Block of t
  (* A block argument as a call site wrote it. It writes no type, so it
     fixes no parameter and matches every `@concepts$Block<T>`: the selected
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

(* The intrinsic namespaces' own parameters, made once as [Intrinsics]
   loads. A check numbers its own parameters after these, through
   [Env.fresh_param]. *)
let next_param = ref 0

let fresh_param ~name ~kind =
  incr next_param;
  { id = !next_param; name; kind }

let unit_primitive = Intrinsic { namespace = "primitives"; name = "Unit"; args = [] }
let bool_primitive = Intrinsic { namespace = "primitives"; name = "Bool"; args = [] }
let i64_primitive = Intrinsic { namespace = "primitives"; name = "I64"; args = [] }
let string_primitive = Intrinsic { namespace = "primitives"; name = "String"; args = [] }

(* Whether every check accepts a value of [t] silently: the type of an
   expression that failed to type, or of a veiled value where a generic body
   is declared. *)
let unknown t = match t with Error | Veiled _ | Reference (Error | Veiled _) | Roaming (Error | Veiled _) -> true | _ -> false

(* Whether [t] holds an [Error] anywhere, and with [veiled] a [Veiled]
   parameter too. *)
let rec contains ~veiled = function
  | Error -> true
  | Veiled _ -> veiled
  | Named (_, args) | Intrinsic { args; _ } -> List.exists (arg_contains ~veiled) args
  | Reference t | Roaming t -> contains ~veiled t
  | Concept c -> concept_contains ~veiled c
  | Verb v ->
      Option.fold ~none:false ~some:(contains ~veiled) v.this_
      || List.exists (contains ~veiled) v.params
      || contains ~veiled v.ret
      || Option.fold ~none:false ~some:(contains ~veiled) v.abort
  | Param _ -> false

and arg_contains ~veiled = function
  | Type t -> contains ~veiled t
  | Number _ -> false

and concept_contains ~veiled = function
  | Array_lit (t, _) | Mixed_lit (t, _) -> contains ~veiled t
  | Map_lit (k, v) -> contains ~veiled k || contains ~veiled v
  | Block t -> contains ~veiled t
  | _ -> false

let contains_error = contains ~veiled:true
let arg_contains_error = arg_contains ~veiled:true

(* Whether [t] holds the type of an expression that failed to type. A veiled
   parameter is not such a failure: a call can still resolve with it. *)
let contains_failure = contains ~veiled:false

(* ---------------------------------------------------------------------- *)
(* Printing                                                               *)
(* ---------------------------------------------------------------------- *)

let rec to_string = function
  | Named ({ package; name }, args) -> package ^ "$" ^ name ^ args_to_string args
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
  | args -> "<" ^ String.concat ", " (List.map arg_to_string args) ^ ">"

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
      "@concepts$Array<" ^ to_string t ^ ", " ^ number_to_string n ^ ">"
  | Mixed_lit (t, n) ->
      "@concepts$Array<" ^ to_string t ^ " and &" ^ to_string t ^ ", " ^ number_to_string n ^ ">"
  | Map_lit (k, v) -> "@concepts$Map<" ^ to_string k ^ ", " ^ to_string v ^ ">"
  | Block t -> "@concepts$Block<" ^ to_string t ^ ">"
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
  ret_to_string v.ret v.abort
  ^ "["
  ^ String.concat ", " (this_ @ List.map to_string v.params)
  ^ "]"
  ^ if v.is_mut then " mut" else ""

(* ---------------------------------------------------------------------- *)
(* Substitution                                                           *)
(* ---------------------------------------------------------------------- *)

(* The type or number each parameter stands for, by [param.id]. *)
type subst = (int * arg) list

let rec subst (s : subst) t =
  if s = [] then t
  else
    match t with
    | Param p -> (
        match List.assoc_opt p.id s with
        | Some (Type t) -> t
        | Some (Number _) | None -> t)
    | Named (id, args) -> Named (id, List.map (subst_arg s) args)
    | Intrinsic i -> Intrinsic { i with args = List.map (subst_arg s) i.args }
    | Reference t -> Reference (subst s t)
    (* No reference is roaming: a reference has no owner to hand over, so
       `^T` filled with an `&` type is that `&` type (memory.md §2.9). *)
    | Roaming t -> ( match subst s t with Reference _ as r -> r | t -> Roaming t)
    | Concept c -> Concept (subst_concept s c)
    | Verb v ->
        Verb
          {
            v with
            this_ = Option.map (subst s) v.this_;
            params = List.map (subst s) v.params;
            ret = subst s v.ret;
            abort = Option.map (subst s) v.abort;
          }
    | Veiled _ | Error -> t

and subst_arg s = function
  | Type t -> Type (subst s t)
  | Number n -> Number (subst_number s n)

and subst_number s = function
  | Known n -> Known n
  | Number_param p as n -> (
      match List.assoc_opt p.id s with Some (Number m) -> m | _ -> n)

and subst_concept s = function
  | Array_lit (t, n) -> Array_lit (subst s t, subst_number s n)
  | Mixed_lit (t, n) -> Mixed_lit (subst s t, subst_number s n)
  | Map_lit (k, v) -> Map_lit (subst s k, subst s v)
  | Block t -> Block (subst s t)
  | c -> c

(* [t] with every occurrence of a type parameter in [bare] replaced by
   [Error], which [unify] accepts against any type; a bare `&T` or `^T`
   becomes [Error] whole, its mode dropped. This is a parameter's type as inference
   reads it: an argument at a marked occurrence fixes the parameter, and one
   at a bare occurrence takes the type fixed elsewhere (generics.md §5.2). *)
let rec wildcard (bare : param list) t =
  let is_bare p = List.exists (fun q -> q.id = p.id) bare in
  let go = wildcard bare in
  match t with
  | Param p | Reference (Param p) | Roaming (Param p) when is_bare p -> Error
  | Param _ | Veiled _ | Error -> t
  | Named (id, args) -> Named (id, List.map (wildcard_arg bare) args)
  | Intrinsic i -> Intrinsic { i with args = List.map (wildcard_arg bare) i.args }
  | Reference t -> Reference (go t)
  | Roaming t -> Roaming (go t)
  | Concept (Array_lit (t, n)) -> Concept (Array_lit (go t, n))
  | Concept (Mixed_lit (t, n)) -> Concept (Mixed_lit (go t, n))
  | Concept (Map_lit (k, v)) -> Concept (Map_lit (go k, go v))
  | Concept _ -> t
  | Verb v ->
      Verb
        {
          v with
          this_ = Option.map go v.this_;
          params = List.map go v.params;
          ret = go v.ret;
          abort = Option.map go v.abort;
        }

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
  let rec go = function
    | Param p -> add p
    | Named (_, args) | Intrinsic { args; _ } -> List.iter go_arg args
    | Reference t | Roaming t -> go t
    | Concept c -> go_concept c
    | Verb v ->
        Option.iter go v.this_;
        List.iter go v.params;
        go v.ret;
        Option.iter go v.abort
    | Veiled _ | Error -> ()
  and go_arg = function Type t -> go t | Number n -> go_number n
  and go_number = function Known _ -> () | Number_param p -> add p
  and go_concept = function
    | Array_lit (t, n) | Mixed_lit (t, n) -> go t; go_number n
    | Map_lit (k, v) -> go k; go v
    | Block t -> go t
    | _ -> ()
  in
  go t;
  List.rev !seen

(* The number of type constructors a type is built from. *)
let rec size = function
  | Named (_, args) | Intrinsic { args; _ } -> 1 + args_size args
  | Reference t | Roaming t -> 1 + size t
  | Verb v ->
      let opt = Option.fold ~none:0 ~some:size in
      1 + opt v.this_ + List.fold_left (fun n t -> n + size t) 0 v.params + size v.ret + opt v.abort
  | Concept (Array_lit (t, _) | Mixed_lit (t, _)) -> 2 + size t
  | Concept (Map_lit (k, v)) -> 1 + size k + size v
  | Concept _ | Param _ | Veiled _ | Error -> 1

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
  let step (path : t) t =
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
    | _ -> Some path
end

(* ---------------------------------------------------------------------- *)
(* Comparison                                                           *)
(* ---------------------------------------------------------------------- *)

(* The passing mode is not part of a value's type: a `&T` value, a `^T` value
   and a `T` value carry the same type, and the lifetime analysis, not typing,
   settles which mode a position may take (docs/design/semantics.md D1). So the
   comparisons below look through a mode marker, `&` or `^`, at the top of either side. *)
let strip_mode = function Reference t | Roaming t -> t | t -> t
let is_ref = function Reference _ -> true | _ -> false
let is_roaming = function Roaming _ -> true | _ -> false

(* Two comparisons, one walk. [same] is structural identity: [Error]
   and [Veiled] equal only themselves. A check that searches for a type,
   deduplicates types or looks one up calls [same], since an [Error] there
   would match every type it is compared with. [agrees] checks an actual
   type against an expected one:
   [Error] and [Veiled], on either side and at any depth, agree with every
   type, so an expression that failed to type draws no second diagnostic
   (D4). *)
let rec compare_with ~tolerant a b =
  let eq = compare_with ~tolerant in
  match (a, b) with
  | (Error | Veiled _), _ | _, (Error | Veiled _) when tolerant -> true
  | Error, Error -> true
  | Veiled x, Veiled y -> x.id = y.id
  | Named (x, xs), Named (y, ys) -> x = y && args_with ~tolerant xs ys
  | Intrinsic x, Intrinsic y ->
      x.namespace = y.namespace && x.name = y.name && args_with ~tolerant x.args y.args
  | Reference x, Reference y | Roaming x, Roaming y -> eq x y
  | Concept x, Concept y -> concept_with ~tolerant x y
  | Verb x, Verb y ->
      Option.equal eq x.this_ y.this_
      && List.length x.params = List.length y.params
      && List.for_all2 eq x.params y.params
      && eq x.ret y.ret
      && Option.equal eq x.abort y.abort
      && x.is_mut = y.is_mut
  | Param x, Param y -> x.id = y.id
  | (Named _ | Intrinsic _ | Reference _ | Roaming _ | Concept _ | Verb _ | Param _ | Veiled _ | Error), _ -> false

and args_with ~tolerant xs ys =
  List.length xs = List.length ys && List.for_all2 (arg_with ~tolerant) xs ys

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

and concept_with ~tolerant a b =
  let eq = compare_with ~tolerant in
  match (a, b) with
  | Array_lit (t, n), Array_lit (u, m) | Mixed_lit (t, n), Mixed_lit (u, m) ->
      eq t u && number_equal n m
  | Map_lit (k, v), Map_lit (k', v') -> eq k k' && eq v v'
  | Block t, Block u -> eq t u
  | (Integer_lit | Decimal_lit | Text_lit | Block_arg | Type_value), _ -> a = b
  | (Array_lit _ | Mixed_lit _ | Map_lit _ | Block _), _ -> false

let same a b = compare_with ~tolerant:false a b
let agrees a b = compare_with ~tolerant:true a b
let arg_agrees a b = arg_with ~tolerant:true a b

(* [src] as storage of type [dst] holds it. This is the only relaxation the
   spec gives function values: a lambda that does not declare `mut` may be
   held by a `mut` function type (functions.md §7.2), and is then held as a
   `mut` function. An argument is held the same way (§4.1 keeps such an
   argument from matching two overloads). *)
let held_as ~dst ~src =
  match (strip_mode dst, strip_mode src) with
  | Verb d, Verb s when d.is_mut && not s.is_mut -> Verb { s with is_mut = true }
  (* An array literal passed as `&T` elements holds each element as an `&T`
     parameter would: an owner as a reference to that owner, and a reference
     as the reference itself. *)
  | Concept (Array_lit (Reference _, _)), Concept (Array_lit (s, n) | Mixed_lit (s, n))
    when not (is_ref s) ->
      Concept (Array_lit (Reference s, n))
  | _, s -> s

(* Whether a value of [src] may be stored where [dst] is declared, at a
   position that is not a coercion site: a declaration, an assignment, a
   `return`. Exact, up to the passing mode and [held_as]. *)
let assignable ~dst ~src = agrees (strip_mode dst) (held_as ~dst ~src)

(* A function type without its `mut`, which overload identity ignores
   (functions.md §4.1). *)
let without_mut = function Verb v -> Verb { v with is_mut = false } | t -> t

(* ---------------------------------------------------------------------- *)
(* Inference                                                              *)
(* ---------------------------------------------------------------------- *)

(* A literal's concept type: an integer, float or string literal. *)
let is_bare_literal = function
  | Concept (Integer_lit | Decimal_lit | Text_lit) -> true
  | _ -> false

(* Whether a value of type [t] fixes no type for a parameter to take: an
   array literal whose elements are owners and references both, whose
   element type only a named `&T` determines (generics.md §8.4), or a block
   (generics.md §5.5). Every
   other type fixes a parameter to itself, a literal's concept type
   included (generics.md §5.4). *)
let rec fixes_no_type = function
  | Concept (Mixed_lit _) -> true
  (* A block is no value, and fixes no parameter (generics.md §5.5). *)
  | Concept (Block _ | Block_arg) -> true
  | Concept (Array_lit (e, _)) -> fixes_no_type e
  | _ -> false

(* Match [pattern], which mentions the parameters in [open_], against
   [actual], extending [s]. [None] when they cannot be made equal. *)
let rec unify ~open_ (s : subst) pattern actual : subst option =
  let is_open p = List.exists (fun q -> q.id = p.id) open_ in
  match (pattern, actual) with
  | (Error | Veiled _), _ -> Some s
  (* An open parameter binds even to [Error], so a type that failed to
     resolve -- or a generic body checked with its parameters unknown -- still
     fixes the parameter, and code that depends on the parameter is accepted
     rather than left unbound. *)
  | Param p, _ when is_open p -> (
      match List.assoc_opt p.id s with
      | Some (Type bound) -> if agrees bound actual then Some s else None
      | Some (Number _) -> None
      | None -> (
          if fixes_no_type actual then None else Some ((p.id, Type actual) :: s)))
  | _, (Error | Veiled _) -> Some s
  (* `^T` over a type parameter takes an owner when it is filled with a
     reference type and borrows a value otherwise (memory.md §2.9), so a
     function type's `^T` is filled from a value type's result written bare.
     Only a value type may fill `^T` that way, and whether a type is a
     value type depends on its definition: the caller checks the filled type
     ([Type_decls.modes_agree]). *)
  | Roaming (Param p), actual when is_open p && not (is_roaming actual) ->
      unify ~open_ s (Param p) actual
  | Named (x, xs), Named (y, ys) when x = y -> unify_args ~open_ s xs ys
  | Intrinsic x, Intrinsic y when x.namespace = y.namespace && x.name = y.name ->
      unify_args ~open_ s x.args y.args
  | Reference x, Reference y | Roaming x, Roaming y -> unify ~open_ s x y
  | Concept x, Concept y -> unify_concept ~open_ s x y
  | Verb x, Verb y
    when List.length x.params = List.length y.params
         && x.is_mut = y.is_mut
         && Option.is_some x.this_ = Option.is_some y.this_
         && Option.is_some x.abort = Option.is_some y.abort ->
      let pairs =
        (match (x.this_, y.this_) with Some a, Some b -> [ (a, b) ] | _ -> [])
        @ List.combine x.params y.params
        @ [ (x.ret, y.ret) ]
        @ match (x.abort, y.abort) with Some a, Some b -> [ (a, b) ] | _ -> []
      in
      List.fold_left
        (fun acc (a, b) -> Option.bind acc (fun s -> unify ~open_ s a b))
        (Some s) pairs
  | _ -> if agrees pattern actual && free_params pattern = [] then Some s else None

and unify_args ~open_ s xs ys =
  if List.length xs <> List.length ys then None
  else
    List.fold_left2
      (fun acc x y ->
        Option.bind acc (fun s ->
            match (x, y) with
            | Type a, Type b -> unify ~open_ s a b
            | Number a, Number b -> unify_number ~open_ s a b
            | _ -> None))
      (Some s) xs ys

and unify_number ~open_ s pattern actual =
  match pattern with
  | Number_param p when List.exists (fun q -> q.id = p.id) open_ -> (
      match List.assoc_opt p.id s with
      | Some (Number bound) -> if number_equal bound actual then Some s else None
      | Some (Type _) -> None
      | None -> Some ((p.id, Number actual) :: s))
  | _ -> if number_equal pattern actual then Some s else None

and unify_concept ~open_ s x y =
  match (x, y) with
  | Array_lit (t, n), Array_lit (u, m) ->
      Option.bind (unify ~open_ s t u) (fun s -> unify_number ~open_ s n m)
  | Map_lit (k, v), Map_lit (k', v') ->
      Option.bind (unify ~open_ s k k') (fun s -> unify ~open_ s v v')
  (* A written block fixes no parameter and fits any block parameter
     (generics.md §5.5). A block parameter handed on must carry the type
     argument the callee declares, which the other arguments have fixed by
     now. *)
  | Block _, Block_arg -> Some s
  (* A binder receives its value as a parameter of the block's type
     argument does (control-flow.md §2.5), so `Block<&T>`, whose binder
     holds a reference, is not `Block<T>`, whose binder borrows. *)
  | Block t, Block u -> unify ~open_ s t u
  | x, y -> if x = y then Some s else None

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
        (* A block's type argument takes no part in overload identity
           (functions.md §4.1). *)
        | Block _ | Block_arg -> "@concepts$Block"
        | c -> concept_to_string c)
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
