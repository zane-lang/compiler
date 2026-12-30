(* Lowering's state (docs/design/lowering.md): the verbs and types a program
   has reached, what a TST local stands for where it is read, and the
   context a body is lowered in. The errors lowering raises for a construct
   it cannot handle yet are here too, since every part of lowering can raise
   them. *)

module T = Tst.Nodes
module S = Tst.Signature
module Tty = Tst.Ty
open Nodes

(* [refuse] raises [Refusal] with the span and message alone. The body of
   the verb being lowered renders it through the verb's provenance
   ([rendered], below), as pass 5 renders its own errors (Tst.Provenance),
   and raises [Refused] with the diagnostic, which bodies around it let
   through, so the innermost verb names the instance. *)
exception Refusal of Source.Span.t * string
exception Refused of Diagnostic.t

let refuse span message = raise (Refusal (span, message))
let render provenance span message = fst (Tst.Provenance.report provenance span message)

(* The internal errors every part of lowering raises when the tree breaks an
   invariant pass 5 holds, each worded once. *)
let wrong_arguments span spelling = Diagnostic.bug ~span (Printf.sprintf "lowering: `%s` with the wrong arguments" spelling)
let expected span what = Diagnostic.bug ~span (Printf.sprintf "lowering expected %s here" what)
let no_body span = Diagnostic.bug ~span "lowering: a call to a verb it has no body for"
let no_case span = Diagnostic.bug ~span "lowering: an expression of a form it has no case for"

(* A verb to lower: a declaration, or an instance of a generic declaration,
   which [key] distinguishes from its other instances by the arguments it was
   given.
   [literals] binds parameters the function does not take to the literals a
   spawned call gave them (docs/design/lowering.md §9). *)
type verb = {
  decl : int;
  key : string;
  instance : (Tty.param * Tty.arg) list;
  signature : S.t;
  (* The body's parameters, each with its signature parameter (a parameter
     that binds a type or a number has none). *)
  params : T.Parameter.t list;
  body : T.Block.t;
  literals : (int * T.Expr.t) list;
  (* Where the checker requested the instance, which a refusal in [body]
     names (Tst.Provenance); [Plain] for a verb that is no instance. *)
  provenance : Tst.Provenance.t;
}

(* What a TST local stands for where lowering reads it. A verb that is
   expanded (low-L11) binds its parameters to these: a slot of the function it is
   expanded into, a literal its concept parameter was given, or the code of a
   block argument. A `mut` subject, a borrowed owner and a large value read
   where the caller keeps it (Lower_calls.lends_large), for an expanded verb or
   for a call that runs its arguments first, are each a [Pointer]: a
   slot holding the address of the caller's place (low-L6). So are a match
   binder, by its payload's address, and an element of a held array literal
   that a list is made from, by its address in the array
   (Lower_data.listed). A local bound to a spawned call's result is a
   [Future]: the code that waits for the call and settles how it ended, and
   the address of its result, which is absent when the result is `Unit`. *)
type binding =
  | Slot of int
  | Pointer of int
  (* A pointer to a reference in its 32-bit form (Type_layout.ref_slot):
     a match binds an `&` payload to its slot, and a list made from a held
     array literal reads each `&` element from its slot, so a read decodes
     it and a write encodes it there. *)
  | Ref_slot of int
  (* Experimental: a pointer to a pooled variant's node, or to a payload
     inside a node, laid out as Type_layout.node_ty describes. *)
  | Node of int
  | Literal of T.Expr.t
  | Code of closure
  | Future of { settle : unit -> Stat.t list; at : Expr.t option }

(* A block argument keeps the context it was written in, so its locals and
   its `return` resolve as they did there. *)
and closure = { block : T.Block.t; ctx : ctx }

and ctx = {
  env : (int, binding) Hashtbl.t;
  (* Where a `return` goes: out of the function, or out of the expansion
     that is being lowered, storing its result. *)
  exit : exit;
  (* The verbs being written out around this point, each as its declaration
     and its instance's key. An instance that would expand into itself is
     refused rather than expanded forever; another instance of the same
     declaration expands, as the checker's Expansions allows. A small
     function is not inlined or walked inside its own declaration. *)
  expanding : (int * string) list;
  (* Whether this point runs in a loop's body, so a small function called
     here is written out where it is called (low-L11, Verbs.walks). *)
  loop : loop;
  (* Where an `abort` goes (low-L12): out of the function by its aborted
     outcome, or into the handler of the call or `match` it belongs to. *)
  abort : Source.Span.t -> Expr.t -> Stat.t list;
  (* Where a `resolve` goes: past the operation its handler handles, with
     the handled expression's type, which the resolved value is moved at. *)
  resolve : (Tty.t * (Tty.t -> Expr.t -> Stat.t list)) option;
  (* The code that ends this invocation with `Unit`: a return from the
     function, or leaving the expansion (control-flow.md §4.2). *)
  finish : Source.Span.t -> Stat.t list;
  (* The lowering of `@controlflow$exitFromCall` here: end the invocation that
     called the verb whose body the exit is in. *)
  exit_call : Source.Span.t -> Stat.t list;
  (* The block being lowered, which holds its reference-type locals (low-L8). *)
  scope : scope;
  (* The provenance of the verb whose body this context belongs to. Code of
     a caller that runs inside an expansion, a block argument or an abort
     handler, renders its refusals through its own context's provenance, not
     the expanded verb's ([rendered]). *)
  provenance : Tst.Provenance.t;
}

(* A block's arena, made the first time the block holds a value, and the code
   that settles each call spawned in the block that can abort or exit, in
   case nothing reads the call first. [wants] is each callee and `^T`
   parameter this block moves a fresh owner into: the block keeps an arena
   for them only if one of those callees can drop what it is given
   (Regions). *)
and scope = {
  mutable arena : int option;
  mutable settles : (unit -> Stat.t list) list;
  mutable wants : (string * int) list;
}

(* [Walked] is inside a function written out because a loop calls it:
   nothing in that function is written out that way again, so each loop
   writes out one level of the functions it calls. *)
and loop = Outside | Inside | Walked

(* A `return` from an expansion stores into [result], which has the TST type
   [ret]: a value moves there, or a reference is minted, as into any storage. *)
and exit = Function | Leave of { label : int; result : int option; ret : Tty.t }

(* The callee a want names when the call has no function Regions can see,
   such as a function value or a verb expanded where it is called: no
   symbol is empty, so Regions finds none of this callee's parameters kept,
   and the arena stays. *)
(* The arguments of a call to the verb [r] names that pass a value or a
   block: a type or a number that picks the instance passes nothing
   (Tst.Call). *)
let passed (r : T.Verb_ref.t) args = List.map (fun (p : Tst.Call.pass) -> p.Tst.Call.arg) (Tst.Call.passed (Tst.Call.of_ref r args))

(* Parameter rows for a function lowering makes itself, which no signature
   declares: each local is a parameter that takes a value, in order, and with
   [subject] the first is the subject. *)
let rows ?(subject = false) (ls : T.Local.t list) =
  List.mapi
    (fun index (local : T.Local.t) ->
      { T.Parameter.param = S.param local.T.Local.name local.T.Local.ty; index; local; subject = subject && index = 0 })
    ls

(* [v]'s parameter at index [i] of its signature, which a call's pass and a
   field constructor's slot both name (Tst.Call). *)
let param_at span (v : verb) i =
  match List.find_opt (fun (p : T.Parameter.t) -> p.T.Parameter.index = i) v.params with
  | Some p -> p.T.Parameter.local
  | None -> Diagnostic.bug ~span (Printf.sprintf "lowering: %s has no parameter %d" v.signature.S.name i)

(* The locals [v]'s body reads its parameters through, in order. *)
let locals (v : verb) = List.map (fun (p : T.Parameter.t) -> p.T.Parameter.local) v.params

(* Each of [v]'s parameters with the argument a call gives it. [args] are the
   call's arguments that pass a value or a block (Tst.Call.passed), which line
   up with the body's parameters one to one, as Tst.Call states: this is the
   one place lowering pairs them. *)
let bound span (v : verb) args =
  if List.length args <> List.length v.params then
    Diagnostic.bug ~span
      (Printf.sprintf "lowering: a call to %s passes %d arguments to %d parameters" v.signature.S.name
         (List.length args) (List.length v.params));
  List.combine v.params args

let dropping = ""

(* A step from an owner down to a value it holds inline: a member, a case's
   payload or an element. Any two cases count as one step, since their
   payloads share one room, and so do any two elements, whose indices are
   not known. *)
type step = Member of string | Case | Elem

(* A place written back into: its value's type, and its location, when that
   is known, as the type of the innermost owner it is reached through and the
   steps from there. *)
type written = { of_type : Tty.t; place : (Tty.t * step list) option }

(* A place the program a library's object is built for writes back into, as
   that program's build named it (Write_backs): its location, when known, as
   the innermost owner's type spelled out and the steps from there, and the
   written value's type with every type it holds, spelled out too. *)
type named_written = { owner_place : (string * step list) option; holding : string list }

(* A package constant: its symbol, its package, its declared type and its
   value. *)
type constant = { symbol : string; package : string; ty : Tty.t; value : T.Expr.t }

type state = {
  (* Each verb by its [key]: a declaration's id, and an instance's with its
     arguments. *)
  verbs : (string, verb) Hashtbl.t;
  (* The declared types and their classification, as the checker
     classified them ([Tst.Nodes.Program.types]), which [Program] sets. *)
  mutable types : Tst.Types.t;
  (* Whether each foreign handle type is a capability, outside state or data
     ([T.Decl.handle_kind], ffi.md §4.2), which pass 4 decides. *)
  handle_kinds : (Tty.type_id, T.Decl.handle_kind) Hashtbl.t;
  (* Each layout the program names, by the type it describes (low-L9). *)
  layouts : (string, Layout.position list) Hashtbl.t;
  mutable named : string list;
  (* Each enum map: the enum it ranges over, and its entries. *)
  maps : (int, Tty.t * (string * T.Expr.t) list) Hashtbl.t;
  (* Each package constant, by declaration, and the constants whose making
     is still to be lowered. *)
  constants : (int, constant) Hashtbl.t;
  made : int Queue.t;
  (* The program's variables, latest first. *)
  mutable globals : Global.t list;
  (* The package constants whose makers are lowered, latest first. *)
  mutable makers : Constant.t list;
  (* The count of functions the compiler has made for spawned calls to verbs
     expanded where they are called. *)
  expanded : int ref;
  (* The count of functions the compiler has made for spawned calls to
     intrinsics. *)
  intrinsics : int ref;
  (* Each field constructor's defaults, by entry slot, by verb key. *)
  defaults : (string, (int * T.Expr.t) list) Hashtbl.t;
  (* Each lambda's symbol (docs/design/symbols.md), by its body, which is the
     only feature that distinguishes two lambdas: an instance's body has
     lambdas of its own. *)
  mutable lambdas : (T.Block.t * string) list;
  (* Each call marked `comptime`, by the marked expression: the lambda it
     is lifted into ([Lower_comptime]), whose body returns the expression,
     and the span of the call. The lambda is named as one, among the
     lambdas of the verb it is written in, and its symbol is in
     [comptime]. *)
  mutable marked : (T.Expr.t * (T.Expr.t * Source.Span.t)) list;
  (* For each call marked `comptime` that names a local, by the marked
     expression: the statements its lifted lambda runs before it
     (Tst.Comptime_locals). *)
  mutable computes : (T.Expr.t * T.Stat.t list) list;
  comptime : (string, Source.Span.t) Hashtbl.t;
  (* The lambdas whose type C can call, with the C types their values are
     passed as (docs/design/ffi.md ffi-F11), and [package], the root package's
     symbol prefix, which names the C entries of lambdas that other objects
     lift too. *)
  mutable callbacks : Callback.t list;
  mutable package : string;
  (* Symbols already lowered or being lowered, by verb key, and the verbs
     still to lower. *)
  symbols : (string, string) Hashtbl.t;
  pending : verb Queue.t;
  (* The next local or label of the function being lowered, and its locals
     that hold a value type (Func.values). *)
  mutable next : int;
  mutable values : int list;
  (* The form in which a `return` from the function being lowered returns
     its value: the value itself, or the done case of its outcome (low-L12), and
     the verb's return type. *)
  mutable returns : Expr.t -> Expr.t;
  mutable ret : Tty.t;
  (* Experimental: the local holding the address of the pool a function
     that returns a pooled variant builds its result in (Lower.into). *)
  mutable dest : int option;
  (* The verb's abort type, which an `abort` hands its value on as. *)
  mutable aborts : Tty.t;
  (* The function each spawned call runs through, latest first. *)
  mutable spawned : Func.t list;
  (* The symbol of the function being lowered, and each arena that is kept
     only if a callee can drop a fresh owner moved into it: by function and
     arena, the callees and `^T` parameters the arena is for (Regions). *)
  mutable current : string;
  (* The provenance of the innermost verb being lowered ([rendered]), which
     a verb lifted out of its body, a lambda or a spawned call's wrapper,
     carries, since it is lowered after that body. *)
  mutable provenance : Tst.Provenance.t;
  wants : (string * int, (string * int) list) Hashtbl.t;
  (* Whether the build is a library's object, whether a package's verbs are
     exported from it for other objects to link against
     (docs/design/separate-compilation.md sep-C5), the prefix before each
     package's name in a symbol, and whether a package is a stamped
     dependency, which arrives as objects of its own (sep-C1, sep-C6). *)
  library : bool;
  (* Retain reachable stamped dependency bodies for optimization. They are
     never emitted as ordinary definitions in this object's code. *)
  import_bodies : bool;
  (* Whether this is a program none of whose code spawns or makes a worker
     pool, which runs on one thread. *)
  exclusive : bool;
  (* The places a spawned call may write a value back into, reached through
     an owner (concurrency.md §4.4), or [None] for a library, into whose
     places a program that spawns may write back any value
     (Type_layout.snapshots). *)
  mutable written_back : written list option;
  (* The places written back by the program a library's object is built
     for, when the build was given them (`--program-write-backs`). *)
  mutable program_written : named_written list;
  (* The C-held types (packages.md §8.5) whose objects one export of the
     build may write while another reads them (concurrency.md §4.7): some
     export borrows the type read-only, and some has it as a `this T mut`
     subject. [None] for a library, whose exports' objects any export of
     the program may read or write. *)
  mutable c_held_shared : Tst.Ty.t list option;
  exports : string -> bool;
  stamp : string -> string;
  stamped : string -> bool;
  (* Whether another object may emit an instance of a package, or a package
     constant, that this object emits too, so that the linker keeps one
     copy of the two (sep-C4). *)
  merges : string -> bool;
  (* The lambda-variables other objects link against, those a stamped
     dependency's objects define, and those of an instance that [merges],
     by verb key. *)
  exported : (string, unit) Hashtbl.t;
  imported : (string, unit) Hashtbl.t;
  merged : (string, unit) Hashtbl.t;
  (* The size of the main context's range of frames, which no value may
     outgrow (`--fixed-region`), and each layout whose size has been
     checked against it (Type_layout.ty). *)
  region : int;
  sized : (Nodes.Ty.t, unit) Hashtbl.t;
  (* Each type's layout once worked out: [shapes] of a declared type
     (Type_layout.shape), [lowered] of any type whose size has been checked
     (Type_layout.ty), and whether a type owns a block (Type_layout.owns). *)
  shapes : (Tty.t, Nodes.Ty.t) Hashtbl.t;
  lowered : (Tty.t, Nodes.Ty.t) Hashtbl.t;
  owning : (Tty.t, bool) Hashtbl.t;
  (* Where each declared member of a struct goes in its layout, by the
     struct's type (Type_layout.member_index). *)
  orders : (Tty.t, int array) Hashtbl.t;
  (* Each expression verb's size with what it expands written out, by verb
     key, or [None] for a verb not expanded where it is called (low-L11,
     Verbs.inlines). *)
  sizes : (string, int option) Hashtbl.t;
  (* Each function's size where a loop's body writes it out, by verb key,
     or [None] for a function that a loop calls without writing it out
     (low-L11, Verbs.walks). *)
  walks : (string, int option) Hashtbl.t;
  (* Each foreign verb's C function, by verb key, and each thunk the
     functions lowered so far call, latest first (docs/design/ffi.md ffi-F8). *)
  foreign_verbs : (string, T.Foreign.t) Hashtbl.t;
  mutable thunks : Foreign.t list;
  (* Each body's subjects, parameters and binders, from which lowering
     determines whether an overwritten place is settled
     (Tst.States.of_program). *)
  mutable places : Tst.States.t option;
}

(* The walk over a verb's body, in [Lower], in the form the rest of lowering
   reaches it: the modules beside [Lower] are outside its recursion, so each
   of their functions takes this record as its first argument. *)
type walk = {
  expr : state -> ctx -> T.Expr.t -> Expr.t;
  value_of : state -> ctx -> T.Expr.t -> Expr.t;
  addr : state -> ctx -> Source.Span.t -> T.Expr.t -> Expr.t option;
  (* A place's own storage: for an `&` place, where its reference is held,
     not what the reference names, which [addr] gives. *)
  storage : state -> ctx -> Source.Span.t -> T.Expr.t -> Expr.t option;
  borrow : state -> ctx -> Source.Span.t -> T.Expr.t -> Expr.t;
  lend : state -> ctx -> Source.Span.t -> T.Expr.t -> Expr.t;
  reference_to : state -> ctx -> Source.Span.t -> T.Expr.t -> Expr.t;
  moved : state -> ctx -> Source.Span.t -> Tty.t -> T.Expr.t -> Expr.t;
  view : state -> ctx -> Source.Span.t -> T.Expr.t -> Expr.t;
  is_place : T.Expr.t -> bool;
  block : ?enter:(scope -> Stat.t list) -> state -> ctx -> T.Block.t -> Stat.t list;
  primitive : state -> ctx -> Source.Span.t -> Tst.Signature.t -> T.Arg.t list -> Tty.t -> Expr.t;
}

(* A state that has reached nothing yet. *)
let create ~region ~import_bodies ~library ~exclusive ~exports ~stamp ~stamped ~merges =
  {
    verbs = Hashtbl.create 64;
    types = Tst.Types.create (Hashtbl.create 1);
    handle_kinds = Hashtbl.create 4;
    maps = Hashtbl.create 16;
    constants = Hashtbl.create 16;
    made = Queue.create ();
    expanded = ref 0;
    intrinsics = ref 0;
    globals = [];
    makers = [];
    defaults = Hashtbl.create 8;
    lambdas = [];
    marked = [];
    computes = [];
    comptime = Hashtbl.create 8;
    callbacks = [];
    package = "";
    layouts = Hashtbl.create 16;
    named = [];
    symbols = Hashtbl.create 64;
    pending = Queue.create ();
    next = 0;
    values = [];
    returns = Fun.id;
    ret = Tty.Error;
    dest = None;
    aborts = Tty.Error;
    spawned = [];
    current = "";
    provenance = Tst.Provenance.Plain;
    wants = Hashtbl.create 16;
    library;
    import_bodies;
    exclusive;
    written_back = (if library then None else Some []);
    program_written = [];
    c_held_shared = None;
    exports;
    stamp;
    stamped;
    merges;
    exported = Hashtbl.create 8;
    imported = Hashtbl.create 8;
    merged = Hashtbl.create 8;
    region;
    sized = Hashtbl.create 64;
    shapes = Hashtbl.create 64;
    lowered = Hashtbl.create 256;
    owning = Hashtbl.create 256;
    orders = Hashtbl.create 64;
    sizes = Hashtbl.create 64;
    walks = Hashtbl.create 64;
    foreign_verbs = Hashtbl.create 8;
    thunks = [];
    places = None;
  }

(* [lower ()] at [provenance]: a refusal it raises is rendered through
   [provenance], and a verb it lifts out carries [provenance]. *)
let rendered st provenance lower =
  let outer = st.provenance in
  st.provenance <- provenance;
  match lower () with
  | v ->
      st.provenance <- outer;
      v
  | exception Refusal (span, message) ->
      st.provenance <- outer;
      raise (Refused (render provenance span message))
  | exception e ->
      st.provenance <- outer;
      raise e

let fresh st =
  st.next <- st.next + 1;
  st.next
