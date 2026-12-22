(* A foreign verb's function (docs/design/ffi.md ffi-F10): it takes its
   arguments as any verb's function does, lays each out for C, and calls
   the thunk the glue defines for it, whose symbol is the verb's with
   `.ffi` after it (ffi-F8). Every call of the verb calls this function, which
   an optimized build inlines, together with the thunk once the glue is
   linked in (ffi-F13). *)

module T = Tst.Nodes
module S = Tst.Signature
module Tty = Tst.Ty
open Nodes
open State
open Type_layout

(* The C type that a value of the Zane type [t] is passed as in a function
   value C calls (spec ffi.md §3.6, docs/design/ffi.md ffi-F11), when [t] can be
   passed: a scalar, a `Bool`, or a C-compatible value type (§3.3),
   including one with no fields, which C declares as an empty struct. A
   value type that holds itself, through the types [seen] it is reached
   from, cannot be passed. *)
let rec c_shape ?(seen = []) st span (t : Tty.t) : Callback.shape option =
  let t = Tty.strip_mode t in
  match t with
  | _ when Tty.prim t = Some (Tst.Intrinsic.Bool, []) -> Some Callback.Truth
  | _ when Types.scalar t -> Some (Callback.Scalar (ty st span t))
  | Tty.Named _ when List.mem t seen -> None
  | Tty.Named _ -> (
      let c_shape = c_shape ~seen:(t :: seen) in
      match Types.definition st.types t with
      | Some (Types.Struct ms) when not (Types.is_reference st.types t) ->
          let field (_, m) =
            match (Types.array_of m, c_shape st span m) with
            | Some (e, n), _ when Types.scalar e -> Some (Callback.Scalar (ty st span e), Some n)
            | None, Some ((Callback.Scalar _ | Callback.Record _) as s) -> Some (s, None)
            | _ -> None
          in
          let fields = List.map field ms in
          if List.for_all Option.is_some fields then Some (Callback.Record (List.filter_map Fun.id fields)) else None
      | _ -> None)
  (* Default: only a boolean, a scalar and a declared struct have a C shape; any other type has
     none. *)
  | _ -> None

(* A value of [t] that C passes a function value, or that an exported
   lambda returns, in C's layout, converted by a plan (C_views): a list of
   structs C lays out otherwise than Zane, or a C-compatible value type
   that holds a list. Its handles are as the program's own values hold
   them. A plan that runs out of fuel raises C_views.Exhausted, which
   [c_signature] and [export_signature] turn into no C entry, never into a
   view of the Zane layout. *)
let converted st span (t : Tty.t) =
  Option.map (fun plan -> (C_views.c_type st span t, plan)) (C_views.plan st span ~narrow:(Ref32.frames ()) t)

(* The form in which C passes a function value a parameter of the Zane type
   [t] (spec ffi.md §3.6): the C type [c_shape] gives, a value whose lists
   are views converted by a plan, a string or a list as its view, an array
   as a pointer to its elements, and a data handle as its C object's
   pointer, which the lambda takes over for a roaming owner. *)
let c_param st span (t : Tty.t) : Callback.shape option =
  let handle t = match Types.definition st.types t with Some (Types.Handle _) -> true | _ -> false in
  match t with
  | Tty.Roaming inner when handle inner -> Some (Callback.Object { owned = true })
  | Tty.Roaming _ | Tty.Reference _ -> None
  (* Default: only a scalar, a handle and a struct of shaped fields reach C as they are; any other
     type has no shape, so the compiler refuses the callback. *)
  | _ -> (
      match (c_shape st span t, converted st span t) with
      | Some s, _ -> Some s
      | None, Some (c, plan) when not (Types.is_list_ref t) ->
          Some (Callback.Converted { c; plan; ty = ty st span t; layout = layout st span t })
      | None, _ when (Types.is_text t || Types.is_list t) && not (Types.is_list_ref t) ->
          let stride = match Types.element t with Some e -> stride st span e | None -> 1 in
          Some (Callback.View { layout = layout st span t; text = Types.is_text t; stride })
      | None, _ -> (
          match Types.array_of t with
          | Some (e, n) when Types.scalar e && not (Types.is_array_ref t) -> Some (Callback.Elements (Callback.Scalar (ty st span e), n))
          | _ -> if handle t then Some (Callback.Object { owned = false }) else None))

(* Whether [t], its mode looked through, is a reference type that is no
   foreign handle: the type of a subject that crosses as a context (spec
   ffi.md §3.8). *)
let context st (t : Tty.t) =
  let t = Tty.strip_mode t in
  Types.is_reference st.types t && match Types.definition st.types t with Some (Types.Handle _) -> false | _ -> true

(* Whether C can be handed a value of the function type [fv]'s subject as
   a context: only a foreign method whose subject is a context of the same
   type passes one (spec ffi.md §3.8), so a lambda whose subject is no
   foreign method's context needs no C entry, and the address its entry
   would hold does not keep it from being inlined. A generic foreign
   method's subject is matched by its type's name. *)
let context_reached st (fv : Tty.verb) =
  let head t =
    match Tty.strip_mode t with
    | Tty.Named (tid, _) -> Some (`Named tid)
    | Tty.Intrinsic { namespace; name; _ } -> Some (`Intrinsic (namespace, name))
    (* Default: no other type is a context's type. *)
    | _ -> None
  in
  match fv.Tty.this_ with
  | None -> true
  | Some t ->
      let wanted = head t in
      Hashtbl.fold
        (fun key _ found ->
          found
          ||
          match Hashtbl.find_opt st.verbs key with
          | Some v -> (
              match (v.signature.S.kind, v.signature.S.params) with
              | S.Method, (this_ : S.param) :: _ -> head this_.S.ty = wanted
              | _ -> false)
          | None -> false)
        st.foreign_verbs false

(* The C signature of the function type [fv], when C can call a value of
   that type: no abort, no subject but a context, which C passes first as
   a `void *` (spec ffi.md §3.8), and C types for its parameters and
   result, where a `Unit` result returns nothing. *)
let rec c_signature st span (fv : Tty.verb) =
  match signature st span fv with exception C_views.Exhausted -> None | s -> s

and signature st span (fv : Tty.verb) =
  let subject =
    match fv.Tty.this_ with None -> Some [] | Some t when context st t -> Some [ Some Callback.Context ] | Some _ -> None
  in
  match subject with
  | Some subject when Option.is_none fv.Tty.abort -> (
      let takes = subject @ List.map (c_param st span) fv.Tty.params in
      let gives =
        match Tty.strip_mode fv.Tty.ret with
        | r when Tty.prim r = Some (Tst.Intrinsic.Unit, []) -> Some Callback.Nothing
        | r -> c_shape st span r
      in
      match gives with
      | Some gives when List.for_all Option.is_some takes -> Some (List.filter_map Fun.id takes, gives)
      | _ -> None)
  | _ -> None

(* Whether objects of the Zane type [t], its mode looked through, may be
   C-held (packages.md §8.5): a reference struct or variant, or a distinct
   type of one, as Tst.Foreign_decls.c_held decides. *)
let rec c_held st (t : Tty.t) =
  let t = Tty.strip_mode t in
  match (t, Types.definition st.types t) with
  | Tty.Named _, Some (Types.Distinct u) -> c_held st u
  | Tty.Named _, Some (Types.Struct _ | Types.Variant _) -> Types.is_reference st.types t
  (* Default: only a distinct type over one, and a struct or variant held by reference, are held by
     C; any other type is not. *)
  | _ -> false

(* The C signature of an exported lambda of the function type [fv]
   (packages.md §8.2, §8.5): what [c_signature] accepts, and C-held objects
   too, each passed as a pointer to the object's bytes. A `^T` result is a
   new object C is given; a `T` parameter or a subject borrows one, and a
   `this T mut` subject writes it; a `^T` parameter ends one. With a
   `this T mut` subject, a value whose lists C reads as views may also be
   the result, a list or a C-compatible value type that holds one, which
   lives in the subject's scope. *)
let rec export_signature st span (fv : Tty.verb) =
  match exported st span fv with exception C_views.Exhausted -> None | s -> s

and exported st span (fv : Tty.verb) =
  if Option.is_some fv.Tty.abort then None
  else
    let held role t =
      let t = Tty.strip_mode t in
      let shared =
        match st.c_held_shared with None -> true | Some ts -> List.exists (Tty.same t) ts
      in
      let layout = layout st span t in
      Callback.Held { role; ty = ty st span t; layout; shared; serialized = shared && Layout.holds_handle (Hashtbl.find_opt st.layouts) layout }
    in
    let param (t : Tty.t) =
      match t with
      | Tty.Roaming inner when c_held st inner -> Some (held Callback.Ended inner)
      | _ when (not (Tty.is_roaming t)) && c_held st t -> Some (held Callback.Borrowed t)
      (* Default: any other parameter crosses as its C shape, or not at all. *)
      | _ -> c_param st span t
    in
    let subject =
      Option.map (fun t -> if c_held st t then Some (held (if fv.Tty.is_mut then Callback.Written else Callback.Borrowed) t) else None) fv.Tty.this_
    in
    let takes = Option.to_list subject @ List.map param fv.Tty.params in
    let gives =
      match fv.Tty.ret with
      | Tty.Roaming inner when c_held st inner -> Some (held Callback.Made inner)
      (* Default: any other result crosses as its C shape, or not at all. *)
      | r -> (
          match Tty.strip_mode r with
          | r when Tty.prim r = Some (Tst.Intrinsic.Unit, []) -> Some Callback.Nothing
          | r when fv.Tty.is_mut && Option.is_some fv.Tty.this_ && (Types.is_list r || Option.is_some (converted st span r)) ->
              Some (Callback.Lent { layout = layout st span r; ty = ty st span r; convert = converted st span r })
          | r -> c_shape st span r)
    in
    match gives with
    | Some gives when List.for_all Option.is_some takes -> Some (List.filter_map Fun.id takes, gives)
    | _ -> None

(* How a value of the Zane type [t] is passed to C (spec ffi.md §3.3), which
   semantics has already checked is possible. *)
let crossing st span (t : Tty.t) : Foreign.crossing =
  let t = Tty.strip_mode t in
  let plan () =
    match C_views.plan st span ~narrow:false t with
    | exception C_views.Exhausted ->
        Diagnostic.bug ~span ("lowering: the conversion of `" ^ Tty.to_string t ^ "`, which semantics let cross, is too large to plan")
    | plan -> plan
  in
  match t with
  | _ when Tty.prim t = Some (Tst.Intrinsic.Bool, []) -> Foreign.Bool
  | _ when Tty.prim t = Some (Tst.Intrinsic.Unit, []) -> Foreign.Unit
  (* A context is the address of the subject's place (§3.8), whatever
     reference type it is: a reference struct, or an intrinsic one such as
     a `ListRef` or a worker pool, which pass 5 accepts as a context too. *)
  | _ when context st t -> Foreign.Address
  | _ when Types.scalar t -> Foreign.Scalar (ty st span t)
  (* A list's slot holds its `zane_span`, whose count is 64 bits wide
     whatever the handle's (Codegen.Emit). *)
  | _ when Types.is_list t -> ( match plan () with Some plan -> Foreign.Converted plan | None -> Foreign.View)
  | _ when Types.is_text t -> Foreign.View
  | _ when Option.is_some (Types.array_of t) -> (
      match Nodes.Ty.size_align (ty st span t) with
      | 0, _ | _, 1 -> Foreign.Address
      | size, align -> Foreign.Elements { size; align })
  (* A function value hands C its lambda's C entry (ffi-F11), which only a
     lambda of a type that [c_signature] accepts has. *)
  | Tty.Verb fv when Option.is_some (c_signature st span fv) -> Foreign.Function
  | Tty.Verb _ -> Diagnostic.bug ~span ("lowering: C cannot call `" ^ Tty.to_string t ^ "`, which semantics let cross")
  | Tty.Named _ -> (
      match Types.definition st.types t with
      (* A foreign capability's place is its C global (Lower), so C is
         passed the place's address (spec ffi.md §5.1). *)
      | Some (Types.Handle { Tst.Handle.extern = Some _; _ }) -> Foreign.Address
      | Some (Types.Handle _) -> Foreign.Handle
      | _ -> (
          (* A struct that holds a list is converted from its Zane layout,
             which its slot holds, a list there as its handle; its own
             handle, if it is one list, is a `zane_span` in the slot. *)
          match plan () with Some plan -> Foreign.Converted plan | None -> Foreign.Value))
  (* Default: a type that crosses into C as nothing it lays out is a compiler bug, and stops the
     build. *)
  | _ -> Diagnostic.bug ~span ("lowering: `" ^ Tty.to_string t ^ "` crosses into C as nothing it lays out")

(* The value [v] of the Zane type [t], in the layout C gives [t]: a
   C-compatible value type with its fields in declaration order
   (Callback.to_c). *)
let in_c st span t (v : Expr.t) =
  match c_shape st span t with Some s when Callback.moved s -> Callback.to_c s v | _ -> v

(* The thunk of the verb whose function is [symbol]. *)
let thunk symbol = symbol ^ ".ffi"

(* A handle C returned: stamped as it is made (docs/design/ffi.md ffi-F12),
   and a null pointer, which the runtime stamps 0, aborts the call with
   `Unit` when the verb declares that abort, and otherwise stops the
   program (spec ffi.md §3.5). *)
let made st ctx span (v : verb) (call : Expr.t) =
  let node t node = { Expr.node; ty = t } in
  let pointer = fresh st and stamp = fresh st in
  let pointer_ = node Nodes.Ty.Ptr (Expr.Local pointer) and stamp_ = node Nodes.Ty.I64 (Expr.Local stamp) in
  let made = node Nodes.Ty.I64 (Expr.Runtime { fn = Runtime.Handle_made; args = [ pointer_ ] }) in
  let zero = node Nodes.Ty.I64 (Expr.Int 0L) in
  let null = node Nodes.Ty.I1 (Expr.Binary { op = Expr.Eq; left = stamp_; right = zero }) in
  let refused =
    match v.signature.S.abort with
    | Some _ -> ctx.abort span (node Nodes.Ty.Void Expr.Unit)
    | None -> [ Stat.Eval (node Nodes.Ty.Void (Expr.Runtime { fn = Runtime.No_object; args = [] })) ]
  in
  let handle = node (ty st span v.signature.S.ret) (Expr.Record [ (0, pointer_); (1, stamp_) ]) in
  [
    Stat.Let { id = pointer; value = call };
    Stat.Let { id = stamp; value = made };
    Stat.If { cond = null; body = refused };
    Stat.Return (st.returns handle);
  ]

(* Whether the handle type [tid] stands for state outside the program. *)
let outside st tid =
  match Hashtbl.find_opt st.handle_kinds tid with
  | Some (T.Decl.Capability | T.Decl.Outside _) -> true
  | Some T.Decl.Data | None -> false

(* The generic foreign verb's C function [f] for the instance whose
   parameters are [params]: an instance whose context holds a foreign
   capability or an outside handle as a type argument reaches it, as a
   context declared with that field does (ffi.md §5.2). [mut] is whether the
   verb is `mut`. *)
let at_instance st ~mut (f : T.Foreign.t) (params : T.Parameter.t list) =
  match params with
  | { T.Parameter.subject = true; local; _ } :: _ when Types.holds_outside st.types ~outside:(outside st) local.T.Local.ty ->
      { f with T.Foreign.access = (if mut then T.Foreign.Writes else T.Foreign.Reads) }
  | _ -> f

(* The states outside the program that a call reaches through its
   parameters [params] (spec ffi.md §5.2, docs/design/ffi.md ffi-F23), and the
   slots it passes the thunk after theirs: for each outside handle among a
   context's own fields, its value, whose first word is its C object's
   pointer, read by [lower] as the field is read anywhere. *)
let states st span ~lower (params : T.Local.t list) =
  let reached slot (t : Tty.t) =
    match handle_kind st (Tty.strip_mode t) with
    | Some T.Decl.Capability -> (
        match Tty.strip_mode t with
        | Tty.Named (tid, _) -> Some (capability_state st tid)
        (* Default: only a named type is declared a handle, as [handle_kind] reads it. *)
        | _ -> Diagnostic.bug "lowering: a foreign capability is no named type")
    | Some (T.Decl.Outside _) -> Some (Foreign.Of_handle slot)
    | Some T.Decl.Data | None -> None
  in
  let direct = List.filter_map Fun.id (List.mapi (fun i (p : T.Local.t) -> reached i p.T.Local.ty) params) in
  match params with
  | this_ :: _ when context st this_.T.Local.ty ->
      let struct_, fields = Types.outside_fields st.types ~outside:(outside st) this_.T.Local.ty in
      let at node ty = { T.Expr.node; ty; span } in
      let target = at (T.Expr.Var (T.Name_ref.Local this_)) struct_ in
      let field (states, slots) (slot, (name, t)) =
        match reached (List.length params + List.length slots) t with
        | Some (Foreign.Of_handle _ as s) ->
            let handle = ty st span (Tty.strip_mode t) in
            let read = lower (at (T.Expr.Field { target; field = name; slot }) t) in
            let value = if Tty.is_ref t then { Expr.node = Expr.Deref read; ty = handle } else read in
            (states @ [ s ], slots @ [ value ])
        | Some (Foreign.Of_capability _ as s) -> (states @ [ s ], slots)
        | None -> (states, slots)
      in
      List.fold_left field (direct, []) fields
  | _ -> (direct, [])

(* The function's body: [params] are its parameters' locals, as [env]
   binds them, and [f] is the C function the verb names. [lower] lowers an
   expression in the body. *)
let body st ctx env span ~lower (v : verb) (f : T.Foreign.t) : Stat.t list =
  let symbol = Verbs.symbol st v in
  let arg (p : T.Local.t) =
    let t = ty st span p.T.Local.ty in
    let value =
      match Hashtbl.find_opt env p.T.Local.id with
      | Some (Slot id) -> { Expr.node = Expr.Local id; ty = t }
      | Some (Pointer id) -> { Expr.node = Expr.Deref { Expr.node = Expr.Local id; ty = Nodes.Ty.Ptr }; ty = t }
      | _ -> Diagnostic.bug ~span "lowering: a foreign verb's parameter has no slot"
    in
    match (crossing st span p.T.Local.ty, value.Expr.node) with
    (* A place is passed by its address, an array's included (ffi-F10). *)
    | ((Foreign.Address | Foreign.Elements _) as c), Expr.Local id -> (c, { Expr.node = Expr.Address id; ty = Nodes.Ty.Ptr })
    | ((Foreign.Address | Foreign.Elements _) as c), Expr.Deref p -> (c, p)
    (* A struct goes in C's layout, its fields in declaration order. *)
    (* Default: only a value-crossing struct is laid out for C; any other crossing passes the value
       as it is. *)
    | Foreign.Value, _ -> (Foreign.Value, in_c st span p.T.Local.ty value)
    (* Default: any other crossing passes the value as it is. *)
    | c, _ -> (c, value)
  in
  (* A string whose C parameter is a `const char *` is passed terminated. *)
  let c_params = match f.T.Foreign.c_function with C_interface.Function { params; _ } -> params | _ -> [] in
  let terminated i (c, value) =
    match (c, List.nth_opt c_params i) with
    | Foreign.View, Some p when C_interface.is_c_string p -> (Foreign.Terminated, value)
    | _ -> (c, value)
  in
  let args = List.mapi terminated (List.map arg (locals v)) in
  let ret = v.signature.S.ret in
  let result = crossing st span ret in
  let shape = match result with Foreign.Value -> c_shape st span ret | _ -> None in
  let call_ty =
    match (result, shape) with
    | Foreign.Unit, _ -> Nodes.Ty.Void
    | Foreign.Handle, _ -> Nodes.Ty.Ptr
    | _, Some s -> Callback.c s
    | _ -> ty st span ret
  in
  let states, slots = if f.T.Foreign.access = T.Foreign.Pure then ([], []) else states st span ~lower (locals v) in
  let call =
    { Expr.node = Expr.Foreign_call { thunk = thunk symbol; args = List.map snd args @ slots }; ty = call_ty }
  in
  let package = match v.signature.S.home with S.Package p -> p | S.Namespace n -> n in
  (* Every instance of a generic foreign verb calls the one C function
     (ffi.md §3.1), each through a thunk of its own symbol, since one
     instance's context may hold a capability and another's not. *)
  let entry =
    {
      Foreign.thunk = thunk symbol;
      package;
      c_function = f.T.Foreign.symbol;
      params = List.map fst args;
      result;
      capability = f.T.Foreign.access <> T.Foreign.Pure;
      writes = f.T.Foreign.access = T.Foreign.Writes;
      states;
      instance = v.instance <> [];
    }
  in
  if not (List.mem entry st.thunks) then st.thunks <- entry :: st.thunks;
  match result with
  | Foreign.Unit -> [ Stat.Eval call ]
  (* A string C returns is taken before anything else runs (ffi-F10): a block
     that `zane_bytes_alloc` gave C during the call is taken unchanged, and
     any other bytes, which are C's own, are copied into a block of the
     string's own. *)
  | Foreign.View ->
      (* The mark is a value the take reads, not state the expect sets,
         so a fold that makes the whole take a constant leaves an expect
         that changes nothing. *)
      let runtime fn args ty = { Expr.node = Expr.Runtime { fn; args }; ty } in
      let mark = fresh st in
      [
        Stat.Let { id = mark; value = runtime Runtime.Text_expect [] Nodes.Ty.I64 };
        Stat.Return
          (st.returns (runtime Runtime.Text_taken [ call; { Expr.node = Expr.Local mark; ty = Nodes.Ty.I64 } ] Nodes.Ty.Handle));
      ]
  | Foreign.Handle -> made st ctx span v call
  (* A struct comes back in C's layout and is rebuilt in the Zane layout. *)
  | _ -> (
      match shape with
      | Some s when Callback.moved s ->
          let id = fresh st in
          let back = Callback.of_c s { Expr.node = Expr.Local id; ty = call_ty } in
          [ Stat.Let { id; value = call }; Stat.Return (st.returns back) ]
      | _ -> [ Stat.Return (st.returns call) ])
