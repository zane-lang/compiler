(* One function of the code-generation tree as a GPU compute shader
   (docs/experiments/gpu-kernels).

   A shader has no pointers that a function may keep, no function values and
   no recursion, so the translation runs the calls it can follow and writes
   what is left. Every call is expanded where it is made. An address is
   known to the translation as a place: a variable of the shader and a path
   into it, or a byte of an input buffer. A list is known as the place of its
   first element and its count, and a function value as the function's symbol.
   Numbers, and structs, sums and arrays of numbers, are values of the
   shader. For every other operation, such as an allocation, a string or a call
   into the runtime, this module raises [Wgsl.Refused].

   Inputs are read only and stay where they are: a local that a program fills
   from an input and never changes is that input's place, so reading one
   member of a large value reads that member alone. *)

open Cgt.Nodes
module Machine = Cgt.Machine
module Runtime = Cgt.Runtime
module Traverse = Cgt.Traverse

let refuse fmt = Wgsl.refuse fmt
let p = Printf.sprintf

(* ---------------------------------------------------------------------- *)
(* Values                                                                 *)
(* ---------------------------------------------------------------------- *)

type step = Field of string | At of string

(* A local that is one place of an input, by the calls it is inside and its
   number: when the program turns out to write to it, the translation starts
   again with the local in [copied], which gives it a variable. *)
type key = int list * int

type address =
  | Var of { root : string; steps : step list }
  | Buffer of { buffer : string; offset : string; rem : Wgsl.rem; owner : key option }

type value =
  | Nothing
  (* A shader value: a literal, or a name that keeps its value. *)
  | Atom of string
  | Address of address
  (* The address of a local that is no shader value, and the members leading
     to the part of it that the address names. *)
  | Slot of binding * int list
  | List of { items : address; count : string }
  | Fields of value array
  (* A member that is a shader value, still in its place in an input. *)
  | Placed of address * Ty.t
  | Code of string

and state =
  | Unset
  (* A value that never changes. *)
  | Fixed of value
  (* A value whose shader names are variables, which each assignment
     overwrites. *)
  | Moving of value
  | In_place of address

and binding = { key : key; ty : Ty.t; mutable state : state }

exception Copy of key

(* Where a [Leave] or a [Return] goes. An expansion that every way out leaves
   at its end needs no jump. Any other is a shader loop that runs once, which
   `break` ends, and one left from inside an inner loop sets [flag], which
   each loop on the way out tests. *)
type target = { flag : string; jumps : bool; mutable flagged : bool }

type loop = { target : target option; mutable passing : target list }

type frame = {
  func : string;
  path : int list;
  locals : (int, binding) Hashtbl.t;
  (* The locals that a statement assigns after their first value, and those
     whose address an expression takes. *)
  assigned : (int, unit) Hashtbl.t;
  taken : (int, unit) Hashtbl.t;
  labels : (int, target) Hashtbl.t;
  exit : target;
  result : binding;
}

type t = {
  wgsl : Wgsl.t;
  funcs : (string, Func.t) Hashtbl.t;
  (* The value of a package constant, by its maker's symbol. *)
  constant : string -> (Ty.t * Optimize.Value.const) option;
  constants : (string, value) Hashtbl.t;
  copied : (key, unit) Hashtbl.t;
  mutable out : Buffer.t;
  vars : Buffer.t;
  globals : Buffer.t;
  mutable next : int;
  mutable calls : int;
  mutable inside : string list;
  mutable loops : loop list;
  (* The jump the block being written has ended with. *)
  mutable dead : target option;
}

(* Raised where a statement goes on after a jump out of it: nothing after the
   jump runs, so nothing more of the statement is written. *)
exception Unreachable

let fresh st what =
  st.next <- st.next + 1;
  p "%s%d" what st.next

(* No shader needs more, and no driver compiles more in reasonable time. *)
let largest = 1 lsl 22

let raw st s =
  if Buffer.length st.out > largest then refuse "grows past %d bytes of shader once every call in it is expanded" largest;
  Buffer.add_string st.out s;
  Buffer.add_char st.out '\n'

(* A shader's compiler refuses a statement after a jump. *)
let line st s = if st.dead = None then raw st s

let variable st ty =
  let v = fresh st "v" in
  Buffer.add_string st.vars (p "var %s: %s;\n" v ty);
  v

(* A shader expression as an operand: an identifier or a literal as it is, and
   any other expression bound to an identifier. *)
let named st s =
  let t = fresh st "t" in
  line st (p "let %s = %s;" t s);
  t

(* The operand [a] of type [ty] in a variable when it is a literal, so that
   the shader's compiler leaves the operation on it to the GPU. *)
let hidden st ty a =
  if Wgsl.is_literal a then begin
    let v = variable st ty in
    line st (p "%s = %s;" v a);
    named st v
  end
  else a

let path root steps =
  root ^ String.concat "" (List.rev_map (function Field f -> "." ^ f | At i -> p "[%s]" i) steps)

(* Default: only a [Ptr] and its 32-bit form are addresses of places. *)
let ptr_like = function Ty.Ptr | Ty.Ref -> true | _ -> false

(* Whether a shader value stands for the values of [t]. *)
let shader t = not (Ty.holds_address t)

(* ---------------------------------------------------------------------- *)
(* Places                                                                 *)
(* ---------------------------------------------------------------------- *)

let moved_by k offset = if k = 0 then offset else if offset = "0u" then p "%du" k else p "%s + %du" offset k

let step st address ~field ~bytes =
  match address with
  | Var { root; steps } -> Var { root; steps = Field field :: steps }
  | Buffer b ->
      let offset = moved_by bytes b.offset in
      Buffer { b with offset = (if bytes = 0 || b.offset = "0u" then offset else named st offset); rem = Wgsl.shifted b.rem bytes }

(* The place of member [i] of a struct, or of case [i]'s payload in a sum. *)
let member st address (within : Ty.t) i =
  match within with
  | Ty.Struct _ | Ty.Packed (Ty.Struct _) ->
      step st address ~field:(p "m%d" i) ~bytes:(List.nth (Ty.member_offsets within) i)
  | Ty.Sum _ | Ty.Packed (Ty.Sum _) -> step st address ~field:(p "p%d" i) ~bytes:(Ty.payload_at within)
  (* Default: lowering names members of structs and sums alone. *)
  | _ -> Diagnostic.bug ("kernel: a member of " ^ Ty.to_string within)

let part (within : Ty.t) i =
  match within with
  | Ty.Struct ts | Ty.Packed (Ty.Struct ts) | Ty.Sum ts | Ty.Packed (Ty.Sum ts) -> List.nth ts i
  (* Default: lowering names members of structs and sums alone. *)
  | _ -> Diagnostic.bug ("kernel: a part of " ^ Ty.to_string within)

let load st address (ty : Ty.t) =
  if Wgsl.empty ty then Nothing
  else if not (shader ty) then refuse "reads an address out of a value"
  else
    match address with
    | Var { root; steps } -> Atom (named st (path root steps))
    | Buffer { buffer; offset; rem; _ } -> Atom (named st (p "%s(%s)" (Wgsl.read st.wgsl buffer rem ty) offset))

(* ---------------------------------------------------------------------- *)
(* Values that are no shader value                                        *)
(* ---------------------------------------------------------------------- *)

(* [v] with [f] applied to each shader name in it that a run of the kernel
   may give another value, with the name's type. [ty] is [v]'s own type when
   it is a shader value. *)
let rec rename f v =
  let address = function
    | Var { root; steps } -> Var { root; steps = List.map (function At i -> At (f "u32" i) | Field _ as s -> s) steps }
    | Buffer b -> Buffer { b with offset = f "u32" b.offset }
  in
  match v with
  | Nothing | Code _ | Slot _ | Atom _ | Placed _ -> v
  | Address a -> Address (address a)
  | List { items; count } -> List { items = address items; count = f "i64" count }
  | Fields vs -> Fields (Array.map (rename f) vs)

(* The atoms of a struct that holds an address among its members have types
   of their own, so each is renamed by its member's type. *)
let rec rename_typed st f (ty : Ty.t) v =
  match (v, ty) with
  (* Default: an atom is renamed by its type, whatever that is. *)
  | Atom a, _ -> Atom (f (Wgsl.name st.wgsl ty) a)
  | Fields vs, (Ty.Struct ts | Ty.Packed (Ty.Struct ts)) -> Fields (Array.of_list (List.map2 (rename_typed st f) ts (Array.to_list vs)))
  (* Default: only a struct has members to rename one by one. *)
  | _ -> rename f v

let same_shape = "holds one of several lists, references or functions, chosen while it runs"

(* Writes [v] over the variables of [old], which must name the same places
   and functions. *)
let rec overwrite st old v =
  let set x y = if x <> y then line st (p "%s = %s;" x y) in
  let address a b =
    match (a, b) with
    | Var x, Var y when x.root = y.root && List.length x.steps = List.length y.steps ->
        List.iter2
          (fun s t -> match (s, t) with At i, At j -> set i j | Field f, Field g when f = g -> () | _ -> refuse "%s" same_shape)
          x.steps y.steps
    | Buffer x, Buffer y when x.buffer = y.buffer && x.rem = y.rem -> set x.offset y.offset
    | _ -> refuse "%s" same_shape
  in
  match (old, v) with
  | Nothing, Nothing -> ()
  | Atom x, Atom y -> set x y
  | Address a, Address b -> address a b
  | List a, List b ->
      address a.items b.items;
      set a.count b.count
  | Fields a, Fields b when Array.length a = Array.length b -> Array.iter2 (overwrite st) a b
  | Code a, Code b when a = b -> ()
  | Slot (a, x), Slot (b, y) when a == b && x = y -> ()
  | _ -> refuse "%s" same_shape

(* [v] as the value of variables, which later statements overwrite: a member
   still in an input is read, and the remainder of a place that a later
   statement may give another one is not known. *)
let rec loosened st = function
  | Address (Buffer b) -> Address (Buffer { b with rem = None })
  | List { items = Buffer b; count } -> List { items = Buffer { b with rem = None }; count }
  | Fields vs -> Fields (Array.map (loosened st) vs)
  | Placed (a, ty) -> load st a ty
  | v -> v

let read_state st b =
  match b.state with
  | Fixed v -> v
  | Moving v -> rename_typed st (fun _ x -> named st x) b.ty v
  | In_place a -> load st a b.ty
  | Unset -> if Wgsl.empty b.ty then Nothing else refuse "reads a local before the program gives it a value"

let rec at_path st b v = function
  | [] -> v
  | i :: rest -> (
      match v with
      | Fields vs -> at_path st b vs.(i) rest
      | _ -> refuse "reads a member of a value that has none in a shader")

(* What the members [into] of the local [b] lead to: a place, when they lead
   into a shader value that is in an input or in a variable; otherwise
   [None], and [Slot (b, into)] stands for the part. *)
let spot st b into =
  let rec within a ty = function [] -> a | i :: rest -> within (member st a ty i) (part ty i) rest in
  let rec go v ty into =
    match (v, into) with
    | Fields vs, i :: rest -> go vs.(i) (part ty i) rest
    | Placed (Buffer a, _), _ -> Some (within (Buffer { a with owner = Some b.key }) ty into)
    | Placed (a, _), _ -> Some (within a ty into)
    | Atom x, _ -> (
        match (b.state, into) with
        | Moving _, _ -> Some (within (Var { root = x; steps = [] }) ty into)
        | _, [] -> None
        (* A value that is bound with `let` is copied to a variable, so that the
           part has a variable to belong to. *)
        | _ -> raise (Copy b.key))
    | _ -> None
  in
  match b.state with Fixed v | Moving v when not (shader b.ty) -> go v b.ty into | Fixed _ | Moving _ | Unset | In_place _ -> None

(* A local's first value or a later one. [again] is whether the program may
   assign the local after this. *)
let assign st b ~again v =
  match b.state with
  | Moving old -> overwrite st old (loosened st v)
  | (Unset | Fixed _ | In_place _) when again ->
      let v = loosened st v in
      b.state <-
        Moving
          (rename_typed st
             (fun ty x ->
               let name = variable st ty in
               line st (p "%s = %s;" name x);
               name)
             b.ty v)
  | Unset | Fixed _ | In_place _ -> b.state <- Fixed v

(* ---------------------------------------------------------------------- *)
(* Failures while the kernel runs                                         *)
(* ---------------------------------------------------------------------- *)

(* An integer literal's value. *)
let known s = if Wgsl.is_literal s then Scanf.sscanf_opt s "%Ldli%!" Fun.id else None

(* An index out of range stops a program. A shader cannot, so this
   invocation records the index and the count in `stopped`, for the host to
   stop the program with, and ends. *)
let check st index count =
  let inside =
    match (known index, known count) with
    | Some i, Some n -> Int64.compare i 1L >= 0 && Int64.compare i n <= 0
    | _ -> false
  in
  if not inside then line st (p "if (%s < 1li || %s > %s) { stop(%s, %s); return; }" index index count index count)

let stop_function =
  "fn stop(index: i64, count: i64) { if (atomicAdd(&stopped[0], 1u) == 0u) { let i = bitcast<u64>(index); let n = bitcast<u64>(count); \
   atomicStore(&stopped[1], u32(i & 4294967295lu)); atomicStore(&stopped[2], u32(i >> 32u)); atomicStore(&stopped[3], u32(n & \
   4294967295lu)); atomicStore(&stopped[4], u32(n >> 32u)); } }\n"

(* The place of an array's or a list's element. *)
let element st items index stride =
  match (items, known index) with
  | Var { root; steps }, Some i -> Var { root; steps = At (p "%Ldu" (Int64.pred i)) :: steps }
  | Var { root; steps }, None -> Var { root; steps = At (named st (p "u32(%s - 1li)" index)) :: steps }
  | Buffer _, Some i -> step st items ~field:"" ~bytes:((Int64.to_int i - 1) * stride)
  | Buffer b, None ->
      let at = p "u32(%s - 1li) * %du" index stride in
      Buffer
        {
          b with
          offset = named st (if b.offset = "0u" then at else p "%s + %s" b.offset at);
          rem = (if stride land 3 = 0 then b.rem else None);
        }

(* What a runtime function would do that a shader cannot. *)
let refused_runtime (fn : Runtime.fn) =
  match fn with
  | Runtime.Print -> "prints"
  | Runtime.List_new | Runtime.List_push | Runtime.List_append | Runtime.List_reserve | Runtime.List_room | Runtime.List_copy ->
      "makes a list"
  | Runtime.Text_i64 | Runtime.Text_i32 | Runtime.Text_f32 | Runtime.Text_f64 | Runtime.Text_bytes | Runtime.Text_pieces | Runtime.Text_join
  | Runtime.Text_equal | Runtime.Text_hash ->
      "makes or reads a string"
  | Runtime.Box | Runtime.Box_in | Runtime.Box_held -> "makes a boxed value"
  | Runtime.Constant_begin | Runtime.Constant_end -> "reads a package constant that has no value until the program runs"
  (* Default: the other functions allocate, wait or reach the system, and the function's own name is
     the clearest reason. *)
  | fn -> "calls the runtime function `" ^ Runtime.name fn ^ "`"

(* ---------------------------------------------------------------------- *)
(* Leaving an expansion                                                   *)
(* ---------------------------------------------------------------------- *)

(* How many statements of [body] satisfy [exit], anywhere in it, and how
   many of them are where [body] ends anyway. *)
let exits exit body =
  let all = ref 0 in
  Traverse.walk_stats ignore (fun s -> if exit s then incr all) body;
  let rec last body =
    match List.rev body with
    | [] -> 0
    | s :: _ when exit s -> 1
    | (Stat.If { body; _ } | Stat.Scope { body; _ }) :: _ -> last body
    | Stat.Switch { cases; _ } :: _ -> List.fold_left (fun n (_, body) -> n + last body) 0 cases
    (* Default: any other last statement is no way out. *)
    | _ -> 0
  in
  (!all, last body)

let leave st (target : target) =
  if target.jumps then begin
    let rec out = function
      | { target = Some t; _ } :: _ when t == target -> ()
      | loop :: rest ->
          if not (List.memq target loop.passing) then loop.passing <- target :: loop.passing;
          target.flagged <- true;
          out rest
      | [] -> Diagnostic.bug "kernel: a jump to an expansion that is not open"
    in
    let direct = match st.loops with { target = Some t; _ } :: _ -> t == target | _ -> false in
    out st.loops;
    if not direct then line st (p "%s = true;" target.flag);
    line st "break;"
  end;
  st.dead <- Some target

(* [body] up to its first jump. *)
let reached body = try body () with Unreachable -> ()

(* [body] in a shader loop, and after it the jumps that pass through it. *)
let looped st ?target body =
  let loop = { target; passing = [] } in
  st.loops <- loop :: st.loops;
  raw st "loop {";
  reached body;
  Option.iter (fun _ -> line st "break;") target;
  st.dead <- None;
  raw st "}";
  st.loops <- List.tl st.loops;
  List.iter (fun (t : target) -> line st (p "if (%s) { break; }" t.flag)) loop.passing

let braces st head body =
  raw st (head ^ " {");
  reached body;
  st.dead <- None;
  raw st "}"

(* [body], which [target] leaves. *)
let targeted st target body =
  if not target.jumps then begin
    reached body;
    match st.dead with
    | Some t when t == target -> st.dead <- None
    | Some _ -> raise Unreachable
    | None -> ()
  end
  else begin
    let before = st.out in
    st.out <- Buffer.create 256;
    looped st ~target body;
    let inner = st.out in
    st.out <- before;
    if target.flagged then begin
      Buffer.add_string st.vars (p "var %s: bool;\n" target.flag);
      line st (p "%s = false;" target.flag)
    end;
    Buffer.add_buffer st.out inner
  end

(* ---------------------------------------------------------------------- *)
(* Constants                                                              *)
(* ---------------------------------------------------------------------- *)

(* A value the compiler computed, as a shader expression of literals. *)
let rec literal st (ty : Ty.t) (c : Optimize.Value.const) =
  let module V = Optimize.Value in
  match (c, ty) with
  (* Default: the constant determines the literal; its type only spells it. *)
  | V.Int i, _ -> Wgsl.int ty i
  (* Default: a boolean has the same spelling at every type. *)
  | V.Bool b, _ -> string_of_bool b
  (* Default: the type only spells the float. *)
  | V.Float f, _ -> (
      ignore (Wgsl.name st.wgsl ty);
      match Wgsl.float ty f with Some s -> s | None -> refuse "reads a constant that holds an infinity or a NaN")
  | V.Record cs, (Ty.Struct ts | Ty.Packed (Ty.Struct ts)) ->
      p "%s(%s)" (Wgsl.name st.wgsl ty) (String.concat ", " (List.map (fun (i, t) -> literal st t cs.(i)) (Wgsl.held ts)))
  | V.Record cs, Ty.Array (e, _) ->
      p "%s(%s)" (Wgsl.name st.wgsl ty) (String.concat ", " (List.map (literal st e) (Array.to_list cs)))
  | V.Case (live, c), (Ty.Sum ts | Ty.Packed (Ty.Sum ts)) ->
      p "%s(%s)" (Wgsl.name st.wgsl ty)
        (String.concat ", "
           (p "%du" live :: List.map (fun (i, t) -> if i = live then literal st t c else Wgsl.zero st.wgsl t) (Wgsl.held ts)))
  (* Default: a packed type holds the same constant as the type inside it. *)
  | _, Ty.Packed ty -> literal st ty c
  (* Default: a string, a boxed payload, a function or a list inside another value. *)
  | _ -> refuse "reads a constant that holds a string, a boxed value or a list inside another value"

let constant_table st ty text =
  let k = fresh st "k" in
  Buffer.add_string st.globals (p "var<private> %s: %s = %s;\n" k ty text);
  Var { root = k; steps = [] }

(* The address of the package constant that [maker] makes. *)
let constant st maker =
  match Hashtbl.find_opt st.constants maker with
  | Some v -> Some v
  | None ->
      let made =
        match st.constant maker with
        | None -> None
        | Some (ty, _) when Wgsl.empty ty -> Some (Slot ({ key = ([], 0); ty; state = Fixed Nothing }, []))
        | Some ((Ty.Handle | Ty.Handle16) as ty, Optimize.Value.List { element; items; _ }) when shader element && not (Wgsl.empty element) ->
            let n = List.length items in
            let table = Ty.Array (element, max 1 n) in
            let text =
              if items = [] then Wgsl.zero st.wgsl table
              else p "%s(%s)" (Wgsl.name st.wgsl table) (String.concat ", " (List.map (literal st element) items))
            in
            let items = constant_table st (Wgsl.name st.wgsl table) text in
            Some (Slot ({ key = ([], 0); ty; state = Fixed (List { items; count = p "%dli" n }) }, []))
        | Some (ty, c) when shader ty -> Some (Address (constant_table st (Wgsl.name st.wgsl ty) (literal st ty c)))
        (* Default: any other constant holds an address. *)
        | Some _ -> refuse "reads a constant that holds a string, a boxed value or a list inside another value"
      in
      Option.iter (Hashtbl.replace st.constants maker) made;
      made

(* ---------------------------------------------------------------------- *)
(* Expressions                                                            *)
(* ---------------------------------------------------------------------- *)

let atom = function Atom a -> a | _ -> refuse "computes with a list, a reference or a function value"

let binding fr id ty =
  match Hashtbl.find_opt fr.locals id with
  | Some b -> b
  | None ->
      let b = { key = (fr.path, id); ty; state = Unset } in
      Hashtbl.replace fr.locals id b;
      b

(* The variable of a local whose values are shader values. *)
let own_variable st b =
  match b.state with
  | In_place (Var _ as a) -> a
  | _ ->
      let a = Var { root = variable st (Wgsl.name st.wgsl b.ty); steps = [] } in
      b.state <- In_place a;
      a

let shader_path = function Var { root; steps } -> path root steps | Buffer _ -> refuse "writes to an input"

let rec expr st fr (e : Expr.t) : value =
  match e.Expr.node with
  | Expr.Unit -> Nothing
  | Expr.Int i -> Atom (Wgsl.int e.Expr.ty i)
  | Expr.Bool b -> Atom (string_of_bool b)
  | Expr.Float f -> (
      let ty = Wgsl.name st.wgsl e.Expr.ty in
      match Wgsl.float e.Expr.ty f with
      | Some s -> Atom s
      | None ->
          let bits, value =
            if e.Expr.ty = Ty.F32 then ("u32", p "%luu" (Int32.bits_of_float f)) else ("u64", p "%Lulu" (Int64.bits_of_float f))
          in
          Atom (named st (p "bitcast<%s>(%s)" ty (hidden st bits value))))
  | Expr.Function f -> Code f
  | Expr.Address id -> (
      match Hashtbl.find_opt fr.locals id with
      | None -> refuse "takes the address of a local that has no value yet"
      | Some b when shader b.ty && not (Wgsl.empty b.ty) -> (
          match b.state with
          | In_place (Buffer a) -> Address (Buffer { a with owner = Some b.key })
          | In_place a -> Address a
          | Unset -> Address (own_variable st b)
          | Fixed _ | Moving _ -> raise (Copy b.key))
      | Some b -> Slot (b, []))
  | Expr.Local _ | Expr.Deref _ | Expr.Snapshot _ | Expr.Member _ | Expr.Payload _ | Expr.Take _ -> (
      match place st fr e with
      | `Address a -> load st a e.Expr.ty
      | `Value v -> v)
  | Expr.Call { fn; args } -> (
      match constant st fn with
      | Some address -> address
      | None -> call st fr fn args)
  | Expr.Call_value { fn; args } -> (
      match expr st fr fn with
      | Code f -> call st fr f args
      | _ -> refuse "calls a function value that is not known when the program is built")
  | Expr.Runtime { fn = Runtime.Array_at; args = [ items; index; count; stride ] } -> (
      let items = expr st fr items in
      let index = atom (expr st fr index) in
      let count = atom (expr st fr count) in
      check st index count;
      match (items, stride.Expr.node) with
      | Address items, Expr.Int stride -> Address (element st items index (Int64.to_int stride))
      (* Default: lowering writes the stride as a number, and only a place has elements. *)
      | _ -> refuse "reads an element of an array of lists, references or functions")
  | Expr.Runtime { fn = Runtime.List_at; args = [ list; index; stride ] } -> (
      let list = expr st fr list in
      let index = atom (expr st fr index) in
      match (pointed st list, stride.Expr.node) with
      | List { items; count }, Expr.Int stride ->
          check st index count;
          Address (element st items index (Int64.to_int stride))
      (* Default: lowering writes the stride as a number, and only a list has elements. *)
      | _ -> refuse "reads an element of a list whose elements a shader does not have")
  | Expr.Runtime { fn; _ } -> refuse "%s" (refused_runtime fn)
  | Expr.Foreign_call _ -> refuse "calls C"
  | Expr.Math { fn; args } -> scalar st fr (Machine.math fn e.Expr.ty) args
  | Expr.Binary { op; left; right } -> (
      match Machine.binary op left.Expr.ty with
      | Some i -> scalar st fr i [ left; right ]
      | None -> refuse "compares two addresses")
  | Expr.Flip x -> (
      match Machine.flip x.Expr.ty with Some i -> scalar st fr i [ x ] | None -> refuse "negates a value that is no number")
  | Expr.Convert x when ptr_like x.Expr.ty && ptr_like e.Expr.ty -> expr st fr x
  | Expr.Convert x -> (
      match Machine.convert x.Expr.ty e.Expr.ty with
      | Some ({ Machine.on = Ty.I8 | Ty.I32 | Ty.I64 | Ty.F32 | Ty.F64; _ } as i) -> scalar st fr i [ x ]
      (* Default: any other conversion is one between addresses and their stored forms. *)
      | _ -> refuse "holds a boxed value")
  | Expr.Expand { label; body; result } ->
      (* Default: only a [Leave] ends an expansion. *)
      let all, last = exits (function Stat.Leave l -> l = label | _ -> false) body in
      let target = { flag = fresh st "left"; jumps = all > last; flagged = false } in
      Hashtbl.replace fr.labels label target;
      let b = Option.map (fun id -> binding fr id e.Expr.ty) result in
      Option.iter (fun b -> if shader b.ty && not (Wgsl.empty b.ty) then ignore (own_variable st b)) b;
      targeted st target (fun () -> stats st fr body);
      (match b with None -> Nothing | Some b -> read_state st b)
  | Expr.Record members ->
      let ts =
        match e.Expr.ty with
        | Ty.Struct ts | Ty.Packed (Ty.Struct ts) -> ts
        | Ty.Array (t, n) -> List.init n (fun _ -> t)
        (* Default: any other record is a list's handle. *)
        | _ -> refuse "makes a list"
      in
      let made = Array.make (List.length ts) Nothing in
      List.iter (fun (i, m) -> made.(i) <- expr st fr m) members;
      if Wgsl.empty e.Expr.ty then Nothing
      else if shader e.Expr.ty then
        Atom
          (named st
             (p "%s(%s)" (Wgsl.name st.wgsl e.Expr.ty) (String.concat ", " (List.map (fun (i, _) -> atom made.(i)) (Wgsl.held ts)))))
      else Fields made
  | Expr.Case { index; payload } ->
      let v = expr st fr payload in
      if not (shader e.Expr.ty) then refuse "makes a variant that holds a list, a reference or a boxed value";
      let ts = Wgsl.cases e.Expr.ty in
      let part (i, t) = if i = index then atom v else Wgsl.zero st.wgsl t in
      Atom (named st (p "%s(%s)" (Wgsl.name st.wgsl e.Expr.ty) (String.concat ", " (p "%du" index :: List.map part (Wgsl.held ts)))))
  | Expr.Offset { base; within; path } -> (
      match expr st fr base with
      | Slot (b, into) -> (
          let into = into @ path in
          match spot st b into with Some a -> Address a | None -> Slot (b, into))
      | v -> (
          let walk (a, within) i = (member st a within i, part within i) in
          match v with
          | Address a -> Address (fst (List.fold_left walk (a, within) path))
          | _ -> refuse "takes the address of a member that has none in a shader"))
  | Expr.Copy { value; _ } | Expr.Escape { value; _ } -> expr st fr value
  | Expr.Held { id; value; _ } ->
      bind st fr id value;
      read_state st (binding fr id value.Expr.ty)
  | Expr.Text _ -> refuse "makes or reads a string"
  | Expr.Make_list _ | Expr.Push _ -> refuse "makes a list"
  | Expr.Box _ -> refuse "makes a boxed value"
  | Expr.Layout _ | Expr.Global _ -> refuse "reaches a variable of the program"

(* The value an address names. *)
and pointed st v =
  match v with
  | Slot (b, into) -> at_path st b (read_state st b) into
  | _ -> refuse "reads through an address that has no place in a shader"

(* The place [e] reads, or its value when it reads none. *)
and place st fr (e : Expr.t) =
  let through v =
    match v with
    | Address a -> `Address a
    | Slot _ -> `Value (pointed st v)
    | Nothing when Wgsl.empty e.Expr.ty -> `Value Nothing
    | _ -> refuse "reads through an address that has no place in a shader"
  in
  match e.Expr.node with
  (* Default: any other expression of an empty type may still have an effect, so it is run. *)
  | _ when Wgsl.empty e.Expr.ty && (match e.Expr.node with Expr.Local _ | Expr.Member _ -> true | _ -> false) -> `Value Nothing
  | Expr.Local id -> (
      match Hashtbl.find_opt fr.locals id with
      | None -> refuse "reads a local before the program gives it a value"
      | Some { state = In_place a; _ } -> `Address a
      | Some b -> `Value (read_state st b))
  | Expr.Deref address | Expr.Snapshot address | Expr.Take { address; _ } -> through (expr st fr address)
  | Expr.Member { value; index } | Expr.Payload { value; index } -> (
      match (place st fr value, value.Expr.ty) with
      (* Default: a member of a place is a place, whatever the type. *)
      | `Address a, within -> `Address (member st a within index)
      (* Default: a list's handle has three members, whatever its form. *)
      | `Value (List { items; count }), _ -> (
          match index with
          | 0 -> `Value (Address items)
          | 1 -> `Value (Atom (if e.Expr.ty = Ty.I32 then named st (p "i32(%s)" (hidden st "i64" count)) else count))
          | _ -> refuse "reads how many elements a list has room for")
      (* Default: a struct's members are values already, whatever the type. *)
      | `Value (Fields vs), _ -> ( match vs.(index) with Placed (a, _) -> `Address a | v -> `Value v)
      | `Value (Atom a), (Ty.Sum _ | Ty.Packed (Ty.Sum _)) -> `Value (Atom (p "%s.p%d" a index))
      (* Default: only a sum names its members by case. *)
      | `Value (Atom a), _ -> `Value (Atom (p "%s.m%d" a index))
      (* Default: a value of any other kind has no members. *)
      | `Value _, _ -> refuse "reads a member of a value that has none in a shader")
  (* Default: any other expression makes its value. *)
  | _ -> `Value (expr st fr e)

and scalar st fr i args =
  let types = List.map (fun (a : Expr.t) -> a.Expr.ty) args in
  let args = List.map (fun a -> atom (expr st fr a)) args in
  let args =
    match (args, types) with
    | first :: rest, ty :: _ when List.for_all Wgsl.is_literal args -> hidden st (Wgsl.name st.wgsl ty) first :: rest
    | _ -> args
  in
  let args =
    match (i.Machine.op, args, types) with
    | (Machine.Shl | Machine.Ashr | Machine.Lshr | Machine.Rotl | Machine.Rotr), [ a; b ], [ _; ty ] ->
        [ a; hidden st (Wgsl.name st.wgsl ty) b ]
    | _ -> args
  in
  Atom (named st (Wgsl.operation st.wgsl i args))

(* A call, expanded here. *)
and call st fr fn args =
  let f =
    match Hashtbl.find_opt st.funcs fn with
    | Some f when f.Func.linkage <> Linkage.Imported -> f
    | _ -> refuse "calls `%s`, whose body is not in this build" fn
  in
  if List.mem fn st.inside then refuse "calls `%s` from inside itself, and a shader has no recursion" fn;
  st.calls <- st.calls + 1;
  let inner = opened st (st.calls :: fr.path) f in
  List.iter2 (fun (id, ty) (a : Expr.t) -> bind_from st fr inner id { a with Expr.ty }) f.Func.params args;
  run st inner f

(* The frame of a call of [f]. *)
and opened st path (f : Func.t) =
  let assigned = Hashtbl.create 16 and taken = Hashtbl.create 16 in
  Traverse.walk_stats
    (* Default: only [Address] takes a local's address. *)
    (fun e -> match e.Expr.node with Expr.Address id -> Hashtbl.replace taken id () | _ -> ())
    (fun s ->
      match s with
      | Stat.Assign { place = { local; deref = false; _ }; _ } -> Hashtbl.replace assigned local ()
      (* Default: only an assignment to the local itself gives it a later value. *)
      | _ -> ())
    f.Func.body;
  (* Default: only a [Return] ends a function. *)
  let all, last = exits (function Stat.Return _ -> true | _ -> false) f.Func.body in
  {
    func = f.Func.symbol;
    path;
    locals = Hashtbl.create 16;
    assigned;
    taken;
    labels = Hashtbl.create 8;
    exit = { flag = fresh st "left"; jumps = all > last; flagged = false };
    result = { key = (path, -1); ty = f.Func.ret; state = Unset };
  }

and run st fr (f : Func.t) =
  let around = st.inside in
  st.inside <- fr.func :: around;
  (* [inside] stays as it is when the body is refused, to name the function
     that was being expanded. A body that leaves only at its last statement gives its value as it
     is. *)
  let v =
    match List.rev f.Func.body with
    | Stat.Return e :: before when not fr.exit.jumps ->
        stats st fr (List.rev before);
        if st.dead <> None then raise Unreachable;
        expr st fr e
    (* Default: any other last statement leaves the result to the returns inside. *)
    | _ ->
        if shader fr.result.ty && not (Wgsl.empty fr.result.ty) then ignore (own_variable st fr.result);
        targeted st fr.exit (fun () -> stats st fr f.Func.body);
        read_state st fr.result
  in
  st.inside <- around;
  v

(* A local's first value. *)
and bind st fr id value = bind_from st fr fr id value

(* The same for a local of [into], whose value [value] is computed in
   [fr]. *)
and bind_from st fr into id (value : Expr.t) =
  let ty = value.Expr.ty in
  let b = binding into id ty in
  let assigned = Hashtbl.mem into.assigned id || Hashtbl.mem st.copied b.key in
  if Wgsl.empty ty then begin
    ignore (expr st fr value);
    b.state <- Fixed Nothing
  end
  else if not (shader ty) then assign st b ~again:assigned (expr st fr value)
  else
    match place st fr value with
    | `Address (Buffer _ as a) when not assigned -> b.state <- In_place a
    | (`Address _ | `Value _) as found ->
        let v = match found with `Address a -> load st a ty | `Value v -> v in
        if assigned || Hashtbl.mem into.taken id then store_local st b v else b.state <- Fixed v

(* The same for a value that no expression makes. *)
and bind_value st fr id ty v =
  let b = binding fr id ty in
  if Wgsl.empty ty then b.state <- Fixed Nothing
  else if shader ty && (Hashtbl.mem fr.assigned id || Hashtbl.mem fr.taken id) then store_local st b v
  else assign st b ~again:(Hashtbl.mem fr.assigned id || Hashtbl.mem st.copied b.key) v

and store_local st b v =
  let a = own_variable st b in
  line st (p "%s = %s;" (shader_path a) (atom v))

(* ---------------------------------------------------------------------- *)
(* Statements                                                             *)
(* ---------------------------------------------------------------------- *)

and stats st fr body = List.iter (fun s -> if st.dead = None then reached (fun () -> stat st fr s)) body

(* A store of [v] into the part of the local [b] that [into] leads to. *)
and store_slot st b into v =
  match (into, b.state) with
  | [], Moving old -> overwrite st old (loosened st v)
  | [], Unset -> assign st b ~again:true v
  | _, Moving old -> overwrite st (at_path st b old into) (loosened st v)
  | _ -> if Hashtbl.mem st.copied b.key then refuse "%s" same_shape else raise (Copy b.key)

and store st fr address v =
  match expr st fr address with
  | _ when v = Nothing -> ()
  | Address (Var _ as a) -> line st (p "%s = %s;" (shader_path a) (atom v))
  | Address (Buffer { owner = Some key; _ }) -> raise (Copy key)
  | Address (Buffer { owner = None; _ }) -> refuse "writes to an input"
  | Slot (b, into) -> store_slot st b into v
  | _ -> refuse "writes through an address that has no place in a shader"

and stat st fr (s : Stat.t) =
  match s with
  | Stat.Let { id; value } | Stat.Hold { id; value; _ } -> bind st fr id value
  | Stat.Scope { body; _ } -> stats st fr body
  | Stat.Eval e -> ignore (expr st fr e)
  | Stat.Return e ->
      give st fr.result (expr st fr e);
      leave st fr.exit
  | Stat.Assign { place = { local; deref; ty; path }; value } -> (
      let v = expr st fr value in
      let b = binding fr local (if path = [] && not deref then value.Expr.ty else ty) in
      match (deref, path) with
      | false, [] -> give st b v
      | _ ->
          let base =
            if deref then { Expr.node = Expr.Local local; ty = Ty.Ptr } else { Expr.node = Expr.Address local; ty = Ty.Ptr }
          in
          store st fr { Expr.node = Expr.Offset { base; within = ty; path }; ty = Ty.Ptr } v)
  | Stat.If { cond; body } ->
      let c = atom (expr st fr cond) in
      braces st (p "if (%s)" c) (fun () -> stats st fr body)
  | Stat.Repeat { count; pass; body } ->
      let n = atom (expr st fr count) in
      let k = variable st "i64" in
      line st (p "%s = 1li;" k);
      looped st (fun () ->
          line st (p "if (%s > %s) { break; }" k n);
          Option.iter (fun id -> bind_value st fr id Ty.I64 (Atom (named st k))) pass;
          stats st fr body;
          line st (p "%s = %s + 1li;" k k))
  | Stat.While { cond; body } ->
      looped st (fun () ->
          let c = atom (expr st fr cond) in
          line st (p "if (!%s) { break; }" c);
          stats st fr body)
  | Stat.Switch { value; cases } ->
      let live =
        match place st fr value with
        | `Value (Atom a) -> p "%s.tag" a
        | `Address (Var { root; steps }) -> path root (Field "tag" :: steps)
        | `Address (Buffer { buffer; offset; rem; _ }) -> p "%s(%s)" (Wgsl.read_tag st.wgsl buffer rem value.Expr.ty) offset
        | `Value _ -> refuse "matches a variant that holds a list, a reference or a boxed value"
      in
      let live = named st live in
      List.iteri
        (fun k (i, body) -> braces st (p "%sif (%s == %du)" (if k = 0 then "" else "else ") live i) (fun () -> stats st fr body))
        cases
  | Stat.Leave label -> leave st (Hashtbl.find fr.labels label)
  | Stat.Store { address; value } | Stat.Overwrite { address; value; _ } | Stat.Place { address; value; _ } ->
      let v = expr st fr value in
      store st fr address v
  | Stat.Reserve { id; ty; _ } ->
      let b = binding fr id ty in
      if shader ty && not (Wgsl.empty ty) then line st (p "%s = %s;" (shader_path (own_variable st b)) (Wgsl.zero st.wgsl ty))
  | Stat.Spawn _ | Stat.Join _ -> refuse "spawns a call"

(* A later value of a local, or an expansion's or a function's result. *)
and give st b v =
  if Wgsl.empty b.ty then b.state <- Fixed Nothing
  else if shader b.ty then
    match b.state with
    | In_place (Buffer _) | Fixed _ | Moving _ -> raise (Copy b.key)
    | Unset | In_place (Var _) -> store_local st b v
  else assign st b ~again:true v

(* ---------------------------------------------------------------------- *)
(* The shader                                                             *)
(* ---------------------------------------------------------------------- *)

(* What an argument of the kernel is read from: a buffer that holds one
   value; one that holds a list's elements, a number of bytes apart; one that
   holds a struct with lists (Cgt.Nodes.crossing_header); or, for the first
   argument of `mapKernel`, the invocation's own element of a list. *)
type input = Value | Elements of int | Several | Each of int

(* The struct of type [ty] whose bytes [buffer] holds: each member in its
   place, and each list with the offset and the count that the header gives. *)
let several st buffer ty =
  let header = crossing_header ty in
  let left = ref (List.combine (Ty.members header) (Ty.member_offsets header)) in
  let next () =
    match !left with
    | (ty, at) :: rest ->
        left := rest;
        (Buffer { buffer; offset = p "%du" at; rem = Some (at land 3); owner = None }, ty)
    | [] -> Diagnostic.bug "kernel: a header without a member"
  in
  let number () =
    match next () with
    | place, ty -> ( match load st place ty with Atom a -> a | _ -> Diagnostic.bug "kernel: a header's number is none")
  in
  let rec value (ty : Ty.t) =
    match ty with
    | Ty.Handle | Ty.Handle16 ->
        let at = number () in
        let count = number () in
        List { items = Buffer { buffer; offset = named st (p "u32(%s)" at); rem = Some 0; owner = None }; count }
    | (Ty.Struct ts | Ty.Packed (Ty.Struct ts)) when Ty.holds_address ty ->
        (* In the members' order, which the header has. *)
        Fields (Array.of_list (List.rev (List.fold_left (fun vs t -> value t :: vs) [] ts)))
    (* Default: a member of any other type holds no list, and the header holds the member itself. *)
    | _ ->
        let place, _ = next () in
        if Wgsl.empty ty then Nothing else Placed (place, ty)
  in
  value ty

let group_size = 64

let shader_of st ~make ~index ~stride:out_stride ~inputs =
  let func s =
    match Hashtbl.find_opt st.funcs s with
    | Some f -> f
    | None -> refuse "is `%s`, whose body is not in this build" s
  in
  let made = func make in
  let given = List.mapi (fun k i -> (p "in%d" k, i)) inputs in
  let counts =
    List.mapi
      (fun k (_, i) ->
        match i with Value | Several -> "" | Elements stride | Each stride -> p "let count%d = i64(sizes[%d] / %du);\n" k (k + 1) stride)
      given
  in
  let around = opened st [] made in
  let at =
    Option.map
      (fun index ->
        let f = func index in
        let position = opened st [ -1 ] f in
        (match f.Func.params with
        | [ (id, ty) ] -> bind_value st position id ty (Atom "position")
        | _ -> refuse "takes a position that is not made from one number");
        run st position f)
      index
  in
  let in_place (id, ty) whole =
    let b = binding around id ty in
    if Wgsl.empty ty then b.state <- Fixed Nothing
    else if Hashtbl.mem around.assigned id || Hashtbl.mem st.copied b.key then store_local st b (load st whole ty)
    else b.state <- In_place whole
  in
  let argument ((id, ty) as param) (buffer, input) =
    let whole = Buffer { buffer; offset = "0u"; rem = Some 0; owner = None } in
    match input with
    | Value -> in_place param whole
    | Elements _ -> bind_value st around id ty (List { items = whole; count = "count" ^ String.sub buffer 2 (String.length buffer - 2) })
    | Several -> bind_value st around id ty (several st buffer ty)
    | Each stride ->
        check st "position" "count0";
        in_place param (element st whole "position" stride)
  in
  let first, given_later = match given with ((_, Each _) as element) :: rest -> ([ element ], rest) | _ -> ([], given) in
  let rec arguments params given =
    match (params, given) with
    | [], [] -> ()
    | param :: params, input :: given ->
        argument param input;
        arguments params given
    | _ -> Diagnostic.bug "kernel: an argument without an input"
  in
  let params = made.Func.params in
  let params =
    match (first, params) with
    | [ element ], param :: rest ->
        argument param element;
        rest
    | _ -> params
  in
  let params =
    match (at, params) with
    | Some at, (id, ty) :: rest ->
        bind_value st around id ty at;
        rest
    | _ -> params
  in
  arguments params given_later;
  let v = run st around made in
  let size = if Wgsl.empty made.Func.ret then 0 else fst (Ty.size_align made.Func.ret) in
  let words = max 1 ((size + 3) / 4) in
  (* Two invocations write to one word when the elements are no whole number
     of words apart. *)
  let shared = out_stride land 3 <> 0 in
  if size > 0 then begin
    line st (p "%s(0u, %s);" (Wgsl.write st.wgsl made.Func.ret) (atom v));
    if shared then begin
      line st (p "let start = number * %du;" out_stride);
      line st "let word = start >> 2u; let bits = (start & 3u) * 8u;";
      line st
        (p
           "for (var i = 0u; i < %du; i++) { atomicOr(&made[word + i], element[i] << bits); if (bits != 0u) { let high = element[i] >> (32u \
            - bits); if (high != 0u) { atomicOr(&made[word + i + 1u], high); } } }"
           words)
    end
    else line st (p "for (var i = 0u; i < %du; i++) { made[number * %du + i] = element[i]; }" words (out_stride / 4))
  end;
  String.concat ""
    ([
       p "// zane kernel stride=%d each=%d inputs=%d float64=%d\n" out_stride
         (match first with [ (_, Each stride) ] -> stride | _ -> 0)
         (List.length given)
         (if st.wgsl.Wgsl.wide_float then 1 else 0);
       "@group(0) @binding(0) var<storage, read> sizes: array<u32>;\n";
       "@group(0) @binding(1) var<storage, read_write> stopped: array<atomic<u32>, 8>;\n";
       p "@group(0) @binding(2) var<storage, read_write> made: array<%s>;\n" (if shared then "atomic<u32>" else "u32");
     ]
    @ List.mapi (fun k (b, _) -> p "@group(0) @binding(%d) var<storage, read> %s: array<u32>;\n" (k + 3) b) given
    @ [
        p "var<private> element: array<u32, %d>;\n" words;
        stop_function;
        Buffer.contents st.wgsl.Wgsl.text;
        Buffer.contents st.globals;
        p "@compute @workgroup_size(%d)\n" group_size;
        "fn main(@builtin(global_invocation_id) id: vec3<u32>, @builtin(num_workgroups) groups: vec3<u32>) {\n";
        p "let number = id.x + id.y * groups.x * %du;\n" group_size;
        (* Every binding is used, so that the pipeline's layout has each. *)
        "if (number >= sizes[0] || atomicLoad(&stopped[0]) != 0u) { return; }\n";
        p "if (arrayLength(&made) == 0u%s) { return; }\n"
          (String.concat "" (List.map (fun (b, _) -> p " || arrayLength(&%s) == 0u" b) given));
        "let position = i64(number) + 1li;\n";
      ]
    @ counts
    @ [ Buffer.contents st.vars; Buffer.contents st.out; "}\n" ])

(* The shader that calls [make] with its own element when the first input is
   [Each], with each position when [index] makes one from its number, and with
   the values in the other input buffers. *)
let kernel ~funcs ~constant ~make ~index ~stride ~inputs =
  let copied = Hashtbl.create 8 in
  let rec go () =
    let st =
      {
        wgsl = Wgsl.create ();
        funcs;
        constant;
        constants = Hashtbl.create 8;
        copied;
        out = Buffer.create 4096;
        vars = Buffer.create 1024;
        globals = Buffer.create 256;
        next = 0;
        calls = 0;
        inside = [];
        loops = [];
        dead = None;
      }
    in
    match shader_of st ~make ~index ~stride ~inputs with
    | text -> Ok text
    | exception Copy key when not (Hashtbl.mem copied key) ->
        Hashtbl.replace copied key ();
        go ()
    | exception Copy _ -> Error (st.inside, "writes to an input")
    | exception Wgsl.Refused why -> Error (st.inside, why)
  in
  go ()
