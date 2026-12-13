(* Experimental (docs/experiments/goose-comparison): the changes a function of
   the program being compiled cannot make to the lists it does not own.
   These facts are a value on the program, [Program.t]'s [list_facts]:
   lowering gives a program [none], and the optimizer's Loop_pushes fills
   them in, so a build that does not optimize has none. Codegen
   (Loop_shapes) reads them from the program it emits: it makes room before
   a loop of pushes only when nothing else in the loop could take that room,
   and reads a list's items and count once before a loop only when nothing
   in the loop could change them. A function imported without its body is
   in no set: its body is in another object. *)

open Nodes

(* A program's list facts, a field of [Program.t]:
   - [functions]: the functions that cannot change any list's count -- they
     push to, make room in and remove from no list, spawn nothing, call
     nothing through a value or into C that may call back ([c_stays]), and
     call only such functions -- by symbol;
   - [handles]: the functions that cannot change any list's handle outside
     their own frame: nothing in them [changes] one, and they call only such
     functions;
   - [pushers]: the functions whose whole body is one push onto the list
     their first argument names (Loop_pushes.push_function), which change no
     other list;
   - [c_stays]: whether C cannot call into Zane: the program is a whole
     program whose C is given no function value (docs/design/ffi.md ffi-F11),
     that has no exported lambda (ffi-F20), and that calls no function of
     another object. Such a program lends C only a list's elements, never
     its handle (ffi-F10), since only an exported lambda lends a list's view
     (ffi-F22), so a call into C then changes no list's count or handle. *)
type t = List_facts.t = {
  functions : List_facts.Symbols.t;
  handles : List_facts.Symbols.t;
  pushers : List_facts.Symbols.t;
  c_stays : bool;
}

let none = List_facts.none
let pure (facts : t) fn = List_facts.Symbols.mem fn facts.functions
let keeps_handles (facts : t) fn = List_facts.Symbols.mem fn facts.handles
let pusher (facts : t) fn = List_facts.Symbols.mem fn facts.pushers

(* Whether a value of [t] is only numbers: writing it changes no handle. *)
let scalar (t : Ty.t) = not (Ty.holds_address t)

(* Whether [e] by itself may change the handle of a list that [e] was not built
   from in the statements around it: a call of a function not in [handles],
   through a value, or into C that may call back; a box, an escape, a move
   or a copy, which the runtime makes; or any runtime operation other than an
   element's address, its check and the operations in [allowed]. *)
let changes_expr ?(allowed = fun _ _ -> false) (facts : t) (e : Expr.t) =
  match e.Expr.node with
  | Expr.Call { fn; _ } -> not (keeps_handles facts fn)
  | Expr.Foreign_call _ -> not facts.c_stays
  | Expr.Call_value _ | Expr.Box _ | Expr.Escape _ | Expr.Take _ | Expr.Copy _ -> true
  | Expr.Runtime { fn; _ } when (Runtime.facts fn).Runtime.inert -> false
  | Expr.Runtime { fn; args } -> not (allowed fn args)
  (* A new list is made by the runtime. *)
  | Expr.Make_list _ -> not (allowed Runtime.List_new [])
  (* A push makes room by the runtime, then writes the value into the new
     element, as [changes_stat] counts a write. *)
  | Expr.Push { list; value; stride; _ } ->
      (not (allowed Runtime.List_push [ list; { Expr.node = Expr.Int (Int64.of_int stride); ty = Ty.I64 } ]))
      || not (scalar value.Expr.ty)
  (* A borrowed value is held as [changes_stat] counts a hold. *)
  | Expr.Held { value; _ } -> not (scalar value.Expr.ty)
  | Expr.Int _ | Expr.Float _ | Expr.Bool _ | Expr.Text _ | Expr.Unit | Expr.Local _
    | Expr.Address _ | Expr.Deref _ | Expr.Math _ | Expr.Binary _ | Expr.Flip _ | Expr.Convert _
    | Expr.Expand _ | Expr.Record _ | Expr.Member _ | Expr.Case _ | Expr.Payload _ | Expr.Offset _
    | Expr.Layout _ | Expr.Function _ | Expr.Global _ | Expr.Snapshot _ -> false

(* Whether [s] by itself may change a list's handle: by spawning or joining,
   or by writing a value holding a handle anywhere but a local's own slot. *)
let changes_stat (s : Stat.t) =
  match s with
  | Stat.Spawn _ | Stat.Join _ -> true
  | Stat.Assign { place; value } -> place.Expr.deref && not (scalar value.Expr.ty)
  | Stat.Store { value; _ } | Stat.Place { value; _ } | Stat.Overwrite { value; _ } -> not (scalar value.Expr.ty)
  | Stat.Hold { value; _ } -> not (scalar value.Expr.ty)
  | Stat.Reserve { ty; _ } -> not (scalar ty)
  | Stat.Let _ | Stat.Scope _ | Stat.Eval _ | Stat.Return _ | Stat.If _ | Stat.Repeat _
    | Stat.While _ | Stat.Switch _ | Stat.Leave _ -> false

(* Whether anything in [body] [changes_expr] or [changes_stat]. *)
let changes ?allowed facts body = Traverse.exists_in body ~expr:(changes_expr ?allowed facts) ~stat:changes_stat
