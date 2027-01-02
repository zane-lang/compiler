(* Codegen's entry module (docs/design/lowering.md §1). *)

type tier = Tiers.tier = Plain | Tier0 | Tier1

(* The triple a build for a Windows host is for (Build.host_triple). *)
let windows_host_triple = Build.windows_host_triple

(* Lowering refuses each type that reaches the size limit (Cgt.Nodes.Ty.limit)
   where it is named. A frame is laid out here, from slots each below it, and
   one whose slots together reach it is refused as the build's error. *)

(* How many contexts [with_program] has made and not yet disposed, which
   the unit tests read. *)
let live = Atomic.make 0
let live_contexts () = Atomic.get live

(* The program, emitted into [m], whose context and lifetime are its
   caller's ([with_program]). Its entry is named `zane_main` whatever its symbol,
   since that is the name the runtime calls (low-L16). A function other objects
   link against keeps its symbol in theirs too, and one a stamped
   dependency's objects define is only declared, or has an
   [available_externally] body that LLVM can inline but never emits
   (docs/design/separate-compilation.md); the rest are local to this one.
   With [pack], every function but the entry is named with [packed] after
   its symbol, so an object built with packing links only against objects
   built with it too: one built without would call it with the other
   convention (docs/design/lowering.md §9). The module is for [triple] from the start, so each access is emitted
   with the alignment [data_layout] gives its type. *)
let packed = "~packed"

external set_prefix_data : Llvm.llvalue -> Llvm.llvalue -> unit = "zane_set_prefix_data"

let program ?(fixed_region = Cgt.Runtime.default_fixed_region)
    ?(spawned_fixed_region = Cgt.Runtime.default_spawned_fixed_region) ?(pack = false) ?(memos = []) ?(version = false) ?(tiered = false)
    ~triple ~data_layout m (p : Cgt.Nodes.Program.t) =
  let open Cgt.Nodes in
  let open Emit in
  let ctx = Llvm.module_context m in
  Llvm.set_target_triple triple m;
  Llvm.set_data_layout data_layout m;
  let env =
    {
      ctx;
      m;
      ptr = Llvm.pointer_type ctx;
      i64 = Llvm.i64_type ctx;
      funcs = Hashtbl.create 32;
      abis = Hashtbl.create 32;
      entries = Hashtbl.create 8;
      registers = Call_pieces.registers triple;
      pack;
      passings = Hashtbl.create 32;
      results = Call_pieces.results triple;
      returnings = Hashtbl.create 32;
      globals = Hashtbl.create 8;
      walks = None;
      handle_tag = fst (tags ctx);
      value_tag = snd (tags ctx);
      version;
      list_facts = p.Program.list_facts;
    }
  in
  env.walks <-
    Some
      (Walks.create
         { Walks.ctx; m; ptr = env.ptr; i64 = env.i64; runtime = runtime env }
         p.Program.layouts);
  List.iter
    (fun (g : Global.t) ->
      let v =
        match g.Global.linkage with
        | Cgt.Nodes.Linkage.Imported -> Llvm.declare_global (stored env g.Global.ty) g.Global.symbol m
        | _ -> Llvm.define_global g.Global.symbol (Llvm.const_null (stored env g.Global.ty)) m
      in
      if g.Global.per_thread then Llvm.set_thread_local true v;
      if g.Global.per_thread && g.Global.linkage = Cgt.Nodes.Linkage.Imported then
        Walks.runtime_thread_variable v;
      (match g.Global.linkage with
      | Cgt.Nodes.Linkage.Local -> Llvm.set_linkage Llvm.Linkage.Internal v
      | Cgt.Nodes.Linkage.Shared -> Llvm.set_linkage Llvm.Linkage.Link_once_odr v
      | Cgt.Nodes.Linkage.Exported | Cgt.Nodes.Linkage.Imported -> ()
      | Cgt.Nodes.Linkage.Available -> Diagnostic.bug "an optimization-only global");
      Hashtbl.replace env.globals g.Global.symbol v)
    p.Program.globals;
  List.iter
    (fun (f : Foreign.t) ->
      Hashtbl.replace env.entries f.Foreign.thunk (List.map (fun c -> c = Foreign.Function) f.Foreign.params))
    p.Program.foreign;
  (* A lambda's adapter is named as the glue's C entry declares it
     (docs/design/ffi.md ffi-F11). Only that entry calls it, which an
     unoptimized build emits as an object of its own, so a shared one is
     kept where nothing in this module calls it. *)
  let adapters =
    List.filter_map
      (fun (c : Callback.t) -> if c.Callback.here then Some (Callback.adapter_of c) else None)
      p.Program.callbacks
  in
  List.iter
    (fun (f : Func.t) ->
      let a = abi env (List.map snd f.Func.params) f.Func.ret in
      let fty = abi_type env a in
      let entry = Some f.Func.symbol = p.Program.entry in
      let name =
        if entry then "zane_main"
        else if List.mem f.Func.symbol adapters then Walks.foreign_name m f.Func.symbol
        else if pack && f.Func.symbol <> Cgt.Runtime.capabilities_start then f.Func.symbol ^ packed
        else f.Func.symbol
      in
      let fn =
        match f.Func.linkage with
        | Cgt.Nodes.Linkage.Imported -> Llvm.declare_function name fty m
        | _ -> Llvm.define_function name fty m
      in
      (match f.Func.linkage with
      | _ when entry -> ()
      | Cgt.Nodes.Linkage.Local -> Llvm.set_linkage Llvm.Linkage.Internal fn
      | Cgt.Nodes.Linkage.Exported | Cgt.Nodes.Linkage.Imported -> ()
      | Cgt.Nodes.Linkage.Available -> Llvm.set_linkage Llvm.Linkage.Available_externally fn
      | Cgt.Nodes.Linkage.Shared when List.mem f.Func.symbol adapters -> Llvm.set_linkage Llvm.Linkage.Weak_odr fn
      | Cgt.Nodes.Linkage.Shared -> Llvm.set_linkage Llvm.Linkage.Link_once_odr fn);
      declare_abi env fn a;
      declare_places env fn f a;
      Hashtbl.replace env.abis f.Func.symbol a;
      Hashtbl.replace env.funcs f.Func.symbol (fn, fty))
    (p.Program.funcs @ List.map (fun (m : Cgt.Memo.t) -> m.Cgt.Memo.func) memos);
  (* A lambda C can call is its Zane function, whose value a Zane call
     calls directly; the 32 bits before its code hold the offset from it of
     a constant of this object holding its C entry's address, which a call
     into C reads (docs/design/ffi.md ffi-F11). An offset needs no relocation of
     the code where the program is position-independent, and one to a
     variable this object defines can be written for every object format,
     x86-64 Mach-O's included, where the entry is another object's. *)
  List.iter
    (fun (c : Callback.t) ->
      (* An export record's entry is reached by its export's name only. *)
      if c.Callback.here && not c.Callback.export then
        let fn, _ = Hashtbl.find env.funcs c.Callback.symbol in
        let entry = Walks.thunk ctx m c.Callback.entry in
        if Build.wasm triple then Callback_entries.list m ~value:fn ~entry
        else
          let held = Llvm.define_global (c.Callback.entry ^ ".address") entry m in
          Llvm.set_linkage Llvm.Linkage.Internal held;
          Llvm.set_global_constant true held;
          let at v = Llvm.const_ptrtoint v env.i64 in
          set_prefix_data fn (Llvm.const_trunc (Llvm.const_sub (at held) (at fn)) (Llvm.i32_type ctx)))
    p.Program.callbacks;
  count_call_sites ~tiered p.Program.funcs;
  List.iter
    (fun (f : Func.t) -> if f.Func.linkage <> Cgt.Nodes.Linkage.Imported then func env f)
    p.Program.funcs;
  List.iter (Memos.memo env) memos;
  (* The module with the program's entry, or a dynamic library's, also
     defines how large each context's range is, which the runtime reads
     when it makes one. *)
  if Option.is_some p.Program.entry || p.Program.plugin then
    List.iter
      (fun (name, size) ->
        let g = Llvm.define_global name (Llvm.const_int env.i64 size) m in
        Llvm.set_global_constant true g)
      [ ("zane_fixed_region", fixed_region); ("zane_spawned_fixed_region", spawned_fixed_region) ];
  Walks.finish (walks env);
  Alignment.mark m;
  match Llvm_analysis.verify_module m with
  | Some problem -> Diagnostic.bug ("codegen built an invalid module: " ^ problem)
  | None -> ()

(* The program's module lives only while [f] runs: its context and the
   module are disposed however [f] or the emit ends, since LLVM's bindings
   free neither on their own. *)
let with_module ?target ?pack ?memos ?version ?tiered ?fixed_region ?spawned_fixed_region ?(c = []) p f =
  Result.bind (Build.target_machine ?target ~optimize:false ()) (fun (triple, tm) ->
      let data_layout = Llvm_target.DataLayout.as_string (Llvm_target.TargetMachine.data_layout tm) in
      let ctx = Llvm.create_context () in
      Atomic.incr live;
      Fun.protect
        ~finally:(fun () ->
          Contexts.dispose ctx;
          Atomic.decr live)
        (fun () ->
          let m = Llvm.create_module ctx "zane" in
          Fun.protect
            ~finally:(fun () ->
              Build.detach m;
              Llvm.dispose_module m)
            (fun () ->
              match program ?fixed_region ?spawned_fixed_region ?pack ?memos ?version ?tiered ~triple ~data_layout m p with
              | () ->
                  Build.attach m c;
                  f m
              | exception Cgt.Nodes.Ty.Too_large ->
                  Error "a scope's frame takes 2^48 bytes or more, past the limit on any value's size")))

(* The program's module lives only while [f] runs: its context and the
   module are disposed however [f] or the emit ends, since LLVM's bindings
   free neither on their own. With [memoize], the functions [Cgt.Memo]
   picks are memoized, the same in every build, so a tiered build's two
   tiers emit the same module (docs/design/tiers.md tier-T3). With [version],
   each loop over elements the optimized passes can split is emitted twice
   for them to tell apart (Emit.versioned); a tiered build's two tiers
   both take it, and both pass [tiered] (Loop_copies.count_call_sites). *)
let with_program ?target ?pack ?(memoize = false) ?version ?tiered ?fixed_region ?spawned_fixed_region ?c p f =
  let p, memos = if memoize then Cgt.Memo.plan p else (p, []) in
  with_module ?target ?pack ~memos ?version ?tiered ?fixed_region ?spawned_fixed_region ?c p f

(* The packages' C as the program links it, for stage 5 to evaluate
   (docs/design/ffi.md ffi-F16): each package's module renamed and linked, and
   the retained modules of stamped dependencies beside them, in a context of
   their own that lives only while [f] runs. A package's objects and
   archives run their constructors in the program, and those may write the
   C globals [f] would read from their initializers, so when any package
   links code apart [f] is given no modules, and no call into C folds. *)
let with_c_modules ?target c f =
  Result.bind (Build.target_machine ?target ~optimize:false ()) (fun (triple, tm) ->
      let data_layout = Llvm_target.DataLayout.as_string (Llvm_target.TargetMachine.data_layout tm) in
      let ctx = Llvm.create_context () in
      Atomic.incr live;
      Fun.protect
        ~finally:(fun () ->
          Contexts.dispose ctx;
          Atomic.decr live)
        (fun () ->
          match Foreign_c.program_module ~library:false ctx ~triple ~data_layout c with
          | Error _ as e -> e
          | Ok (m, retained, apart) ->
              let modules = Option.to_list m @ retained in
              let whole = apart.Foreign_c.objects = [] && apart.Foreign_c.archives = [] in
              Fun.protect
                ~finally:(fun () -> List.iter Llvm.dispose_module modules)
                (fun () -> Ok (f (if whole then modules else [])))))

let ir m = Llvm.string_of_llmodule m

let target_cpu ?target () =
  Result.map
    (fun (_, tm) -> Llvm_target.TargetMachine.cpu tm)
    (Build.target_machine ?target ~optimize:true ())

let c_compiler = Build.cc
let system_headers = Wasm_link.headers

type c_module = Foreign_c.c_module = { key : string; bitcode : string; files : string list }
type c_archive = Foreign_c.archive = { digest : string; members : (string * string) list Lazy.t }
type c_library = Foreign_c.library = { name : string; framework : bool; row : string }

type c_package = Foreign_c.package = {
  prefix : string;
  sources : c_module list;
  glue : c_module list;
  thunks : string list;
  objects : (c_module * string) list;
  archives : c_archive list;
  defined : string list;
  libraries : c_library list;
  labels : string option;
  keeps_names : bool;
  shared_thunks : string list;
}

let global_prefix ?target () =
  Result.map
    (fun (_, tm) -> Walks.global_prefix (Llvm_target.DataLayout.as_string (Llvm_target.TargetMachine.data_layout tm)))
    (Build.target_machine ?target ~optimize:false ())

let executable ?target ?optimize ?tier ?link ?offered m output =
  Build.executable ?target ?optimize ?tier ?link ?offered m output
let shared_library ?target m output = Build.shared_library ?target m output
let dynamic_library ?target ?optimize ?link ?offered m output =
  Build.dynamic_library ?target ?optimize ?link ?offered m output
let object_file ?target ?optimize ?tier ?marker m output = Build.object_file ?target ?optimize ?tier ?marker m output
let prepare ?target ?optimize ?tier m = Result.map ignore (Build.prepare ?target ?optimize ?tier m)
let bundle_runtime ~target ~optimize dir = Build.bundle_runtime ~target ~optimize dir
