(* The declared types of a build and their classification (docs/design/
   semantics.md §4). Pass 3 fills the table ([info], by type identifier)
   and calls [freeze] once every definition is set; the checker's later
   passes and lowering then read the same [t] (the typed program carries it,
   [Nodes.Program.types]), so a type is classified once, here, for both.

   [Types] answers two questions about a type:

   - What a value of a type holds: [members] lists the types a value of a
     type holds directly, each tagged with how it holds it ([held]), and
     [find_map], [exists] and [reached] walk those members with one
     stopping rule and one budget. Each walk states which members it
     follows with its [follow] filter, where it is called.
   - A type's classification: a reference type or a value type
     ([is_reference]), a storage primitive: a string, a list, an array or
     a worker pool ([is_text], [element], [array_of]...),
     a capability, and whether a member is boxed in its holder ([boxed]),
     a variant is pooled, or a struct is laid out as its one member
     ([collapsed]).

   Lowering's [Type_layout] turns these answers into sizes, offsets and
   owned-block positions, and decides nothing about a type itself. *)

(* ---------------------------------------------------------------------- *)
(* The table                                                              *)
(* ---------------------------------------------------------------------- *)

(* A declared type's right-hand side, with its own parameters free. *)
type definition =
  | Struct of (string * Ty.t) list
  | Variant of (string * Ty.t) list
  | Enum of string list
  | Distinct of Ty.t
  (* A foreign handle (ffi.md §4.1). *)
  | Handle of Handle.t

(* A `type` declaration, as pass 3 resolves it. [decl] is the checker's
   declaration ([Env.decl]), which nothing here reads. [definition] is
   [None] until pass 3 defines the type, and [reference] is the axis a mould
   writes (`#` or not) and [None] for a distinct type, which is a reference
   type when the type it stands for is one. *)
type 'decl info = {
  tid : Ty.type_id;
  decl : 'decl;
  params : Ty.param list;
  mutable definition : definition option;
  mutable reference : bool option;
}

(* The part of an [info] the questions below read. *)
type declared = { params : Ty.param list; definition : definition option; reference : bool option }

type t = {
  find : Ty.type_id -> declared option;
  (* How often one declaration may grow along a walk's path
     ([growth_limit]): [count_growth] counts it from the table, and
     [freeze] keeps the count once every type is defined. *)
  count_growth : unit -> int;
  mutable growth : int option;
  (* Set by [freeze], once pass 3 has defined every type: from then on no
     answer changes, so each is kept. *)
  mutable frozen : bool;
  references : (Ty.t, bool) Hashtbl.t;
  boxes : (Ty.t * Ty.t, bool) Hashtbl.t;
}

(* The table over pass 3's [infos], which pass 3 is filling. *)
let create (infos : (Ty.type_id, 'decl info) Hashtbl.t) =
  let find tid =
    Option.map
      (fun (i : 'decl info) -> { params = i.params; definition = i.definition; reference = i.reference })
      (Hashtbl.find_opt infos tid)
  in
  (* Pass 3 lets a declaration reappear with larger arguments only where a
     member passes it an argument that names no parameter (generics.md
     §2.4), and each such member can add one growth to a path, so a path
     over a checked table grows no declaration more often than the table has
     members. *)
  let count_growth () =
      (Hashtbl.fold
         (fun _ (i : 'decl info) n ->
           n
           +
           match i.definition with
           | Some (Struct ms | Variant ms) -> List.length ms
           | Some (Distinct _) -> 1
           | Some (Enum _ | Handle _) | None -> 0)
         infos Ty.Growth.limit)
  in
  { find; count_growth; growth = None; frozen = false; references = Hashtbl.create 64; boxes = Hashtbl.create 64 }

let freeze t =
  t.frozen <- true;
  t.growth <- Some (t.count_growth ())

(* The most often one declaration may grow along a path of members in a
   checked program (Ty.Growth): one growth for each member of the table,
   and at least [Ty.Growth.limit]. A path that grows more shows that pass 3
   missed a type whose members lead to ever new types. Pass 3 may ask
   before every type is defined, so the count is taken afresh until
   [freeze]. *)
let growth_limit t = match t.growth with Some g -> g | None -> t.count_growth ()

(* [Ty.Growth.step] bounded by [growth_limit]. The bound is never below
   [Ty.Growth.limit], so a path that has not grown past that limit needs no
   count, and pass 3 counts the table only for a path that has. *)
let grow t growth ty =
  match Ty.Growth.step growth ty with
  | Some _ as stepped -> stepped
  | None -> Ty.Growth.step ~limit:(growth_limit t) growth ty
let declared t tid = t.find tid

(* An answer kept once the table is frozen. *)
let memo t table key compute =
  if not t.frozen then compute ()
  else
    match Hashtbl.find_opt table key with
    | Some v -> v
    | None ->
        let v = compute () in
        Hashtbl.replace table key v;
        v

(* A declared type's definition, with its parameters replaced by the
   arguments [ty] gives them. *)
let definition t (ty : Ty.t) =
  match ty with
  | Ty.Named (tid, args) -> (
      match t.find tid with
      | Some { params; definition = Some d; _ } -> (
          let sub = Ty.instantiate params args in
          let members = List.map (fun (n, m) -> (n, sub m)) in
          match d with
          | Struct ms -> Some (Struct (members ms))
          | Variant cs -> Some (Variant (members cs))
          | Distinct u -> Some (Distinct (sub u))
          | Enum _ | Handle _ -> Some d)
      | _ -> None)
  | Ty.Intrinsic _ | Ty.Reference _ | Ty.Roaming _ | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error ->
      None

(* One step along a chain of distinct types, from [ty] to the type its
   right-hand side instantiates: [None] where the chain ends, at a type that
   is no distinct type or at one that leads back to itself. One declaration
   may appear on a chain several times, as `Wrap<Wrap<Pair>>` does, so the
   chain ends where an instantiated type repeats, or where a declaration
   reappears with ever larger arguments past [Ty.Growth]'s limit. Pass 3
   reports both kinds of chain that never ends. *)
let distinct_step t (seen, growth) ty =
  match (ty, definition t ty) with
  | Ty.Named _, Some (Distinct u) when not (List.exists (Ty.same ty) seen) ->
      Option.map (fun growth -> ((ty :: seen, growth), u)) (grow t growth ty)
  | _ -> None

let distinct_start = ([], Ty.Growth.start)

(* The type a distinct type stands for, through every distinct type in
   turn: [ty] with each distinct type it names replaced by its instantiated
   right-hand side, as a distinct type's members and cases are read through
   it (types.md §5.1). *)
let underlying t (ty : Ty.t) =
  let rec go chain ty = match distinct_step t chain ty with Some (chain, u) -> go chain u | None -> ty in
  go distinct_start ty

(* ---------------------------------------------------------------------- *)
(* Reference types and values                                             *)
(* ---------------------------------------------------------------------- *)

(* A reference type, whose instances are owned (memory.md §2.1): a `#`
   mould, a distinct type of a reference type, or an intrinsic type that
   the intrinsics table marks as one, such as `ListRef`, a worker pool or the
   console's type; and an `&` or a `^` over any type, which is a reference or
   an owner. *)
let is_reference t (ty : Ty.t) =
  let rec go chain (ty : Ty.t) =
    match ty with
    | Ty.Named (tid, _) -> (
        match t.find tid with
        | None -> false
        | Some { reference = Some r; _ } -> r
        | Some { reference = None; _ } -> (
            match distinct_step t chain ty with Some (chain, u) -> go chain u | None -> false))
    | Ty.Intrinsic { namespace; name; _ } -> (
        match Intrinsics.find_type namespace name with Some i -> i.Intrinsics.reference | None -> false)
    | Ty.Reference _ -> true
    | Ty.Roaming ty -> go chain ty
    | Ty.Concept _ | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> false
  in
  memo t t.references ty (fun () -> go distinct_start ty)

(* A value type, which `&` cannot mark (memory.md §2.4): a type that is
   known, and no reference type. A type parameter, a mode and a concept are
   none of these. *)
let is_value t (ty : Ty.t) =
  match ty with
  | Ty.Param _ | Ty.Veiled _ | Ty.Error | Ty.Concept _ | Ty.Reference _ | Ty.Roaming _ -> false
  | Ty.Named _ | Ty.Intrinsic _ | Ty.Verb _ -> not (is_reference t ty)

(* Whether a value slot of type [ty] holds a reference: an `&`, or a
   reference type's instance. A type parameter is checked where it is
   filled, and a roaming owner is never stored. *)
let holds_reference t (ty : Ty.t) =
  match ty with
  | Ty.Reference _ -> true
  | Ty.Param _ | Ty.Error | Ty.Roaming _ -> false
  | Ty.Named _ | Ty.Intrinsic _ | Ty.Concept _ | Ty.Verb _ | Ty.Veiled _ -> is_reference t ty

(* Whether [ty] is a capability (effects.md §2.2): a foreign handle type
   with no free function (ffi.md §4.1), or the program's console, runtime or
   filesystem. *)
let is_capability t (ty : Ty.t) =
  match Ty.strip_mode ty with
  | Ty.Named (tid, _) -> (
      match t.find tid with Some { definition = Some (Handle h); _ } -> h.Handle.free = None | _ -> false)
  | Ty.Intrinsic { namespace = "runtime"; name = "Console" | "Runtime"; _ } -> true
  | Ty.Intrinsic { namespace = "filesystem"; name = "Filesystem"; _ } -> true
  | _ -> false

(* ---------------------------------------------------------------------- *)
(* Storage primitives                                                     *)
(* ---------------------------------------------------------------------- *)

(* `@primitives$String`, a value type whose value is a handle. *)
let is_text = function
  | Ty.Intrinsic { namespace = "primitives"; name = "String"; args = [] } -> true
  | _ -> false

(* `@primitives$U8`, `I32`, `I64`, `F32` or `F64`, under any mode. *)
let scalar ty =
  match Ty.strip_mode ty with
  | Ty.Intrinsic { namespace = "primitives"; name; args = [] } -> List.mem name ("U8" :: Intrinsics.scalars)
  | _ -> false

(* The element type of `@primitives$List<T>` or `@primitives$ListRef<T>`, a
   value and a reference type that are each a handle, and of a byte set,
   which is laid out as a list of bytes that the runtime fills (types.md
   §2.12). *)
let element = function
  | Ty.Intrinsic { namespace = "primitives"; name = "List" | "ListRef"; args = [ Ty.Type e ] } -> Some e
  | Ty.Intrinsic { namespace = "primitives"; name = "ByteSet"; args = [] } -> Some (Intrinsics.prim "U8")
  | _ -> None

let is_list ty = Option.is_some (element ty)

let is_list_ref = function
  | Ty.Intrinsic { namespace = "primitives"; name = "ListRef"; _ } -> true
  | _ -> false

(* `@primitives$Array<T, n>`, a value type, and `@primitives$ArrayRef<T, n>`,
   a reference type with the same layout (generics.md §8.4): the element
   type and length. *)
let array_of = function
  | Ty.Intrinsic
      { namespace = "primitives"; name = "Array" | "ArrayRef"; args = [ Ty.Type e; Ty.Number (Ty.Known n) ] } ->
      Some (e, n)
  | _ -> None

let is_array_ref = function
  | Ty.Intrinsic { namespace = "primitives"; name = "ArrayRef"; _ } -> true
  | _ -> false

(* `@primitives$WorkerPool<T, S, E>` (concurrency.md §6.1), and its element,
   state and event types. *)
let is_pool = function
  | Ty.Intrinsic { namespace = "primitives"; name = "WorkerPool"; _ } -> true
  | _ -> false

let pool_args = function
  | Ty.Intrinsic { namespace = "primitives"; name = "WorkerPool"; args = [ Ty.Type t; Ty.Type s; Ty.Type e ] } ->
      Some (t, s, e)
  | _ -> None

(* `@runtime$Console`, `@runtime$Runtime` and `@filesystem$Filesystem`,
   the types of the program's console, runtime and filesystem (effects.md
   §6.6, §6.7), whose only instances are `@program$`'s. *)
let is_runtime = function
  | Ty.Intrinsic { namespace = "runtime"; name = "Console" | "Runtime"; _ } -> true
  | Ty.Intrinsic { namespace = "filesystem"; name = "Filesystem"; _ } -> true
  | _ -> false

(* ---------------------------------------------------------------------- *)
(* Members                                                                *)
(* ---------------------------------------------------------------------- *)

type container = List | List_ref | Array | Array_ref

(* How a value holds one of its members. *)
type held =
  (* A struct's field and a variant case's payload, by name. *)
  | Field of string
  | Case of string
  (* The type a distinct type stands for. *)
  | Wrapped
  (* A container's elements: a list's are in the block its handle names,
     an array's inline. *)
  | Element of container
  (* A worker pool's element, state and event types (concurrency.md §6.1). *)
  | Pool_element
  | Pool_state
  | Pool_events
  (* A type argument of another intrinsic type; [Intrinsics.types] gives
     none but the containers and the worker pool type parameters, so only
     a misapplied intrinsic has these. *)
  | Argument
  (* A named type's type arguments. A value holds one only where a member
     uses it, which that member already lists, so only a walk that counts a
     type's arguments as conservatively held follows these. *)
  | Type_argument
  (* The owner an `&` names, which the reference does not hold: it holds
     the owner's address (memory.md §2.4). *)
  | Referent
  (* The type a `^` owner holds. *)
  | Owned
  (* A literal concept's entry types, and the type each run of a block
     receives. A concept type is never storage (syntax.md §2.8), so only a
     walk that starts at a parameter's type meets these. *)
  | Entry
  | Block_value

(* [ty] is the member's type with the holder's arguments in place;
   [written] is the type the holder's declaration writes for it, with the
   holder's parameters free, and [ty] itself for every other member. *)
type member = { held : held; ty : Ty.t; written : Ty.t }

(* The members a value of [ty] holds directly, in declaration order. A
   reference member is listed like any other: a field of type `&X` is a
   [Field] whose type is `&X`, whose own member is the [Referent] `X`. A
   function value captures nothing, so it holds nothing; an enum's case
   carries no payload, and a foreign handle's object is C's. Whether a
   member is boxed is not a tag: [boxed] computes it from these edges. *)
let members t (ty : Ty.t) =
  let plain held ty = { held; ty; written = ty } in
  match ty with
  | Ty.Named (tid, args) -> (
      match t.find tid with
      | Some { params; definition = Some d; _ } -> (
          let sub = Ty.instantiate params args in
          let named held (n, m) = { held = held n; ty = sub m; written = m } in
          List.map (plain Type_argument) (Ty.children ty)
          @
          match d with
          | Struct fs -> List.map (named (fun n -> Field n)) fs
          | Variant cs -> List.map (named (fun n -> Case n)) cs
          | Distinct u -> [ { held = Wrapped; ty = sub u; written = u } ]
          | Enum _ | Handle _ -> [])
      | _ -> List.map (plain Type_argument) (Ty.children ty))
  | Ty.Intrinsic { namespace = "primitives"; name = "List"; args = [ Ty.Type e ] } -> [ plain (Element List) e ]
  | Ty.Intrinsic { namespace = "primitives"; name = "ListRef"; args = [ Ty.Type e ] } -> [ plain (Element List_ref) e ]
  | Ty.Intrinsic { namespace = "primitives"; name = "Array"; args = [ Ty.Type e; _ ] } -> [ plain (Element Array) e ]
  | Ty.Intrinsic { namespace = "primitives"; name = "ArrayRef"; args = [ Ty.Type e; _ ] } ->
      [ plain (Element Array_ref) e ]
  | Ty.Intrinsic { namespace = "primitives"; name = "WorkerPool"; args = [ Ty.Type el; Ty.Type st; Ty.Type ev ] } ->
      [ plain Pool_element el; plain Pool_state st; plain Pool_events ev ]
  | Ty.Intrinsic _ -> List.map (plain Argument) (Ty.children ty)
  | Ty.Reference x -> [ plain Referent x ]
  | Ty.Roaming x -> [ plain Owned x ]
  | Ty.Concept (Ty.Block _) -> List.map (plain Block_value) (Ty.children ty)
  | Ty.Concept
      (Ty.Integer_lit | Ty.Decimal_lit | Ty.Text_lit | Ty.Array_lit _ | Ty.Mixed_lit _ | Ty.Map_lit _ | Ty.Block_arg | Ty.Type_value)
    ->
      List.map (plain Entry) (Ty.children ty)
  | Ty.Verb _ | Ty.Param _ | Ty.Veiled _ | Ty.Error -> []

(* Every member but a concept type's: a concept type is never storage
   (syntax.md §2.8), so a literal's entries and a block's value are no part
   of a value. *)
let stored _ (m : member) =
  match m.held with
  | Entry | Block_value | Type_argument -> false
  | Field _ | Case _ | Wrapped | Element _ | Pool_element | Pool_state | Pool_events | Argument | Referent | Owned -> true

(* The owning members: those a value holds, inline or in a block it owns.
   A reference holds an address, not the owner it names, an array of no
   elements holds nothing, and the other tags are no storage of the
   value. *)
let owning parent (m : member) =
  match m.held with
  | Field _ | Case _ | Wrapped | Element (List | List_ref) -> not (Ty.is_ref m.ty)
  | Element (Array | Array_ref) -> (
      (not (Ty.is_ref m.ty)) && match array_of parent with Some (_, 0) -> false | Some _ | None -> true)
  | Pool_element | Pool_state | Pool_events | Argument | Type_argument | Referent | Owned | Entry | Block_value ->
      false

(* The members laid out in the holder's own bytes (docs/design/lowering.md
   L5): its fields and payloads, the type a distinct type wraps, and a fixed
   array's elements. A reference holds an address, a list's elements are in
   its block, and an array of no elements holds nothing, so no cycle of
   layouts passes through any of these. *)
let inline parent (m : member) =
  match m.held with
  | Field _ | Case _ -> not (Ty.is_ref m.ty)
  | Wrapped -> true
  | Element (Array | Array_ref) -> (
      (not (Ty.is_ref m.ty)) && match array_of parent with Some (_, n) -> n > 0 | None -> false)
  | Element (List | List_ref) | Pool_element | Pool_state | Pool_events | Argument | Type_argument | Referent | Owned
  | Entry | Block_value ->
      false

(* ---------------------------------------------------------------------- *)
(* The traversal                                                          *)
(* ---------------------------------------------------------------------- *)

(* How many types one walk expands at most. *)
let budget = 1_000_000

(* A walk down the members of [root] that [follow] admits, depth first,
   each type's members in declaration order. [visit] sees every type the
   walk arrives at, with the path from [root] to it (each holder with the
   member it was left by), and the walk stops at the first [Some].

   The stopping rule: the members of each type are expanded once, however
   many paths arrive at it, so a type that holds itself ends there. That
   rule alone ends every walk over a checked program: pass 3 gives a member
   that would hold ever larger instances of its type, as `N<T>` holding an
   `N<Box<T>>`, the type [Ty.Error] (generics.md §2.4), so a type has
   finitely many instances among its members. A walk never answers [None]
   for a search it did not finish: it stops with an internal error on a
   path on which one declaration grows past [growth_limit], which shows that
   pass 3 missed such a member, and after [budget] types, which a checked
   program's graph of instances, legal but very wide, can also reach. *)
let find_map t ~follow visit root =
  let seen = Hashtbl.create 16 in
  let left = ref budget in
  let rec go path growth ty =
    match visit ~path ty with
    | Some _ as found -> found
    | None when Hashtbl.mem seen ty -> None
    | None -> (
        if !left <= 0 then
          Diagnostic.bug (Printf.sprintf "the members of `%s` lead to more than %d types" (Ty.to_string root) budget);
        match grow t growth ty with
        | None -> Diagnostic.bug (Printf.sprintf "the members of `%s` grow without end" (Ty.to_string ty))
        | Some growth ->
            Hashtbl.replace seen ty ();
            decr left;
            List.find_map
              (fun m -> if follow ty m then go ((ty, m) :: path) growth m.ty else None)
              (members t ty))
  in
  go [] Ty.Growth.start root

(* Whether the walk arrives at a type [p] holds of. *)
let exists t ~follow p root =
  Option.is_some (find_map t ~follow (fun ~path:_ ty -> if p ty then Some () else None) root)

(* Every type the walk arrives at, [root] first, each once. *)
let reached t ~follow root =
  let seen = Hashtbl.create 16 and out = ref [] in
  ignore
    (find_map t ~follow
       (fun ~path:_ ty ->
         if not (Hashtbl.mem seen ty) then begin
           Hashtbl.replace seen ty ();
           out := ty :: !out
         end;
         None)
       root);
  List.rev !out

(* ---------------------------------------------------------------------- *)
(* Boxing, pooling and collapsing (adt.md §4, docs/design/lowering.md L5)  *)
(* ---------------------------------------------------------------------- *)

(* Whether [member]'s type leads back to [holder] along the members [follow]
   admits, by default those laid out inline: then no finite inline layout
   exists for it. *)
let leads_back t ?(follow = inline) holder member =
  exists t ~follow (fun ty -> (not (Ty.is_ref ty)) && Ty.same ty holder) member

(* Experimental (docs/experiments/goose-comparison): unless ZANE_ONE_BOX=0
   in the environment, a cycle is broken by one box, not one per member on it.
   A variant's payload that leads back to it is boxed as before; a struct's
   member is boxed only when it leads back without passing through such a
   payload, since that payload's box already breaks the cycle. *)
let one_box () = Sys.getenv_opt "ZANE_ONE_BOX" <> Some "0" && Sys.getenv_opt "ZANE_POOLED_VARIANTS" <> Some "1"

(* The members a struct's member leads through on its way back to the
   struct under [one_box]: the inline members, except a variant's payloads
   that are already boxed for leading back to that variant. *)
let unboxed t parent (m : member) =
  inline parent m && match m.held with Case _ -> not (leads_back t parent m.ty) | _ -> true

(* adt.md §4: a member is boxed when its type leads back to the type that
   holds it along inline members, since no finite inline layout exists for
   it. A boxed member is a pointer to its payload's block. Each answer is
   kept, so a long chain of types is walked once per member. *)
let boxed t holder member =
  let holder = underlying t holder in
  memo t t.boxes (holder, member) (fun () ->
      match definition t holder with
      | Some (Struct _) when one_box () -> leads_back t ~follow:(unboxed t) holder member
      | _ -> leads_back t holder member)

(* Experimental (docs/experiments/goose-comparison): with
   ZANE_POOLED_VARIANTS=1 in the environment, a variant whose payload leads
   back to it is pooled (docs/design/lowering.md L5). *)
let pooling = Sys.getenv_opt "ZANE_POOLED_VARIANTS" = Some "1"

let unroamed = function Ty.Roaming ty -> ty | ty -> ty

let pooled t ty =
  pooling
  &&
  let ty = underlying t (unroamed ty) in
  match definition t ty with
  | Some (Variant cs) -> List.exists (fun (_, c) -> boxed t ty c) cs
  | _ -> false

(* A struct that is a pooled variant's payload, inline in its node: a struct
   with a member of a pooled variant that leads back to the struct. *)
let cycle_struct t ty =
  pooling
  &&
  let ty = underlying t (unroamed ty) in
  match definition t ty with
  | Some (Struct ms) -> List.exists (fun (_, m) -> pooled t m && boxed t ty m) ms
  | _ -> false

(* A value struct with one member that is not boxed is laid out as that
   member (L5), so reading or storing the member is reading or storing the
   struct. *)
let collapsed t ty =
  let ty = underlying t ty in
  match definition t ty with
  | Some (Struct [ (_, m) ]) -> (not (is_reference t ty)) && not (boxed t ty m)
  | _ -> false
