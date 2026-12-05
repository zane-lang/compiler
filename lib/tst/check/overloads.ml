(* Overload resolution (functions.md §5): an argument as the call site wrote
   it, the candidates the argument may reach through implicit constructors,
   and the three phases that pick one candidate. *)

open Env
module T = Nodes
module S = Signature

open Context
open Instances

(* An argument as the call site wrote it, already typed. *)
type actual = {
  arg : T.Arg.t;
  aty : Ty.t;
  aspan : Span.t;
  (* A method's subject is never converted (types.md §4.6). *)
  subject : bool;
}

type phase = Direct | Generic | Implicit

type outcome = {
  sig_ : S.t;
  subst : Ty.subst;
  (* Aligned with the signature's parameters; [None] where a field
     constructor's entry was omitted and its default applies. *)
  converted : T.Arg.t option list;
  (* Problems at one argument of a candidate that otherwise resolves: an
     ambiguous implicit constructor (types.md §4.2, step 4). *)
  site_errors : (Span.t * string) list;
}

let arg_expr = function T.Arg.Value e -> Some e | T.Arg.Block _ -> None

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
      Verbs.constructors env.verbs key
      |> List.filter (fun (s : S.t) -> S.is_implicit s && List.mem s.home homes)
      |> List.filter_map converts

(* Building the node requests no instances: a candidate being tried may still
   be dropped, and only the candidate that resolution picks requests
   instances ([request_coercions]). *)
let coerce_value (e : T.Expr.t) (s, subst) =
  mk (T.Expr.Coerce { ctor = verb_ref s subst; value = e }) (Ty.subst subst s.S.ret) e.T.Expr.span

(* Bind an explicit `T Type` or `n @concepts$Int` parameter from its
   argument. Another argument may already have fixed it -- `n` in
   `measured(values Array<Int, n>, n @concepts$Int)` -- and then the two
   must agree. *)
let bind_explicit (p : Ty.param) (a : actual) subst =
  let bind arg =
    match List.assoc_opt p.id subst with
    | None -> Some ((p.id, arg) :: subst)
    | Some bound -> if Ty.arg_equal bound arg then Some subst else None
  in
  match (p.kind, a.arg) with
  | Ty.Type_kind, T.Arg.Value { T.Expr.node = T.Expr.Type_arg t; _ } -> bind (Ty.Type t)
  | Ty.Number_kind, T.Arg.Value { T.Expr.node = T.Expr.Integer_lit text; _ } -> (
      match Type_decls.integer_value text with
      | Some n -> bind (Ty.Number (Ty.Known n))
      | None -> None)
  | Ty.Number_kind, T.Arg.Value { T.Expr.node = T.Expr.Var (T.Name_ref.Number_param { value; _ }); _ } ->
      bind (Ty.Number value)
  | _, T.Arg.Value { T.Expr.ty; _ } when Ty.unknown ty -> Some subst
  | _ -> None

(* Every element, when no element is missing. *)
let all_some xs =
  List.fold_right
    (fun x acc -> match (x, acc) with Some x, Some acc -> Some (x :: acc) | _ -> None)
    xs (Some [])

(* An array literal matched as `&T` elements (Ty.held_as) carries that
   element type from here on, so every analysis reads each element as stored
   into an `&T`. *)
let held_literal dst (arg : T.Arg.t) =
  match (Ty.strip_mode dst, arg) with
  | ( Ty.Concept (Ty.Array_lit ((Ty.Reference _ as element), _)),
      T.Arg.Value
        ({ T.Expr.node = T.Expr.Array_lit _; ty = Ty.Concept (Ty.Array_lit (t, n) | Ty.Mixed_lit (t, n)); _ } as e)
    )
    when not (Ty.is_ref t) ->
      T.Arg.Value { e with T.Expr.ty = Ty.Concept (Ty.Array_lit (element, n)) }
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
    match (s.kind, element) with
    | S.Constructor { member = None; _ }, Some (Ty.Type t)
      when s.home = S.Namespace "primitives"
           && (s.name = "@primitives$ArrayRef" || s.name = "@primitives$ListRef")
           && List.exists (fun (p : S.param) -> p.S.name = "values") s.params
           && (not (Ty.contains_error t))
           && Type_decls.is_reference env t
           && not (Ty.is_ref t) ->
        let c = if s.name = "@primitives$ArrayRef" then "ArrayRef" else "ListRef" in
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
  | _ -> subst

(* An array literal converted element by element (types.md §4.2): each
   element of [e] is a coercion site whose destination is [dst]'s element
   type. A literal written in place has each element wrapped in the
   conversion; a concept parameter that passes a literal on is wrapped
   whole, and lowering wraps the elements of the literal it names. [None]
   when no single implicit constructor converts the elements, or the lengths
   differ. *)
let convert_elements env site_errors (a : actual) (e : T.Expr.t) dst =
  match (a.aty, dst) with
  | Ty.Concept (Ty.Array_lit (u, n)), Ty.Concept (Ty.Array_lit (t, m))
    when Ty.number_equal n m && Ty.strip_mode t = t && Ty.free_params t = [] -> (
      match implicit_constructors env ~src:u ~dst:t with
      | [ ((s, subst) as found) ] ->
          let node =
            match e.T.Expr.node with
            | T.Expr.Array_lit items -> T.Expr.Array_lit (List.map (fun i -> coerce_value i found) items)
            | _ -> T.Expr.Coerce_elements { ctor = verb_ref s subst; value = e }
          in
          Some (Some (T.Arg.Value (mk node dst e.T.Expr.span)))
      | [] -> None
      | several ->
          site_errors :=
            ( a.aspan,
              Printf.sprintf "more than one implicit constructor converts each element %s to %s: %s"
                (quote (Ty.to_string u))
                (quote (Ty.to_string t))
                (String.concat ", " (List.map (fun ((s : S.t), _) -> quote (S.to_string s)) several)) )
            :: !site_errors;
          Some (Some a.arg))
  | _ -> None

let try_candidate env ~phase (s : S.t) (slots : actual option list) : outcome option =
  if List.length slots <> List.length s.params then None
  else if phase = Direct && s.generics <> [] then None
  else if phase = Generic && s.generics = [] then None
  else
    let open_ = s.generics in
    let pairs = List.combine s.params slots in
    (* First every argument that matches without conversion, binding the
       parameters it fixes; then, in the implicit phase only, the rest, each
       against its parameter with every binding applied. An implicit
       constructor never discovers a destination (functions.md §5). *)
    let exact subst ((p : S.param), slot) =
      match (slot, subst) with
      | _, None -> (None, None)
      | None, Some subst -> if p.has_default then (Some subst, Some `Default) else (None, None)
      | Some a, Some subst -> (
          match p.binds with
          | Some q -> (
              match bind_explicit q a subst with
              | Some subst -> (Some subst, Some `Exact)
              | None -> (None, None))
          | None -> (
              (* A `^T` whose `T` an earlier argument filled with an `&` type
                 is that `&` type ([Ty.subst]), so it takes the owner a
                 reference is minted from, or the reference itself. *)
              let pattern =
                match (p.ty, Ty.subst subst p.ty) with
                | Ty.Roaming _, (Ty.Reference _ as r) -> Ty.strip_mode r
                | _ -> Ty.strip_mode p.ty
              in
              match Ty.unify ~open_ subst pattern (Ty.held_as ~dst:p.ty ~src:a.aty) with
              | Some subst -> (Some subst, Some `Exact)
              | None -> (Some (literal_length ~open_ subst pattern a.aty), Some `Convert)))
    in
    (* An argument the implicit phase converts, through the single implicit
       constructor that takes the argument to its parameter's type. *)
    let convert site_errors subst (p : S.param) a =
      let dst = Ty.subst subst p.ty in
      match arg_expr a.arg with
      | Some e when (not a.subject) && Ty.free_params dst = [] -> (
          match implicit_constructors env ~src:a.aty ~dst with
          | [ found ] -> Some (Some (T.Arg.Value (coerce_value e found)))
          | [] -> convert_elements env site_errors a e dst
          | several ->
              site_errors :=
                ( a.aspan,
                  Printf.sprintf "more than one implicit constructor converts %s to %s: %s"
                    (quote (Ty.to_string a.aty))
                    (quote (Ty.to_string dst))
                    (String.concat ", "
                       (List.map (fun ((s : S.t), _) -> quote (S.to_string s)) several)) )
                :: !site_errors;
              Some (Some a.arg))
      (* A literal's length may still be a parameter of the verb being
         checked, when its body is checked once for every instance; its
         element type is what the conversion needs fixed. *)
      | Some e when not a.subject -> convert_elements env site_errors a e dst
      | _ -> None
    in
    let subst, marks =
      List.fold_left
        (fun (subst, marks) pair ->
          match subst with
          | None -> (None, marks)
          | Some _ ->
              let subst', mark = exact subst pair in
              (subst', marks @ [ mark ]))
        (Some [], []) pairs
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
    match subst with
    | None -> None
    | Some subst when not (modes_hold subst) -> None
    | Some subst ->
        if List.exists (fun m -> m = None) marks then None
        else if phase <> Implicit && List.exists (fun m -> m = Some `Convert) marks then None
        else if not (List.for_all (fun (q : Ty.param) -> List.mem_assoc q.id subst) open_) then None
        else begin
          let site_errors = ref (stored_elements env s subst slots) in
          let converted =
            List.map2
              (fun ((p : S.param), slot) mark ->
                match (slot, mark) with
                | None, _ -> Some None
                | Some a, Some `Exact -> Some (Some (held_literal (Ty.subst subst p.ty) a.arg))
                | Some a, Some `Convert -> convert site_errors subst p a
                | _ -> None)
              pairs marks
          in
          match all_some converted with
          | None -> None
          | Some converted ->
              Some { sig_ = s; subst; converted; site_errors = List.rev !site_errors }
        end

type resolution = Resolved of outcome | No_match | Ambiguous of S.t list

(* A placeholder for a block argument that [finish] types later, once its
   call has resolved ([Env.deferred_block]). *)
let defer_block env span finish =
  let n = env.counters.next_block in
  incr n;
  let placeholder = { T.Block.binder = None; stats = []; span } in
  env.pending_blocks := { Env.deferred_id = !n; placeholder; finish; typed = None } :: !(env.pending_blocks);
  placeholder

let typed_block env (b : T.Block.t) binder =
  match List.find_opt (fun (p : Env.deferred_block) -> p.placeholder == b) !(env.pending_blocks) with
  | None -> b
  | Some { typed = Some t; _ } -> t
  | Some p ->
      let t = p.finish binder in
      p.typed <- Some t;
      t

(* The block arguments of a resolved call, typed with the selected callee's
   type arguments. *)
let finish_blocks env (o : outcome) =
  let binder (p : S.param) =
    match Ty.strip_mode (Ty.subst o.subst p.ty) with Ty.Concept (Ty.Block t) -> t | _ -> Ty.Error
  in
  let converted =
    if List.length o.converted <> List.length o.sig_.params then o.converted
    else
      List.map2
        (fun (p : S.param) a ->
          match a with Some (T.Arg.Block b) -> Some (T.Arg.Block (typed_block env b (binder p))) | a -> a)
        o.sig_.params o.converted
  in
  { o with converted }

(* The position to [flush_blocks] back to once a call has been checked. *)
let mark_blocks env = !(env.counters.next_block) + 1

(* The block arguments deferred since [mark]. One a call never resolved for
   is typed with its binder at the error type, so the mistakes written in it
   are still reported, once each (D4). *)
let flush_blocks env mark =
  let mine, rest =
    List.partition (fun (p : Env.deferred_block) -> p.deferred_id >= mark) !(env.pending_blocks)
  in
  env.pending_blocks := rest;
  List.iter
    (fun (p : Env.deferred_block) -> if Option.is_none p.typed then ignore (p.finish Ty.Error))
    (List.rev mine)

(* An operator call stops before the implicit phase: its operands are passed
   as written (operators.md §2.7). *)
let resolve ?(coerce = true) env candidates (slots_for : S.t -> actual option list option) =
  let attempt phase =
    List.filter_map
      (fun s -> Option.bind (slots_for s) (fun slots -> try_candidate env ~phase s slots))
      candidates
  in
  let rec phases = function
    | [] -> No_match
    | phase :: rest -> (
        match attempt phase with
        | [] -> phases rest
        | [ one ] -> Resolved (finish_blocks env one)
        | several -> Ambiguous (List.map (fun o -> o.sig_) several))
  in
  phases (if coerce then [ Direct; Generic; Implicit ] else [ Direct; Generic ])

let positional actuals (s : S.t) =
  match s.kind with
  | S.Constructor { fields = true; _ } -> None
  | _ -> Some (List.map Option.some actuals)

(* What a generic candidate's parameter [p] would have to infer a type
   parameter from, when argument [a] fixes no type (generics.md §5.4):
   [`Literal] when [p] is a bare type parameter and [a] a bare literal, and
   [`Elements] when [a] is an array literal whose elements fix no type and [p]
   is a bare type parameter or `@concepts$Array<T, n>`. A literal at any other
   generic parameter, such as `Keeper<T>`, gets no hint: wrapping the
   literal, or each element of an array literal, as the hint advises, still
   gives no `Keeper`. *)
let inferred_from_literal (p : S.param) a =
  let is_param t = match Ty.strip_mode t with Ty.Param _ -> true | _ -> false in
  let elements =
    match a.aty with Ty.Concept (Ty.Array_lit _) when Ty.fixes_no_type a.aty -> Some `Elements | _ -> None
  in
  match Ty.strip_mode p.ty with
  | Ty.Param _ -> if Ty.is_bare_literal a.aty then Some `Literal else elements
  | Ty.Concept (Ty.Array_lit (e, _)) when is_param e -> elements
  | _ -> None

(* Whether an argument other than [p]'s fixes the element parameter [e]: a
   `T Type` argument for it, or an argument that fixes a type for a
   parameter whose type mentions [e]. The elements then failed to convert,
   not to infer. *)
let fixed_elsewhere pairs (p : S.param) (e : Ty.param) =
  let fixes ((q : S.param), slot) =
    q != p
    &&
    match (q.binds, slot) with
    | Some b, Some _ -> b.Ty.id = e.Ty.id
    | None, Some a ->
        (not (Ty.fixes_no_type a.aty))
        && List.exists (fun (f : Ty.param) -> f.Ty.id = e.Ty.id) (Ty.free_params q.ty)
    | _, None -> false
  in
  List.exists fixes pairs

(* The type parameter that parameter [p] would infer from a literal: [p]'s
   own type when it is a bare type parameter, or the element type of an
   `@concepts$Array<T, n>`. *)
let inferred_param (p : S.param) =
  let param t = match Ty.strip_mode t with Ty.Param e -> Some e | _ -> None in
  match Ty.strip_mode p.ty with
  | Ty.Param e -> Some e
  | Ty.Concept (Ty.Array_lit (e, _)) -> param e
  | _ -> None

(* The hint for one parameter and its argument, given every parameter of the
   candidate and its argument in [pairs]. No hint blames inference for a
   type parameter that another argument already fixes. *)
let slot_hint pairs ((p : S.param), slot) =
  match slot with
  | Some a when p.binds = None -> (
      match (inferred_from_literal p a, inferred_param p) with
      | Some _, Some e when fixed_elsewhere pairs p e -> None
      | r, _ -> r)
  | _ -> None

(* Whether a bare literal sits where some generic candidate would have to
   infer a parameter from it -- the only mistake generics.md §5.4's hint is
   for -- and whether that literal stands alone or as an array literal's
   elements. [slots_for] places a call's arguments in a candidate's
   parameters, as [resolve] does, so a positional argument and a
   field-constructor entry are tested alike, and a candidate the call's form
   cannot reach is not tested. A literal that fills an explicit
   `n @concepts$Int` is not such a literal, and for a call with the wrong
   number of arguments the message names that problem instead. *)
let literal_hint (cands : S.t list) (slots_for : S.t -> actual option list option) =
  let hint (s : S.t) =
    if s.generics = [] then None
    else
      match slots_for s with
      | Some slots when List.length s.params = List.length slots ->
          let pairs = List.combine s.params slots in
          List.find_map (slot_hint pairs) pairs
      | _ -> None
  in
  List.find_map hint cands

let describe_args actuals =
  "(" ^ String.concat ", " (List.map (fun a -> Ty.to_string a.aty) actuals) ^ ")"

let list_candidates cands =
  let shown = List.filteri (fun i _ -> i < 4) cands in
  String.concat "; " (List.map (fun s -> quote (S.to_string s)) shown)
  ^ if List.length cands > 4 then "; ..." else ""

(* The implicit constructors that the chosen candidate inserted,
   instantiated now that the candidate is chosen. *)
let request_coercions env (o : outcome) =
  let rec requested (e : T.Expr.t) =
    match e.T.Expr.node with
    | T.Expr.Coerce { ctor = { T.Verb_ref.owner = S.Declared id; instance; _ }; _ }
    | T.Expr.Coerce_elements { ctor = { T.Verb_ref.owner = S.Declared id; instance; _ }; _ }
      when instance <> [] -> (
        match Verbs.signature env.verbs id with
        | Some s -> request env s (List.map (fun ((p : Ty.param), a) -> (p.id, a)) instance) e.T.Expr.span
        | None -> ())
    (* A literal whose elements were each converted. *)
    | T.Expr.Array_lit items -> List.iter requested items
    | _ -> ()
  in
  List.iter (function Some (T.Arg.Value e) -> requested e | _ -> ()) o.converted

(* Whether some candidate takes the element type of an
   `@concepts$Array<T, n>` parameter as an explicit `T Type` argument, so a
   call can pass an array literal's element type instead of wrapping each
   element (types.md §4.2). *)
let takes_type (cands : S.t list) =
  let takes (s : S.t) =
    let elements = List.filter_map (fun (p : S.param) -> match Ty.strip_mode p.ty with
      | Ty.Concept (Ty.Array_lit _) -> inferred_param p
      | _ -> None) s.params in
    let binds_element (q : S.param) =
      match q.binds with
      | Some ({ Ty.kind = Ty.Type_kind; _ } as b) -> List.exists (fun (e : Ty.param) -> e.Ty.id = b.Ty.id) elements
      | _ -> false
    in
    List.exists binds_element s.params
  in
  List.exists takes cands

(* [slots_for] places the call's arguments in a candidate's parameters, as
   [resolve] does, so every form of call tests a bare literal the same way.
   With [veiled], an argument is veiled where a generic body is declared
   (generics.md §3.8): the call keeps the outcome it resolves to, so its
   result type stays veiled, and reports nothing, since what fails depends
   on the parameter and its instances report it. *)
let report_resolution env ?(veiled = false) ~slots_for ~span ~what ~args result cands =
  match result with
  | Resolved o when veiled -> Some o
  | _ when veiled -> None
  | Resolved o ->
      List.iter (fun (at, message) -> error env at message) o.site_errors;
      request_coercions env o;
      Some o
  | Ambiguous several ->
      error env span
        (Printf.sprintf "the call to %s is ambiguous: %s %s accept %s" what
           (list_candidates several)
           (if List.length several = 2 then "both" else "all")
           args);
      None
  | No_match ->
      (* The only failure to match whose fix is worth naming: a literal
         offered where only inference could have placed it (generics.md
         §5.4). *)
      let hint =
        match literal_hint cands slots_for with
        | Some `Literal ->
            "; a bare literal fixes no type, so it cannot drive inference: wrap it in \
             the type it is meant to be, as `Int(4)`"
        | Some `Elements ->
            "; an array literal of bare literals fixes no element type, so it cannot \
             drive inference: wrap each element in the type it is meant to be, as \
             `[Int(1), Int(2)]`"
            ^ if takes_type cands then ", or pass the element type, as `Array([1, 2], Int)`" else ""
        | None -> ""
      in
      error env span
        (Printf.sprintf "no %s accepts %s; the %s %s%s" what args
           (if List.length cands = 1 then "candidate is" else "candidates are")
           (list_candidates cands) hint);
      None
