(* The CGT run at compile time (docs/design/optimization.md opt-O5). Each node
   computes here what the code lib/codegen/emit.ml emits for it computes,
   and each runtime function computes the result of its C body in runtime/,
   except where the bytes of a value live: arenas, regions and the blocks that
   move between them are nothing
   here, since no program can tell one placement from another
   (docs/design/lowering.md §9).

   A run stops, with [Value.Stop], at any value it cannot compute: an input, a
   local the fold has no value for, a function with no body here, a division
   by zero or an index out of range (which must stop the program when it
   runs), or a budget spent. *)

open Cgt.Nodes
open Value
module Machine = Cgt.Machine

(* A run's effects that the running program must still perform, in order
   (opt-O4): each call of a runtime function whose fold is [Output] on its row
   of [Cgt.Runtime.facts], with its arguments and their types, and the
   call's type, so that the call can be made again where the folded code
   was. *)
type output = { fn : Cgt.Runtime.fn; args : (const * Ty.t) list; ty : Ty.t }

(* The bytes of text an output's arguments hold. *)
let output_text o = List.fold_left (fun n (c, _) -> match c with Text s -> n + String.length s | _ -> n) 0 o.args

(* A run of a call marked `comptime` (docs/design/comptime.md): it is not
   optional, so no budget, depth or output cap ends it, and it may read
   capability-backed state, through capabilities that stand for the build
   machine's own. [arguments] is what `arguments` gives: the
   arguments the build was started with. [reads] counts the reads the run
   has made, and the package constants it has made, so that a call that
   made one is not remembered as a call that reads nothing. [read_arguments]
   becomes true once the run reads `arguments`, so the build
   can mark an object whose code depends on them. [clock] gives the
   readings of the monotonic clock. *)
type explicit = {
  arguments : string list;
  mutable reads : int;
  mutable read_arguments : bool;
  clock : clock;
}

(* Where a `comptime` run's clock readings come from: the build machine's
   clock ([Live]); that clock, with each reading kept in the list, newest
   first, for tier 1 to replay ([Recorded], tier 0 of a tiered build); or
   the readings tier 0 kept, which the function gives in order, and [None]
   once they are used up ([Replayed], tier 1). Both tiers then fold the same
   values, so they emit the same module (docs/design/tiers.md tier-T3). *)
and clock = Live | Recorded of int64 list ref | Replayed of (unit -> int64 option)

(* A write of capability-backed state inside a `comptime` call, which no
   such call may make (spec effects.md §5.6): a description of the write. *)
exception Writes of string

(* A package constant's two variables (docs/design/lowering.md low-L16), and its
   value once it is known to fold. *)
type constant = { maker : string; state : string; value : string; mutable known : const option }

(* A remembered call: its result, its outputs in order, and how many
   outputs there are and how many bytes their text holds, counted once when
   it is recorded so that a replay can be charged without walking them. *)
type memo = { result : const; outputs : output list; count : int; text : int }

(* A function the evaluator can call, and whether its calls are remembered
   (opt-O6): when its body makes more than one call, when it and the chain of
   unremembered calls below it hold more than [large_body] nodes, or when a
   loop, a spawn, a call through a value, recursion, or work that grows with
   a value's size (a runtime function, a copy or an overwrite) is reachable
   from it. Any other call runs a small chain of small bodies, fewer steps
   than a remembered call takes to keep and look up. Worked out the first
   time it is needed. *)
type entry = { func : Func.t; mutable remembers : remembers; mutable frame : int }
and remembers = Unknown | Asking | Known of bool * int

module Funcs = Hashtbl.Make (struct
  type t = string

  let equal = String.equal
  let hash = Hashtbl.hash
end)

let entry (f : Func.t) = { func = f; remembers = Unknown; frame = 4 }

let functions fs =
  let t = Funcs.create 64 in
  List.iter (fun (f : Func.t) -> Funcs.replace t f.Func.symbol (entry f)) fs;
  t

(* The steps a value of [t] costs to make or move, as [bytes] charges them. *)
let size_steps (t : Ty.t) =
  match t with
  (* Scalars are smaller than a step's worth of bytes. *)
  | Ty.Void | Ty.I1 | Ty.I8 | Ty.I32 | Ty.I64 | Ty.F32 | Ty.F64 | Ty.Handle | Ty.Handle16 | Ty.Ptr | Ty.Ref | Ty.Box32 -> 0
  | Ty.Struct _ | Ty.Array _ | Ty.Sum _ | Ty.Packed _ -> fst (Ty.size_align t) / 64

(* The weight a body may have and still be run again rather than
   memoized: a node each, and the steps of each aggregate it makes or
   moves. [core]'s arithmetic and constructors weigh a few each. *)
let large_body = 64

(* Whether [e] is remembered, and the weight of a call to it when it is
   not: its body's and, through its one call, those of the chain of
   unremembered calls below it, so a long chain of small bodies is as large
   as one long body. *)
let rec weigh funcs e =
  match e.remembers with
  | Known (r, w) -> (r, w)
  | Asking -> (true, 0)
  | Unknown ->
      e.remembers <- Asking;
      (* Two calls in one body can double the work at each level of calls
         below it, which only remembering keeps linear in their depth. *)
      let calls = ref 0 and nodes = ref 0 in
      let large n =
        nodes := !nodes + n;
        !nodes > large_body
      in
      (* Whether a call to [fn] makes [e] remembered: a second call does,
         and so does one to a callee that is remembered or too large. *)
      let call_remembers fn =
        incr calls;
        !calls > 1
        ||
        match Funcs.find_opt funcs fn with
        | None -> false
        (* A call to a function whose answer is still being worked
           out is a recursive call, which is worth remembering. *)
        | Some { remembers = Asking; _ } -> true
        | Some callee -> ( match weigh funcs callee with true, _ -> false | false, w -> large w)
      in
      let r =
        (* Each push, new list and pass counter weighs what it runs. *)
        Cgt.Traverse.exists_in (Cgt.Traverse.as_written e.func.Func.body)
          ~expr:(fun x ->
            large (1 + size_steps x.Expr.ty)
            ||
            match x.Expr.node with
            | Expr.Call { fn; _ } -> call_remembers fn
            | Expr.Call_value _ | Expr.Runtime _ | Expr.Foreign_call _ | Expr.Copy _ | Expr.Make_list _ | Expr.Push _ -> true
            (* Default: only a call to a function [call_remembers] marks, a call through a
               value, a runtime call, a call into C, a copy, a new list and a push make a
               function worth remembering; any other expression only adds its size. *)
            | _ -> false)
          ~stat:(fun st ->
            (* Default: only a reservation adds its type's size; any other statement counts one
               step. *)
            large (1 + match st with Stat.Reserve { ty; _ } -> size_steps ty | _ -> 0)
            (* Default: only a loop, a spawn and an overwrite make a function worth remembering; any
               other statement only adds its size. *)
            || match st with Stat.Repeat _ | Stat.While _ | Stat.Spawn _ | Stat.Overwrite _ -> true | _ -> false)
      in
      e.remembers <- Known (r, !nodes);
      (r, !nodes)

let remembers funcs e = fst (weigh funcs e)

type program = {
  funcs : entry Funcs.t;
  layouts : (Layout.t, Layout.position list) Hashtbl.t;
  globals : (string, Global.t) Hashtbl.t;
  (* By the symbol of each of the constant's variables. *)
  constants : (string, constant) Hashtbl.t;
  (* A call's result and what it output, by the function and its
     arguments (opt-O6). *)
  memo : memo Key.t;
  (* The steps every fold of the program may take together, so that many
     calls that each run out of budget cannot make a build slow. *)
  mutable left : int;
  (* The program's C and its thunks (docs/design/ffi.md ffi-F16, ffi-F17). *)
  c : C_cross.program;
  (* Whether a value of each layout looked up holds a foreign handle. *)
  holding : (Layout.t, bool) Hashtbl.t;
}

(* The steps one fold may take, all the folds of a program, and how deep
   calls may go (opt-O6). *)
let budget = 5_000_000
let total = 50_000_000
let max_depth = 2_000

(* What the evaluator knows of [p] before any run: its functions, layouts
   and variables, no constant computed yet, no call memoized, the whole
   [total] left, and its C, [c] (ffi-F16). *)
let program_of ?(c = []) (p : Program.t) =
  let table f xs =
    let t = Hashtbl.create 64 in
    List.iter
      (fun x ->
        let k, v = f x in
        Hashtbl.replace t k v)
      xs;
    t
  in
  {
    funcs = functions p.Program.funcs;
    layouts = table Fun.id p.Program.layouts;
    globals = table (fun (g : Global.t) -> (g.Global.symbol, g)) p.Program.globals;
    constants = Hashtbl.create 16;
    memo = Key.create 64;
    left = total;
    c = C_cross.program (if c = [] then None else Some (C_ir.make c)) p.Program.foreign p.Program.callbacks;
    holding = Hashtbl.create 16;
  }

(* The locals of one call. The function being folded has [outer]: the value
   the fold has recorded for a local of it, read the first time it is needed. *)
module Locals = struct
  (* The cell each local number names: numbers below [dense] in an array
     grown as they are bound, and any above in a table. A frame then costs
     at most [dense] slots however many locals its function numbers, which
     keeps a fold of a large function from growing with the square of its
     locals. *)
  type t = { mutable cells : cell option array; mutable far : (int, cell) Hashtbl.t option }

  let dense = 1024
  let create ?(size = 8) () = { cells = Array.make (min size dense) None; far = None }
  let size t = Array.length t.cells

  let find_opt t id =
    if id >= 0 && id < Array.length t.cells then t.cells.(id)
    else Option.bind t.far (fun h -> Hashtbl.find_opt h id)

  (* A local below 0 is one of the ids a node's expansion is given
     ([written]), kept in the table. *)
  let replace t id c =
    let n = Array.length t.cells in
    if id >= 0 && id < n then t.cells.(id) <- Some c
    else if id >= 0 && id < dense then begin
      let cells = Array.make (min dense (max (2 * n) (id + 1))) None in
      Array.blit t.cells 0 cells 0 n;
      t.cells <- cells;
      cells.(id) <- Some c
    end
    else
      match t.far with
      | Some h -> Hashtbl.replace h id c
      | None ->
          let h = Hashtbl.create 8 in
          Hashtbl.replace h id c;
          t.far <- Some h

  let iter f t =
    Array.iteri (fun id c -> Option.iter (f id) c) t.cells;
    Option.iter (Hashtbl.iter f) t.far
end

type run = {
  prog : program;
  mutable steps : int;
  mutable depth : int;
  mutable outputs : output list;
  (* How many outputs [outputs] holds, and the bytes of their text. *)
  mutable output_count : int;
  mutable output_bytes : int;
  cells : (string, cell) Hashtbl.t;
  (* What each variable held when the run first read it, and that value as
     a constant: a store into a member writes the value in place. *)
  initial : (string, v * const option) Hashtbl.t;
  (* The constant this run is making, when it is making one (Constants). *)
  making : string option;
  (* The run's C memory, made at its first call into C, and how many
     handles that C has made: each run starts from C's initial state, as
     each run of the program does (docs/design/ffi.md ffi-F16). *)
  mutable c_run : C_eval.t option;
  (* The foreign capabilities' C globals whose start-up function has run in
     the run's C memory. *)
  mutable started : string list;
  mutable stamps : int64;
  (* The last id [written] handed out, counting down from -1. *)
  mutable written_id : int;
  (* Each held slot whose value may hold a foreign handle, by the frame
     and scope whose drain ends it (docs/design/ffi.md ffi-F12). *)
  mutable held : (Locals.t * int * cell * Layout.t) list;
  (* Set when the run evaluates a call marked `comptime`. *)
  explicit : explicit option;
  (* Whether the step budget, the call depth and the output cap can stop
     the run: true for every fold, false for a `comptime` run and for a
     test that compares a whole program's run with the program's output
     (tests/differential/agreement.ml). *)
  bounded : bool;
  (* Called on each expression and each statement the run evaluates:
     tests/differential/agreement.ml counts a node as tested only when its
     run reached it. Builds never set it. *)
  visit : ((Expr.t -> unit) * (Stat.t -> unit)) option;
}

type frame = { locals : Locals.t; outer : (int -> (const * Ty.t) option) option }

exception Left of int
exception Returned of v

let start ?making ?explicit ?(bounded = Option.is_none explicit) ?visit prog =
  {
    explicit;
    bounded;
    visit;
    prog;
    steps = budget;
    depth = 0;
    outputs = [];
    output_count = 0;
    output_bytes = 0;
    cells = Hashtbl.create 8;
    initial = Hashtbl.create 8;
    making;
    c_run = None;
    started = [];
    stamps = 0L;
    written_id = 0;
    held = [];
  }

(* Whether the run wrote a variable of the program, which folding the code
   that did it would lose: only a run that makes a constant may write one. *)
let wrote_globals run =
  Hashtbl.fold
    (fun g (c : cell) w ->
      w
      ||
      let v, held = Hashtbl.find run.initial g in
      c.value != v
      ||
      match (export c.value, held) with
      | Some now, Some held -> not (same now held)
      | None, None -> false
      | _ -> true)
    run.cells false

(* Whether a value laid out as [layout] may hold a foreign handle, asked
   once per layout. *)
let holds run layout =
  match Hashtbl.find_opt run.prog.holding layout with
  | Some b -> b
  | None ->
      let b = Layout.holds_handle (Hashtbl.find_opt run.prog.layouts) layout in
      Hashtbl.replace run.prog.holding layout b;
      b

(* An unbounded run, such as a `comptime` run, takes no steps from either
   budget: it runs to completion, however long that takes. *)
let spend run n =
  if run.bounded then begin
    run.steps <- run.steps - n;
    run.prog.left <- run.prog.left - n;
    if run.steps <= 0 || run.prog.left <= 0 then stop "the step budget ran out"
  end

let tick run = spend run 1

(* Work that grows with the size of the data it makes or copies costs a step for
   each 64 bytes, charged before the work is done, so a few steps cannot
   build a value of any size. *)
let bytes run n = if n >= 64 then spend run (n / 64)

(* What an output writes, as Comptime_writes describes it. *)
let output_writes o =
  match (Cgt.Runtime.facts o.fn).Cgt.Runtime.writes with
  | Some w -> Comptime_writes.describe (Comptime_writes.Writes w)
  | None -> "makes an output"

(* Outputs made or replayed, charged by their size. Each output weighs its
   text's length and one more, so that many outputs with no text are not
   free, and a run whose outputs weigh more than a folded result may
   materialize to stops (opt-O6). A call's outputs are part of its run's, so a
   call whose outputs pass the cap stops before it can be remembered. *)
let charge_outputs run ?(first : output option) ~count ~text () =
  (match (first, run.explicit) with
  | Some o, Some _ when count > 0 -> raise (Writes ("a call it makes " ^ output_writes o))
  | _ -> ());
  bytes run (text + count);
  run.output_count <- run.output_count + count;
  run.output_bytes <- run.output_bytes + text;
  if run.bounded && run.output_bytes + run.output_count > max_size then stop "output too large to fold"

let output run o =
  charge_outputs run ~first:o ~count:1 ~text:(output_text o) ();
  run.outputs <- o :: run.outputs
let sized run (t : Ty.t) =
  let n = size_steps t in
  if n > 0 then spend run n

(* Whether [g] is a foreign capability's C global (Cgt.Lower, ffi-F9): a variable
   another object defines, under its package's C prefix. *)
let foreign_global run g =
  match Hashtbl.find_opt run.prog.globals g with
  | Some { Global.linkage = Linkage.Imported; _ } ->
      let rec has i = i + 4 <= String.length g && (String.sub g i 4 = "$%c$" || has (i + 1)) in
      has 0
  | _ -> false

(* How many reads a `comptime` run has made. *)
let reads run = match run.explicit with Some x -> x.reads | None -> 0

external build_clock : unit -> int64 = "zane_optimize_monotonic_ns"

(* Whether an evaluation in this process called C, or read the clock, a file or
   a directory, so that its result may differ in a build of the same files. *)
let read_outside = ref false

(* The build machine's monotonic clock, which a `comptime` run reads as the
   program reads its own (spec effects.md §5.6). A fold that is not marked
   stops at it, since only the running program reads its own time. *)
let monotonic_ns run =
  match run.explicit with
  | None -> stop "an input, which only the running program has"
  | Some x -> (
      read_outside := true;
      x.reads <- x.reads + 1;
      match x.clock with
      | Live -> VInt (build_clock ())
      | Recorded kept ->
          let now = build_clock () in
          kept := now :: !kept;
          VInt now
      | Replayed next -> (
          match next () with
          | Some now -> VInt now
          | None -> stop "a clock reading that tier 0 of this build did not make"))

(* A new list of strings, each laid out as the program lays out a string,
   which is read through the layout of the one type whose only position is a
   string's. *)
let texts run strings =
  let layout =
    if Hashtbl.mem run.prog.layouts "%primitives$String" then Some "%primitives$String"
    else
      Hashtbl.fold
        (fun l ps found ->
          match (found, ps) with
          | None, [ { Layout.kind = Layout.Text; offset = 0; tags = []; _ } ] -> Some l
          | _ -> found)
        run.prog.layouts None
  in
  let items = Array.of_list (List.map (fun a -> cell ?layout Ty.Handle (VText a)) strings) in
  VList { items; count = Array.length items; stride = fst (Ty.size_align Ty.Handle) }

(* The build's arguments as `arguments` gives the program
   its own (spec effects.md §6.6). *)
let build_arguments run =
  match run.explicit with
  | None -> stop "an input, which only the running program has"
  | Some x ->
      x.reads <- x.reads + 1;
      x.read_arguments <- true;
      texts run x.arguments

(* The build machine's files, which a `comptime` run reads as the program
   reads its own (spec effects.md §6.7), relative to the directory the build
   was started in. A fold that is not marked stops at them. Each failure
   gives runtime/files.c's code for the same error, from the same system
   call where OCaml has one, so a handler sees the code the program would. *)
let file_code : Unix.error -> int64 = function
  | Unix.ENOENT -> 1L
  | Unix.EACCES | Unix.EPERM | Unix.EROFS -> 2L
  | Unix.EEXIST -> 3L
  | Unix.EISDIR | Unix.ENOTDIR -> 4L
  | Unix.ENOTEMPTY -> 5L
  | _ -> 6L

(* The runtime refuses a path holding a zero byte before any system call;
   OCaml would report it as a missing path. *)
let zero_byte path = String.contains path '\000'

let explicit_read run =
  match run.explicit with
  | None -> stop "an input, which only the running program has"
  | Some x ->
      read_outside := true;
      x.reads <- x.reads + 1

let file_read run path =
  explicit_read run;
  if zero_byte path then Error 6L
  else
    match Unix.openfile path [ Unix.O_RDONLY; Unix.O_CLOEXEC ] 0 with
    | exception Unix.Unix_error (e, _, _) -> Error (file_code e)
    | fd -> (
        let ic = Unix.in_channel_of_descr fd in
        set_binary_mode_in ic true;
        match In_channel.input_all ic with
        | text ->
            close_in_noerr ic;
            Ok text
        | exception Sys_error _ ->
            (* Reading a directory fails here on a system that opens one. *)
            let code =
              match Unix.fstat fd with
              | { Unix.st_kind = Unix.S_DIR; _ } -> 4L
              | _ -> 6L
              | exception Unix.Unix_error (e, _, _) -> file_code e
            in
            close_in_noerr ic;
            Error code)

let file_kind run path =
  explicit_read run;
  if zero_byte path then 3L
  else
    match Unix.stat path with
    | { Unix.st_kind = Unix.S_REG; _ } -> 1L
    | { Unix.st_kind = Unix.S_DIR; _ } -> 2L
    | _ -> 3L
    | exception Unix.Unix_error ((Unix.ENOENT | Unix.ENOTDIR), _, _) -> 0L
    | exception Unix.Unix_error _ -> 3L

let dir_list run path =
  explicit_read run;
  if zero_byte path then Error 6L
  else
    match Unix.opendir path with
    | exception Unix.Unix_error (e, _, _) -> Error (file_code e)
    | d ->
        let rec gather acc =
          match Unix.readdir d with
          | "." | ".." -> gather acc
          | name -> gather (name :: acc)
          | exception End_of_file -> Ok acc
          | exception Unix.Unix_error (e, _, _) -> Error (file_code e)
        in
        let names = gather [] in
        Unix.closedir d;
        Result.map (fun names -> texts run (List.sort String.compare names)) names

(* ---------------------------------------------------------------------- *)
(* Places                                                                 *)
(* ---------------------------------------------------------------------- *)

let local fr id =
  match Locals.find_opt fr.locals id with
  | Some c -> c
  | None -> (
      match Option.bind fr.outer (fun known -> known id) with
      | Some (c, ty) ->
          let c = cell ~origin:(Outer id) ty (import c) in
          Locals.replace fr.locals id c;
          c
      | None -> stop "a local whose value is not known")

let bind fr id ty v = Locals.replace fr.locals id (cell ty v)

(* A variable of the program: a constant's value and state, or a program
   value such as the console, which holds nothing a program reads. One
   another object defines, such as the runtime's context of the thread
   (Cgt.Callbacks), holds what that object put there, so a read of it
   stops. *)
let global run g =
  match Hashtbl.find_opt run.cells g with
  | Some c -> c
  | None ->
      let declared = Hashtbl.find_opt run.prog.globals g in
      let ty = match declared with Some g -> g.Global.ty | None -> Ty.I64 in
      (* A constant that does not fold has no value here: a read of its
         state stops the run, and its value holds nothing until the run
         that makes the constant stores one. *)
      let value =
        match Hashtbl.find_opt run.prog.constants g with
        | Some k when g = k.state -> (
            match (k.known, run.making) with
            | Some _, _ -> VInt (-1L)
            | None, Some m when m = k.state -> VInt 0L
            (* A `comptime` run makes a constant it reads, as the program
               does the first time it reads one. *)
            | None, _ when Option.is_some run.explicit -> VInt 0L
            | None, _ -> VNull)
        | Some { known = Some c; _ } -> import c
        | Some { known = None; _ } -> VNull
        | None -> (
            match declared with Some { Global.linkage = Linkage.Imported; _ } -> VNull | _ -> zero ty)
      in
      let c = cell ~origin:(Global g) ty value in
      Hashtbl.replace run.cells g c;
      Hashtbl.replace run.initial g (value, export value);
      c

let ptr_of = function VPtr p -> p | _ -> stop "an address that names nothing"

let int_of = function
  | VInt i -> i
  | _ -> stop "an integer that is not one"

let bool_of = function VBool b -> b | _ -> stop "a condition that is not a Bool"
let text_of = function VText s -> s | _ -> stop "a string that is not one"

(* An address down [path] from [p], through a value of type [within]: a
   sum's case whose payload is nothing takes no step (emit.ml). *)
let offset (p : ptr) within path =
  let steps, _ =
    List.fold_left
      (fun (steps, t) i ->
        match t with
        | Ty.Struct ts | Ty.Packed (Ty.Struct ts) -> (Member i :: steps, List.nth ts i)
        | (Ty.Sum ts | Ty.Packed (Ty.Sum ts)) when List.nth ts i = Ty.Void -> (steps, Ty.Void)
        | Ty.Sum ts | Ty.Packed (Ty.Sum ts) -> (Payload i :: steps, List.nth ts i)
        (* Default: an offset through any other type stops the evaluation, and the expression is not
           folded. *)
        | _ -> stop "an offset through something not a struct")
      ([], within) path
  in
  { p with path = p.path @ List.rev steps }

(* ---------------------------------------------------------------------- *)
(* Arithmetic, through the machine model (Cgt.Machine)                     *)
(* ---------------------------------------------------------------------- *)

(* A float as its type holds it (Cgt.Machine.round). *)
let float = Machine.round

(* Canonical scientific notation (types.md §2.10): no trailing zeros in the
   digits, and no plus sign or leading zeros in the exponent. *)
let decimal_text text =
  match String.index_opt text 'e' with
  | None -> text
  | Some exponent ->
      let power =
        int_of_string (String.sub text (exponent + 1) (String.length text - exponent - 1))
      in
      let rec trim at = if text.[at - 1] = '0' then trim (at - 1) else at in
      let last =
        if String.contains text '.' then
          let at = trim exponent in
          if text.[at - 1] = '.' then at - 1 else at
        else exponent
      in
      Printf.sprintf "%se%d" (String.sub text 0 last) power

(* Compare all round-tripping candidates, including scientific notation
   where %g picks a longer fixed spelling. Ties retain the first (least
   precise) candidate. This is types.md §2.10's own definition; the runtime
   computes the same text with Ryu (runtime/ryu.c), and tests/differential/
   compares the two. *)
let float_text (t : Ty.t) f =
  if Float.is_nan f then "nan"
  else if f = Float.infinity then "inf"
  else if f = Float.neg_infinity then "-inf"
  else
    (* An F32 candidate is rounded straight to a single (Tst.Decimal). *)
    let same text =
      match t with
      | Ty.F32 -> Int32.bits_of_float f = Int32.bits_of_float (Tst.Decimal.to_single text)
      (* Default: only [F32] reads its text as a single; every other float type reads it as a
         double. *)
      | _ -> Int64.bits_of_float f = Int64.bits_of_float (float_of_string text)
    in
    let limit = if t = Ty.F32 then 9 else 17 in
    let best = ref None in
    (* A candidate that round-trips replaces a longer best. *)
    let consider text =
      let text = decimal_text text in
      if same text then
        match !best with
        | Some held when String.length held <= String.length text -> ()
        | _ -> best := Some text
    in
    for precision = 1 to limit do
      List.iter consider
        [ Printf.sprintf "%.*g" precision f; Printf.sprintf "%.*e" (precision - 1) f ]
    done;
    match !best with Some text -> text | None -> stop "formatting a float"

(* A number read from text as the runtime reads it (types.md §2.10): a
   literal's digits, with an optional `-` first and, for a float, an
   optional `.` with digits on both sides. The text is checked here, so
   [Int64.of_string] and [float_of_string] see only that form, and read it
   as the runtime's `strtoll` and `strtod` do. *)
let numeric_text ~fraction text =
  let n = String.length text in
  let digits from =
    let rec go i = if i < n && text.[i] >= '0' && text.[i] <= '9' then go (i + 1) else i in
    go from
  in
  let start = if n > 0 && text.[0] = '-' then 1 else 0 in
  let whole = digits start in
  if whole = start then false
  else if whole = n then true
  else if fraction && text.[whole] = '.' then
    let frac = digits (whole + 1) in
    frac > whole + 1 && frac = n
  else false

let parse_i64 text =
  if numeric_text ~fraction:false text then Int64.of_string_opt text else None

let parse_f64 text =
  if numeric_text ~fraction:true text then
    let f = float_of_string text in
    if Float.is_finite f then Some f else None
  else None

(* A value as the machine's scalar, and back. *)
let scalar = function
  | VInt i -> Machine.Int i
  | VFloat f -> Machine.Float f
  | VBool b -> Machine.Bool b
  | _ -> raise Machine.No_meaning

let of_scalar = function Machine.Int i -> VInt i | Machine.Float f -> VFloat f | Machine.Bool b -> VBool b

(* What a scalar node computes: the operation [Cgt.Machine] names for it,
   on its operands, as emit.ml emits that operation. [why] is the stop's
   reason when the node has no operation or its operands do not have the
   types the operation takes. *)
let machine why (instr : Machine.instr option) args =
  match instr with
  | None -> stop why
  | Some i -> ( try of_scalar (Machine.apply i (List.map scalar args)) with Machine.No_meaning -> stop why)

let binary (op : Expr.binop) (t : Ty.t) l r =
  machine "an operator on operands it has no meaning for" (Machine.binary op t) [ l; r ]

let flip (t : Ty.t) v = machine "`~` on a value it does not flip" (Machine.flip t) [ v ]

(* A math function of `@math$` (math.md §2). An approximate one is the
   build machine's C library's, which only a `comptime` run computes
   ([Machine.folds]). *)
let math (fn : Cgt.Math.fn) (t : Ty.t) args =
  machine ("`@math$" ^ Cgt.Math.name fn ^ "` on operands it has no meaning for") (Some (Machine.math fn t)) args

(* A scalar converted from [from] to [into]. An address keeps what it
   names, whatever its encoding. *)
let convert (from : Ty.t) (into : Ty.t) v =
  let why = "a conversion of a value it does not convert" in
  match (Machine.convert from into, v) with
  | Some i, (VPtr _ | VNull) when Machine.keeps_address i -> v
  | Some i, _ when Machine.keeps_address i -> stop why
  | instr, _ -> machine why instr [ v ]

(* ---------------------------------------------------------------------- *)
(* Expressions and statements                                             *)
(* ---------------------------------------------------------------------- *)

(* What a call output: the newest outputs at the head of [l], back to
   [before], the outputs there were before it, oldest first. *)
let outputs_since before l =
  let rec since acc l =
    if l == before then acc else match l with x :: r -> since (x :: acc) r | [] -> acc
  in
  since [] l

(* A full list's items grown to twice as many, and at least four, so a push
   has a slot to fill. *)
let make_room run (l : list_) =
  if l.count = Array.length l.items then begin
    bytes run (8 * l.count);
    l.items <-
      Array.init
        (max 4 (2 * l.count))
        (fun i -> if i < l.count then l.items.(i) else cell Ty.Void VNull)
  end

let rec expr run fr (e : Expr.t) : v =
  tick run;
  Option.iter (fun (f, _) -> f e) run.visit;
  match e.Expr.node with
  (* A literal holds what LLVM's constant of its type holds. *)
  | Expr.Int i -> VInt (Machine.wrap e.Expr.ty i)
  | Expr.Float f -> VFloat (Machine.round e.Expr.ty f)
  | Expr.Bool b -> VBool b
  | Expr.Text s -> VText s
  | Expr.Unit -> VUnit
  (* A read is a copy: the local keeps what it holds whatever is done with
     what was read. *)
  | Expr.Local id ->
      sized run e.Expr.ty;
      own (local fr id).value
  | Expr.Address id -> at (local fr id)
  | Expr.Deref p | Expr.Snapshot p -> (
      let p = expr run fr p in
      match e.Expr.ty with
      | Ty.Void -> VUnit
      (* An address read out of a place is lent, though the place may hold
         it as a box: what owns a box is the value the box is in. *)
      | Ty.Ptr -> ( match load (ptr_of p) with VPtr q -> VPtr { q with owned = false } | v -> v)
      (* Default: any other type of value is loaded as it is. *)
      | t ->
          sized run t;
          load (ptr_of p))
  | Expr.Call { fn; args } ->
      let args = List.map (expr run fr) args in
      call run fn args
  | Expr.Call_value { fn; args } -> (
      let f = expr run fr fn in
      let args = List.map (expr run fr) args in
      match f with VFunc s -> call run s args | _ -> stop "a call through no function")
  | Expr.Runtime { fn; args } ->
      let values = List.map (expr run fr) args in
      let result = runtime run fn values in
      (* A call whose output the running program must still make is
         recorded, to be made again where the folded code was (opt-O4). *)
      if Intrinsics.classify fn = Intrinsics.Output then begin
        let arg (a : Expr.t) v =
          match export v with Some c -> (c, a.Expr.ty) | None -> stop "an output of a value it cannot make again"
        in
        output run { fn; args = List.map2 arg args values; ty = e.Expr.ty }
      end;
      result
  (* A call into C runs C's code (docs/design/ffi.md ffi-F16), its arguments
     laid out in C's memory as codegen lays them out (ffi-F18). *)
  | Expr.Foreign_call { thunk; args } ->
      let values = List.map (fun (a : Expr.t) -> (expr run fr a, a.Expr.ty)) args in
      foreign run thunk values e.Expr.ty
  | Expr.Binary { op; left; right } ->
      (* The left operand runs first. *)
      let l = expr run fr left in
      let r = expr run fr right in
      binary op left.Expr.ty l r
  | Expr.Math { fn; args } -> (
      let args = List.map (expr run fr) args in
      match Intrinsics.math fn e.Expr.ty with
      | Intrinsics.Input when Option.is_none run.explicit ->
          stop "an approximate math function, which only the running program has"
      | _ -> math fn e.Expr.ty args)
  | Expr.Flip value -> flip value.Expr.ty (expr run fr value)
  | Expr.Convert value -> convert value.Expr.ty e.Expr.ty (expr run fr value)
  | Expr.Expand { label; body; result } -> (
      sized run e.Expr.ty;
      Option.iter (fun id -> bind fr id e.Expr.ty (zero e.Expr.ty)) result;
      (try stats run fr body with Left l when l = label -> ());
      match result with Some id -> own (local fr id).value | None -> VUnit)
  | Expr.Record members ->
      sized run e.Expr.ty;
      let v =
        match zero e.Expr.ty with
        | VRecord a -> a
        | _ -> stop "a record of a type that is not a struct"
      in
      List.iter (fun (i, m) -> v.(i) <- expr run fr m) members;
      VRecord v
  | Expr.Member { value; index } -> (
      match (expr run fr value, index) with
      | VRecord a, i when i < Array.length a -> a.(i)
      (* A handle's middle word is its length (emit.ml lays it out as a
         pointer and two counts). *)
      | VList l, 1 -> VInt (Int64.of_int l.count)
      | VText s, 1 -> VInt (Int64.of_int (String.length s))
      | _ -> stop "a member of something that does not have it")
  | Expr.Case { index; payload } -> VCase (index, expr run fr payload)
  | Expr.Payload { value; index } -> read_path (expr run fr value) [ Payload index ]
  | Expr.Offset { base; within; path } -> VPtr (offset (ptr_of (expr run fr base)) within path)
  | Expr.Take { address; layout } -> (
      let p = ptr_of (expr run fr address) in
      match e.Expr.ty with
      | Ty.Void -> VUnit
      (* Default: only [Void] has no value; every other type is loaded. *)
      | t ->
          sized run t;
          let v = load p in
          (* A known text is constant bytes, which own no block, and nothing
             reads the place again, so the place keeps the text: emptying it
             would leave a store in the program (Literal_locals). *)
          (match v with VText _ -> () | _ -> store p t (vacate run.prog.layouts layout t v));
          v)
  | Expr.Copy { value; layout } ->
      let v = expr run fr value in
      bytes run (weight v);
      copy run.prog.layouts layout value.Expr.ty v
  | Expr.Box { value; layout } ->
      let v = expr run fr value in
      sized run value.Expr.ty;
      owner (cell ~layout value.Expr.ty v)
  | Expr.Layout l -> VLayout l
  | Expr.Function f -> VFunc f
  | Expr.Global g when Option.is_some run.explicit && foreign_global run g ->
      (* Inside a `comptime` call a foreign capability stands for its
         counterpart where the build runs: the C global of the build's own
         C, from its first value, as a run's C memory starts
         (docs/design/comptime.md). *)
      let address = VForeign (C_cross.C (C_eval.global (c_run run) g)) in
      start_capability run g address;
      address
  | Expr.Global g -> at (global run g)
  | Expr.Escape { value; _ } -> expr run fr value
  (* A new list computes what the expansion it stands for computes, as
     codegen emits it (Cgt.Nodes.Stat.list_expansion). *)
  | Expr.Make_list { list; body } ->
      written_out run (fun () -> expr run fr (Stat.list_expansion ~fresh:(written run) ~list ~body e.Expr.ty))
  | Expr.Push { list; value; stride; layout } ->
      written_out run (fun () -> expr run fr (Stat.push_expansion ~fresh:(written run) ~list ~value ~stride ~layout))
  | Expr.Held { id; scope; value; layout } ->
      written_out run (fun () -> expr run fr (Stat.held_expansion ~fresh:(written run) ~id ~scope ~value ~layout))

and stats run fr body = List.iter (stat run fr) body

(* An id for what a node stands for, which no local of the code run has:
   counting down from -1. *)
and written run () =
  run.written_id <- run.written_id - 1;
  run.written_id

(* Runs a node's expansion. Its ids are dead once it has run, so the next
   node takes them again: a loop that pushes keeps as many of them in the
   frame's table as its nodes nest deep, not one set per pass. *)
and written_out run f =
  let before = run.written_id in
  Fun.protect ~finally:(fun () -> run.written_id <- before) f

and stat run fr (s : Stat.t) =
  tick run;
  Option.iter (fun (_, f) -> f s) run.visit;
  match s with
  | Stat.Let { id; value } ->
      let v = expr run fr value in
      sized run value.Expr.ty;
      bind fr id value.Expr.ty v
  | Stat.Hold { id; scope; value; layout } ->
      let v = expr run fr value in
      sized run value.Expr.ty;
      bind fr id value.Expr.ty v;
      hold run fr scope id layout
  (* Every way out of a scope drains it, ending the foreign handles its
     held slots hold (docs/design/ffi.md ffi-F12). *)
  | Stat.Scope { id; body } -> (
      match stats run fr body with
      | () -> drain run fr id
      | exception ((Returned _ | Left _) as e) ->
          drain run fr id;
          raise e)
  | Stat.Assign { value; _ } when value.Expr.ty = Ty.Void -> ignore (expr run fr value)
  | Stat.Assign { place; value } ->
      let v = expr run fr value in
      let c =
        match (Locals.find_opt fr.locals place.Expr.local, place.Expr.deref, place.Expr.path) with
        (* A whole local of the function being folded can be stored into
           whether or not its value is known: the store gives it a value. *)
        | None, false, [] when Option.is_some fr.outer ->
            let c = cell ~origin:(Outer place.Expr.local) value.Expr.ty VNull in
            Locals.replace fr.locals place.Expr.local c;
            c
        | _ -> local fr place.Expr.local
      in
      let base = if place.Expr.deref then ptr_of c.value else { cell = c; path = []; owned = false } in
      let at = offset base place.Expr.ty place.Expr.path in
      sized run value.Expr.ty;
      store at value.Expr.ty v
  | Stat.Eval e -> ignore (expr run fr e)
  (* The counter set to 1 is a statement of its own, as it is where codegen
     writes it out (Stat.explicit). *)
  | Stat.Repeat { pass = Some _; _ } -> (
      match Stat.explicit s with
      | [ Stat.Let { id; value }; looped ] ->
          let v = expr run fr value in
          sized run value.Expr.ty;
          bind fr id value.Expr.ty v;
          stat run fr looped
      (* Default: a pass counter is always written out as a let then the loop; anything else stops
         the evaluation. *)
      | _ -> stop "a loop's counter that is not written out")
  | Stat.Return e -> raise (Returned (expr run fr e))
  | Stat.If { cond; body } -> if bool_of (expr run fr cond) then stats run fr body
  | Stat.While { cond; body } ->
      while bool_of (expr run fr cond) do
        tick run;
        stats run fr body
      done
  | Stat.Repeat { count; body; pass = None } ->
      (* The count is read once; a count below one runs the body no times. *)
      let n = int_of (expr run fr count) in
      let i = ref 0L in
      while Int64.compare !i n < 0 do
        tick run;
        stats run fr body;
        i := Int64.succ !i
      done
  | Stat.Switch { value; cases } -> (
      match expr run fr value with
      | VCase (tag, _) -> (
          match List.assoc_opt tag cases with
          | Some body -> stats run fr body
          | None -> stop "a switch with no case for its tag")
      | _ -> stop "a switch on something not a sum")
  | Stat.Leave label -> raise (Left label)
  | Stat.Store { address; value } ->
      let p = ptr_of (expr run fr address) in
      let v = expr run fr value in
      sized run value.Expr.ty;
      store p value.Expr.ty v
  | Stat.Place { address; value; layout } ->
      let p = ptr_of (expr run fr address) in
      let v = expr run fr value in
      sized run value.Expr.ty;
      store p value.Expr.ty v;
      if p.path = [] then p.cell.layout <- Some layout
  | Stat.Overwrite { address; value; layout; setters } ->
      let p = ptr_of (expr run fr address) in
      let v = expr run fr value in
      bytes run (2 * weight v);
      let t = value.Expr.ty and layouts = run.prog.layouts in
      let old = load p in
      (* The old value's foreign handles end, or with [setters] are set
         from the incoming handles where they are settled (ffi-F12). *)
      let old, v =
        if run.stamps = 0L || not (holds run layout) then (old, v)
        else
          let old, v, actions =
            if setters then
              let v, actions = Handles.settled layouts layout t old v [] in
              (old, v, actions)
            else
              let old, actions = Handles.ended layouts layout t old [] in
              (old, v, actions)
          in
          Handles.run_all (handle_thunk run) actions;
          (old, v)
      in
      store p t (overwrite layouts layout t old v)
  | Stat.Reserve { id; scope; ty; layout } ->
      sized run ty;
      bind fr id ty (zero ty);
      hold run fr scope id layout
  | Stat.Spawn { task; thunk; frame; args; dest; island; _ } ->
      (* Run where it is spawned (opt-O8): its arguments first, in order, then
         the call, whose result is copied back at once. *)
      let values = List.map (expr run fr) args in
      let held =
        match zero frame with
        | VRecord a ->
            List.iteri (fun i v -> a.(i + 1) <- v) values;
            a
        | _ -> stop "a spawned call's frame that is not a struct"
      in
      let frame_cell = cell frame (VRecord held) in
      (* One thread runs the fold, so a subject needs no region of its
         own: the field the call reads points at the copy itself. *)
      (match island with
      | Some { Expr.copy = Some c; field; _ } ->
          let base = ptr_of (Value.at frame_cell) in
          store (offset base frame [ field ]) Ty.Ptr (VPtr (offset base frame [ c ]))
      | _ -> ());
      bind fr task Ty.Ptr (Value.at frame_cell);
      ignore (call run thunk [ Value.at frame_cell ]);
      Option.iter
        (fun id ->
          (* Default: only a struct frame carries a result; any other frame carries none. *)
          let t = match frame with Ty.Struct (r :: _) -> r | _ -> Ty.Void in
          bind fr id t (read_path frame_cell.value [ Member 0 ]))
        dest
  (* A task spawned before the code being folded is still running: its
     join stays. *)
  | Stat.Join task -> ignore (local fr task)

(* ---------------------------------------------------------------------- *)
(* Calls and the runtime                                                  *)
(* ---------------------------------------------------------------------- *)

(* The slot [id] recorded as held by [scope] of [fr], when its layout may
   hold a foreign handle, which only a call into C can make. *)
and hold run fr scope id layout =
  if Hashtbl.length run.prog.c.C_cross.thunks > 0 && holds run layout then
    Option.iter (fun c -> run.held <- (fr.locals, scope, c, layout) :: run.held) (Locals.find_opt fr.locals id)

(* The held slots of [scope] in [fr] ended: every foreign handle they hold
   released by its free thunk, by descending stamp (ffi-F12). *)
and drain run fr scope =
  if run.held <> [] then begin
    let mine, others = List.partition (fun (l, s, _, _) -> l == fr.locals && s = scope) run.held in
    run.held <- others;
    if run.stamps > 0L then
      Handles.run_all (handle_thunk run)
        (List.fold_left
           (fun acc (_, _, (c : cell), layout) ->
             let v, acc = Handles.ended run.prog.layouts layout c.ty c.value acc in
             c.value <- v;
             acc)
           [] mine)
  end

(* The start-up function of the foreign capability whose C global is [g]
   at [address], run before the first read through it (spec ffi.md §5.1),
   through the thunk Cgt.Type_layout.startup_call names after the global.
   The build's counterpart starts once in each run's C memory, which
   starts from C's initial state as each run of the program does. A
   capability with no start-up function has no such thunk. *)
and start_capability run g address =
  if not (List.mem g run.started) then begin
    run.started <- g :: run.started;
    match Hashtbl.find_opt run.prog.c.C_cross.thunks (g ^ ".init") with
    | Some f -> ignore (C_cross.call run.prog.c (c_run run) f [ (address, Ty.Ptr) ] Ty.Void)
    | None -> ()
  end

(* A foreign handle's free or set thunk run on its objects' pointers. *)
and handle_thunk run thunk args = ignore (foreign run thunk (List.map (fun a -> (a, Ty.Ptr)) args) Ty.Void)

(* A call of the glue's [thunk]: one that reaches a capability is the
   running program's (ffi-F17), and any other runs the C it calls. *)
and foreign run thunk args ret =
  let call f =
    read_outside := true;
    C_cross.call run.prog.c (c_run run) f args ret
  in
  match Hashtbl.find_opt run.prog.c.C_cross.thunks thunk with
  | None -> stop "a call into C with no thunk in the program"
  | Some f when f.Foreign.capability && f.Foreign.writes && Option.is_some run.explicit ->
      raise (Writes ("it " ^ Comptime_writes.describe (Comptime_writes.Calls_mut f.Foreign.c_function)))
  | Some f when f.Foreign.capability && Option.is_some run.explicit ->
      Option.iter (fun x -> x.reads <- x.reads + 1) run.explicit;
      call f
  | Some f when f.Foreign.capability ->
      stop "a call that reads or writes a capability, which only the running program makes"
  | Some f -> call f

(* The run's C memory, made at its first call into C. A function value C
   calls is run here, by its adapter (ffi-F18). *)
and c_run run =
  match (run.c_run, run.prog.c.C_cross.ir) with
  | Some c, _ -> c
  | None, None -> stop "a call into C whose body is not in the build"
  | None, Some ir ->
      (* C's constructors run while its state is made, before any function
         value has been passed to C. *)
      let declared name args =
        match run.c_run with Some c -> C_cross.adapter run.prog.c c name args (call run) | None -> None
      in
      let c = C_eval.create ir { C_eval.spend = spend run; declared; bounded = run.bounded } in
      run.c_run <- Some c;
      c

and call run fn args =
  match Funcs.find_opt run.prog.funcs fn with
  | None -> stop "a call to a function with no body here"
  | Some { func = f; _ } when f.Func.linkage = Linkage.Imported -> stop "a call to a function with no body here"
  | Some ({ func = f; _ } as e) -> (
      if List.length f.Func.params <> List.length args then stop "a call with the wrong arguments";
      (* A call made before with the same arguments gives what it gave then.
         A run that makes a constant changes what a constant's state holds,
         and a call's arguments do not show that change, so the evaluator
         memoizes no call of such a run. *)
      let key =
        if run.making = None && remembers run.prog.funcs e then
          let consts = List.map export args in
          if List.for_all Option.is_some consts then Some (fn, List.map Option.get consts) else None
        else None
      in
      match Option.bind key (Key.find_opt run.prog.memo) with
      | Some m ->
          charge_outputs run ?first:(match m.outputs with o :: _ -> Some o | [] -> None) ~count:m.count ~text:m.text ();
          run.outputs <- List.rev_append m.outputs run.outputs;
          import m.result
      | None ->
          run.depth <- run.depth + 1;
          if run.depth > max_depth && run.bounded then stop "calls nested too deep";
          let reads_before = reads run in
          (* As many locals as the last call of the function numbered. *)
          let fr = { locals = Locals.create ~size:e.frame (); outer = None } in
          List.iter2 (fun (id, ty) v -> bind fr id ty v) f.Func.params args;
          let before = run.outputs and count = run.output_count and text = run.output_bytes in
          let result = try stats run fr f.Func.body; VUnit with Returned v -> v in
          run.depth <- run.depth - 1;
          e.frame <- Locals.size fr.locals;
          (match (key, export result) with
          (* A call that read capability-backed state, or made a package
             constant, gave what this build's reads gave: no other call
             with the same arguments is sure to give it. *)
          | Some _, _ when reads run <> reads_before -> ()
          | Some key, Some c ->
              Key.replace run.prog.memo key
                {
                  result = c;
                  outputs = outputs_since before run.outputs;
                  count = run.output_count - count;
                  text = run.output_bytes - text;
                }
          | _ -> ());
          result)

(* A runtime function run as its C body computes, by its row of
   [Cgt.Runtime.facts]: the evaluator refuses a call that writes
   capability-backed state inside a `comptime` call (the Comptime_writes
   search has already rejected it, so this check guards against a gap in
   that search); a call that reads such state reads the build machine's counterpart inside a `comptime` call,
   and stops any other run, as every other [Input] does. *)
and runtime run (fn : Cgt.Runtime.fn) args =
  let facts = Cgt.Runtime.facts fn in
  (match (facts.Cgt.Runtime.writes, run.explicit) with
  | Some w, Some _ -> raise (Writes ("it " ^ Comptime_writes.describe (Comptime_writes.Writes w)))
  | _ -> ());
  let reads = Option.is_some facts.Cgt.Runtime.reads && Option.is_some run.explicit in
  match (Intrinsics.classify fn, fn, args) with
  | _, Cgt.Runtime.Arguments, [] when reads -> build_arguments run
  | _, Cgt.Runtime.Monotonic_ns, [] when reads -> monotonic_ns run
  | _, Cgt.Runtime.File_read, [ path; status ] when reads -> (
      match file_read run (text_of path) with
      | Ok text ->
          bytes run (String.length text);
          VText text
      | Error code ->
          store (ptr_of status) Ty.I64 (VInt code);
          VText "")
  | _, Cgt.Runtime.File_kind, [ path ] when reads -> VInt (file_kind run (text_of path))
  | _, Cgt.Runtime.Dir_list, [ path; status ] when reads -> (
      match dir_list run (text_of path) with
      | Ok list -> list
      | Error code ->
          store (ptr_of status) Ty.I64 (VInt code);
          empty ())
  | Intrinsics.Input, (Cgt.Runtime.Tick_start | Cgt.Runtime.Tick), _ when Option.is_some run.explicit ->
      stop "a worker's timer, which only the running program keeps"
  | ( Intrinsics.Input,
      ( Cgt.Runtime.Workers_new | Cgt.Runtime.Workers_start | Cgt.Runtime.Workers_publish
      | Cgt.Runtime.Workers_state | Cgt.Runtime.Workers_elements | Cgt.Runtime.Workers_finish ),
      _ )
    when Option.is_some run.explicit ->
      stop "a worker pool, which this compiler does not run at compile time"
  | ( Intrinsics.Input,
      ( Cgt.Runtime.C_held_new | Cgt.Runtime.C_held_settle | Cgt.Runtime.C_held_lend | Cgt.Runtime.C_held_renew
      | Cgt.Runtime.C_held_enter | Cgt.Runtime.C_held_leave | Cgt.Runtime.C_held_write | Cgt.Runtime.C_held_lock
      | Cgt.Runtime.C_held_unlock | Cgt.Runtime.C_held_end ),
      _ ) ->
      stop "a C-held object's scope, which lives across a host's calls"
  | Intrinsics.Input, _, _ -> stop "an input, which only the running program has"
  | _, Cgt.Runtime.Print, [ text ] ->
      ignore (text_of text);
      VUnit
  | _, Cgt.Runtime.Set_threads, [ count ] -> VInt (if Int64.compare (int_of count) 1L < 0 then 0L else 1L)
  | _, Cgt.Runtime.Set_threads_auto, [] -> VUnit
  | _, Cgt.Runtime.Text_expect, [] -> VInt 0L
  (* A fold reads C's bytes out of C's memory (ffi-F18), so it copies them
     whichever allocator gave them. *)
  | _, Cgt.Runtime.Text_taken, [ v; _ ] ->
      let v = text_of v in
      bytes run (String.length v);
      VText v
  | _, Cgt.Runtime.Text_join, [ l; r ] ->
      let l = text_of l and r = text_of r in
      bytes run (String.length l + String.length r);
      VText (l ^ r)
  | _, Cgt.Runtime.Text_equal, [ l; r ] ->
      let l = text_of l and r = text_of r in
      bytes run (min (String.length l) (String.length r));
      VInt (if String.equal l r then 1L else 0L)
  | _, Cgt.Runtime.Text_i32, [ VInt i ]
  | _, Cgt.Runtime.Text_i64, [ VInt i ] ->
      let text = Int64.to_string i in
      bytes run (String.length text);
      VText text
  | _, Cgt.Runtime.Text_f32, [ VFloat f ] ->
      let text = float_text Ty.F32 f in
      bytes run (String.length text);
      VText text
  | _, Cgt.Runtime.Text_f64, [ VFloat f ] ->
      let text = float_text Ty.F64 f in
      bytes run (String.length text);
      VText text
  | _, Cgt.Runtime.Parse_i64, [ text; out ] -> (
      let text = text_of text in
      bytes run (String.length text);
      match parse_i64 text with
      | Some n ->
          store (ptr_of out) Ty.I64 (VInt n);
          VInt 1L
      | None -> VInt 0L)
  | _, Cgt.Runtime.Parse_f64, [ text; out ] -> (
      let text = text_of text in
      bytes run (String.length text);
      match parse_f64 text with
      | Some f ->
          store (ptr_of out) Ty.F64 (VFloat f);
          VInt 1L
      | None -> VInt 0L)
  | _, Cgt.Runtime.Parse_f64_at, [ text; out; start; count ] -> (
      let text = text_of text in
      let start = int_of start and count = int_of count in
      if
        Int64.compare start 1L < 0
        || Int64.compare count 0L < 0
        || Int64.compare count (Int64.sub (Int64.of_int (String.length text)) (Int64.pred start)) > 0
      then stop "a range out of the text";
      let text = String.sub text (Int64.to_int start - 1) (Int64.to_int count) in
      bytes run (String.length text);
      match parse_f64 text with
      | Some f ->
          store (ptr_of out) Ty.F64 (VFloat f);
          VInt 1L
      | None -> VInt 0L)
  | _, Cgt.Runtime.List_new, [] -> empty ()
  | _, Cgt.Runtime.List_push, [ list; stride ] -> (
      match load (ptr_of list) with
      | VList l ->
          l.stride <- Int64.to_int (int_of stride);
          make_room run l;
          let c = cell Ty.Void VNull in
          l.items.(l.count) <- c;
          l.count <- l.count + 1;
          at c
      | _ -> stop "a push onto something not a list")
  | _, Cgt.Runtime.List_at, [ list; index; _stride ] -> (
      let i = int_of index in
      match load (ptr_of list) with
      | VList l when Int64.compare i 1L >= 0 && Int64.compare i (Int64.of_int l.count) <= 0 ->
          at l.items.(Int64.to_int i - 1)
      | VList _ -> stop "an index out of range"
      | _ -> stop "an element of something not a list")
  (* The element at [index] has moved out: the list closes the gap its
     cell leaves. *)
  | _, ((Cgt.Runtime.List_remove _ | Cgt.Runtime.List_swap_remove _) as fn), [ list; index; _ ] -> (
      let i = Int64.to_int (int_of index) - 1 in
      match load (ptr_of list) with
      | VList l when i >= 0 && i < l.count ->
          let last = l.count - 1 in
          (match fn with
          | Cgt.Runtime.List_remove _ ->
              bytes run (8 * (last - i));
              Array.blit l.items (i + 1) l.items i (last - i)
          | _ -> l.items.(i) <- l.items.(last));
          l.items.(last) <- cell Ty.Void VNull;
          l.count <- last;
          VUnit
      | VList _ -> stop "an index out of range"
      | _ -> stop "a removal from something not a list")
  | _, Cgt.Runtime.Array_at, [ array; index; count; _stride ] ->
      let i = int_of index in
      if Int64.compare i 1L < 0 || Int64.compare i (int_of count) > 0 then stop "an index out of range";
      let p = ptr_of array in
      VPtr { p with path = p.path @ [ Member (Int64.to_int i - 1) ] }
  (* Where a constant is made, whether this is the first read is a fact of
     the running program, not of the code: the read stays. A read inside a
     call is the whole call, which folds when the constant does. *)
  | _, (Cgt.Runtime.Constant_begin | Cgt.Runtime.Constant_end), _
    when run.depth = 0 && run.making = None && Option.is_none run.explicit ->
      stop "where a package constant is made"
  | _, Cgt.Runtime.Constant_begin, [ state ] -> (
      let p = ptr_of state in
      match load p with
      | VInt -1L -> VInt 0L
      | VInt 0L ->
          Option.iter (fun x -> x.reads <- x.reads + 1) run.explicit;
          store p Ty.I64 (VInt 1L);
          VInt 1L
      | VInt _ -> stop "a package constant read while it is made"
      | _ -> stop "a package constant that does not fold")
  | _, Cgt.Runtime.Constant_end, [ state; _value; _layout ] ->
      store (ptr_of state) Ty.I64 (VInt (-1L));
      VUnit
  (* A handle C made during the run takes the next of the run's own
     stamps, which order its end among the others the run made (ffi-F12). *)
  | _, Cgt.Runtime.Handle_made, [ VNull ] -> VInt 0L
  | _, Cgt.Runtime.Handle_made, [ VForeign _ ] ->
      run.stamps <- Int64.succ run.stamps;
      VInt run.stamps
  | _, Cgt.Runtime.Writeback, [ target; copy; _size; _layout ] ->
      let from = ptr_of copy in
      store (ptr_of target) from.cell.ty (load from);
      VUnit
  | _ -> stop "a runtime call the tree does not make"
