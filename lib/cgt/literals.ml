(* Literals, lowered to CGT values. *)

module T = Tst.Nodes
open Nodes
open State
open Type_layout

(* A string literal's text when nothing is interpolated into it. The
   compiler-provided constructor keeps it as written, past the escaped quotes
   and backslashes the checker read (types.md §2.7, lexical.md §7.1). *)
let text_of pieces =
  if List.for_all (function T.Expr.Fragment _ -> true | T.Expr.Interpolation _ -> false) pieces then
    Some (String.concat "" (List.map (function T.Expr.Fragment s -> s | T.Expr.Interpolation _ -> "") pieces))
  else None

(* `@primitives$String.escaped` reads these text escapes in a literal's
   fragments (types.md §2.7). Any other backslash stays, with the character
   after it. *)
let escaped s =
  let b = Buffer.create (String.length s) in
  let n = String.length s in
  let rec go i =
    if i < n then
      if s.[i] = '\\' && i + 1 < n then begin
        (match s.[i + 1] with
        | 'n' -> Buffer.add_char b '\n'
        | 't' -> Buffer.add_char b '\t'
        | 'r' -> Buffer.add_char b '\r'
        | '0' -> Buffer.add_char b '\000'
        | '\\' -> Buffer.add_char b '\\'
        | c ->
            Buffer.add_char b '\\';
            Buffer.add_char b c);
        go (i + 2)
      end
      else begin
        Buffer.add_char b s.[i];
        go (i + 1)
      end
  in
  go 0;
  Buffer.contents b

let escape_pieces pieces =
  List.map (function T.Expr.Fragment s -> T.Expr.Fragment (escaped s) | p -> p) pieces

(* The identifier of the local that holds a value interpolated into a literal
   passed on to a concept parameter: the copy held for the value where the
   literal was written (types.md §2.8). No source identifier is spelled this
   way. *)
let interpolated_name = "\\%"

(* The name of a slot that holds an array literal's element or a map
   literal's key or value, run where the literal is written
   (Capture.walk). *)
let entry_name = "{}"

(* The names of a grouped map literal's locals for each entry, whether it
   is kept and whose value it reads (Lower_calls.grouped), which
   [Capture.walk] passes on as leaves. *)
let kept_name = "kept"
let source_name = "source"

let interpolates (e : T.Expr.t) =
  (* Default: only a text literal can interpolate; any other node, a new one included, does not. *)
  match e.T.Expr.node with T.Expr.Text_lit pieces -> Option.is_none (text_of pieces) | _ -> false

let lookup ctx span (l : T.Local.t) =
  match Hashtbl.find_opt ctx.env l.T.Local.id with
  | Some b -> b
  | None -> Diagnostic.bug ~span (Printf.sprintf "lowering found no slot for `%s`" l.T.Local.name)

(* Whether a local is bound to a reference in its 32-bit form. *)
let encoded ctx span l = match lookup ctx span l with Ref_slot _ -> true | _ -> false

(* A literal, read through the concept parameters that passed it on. A
   number parameter read in a body is the number its instance was given
   (generics.md §3.5), which is an integer literal. *)
let rec literal_of ctx (e : T.Expr.t) =
  match e.T.Expr.node with
  | T.Expr.Var (T.Name_ref.Local l) -> (
      match lookup ctx e.T.Expr.span l with
      | Literal lit -> literal_of ctx lit
      | _ -> e)
  | T.Expr.Var (T.Name_ref.Number_param { value = Tst.Ty.Known n; _ }) ->
      { e with T.Expr.node = T.Expr.Integer_lit (string_of_int n) }
  | T.Expr.Call
      { callee = { owner = Tst.Signature.Intrinsic { Tst.Intrinsic.lowering = Tst.Intrinsic.Negate_literal; _ }; _ }; args = [ T.Arg.Value v ]; _ }
    -> (
      let lit = literal_of ctx v in
      match lit.T.Expr.node with
      | T.Expr.Integer_lit s -> { e with T.Expr.node = T.Expr.Integer_lit (Tst.Intrinsics.negated_digits s) }
      | T.Expr.Decimal_lit s -> { e with T.Expr.node = T.Expr.Decimal_lit (Tst.Intrinsics.negated_digits s) }
      (* Default: only a number literal is negated in place; any other literal stays the call. *)
      | _ -> e)
  (* The caller's literal, each entry [path] reaches wrapped in the
     conversion. [ty] is the converted type of the literal at each level. *)
  | T.Expr.Coerce_elements { ctor; path; value; regroup } ->
      let rec apply path ty (lit : T.Expr.t) =
        match path with
        | [] -> { lit with T.Expr.node = T.Expr.Coerce { ctor; value = lit }; ty }
        | part :: rest -> (
            let lit = element_reads ctx (literal_of ctx lit) in
            let converted = Option.bind (Tst.Entries.ty part ty) (fun t -> Tst.Entries.map part (apply rest t) lit) in
            match (converted, regroup) with
            (* The map whose keys convert, grouped again by the type they
               convert to (generics.md §8.7). *)
            | Some lit, Some by when part = T.Part.Keys && rest = [] ->
                { (Tst.Entries.regrouped lit (T.Expr.Again { by; first = Tst.Entries.grouping lit })) with T.Expr.ty }
            | Some lit, _ -> { lit with T.Expr.ty }
            | None, _ -> expected e.T.Expr.span "an array or map literal")
      in
      apply path e.T.Expr.ty value
  (* Default: any other expression, a new one included, is not a literal and stays itself. *)
  | _ -> e

(* An array literal of stored elements that a call already made into an
   array in a slot (low-L11), as the literal of a read of each element, so a
   conversion reads the slot and no element runs twice. Any other literal
   is itself. *)
and element_reads ctx (lit : T.Expr.t) =
  let ty = lit.T.Expr.ty in
  match (lit.T.Expr.node, ty, Tst.Entries.ty T.Part.Elements ty, Tst.Entries.count ty) with
  | T.Expr.Var (T.Name_ref.Local l), Tst.Ty.Concept (Tst.Ty.Array_lit _), Some t, Some (Tst.Ty.Known n) -> (
      match lookup ctx lit.T.Expr.span l with
      | Slot _ | Pointer _ ->
          let at node ty = { lit with T.Expr.node; ty } in
          let i64 = Tst.Intrinsics.prim Tst.Intrinsic.I64 in
          let array = at lit.T.Expr.node (Tst.Intrinsics.prim Tst.Intrinsic.Array ~args:[ Tst.Ty.Type t; Tst.Ty.Number (Tst.Ty.Known n) ]) in
          let index i =
            let ctor =
              Tst.Call.intrinsic_ref (Tst.Intrinsic.Construct (Tst.Intrinsic.Scalar Tst.Intrinsic.I64)) ~where:(fun _ -> true)
            in
            at (T.Expr.Construct { ctor; args = [ T.Arg.Value (at (T.Expr.Integer_lit (string_of_int (i + 1))) (Tst.Ty.Concept Tst.Ty.Integer_lit)) ]; handler = None }) i64
          in
          let impl =
            Tst.Call.intrinsic_ref Tst.Intrinsic.Subscript ~name:"[]" ~where:(fun s ->
                match Tst.Call.takes s with Some t -> Tst.Ty.is_prim Tst.Intrinsic.Array t | None -> false)
          in
          Tst.Entries.array lit (List.init n (fun i -> at (T.Expr.Subscript { target = array; impl; args = [ index i ] }) t))
      | _ -> lit)
  (* Default: any other literal, a new one included, is itself. *)
  | _ -> lit

(* A numeric literal's digits, without the `'` that only separates groups of
   them (lexical.md §7). *)
let digits s = String.concat "" (String.split_on_char '\'' s)

(* A storage primitive's constructor embeds its literal (types.md §2.7):
   [c] is the constructor's row (Tst.Intrinsic.construct), [r] its row for
   the messages. *)
let literal ctx span (r : Tst.Intrinsic.t) (c : Tst.Intrinsic.construct) (arg : T.Expr.t) : Expr.t =
  let spelling = r.Tst.Intrinsic.spelling in
  match (c, (literal_of ctx arg).T.Expr.node) with
  | Tst.Intrinsic.Scalar Tst.Intrinsic.I64, T.Expr.Integer_lit s -> (
      match Int64.of_string_opt (digits s) with
      | Some i -> { Expr.node = Expr.Int i; ty = Nodes.Ty.I64 }
      | None -> refuse span (Tst.Messages.out_of_range ~literal:s spelling))
  | Tst.Intrinsic.Scalar Tst.Intrinsic.I32, T.Expr.Integer_lit s -> (
      match Int32.of_string_opt (digits s) with
      | Some i -> { Expr.node = Expr.Int (Int64.of_int32 i); ty = Nodes.Ty.I32 }
      | None -> refuse span (Tst.Messages.out_of_range ~literal:s spelling))
  | Tst.Intrinsic.Scalar Tst.Intrinsic.U8, T.Expr.Integer_lit s -> (
      match Int64.of_string_opt (digits s) with
      | Some i when i >= 0L && i <= 255L -> { Expr.node = Expr.Int i; ty = Nodes.Ty.I8 }
      | _ -> refuse span (Tst.Messages.out_of_range ~literal:s spelling))
  | Tst.Intrinsic.Scalar ((Tst.Intrinsic.F64 | Tst.Intrinsic.F32) as p), T.Expr.Decimal_lit s ->
      let ty = if p = Tst.Intrinsic.F32 then Nodes.Ty.F32 else Nodes.Ty.F64 in
      let value =
        if ty = Nodes.Ty.F32 then Tst.Decimal.to_single (digits s) else float_of_string (digits s)
      in
      if Float.is_finite value then { Expr.node = Expr.Float value; ty }
      else refuse span (Tst.Messages.out_of_range ~literal:s spelling)
  | Tst.Intrinsic.Text_literal { escaped = false }, T.Expr.Text_lit pieces when Option.is_some (text_of pieces) ->
      { Expr.node = Expr.Text (Option.get (text_of pieces)); ty = Nodes.Ty.Handle }
  | Tst.Intrinsic.Text_literal { escaped = true }, T.Expr.Text_lit pieces when Option.is_some (text_of pieces) ->
      { Expr.node = Expr.Text (escaped (Option.get (text_of pieces))); ty = Nodes.Ty.Handle }
  (* Default: any other pairing of a literal intrinsic and its operand is a compiler bug, reported
     as one. *)
  | _ -> Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` of something not its literal" spelling)
