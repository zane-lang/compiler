(* A whole program lowered (docs/design/lowering.md): each verb's function,
   once the walk in [Lower] has reached it, the functions that make package
   constants (low-L16), and the program's roots, `main` or a library's every
   verb. *)

module T = Tst.Nodes
module S = Tst.Signature
module Tty = Tst.Ty
open Nodes
open State
open Type_layout
open Verbs
open Outcome
open Build
open Lower

(* Whether a slot of type [t] has a layout whose size lowering knows: a
   declared type, a list or a text. A runtime value such as `Console`
   belongs to the runtime, and has no such layout. *)
let rec laid_out (t : Tty.t) =
  match t with
  | Tty.Roaming t -> laid_out t
  | Tty.Named _ -> true
  (* Default: only a reference, a roaming value and a declared type are taken apart here; any other
     type has a known layout only as a text or a list. *)
  | _ -> Types.is_text t || Types.is_list t

(* Whether [p] is an instance of a parameterized package (packages.md §2.6).
   Each object that needs an instance makes it, as each makes a generic
   instance (separate-compilation.md sep-C4): no object exports it, and a
   stamped dependency's objects may lack it, since they may be older than
   its arguments. *)
let is_instance p = not (String.equal (Tst.Assembly.home_of p) p)

let func st (v : verb) : Func.t =
  let span = v.body.T.Block.span in
  st.next <- 0;
  st.values <- [];
  st.current <- symbol st v;
  let env = Hashtbl.create 16 in
  let places = ref [] in
  let params =
    List.map
      (fun (p : T.Local.t) ->
        let id = fresh st in
        if by_address st v p then begin
          Hashtbl.replace env p.T.Local.id (pointer_binding st v p id);
          if laid_out p.T.Local.ty then
            places := (id, if viewed st v p then node_ty st p.T.Local.span p.T.Local.ty else ty st p.T.Local.span p.T.Local.ty) :: !places;
          (id, Nodes.Ty.Ptr)
        end
        else begin
          (* An `&T` parameter is a settled owner's address (memory.md
             §4.1). That owner never moves and outlives the reference
             (§4.2), so its whole slot is there for the call too. *)
          (match p.T.Local.ty with
          | Tty.Reference r when laid_out r -> places := (id, ty st p.T.Local.span r) :: !places
          (* Default: only a reference parameter to a laid-out type names a place; any other
             parameter names none. *)
          | _ -> ());
          Hashtbl.replace env p.T.Local.id (slot st p.T.Local.ty id);
          (id, ty st p.T.Local.span p.T.Local.ty)
        end)
      (locals v)
  in
  let places = List.rev !places in
  (* Experimental: a function that pours its pooled result is given the
     pool to build it in (Lower.into). *)
  let pours = Lower_calls.pours st span v in
  st.dest <- None;
  let given =
    if pours then begin
      let d = fresh st in
      st.dest <- Some d;
      params @ [ (d, Nodes.Ty.Ptr) ]
    end
    else params
  in
  let returned o = if pours then Nodes.Ty.I64 else returned o in
  (* A `^T` parameter is an owner of the body (lifetimes.md §1.5): it is held
     in the body's own arena, so the body's drain ends it unless the body
     moved it on. *)
  let enter scope =
    List.concat
      (List.map2
         (fun (p : T.Local.t) (id, t) ->
           if roaming st p.T.Local.ty && held st p.T.Local.span p.T.Local.ty then begin
             let kept = fresh st in
             Hashtbl.replace env p.T.Local.id (slot st p.T.Local.ty kept);
             [ bind_local st scope p kept { Expr.node = Expr.Local id; ty = t } ]
           end
           else [])
         (locals v) params)
  in
  List.iter (fun (id, lit) -> Hashtbl.replace env id (Literal lit)) v.literals;
  let o = outcome st span v in
  let linkage =
    match v.signature.S.home with
    | S.Package p when st.exports p ->
        if v.instance = [] then Linkage.Exported else Linkage.Shared
    | S.Package p when st.stamped p ->
        if v.instance = [] then Linkage.Imported else Linkage.Shared
    | S.Package p when is_instance p && st.merges p -> Linkage.Shared
    | _ ->
        if Hashtbl.mem st.merged v.key then Linkage.Shared
        else if Hashtbl.mem st.exported v.key then Linkage.Exported
        else if Hashtbl.mem st.imported v.key then Linkage.Imported
        else Linkage.Local
  in
  let linkage =
    if linkage = Linkage.Imported && st.import_bodies then Linkage.Available else linkage
  in
  if linkage = Linkage.Imported then
    { Func.symbol = symbol st v; linkage; params = given; places; ret = returned o; body = []; values = [] }
  else begin
    st.returns <- (if plain o then Fun.id else outcome_case o done_);
    st.ret <- v.signature.S.ret;
    st.aborts <- Option.value ~default:Tty.Error v.signature.S.abort;
    let ctx =
      {
        env;
        exit = Function;
        expanding = [];
        loop = Outside;
        abort =
          (fun _ value ->
            let value =
              match v.signature.S.abort with
              | Some t -> escape st span t None value
              | None -> value
            in
            [ Stat.Return (outcome_case o aborted value) ]);
        resolve = None;
        finish = no_block;
        exit_call = (fun _ -> [ Stat.Return (outcome_case o exited unit_) ]);
        scope = { arena = None; settles = []; wants = [] };
        provenance = v.provenance;
      }
    in
    let body =
      match Hashtbl.find_opt st.foreign_verbs v.key with
      | Some f -> Lower_foreign.body st ctx env span ~lower:(expr st ctx) v f
      | None -> rendered st v.provenance (fun () -> block ~enter st ctx v.body)
    in
    { Func.symbol = symbol st v; linkage; params = given; places; ret = returned o; body; values = st.values }
  end

(* low-L16. The function that makes a package constant: the first call makes the
   constant's value, in a scope of its own, and stores it in the constant's
   variable, whose blocks then move into the constants' region; every call
   returns the variable's address. A context that finds another context
   making the constant waits for it. A program's constants live as long as
   the program, as that region does, so nothing ends them. The constant is
   local to a program's object, and shared by every object of a library or a
   stamped dependency that reads it, as a generic instance is, and so is a
   constant of an instance of a library's or a dependency's package. *)
let made st decl : Func.t =
  let c = Hashtbl.find st.constants decl in
  let span = c.value.T.Expr.span in
  st.next <- 0;
  st.current <- c.symbol;
  let linkage = if st.merges c.package then Linkage.Shared else Linkage.Local in
  let lowered = ty st span c.ty in
  let value = c.symbol ^ ".value" and state = c.symbol ^ ".state" in
  st.globals <-
    { Global.symbol = state; linkage; ty = Nodes.Ty.I64; per_thread = false }
    :: { Global.symbol = value; linkage; ty = lowered; per_thread = false }
    :: st.globals;
  st.makers <- { Constant.maker = c.symbol; state; value } :: st.makers;
  let global g = ptr (Expr.Global g) in
  let scope = { arena = None; settles = []; wants = [] } in
  let ctx = { (constant_ctx ()) with scope } in
  let stored = Stat.Store { address = global value; value = moved st ctx span c.ty c.value } in
  let settled = List.concat_map (fun settle -> settle ()) (List.rev scope.settles) in
  let finish =
    Expr.Runtime
      {
        fn = Runtime.Constant_end;
        args = [ global state; global value; layout_table (layout st span c.ty) ];
      }
  in
  let body = (stored :: settled) @ [ Stat.Eval { Expr.node = finish; ty = Nodes.Ty.Void } ] in
  let body = close st scope body in
  let begin_ = Expr.Runtime { fn = Runtime.Constant_begin; args = [ global state ] } in
  let begin_ = { Expr.node = begin_; ty = Nodes.Ty.I64 } in
  let one = { Expr.node = Expr.Int 1L; ty = Nodes.Ty.I64 } in
  let first = Expr.Binary { op = Expr.Eq; left = begin_; right = one } in
  let first = { Expr.node = first; ty = Nodes.Ty.I1 } in
  {
    Func.symbol = c.symbol;
    linkage;
    params = [];
    places = [];
    ret = Nodes.Ty.Ptr;
    body = [ Stat.If { cond = first; body }; Stat.Return (global value) ];
    values = [];
  }

(* docs/design/symbols.md: a lambda is named after the verb it is written in
   and its position among that verb's lambdas, counted from 1 in source
   order, nested lambdas included, and a package lambda-variable's lambda is
   named after the variable. [owner] is the verb's symbol, the variable's, or
   an enum map's or a default's. *)
let name_lambdas st owner (code : Tst.Bodies.code) =
  let n = ref 0 in
  let rec block (b : T.Block.t) =
    List.iter (fun (s : T.Stat.t) -> List.iter expr (Tst.Traverse.stat_exprs s)) b.T.Block.stats
  and expr e =
    (match e.T.Expr.node with
    | T.Expr.Comptime inner when not (List.mem_assq inner st.marked) ->
        let computes = Option.value ~default:[] (List.assq_opt inner st.computes) in
        let lambda, body = Lower_comptime.lambda ~computes inner in
        incr n;
        let symbol = Printf.sprintf "%s$lambda%d" owner !n in
        st.lambdas <- (body, symbol) :: st.lambdas;
        st.marked <- (inner, (lambda, e.T.Expr.span)) :: st.marked;
        Hashtbl.replace st.comptime symbol e.T.Expr.span
    (* Default: only a compile-time expression not yet marked becomes a lambda; any other expression
       is walked through its parts. *)
    | _ -> ());
    List.iter part (Tst.Traverse.parts e)
  and part = function
    | Tst.Traverse.Same x -> expr x
    | Tst.Traverse.Arm b | Tst.Traverse.Handler b | Tst.Traverse.Block b -> block b
    | Tst.Traverse.Lambda b ->
        incr n;
        st.lambdas <- (b, Printf.sprintf "%s$lambda%d" owner !n) :: st.lambdas;
        block b
  in
  match code with
  | Tst.Bodies.Block b -> block b
  | Tst.Bodies.Value e -> expr e
  | Tst.Bodies.Entries es -> List.iter (fun (_, e) -> expr e) es

(* The functions a library's object holds, besides the functions they call: every
   verb of each of its own packages that is not generic and has a function of its
   own (low-L11), and every lambda-variable, which other objects call by name
   (docs/design/separate-compilation.md sep-C5); and the free and set thunks of
   each of its foreign handle types, which other objects call when they end
   or overwrite a handle (docs/design/ffi.md ffi-F8). *)
let library_roots st (root : T.Package.t) =
  List.iter
    (fun (d : T.Decl.t) ->
      let declared (signature : S.t) =
        if signature.S.generics = [] then
          match verb_of st d.T.Decl.id [] with
          | Some v when not (expands v) -> ignore (symbol st v)
          | _ -> ()
      in
      match d.T.Decl.node with
      | T.Decl.Verb { signature; body = T.Decl.Checked _ | T.Decl.Foreign _ } -> declared signature
      | T.Decl.Subscript { signature; value = Some _; _ } -> declared signature
      (* An exported lambda's adapter passes C-held objects, which a root
         that exports it calls (docs/design/ffi.md ffi-F20). *)
      | T.Decl.Constant { value = { T.Expr.node = T.Expr.Lambda l; ty; span }; export; _ } ->
          Hashtbl.replace st.exported ("lambda " ^ Lower_lambda.lambda ~export:(Option.is_some export) st span ty l) ()
      | T.Decl.Type { name; params = []; definition = T.Decl.Handle (h, kind); _ } ->
          ignore (handle_thunks st (Tty.Named ({ Tty.package = root.T.Package.name; name }, [])) (h, kind))
      (* Default: only a handle type without parameters gets thunks in a library; any other
         declaration gets none. *)
      | _ -> ())
    root.T.Package.decls

(* The thunks a stamped dependency's glue holds, which a consumer writes again
   to compare with the glue the dependency's release was built from
   (docs/design/ffi.md ffi-F13): a thunk for every foreign verb of [pkg] that is
   not generic and the free and set thunks of each of its foreign handle
   types, as its own library build lowers them ([library_roots]), whichever
   of them the program's calls reach. *)
let roots_of_glue st (pkg : T.Package.t) =
  List.iter
    (fun (d : T.Decl.t) ->
      match d.T.Decl.node with
      | T.Decl.Verb { signature; body = T.Decl.Foreign _ } when signature.S.generics = [] -> (
          match verb_of st d.T.Decl.id [] with Some v -> ignore (symbol st v) | None -> ())
      | T.Decl.Type { name; params = []; definition = T.Decl.Handle (h, kind); _ } ->
          ignore (handle_thunks st (Tty.Named ({ Tty.package = pkg.T.Package.name; name }, [])) (h, kind))
      | _ -> ())
    pkg.T.Package.decls

(* Every call the program spawns, and every worker pool it makes: a spawn or
   a pool anywhere in any package of the build, a stamped dependency's
   included, since its objects are built from the source checked here
   (docs/design/separate-compilation.md sep-C2). A spawn whose value is read
   where it is written runs at once, but counts too. *)
let spawned (p : T.Program.t) =
  let found = ref [] in
  let call (e : T.Expr.t) =
    (* Default: only a spawn wraps the call it runs; any other expression is the call itself. *)
    found := (match e.T.Expr.node with T.Expr.Spawn inner -> inner | _ -> e) :: !found
  in
  (* A worker pool runs its work on the pool's threads (concurrency.md
     §6), so a program that makes one runs on more than one thread; its
     constructor counts, as its owner is no subject a spawned call writes
     back. *)
  let pooled (e : T.Expr.t) =
    match e.T.Expr.node with
    | T.Expr.Construct { ctor = { owner = S.Intrinsic { Tst.Intrinsic.lowering = Tst.Intrinsic.Construct Tst.Intrinsic.New_pool; _ }; _ }; _ } -> found := e :: !found
    (* Default: only a worker pool's constructor runs work on other threads; any other expression
       runs none. *)
    | _ -> ()
  in
  let rec block (b : T.Block.t) = List.iter stat b.T.Block.stats
  and stat (s : T.Stat.t) =
    (* Default: only a spawn statement spawns; the expressions in any other statement are checked
       below. *)
    (match s.T.Stat.node with T.Stat.Spawn e -> call e | _ -> ());
    List.iter expr (Tst.Traverse.stat_exprs s)
  and expr (e : T.Expr.t) =
    (* Default: only a spawn expression spawns; any other expression is checked for a worker pool.
       *)
    (match e.T.Expr.node with T.Expr.Spawn inner -> call inner | _ -> pooled e);
    List.iter
      (function
        | Tst.Traverse.Same x -> expr x
        | Tst.Traverse.Arm b | Tst.Traverse.Handler b | Tst.Traverse.Block b | Tst.Traverse.Lambda b ->
            block b)
      (Tst.Traverse.parts e)
  in
  List.iter (Tst.Bodies.walk ~block ~value:expr) (Tst.Bodies.all p);
  !found

(* The C-held types whose objects an export of [p] may write while another
   reads them (concurrency.md §4.7): some export borrows the type
   read-only, as a `T` parameter or a `this T` subject, and some has it as
   a `this T mut` subject. *)
let c_held_shared st (p : T.Program.t) =
  let decls = Hashtbl.create 16 in
  List.iter
    (fun (pkg : T.Package.t) -> List.iter (fun (d : T.Decl.t) -> Hashtbl.replace decls d.T.Decl.id d) pkg.T.Package.decls)
    p.T.Program.packages;
  let verbs =
    List.filter_map
      (fun (e : T.Export.t) ->
        match Hashtbl.find_opt decls e.T.Export.decl with
        | Some { T.Decl.node = T.Decl.Constant { ty = Tty.Verb fv; _ }; _ } -> Some fv
        (* Default: only an exported constant of a verb type is a function; any other declaration is
           not. *)
        | _ -> None)
      p.T.Program.exports
  in
  let held t = if Lower_foreign.c_held st t then [ Tty.strip_mode t ] else [] in
  let read =
    List.concat_map
      (fun (fv : Tty.verb) ->
        (match fv.Tty.this_ with Some t when not fv.Tty.is_mut -> held t | _ -> [])
        @ List.concat_map (fun t -> if Tty.is_roaming t then [] else held t) fv.Tty.params)
      verbs
  in
  let written =
    List.concat_map (fun (fv : Tty.verb) -> match fv.Tty.this_ with Some t when fv.Tty.is_mut -> held t | _ -> []) verbs
  in
  List.fold_left
    (fun acc t -> if List.exists (Tty.same t) read && not (List.exists (Tty.same t) acc) then acc @ [ t ] else acc)
    [] written

(* The places a write-back of a shared C-held object replaces: the whole of
   each reference type it holds inline, itself included, whose value
   members a read reaches through that type's owner. *)
let c_held_written st shared =
  List.concat_map
    (fun t ->
      List.filter_map
        (fun u -> if Types.is_reference st.types u then Some { of_type = u; place = Some (owner_type st u, []) } else None)
        (held_types st t))
    shared

(* The places spawned calls may write back into (concurrency.md §4.4): each
   `mut` call's subject reached through an owner, which the call works on a
   copy of and writes back when it returns (Lower_spawn). A subject whose
   type, or whose owner's type, names a type parameter is in a generic verb's
   body, which is lowered only as its instances, so the instances are walked
   too. *)
let written_back st calls =
  let subject (e : T.Expr.t) =
    match e.T.Expr.node with
    | T.Expr.Call { callee = { owner = S.Declared id; instance; _ } as r; args; _ } -> (
        match verb_of st id instance with
        | Some v when v.signature.S.is_mut -> (
            match passed r args with T.Arg.Value s :: _ -> Some s | _ -> None)
        | Some _ -> None
        | None -> ( match args with T.Arg.Value s :: _ -> Some s | _ -> None))
    | T.Expr.Call_value { callee; args = T.Arg.Value s :: _; _ } -> (
        match Tty.strip_mode callee.T.Expr.ty with
        | Tty.Verb fv when not (fv.Tty.is_mut && Option.is_some fv.Tty.this_) -> None
        (* Default: only a verb that writes its subject writes it back; any other callee type writes
           nothing back. *)
        | _ -> Some s)
    (* Default: only a call and a call through a value write a subject back; any other expression
       writes none. *)
    | _ -> None
  in
  List.filter_map
    (fun e ->
      match subject e with
      | Some s ->
          let w = written_into st s in
          let generic = function Some (o, _) -> Tty.free_params o <> [] | None -> false in
          if Tty.free_params w.of_type = [] && (not (generic w.place)) && through_owner st s
             && not (Types.is_reference st.types w.of_type)
          then Some w
          else None
      | None -> None)
    calls

(* A program lowers from its root package's `main`; a [library] from every
   function its own packages declare, into an object with no entry; and a
   [plugin], a dynamic library, from its exported lambdas, also with no
   entry (packages.md §8.1). Every build but a library's also lowers from
   the exported lambdas it gives C symbols.

   A package given a stamp is already named with it: its identity is its
   stamped name (docs/design/separate-compilation.md sep-C6, sep-C10), which can be
   recognized by its `%`, since no package name contains one. The packages
   that share the first package's stamp, or are unstamped like it, are the
   project being compiled: its library packages, all of which a library's
   object holds (dependencies.md §3.1). A package with any other stamp is a
   dependency, which arrives as objects of its own, and an unstamped
   dependency of a stamped package is compiled into that package's module
   (sep-C6). A library's own packages without a stamp are named with the `!`
   placeholder, and packages with a stamp are named with their stamp, as a
   dependency compiled from source is. *)
(* low-L16's constants, in the order they are made: the packages a package
   depends on first, and within a package in the order declared. A constant
   that is a lambda is a function, which needs no making. *)
let constants_in_order (p : T.Program.t) =
  let constant (d : T.Decl.t) =
    match d.T.Decl.node with
    | T.Decl.Constant { value = { T.Expr.node = T.Expr.Lambda _; _ }; _ } -> None
    (* Default: a constant other than a lambda has a value to make in order. *)
    | T.Decl.Constant _ -> Some d.T.Decl.id
    (* Default: only a constant has a value to make; any other declaration has none. *)
    | _ -> None
  in
  List.concat_map
    (fun (pkg : T.Package.t) -> List.filter_map constant pkg.T.Package.decls)
    (List.rev p.T.Program.packages)

(* The calls of the build's start-up functions (spec ffi.md §5.1), made
   once before the first entry point runs. The instances of a parameterized
   package share its C globals, so each global's function is called once,
   however many instances' capabilities the entry points receive. *)
let startups st (p : T.Program.t) =
  let add calls (s : T.Startup.t) =
    let call = startup_call st ~package:s.T.Startup.package ~symbol:s.T.Startup.symbol ~init:s.T.Startup.init in
    if List.mem call calls then calls else call :: calls
  in
  List.rev (List.fold_left add [] p.T.Program.startups)

(* A dynamic library's start-up function, which its runtime calls once as
   the library is loaded, once the constants' region exists and before any
   exported lambda runs (runtime/main.c); a constant is made at its first
   read, not there:
   the calls of [startups], once per loaded file (spec packages.md §8.1). *)
let capabilities_start st p =
  {
    Func.symbol = Runtime.capabilities_start;
    linkage = Linkage.Exported;
    params = [];
    places = [];
    ret = Nodes.Ty.Void;
    body = startups st p;
    values = [];
  }

(* The entry the runtime calls, `zane.start`: [makes], the start-up
   functions' calls and the constants, then a call to
   [entry], `main`'s symbol among [funcs], whose result the entry drops. When
   `main` declares its abort type, `@primitives$String`, the call is
   switched on how it ended: an abort hands its message to the runtime,
   which reports it and ends the program with status 1 (packages.md §6.3). *)
let start_function st main span entry makes (funcs : Func.t list) =
  let ret =
    match List.find_opt (fun (f : Func.t) -> f.Func.symbol = entry) funcs with
    | Some f -> f.Func.ret
    | None -> Diagnostic.bug "lowering: `main` was not lowered"
  in
  let call = { Expr.node = Expr.Call { fn = entry; args = [] }; ty = ret } in
  let t = main.signature.S.ret in
  let drop result =
    if held st span t then begin
      let scope = { arena = None; settles = []; wants = [] } in
      close st scope [ bind st scope span t (fresh st) result ]
    end
    else [ Stat.Eval result ]
  in
  let dropped =
    let o = outcome st span main in
    match o.aborts with
    | None -> drop call
    | Some message ->
        let id = fresh st and text = fresh st in
        let source = { Expr.node = Expr.Local id; ty = ret } in
        let payload index ty = { Expr.node = Expr.Payload { value = source; index }; ty } in
        let finished = if o.ok = Nodes.Ty.Void then [] else drop (payload done_ o.ok) in
        let report =
          [
            Stat.Let { id = text; value = payload aborted message };
            Stat.Eval
              {
                Expr.node = Expr.Runtime { fn = Runtime.Main_aborted; args = [ ptr (Expr.Address text) ] };
                ty = Nodes.Ty.Void;
              };
          ]
        in
        [ Stat.Let { id; value = call }; Stat.Switch { value = source; cases = [ (done_, finished); (aborted, report) ] } ]
  in
  {
    Func.symbol = "zane.start";
    linkage = Linkage.Local;
    params = [];
    places = [];
    ret = Nodes.Ty.Void;
    body = makes @ dropped;
    values = [];
  }

(* The state that lowering [p] starts from: every declaration and instance
   known, and the places spawned calls write back into, which for a library
   come from the program it is built for, [program_write_backs], when there
   is one. Also which packages this object holds and which have objects of
   their own: a dependency's, and with [alone] every package of the project
   but the first (docs/design/separate-compilation.md sep-C3). *)
let prepare ?(plugin = false) ?(alone = false) ~library ~import_bodies ~fixed_region ~program_write_backs (p : T.Program.t) =
  let stamp_of = Tst.Assembly.stamp_of in
  let root = match p.T.Program.packages with r :: _ -> stamp_of r.T.Package.name | [] -> "" in
  let project p = String.equal (stamp_of p) root in
  let own =
    match p.T.Program.packages with
    | first :: _ when alone -> fun p -> String.equal (Tst.Assembly.home_of p) first.T.Package.name
    | _ -> project
  in
  let elsewhere p = (not (own p)) && (stamp_of p <> "" || (alone && project p)) in
  let exports p = library && own p && not (is_instance p) in
  let stamp p = if library && project p && root = "" then "!" else "" in
  let stamped p = elsewhere p && not (is_instance p) in
  let merges p = library || elsewhere p in
  (* A program none of whose code spawns or makes a worker pool runs on one
     thread, so nothing writes back while the program reads (lowering.md
     §9). A library's code may run in a program that spawns. *)
  let calls = spawned p in
  (* A host may call a build's exports from several threads at once
     (concurrency.md §4.7): a dynamic library's host, or a test package's C
     playing one. *)
  let exclusive = (not library) && (not plugin) && calls = [] && p.T.Program.exports = [] in
  let st = create ~region:fixed_region ~import_bodies ~library ~exclusive ~exports ~stamp ~stamped ~merges in
  st.places <- Some (Tst.States.of_program p);
  st.types <- p.T.Program.types;
  st.computes <- p.T.Program.comptime;
  (match p.T.Program.packages with r :: _ -> st.package <- st.stamp r.T.Package.name ^ r.T.Package.name | [] -> ());
  let add ?(provenance = Tst.Provenance.Plain) decl instance signature params body =
    let key = key decl instance in
    Hashtbl.replace st.verbs key { decl; key; instance; signature; params; body; literals = []; provenance };
    name_lambdas st (Symbol.verb ~stamp:st.stamp signature instance) (Tst.Bodies.Block body)
  in
  (* A subscript's function returns the place its body names
     (functions.md §2.9). *)
  let returning (place : T.Expr.t) =
    { T.Block.binder = None; stats = [ { T.Stat.node = T.Stat.Return place; span = place.T.Expr.span } ]; span = place.T.Expr.span }
  in
  (* An instance's signature still names its type parameters; its body
     already has its type arguments. *)
  (* A generic foreign verb's C function, by its declaration: each of its
     instances calls it (ffi.md §3.1). *)
  let generic_foreign = Hashtbl.create 8 in
  let instance (i : T.Instance.t) body =
    let sub = Tty.subst (List.map (fun ((p : Tty.param), a) -> (p.id, a)) i.T.Instance.args) in
    let signature = i.T.Instance.signature in
    let signature = { signature with S.ret = sub signature.S.ret; abort = Option.map sub signature.S.abort } in
    Option.iter
      (fun f ->
        let f = Lower_foreign.at_instance st ~mut:signature.S.is_mut f i.T.Instance.params in
        Hashtbl.replace st.foreign_verbs (key i.T.Instance.decl i.T.Instance.args) f)
      (Hashtbl.find_opt generic_foreign i.T.Instance.decl);
    add ~provenance:i.T.Instance.provenance i.T.Instance.decl i.T.Instance.args signature i.T.Instance.params body
  in
  (* Each body of a declaration (Tst.Bodies), in the order declared. *)
  let body (pkg : T.Package.t) (b : Tst.Bodies.t) =
    let decl = b.Tst.Bodies.decl in
    match b.Tst.Bodies.form with
    | Tst.Bodies.Enum_map { enum; property; entries; _ } ->
        Hashtbl.replace st.maps decl (enum, entries);
        name_lambdas st (Symbol.ty ~stamp:st.stamp enum ^ "." ^ property) (Tst.Bodies.Entries entries)
    | Tst.Bodies.Constant { name; value; ty; export = _ } -> (
        let package = pkg.T.Package.name in
        let owner = Symbol.package st.stamp package ^ "$" ^ name in
        Hashtbl.replace st.constants decl { symbol = owner; package = pkg.T.Package.name; ty; value };
        match value.T.Expr.node with
        | T.Expr.Lambda { body; _ } ->
            if st.stamped package then Hashtbl.replace st.imported ("lambda " ^ owner) ();
            if is_instance package && st.merges package then Hashtbl.replace st.merged ("lambda " ^ owner) ();
            st.lambdas <- (body, owner) :: st.lambdas;
            name_lambdas st owner (Tst.Bodies.Block body)
        (* Default: a constant other than a lambda names the lambdas in its value. *)
        | _ -> name_lambdas st owner (Tst.Bodies.Value value))
    | Tst.Bodies.Verb { signature; params; body } -> add decl [] signature params body
    | Tst.Bodies.Subscript { signature; params; place } -> add decl [] signature params (returning place)
    | Tst.Bodies.Default _ ->
        Diagnostic.bug "lowering: a declaration's body is an instance's or a default"
  in
  (* Lowering also reads two declarations that hold no body: a handle type,
     whose handle_kind it records, and a foreign verb, whose function calls
     into C. So lowering goes over the declarations in order and takes each
     declaration's body from Bodies.of_decl, instead of walking
     Bodies.all. *)
  List.iter
    (fun (pkg : T.Package.t) ->
      List.iter
        (fun (d : T.Decl.t) ->
          match Tst.Bodies.of_decl d with
          | Some b -> body pkg b
          | None -> (
              match d.T.Decl.node with
              | T.Decl.Type { definition = T.Decl.Handle (_, kind); name; _ } ->
                  Hashtbl.replace st.handle_kinds { Tty.package = pkg.T.Package.name; name } kind
              (* A foreign verb's function takes the parameters its signature
                 names, and calls into C (Lower_foreign). *)
              | T.Decl.Verb { signature; body = T.Decl.Foreign f } when signature.S.generics <> [] ->
                  Hashtbl.replace generic_foreign d.T.Decl.id f
              | T.Decl.Verb { signature; body = T.Decl.Foreign f } ->
                  let span = d.T.Decl.span in
                  let params =
                    List.mapi
                      (fun index (p : S.param) ->
                        {
                          T.Parameter.param = p;
                          index;
                          local = { T.Local.id = -(index + 1); name = p.S.name; ty = p.S.ty; span };
                          subject = Tst.Call.is_subject signature index;
                        })
                      signature.S.params
                  in
                  Hashtbl.replace st.foreign_verbs (key d.T.Decl.id []) f;
                  add d.T.Decl.id [] signature params { T.Block.binder = None; stats = []; span }
              | _ -> ()))
        pkg.T.Package.decls)
    p.T.Program.packages;
  List.iter
    (fun (d : T.Defaults.t) ->
      Hashtbl.replace st.defaults (key d.T.Defaults.decl d.T.Defaults.args) d.T.Defaults.values)
    p.T.Program.defaults;
  (* A default is lowered where a call
     leaves its entry out (Lower_data), so its lambdas and `comptime` calls
     are named after its constructor's instance and its slot. *)
  List.iter
    (fun (b : Tst.Bodies.t) ->
      match (b.Tst.Bodies.form, b.Tst.Bodies.instance) with
      | Tst.Bodies.Verb { body; _ }, Some i -> instance i body
      | Tst.Bodies.Subscript { place; _ }, Some i -> instance i (returning place)
      | Tst.Bodies.Default { args; slot; value; _ }, _ -> (
          match Hashtbl.find_opt st.verbs (key b.Tst.Bodies.decl args) with
          | Some v ->
              let owner = Symbol.verb ~stamp:st.stamp v.signature v.instance in
              name_lambdas st (Printf.sprintf "%s$default%d" owner slot) (Tst.Bodies.Value value)
          | None -> ())
      (* A declaration's body was added above, in the order declared. *)
      | ( ( Tst.Bodies.Verb _ | Tst.Bodies.Subscript _ | Tst.Bodies.Constant _
          | Tst.Bodies.Enum_map _ ),
          _ ) ->
          ())
    (Tst.Bodies.all p);
  if not library then begin
    let shared = c_held_shared st p in
    st.c_held_shared <- Some shared;
    st.written_back <- Some (written_back st calls @ c_held_written st shared)
  end
  else (
    match program_write_backs with
    | Some ws ->
        (* The program's write-back places are already known: those of its
           spawns, in every package of its build, this library's
           included. *)
        st.written_back <- Some (written_back st calls);
        st.program_written <- ws
    | None -> ());
  (st, own, stamped)

(* The file of the places the program [p] writes back into (Write_backs),
   for building a library's object for this program alone. *)
let write_backs (p : T.Program.t) =
  try
    let st, _, _ =
      prepare ~library:false ~import_bodies:false ~fixed_region:Runtime.default_fixed_region
        ~program_write_backs:None p
    in
    Ok (Write_backs.to_text st (Option.value st.written_back ~default:[]))
  with
  | Refused d -> Error d
  (* A refusal outside every verb's body, as a type's layout, is reported in
     place. *)
  | Refusal (span, message) -> Error (render Tst.Provenance.Plain span message)

let program ?(library = false) ?(plugin = false) ?(alone = false) ?(import_bodies = false) ?(foreign_roots = false) ?(fixed_region = Runtime.default_fixed_region)
    ?program_write_backs (p : T.Program.t) =
  let st, own, stamped = prepare ~plugin ~alone ~library ~import_bodies ~fixed_region ~program_write_backs p in
  try
    (* The root package is the first (docs/design/semantics.md §2), and its `main`
       is where the program starts (packages.md §6.2). *)
    let root =
      match p.T.Program.packages with
      | r :: _ -> r
      | [] -> Diagnostic.bug "lowering: assembly gave it no packages"
    in
    (* In the order that calls first reach the functions, the roots first. *)
    let rec drain acc =
      match Queue.take_opt st.pending with
      | Some v -> drain (func st v :: acc)
      | None -> (
          match Queue.take_opt st.made with
          | Some decl -> drain (made st decl :: acc)
          | None -> List.rev acc)
    in
    (* The exported lambdas the build gives C symbols, each lifted, which
       roots it, and its C entry made (Lower_lambda): a host calls it,
       whether or not the root's code does. *)
    let exports =
      List.map
        (fun (e : T.Export.t) ->
          let lambda =
            List.find_map
              (fun (pkg : T.Package.t) ->
                List.find_map
                  (fun (d : T.Decl.t) ->
                    match d.T.Decl.node with
                    | T.Decl.Constant { value = { T.Expr.node = T.Expr.Lambda l; ty; span }; _ } when d.T.Decl.id = e.T.Export.decl ->
                        Some (Lower_lambda.lambda ~export:true st span ty l)
                    (* Default: only an exported lambda constant becomes an exported function; any
                       other declaration does not. *)
                    | _ -> None)
                  pkg.T.Package.decls)
              p.T.Program.packages
          in
          match lambda with
          | Some s -> (s, e.T.Export.symbol)
          | None -> Diagnostic.bug ("lowering: the exported lambda `" ^ e.T.Export.symbol ^ "` is no lambda constant"))
        (if library then [] else p.T.Program.exports)
    in
    let finish ?(start = fun _ -> []) entry =
      let funcs = drain [] in
      let funcs = start funcs @ funcs @ List.rev st.spawned in
      let layouts = List.rev_map (fun n -> (n, Hashtbl.find st.layouts n)) st.named in
      let funcs, context, callbacks = Callbacks.add st.package (List.rev st.callbacks) funcs in
      Ok
        (Regions.run ~wants:st.wants
           {
             Program.funcs;
             comptime =
               List.filter_map
                 (fun (f : Func.t) ->
                   Option.map (fun span -> (f.Func.symbol, span)) (Hashtbl.find_opt st.comptime f.Func.symbol))
                 funcs;
             entry;
             layouts;
             globals = List.rev st.globals @ context;
             foreign = List.rev st.thunks;
             callbacks;
             exclusive = st.exclusive;
             exports;
             plugin;
             list_facts = List_pure.none;
             constants = List.rev st.makers;
           })
    in
    if foreign_roots then
      List.iter
        (fun (pkg : T.Package.t) -> if stamped pkg.T.Package.name then roots_of_glue st pkg)
        p.T.Program.packages;
    if library then begin
      (* A library makes no start-up calls, since the program or plugin it is
         linked into makes them, but a `comptime` call in an exported lambda
         still starts the capability it reads through, by the thunk
         [startups] records (spec ffi.md §5.1). *)
      ignore (startups st p);
      List.iter
        (fun (pkg : T.Package.t) -> if own pkg.T.Package.name then library_roots st pkg)
        p.T.Program.packages;
      finish None
    end
    else if plugin then finish ~start:(fun _ -> [ capabilities_start st p ]) None
    else
      let main =
        List.find_map
          (fun (d : T.Decl.t) ->
            match d.T.Decl.node with
            | T.Decl.Verb { signature = { S.kind = S.Function; name = "main"; _ }; _ } ->
                verb_of st d.T.Decl.id []
            | _ -> None)
          root.T.Package.decls
      in
      match main with
      | None ->
          Diagnostic.bug
            (Printf.sprintf "lowering: the root package `%s` declares no `main`"
               root.T.Package.name)
      | Some main ->
          (* `main` ends by returning or, when it declares its abort type,
             by aborting, which the start function reports; it never exits
             (Tst.Exits). *)
          let span = main.body.T.Block.span in
          if (outcome st span main).exit_ then Diagnostic.bug ~span "lowering: `main` can exit";
          (* low-L16: every package constant is made before `main` runs, the
             packages a package depends on first, and within a package in
             the order declared. A constant that reads another constant
             makes that constant first. *)
          let constants = constants_in_order p in
          (* The runtime calls `void zane_main(void)` (runtime/zane.h), so
             the entry is always a function of that type: one that makes the
             constants, if there are any, and then calls `main`, discarding
             its result, or reporting its abort when it declares one
             ([start_function]). Calling `main` itself would give the runtime a
             function whose type depends on `main`'s result type. A result
             that is an owner or owns a block is held in the start
             function's own arena, as any such dropped result is, so a large
             result takes a frame of the program's range rather than the
             machine stack. *)
          let entry = symbol st main in
          (* Made before [finish] drains, so the functions they call are lowered. *)
          let makes = startups st p @ List.map (fun decl -> Stat.Eval (constant st decl)) constants in
          finish
            ~start:(fun funcs -> [ start_function st main span entry makes funcs ])
            (Some "zane.start")
  with
  | Refused d -> Error d
  (* A refusal outside every verb's body, as a type's layout, is reported in
     place. *)
  | Refusal (span, message) -> Error (render Tst.Provenance.Plain span message)
