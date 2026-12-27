(* The facts a call site needs about a verb: the same record whether the
   verb was declared in a package or supplied by an intrinsic namespace, so
   overload resolution is one procedure for both (functions.md §5).

   Pass 4 builds one signature per verb declaration (docs/design/semantics.md §3);
   [Intrinsics] builds the signatures of the intrinsics. *)

(* The declaration a call resolved to. An intrinsic has no declaration, so
   it is identified by its row (Intrinsic.t): its spelling, such as
   `@controlflow$branch`, and its behaviour, which the passes read. *)
type owner = Declared of int | Intrinsic of Intrinsic.t

(* Where a verb was declared, which the home-package rules compare against:
   a package, or the intrinsic namespace that supplies the verb. *)
type home = Package of string | Namespace of string

type kind =
  | Function
  | Method
  | Operator
  | Flip
  (* [associated]: for an associated function (types.md §3.4), the type it
     is declared on, which it need not return. *)
  | Constructor of { implicit : bool; member : string option; fields : bool; associated : Ty.t option }
  | Subscript
  (* An associated constant `Type.member` (types.md §3.4), as a requirement
     of one reads it (generics.md §3.11): no parameters, and its type as
     the result. [associated] is the type it is declared on. Only
     requirement matching sees one; no call finds it. *)
  | Associated_constant of { member : string; associated : Ty.t }
  (* `alias K.Member = Right;`, seen only by requirement matching: [ret] is
     the exact type, or [Ty.Error] when [satisfying] names a kind. *)
  | Associated_alias of { member : string; associated : Ty.t; satisfying : Ty.kind_expr option }

type param = {
  name : string;
  ty : Ty.t;
  (* The wildcarded form of [ty] that inference reads (Ty.wildcard): a type
     parameter stays where it is marked (`x T Type`) and is a wildcard where
     it is bare (`y T`). An
     argument at a marked occurrence fixes the parameter and is never
     converted; one at a bare occurrence converts to the type fixed
     elsewhere (generics.md §5.2, types.md §4.2). *)
  pattern : Ty.t;
  (* For an explicit `T Type` or `n @concepts$Int` value parameter: the generic
     parameter the argument binds (generics.md §5.3). The argument is then a
     type or a number rather than a value of [ty]. *)
  binds : Ty.param option;
  (* A field-constructor entry with an initializer, which a call may omit
     (types.md §3.3). *)
  has_default : bool;
}

type t = {
  owner : owner;
  (* The verb's name as a diagnostic writes it: `first`, `+`, `Span.point`,
     `@primitives$I64`. *)
  name : string;
  home : home;
  kind : kind;
  (* Every type and number parameter the signature introduces, inline or as
     an explicit value parameter. *)
  generics : Ty.param list;
  (* The subject comes first for a method and a subscript, as functions.md
     §2.6 desugars it. *)
  params : param list;
  ret : Ty.t;
  abort : Ty.t option;
  is_mut : bool;
}

(* A parameter whose type marks the type parameters in [marked], and
   whose every other type parameter is a bare occurrence, a wildcard in
   [pattern]. A verb's declared parameters and an intrinsic's are both
   built here, from the introductions each writes and from
   [Intrinsics.mark_params]. *)
let marking ?binds ?(has_default = false) ~(marked : Ty.param list) name ty =
  let bare =
    List.filter
      (fun (q : Ty.param) -> q.Ty.kind = Ty.Type_kind && not (List.exists (fun (m : Ty.param) -> m.Ty.id = q.Ty.id) marked))
      (Ty.free_params ty)
  in
  { name; ty; pattern = Ty.wildcard bare ty; binds; has_default }

(* A parameter whose every occurrence of a type parameter is marked, as a
   variant case's payload and a function value's parameter are. *)
let param ?binds ?(has_default = false) name ty = { name; ty; pattern = ty; binds; has_default }

(* Whether [p]'s type marks a type parameter, so that its argument fixes one
   and is never a coercion site. *)
let marks (p : param) =
  List.exists (fun (q : Ty.param) -> q.Ty.kind = Ty.Type_kind) (Ty.free_params p.pattern)

let home_to_string = function Package p -> p | Namespace n -> "@" ^ n

let is_method s = match s.kind with Method | Subscript -> true | _ -> false

(* Whether the verb is a method of a subject of any type, `f(this T Type)`,
   which belongs to no single type (functions.md §6.1). *)
(* Default: only a type parameter first parameter makes a verb apply to any subject; any other type,
   a new one included, does not. *)
let takes_any_subject s = match s.params with { ty = Ty.Param _; _ } :: _ -> true | _ -> false

(* The type a constructor or an associated function belongs to: the type it is
   named after, which only an associated function that writes a return type
   does not return (types.md §3.4). *)
let belongs_to s =
  match s.kind with
  | Constructor { associated = Some t; _ } -> t
  (* Default: every other constructor builds the type it is named after. *)
  | _ -> s.ret

let is_implicit s =
  match s.kind with Constructor { implicit; _ } -> implicit | _ -> false

(* An explicit type or number parameter as its declaration writes it: its
   mark, its name and the kind of it, `&T #Type` (generics.md §3.10). *)
let explicit_text (p : param) (b : Ty.param) =
  match b.Ty.kind with
  | Ty.Number_kind -> p.name ^ " @concepts$Int"
  | Ty.Type_kind ->
      let mark =
        match p.ty with
        | Ty.Reference _ -> "&"
        | Ty.Roaming _ -> "^"
        (* Default: a plain parameter, a new type included, writes no mark. *)
        | _ -> ""
      in
      mark ^ p.name ^ " " ^ Ty.kind_to_string b.Ty.of_kind

let to_string s =
  let param (p : param) =
    match p.binds with
    | Some b -> explicit_text p b
    | None ->
        let this_ = if is_method s && p.name = "this" then "this " else "" in
        this_ ^ Ty.to_string p.ty
  in
  let list ps = String.concat ", " (List.map param ps) in
  let mut_ = if s.is_mut then " mut" else "" in
  match (s.kind, s.params) with
  (* A constructor's name is its return type, and a subscript writes no
     return type (functions.md §2.9): each is printed the way it is
     declared. *)
  | Constructor { implicit; fields; _ }, ps ->
      (if implicit then "implicit " else "")
      ^ s.name
      ^
      if fields then
        "{"
        ^ String.concat "; "
            (List.map
               (fun (p : param) ->
                 p.name ^ " " ^ param p ^ if p.has_default then " = ..." else "")
               ps)
        ^ "}"
      else "(" ^ list ps ^ ")"
  (* An associated constant is printed in its requirement's form. *)
  | Associated_constant { member; associated }, _ -> Ty.to_string associated ^ "." ^ member ^ " " ^ Ty.to_string s.ret
  | Associated_alias { member; associated; satisfying }, _ ->
      "alias " ^ Ty.to_string associated ^ "." ^ member ^ " = "
      ^ (match satisfying with Some k -> Ty.kind_to_string k | None -> Ty.to_string s.ret)
  | Subscript, this_ :: ps ->
      "(" ^ param this_ ^ ")[" ^ list ps ^ "]"
      (* Default: only the error type is left out of a subscript's spelling; any other type, a new
         one included, is shown. *)
      ^ (match s.ret with Ty.Error -> "" | t -> " => " ^ Ty.to_string t)
  | _, ps -> Ty.ret_to_string s.ret s.abort ^ " " ^ s.name ^ "(" ^ list ps ^ ")" ^ mut_

(* The type parameters a block parameter's type argument names. A binder
   receives its value as a parameter of that type receives its argument
   (control-flow.md §2.5), and holds the reference an `&` value is, so an
   `&` argument at such a parameter's own marked occurrence fixes it to
   that `&` type, its own type (generics.md §5.2): `run` given an `&T`
   runs its block with `&T`, and a block that receives `&T` is not one
   that borrows `T`. *)
let block_params (s : t) =
  List.concat_map
    (fun (p : param) ->
      match Ty.strip_mode p.ty with
      | Ty.Concept (Ty.Block t) -> List.map (fun (q : Ty.param) -> q.id) (Ty.free_params t)
      | Ty.Concept (Ty.Integer_lit | Ty.Decimal_lit | Ty.Text_lit | Ty.Array_lit _ | Ty.Mixed_lit _ | Ty.Map_lit _ | Ty.Mixed_map_lit _ | Ty.Block_arg | Ty.Type_value)
      | Ty.Named _ | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error ->
          [])
    s.params
