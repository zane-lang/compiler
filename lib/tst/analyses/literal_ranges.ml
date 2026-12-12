(* Literal ranges: an analysis over the finished TST (docs/design/semantics.md
   D1). A storage primitive's constructor embeds its literal (types.md §2.7),
   so the literal must fit the primitive: `@primitives$I64` holds a 64-bit
   integer, `I32` a 32-bit one, `F64` a finite double and `F32` a finite
   single. A literal
   that reaches a constructor through a verb's literal parameter is known only
   where the verb is written out, and lowering checks it there. *)

module T = Nodes
module S = Signature

(* A numeric literal's digits, without the `'` that only separates groups of
   them (lexical.md §7). *)
let digits s = String.concat "" (String.split_on_char '\'' s)

(* Whether the literal [text], written for the scalar [p], fits that
   primitive. *)
let fits (p : Intrinsic.prim) (literal : T.Expr.node) =
  match (p, literal) with
  | I64, T.Expr.Integer_lit s -> Option.is_some (Int64.of_string_opt (digits s))
  | I32, T.Expr.Integer_lit s -> Option.is_some (Int32.of_string_opt (digits s))
  | I32, T.Expr.Var (T.Name_ref.Number_param { value = Ty.Known n; _ }) ->
      Int64.of_int n >= Int64.of_int32 Int32.min_int && Int64.of_int n <= Int64.of_int32 Int32.max_int
  | U8, T.Expr.Integer_lit s -> (
      match Int64.of_string_opt (digits s) with Some i -> i >= 0L && i <= 255L | None -> false)
  | F64, T.Expr.Decimal_lit s -> Float.is_finite (float_of_string (digits s))
  | F32, T.Expr.Decimal_lit s -> Float.is_finite (Decimal.to_single (digits s))
  (* Default: only these kind and literal pairs have a range to check; any other pair, a new node
     included, is in range. *)
  | _ -> true

let text = function
  | T.Expr.Integer_lit s | T.Expr.Decimal_lit s -> s
  | T.Expr.Var (T.Name_ref.Number_param { value = Ty.Known n; _ }) -> string_of_int n
  (* Default: only literals and known number parameters have digits to show; any other node, a new
     one included, has none. *)
  | _ -> ""

let expr env (e : T.Expr.t) =
  (* A scalar's plain constructor, from its concept or from another scalar,
     builds the scalar its signature returns. A named one, such as
     `I32.wrap`, takes no literal. *)
  let check (ctor : T.Verb_ref.t) (v : T.Expr.t) =
    let s = ctor.T.Verb_ref.signature in
    match (ctor.T.Verb_ref.owner, s.S.kind, Ty.prim s.S.ret) with
    | ( S.Intrinsic ({ Intrinsic.lowering = Intrinsic.Construct (Intrinsic.Scalar _ | Intrinsic.Convert); _ } as r),
        S.Constructor { member = None; _ },
        Some (p, _) ) ->
        if not (fits p v.T.Expr.node) then
          Env.error env v.T.Expr.span
            (Printf.sprintf "`%s` is out of range for `%s`" (text v.T.Expr.node) r.Intrinsic.spelling)
    | _ -> ()
  in
  match e.T.Expr.node with
  | T.Expr.Construct { ctor; args = [ T.Arg.Value v ]; _ } | T.Expr.Coerce { ctor; value = v } -> check ctor v
  (* Default: only a one-argument construction and a coercion convert a literal; any other node, a
     new one included, has nothing to check. *)
  | _ -> ()

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics
  | `Note ]

(* Every body, defaults included: a call that leaves an entry out uses the
   entry's default. *)
let run (env : reads Env.t) (p : T.Program.t) =
  List.iter
    (fun (b : Bodies.t) ->
      Bodies.within env b (fun () ->
          Bodies.walk
            ~block:(fun body -> Traverse.iter ~expr:(expr env) (`Block body))
            ~value:(fun v -> Traverse.iter ~expr:(expr env) (`Expr v))
            b))
    (Bodies.all p)
