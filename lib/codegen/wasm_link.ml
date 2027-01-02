(* Builds for WebAssembly (docs/design/lowering.md §7). A release brings what
   such a build needs in its `share/wasm/`, and `ZANE_WASM` names such a
   directory for any other compiler:

   - `include/` and `lib/`: the headers and archives of a C library for
     64-bit WebAssembly, Emscripten's (dev/wasm/).
   - `bin/`: Binaryen's `wasm-opt` and the Bytecode Alliance's `wasm-tools`.

   `zanec` lays out every type for 8-byte pointers, so it makes a module with
   a 64-bit memory. The component model takes a 32-bit memory alone, so
   `wasm-opt` rewrites each address where the module reads or writes its
   memory, and a pointer stays 8 bytes wide inside the program. Then
   `wasm-tools` makes a component of the module. *)

let wasm = Callback_entries.wasm
let ( let* ) = Result.bind

(* The toolchain the compiler at [executable] was released in: the directory
   above the executable's, when it holds the release's `toolchain.coda`. *)
let release_root executable =
  let root = Filename.dirname (Filename.dirname executable) in
  if Sys.file_exists (Filename.concat root "toolchain.coda") then Some root else None

(* The directory of the files for WebAssembly, or why there is none. Its path
   is absolute, since a compilation database names its headers and an editor
   reads each entry from the package's directory. *)
let files () =
  let released root =
    let dir = Filename.concat (Filename.concat root "share") "wasm" in
    if Sys.file_exists dir then Some dir else None
  in
  match Switches.get Switches.wasm_files with
  | Some dir -> Ok (if Filename.is_relative dir then Filename.concat (Sys.getcwd ()) dir else dir)
  | None ->
      Option.to_result
        (Option.bind (release_root Sys.executable_name) released)
        ~none:
          "a build for WebAssembly needs a C library and tools for it, which a compiler release brings; for another \
           compiler, `ZANE_WASM` names their directory (docs/development.md, \"WebAssembly\")"

(* The directory of the C library's headers for [triple], when that is
   WebAssembly's: a build takes them from there, and no C compiler runs to find them. *)
let headers triple =
  if wasm triple then Result.map (fun dir -> Some (Filename.concat dir "include")) (files ()) else Ok None

(* The flags that compile C for WebAssembly as [flags] compile it for
   another target. Zig and clang both read this spelling of the target. A
   module has one thread and no address of its own, so the flags for threads
   and for position-independent code are left out. *)
let c_flags flags =
  let includes = match files () with Ok dir -> [ "-isystem"; Filename.concat dir "include" ] | Error _ -> [] in
  ("--target=wasm64-emscripten" :: includes) @ List.filter (fun f -> f <> "-pthread" && f <> "-fPIC") flags

(* [m]'s constants in a section `component-type:NAME`, each the encoded
   interface of a package (docs/design/ffi.md ffi-F21), moved out of the app's
   memory into a custom section of that name, where `wasm-tools` reads it. A
   host could call nothing of an app without one. *)
let place_interfaces m =
  let interface g = String.starts_with ~prefix:"component-type" (Llvm_extra.section g) in
  let interfaces = List.rev (Llvm.fold_left_globals (fun found g -> if interface g then g :: found else found) [] m) in
  if interfaces = [] then
    Error
      "a WebAssembly app needs an interface, and no package of this build gives one: a C constant in a section \
       `component-type:NAME` holds it (docs/design/ffi.md ffi-F21)"
  else begin
    (* LLVM keeps the constants through the lists of used globals. *)
    let others kept = Array.of_list (List.filter (fun v -> not (List.mem v interfaces)) (Array.to_list kept)) in
    List.iter (fun used -> Callback_entries.relist m used others) [ "llvm.used"; "llvm.compiler.used" ];
    let context = Llvm.module_context m in
    List.iter
      (fun g ->
        let text = Option.bind (Llvm.global_initializer g) Llvm.string_of_const in
        Option.iter
          (fun text ->
            let words = [| Llvm.mdstring context (Llvm_extra.section g); Llvm.mdstring context text |] in
            Llvm.add_named_metadata_operand m "wasm.custom_sections" (Llvm.mdnode context words))
          text;
        (* A list that named the constant may outlive its own global, unused.
           C that reads the constant keeps it in the memory too. *)
        let read = Llvm.fold_left_uses (fun read u -> read || Llvm.use_begin (Llvm.user u) <> None || not (Llvm.is_constant (Llvm.user u))) false g in
        if not read then begin
          Llvm.replace_all_uses_with g (Llvm.const_null (Llvm.type_of g));
          Llvm.delete_global g
        end)
      interfaces;
    Ok ()
  end

(* The machine stack of an app, which a call in C takes its variables from. *)
let stack_size = 1 lsl 20

(* What a module may use beyond the first WebAssembly, by `wasm-opt`'s names:
   what LLVM emits for Zane and C code, and the 64-bit memory that the
   lowering takes away. *)
let features =
  List.map (( ^ ) "--enable-")
    [ "memory64"; "bulk-memory"; "sign-ext"; "mutable-globals"; "nontrapping-float-to-int"; "multivalue"; "reference-types" ]

(* [name] from [files]' tools run with [args] in a build's directory [work]. *)
let run ~files ~work name args =
  let tool = Filename.concat (Filename.concat files "bin") (if Sys.win32 then name ^ ".exe" else name) in
  let errors = Filename.concat work (name ^ "-errors") in
  match Sys.command (Filename.quote_command ~stderr:errors tool args) with
  | 0 -> Ok ()
  | code ->
      prerr_string (Option.value ~default:"" (Cache.read errors));
      Error (Printf.sprintf "`%s` exited with %d" tool code)

(* The component [output] made of [inputs], a library's objects, archives and
   `-l` flags, in the build's directory [work]. [lld] runs the LLD in the
   compiler, and [libraries] are those that the `-l` flags name. An app's own
   interface is in its module already ([place_interfaces]), and the
   runtime's is added to it. *)
let component ~lld ~libraries ~work ~inputs ~output =
  let* files = files () in
  let at name = Filename.concat work name in
  let linked = at "linked.wasm" and lowered = at "lowered.wasm" and typed = at "typed.wasm" and interface = at "system.wit" in
  let* () =
    (* The debug information describes the 64-bit module, which nothing
       keeps. The functions' names stay for a host's stack traces. *)
    let command =
      [ "wasm-ld"; "-mwasm64"; "--no-entry"; "--gc-sections"; "--strip-debug"; "--stack-first"; "-z" ]
      @ [ Printf.sprintf "stack-size=%d" stack_size; "--export=_initialize"; "--export=cabi_realloc" ]
      @ inputs
      @ [ "-L" ^ Filename.concat files "lib"; "-lstandalonewasm-nocatch-memgrow"; "-lc"; "-ldlmalloc"; "-lcompiler_rt" ]
      @ [ "-o"; linked ]
    in
    Result.map_error
      (Link_errors.failed_link ~libraries ~underscored:false ~unexplained:"the built-in LLD could not link the module")
      (lld command)
  in
  let* () = run ~files ~work "wasm-opt" ([ linked ] @ features @ [ "--memory64-lowering"; "-O2"; "-g"; "-o"; lowered ]) in
  let* () =
    match Out_channel.with_open_bin interface (fun oc -> output_string oc Runtime_source.interface) with
    | () -> Ok ()
    | exception Sys_error message -> Error (Diagnostic.cannot_write "the runtime's interface" message)
  in
  let* () = run ~files ~work "wasm-tools" [ "component"; "embed"; interface; "--world"; "system"; lowered; "-o"; typed ] in
  run ~files ~work "wasm-tools" [ "component"; "new"; typed; "-o"; output ]
