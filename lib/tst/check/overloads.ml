(* Overload resolution (functions.md §5): an argument as the call site wrote
   it, the candidates the argument may reach through implicit constructors,
   and the three phases that pick one candidate. *)

open Env
module T = Nodes
module S = Signature

open Context
open Instances

(* An argument while its call resolves: a typed value, or a block argument
   whose typing waits for the callee ([defer_block]), named by its id in
   [Env.pending_blocks]. Only [finish_blocks] turns one into a
   [T.Arg.t], so a call's arguments reach the tree with every block typed. *)
module Pending = struct
  type t = Value of T.Expr.t | Deferred_block of int
end

(* An argument as the call site wrote it, already typed. Whether it is a
   subject is a property of the parameter it lands at (Call.is_subject), not
   of the argument. *)
type actual = { arg : Pending.t; aty : Ty.t; aspan : Span.t }

(* The actual of a typed value. *)
let value_actual (e : T.Expr.t) = { arg = Pending.Value e; aty = e.T.Expr.ty; aspan = e.T.Expr.span }

type phase = Direct | Generic | Implicit

(* A candidate that takes the call's arguments: ['arg] is [Pending.t] while
   overloads are tried, and [T.Arg.t] once the call has resolved
   ([outcome]). *)
type 'arg resolved = {
  sig_ : S.t;
  subst : Ty.subst;
  (* Aligned with the signature's parameters; [None] where a field
     constructor's entry was omitted and its default applies. *)
  converted : 'arg option list;
  (* Problems at one argument of a candidate that otherwise resolves: an
     ambiguous implicit constructor (types.md §4.2, step 4). *)
  site_errors : (Span.t * string) list;
}

type candidate = Pending.t resolved
type outcome = T.Arg.t resolved

let arg_expr = function Pending.Value e -> Some e | Pending.Deferred_block _ -> None

(* The implicit constructors that take a [src] to a [dst]: those declared in
   the home package of either type, which is the only place an implicit
   constructor may be declared (types.md §4.5), so no import is involved. *)
let implicit_constructors env ~src ~dst =
  let dst = Ty.strip_mode dst in
  (* [s] with the bindings that take [src] to [dst], when [s] has one
     parameter and those bindings fix every one of its generics. *)
  let converts (s : S.t) =
    let ( let* ) = Option.bind in
    match s.params with
    | [ p ] ->
        let open_ = s.generics in
        let* subst = Ty.unify ~open_ [] (Ty.strip_mode p.ty) (Ty.strip_mode src) in
        let* subst = Ty.unify ~open_ subst s.ret dst in
        if List.for_all (fun (q : Ty.param) -> List.mem_assoc q.id subst) open_ then Some (s, subst)
        else None
    | _ -> None
  in
  match Verb_signatures.type_key dst with
  | None -> []
  | Some key ->
      let homes = List.filter_map Verb_signatures.home [ src; dst ] in
      Verbs.constructors (Env.verbs env) key
      |> List.filter (fun (s : S.t) -> S.is_implicit s && List.mem s.home homes)
      |> List.filter_map converts

(* Building the node requests no instances: a candidate being tried may still
   be dropped, and only the candidate that resolution picks requests
   instances ([request_coercions]). *)
let coerce_value (e : T.Expr.t) (s, subst) =
  mk (T.Expr.Coerce { ctor = verb_ref s subst; value = e }) (Ty.subst subst s.S.ret) e.T.Expr.span

(* How a map literal whose keys are of type [k] is grouped (generics.md
   §8.7): by `K`'s own `==`, when [k] is a declared type that satisfies
   `Equal`, through `(left K, right K) => @primitives$Bool`, whose body
   applies that operator and converts its result as an instance of a body
   over `Equal` does (generics.md §3.3). Any other key type groups nothing:
   no reader takes a literal of it. *)
let grouping env span (k : Ty.t) =
  let k = Ty.strip_mode k in
  let homes = Option.to_list (Verb_signatures.home k) in
  let applies (s : S.t) =
    match s.S.params with
    | [ l; r ] when List.mem s.S.home homes ->
        let unify subst t = Option.bind subst (fun subst -> Ty.unify ~open_:s.S.generics subst (Ty.strip_mode t) k) in
        Option.map (fun subst -> (s, subst)) (unify (unify (Some []) l.S.ty) r.S.ty)
    (* Default: an operator of another arity or package applies to no key. *)
    | _ -> None
  in
  let lambda left right equal =
    let body = { T.Block.binder = None; stats = [ { T.Stat.node = T.Stat.Return equal; span } ]; span } in
    let v = { Ty.this_ = None; params = [ k; k ]; ret = Ty.bool_primitive; abort = None; is_mut = false } in
    T.Expr.By (mk (T.Expr.Lambda { params = [ left; right ]; body }) (Ty.Verb v) span)
  in
  match k with
  (* Literal keys, by the compiler's own `==` over their concept type. *)
  | Ty.Concept c when List.mem_assoc c Intrinsics.equal_signatures ->
      let s = List.assoc c Intrinsics.equal_signatures in
      let left = fresh_local env "left" k span and right = fresh_local env "right" k span in
      let read (l : T.Local.t) = T.Arg.Value (mk (T.Expr.Var (T.Name_ref.Local l)) k span) in
      lambda left right
        (mk (T.Expr.Call { callee = verb_ref s []; args = [ read left; read right ]; handler = None }) Ty.bool_primitive span)
  | Ty.Named _ when Type_decls.satisfies env k Ty.equal_kind -> (
      (* The `==` an ordinary `a == b` over two keys selects: a direct
         operator before a generic one, whose inferred types satisfy the
         kinds of its parameters ([resolve]). *)
      let viable ((s : S.t), subst) =
        List.for_all
          (fun (q : Ty.param) ->
            match List.assoc_opt q.Ty.id subst with
            | Some (Ty.Type t) -> Type_decls.satisfies env t q.Ty.of_kind
            (* Default: a number parameter, or one the operands leave unbound, has no kind to check. *)
            | _ -> true)
          s.S.generics
      in
      let found = List.filter viable (List.filter_map applies (Verbs.operators (Env.verbs env) N.Operator.Eq)) in
      let direct, generic = List.partition (fun ((s : S.t), _) -> s.S.generics = []) found in
      match if direct <> [] then direct else generic with
      | [ (s, subst) ] ->
          ignore (request env s subst span);
          let left = fresh_local env "left" k span and right = fresh_local env "right" k span in
          let read (l : T.Local.t) = mk (T.Expr.Var (T.Name_ref.Local l)) k span in
          let op =
            mk
              (T.Expr.Op
                 { op = N.Operator.Eq; impl = verb_ref s subst; left = read left; right = read right; swapped = false; handler = None })
              (Ty.subst subst s.S.ret) span
          in
          let equal =
            if Ty.same op.T.Expr.ty Ty.bool_primitive then op
            else
              match implicit_constructors env ~src:op.T.Expr.ty ~dst:Ty.bool_primitive with
              | [ ((c, csubst) as found) ] ->
                  ignore (request env c csubst span);
                  coerce_value op found
              (* Default: `Equal`'s requirement holds a result that converts by exactly one
                 constructor (Requirements). *)
              | _ -> op
          in
          lambda left right equal
      (* Default: a type that satisfies `Equal` declares an `==` over two of its values that
         an ordinary comparison selects; two in one phase make that comparison ambiguous. *)
      | _ -> T.Expr.Ungrouped)
  (* Default: a compiler-provided, other concept or veiled key satisfies no `Equal` a literal groups by. *)
  | _ -> T.Expr.Ungrouped

(* A map literal's node, grouped by the type of its keys. *)
let map_node env span entries (k : Ty.t) = Entries.map_literal entries (grouping env span k)

(* Bind an explicit `T Type` or `n @concepts$Int` parameter from its
   argument. Another argument may already have fixed it -- `n` in
   `measured(values Array[Int, n], n @concepts$Int)` -- and then the two
   must agree. *)
let bind_explicit ~(written : Ty.t) (p : Ty.param) (a : actual) subst =
  let bind arg =
    match List.assoc_opt p.id subst with
    | None -> Some ((p.id, arg) :: subst)
    | Some bound -> if Ty.arg_agrees bound arg then Some subst else None
  in
  match (p.kind, a.arg) with
  (* An explicit type parameter is filled with an object type: a plain `T`
     takes a type written bare, `^T` one written `^X` and `&T` one written
     `&X`, each filling `T` with `X` (generics.md §3.10). *)
  | Ty.Type_kind, Pending.Value { T.Expr.node = T.Expr.Type_arg t; _ } -> (
      match (written, t) with
      | Ty.Reference _, Ty.Reference x | Ty.Roaming _, Ty.Roaming x -> bind (Ty.Type x)
      (* Default: a marked parameter takes no type written with another mark or none, a new
         type included. *)
      | (Ty.Reference _ | Ty.Roaming _), _ -> None
      (* Default: a plain parameter takes no marked type, whatever the parameter's own type. *)
      | _, (Ty.Reference _ | Ty.Roaming _) -> None
      (* Default: a plain parameter takes any type written bare, a new type included. *)
      | _, t -> bind (Ty.Type t))
  | Ty.Number_kind, Pending.Value { T.Expr.node = T.Expr.Integer_lit text; _ } -> (
      match Type_decls.integer_value text with
      | Some n -> bind (Ty.Number (Ty.Known n))
      | None -> None)
  | Ty.Number_kind, Pending.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Number_param { value; _ }); _ } ->
      bind (Ty.Number value)
  | _, Pending.Value { T.Expr.ty; _ } when Ty.unknown ty -> Some subst
  (* Default: any other parameter and argument pair, a new node included, binds nothing, and
     overload resolution rejects the candidate. *)
  | _ -> None

(* Every element, when no element is missing. *)
let all_some xs =
  List.fold_right
    (fun x acc -> match (x, acc) with Some x, Some acc -> Some (x :: acc) | _ -> None)
    xs (Some [])

(* An array literal matched as `&T` elements (Ty.held_as) carries that
   element type from here on, so every analysis reads each element as stored
   into an `&T`. *)
let held_literal dst (arg : Pending.t) =
  match (Ty.strip_mode dst, arg) with
  | ( Ty.Concept (Ty.Array_lit ((Ty.Reference _ as element), _)),
      Pending.Value
        ({ T.Expr.node = T.Expr.Array_lit _; ty = Ty.Concept (Ty.Array_lit (t, n) | Ty.Mixed_lit (t, n)); _ } as e)
    )
    when not (Ty.is_ref t) ->
      Pending.Value { e with T.Expr.ty = Ty.Concept (Ty.Array_lit (element, n)) }
  (* A map literal whose values are passed as `&V` likewise (generics.md
     §8.7). *)
  | ( Ty.Concept (Ty.Map_lit (_, (Ty.Reference _ as value))),
      Pending.Value
        ({ T.Expr.node = T.Expr.Map_lit _; ty = Ty.Concept (Ty.Map_lit (k, t) | Ty.Mixed_map_lit (k, t)); _ } as e) )
    when not (Ty.is_ref t) ->
      Pending.Value { e with T.Expr.ty = Ty.Concept (Ty.Map_lit (k, value)) }
  (* Default: only an array or map literal of owners passed as `&` changes its type; any other
     argument, a new node or type included, keeps its type. *)
  | _ -> arg

(* The literal elements of an `ArrayRef` or a `ListRef` are stored, so
   each must arrive in a mode a store takes (generics.md §8.4, §8.5,
   memory.md §2.9). `ArrayRef` and `ListRef` of a literal borrow them, and
   a borrowed owner cannot be stored. `ListRef(T)` takes a type, not a
   literal. Whether a `^T` or
   `&T` element is filled with a reference type or a value type, as each
   requires, is checked as for every `^` and `&` (§3.6). *)
let stored_elements env (s : S.t) subst (slots : actual option list) =
  let element = match s.generics with e :: _ -> List.assoc_opt e.Ty.id subst | [] -> None in
  let at = match slots with Some a :: _ -> Some a.aspan | _ -> None in
  let problem =
    (* `ArrayRef` and `ListRef` of a literal: the reference containers'
       plain constructors from their elements. *)
    let reference_literal =
      match (s.owner, Ty.prim s.ret) with
      | ( S.Intrinsic { Intrinsic.lowering = Intrinsic.Construct (Intrinsic.Array_literal | Intrinsic.List_literal); _ },
          Some (((Intrinsic.Array_ref | Intrinsic.List_ref) as p), _) ) ->
          Some (snd (Intrinsic.prim_spelling p))
      | _ -> None
    in
    match (s.kind, element, reference_literal) with
    | S.Constructor { member = None; _ }, Some (Ty.Type t), Some c
      when (not (Ty.contains_error t)) && Type_decls.is_reference env t && not (Ty.is_ref t) ->
        Some
          (Printf.sprintf
             "`%s` borrows each element, and a borrowed %s cannot be stored: `%s.roaming` takes \
              owners, and `%s.refs` references them"
             c (quote (Ty.to_string t)) c c)
    | _ -> None
  in
  match (problem, at) with Some m, Some at -> [ (at, m) ] | _ -> []

(* An array literal whose elements the implicit phase may convert still
   fixes its length exactly, so a parameter `n` that only the literal's
   length binds is bound here: `Array([1, 2, 3, 10], Int)` binds `n = 4`
   before the elements convert to `Int`. *)
let literal_length ~open_ subst pattern actual =
  match (pattern, actual) with
  | Ty.Concept (Ty.Array_lit (_, n)), Ty.Concept (Ty.Array_lit (_, m)) -> (
      match Ty.unify_number ~open_ subst n m with Some subst -> subst | None -> subst)
  (* Default: only two array literals have lengths to unify; any other pair, a new type included,
     leaves the substitution as it was. *)
  | _ -> subst

(* A destination type an entry of a literal converts to: one with no
   parameter left and no passing mode. *)
let fixed_part t = Ty.strip_mode t = t && Ty.free_params t = []

(* The parts in which a literal of type [src] converts entry by entry to
   [dst]: both are array literal types of one length, or both are map
   literal types, and each entry type of [dst] is fixed. [None] otherwise. *)
let entry_parts src dst =
  let same_shape =
    match (src, dst) with
    | Ty.Concept (Ty.Array_lit (_, n)), Ty.Concept (Ty.Array_lit (_, m)) -> Ty.number_equal n m
    | Ty.Concept (Ty.Map_lit _), Ty.Concept (Ty.Map_lit _) -> true
    (* Default: only two array literals of one length or two map literals have one shape; any other
       pair, a new type included, does not, so no conversion is offered. *)
    | _ -> false
  in
  let parts = Entries.parts dst in
  if same_shape && List.for_all (fun part -> Option.fold ~none:false ~some:fixed_part (Entries.ty part dst)) parts
  then Some parts
  else None

(* The entry types of [src] and [dst] that [part] reaches. *)
let entry_types part src dst =
  match (Entries.ty part src, Entries.ty part dst) with Some s, Some d -> Some (s, d) | _ -> None

(* The conversions that take a literal of type [src] to [dst] (types.md
   §4.2): each entry of an array or map literal is a coercion site, and an
   entry that is itself a literal converts entry by entry in turn. Each
   conversion is the path to the entries it converts, their destination
   type, and the single implicit constructor that converts them. [what]
   names the entry in a message. [None] when an entry has no implicit
   constructor to its destination, or the lengths differ; more than one is
   reported as a site error and converts nothing. *)
let rec conversions env site_errors (a : actual) ~what ~src ~dst =
  let ( let* ) = Option.bind in
  let under part = List.map (fun (path, leaf, found) -> (part :: path, leaf, found)) in
  let in_part acc part =
    let* acc = acc in
    let* src, dst = entry_types part src dst in
    let* inner = conversions env site_errors a ~what:(Entries.noun part) ~src ~dst in
    Some (acc @ under part inner)
  in
  if Ty.agrees src dst then Some []
  else
    match (entry_parts src dst, dst) with
    (* Default: a literal with parts converts part by part, whatever the parameter's type. *)
    | Some parts, _ -> List.fold_left in_part (Some []) parts
    | None, Ty.Concept _ -> None
    (* Default: a value that is not a literal, against a parameter that is not a concept, a new type
       included, converts only through an implicit constructor. *)
    | None, _ -> (
        match implicit_constructors env ~src ~dst with
        | [ found ] -> Some [ ([], dst, found) ]
        | [] -> None
        | several ->
            site_errors :=
              ( a.aspan,
                Messages.ambiguous_conversion ~each:what ~src ~dst several )
              :: !site_errors;
            Some [])

(* [e], of type [src], converted to [dst]. A literal written in place has
   each entry converted, recursively; any other expression, such as a
   concept parameter that passes a literal on, is wrapped whole, in one
   [Coerce_elements] for each path of entries that converts, and lowering
   wraps the entries of the literal it names. *)
let rec convert_expr env site_errors (a : actual) ~what ~src ~dst (e : T.Expr.t) =
  let ( let* ) = Option.bind in
  let span = e.T.Expr.span in
  match (e.T.Expr.node, src, dst) with
  | _ when Ty.agrees src dst -> Some e
  | (T.Expr.Array_lit _ | T.Expr.Map_lit _), _, _ when entry_parts src dst <> None ->
      let entry part x =
        let* src, dst = entry_types part src dst in
        convert_expr env site_errors a ~what:(Entries.noun part) ~src ~dst x
      in
      let* e = Entries.map_opt entry e in
      (* A map literal is grouped again, by the type its keys convert to. *)
      let e = match Entries.ty T.Part.Keys dst with Some k -> Entries.regrouped e (grouping env span k) | None -> e in
      Some { e with T.Expr.ty = dst }
  (* Default: any other value, a new node or type included, converts only through the conversions
     [conversions] finds. *)
  | _ ->
      let* convs = conversions env site_errors a ~what ~src ~dst in
      let wrap (value : T.Expr.t) (path, leaf, ((s, subst) as found)) =
        match path with
        | [] -> coerce_value value found
        | _ ->
            let ty = Entries.replace_ty path leaf value.T.Expr.ty in
            (* Keys that convert group the literal's kept entries again,
               by the type they convert to (generics.md §8.7). *)
            let regroup =
              match List.rev path with
              | T.Part.Keys :: outer -> (
                  let reach t part = Option.bind t (Entries.ty part) in
                  let map = List.fold_left reach (Some ty) (List.rev outer) in
                  match Option.map (grouping env span) (Option.bind map (Entries.ty T.Part.Keys)) with
                  | Some (T.Expr.By by) -> Some by
                  (* Default: a key type that satisfies no `Equal` groups nothing again. No key converts to a
                     type parameter: a kind requires no `implicit` constructor (generics.md §3.8). *)
                  | Some (T.Expr.Ungrouped | T.Expr.Grouped _ | T.Expr.Again _) | None -> None)
              (* Default: a path to elements or values converts no keys. *)
              | _ -> None
            in
            mk (T.Expr.Coerce_elements { ctor = verb_ref s subst; path; value; regroup }) ty span
      in
      Some (List.fold_left wrap e convs)

(* An array or map literal converted entry by entry (types.md §4.2), when
   [dst] is an array or map concept type. *)
let convert_elements env site_errors (a : actual) (e : T.Expr.t) dst =
  match (a.aty, dst) with
  | Ty.Concept (Ty.Array_lit _ | Ty.Map_lit _), Ty.Concept (Ty.Array_lit _ | Ty.Map_lit _) ->
      Option.map (fun e -> Some (Pending.Value e)) (convert_expr env site_errors a ~what:"element" ~src:a.aty ~dst e)
  (* Default: only an array or map literal passed to an array or map literal converts element by
     element; any other pair, a new type included, does not. *)
  | _ -> None

(* [t], a parameter's type or its pattern, as an argument is held
   against it: without its passing mode, which determines only whether the
   argument is accepted (memory.md §2.9). *)
let held_pattern t = Ty.strip_mode t

(* Argument [a] as it is held against parameter [p]. Inference reads the
   object an argument names, never the way the caller holds it, so an
   `&Player` fills a bare `T` with `Player` (generics.md §3.10). *)
let held (p : S.param) (a : actual) = Ty.held_as ~dst:p.ty ~src:a.aty

(* First every argument at a marked occurrence fixes the parameter it
   marks, and an explicit `T Type` or `n @concepts$Int` argument the
   parameter it binds (generics.md §5.2, §5.3). [p.pattern] holds a
   wildcard at each bare occurrence, so an argument there fixes nothing;
   an argument at a marked occurrence is never converted (types.md
   §4.2), so a mismatch there drops the candidate. A number parameter
   is read off any argument whose type writes it. *)
let fix ~open_ subst ((p : S.param), slot) =
  match (slot, subst) with
  | _, None | None, _ -> subst
  | Some a, Some subst -> (
      match p.binds with
      | Some q -> bind_explicit ~written:p.ty q a subst
      | None -> (
          let pattern = held_pattern p.pattern in
          match Ty.unify ~open_ subst pattern (held p a) with
          | Some subst -> Some subst
          | None -> if S.marks p then None else Some (literal_length ~open_ subst pattern a.aty)))

(* Then every argument is held against its parameter's type with the
   fixed parameters applied: one that matches is passed as written, and
   one that does not converts in the implicit phase, unless its
   parameter marks a type parameter. An implicit constructor never
   discovers a destination (functions.md §5). *)
let exact ~open_ subst ((p : S.param), slot) =
  match (slot, subst) with
  | _, None -> (None, None)
  | None, Some subst -> if p.has_default then (Some subst, Some `Default) else (None, None)
  | Some _, Some subst when p.binds <> None -> (Some subst, Some `Exact)
  | Some a, Some subst -> (
      let pattern = held_pattern p.ty in
      match Ty.unify ~open_ subst pattern (held p a) with
      | Some subst -> (Some subst, Some `Exact)
      | None ->
          if S.marks p then (None, None)
          else (Some (literal_length ~open_ subst pattern a.aty), Some `Convert))

(* Site errors gathered newest first, oldest first and each once: every
   entry of a literal reports its conversion, so one problem arrives once
   per entry. *)
let distinct_oldest_first errors =
  List.fold_left (fun seen e -> if List.mem e seen then seen else e :: seen) [] errors

let try_candidate env ~phase (s : S.t) (slots : actual option list) : candidate option =
  if List.length slots <> List.length s.params then None
  else if phase = Direct && s.generics <> [] then None
  else if phase = Generic && s.generics = [] then None
  else
    let open_ = s.generics in
    let pairs = List.combine s.params slots in
    (* An argument the implicit phase converts, through the single implicit
       constructor that takes the argument to its parameter's type. A
       subject is never converted (types.md §4.6). *)
    let convert site_errors subst i (p : S.param) a =
      let dst = Ty.subst subst p.ty in
      let subject = Call.is_subject s i in
      match arg_expr a.arg with
      | Some e when (not subject) && Ty.free_params dst = [] -> (
          match implicit_constructors env ~src:a.aty ~dst with
          | [ found ] -> Some (Some (Pending.Value (coerce_value e found)))
          | [] -> convert_elements env site_errors a e dst
          | several ->
              site_errors :=
                ( a.aspan,
                  Messages.ambiguous_conversion ~src:a.aty ~dst several )
                :: !site_errors;
              Some (Some a.arg))
      (* A literal's length may still be a parameter of the verb being
         checked, when its body is checked once for every instance; its
         element type is what the conversion needs fixed. *)
      | Some e when not subject -> convert_elements env site_errors a e dst
      | _ -> None
    in
    let subst, marks =
      List.fold_left
        (fun (subst, marks) pair ->
          match subst with
          | None -> (None, marks)
          | Some _ ->
              let subst', mark = exact ~open_ subst pair in
              (subst', marks @ [ mark ]))
        (List.fold_left (fix ~open_) (Some []) pairs, [])
        pairs
    in
    (* A function argument matches only at the modes it was written with,
       once inference has filled the parameter's type. *)
    let modes_hold subst =
      List.for_all
        (fun ((p : S.param), slot) ->
          match slot with
          | Some a when p.binds = None -> Type_decls.modes_agree env (Ty.subst subst p.ty) a.aty
          | _ -> true)
        pairs
    in
    (* `@controlflow$run` overloads a bare `T` against an `&T`, and the
       type of the argument selects one: the `&T` overload when it is an `&`
       type, the bare parameter otherwise (functions.md §4.1). *)
    let run_selects =
      match (s.owner, pairs) with
      | S.Intrinsic { Intrinsic.lowering = Intrinsic.Control Intrinsic.Run; _ }, ((p : S.param), Some a) :: _ ->
          Ty.is_ref p.ty = Ty.is_ref a.aty
      (* Default: every other verb, a new one included, is selected by its parameters alone. *)
      | _ -> true
    in
    match subst with
    | None -> None
    | Some _ when not run_selects -> None
    | Some subst when not (modes_hold subst) -> None
    | Some subst ->
        if List.exists (fun m -> m = None) marks then None
        else if phase <> Implicit && List.exists (fun m -> m = Some `Convert) marks then None
        else if not (List.for_all (fun (q : Ty.param) -> List.mem_assoc q.id subst) open_) then None
        else begin
          let site_errors = ref (stored_elements env s subst slots) in
          let converted =
            List.mapi
              (fun i (((p : S.param), slot), mark) ->
                match (slot, mark) with
                | None, _ -> Some None
                | Some a, Some `Exact -> Some (Some (held_literal (Ty.subst subst p.ty) a.arg))
                | Some a, Some `Convert -> convert site_errors subst i p a
                | _ -> None)
              (List.combine pairs marks)
          in
          match all_some converted with
          | None -> None
          | Some converted ->
              Some { sig_ = s; subst; converted; site_errors = distinct_oldest_first !site_errors }
        end

type resolution = Resolved of outcome | No_match | Ambiguous of S.t list

(* A block argument that [finish] types later, once its call has resolved
   ([Env.deferred_block]), as the argument that stands for it until then. *)
let defer_block env finish =
  let id = Env.fresh_block_id env in
  let pending = Env.pending_blocks env in
  pending := { Env.deferred_id = id; finish; typed = None } :: !pending;
  Pending.Deferred_block id

let typed_block env id binder =
  match List.find_opt (fun (p : Env.deferred_block) -> p.deferred_id = id) !(Env.pending_blocks env) with
  | None -> Diagnostic.bug "a deferred block argument is typed outside the call that holds it"
  | Some { typed = Some t; _ } -> t
  | Some p ->
      let t = p.finish binder in
      p.typed <- Some t;
      t

(* A resolved call, its block arguments typed with the selected callee's
   type arguments. *)
let finish_blocks env (o : candidate) : outcome =
  let binder (p : S.param) =
    (* Default: only a block concept types a binder; any other parameter type, a new one included,
       gives an unknown binder, which every check accepts silently after the error that made it. *)
    match Ty.strip_mode (Ty.subst o.subst p.ty) with Ty.Concept (Ty.Block t) -> t | _ -> Ty.Error
  in
  (* [converted] holds one entry for each of the signature's parameters
     ([try_candidate]). *)
  let converted =
    List.map2
      (fun (p : S.param) a ->
        Option.map
          (function
            | Pending.Value e -> T.Arg.Value e
            | Pending.Deferred_block id -> T.Arg.Block (typed_block env id (binder p)))
          a)
      o.sig_.params o.converted
  in
  { o with converted }

(* Runs [f], which checks one call, and then settles the block arguments
   deferred while it ran. A block argument no resolution typed is typed with
   its binder at the error type, so the mistakes written in it are still
   reported, once each (sem-D4). Should [f] raise, its blocks are dropped
   untyped. *)
let with_call_blocks env f =
  let mark = Env.next_block_id env in
  let settle ~report =
    let mine, rest =
      List.partition (fun (p : Env.deferred_block) -> p.deferred_id >= mark) !(Env.pending_blocks env)
    in
    Env.pending_blocks env := rest;
    if report then
      List.iter
        (fun (p : Env.deferred_block) -> if Option.is_none p.typed then ignore (p.finish Ty.Error))
        (List.rev mine)
  in
  match f () with
  | checked ->
      settle ~report:true;
      checked
  | exception e ->
      settle ~report:false;
      raise e

(* The type parameters of [o]'s verb whose inferred type does not satisfy
   the kind of the parameter, each with that type. *)
let kind_misses env (o : candidate) =
  List.filter_map
    (fun (q : Ty.param) ->
      match List.assoc_opt q.Ty.id o.subst with
      | Some (Ty.Type t) when not (Type_decls.satisfies env t q.Ty.of_kind) -> Some (q, t)
      (* Default: a number, a type that satisfies the kind of its parameter, or a parameter left open misses
         nothing. *)
      | _ -> None)
    o.sig_.generics

(* Whether a type that misses a kind is reported where it came from rather
   than as no match: a bare literal's concept type, or a type parameter of
   the calling body. *)
let reported_at_origin t =
  Ty.is_bare_literal t
  ||
  match t with
  | Ty.Param _ | Ty.Veiled _ -> true
  (* Default: a concrete type, a new one included, makes the candidate no match. *)
  | _ -> false

(* An operator call stops before the implicit phase: its operands are passed
   as written (operators.md §2.7). *)
let resolve ?(coerce = true) env candidates (slots_for : S.t -> actual option list option) =
  let attempt phase =
    List.filter_map
      (fun s -> Option.bind (slots_for s) (fun slots -> try_candidate env ~phase s slots))
      candidates
  in
  (* A candidate is viable only if each type it infers satisfies the kind
     of its parameter (functions.md §5), and a call with no viable
     candidate is a no-match error. Two misses are kept instead, so the
     candidate selected reports them at their origin (generics.md §3.12):
     a bare literal, which the compiler reports at the literal, and a type
     parameter of the calling body, which the body passes on. Such a call
     requests its instance, [Instances.unsatisfied] reports the miss there,
     and the instance is not made. *)
  let viable found =
    match List.filter (fun o -> kind_misses env o = []) found with
    | [] ->
        List.filter
          (fun o -> List.for_all (fun (_, t) -> reported_at_origin t) (kind_misses env o))
          found
    | kept -> kept
  in
  let rec phases = function
    | [] -> No_match
    | phase :: rest -> (
        match viable (attempt phase) with
        | [] -> phases rest
        | [ one ] -> Resolved (finish_blocks env one)
        | several -> Ambiguous (List.map (fun o -> o.sig_) several))
  in
  phases (if coerce then [ Direct; Generic; Implicit ] else [ Direct; Generic ])

let positional actuals (s : S.t) =
  match s.kind with
  | S.Constructor { fields = true; _ } -> None
  | _ -> Some (List.map Option.some actuals)

(* The type parameters of [s] that argument [a] at parameter [p] fixes, and
   the type it fixes each to, when [p] marks one: an explicit `T Type`
   parameter fixes `T` to the type written, and any other parameter fixes
   what its pattern marks. *)
let fixed_by (s : S.t) ((p : S.param), slot) =
  let of_kind (id, arg) =
    match (List.find_opt (fun (q : Ty.param) -> q.Ty.id = id) s.generics, arg) with
    | Some q, Ty.Type t when q.Ty.kind = Ty.Type_kind -> Some (q, t)
    | _ -> None
  in
  match (slot, p.binds) with
  | Some a, Some q -> Option.fold ~none:[] ~some:(List.filter_map of_kind) (bind_explicit ~written:p.ty q a [])
  | Some a, None when S.marks p -> (
      match Ty.unify ~open_:s.generics [] (held_pattern p.pattern) (held p a) with
      | Some subst -> List.filter_map of_kind (List.rev subst)
      | None -> [])
  | _ -> []

(* The first parameter of [s] that two of [slots] fix to different types. *)
let conflict_in (s : S.t) slots =
  if s.generics = [] || List.length s.params <> List.length slots then None
  else
    let fixed = List.concat_map (fixed_by s) (List.combine s.params slots) in
    let differs ((q : Ty.param), t) ((r : Ty.param), u) =
      if r.Ty.id = q.Ty.id && not (Ty.agrees t u) then Some (q, t, u) else None
    in
    List.find_map (fun first -> List.find_map (differs first) fixed) fixed

(* Two marked occurrences of one type parameter that fix it to different
   types, in a generic candidate the call's form reaches, as `same(a, 1)`
   does against `T same(x T Type, y T Type)` with `a Int` (generics.md
   §5.2): the parameter, and the two types in the order the arguments are
   written. [slots_for] places the call's arguments in a candidate's
   parameters, as [resolve] does. *)
let marked_conflict (cands : S.t list) (slots_for : S.t -> actual option list option) =
  List.find_map (fun s -> Option.bind (slots_for s) (conflict_in s)) cands

(* The first candidate, by phase, that matches the call but for a type it
   infers missing the kind of its parameter, with that parameter and type. *)
let kind_missed env (cands : S.t list) (slots_for : S.t -> actual option list option) =
  List.find_map
    (fun phase ->
      List.find_map
        (fun (s : S.t) ->
          Option.bind (slots_for s) (fun slots ->
              Option.bind (try_candidate env ~phase s slots) (fun o ->
                  match kind_misses env o with (q, t) :: _ -> Some (s, q, t) | [] -> None)))
        cands)
    [ Direct; Generic ]

(* A type parameter of a candidate that a call's argument would fill, nested
   in a type, with a `^` or `&` type, which a verb's `T` never is
   (generics.md §3.10): the parameter and the marked type. *)
let marked_nested (cands : S.t list) (slots_for : S.t -> actual option list option) =
  let rec find pattern actual =
    match (pattern, actual) with
    | Ty.Param q, (Ty.Reference _ | Ty.Roaming _) -> Some (q, actual)
    (* Default: any other pair, a new type included, is searched through the arguments both
       types write. *)
    | _ -> (
        match Ty.zip pattern actual with
        | Some (pairs, _) -> List.find_map (fun (p, a) -> find p a) pairs
        | None -> None)
  in
  let in_candidate (s : S.t) =
    Option.bind (slots_for s) (fun slots ->
        if List.length slots <> List.length s.params then None
        else
          List.find_map
            (fun ((p : S.param), slot) ->
              match slot with
              | Some a -> (
                  match Ty.zip (Ty.strip_mode p.pattern) (Ty.strip_mode a.aty) with
                  | Some (pairs, _) -> List.find_map (fun (p, a) -> find p a) pairs
                  | None -> None)
              | None -> None)
            (List.combine s.params slots))
  in
  List.find_map in_candidate cands

(* An argument as a message names it: a type passed as an argument by the
   type it names, `type &Enemy`, since its mark selects the overload. *)
let describe_args actuals =
  let one a =
    match a.arg with
    | Pending.Value { T.Expr.node = T.Expr.Type_arg t; _ } -> "type " ^ Ty.to_string t
    (* Default: any other argument, a new form included, is named by its type. *)
    | _ -> Ty.to_string a.aty
  in
  "(" ^ String.concat ", " (List.map one actuals) ^ ")"

let list_candidates cands =
  let shown = List.filteri (fun i _ -> i < 4) cands in
  String.concat "; " (List.map (fun s -> quote (S.to_string s)) shown)
  ^ if List.length cands > 4 then "; ..." else ""

(* The implicit constructors that the chosen candidate inserted,
   instantiated now that the candidate is chosen. *)
let request_coercions env (o : outcome) =
  let rec requested (e : T.Expr.t) =
    (match e.T.Expr.node with
    | T.Expr.Coerce { ctor = { T.Verb_ref.owner = S.Declared id; instance; _ }; _ }
    | T.Expr.Coerce_elements { ctor = { T.Verb_ref.owner = S.Declared id; instance; _ }; _ }
      when instance <> [] -> (
        match Verbs.signature (Env.verbs env) id with
        | Some s -> ignore (request env s (List.map (fun ((p : Ty.param), a) -> (p.id, a)) instance) e.T.Expr.span)
        | None -> ())
    (* Default: only a conversion through a generic constructor needs an instance; every other node,
       a new one included, requests none here. *)
    | _ -> ());
    match e.T.Expr.node with
    (* A map literal passed on whose keys and values both convert. *)
    | T.Expr.Coerce_elements { value; _ } -> requested value
    (* A literal whose entries were each converted. *)
    | T.Expr.Array_lit _ | T.Expr.Map_lit _ -> List.iter (fun (_, entry) -> requested entry) (Entries.entries e)
    (* Default: conversion inserts its nodes only in the argument itself and in the entries of the
       literals it converts; any other node, a new one included, holds none. *)
    | _ -> ()
  in
  List.iter (function Some (T.Arg.Value e) -> requested e | _ -> ()) o.converted

(* [slots_for] places the call's arguments in a candidate's parameters, as
   [resolve] does, so every form of call tests a bare literal the same way.
   A veiled argument is of its own type parameter, which matches only a
   parameter of a type parameter (generics.md §3.8), so a call that passes
   one resolves, or fails to, where the generic body writes it, and [veiled],
   the parameter of the first such argument, is named when none matches. *)
let report_resolution env ?veiled ~slots_for ~span ~what ~args result cands =
  (* A call that a veiled argument leaves unresolved is judged by the kinds
     of the body's parameters, never by the types an instance fills them
     with, so it is reported even when an instance resolves it. *)
  let report = if Option.is_some veiled then veiled_error else error in
  match result with
  | Resolved o ->
      List.iter (fun (at, message) -> error env at message) o.site_errors;
      request_coercions env o;
      Some o
  | Ambiguous several ->
      report env span
        (Printf.sprintf "the call to %s is ambiguous: %s %s accept %s" what
           (list_candidates several)
           (if List.length several = 2 then "both" else "all")
           args);
      None
  | No_match ->
      (* The only failure to match whose fix is worth naming: two marked
         occurrences of one type parameter fixing different types
         (generics.md §5.2), which a literal beside a concrete argument
         does. *)
      let hint =
        match marked_conflict cands slots_for with
        | Some (q, t, u) ->
            (* A literal is wrapped in the type the other argument fixes,
               named as a constructor call writes it. *)
            let ctor_name = function
              | Ty.Named (tid, _) -> tid.Ty.name
              | Ty.Intrinsic { namespace; name; _ } -> "@" ^ namespace ^ "$" ^ name
              (* Default: only named and intrinsic types are written as a constructor's name; any
                 other type, a new one included, is written as [Ty.to_string] writes it. *)
              | t -> Ty.to_string t
            in
            let literal =
              match (Ty.is_bare_literal t, Ty.is_bare_literal u) with
              | true, false | false, true ->
                  let other = if Ty.is_bare_literal t then u else t in
                  Printf.sprintf
                    ": wrap the literal in the type the other argument fixes, as `%s(...)`, or \
                     declare the parameter the literal is passed to with a bare `%s`, so the \
                     literal converts"
                    (ctor_name other) q.Ty.name
              | _ -> ""
            in
            Printf.sprintf
              "; one argument fixes %s to %s and another to %s, and every marked occurrence of \
               a type parameter must fix the same type%s"
              (quote q.Ty.name) (quote (Ty.to_string t)) (quote (Ty.to_string u)) literal
        | None -> (
            match kind_missed env cands slots_for with
            | Some (s, q, t) ->
                "; "
                ^ Cite.spec "functions.md" [ "5" ]
                    (Printf.sprintf
                       "%s would fill %s of %s, and does not satisfy its kind %s: %s"
                       (quote (Ty.to_string t)) (quote q.Ty.name) (quote s.S.name)
                       (quote (Ty.kind_to_string q.Ty.of_kind))
                       (Type_decls.unsatisfied_because env t q.Ty.of_kind))
            | None -> (
            match marked_nested cands slots_for with
            | Some (q, t) ->
                "; "
                ^ Cite.spec "generics.md" [ "3.10" ]
                    (Printf.sprintf
                       "%s would fill %s, and a verb's type parameter is never filled with a `^` \
                        or `&` type: a verb reaches a type that holds references through a nested \
                        `[&%s #Type]`, or owners through `[^%s #Type]`"
                       (quote (Ty.to_string t)) (quote q.Ty.name) q.Ty.name q.Ty.name)
            | None -> (
            match veiled with
            | Some (p : Ty.param) ->
                "; "
                ^ Cite.spec "generics.md" [ "3.8" ]
                    (Printf.sprintf
                       "a veiled value, of the type parameter %s, is of no other type: it fills a \
                        parameter of type %s or of a type parameter of a kind %s satisfies, and a \
                        value of any other type fills no parameter of type %s"
                       (quote p.Ty.name) (quote p.Ty.name) (quote (Ty.kind_to_string p.Ty.of_kind)) (quote p.Ty.name))
            | None -> "")))
      in
      report env span
        (Printf.sprintf "no %s accepts %s; the %s %s%s" what args
           (if List.length cands = 1 then "candidate is" else "candidates are")
           (list_candidates cands) hint);
      None
