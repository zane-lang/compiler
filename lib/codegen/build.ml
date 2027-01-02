(* A module to a binary: the target machine writes an object file, and the
   system's C compiler links it with the runtime (docs/design/lowering.md low-L2, low-L17). *)

external normalize_triple : string -> string = "zane_normalize_triple"

(* LLVM's own options, as its command line would give them; once per
   process, since LLVM reads them only once (llvm_stubs.c). *)
external llvm_options : string array -> unit = "zane_llvm_options"

(* The processor code is tuned for on *triple*, as clang tunes it: on x86-64
   the baseline `x86-64`, on `x86_64h` the Haswell processor that
   architecture names, and LLVM's own default elsewhere. Each allows only the
   instructions every processor of the architecture has, so a program runs
   anywhere its target does; tuning for LLVM's bare `generic` x86 instead
   leaves out choices clang makes, among them dividing by a 32-bit divide
   when both 64-bit operands fit, which makes trialdiv 1.4 times slower
   (#203). *)
let cpu triple =
  match String.split_on_char '-' triple with
  | "x86_64" :: _ | "amd64" :: _ -> "x86-64"
  | "x86_64h" :: _ -> "core-avx2"
  | _ -> ""

(* The features the target machine for [triple] adds to [cpu]'s: on AArch64
   the base architecture, `+v8a`, which clang names on every function it
   compiles for the architecture and LLVM's `generic` processor lacks. A
   package's C, compiled by clang for the program's processor, then needs
   no feature the program's functions do not have, so it is inlined into them
   (docs/design/ffi.md; clang_stubs.cpp's drop_default_processor checks
   against the same features). *)
let features triple =
  match String.split_on_char '-' triple with
  | ("aarch64" | "arm64") :: _ -> "+v8a"
  | _ -> ""

(* Whether [triple], whose data layout is [layout], is a target this
   compiler builds for (docs/design/platforms.md, "64-bit targets only").
   Lowering lays out every type, and the runtime its records, for 8-byte
   pointers with `i64` and `double` aligned to 8 bytes; a target that
   differs would get offsets that differ from the layout LLVM and the C
   compiler use. Byte order is not checked: nothing here depends on it,
   since every value is read at the width it was written, and the object
   rewriters read both byte orders. *)
let sixty_four_bit triple layout =
  let ctx = Llvm.global_context () in
  let align t = Llvm_target.DataLayout.abi_align t layout in
  let pointer = Llvm_target.DataLayout.pointer_size layout in
  let refused = Printf.sprintf "the target `%s` %s; this compiler builds for 64-bit targets only" triple in
  if pointer <> 8 then Error (refused (Printf.sprintf "has %d-byte pointers" pointer))
  else
    match
      List.find_opt
        (fun (_, t) -> align t <> 8)
        [ ("i64", Llvm.i64_type ctx); ("double", Llvm.double_type ctx) ]
    with
    | Some (name, t) -> Error (refused (Printf.sprintf "aligns `%s` to %d bytes" name (align t)))
    | None -> Ok ()

external use_init_array : Llvm_target.TargetMachine.t -> unit = "zane_use_init_array"

(* The triple a build for the host is for: on Windows MinGW's, the only
   Windows the runtime supports (docs/design/platforms.md), where LLVM's own
   default is MSVC's; LLVM's default elsewhere, as the triple a build naming
   the target spells it, so a host build finds the runtimes a release
   bundles for it ([spelled_as_target]). *)
let windows_host_triple = "x86_64-windows-gnu"

(* [default], a packaged LLVM's default triple, as a build naming the same
   machine spells it: conda-forge's vendor (`x86_64-conda-linux-gnu`) read
   as `unknown`, and its macOS (`arm64-apple-darwin20.0.0`) as
   `aarch64-macos`, whose objects name the oldest macOS that architecture
   runs, not the macOS the LLVM was built for. *)
let spelled_as_target default =
  match String.split_on_char '-' default with
  | arch :: "conda" :: rest -> String.concat "-" (arch :: "unknown" :: rest)
  | arch :: "apple" :: os :: _ when String.starts_with ~prefix:"darwin" os || String.starts_with ~prefix:"macos" os ->
      (if arch = "arm64" then "aarch64" else arch) ^ "-macos"
  | _ -> default

let host_triple () =
  if Sys.win32 then windows_host_triple else spelled_as_target (Llvm_target.Target.default_triple ())

(* The machine for *target*, an LLVM triple, or for the host when it is
   absent, putting an ELF object's constructors where the C library runs
   them (init_array_stubs.cpp). The triple is taken in LLVM's normal form,
   which reads a short spelling such as `x86_64-windows-gnu` as the
   Windows triple it is, where LLVM would otherwise take `windows` for the
   vendor and build for no operating system. An unknown triple, or one
   that is not 64-bit, is an error, not an exception. *)
let target_machine ?target ~optimize () =
  Llvm_all_backends.initialize ();
  let triple =
    match target with
    | Some target -> normalize_triple target
    | None -> normalize_triple (host_triple ())
  in
  let level = Llvm_target.CodeGenOptLevel.(if optimize then Default else None) in
  match Llvm_target.Target.by_triple triple with
  | target ->
      let tm =
        Llvm_target.TargetMachine.create ~triple ~cpu:(cpu triple) ~features:(features triple) ~level
          ~reloc_mode:Llvm_target.RelocMode.PIC target
      in
      use_init_array tm;
      Result.map (fun () -> (triple, tm)) (sixty_four_bit triple (Llvm_target.TargetMachine.data_layout tm))
  | exception Llvm_target.Error message ->
      Error (Printf.sprintf "cannot compile for the target `%s`: %s" triple message)

external set_own_comdat : Llvm.llmodule -> Llvm.llvalue -> string -> unit
  = "zane_set_own_comdat"

(* Whether [triple] is one of Apple's, whose objects are Mach-O. *)
let macho triple =
  let contains part =
    let n = String.length part in
    let rec at i = i <= String.length triple - n && (String.sub triple i n = part || at (i + 1)) in
    at 0
  in
  List.exists contains [ "-apple-"; "darwin"; "macos"; "-ios" ]

(* Whether [triple] is WebAssembly's ([Wasm_link]). *)
let wasm = Callback_entries.wasm

(* Every copy of a shared function, a generic instance or a lambda's
   adapter (docs/design/ffi.md ffi-F11), and of a shared variable, a package
   constant's, is kept to one by the linker
   (docs/design/separate-compilation.md sep-C4). An ELF or COFF linker does that
   for a definition in a COMDAT of its own; without one, a COFF linker
   refuses the second copy as a duplicate. Mach-O has no COMDATs, and its
   linker merges the copies by their weak definitions alone. *)
let shared_in_comdats triple m =
  let macho = macho triple in
  let own v =
    let shared = match Llvm.linkage v with Llvm.Linkage.Link_once_odr | Llvm.Linkage.Weak_odr -> true | _ -> false in
    if shared && not (Llvm.is_declaration v) then
      set_own_comdat m v (Llvm.value_name v)
  in
  if not macho then begin
    Llvm.iter_functions own m;
    Llvm.iter_globals own m
  end

(* A function whose locals take more than a page of machine stack touches
   each page in turn as it takes them, so a stack that runs out faults in
   the page that guards it, which the runtime reports, rather than past it
   in whatever lies below. Windows code does so already, through the
   `__chkstk` its C library supplies, and LLVM reads the attribute there as
   the name of a function to call in its place. *)
let probe_stack triple m =
  if not (wasm triple || List.mem "windows" (String.split_on_char '-' triple)) then begin
    let probe = Llvm.create_string_attr (Llvm.module_context m) "probe-stack" "inline-asm" in
    Llvm.iter_functions
      (fun f -> if not (Llvm.is_declaration f) then Llvm.add_function_attr f probe Llvm.AttrIndex.Function)
      m
  end

(* What a released toolchain brings its compiler (dev/release/): the C
   compiler, its `zig cc`, and the directory of the runtimes and links that
   `zig cc` made, which a build uses only with that `zig`. *)
type released = { zig_cc : string option; runtimes : string option }

(* The toolchain the compiler at [executable] was released in: one whose
   directory above the executable's holds the release's `toolchain.coda`, as
   `bin/zanec`, `bin/zanec.exe` and Linux's `lib/` loader that runs
   `libexec/zanec` all are. Its `zig cc` links unless [cc], the value of
   `ZANE_CC`, names another C compiler, and its runtimes are used only then
   and when [zig], the value of `ZIG`, names no other `zig`; a directory of
   runtimes the environment names is never a released compiler's. *)
let released ~executable ~cc ~zig =
  let own = cc = None in
  Option.map
    (fun root ->
      let zig_cc = Filename.concat (Filename.concat root "bin") (if Sys.win32 then "zig-cc.cmd" else "zig-cc") in
      {
        zig_cc = (if own then Some zig_cc else None);
        runtimes = (if own && zig = None then Some (Filename.concat (Filename.concat root "share") "runtime") else None);
      })
    (Wasm_link.release_root executable)

let release = lazy (released ~executable:Sys.executable_name ~cc:(Switches.get Switches.cc) ~zig:(Sys.getenv_opt "ZIG"))

(* The C compiler that links: `ZANE_CC` if set, else a released
   toolchain's `zig cc`, else `clang`. *)
let cc () =
  match (Switches.get Switches.cc, Lazy.force release) with
  | Some cc, _ -> cc
  | None, Some { zig_cc = Some cc; _ } -> cc
  | None, _ -> "clang"

(* The C compiler that compiles the runtime's bitcode, `ZANE_BITCODE_CC`
   when it is set and *cc* otherwise: a release's, whose own C compiler
   writes bitcode newer than this LLVM reads (docs/design/lowering.md §7). *)
let bitcode_cc () =
  match Switches.get Switches.bitcode_cc with None -> cc () | Some cc -> cc

(* The runtime as it is laid out in runtime/: its three headers beside the
   one translation unit that includes them. *)
let runtime_files =
  [
    ("zane.h", Runtime_source.header);
    ("zane_abi.h", Runtime_source.abi);
    ("zane_internal.h", Runtime_source.internal);
    ("zane.c", Runtime_source.text);
  ]

let write_runtime dir =
  List.iter
    (fun (name, text) ->
      Out_channel.with_open_bin (Filename.concat dir name) (fun oc -> output_string oc text))
    runtime_files

(* The runtime's files, each name and then its text, as the keys hash them. *)
let sources = List.concat_map (fun (name, text) -> [ name; text ]) runtime_files

(* The flags besides the target's that the runtime is compiled and the
   program linked with, optimizing or not; [library_level] gives a
   dynamic library's. `zig cc` without optimization turns on the
   undefined-behaviour sanitizer, so it is turned off for both: a link with
   it builds Zig's runtime for the sanitizer, about 12 s with an empty Zig
   cache, and a runtime compiled with it does not link without that. *)
let level ~optimize =
  [ (if optimize then "-O2" else "-O0"); "-pthread"; "-fno-sanitize=undefined" ]
  @ (if Cgt.Ref32.frames () then [ "-DZANE_FRAME_REFS" ] else [])
  @ (if Cgt.Ref32.chunk_boxes () then [ "-DZANE_CHUNK_BOXES" ]
     else if Cgt.Ref32.image_boxes () then [ "-DZANE_IMAGE_BOXES" ]
     else [])
  @ if Cgt.Ref32.bump () then [ "-DZANE_BUMP_REGIONS" ] else []

let as_library f =
  let was = !Cgt.Ref32.library in
  Cgt.Ref32.library := true;
  Fun.protect ~finally:(fun () -> Cgt.Ref32.library := was) f

let library_level ~optimize = as_library (fun () -> level ~optimize)

(* The C compiler links for the target as it was written: `zig cc` reads
   its own short triples, and not every normal form. *)
let target_flag = function Some target -> [ "--target=" ^ target ] | None -> []

(* The flags that compile the runtime for [target], whose triple is
   [triple], as [flags] ask for. *)
let c_flags ~triple target flags = if wasm triple then Wasm_link.c_flags flags else target_flag target @ flags

(* The name a runtime compiled by *cc*, which reports itself as [identity], with
   [flags] for [triple] is kept under: everything that changes the object is
   in it. The triple is the build's own, given or the host's, so a build that
   names no target still keys its runtime by the triple it links for. *)
let runtime_key ~cc ~identity ~triple flags =
  Digest.to_hex (Digest.string (String.concat "\000" ((cc :: identity :: triple :: flags) @ sources)))

(* Where the runtimes a build links come from, made beforehand: a released
   toolchain's own ([released]), or, for a compiler that is not one, the
   directory `ZANE_RUNTIME_OBJECTS` names, as for one run apart from the
   toolchain whose runtimes it links. *)
let bundled_dir () =
  match Lazy.force release with
  | Some { runtimes; _ } -> runtimes
  | None -> Switches.get Switches.runtime_objects

(* The name a runtime compiled with [level] for [triple] is bundled under.
   It names no C compiler, since a bundle is used only with the C compiler that
   compiled it, and the target only in LLVM's normal form, so spellings that
   normalize alike, and a build for the host that names none, link the same
   object. *)
let bundled_name ~triple level =
  Digest.to_hex (Digest.string (String.concat "\000" ((triple :: level) @ sources))) ^ ".o"

(* LLD, linked into the compiler (lld_stubs.cpp): the linker its first
   argument names run on the rest, and its exit code, whether it can run
   again in this process, and what it wrote. `ld64.lld` reads each path of
   the second argument as the text beside it, not as the file on disk. *)
external lld_link : string array -> (string * string) array -> int * bool * string = "zane_lld_link"

(* Whether LLD may run again in this process: it may not once it has
   recovered from a crash. *)
let lld_usable = ref true

(* The words of a command as a C compiler's `-###` prints it: clang puts
   each in double quotes with backslash escapes, `zig cc` separates them
   with spaces. *)
let words line =
  let b = Buffer.create 64 and found = ref [] and n = String.length line in
  let flush () =
    if Buffer.length b > 0 then begin
      found := Buffer.contents b :: !found;
      Buffer.clear b
    end
  in
  let rec plain i =
    if i >= n then flush ()
    else
      match line.[i] with
      | ' ' | '\t' | '\r' ->
          flush ();
          plain (i + 1)
      | '"' -> quoted (i + 1)
      | c ->
          Buffer.add_char b c;
          plain (i + 1)
  and quoted i =
    if i >= n then flush ()
    else
      match line.[i] with
      | '"' -> plain (i + 1)
      | '\\' when i + 1 < n ->
          Buffer.add_char b line.[i + 1];
          quoted (i + 2)
      | c ->
          Buffer.add_char b c;
          quoted (i + 1)
  in
  plain 0;
  List.rev !found

(* The LLD a C compiler's linker is, by the name it runs it by, or [None]
   for any other linker. *)
let lld_named program =
  let name = Filename.basename program in
  match if Filename.check_suffix name ".exe" then Filename.chop_suffix name ".exe" else name with
  | ("ld.lld" | "ld64.lld" | "lld-link") as name -> Some name
  | _ -> None

(* The architecture [triple] names, as ld64 spells it. *)
let darwin_arch triple =
  match String.split_on_char '-' triple with
  | "aarch64" :: _ | "arm64" :: _ -> "arm64"
  | arch :: _ -> arch
  | [] -> triple

(* The linker command a line of *cc*'s `-###` runs, as LLD in the compiler
   runs it: LLD's own, GCC's `collect2`, which takes the linker's arguments
   and runs the linker with them, as `ld.lld` without the LTO plugin GCC
   names, or `zig ld`, Zig's Mach-O linker, which takes ld64's, as
   `ld64.lld` for [triple]'s architecture with Zig's own `libSystem` stubs,
   which [system] finds; [None] for any other line. LTO's `-mllvm` options,
   `-MLLVM:` to `lld-link`, are left out: they would set options of the
   compiler's own LLVM, and nothing here is LTO. *)
let linker_line ~triple ~system line =
  let rec without_mllvm = function
    | "-mllvm" :: _ :: rest -> without_mllvm rest
    | arg :: rest when String.starts_with ~prefix:"-MLLVM:" arg -> without_mllvm rest
    | arg :: rest -> arg :: without_mllvm rest
    | [] -> []
  in
  let rec without_plugin = function
    | "-plugin" :: _ :: rest -> without_plugin rest
    | arg :: rest when String.starts_with ~prefix:"-plugin-opt=" arg -> without_plugin rest
    | arg :: rest -> arg :: without_plugin rest
    | [] -> []
  in
  let named program = Filename.remove_extension (Filename.basename program) in
  (* `zig cc` names no entry for a MinGW DLL, which `lld-link` then takes
     to be MSVC's; MinGW's is `DllMainCRTStartup`, as its own `ld` driver
     names it. *)
  let mingw_entry args =
    if
      List.mem "-lldmingw" args && List.mem "-DLL" args
      && not (List.exists (fun a -> String.starts_with ~prefix:"-ENTRY:" (String.uppercase_ascii a)) args)
    then args @ [ "-ENTRY:DllMainCRTStartup" ]
    else args
  in
  match words line with
  | program :: rest when Option.is_some (lld_named program) ->
      Option.map (fun name -> name :: mingw_entry (without_mllvm rest)) (lld_named program)
  | program :: rest when named program = "collect2" -> Some ("ld.lld" :: without_plugin rest)
  | program :: "ld" :: rest when named program = "zig" ->
      Option.map
        (fun system ->
          "ld64.lld" :: "-arch" :: darwin_arch triple
          :: List.map (fun w -> if w = "-lSystem" then system else w) rest)
        (system ())
  | _ -> None

(* The linker command *cc* runs for [args], as LLD in the compiler runs it
   ([linker_line]), or [None] when its linker is none of those; an error when
   *cc* prints no command. A C compiler whose own linker is another, such as
   clang with the system's `ld`, is asked again with `-fuse-ld=lld`: it then
   names its files for LLD. *)
let asked_link ~cc ~triple args dir =
  let file = Filename.concat dir "cc-link" in
  let ask args =
    let shown = List.nth args (List.length args - 1) in
    match Sys.command (Filename.quote_command cc ~stdout:file ~stderr:file args) with
    | 0 -> (
        match In_channel.with_open_bin file In_channel.input_all with
        | exception Sys_error _ -> Error (Printf.sprintf "its `%s` could not be read" shown)
        | text -> Ok (List.rev (String.split_on_char '\n' text)))
    | n -> Error (Printf.sprintf "its `%s` exited with %d" shown n)
  in
  (* The `libSystem` stubs under one of Zig's program directories. *)
  let stubs_in dir =
    let tbd =
      List.fold_left Filename.concat (String.trim dir) [ "lib"; "libc"; "darwin"; "libSystem.tbd" ]
    in
    if Sys.file_exists tbd then Some tbd else None
  in
  (* Zig's install directory, where its `libSystem` stubs are. The
     directories are listed as `PATH` lists them, by `;` on Windows, whose
     paths hold a drive's `:`. *)
  let programs_stubs line =
    match String.index_opt line '=' with
    | Some i when String.starts_with ~prefix:"programs:" line ->
        let dirs = String.sub line (i + 1) (String.length line - i - 1) in
        List.find_map stubs_in (String.split_on_char (if Sys.win32 then ';' else ':') dirs)
    | _ -> None
  in
  let system () =
    match ask [ "-print-search-dirs" ] with
    | Error _ -> None
    | Ok lines -> List.find_map programs_stubs lines
  in
  let found lines = List.find_map (linker_line ~triple ~system) lines in
  match ask (args @ [ "-###" ]) with
  | Error _ as error -> error
  | Ok lines -> (
      match found lines with
      | Some _ as command -> Ok command
      | None -> Ok (match ask (args @ [ "-fuse-ld=lld"; "-###" ]) with Ok lines -> found lines | Error _ -> None))

(* Where the command a build links with came from: asked for now and not
   kept, asked for now and [Kept] in the cache, kept by an earlier build
   ([Known]), or [Bundled] with a released toolchain. *)
type source = Asked | Kept of string | Known of string | Bundled

(* How a build links: by the LLD in the compiler with [command], or by the
   C compiler, for [why]. *)
type plan = Lld of { command : string list; source : source } | Cc of string

(* [text] kept in [kept], through a file of [dir]'s. A kept file holds a
   command's words, or `\001` and why the C compiler links. *)
let keep_text ~dir ~kept text =
  let file = Filename.concat dir "cc-link-words" in
  try
    Out_channel.with_open_bin file (fun oc -> output_string oc text);
    Cache.keep ~random:(Random.State.make_self_init ()) ~object_:file ~kept
  with Sys_error _ -> ()

(* A word of a linker command as an option that names a file after its
   `:`, as `lld-link` takes them (`-OUT:hello.exe`), and the rest. *)
let option_split w =
  match String.index_opt w ':' with
  | Some i when String.length w > 1 && w.[0] = '-' && i > 1 ->
      (String.sub w 0 (i + 1), String.sub w (i + 1) (String.length w - i - 1))
  | _ -> ("", w)

(* For a build of [obj] and [runtime] into [output]: a word of its linker
   command with the build's files marked, so the command can be kept, and
   one with a kept command's marks filled in with this build's files. A
   file is named by a word of its own, or after an option's `:`, and the
   files a COFF link writes beside the executable are named for it
   (`-PDB:hello.pdb`, `-PDBALTPATH:hello.pdb`). [bundle] is filled in for
   a bundled command's `\001bundle`. *)
let link_marks ?(bundle = "") ~obj ~runtime ~output () =
  let stem = Filename.remove_extension output in
  let marks =
    [
      ("\001obj", obj);
      ("\001runtime", runtime);
      ("\001output", output);
      ("\001stem", stem);
      ("\001nearstem", Filename.concat (Filename.dirname output) (Filename.basename stem));
      ("\001basestem", Filename.basename stem);
    ]
    (* A shared library links no runtime (docs/design/tiers.md). *)
    |> List.filter (fun (_, file) -> file <> "")
  in
  let stems = [ "\001stem"; "\001nearstem"; "\001basestem" ] in
  let mark w =
    let option, path = option_split w in
    (* The path a COFF executable records for its PDB is the PDB's bare
       name, which for an output with no directory is also its stem. *)
    let marks =
      if option = "-PDBALTPATH:" then List.filter (fun (m, _) -> m = "\001basestem") marks @ marks else marks
    in
    let named =
      List.find_map
        (fun (m, file) ->
          if path = file && not (List.mem m stems) then Some m
          else if List.mem m stems && stem <> output && String.starts_with ~prefix:(file ^ ".") path then
            Some (m ^ String.sub path (String.length file) (String.length path - String.length file))
          else None)
        marks
    in
    match named with Some m -> option ^ m | None -> w
  in
  let fill w =
    let option, path = option_split w in
    match List.find_opt (fun (m, _) -> String.starts_with ~prefix:m path) (("\001bundle", bundle) :: marks) with
    | Some (m, file) -> option ^ file ^ String.sub path (String.length m) (String.length path - String.length m)
    | None -> w
  in
  (mark, fill)

(* The linker command *cc* prints for a build of [obj] and [runtime] into
   [output] with [args], with the build's files marked ([link_marks]):
   [`Lld] when LLD in the compiler can run it, [`Other] when it cannot, and
   [`Unasked] when *cc* would not print the command. *)
let marked_link ~cc ~triple ~args ~obj ~runtime ~output dir =
  let mark, _ = link_marks ~obj ~runtime ~output () in
  let named m = List.exists (fun w -> String.starts_with ~prefix:m (snd (option_split w))) in
  match asked_link ~cc ~triple args dir with
  | Error why -> `Unasked why
  | Ok None -> `Other "its linker is not LLD"
  | Ok (Some command) ->
      let command = List.map mark command in
      let files = [ "\001obj"; "\001output" ] @ if runtime = "" then [] else [ "\001runtime" ] in
      if List.for_all (fun m -> named m command) files then `Lld command
      else `Other "its link command does not name the program's files"

(* The linker command for a build of [obj] and [runtime] into [output] with
   [args]: what *cc* prints for these, the first time, and then what was
   kept in [cache] for the same compiler, target, flags and objects to link,
   with this build's files put in. That *cc* cannot link through LLD in the
   compiler is kept too, so the build runs it once; that it printed no command
   is not kept. *)
let link_command ?cache ~cc ~triple ~args ~obj ~runtime ~output dir =
  let mark, fill = link_marks ~obj ~runtime ~output () in
  let filled = List.map fill in
  let fresh () = marked_link ~cc ~triple ~args ~obj ~runtime ~output dir in
  match Option.bind cache (fun cache -> Option.map (fun id -> (cache, id)) (Cache.identity ~cache cc dir)) with
  | None -> (
      match fresh () with
      | `Lld command -> Lld { command = filled command; source = Asked }
      | `Other why | `Unasked why -> Cc why)
  | Some (cache, identity) -> (
      let key = List.map mark args in
      let kept =
        Filename.concat (Filename.concat cache "link")
          (Digest.to_hex (Digest.string (String.concat "\000" (cc :: identity :: triple :: key))))
      in
      match In_channel.with_open_bin kept In_channel.input_all with
      | text when String.starts_with ~prefix:"\001" text -> Cc (String.sub text 1 (String.length text - 1))
      | text -> Lld { command = filled (String.split_on_char '\000' text); source = Known kept }
      | exception Sys_error _ -> (
          match fresh () with
          | `Lld command ->
              keep_text ~dir ~kept (String.concat "\000" command);
              Lld { command = filled command; source = Kept kept }
          | `Other why ->
              keep_text ~dir ~kept ("\001" ^ why);
              Cc why
          | `Unasked why -> Cc why))

(* The name the linker command a release bundles for [triple], linking with
   [level] and the [system] libraries, is kept under in its `link/`. *)
let bundled_link_name ~triple level system =
  Digest.to_hex (Digest.string (String.concat "\000" (("link" :: triple :: level) @ system)))

(* Whether [target], or the host when there is none, is macOS, whose
   libSystem holds the dynamic loader's functions. *)
let darwin = function
  | Some target ->
      List.exists (fun p -> List.mem p (String.split_on_char '-' target)) [ "macos"; "darwin"; "apple" ]
      || List.exists (fun p -> String.starts_with ~prefix:"macos" p || String.starts_with ~prefix:"darwin" p)
           (String.split_on_char '-' target)
  | None -> Sys.os_type = "Unix" && Sys.file_exists "/System/Library/CoreServices/SystemVersion.plist"

(* Whether [target], or the host when there is none, is Windows. *)
let windows = function
  | Some target -> List.mem "windows" (String.split_on_char '-' target)
  | None -> Sys.win32

(* The libraries a shared library for [target] links with besides libc:
   tier 1 of a tiered build, which takes the math library's functions from
   the program and links it only for what LLVM itself calls. *)
let shared_libraries target = if windows target then [] else [ "-lm" ]

(* The flags that make a shared library rather than a program. *)
let shared = [ "-shared" ]

(* What a shared library is named with for [triple], in LLVM's normal
   form. *)
let shared_extension triple =
  let parts = String.split_on_char '-' triple in
  let has part = List.exists (fun p -> String.starts_with ~prefix:part p) parts in
  if has "windows" then ".dll" else if has "darwin" || has "macos" || has "apple" then ".dylib" else ".so"

(* The libraries a plugin's dynamic library for [target] links with
   besides libc: those a program links with (packages.md §8.1), but for the
   libraries only a program's own start-up needs, the command line and the main
   thread's stack. *)
let library_system_libraries target =
  if windows target then [] else if darwin target then [ "-lm" ] else [ "-lm"; "-Wl,--as-needed"; "-ldl"; "-Wl,--no-as-needed" ]

(* The flags that link a plugin's dynamic library: a shared library, whose
   references to its own definitions bind to them on ELF, so that two Zane
   libraries in one host never reach each other's (packages.md §8.1); Mach-O's
   two-level namespace and a DLL's imports bind them so already. *)
let library_link triple =
  shared @ if macho triple || List.mem "windows" (String.split_on_char '-' triple) then [] else [ "-Wl,-Bsymbolic" ]

(* The libraries every program for [target] links with besides libc. The
   approximate math functions are the C math library's (math.md §2.6):
   Windows' C runtime and macOS's libSystem hold it, and on Linux it is a
   library of its own. The runtime reads a Windows program's arguments
   through `CommandLineToArgvW`, which shell32 holds, and a Windows
   program's main thread gets the 8 MiB of machine stack it has on Linux
   and macOS, where the linker would give it 1 MiB
   (docs/design/platforms.md). The runtime loads tier 1 of a tiered build
   with `dlopen` (docs/design/tiers.md), which glibc before 2.34 keeps in
   libdl. That is linked only as needed: a later glibc's libdl defines
   nothing a program takes, and the loader would still open it on every
   run. *)
let system_libraries target =
  if windows target then [ "-lshell32"; "-Wl,--stack,8388608" ] else if darwin target then [ "-lm" ] else [ "-lm"; "-Wl,--as-needed"; "-ldl"; "-Wl,--no-as-needed" ]

(* [command] run by the LLD in the compiler, with the macOS SDK's stubs that
   it rejects rewritten ([Sdk_stubs]); what it wrote when it fails. *)
let lld_run command =
  let run command replaced =
    let code, again, text = lld_link (Array.of_list command) (Array.of_list replaced) in
    lld_usable := again;
    if code = 0 then Ok text else Error text
  in
  Result.map
    (fun text -> prerr_string (Link_errors.without_system_version_warnings text))
    (Sdk_stubs.link ~usable:(fun () -> !lld_usable) run command)

(* Whether to report how a build links: `ZANE_VERBOSE` is set. *)
let verbose () = Switches.get Switches.verbose

include Link_errors

(* Whether a C name on [triple] has `_` before it: Mach-O's, and 32-bit
   x86 Windows's. *)
let underscored triple =
  macho triple
  || (List.exists (fun p -> String.starts_with ~prefix:p triple) [ "i386-"; "i486-"; "i586-"; "i686-" ]
     && List.mem "windows" (String.split_on_char '-' triple))

(* [args] linked by the LLD in the compiler with the command [bundled]
   holds, when a released toolchain bundles one, with [deps], the program's
   other objects, after [obj]; else with the command *cc* gives, when LLD
   can run it, and else by *cc*, which [say]s why under `ZANE_VERBOSE`. A
   command LLD fails on where *cc* links is warned of: one kept by an
   earlier build may have gone stale, and is asked for again next build;
   one just asked for is not, so *cc* links from then on. When LLD fails
   only because it cannot read the macOS SDK's stubs, even rewritten, the build notes that
   in one line instead of repeating LLD's errors, and a command from the
   cache is marked so that *cc* links from then on; a command asked for
   with no cache, or one a toolchain bundles, is tried with LLD again on
   the next build, which notes it again. When *cc* fails
   too, the program does not link, and nothing is forgotten; when *cc*
   reports that it cannot find one of the `system` [libraries], the error names
   the row that names it, and what *cc* wrote is not repeated. [lld]
   runs the LLD. *)
let link_program ?(quick = false) ?cache ?bundled ?(lld = lld_run) ?(say = prerr_string) ?(libraries = []) ~cc ~triple
    ~args ~deps ~obj ~runtime ~output dir =
  let through_cc why =
    if verbose () then say (Printf.sprintf "zanec: `%s` links: %s\n" cc why);
    let errors = Filename.concat dir "cc-errors" in
    let command = Filename.quote_command ~stderr:errors cc args in
    let code = Sys.command command in
    let written = Option.value ~default:"" (Cache.read errors) in
    (try Sys.remove errors with Sys_error _ -> ());
    (* Only *cc*'s own words name the row: what LLD wrote before it may be
       why LLD failed and not why *cc* did. *)
    match code with
    | 0 ->
        prerr_string (without_system_version_warnings written);
        Ok ()
    | n ->
        Error
          (failed_link ~libraries ~underscored:(underscored triple)
             ~unexplained:(Printf.sprintf "`%s` exited with %d" (Filename.quote_command cc args) n)
             written)
  in
  let from_bundle file =
    match In_channel.with_open_bin file In_channel.input_all with
    | exception Sys_error _ -> None
    | text ->
        let _, fill = link_marks ~bundle:(Filename.dirname file) ~obj ~runtime ~output () in
        Some
          (List.concat_map
             (fun w -> if w = "\001obj" then obj :: deps else [ fill w ])
             (String.split_on_char '\000' text))
  in
  let plan =
    (* A bundled command names no directory that holds this machine's own
       libraries, so a program that links a `system` library is linked with
       the command *cc* gives. *)
    let bundled = if libraries <> [] then None else bundled in
    match Option.bind bundled from_bundle with
    | Some command -> Lld { command; source = Bundled }
    | None -> link_command ?cache ~cc ~triple ~args ~obj ~runtime ~output dir
  in
  (* Once *cc* has linked in place of the built-in LLD, the command LLD
     failed with is forgotten, or kept marked so *cc* links from then on,
     and the build reports which. *)
  let record_fallback source =
    let failed = "zanec: warning: the built-in LLD could not link with the command" in
    match source with
    | Known kept ->
        (try Sys.remove kept with Sys_error _ -> ());
        say
          (Printf.sprintf "%s kept for `%s`, so it linked instead; it is asked again next build\n"
             failed cc)
    | Kept kept ->
        keep_text ~dir ~kept "\001the built-in LLD could not link with its command";
        say
          (Printf.sprintf
             "%s `%s` gave, so it linked instead, as it will for this target and these flags until \
              %s is removed\n"
             failed cc kept)
    | Asked -> say (Printf.sprintf "%s `%s` gave, so it linked instead\n" failed cc)
    | Bundled ->
        say
          (Printf.sprintf "%s the toolchain bundles for this target, so `%s` linked instead\n"
             failed cc)
  in
  (* LLD failed only because it cannot read the macOS SDK's stubs
     ([unreadable_stubs]): asking *cc* for its command again would give one
     LLD fails on again, so a cached command is marked for *cc* to link
     from then on, and the build says why in one line instead of repeating
     LLD's errors for every stub. *)
  let record_unreadable source =
    let why =
      Printf.sprintf
        "zanec: note: the built-in LLD cannot read this macOS SDK's library stubs, which name an \
         architecture its LLVM does not know, so `%s` linked instead"
        cc
    in
    match source with
    | Known kept | Kept kept ->
        keep_text ~dir ~kept "\001the built-in LLD cannot read this macOS SDK's library stubs";
        say (Printf.sprintf "%s, as it will for this target and these flags until %s is removed\n" why kept)
    | Asked | Bundled -> say (why ^ "\n")
  in
  match plan with
  | Cc why -> through_cc why
  | Lld _ when not !lld_usable -> through_cc "the built-in LLD cannot run again in this process"
  | Lld { command; source } -> (
      (* With [quick], ELF's LLD leaves equal strings of different objects
         apart, which takes less time than merging them. *)
      let command =
        match command with "ld.lld" :: rest when quick -> "ld.lld" :: "-O0" :: rest | _ -> command
      in
      match lld command with
      | Ok () -> Ok ()
      | Error text -> (
          match through_cc "the built-in LLD could not link" with
          | Error _ as error -> error
          | Ok () ->
              if unreadable_stubs text then record_unreadable source
              else begin
                record_fallback source;
                say (without_system_version_warnings text)
              end;
              Ok ()))

(* The define that compiles the runtime for a dynamic library
   (runtime/main.c): its start-up runs as the library is loaded, and it has
   no C `main`. *)
let library_define = "-DZANE_LIBRARY"

(* What a dynamic library's runtime is compiled with besides a program's
   (packages.md §8.1): hidden, so that two Zane libraries in one host each
   call their own runtime, and, on ELF, position-independent. Its thread's
   variables take the model the C compiler gives a shared library
   ([Walks.runtime_thread_variable]). *)
let library_flags ~triple =
  let coff = List.mem "windows" (String.split_on_char '-' triple) in
  [ library_define; "-fvisibility=hidden" ] @ if macho triple || coff then [] else [ "-fPIC" ]

(* What the runtime is compiled with besides [flags], whatever the C
   compiler would add by itself: no clearing of the registers a function
   used before it returns, and, but on Apple's targets, whose ABI keeps
   them, no frame pointers. Some toolchains add both by default, hardened
   distribution clangs among them, and they cost the runtime's small, hot
   functions more than anything else in them (docs/optimizations.md). *)
let tuning ~triple flags =
  if wasm triple then [ "-fno-stack-protector"; "-fno-wrapv"; "-ftls-model=local-exec" ]
  else
  let coff = List.mem "windows" (String.split_on_char '-' triple) in
  [ "-fzero-call-used-regs=skip"; "-fno-stack-protector"; "-fno-stack-clash-protection"; "-fno-wrapv" ]
  @ (if macho triple then [] else [ "-fomit-frame-pointer" ])
  (* A dynamic library's runtime takes the C compiler's own model. *)
  @ if macho triple || coff || List.mem library_define flags then [] else [ "-ftls-model=local-exec" ]

(* The runtime's sources in [dir] compiled by *cc* with [flags] and the
   [tuning] for [triple] into [output], or with [flags] alone by a C
   compiler that does not take the tuning, without reporting that. *)
let compile ~cc ~triple flags dir output =
  let command ?stderr flags =
    Filename.quote_command ?stderr cc (flags @ [ "-c"; "-o"; output; Filename.concat dir "zane.c" ])
  in
  match Sys.command (command ~stderr:Filename.null (flags @ tuning ~triple flags)) with
  | 0 -> Ok output
  | _ -> (
      let command = command flags in
      match Sys.command command with 0 -> Ok output | n -> Error (Printf.sprintf "`%s` exited with %d" command n))

(* The runtime compiled for a build for [triple], named [target] when one
   was, from the sources already written to [dir]. The same compiler with the
   same flags for the same triple always makes the same object of the same
   runtime, so one compiled before is taken from [bundled], the toolchain's
   own, or from [cache] when either has it, and one compiled now is kept in
   [cache]; compiling it costs more than the rest of a small program's
   build. *)
let runtime_object ?bundled ?cache ?(library = false) ~cc ~triple ?target ~optimize dir =
  let level = level ~optimize @ if library then library_flags ~triple else [] in
  let flags = c_flags ~triple target level in
  let fresh = Filename.concat dir "runtime.o" in
  match Option.map (fun bundled -> Filename.concat bundled (bundled_name ~triple level)) bundled with
  | Some object_ when Sys.file_exists object_ -> Ok object_
  | _ -> (
      match Option.bind cache (fun cache -> Option.map (fun id -> (cache, id)) (Cache.identity ~cache cc dir)) with
      | None -> compile ~cc ~triple flags dir fresh
      | Some (cache, identity) ->
          let kept =
            Filename.concat (Filename.concat cache "runtime")
              (runtime_key ~cc ~identity ~triple (flags @ tuning ~triple flags) ^ ".o")
          in
          if Sys.file_exists kept then Ok kept
          else
            Result.map
              (fun object_ ->
                Cache.keep ~random:(Random.State.make_self_init ()) ~object_ ~kept;
                object_)
              (compile ~cc ~triple flags dir fresh))

(* A directory of its own for a build's temporary files, given to [f] and
   removed with them however [f] ends, a raise included: every file in it
   is the build's own, whatever its name, among them the C's objects and
   archives, one per package that has them. *)
let in_work_dir f =
  let dir = Filename.temp_dir "zane" "" in
  Fun.protect
    ~finally:(fun () ->
      (match Sys.readdir dir with
      | names ->
          Array.iter (fun f -> try Sys.remove (Filename.concat dir f) with Sys_error _ -> ()) names
      | exception Sys_error _ -> ());
      try Sys.rmdir dir with Sys_error _ -> ())
    (fun () -> f dir)

let bitcode_flags ~triple target =
  let coff = List.mem "windows" (String.split_on_char '-' triple) in
  c_flags ~triple target (level ~optimize:true @ (if macho triple || coff then [] else [ "-fPIC" ]) @ [ "-emit-llvm" ])

let bundled_bitcode_name ~triple = Filename.chop_suffix (bundled_name ~triple (level ~optimize:true)) ".o" ^ ".bc"

(* [use] given the runtime as LLVM bitcode for [triple], compiled by *cc*
   with the flags of an optimized runtime and position-independent, so no
   definition in it is taken to be the program's own ([Runtime_bodies]), or
   [None] when *cc* cannot make bitcode this LLVM reads. It is kept in
   [cache] beside the objects, and a C compiler that could not make it as
   an empty file, so it is asked once. A released toolchain compiles
   nothing: it has the bitcode it bundles, or none. *)
let with_runtime_bitcode ?bundled ?cache ~cc ~triple ?target use =
  let flags = bitcode_flags ~triple target in
  let present path = if (try (Unix.stat path).Unix.st_size > 0 with Unix.Unix_error _ -> false) then Some path else None in
  (* The bitcode [cache] keeps for this *cc*, compiled into [fresh] and kept
     first when it has none. *)
  let from_cache ~cache ~identity ~fresh compiled =
    let kept =
      Filename.concat (Filename.concat cache "runtime")
        (runtime_key ~cc ~identity ~triple (flags @ tuning ~triple flags) ^ ".bc")
    in
    if not (Sys.file_exists kept) then begin
      if not (compiled ()) then Out_channel.with_open_bin fresh (fun _ -> ());
      Cache.keep ~random:(Random.State.make_self_init ()) ~object_:fresh ~kept
    end;
    match present kept with Some _ as kept -> kept | None -> present fresh
  in
  (* The cache, with the identity it keys *cc* by, when there is one. *)
  let cache_identity dir =
    let ( let* ) = Option.bind in
    let* cache = cache in
    let* identity = Cache.identity ~cache cc dir in
    Some (cache, identity)
  in
  match bundled with
  | Some dir -> use (present (Filename.concat dir (bundled_bitcode_name ~triple)))
  | None -> (
      in_work_dir @@ fun dir ->
      match write_runtime dir with
      | exception Sys_error _ -> use None
      | () -> (
          let fresh = Filename.concat dir "runtime.bc" in
          let compiled () = Result.is_ok (compile ~cc ~triple flags dir fresh) && Runtime_bodies.readable fresh in
          match cache_identity dir with
          | None -> use (if compiled () then present fresh else None)
          | Some (cache, identity) -> use (from_cache ~cache ~identity ~fresh compiled)))

(* Each program module's C (Foreign_c), from when [Codegen.with_program]
   emits the module until a build links it in or emits it apart. *)
let attached : (Llvm.llmodule * Foreign_c.package list) list ref = ref []

let attach m packages = if packages <> [] then attached := (m, packages) :: !attached
let detach m = attached := List.filter (fun (m', _) -> m' != m) !attached
let attached_c m = List.assq_opt m !attached

(* The C attached to [m] as one module in [m]'s context, optimized on its
   own as clang's `-O2` would when [alone], or [None] when it has none,
   the retained modules of stamped dependencies, which only a build that
   is not [alone] links (Foreign_c.unretained), and what reaches the link
   apart from it (Foreign_c.apart). *)
let c_module ?(alone = true) ?(library = false) tm m packages =
  let packages = if alone then Foreign_c.unretained packages else packages in
  let ctx = Llvm.module_context m in
  match Foreign_c.program_module ctx ~library ~triple:(Llvm.target_triple m) ~data_layout:(Llvm.data_layout m) packages with
  | Error _ as error -> error
  | Ok ((None, _, _) as c) -> Ok c
  | Ok ((Some _, _, _) as c) when not alone -> Ok c
  | Ok ((Some c, _, _) as all) -> (
      match Llvm_passbuilder.run_passes c "default<O2>" tm (Llvm_passbuilder.create_passbuilder_options ()) with
      | Ok () -> Ok all
      | Error why ->
          Llvm.dispose_module c;
          Error (Printf.sprintf "cannot optimize the C code: %s" why))

(* The C attached to [m] linked into it (docs/design/ffi.md ffi-F13): as it
   was compiled for an optimized build, whose passes then run over both
   languages at once, and optimized on its own first otherwise. The
   retained modules of stamped dependencies are linked after it, for LLVM
   to inline. What reaches the link apart from the module comes back. *)
let link_c ?library ~optimize tm m =
  match attached_c m with
  | None -> Ok Foreign_c.nothing_apart
  | Some packages ->
      detach m;
      Result.map
        (fun (c, retained, apart) ->
          Option.iter (Llvm_linker.link_modules m) c;
          List.iter (Llvm_linker.link_modules m) retained;
          apart)
        (c_module ~alone:(not optimize) ?library tm m packages)

(* With `ZANE_TSAN=1`, every function [m] defines is built for
   ThreadSanitizer, and [pipeline] gains its passes; the C compiler then
   links its runtime when `ZANE_CC` passes it `-fsanitize=thread`
   (docs/experiments/subject-regions/tsan-cc). Otherwise [pipeline] is as
   given. *)
let thread_sanitizing () = Switches.get Switches.tsan

let thread_sanitized m pipeline =
  if not (thread_sanitizing ()) then pipeline
  else begin
    let attr = Llvm.create_enum_attr (Llvm.module_context m) "sanitize_thread" 0L in
    let mark f = if not (Llvm.is_declaration f) then Llvm.add_function_attr f attr Llvm.AttrIndex.Function in
    Llvm.iter_functions mark m;
    pipeline ^ ",tsan-module,function(tsan)"
  end

(* A tiered module after its passes: tier 0 given its [exports], tier 1 its
   imports of [definitions] and checked, and a plain module left as it is. *)
let finish_tier m ~hash exports definitions =
  match (exports, definitions) with
  | Some exports, _ -> Ok (Tiers.tier0 m ~hash ~exports)
  | _, Some definitions ->
      Result.bind (Tiers.tier1_imports m ~hash definitions) (fun () ->
          match Llvm_analysis.verify_module m with
          | None -> Ok ()
          | Some why -> Error (Printf.sprintf "tier 1 is not a valid module: %s" why))
  | None, None -> Ok ()

(* [run] rewrites the optimized module [m] after LLVM's passes, and the
   passes [again] run over it once more; a pass that fails is reported
   under [name] and the module kept. *)
let rewrite tm m name run again =
  run m;
  match Llvm_passbuilder.run_passes m again tm (Llvm_passbuilder.create_passbuilder_options ()) with
  | Ok () -> ()
  | Error e -> prerr_endline (name ^ ": " ^ e)

(* The rewrites that read the optimized module as LLVM's passes left it
   (docs/design/lowering.md, "After the passes"): constant locals made
   constant globals, a recursion's base case made at its self-calls, small
   leaves a loop calls inlined, then the frames' alias scopes (when on) and
   slots in registers, and the index checks merged, raised above a branch
   and joined over a run of offsets, in a strip-mined loop those its
   counter can never meet removed, and a loop's check of a height it
   carries round made on the way in alone. *)
let rewrites tm m =
  rewrite tm m "const arrays" Const_arrays.run Const_arrays.again;
  rewrite tm m "leaf peel" Leaf_peel.run Leaf_peel.again;
  rewrite tm m "loop inline" Loop_inline.run Loop_inline.again;
  if Frame_scopes.on () then rewrite tm m "frame scopes" Frame_scopes.run Frame_scopes.again;
  rewrite tm m "frame shadow" Frame_shadow.run Frame_shadow.again;
  rewrite tm m "merged checks" Merged_checks.run Merged_checks.again;
  rewrite tm m "arm checks" Arm_checks.run Arm_checks.again;
  rewrite tm m "arm stores" Arm_checks.stores_run Arm_checks.stores_again;
  rewrite tm m "range checks" Range_checks.run Range_checks.again;
  rewrite tm m "carried checks" Carried_checks.run Carried_checks.again

(* The module emitted for *target* made ready to be written: its shared
   functions in COMDATs, its stack probed, and its passes run, the optimized
   passes when *optimize* and tier 1's for [Tier1] ([Passes.pipeline]), in
   the two [Passes.halves] with [Negated_branches] run between them. A
   program behaves the same either way (docs/design/lowering.md §7). A
   [tier] of a tiered build is fingerprinted
   first, then made tier 0 or tier 1 around its passes (docs/design/tiers.md);
   tier 1 runs the optimized passes. An optimized module, and both tiers, take
   the runtime's bodies for LLVM to inline first ([Runtime_bodies]), the
   tiers the same bodies, so tier 0 exports what tier 1's may import. *)
let prepare_whole ?target ?(optimize = false) ?(tier = Tiers.Plain) ?fingerprint ?(bundled = bundled_dir ())
    ?(cache = Cache.dir ()) ?whole ?(separate_c = false) ?library m =
  let optimize = optimize || tier = Tiers.Tier1 in
  Result.bind (target_machine ?target ~optimize ()) (fun (triple, tm) ->
      let hash =
        match (tier, fingerprint) with
        | Tiers.Plain, _ -> ""
        | _, Some hash -> hash
        | _, None -> Tiers.fingerprint m
      in
      (* An unoptimized executable and tier 0 link the C as an object of
         their own ([executable]), and tier 1 takes none: it calls tier 0's
         thunks through its imports, so the program has one copy of the C's
         state, as it has one of the runtime's (docs/design/tiers.md tier-T5).
         Every other build links it into the module. *)
      let linked =
        if tier = Tiers.Tier1 then begin
          detach m;
          Ok Foreign_c.nothing_apart
        end
        else if separate_c && not optimize then Ok Foreign_c.nothing_apart
        else link_c ?library ~optimize:(optimize && tier = Tiers.Plain) tm m
      in
      Result.bind linked @@ fun apart ->
      let whole =
        match whole with
        | Some exported when optimize && tier = Tiers.Plain ->
            with_runtime_bitcode ?bundled ?cache ~cc:(bitcode_cc ()) ~triple ?target (function
              | Some path -> Runtime_bodies.whole ~exported path m
              | None -> false)
        | _ -> false
      in
      if (optimize || tier = Tiers.Tier0) && not whole then
        with_runtime_bitcode ?bundled ?cache ~cc:(bitcode_cc ()) ~triple ?target
          (Option.iter (fun path -> ignore (Runtime_bodies.add ~tiered:(tier <> Tiers.Plain) path m)));
      let exports = if tier = Tiers.Tier0 then Some (Tiers.exports m) else None in
      let definitions = if tier = Tiers.Tier1 then Some (Tiers.tier1_definitions m) else None in
      shared_in_comdats triple m;
      probe_stack triple m;
      let data_layout = Llvm_target.TargetMachine.data_layout tm in
      Result.bind (Big_moves.rewrite data_layout m) @@ fun () ->
      if not optimize then Wrappers.mark data_layout m;
      if optimize then llvm_options (Array.of_list ("zanec" :: Passes.llvm_options));
      let pipeline = thread_sanitized m (Passes.pipeline ~triple ~optimize ~tier1:(tier = Tiers.Tier1)) in
      let passes p = Llvm_passbuilder.run_passes m p tm (Llvm_passbuilder.create_passbuilder_options ()) in
      (match Passes.halves pipeline with
      | Some (first, rest) ->
          Result.bind (passes first) (fun () ->
              Negated_branches.run m;
              passes rest)
      | None -> passes pipeline)
      |> Result.map_error (Printf.sprintf "cannot optimize the module: %s")
      |> Result.map (fun () ->
             if optimize then rewrites tm m;
             (* A debugging aid: with `ZANE_DUMP_OPT` set to a path, the optimized
                module is printed there as LLVM IR, for reading. *)
             Option.iter (fun path -> Llvm.print_module path m) (Switches.get Switches.dump_opt))
      |> Fun.flip Result.bind (fun () -> finish_tier m ~hash exports definitions)
      |> Result.map (fun () -> (triple, tm, whole, apart)))

let prepare ?target ?optimize ?tier ?fingerprint ?bundled ?cache m =
  Result.map
    (fun (triple, tm, _, _) -> (triple, tm))
    (prepare_whole ?target ?optimize ?tier ?fingerprint ?bundled ?cache m)

(* The linker command *cc* gives for a program for [target], [triple] in
   LLVM's normal form, linking with [level] and the [runtime] bundled for
   it, kept in [dir]'s `link/` under [bundled_link_name], with every file it
   links besides the program's own copied into `link/files/`, named for its
   contents. A released toolchain then links for [target] without running
   *cc* at all. The loader a program names (`--dynamic-linker`) is a path
   on the machine it runs on, not a file to copy. *)
(* An object for [triple] holding what [fill] puts in a module, for a
   bundled link to name. *)
let stub_object ~triple ~tm obj fill =
  let ctx = Llvm.create_context () in
  let m = Llvm.create_module ctx "program" in
  Llvm.set_target_triple triple m;
  Llvm.set_data_layout (Llvm_target.DataLayout.as_string (Llvm_target.TargetMachine.data_layout tm)) m;
  fill ctx m;
  Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile obj tm;
  Llvm.dispose_module m;
  Contexts.dispose ctx

(* The command *cc* gives for [args], kept in [dir]'s `link/` under
   [name], with every file it links besides [obj] copied into
   `link/files/`, named for its contents. The loader a program names
   (`--dynamic-linker`) is a path on the machine it runs on, not a file to
   copy. *)
let bundle_command ~cc ~target ~triple ~args ~obj ~runtime ~output ~name dir work =
  match marked_link ~cc ~triple ~args ~obj ~runtime ~output work with
  | `Other why | `Unasked why -> Error (Printf.sprintf "cannot bundle the link for `%s`: `%s`: %s" target cc why)
  | `Lld command ->
      let link = Filename.concat dir "link" in
      let files = Filename.concat link "files" in
      Cache.make_dirs files;
      let random = Random.State.make_self_init () in
      let rec bundled previous = function
        | [] -> []
        | w :: rest ->
            let option, path = option_split w in
            let copied =
              if
                previous <> "--dynamic-linker"
                && previous <> "-dynamic-linker"
                && (not (Filename.is_relative path))
                && Sys.file_exists path
                && not (Sys.is_directory path)
              then begin
                let name = Digest.to_hex (Digest.file path) ^ "-" ^ Filename.basename path in
                let kept = Filename.concat files name in
                if not (Sys.file_exists kept) then Cache.keep ~random ~object_:path ~kept;
                if not (Sys.file_exists kept) then raise (Sys_error (Printf.sprintf "cannot copy %s" path));
                option ^ "\001bundle/files/" ^ name
              end
              else w
            in
            copied :: bundled w rest
      in
      keep_text ~dir:work ~kept:(Filename.concat link name) (String.concat "\000" (bundled "" command));
      Ok ()

let bundle_link ~cc ~target ~triple ~tm level dir work runtime =
  let system = system_libraries (Some target) in
  let obj = Filename.concat work "program.o"
  and output = Filename.concat work (if windows (Some target) then "program.exe" else "program") in
  (* A program as small as the runtime links with (runtime/zane.h), for a
     C compiler such as `zig cc` that links what it prints. *)
  stub_object ~triple ~tm obj (fun ctx m ->
      let main = Llvm.define_function "zane_main" (Llvm.function_type (Llvm.void_type ctx) [||]) m in
      ignore (Llvm.build_ret_void (Llvm.builder_at_end ctx (Llvm.entry_block main)));
      List.iter
        (fun name -> ignore (Llvm.define_global name (Llvm.const_int (Llvm.i64_type ctx) 0) m))
        [ "zane_fixed_region"; "zane_spawned_fixed_region" ]);
  let args = target_flag (Some target) @ level @ [ "-o"; output; obj; runtime ] @ system in
  bundle_command ~cc ~target ~triple ~args ~obj ~runtime ~output ~name:(bundled_link_name ~triple level system) dir work

(* The linker command *cc* gives for tier 1 of a tiered build for [target]
   (docs/design/tiers.md), a shared library linked with [level], kept as
   [bundle_link] keeps a program's, so a released toolchain links tier 1
   without running *cc* either. *)
let bundle_shared_link ~cc ~target ~triple ~tm level dir work =
  let system = shared_libraries (Some target) in
  let obj = Filename.concat work "library.o"
  and output = Filename.concat work ("library" ^ shared_extension triple) in
  stub_object ~triple ~tm obj (fun ctx m ->
      let g = Llvm.define_global "__zane_tier1" (Llvm.const_int (Llvm.i64_type ctx) 0) m in
      Llvm.set_dll_storage_class Llvm.DLLStorageClass.DLLExport g);
  let args = target_flag (Some target) @ level @ shared @ [ "-o"; output; obj ] @ system in
  bundle_command ~cc ~target ~triple ~args ~obj ~runtime:"" ~output
    ~name:(bundled_link_name ~triple (shared @ level) system)
    dir work

(* The runtime's bitcode for [triple] beside its optimized object, under the
   name a build looks for there ([with_runtime_bitcode]), when *cc* makes
   bitcode this LLVM reads. A C compiler newer than this LLVM writes
   bitcode this LLVM cannot read, and the release then bundles none: its
   builds call the runtime's functions
   rather than inline them. *)
let bundle_bitcode ~cc ~triple ~target dir work =
  let path = Filename.concat dir (bundled_bitcode_name ~triple) in
  match compile ~cc ~triple (bitcode_flags ~triple (Some target)) work path with
  | Ok _ when Runtime_bodies.readable path -> ()
  | Ok _ | Error _ -> ( try Sys.remove path with Sys_error _ -> ())

(* The linker command *cc* gives for a plugin's dynamic library for
   [target] (docs/design/ffi.md ffi-F21), linked with [level] and the library
   runtime at [runtime], kept as [bundle_link] keeps a program's. *)
let bundle_library_link ~cc ~target ~triple ~tm level dir work runtime =
  let system = library_system_libraries (Some target) in
  let obj = Filename.concat work "library.o"
  and output = Filename.concat work ("library" ^ shared_extension triple) in
  (* A library as small as the runtime links with: no entry, a start-up
     function that calls nothing, and the sizes of the contexts' ranges
     (runtime/zane.h). *)
  stub_object ~triple ~tm obj (fun ctx m ->
      let start = Llvm.define_function Cgt.Runtime.capabilities_start (Llvm.function_type (Llvm.void_type ctx) [||]) m in
      ignore (Llvm.build_ret_void (Llvm.builder_at_end ctx (Llvm.entry_block start)));
      List.iter
        (fun name -> ignore (Llvm.define_global name (Llvm.const_int (Llvm.i64_type ctx) 0) m))
        [ "zane_fixed_region"; "zane_spawned_fixed_region" ]);
  let flags = level @ library_link triple in
  let args = target_flag (Some target) @ flags @ [ "-o"; output; obj; runtime ] @ system in
  bundle_command ~cc ~target ~triple ~args ~obj ~runtime ~output ~name:(bundled_link_name ~triple flags system) dir work

(* What links a program with the runtime at [runtime] ([bundle_link]), a
   plugin's dynamic library with the library runtime at [library]
   ([bundle_library_link]), and for an optimized build also a shared
   library ([bundle_shared_link]). *)
let bundle_links ~cc ~target ~triple ~tm ~optimize ~library_level level dir work runtime library =
  let ( let* ) = Result.bind in
  match
    let* () = bundle_link ~cc ~target ~triple ~tm level dir work runtime in
    let* () = bundle_library_link ~cc ~target ~triple ~tm library_level dir work library in
    if optimize then bundle_shared_link ~cc ~target ~triple ~tm level dir work else Ok ()
  with
  | result -> result
  | exception Sys_error message -> Error (Printf.sprintf "cannot bundle the link: %s" message)
  | exception Llvm_target.Error message ->
      Error (Printf.sprintf "cannot bundle the link: %s" message)

(* The runtime of a WebAssembly app compiled into [dir], and its bitcode
   beside it, as [bundle_runtime] makes another target's. An app is a
   library and its build optimizes ([offer_in_module]), so this is the one
   runtime that the target has, and no link is kept, since [Wasm_link]
   writes the command itself. *)
let bundle_wasm_runtime ~triple ~target ~optimize dir work =
  if not optimize then Error "a runtime for WebAssembly is bundled with `--optimize` alone"
  else
    let flags = library_level ~optimize @ library_flags ~triple in
    let library = Filename.concat dir (bundled_name ~triple flags) in
    Result.bind (Wasm_link.files ()) @@ fun _ ->
    Result.map
      (fun _ -> as_library (fun () -> bundle_bitcode ~cc:(bitcode_cc ()) ~triple ~target dir work))
      (compile ~cc:(cc ()) ~triple (c_flags ~triple (Some target) flags) work library)

(* The runtime compiled for [target], with or without optimizing, into
   [dir] under the name a build for that target looks for there
   ([bundled_name]), beside the runtime a plugin's dynamic library links
   with, and the linker commands and files that link a program and a
   dynamic library with them ([bundle_links]), and an optimized one's bitcode
   ([bundle_bitcode]): what a release bundles for each target it ships
   (docs/design/lowering.md §7). A target is required, since a C compiler
   given none compiles for the processor it runs on. *)
let bundle_runtime ~target ~optimize dir =
  Result.bind (target_machine ~target ~optimize ()) @@ fun (triple, tm) ->
  in_work_dir @@ fun work ->
  match
    write_runtime work;
    Cache.make_dirs dir
  with
  | exception Sys_error message -> Error (Diagnostic.cannot_write "the runtime" message)
  | () when wasm triple -> bundle_wasm_runtime ~triple ~target ~optimize dir work
  | () -> (
      let level = level ~optimize and cc = cc () in
      let runtime = Filename.concat dir (bundled_name ~triple level) in
      (* A dynamic library's runtime is compiled as a library build
         compiles it, without the parts of the layout that place memory
         near the image (Cgt.Ref32.library). *)
      let library_level = library_level ~optimize in
      let library_runtime = library_level @ library_flags ~triple in
      let library = Filename.concat dir (bundled_name ~triple library_runtime) in
      match
        Result.bind (compile ~cc ~triple (target_flag (Some target) @ level) work runtime) (fun _ ->
            compile ~cc ~triple (target_flag (Some target) @ library_runtime) work library)
      with
      | Error _ as error -> error
      | Ok _ ->
          if optimize then bundle_bitcode ~cc:(bitcode_cc ()) ~triple ~target dir work;
          bundle_links ~cc ~target ~triple ~tm ~optimize ~library_level level dir work runtime library)

(* The path of the [i]th object [object_file] writes beside [output] for
   the package's C sources holding assembly: `STEM.c.I.o`, [output]'s name
   without its extension. *)
let assembled_beside output i = Printf.sprintf "%s.c.%d.o" (Filename.remove_extension output) i

(* Whether [name] is one [assembled_beside] gives for [output]. *)
let is_assembled_beside output name =
  let stem = Filename.basename (Filename.remove_extension output) ^ ".c." in
  let digits = String.length name - String.length stem - 2 in
  String.starts_with ~prefix:stem name
  && Filename.check_suffix name ".o"
  && digits > 0
  && String.for_all (fun c -> c >= '0' && c <= '9') (String.sub name (String.length stem) digits)

(* A file the build could not write, [what], for the reason [message]. *)
let cannot_write what message = Error (Diagnostic.cannot_write what message)

(* [objects] written beside [output], after those an earlier build wrote
   there are removed, so a release built into the directory carries only
   this build's (docs/design/ffi.md ffi-F15). *)
let write_beside output objects =
  let dir = Filename.dirname output in
  match
    Array.iter
      (fun n -> if is_assembled_beside output n then Sys.remove (Filename.concat dir n))
      (try Sys.readdir dir with Sys_error _ -> [||]);
    List.iteri
      (fun i bytes -> Out_channel.with_open_bin (assembled_beside output i) (fun oc -> output_string oc bytes))
      objects
  with
  | () -> Ok ()
  | exception Sys_error message -> cannot_write "the C code's objects" message

(* The module's object file alone, for a package other objects link with
   (docs/design/separate-compilation.md sep-C3): no runtime, and no link. The
   objects its C sources holding assembly were assembled into, renamed,
   are written beside it, and its archives are left to the consumer's
   link, which reads them itself, from the package's source or from the
   downloaded files, and renames them (docs/design/ffi.md ffi-F15). The
   object also defines the symbol [marker], when given, which names the
   package the object holds. *)
let object_file ?target ?(optimize = false) ?tier ?marker m output =
  let define name =
    let g = Llvm.define_global name (Llvm.const_null (Llvm.i8_type (Llvm.module_context m))) m in
    Llvm.set_global_constant true g
  in
  Option.iter define marker;
  Result.bind (prepare_whole ?target ~optimize ?tier m) (fun (_, tm, _, (apart : Foreign_c.apart)) ->
      (* A plugin's dynamic library links the object when it is laid out for
         one (docs/design/ffi.md ffi-F21, separate-compilation.md sep-C3). *)
      Foreign_c.drop_pie_level m;
      match Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile output tm with
      | () -> write_beside output apart.objects
      | exception Llvm_target.Error message -> cannot_write "the object file" message)

(* An object of nothing, linked where the runtime would be when the
   program's module holds the whole runtime ([Runtime_bodies.whole]). *)
let empty_object ~triple tm path =
  let ctx = Llvm.create_context () in
  let m = Llvm.create_module ctx "runtime" in
  Llvm.set_target_triple triple m;
  let result =
    match Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile path tm with
    | () -> Ok path
    | exception Llvm_target.Error message -> cannot_write "the object file" message
  in
  Llvm.dispose_module m;
  Contexts.dispose ctx;
  result

(* [c] emitted with [tm] to [dir]'s `c.o`; the path the linker reads. *)
let emit_c tm c dir =
  let fresh = Filename.concat dir "c.o" in
  match
    Fun.protect
      ~finally:(fun () -> Llvm.dispose_module c)
      (fun () -> Llvm_target.TargetMachine.emit_to_file c Llvm_target.CodeGenFileType.ObjectFile fresh tm)
  with
  | exception Llvm_target.Error message -> Error (Diagnostic.cannot_write "the C code's object" message)
  | () -> Ok fresh

(* The files a program links for its C besides its own object
   (docs/design/ffi.md ffi-F4, ffi-F14): objects, the C module's when it is
   emitted apart and those assembled from sources holding assembly, and
   the packages' archives, renamed. *)
type c_files = { objects : string list; archives : string list }

let no_c_files = { objects = []; archives = [] }
let joined a b = { objects = a.objects @ b.objects; archives = a.archives @ b.archives }

(* [apart]'s objects and archives written into [dir], each a file of its
   own. *)
let write_apart dir (apart : Foreign_c.apart) =
  let write extension i bytes =
    let path = Filename.concat dir (Printf.sprintf "c.%d%s" i extension) in
    Out_channel.with_open_bin path (fun oc -> output_string oc bytes);
    path
  in
  match (List.mapi (write ".o") apart.objects, List.mapi (write ".a") apart.archives) with
  | objects, archives -> Ok { objects; archives }
  | exception Sys_error message ->
      cannot_write "the C code's objects" message

(* The compiler itself, as the cache tells one build of it from another:
   the file that runs, its size and when it last changed. *)
let compiler_identity () =
  let path = Sys.executable_name in
  match Unix.stat path with
  | stat -> String.concat "\000" [ path; string_of_int stat.Unix.st_size; Printf.sprintf "%h" stat.Unix.st_mtime ]
  | exception Unix.Unix_error _ -> path

(* [files] as the cache keeps them under [stem]: each copied to
   `STEM.NAME`, and then the list of their names, `STEM.files`, which a
   later build reads, so it never takes a set of files half kept. [files]
   unchanged when one of them cannot be kept. *)
let keep_c_files stem files =
  let random = Random.State.make_self_init () in
  let kept path = stem ^ "." ^ Filename.basename path in
  let all = files.objects @ files.archives in
  match
    List.iter (fun path -> Cache.keep ~random ~object_:path ~kept:(kept path)) all;
    List.for_all (fun path -> Sys.file_exists (kept path)) all
  with
  | exception Sys_error _ -> files
  | false -> files
  | true ->
      let line kind path = kind ^ " " ^ Filename.basename path in
      let lines = List.map (line "o") files.objects @ List.map (line "a") files.archives in
      Cache.keep_string ~dir:(Filename.dirname stem) ~kept:(stem ^ ".files") (String.concat "\n" lines);
      { objects = List.map kept files.objects; archives = List.map kept files.archives }

(* The files [stem]'s list names, when the cache holds the list and each
   of them. *)
let kept_c_files stem =
  match Cache.read (stem ^ ".files") with
  | None -> None
  | Some text ->
      let named = String.split_on_char '\n' text |> List.filter (( <> ) "") in
      let path line = stem ^ "." ^ String.sub line 2 (String.length line - 2) in
      let of_kind kind =
        List.filter_map (fun l -> if String.starts_with ~prefix:kind l then Some (path l) else None) named
      in
      let files = { objects = of_kind "o "; archives = of_kind "a " } in
      if List.for_all Sys.file_exists (files.objects @ files.archives) then Some files else None

(* The files an unoptimized executable links the C attached to [m] from
   (docs/design/ffi.md ffi-F14): the C optimized on its own and emitted with
   the optimized code generator, beside the objects and archives that
   reach the link apart from it, kept in [cache]'s `foreign/object/` under
   [Foreign_c.key], or written to [dir] when there is no cache. None when
   [m] has no C apart. *)
let c_object ?target ?cache ?(library = false) m dir =
  match attached_c m with
  | None -> Ok no_c_files
  | Some packages -> (
      detach m;
      let packages = Foreign_c.unretained packages in
      let triple = Llvm.target_triple m in
      let key = Foreign_c.key ~library ~triple ~compiler:(compiler_identity ()) packages in
      let stem =
        Option.map (fun c -> List.fold_left Filename.concat c [ "foreign"; "object"; key ]) cache
      in
      match Option.bind stem kept_c_files with
      | Some files -> Ok files
      | None ->
          let ( let* ) = Result.bind in
          let* _, tm = target_machine ?target ~optimize:true () in
          let* c, _, apart = c_module ~library tm m packages in
          let* c =
            match c with
            | None -> Ok []
            | Some c ->
                if library then Foreign_c.drop_pie_level c;
                Result.map (fun o -> [ o ]) (emit_c tm c dir)
          in
          let* apart = write_apart dir apart in
          let files = joined { no_c_files with objects = c } apart in
          Ok (match stem with Some stem -> keep_c_files stem files | None -> files))

(* On WebAssembly, whose objects [Rewrite] does not read, [m]'s globals take
   the C names the build offers before [m] is emitted, so the C must all be
   linked into [m], as an optimized build of whole packages links it
   (docs/design/lowering.md §7). The packages still to offer after that come
   back. *)
let offer_in_module ~triple ~optimize ~link offered m =
  if not (wasm triple) then Ok offered
  else if not optimize then Error "a build for WebAssembly needs `--optimize` (docs/design/lowering.md §7)"
  else if link <> [] then Error "a build for WebAssembly links no prebuilt objects (docs/design/lowering.md §7)"
  else begin
    (* A name in the module carries no global prefix. *)
    Foreign_c.offer_globals m offered;
    Result.map (fun () -> []) (Wasm_link.place_interfaces m)
  end

(* The program's object [obj] and [c], with the objects of [link] among
   [c]'s, for the link. When the build offers the C names of the packages whose
   C prefixes [offered] holds, each object that names one of their globals is
   rewritten, [obj] in place and any other to [dir], with the C name for it, so every definition and
   reference meets under the C name, whichever build made the object
   (docs/design/ffi.md ffi-F9). *)
let offer_c_names ~library ~triple ~offered ~link m obj dir (c : c_files) =
  let global_prefix = Walks.global_prefix (Llvm.data_layout m) in
  let ( let* ) = Result.bind in
  let given i path =
    match
      let bytes = In_channel.with_open_bin path In_channel.input_all in
      let* renamed = Foreign_c.offer ~library ~triple ~global_prefix offered bytes in
      match renamed with
      | None -> Ok path
      | Some bytes ->
          (* [obj] is the build's own, and a DLL's import library takes its name. *)
          let fresh = if i = 0 then path else Filename.concat dir (Printf.sprintf "offered.%d.o" i) in
          Out_channel.with_open_bin fresh (fun oc -> output_string oc bytes);
          Ok fresh
    with
    | Ok path -> Ok path
    | Error why -> Error (Printf.sprintf "cannot give the C names of %s back: %s" path why)
    | exception Sys_error why -> Error (Diagnostic.cannot_write "an object with its C names" why)
  in
  let rec all i = function
    | [] -> Ok []
    | path :: rest ->
        let* path = given i path in
        let* rest = all (i + 1) rest in
        Ok (path :: rest)
  in
  let objects = c.objects @ link in
  if offered = [] then Ok (obj, { c with objects })
  else
    let* obj = given 0 obj in
    let* objects = all 1 objects in
    Ok (obj, { c with objects })

external emit_parts :
  Llvm.llmodule -> Llvm_target.TargetMachine.t -> string * string -> string -> int -> (string list, string) result
  = "zane_emit_parts"

(* How many parts a module is emitted in, and how many objects of parts the
   cache keeps. *)
let parts = 32
let kept_parts = 2048

(* Writes the object of [m] to [obj]. Tier 0 for an ELF target is emitted in
   parts kept in [cache] (docs/design/tiers.md tier-T13, parts_stubs.cpp), and
   [obj] is then a linker script that names them. *)
let emit_program ?cache ?tier ~offered ~triple tm m obj =
  let whole () =
    Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile obj tm;
    Ok ()
  in
  let elf = List.mem "linux" (String.split_on_char '-' triple) in
  (* A linker script cannot quote a path that holds a double quote. *)
  let named = not (String.contains (Option.value ~default:"" cache ^ obj) '"') in
  match cache with
  | Some cache when tier = Some Tiers.Tier0 && elf && offered = [] && named -> (
      let dir = Filename.concat cache "parts" in
      (* When [dir] cannot be made, each part goes beside [obj]. *)
      (try Cache.make_dirs dir with Sys_error _ | Unix.Unix_error _ -> ());
      match emit_parts m tm (dir, Filename.dirname obj) (compiler_identity ()) parts with
      | Ok [] -> whole ()
      | Ok objects ->
          Cache.trim_sometimes dir kept_parts;
          let quoted o = "\"" ^ o ^ "\"\n" in
          Out_channel.with_open_bin obj (fun oc ->
              output_string oc ("INPUT(\n" ^ String.concat "" (List.map quoted objects) ^ ")\n"));
          Ok ()
      | Error why -> Error (Printf.sprintf "cannot emit a part of the program: %s" why))
  | _ -> whole ()

(* [link] is the objects of the program's stamped dependencies, which the C
   compiler links with it (docs/design/separate-compilation.md sep-C7). [cache]
   is where the compiled runtime is kept, [Cache.dir ()] unless given, and
   [bundled] where the toolchain keeps its own, [bundled_dir ()] unless
   given. The program's C links as the objects and archives it reaches the
   link as, the archives after every object, so each member a dependency's
   object or the program's own uses is taken, and then its `system`
   libraries, before the runtime and the libraries it links with
   (docs/design/ffi.md ffi-F4). *)
let executable ?target ?(optimize = false) ?tier ?(link = []) ?(bundled = bundled_dir ()) ?(cache = Cache.dir ())
    ?(offered = []) m output =
  let libraries =
    match attached_c m with Some packages -> Foreign_c.libraries packages | None -> []
  in
  match prepare_whole ?target ~optimize ?tier ~whole:(link <> []) ~separate_c:true m with
  | Error _ as error -> error
  | Ok (triple, _, _, _) when wasm triple ->
      Error "a program for WebAssembly is an app that its host calls: build a plugin package for it, with `--library`"
  | Ok (triple, tm, whole, apart) -> (
      let cc = cc () in
      let level = level ~optimize and system = system_libraries target in
      let flags = target_flag target @ level in
      let rows = List.concat_map Foreign_c.link_library libraries in
      let deps (c : c_files) = c.objects @ c.archives @ rows in
      let args c obj runtime = flags @ [ "-o"; output; obj ] @ deps c @ [ runtime ] @ system in
      let bundled_link =
        Option.map
          (fun dir -> List.fold_left Filename.concat dir [ "link"; bundled_link_name ~triple level system ])
          bundled
      in
      (* A failure to write the temporary files is an error like any other,
         not an exception. *)
      in_work_dir @@ fun dir ->
      let obj = Filename.concat dir "program.o" in
      match
        let emitted = emit_program ?cache ?tier ~offered ~triple tm m obj in
        write_runtime dir;
        emitted
      with
      | exception Llvm_target.Error message -> cannot_write "the object file" message
      | exception Sys_error message -> cannot_write "the runtime's sources" message
      | Error _ as error -> error
      | Ok () -> (
          (* Tier 1 calls tier 0's runtime (docs/design/tiers.md tier-T5), so tier
             0 links the optimized runtime. *)
          let optimize = optimize || tier = Some Tiers.Tier0 in
          let runtime =
            if whole then empty_object ~triple tm (Filename.concat dir "runtime.o")
            else runtime_object ?bundled ?cache ~cc ~triple ?target ~optimize dir
          in
          (* The C linked into the module left its objects and archives to
             write; the C emitted apart wrote them with its own object. *)
          let c =
            Result.bind (c_object ?target ?cache m dir) (fun files ->
                Result.map (joined files) (write_apart dir apart))
          in
          let linked = Result.bind c (offer_c_names ~library:false ~triple ~offered ~link m obj dir) in
          match (runtime, linked) with
          | (Error _ as error), _ | _, (Error _ as error) -> error
          | Ok runtime, Ok (obj, c) ->
              let quick = tier = Some Tiers.Tier0 in
              link_program ~quick ?cache ?bundled:bundled_link ~libraries ~cc ~triple
                ~args:(args c obj runtime) ~deps:(deps c) ~obj ~runtime ~output dir))

(* Every definition of the Zane code in [m] hidden, before its C is linked
   in: a plugin's dynamic library offers its host its exports, which its C
   entries define (Foreign.Glue), and the symbols its C code gives itself.
   Hidden symbols still link with the program's other objects. *)
let hide_definitions m =
  let hide v =
    if (not (Llvm.is_declaration v)) && Llvm.linkage v <> Llvm.Linkage.Internal && Llvm.linkage v <> Llvm.Linkage.Private
    then Llvm.set_visibility Llvm.Visibility.Hidden v
  in
  Llvm.iter_functions hide m;
  Llvm.iter_globals hide m

(* A plugin package's dynamic library (packages.md §8.1): the program's
   module linked as a shared library, with the runtime compiled for one,
   whose start-up runs as the library is loaded (runtime/main.c), and the
   objects of [link], as [executable] links them. The C links as it does
   for an executable. *)
let dynamic_library ?target ?(optimize = false) ?(link = []) ?(bundled = bundled_dir ()) ?(cache = Cache.dir ())
    ?(offered = []) m output =
  let libraries =
    match attached_c m with Some packages -> Foreign_c.libraries packages | None -> []
  in
  hide_definitions m;
  match prepare_whole ?target ~optimize ~separate_c:true ~library:true m with
  | Error _ as error -> error
  | Ok (triple, tm, _, apart) -> (
      Foreign_c.drop_pie_level m;
      Result.bind (offer_in_module ~triple ~optimize ~link offered m) @@ fun offered ->
      let cc = cc () in
      let level = library_level ~optimize and system = library_system_libraries target in
      let flags = target_flag target @ level @ library_link triple in
      let rows = List.concat_map Foreign_c.link_library libraries in
      let deps (c : c_files) = c.objects @ c.archives @ rows in
      let args c obj runtime = flags @ [ "-o"; output; obj ] @ deps c @ [ runtime ] @ system in
      let bundled_link =
        Option.map
          (fun dir -> List.fold_left Filename.concat dir [ "link"; bundled_link_name ~triple (level @ library_link triple) system ])
          bundled
      in
      let link_into dir obj c runtime =
        if wasm triple then
          Wasm_link.component ~lld:lld_run ~libraries ~work:dir ~inputs:((obj :: deps c) @ [ runtime ]) ~output
        else
          link_program ?cache ?bundled:bundled_link ~libraries ~cc ~triple ~args:(args c obj runtime) ~deps:(deps c) ~obj
            ~runtime ~output dir
      in
      in_work_dir @@ fun dir ->
      let obj = Filename.concat dir "library.o" in
      match
        Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile obj tm;
        write_runtime dir
      with
      | exception Llvm_target.Error message -> cannot_write "the object file" message
      | exception Sys_error message -> cannot_write "the runtime's sources" message
      | () -> (
          let runtime = runtime_object ?bundled ?cache ~library:true ~cc ~triple ?target ~optimize dir in
          let c =
            Result.bind (c_object ?target ?cache ~library:true m dir) (fun files ->
                Result.map (joined files) (write_apart dir apart))
          in
          let linked = Result.bind c (offer_c_names ~library:true ~triple ~offered ~link m obj dir) in
          match (runtime, linked) with
          | (Error _ as error), _ | _, (Error _ as error) -> error
          | Ok runtime, Ok (obj, c) ->
              link_into dir obj c runtime))

(* How many tier-1 libraries the cache keeps: the newest, so an edit loop
   does not fill the disk with every version it built. *)
let kept_tiers = 32

(* [file] put at [output] whole: copied beside it and renamed into place,
   so a reader never sees half of it. *)
let install ~file ~output =
  let temporary = output ^ ".partial" in
  match
    let contents = In_channel.with_open_bin file In_channel.input_all in
    Out_channel.with_open_bin temporary (fun oc -> output_string oc contents);
    Sys.rename temporary output
  with
  | () -> Ok ()
  | exception Sys_error message ->
      (try Sys.remove temporary with Sys_error _ -> ());
      Error (Diagnostic.cannot_write output message)

(* [path] and everything in it removed, as far as the system allows. A link is
   removed itself, never what it points to. *)
let rec remove_tree path =
  match Unix.lstat path with
  | { Unix.st_kind = Unix.S_DIR; _ } -> (
      (match Sys.readdir path with
      | names -> Array.iter (fun n -> remove_tree (Filename.concat path n)) names
      | exception Sys_error _ -> ());
      try Sys.rmdir path with Sys_error _ -> ())
  | _ -> ( try Sys.remove path with Sys_error _ -> ())
  | exception Unix.Unix_error _ -> ()

(* Tier 1 of a tiered build (docs/design/tiers.md): the module made tier 1
   and linked into the shared library [output], against the C library only.
   Its files are made in `OUTPUT.work/`, which is removed after, and the
   library is renamed into place, so the program waiting for it never loads
   half of one. The library is kept in [cache]'s `tier/` under the module's
   fingerprint, the target, the C compilers and this compiler, and a later
   build of the same module takes it from there without optimizing or
   linking. *)
let shared_library ?target ?(bundled = bundled_dir ()) ?(cache = Cache.dir ()) m output =
  let work = output ^ ".work" in
  remove_tree work;
  match Cache.make_dirs work with
  | exception Sys_error message -> Error (Printf.sprintf "cannot make %s: %s" work message)
  | () ->
      Fun.protect ~finally:(fun () -> remove_tree work) @@ fun () ->
      let cc = cc () in
      let fingerprint = Tiers.fingerprint m in
      let triple = Llvm.target_triple m in
      (* A released toolchain's bundle is used only with the C compiler that
         made it, so it names that compiler without asking it. Otherwise the
         compiler of the runtime's bitcode is named too, since that
         compiler determines which of the runtime's bodies tier 1 takes. *)
      let cc_identity cache =
        match bundled with
        | Some dir -> Some ("bundled " ^ dir)
        | None ->
            let ( let* ) = Option.bind in
            let bitcode = bitcode_cc () in
            let* id = Cache.identity ~cache cc work in
            if bitcode = cc then Some id
            else
              let* b = Cache.identity ~cache bitcode work in
              Some (String.concat "\000" [ id; bitcode; b ])
      in
      (* Where tier 1 is kept in [cache] for the compilers named by [identity]. *)
      let kept_at cache identity =
        let key =
          String.concat "\000"
            ([ fingerprint; triple; cc; identity; compiler_identity (); Passes.tier1 ]
            @ (if thread_sanitizing () then [ "tsan" ] else [])
            (* The switch that rewrites tier 1 as it is prepared. *)
            @ (if Frame_scopes.on () then [ "frame-scopes" ] else [])
            @ Passes.llvm_options)
        in
        Filename.concat (Filename.concat cache "tier")
          (Digest.to_hex (Digest.string key) ^ shared_extension triple)
      in
      let kept = Option.bind cache (fun cache -> Option.map (kept_at cache) (cc_identity cache)) in
      (* Tier 1 of [m], linked into a library in [work], kept in the cache,
         and installed. *)
      let build () =
        let ( let* ) = Result.bind in
        let* triple, tm = prepare ?target ~tier:Tiers.Tier1 ~fingerprint m in
        let obj = Filename.concat work "library.o" in
        let library = Filename.concat work ("library" ^ shared_extension triple) in
        let* () =
          match
            Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile obj tm
          with
          | exception Llvm_target.Error message ->
              cannot_write "the object file" message
          | () -> Ok ()
        in
        let level = level ~optimize:true and system = shared_libraries target in
        let args = target_flag target @ level @ shared @ [ "-o"; library; obj ] @ system in
        let bundled_link =
          Option.map
            (fun dir ->
              List.fold_left Filename.concat dir
                [ "link"; bundled_link_name ~triple (shared @ level) system ])
            bundled
        in
        let* () =
          link_program ?cache ?bundled:bundled_link ~cc ~triple ~args ~deps:[] ~obj ~runtime:""
            ~output:library work
        in
        Option.iter
          (fun kept ->
            Cache.keep ~random:(Random.State.make_self_init ()) ~object_:library ~kept;
            Cache.trim (Filename.dirname kept) kept_tiers)
          kept;
        install ~file:library ~output
      in
      match kept with
      | Some kept when Sys.file_exists kept ->
          (* Taken now, it is the newest the cache holds. *)
          (try Unix.utimes kept 0. 0. with Unix.Unix_error _ -> ());
          install ~file:kept ~output
      | _ -> build ()
