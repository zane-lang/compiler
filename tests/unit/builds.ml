(* How a build keeps its compiled runtime, finds the runtime a release bundles,
   and links: through the LLD in the compiler with the command its C
   compiler gives or the release bundles, or through the C compiler. *)

open Support

(* A build compiles the runtime once for each compiler and set of flags and
   takes it from the cache after that; a cache it cannot write to costs the
   build nothing but the time. *)
let cached_runtime () =
  let module Build = Codegen__Build in
  let directory = Filename.temp_dir "zane-runtime" "" in
  Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
  let work = Filename.concat directory "work" and cache = Filename.concat directory "cache" in
  Sys.mkdir work 0o755;
  Build.write_runtime work;
  let cc = Build.cc () in
  let kept () =
    match Sys.readdir (Filename.concat cache "runtime") with
    | names -> List.filter (fun n -> Filename.check_suffix n ".o") (Array.to_list names)
    | exception Sys_error _ -> []
  in
  let host = Build.host_triple () in
  let compiled ?(triple = host) ?(optimize = false) () = Build.runtime_object ~cache ~cc ~triple ~optimize work in
  let in_cache = function
    | Ok path -> String.starts_with ~prefix:cache path
    | Error _ -> false
  in
  let first = compiled () in
  check "a runtime not yet kept is compiled" (Result.is_ok first && not (in_cache first));
  check "and kept" (List.length (kept ()) = 1);
  let second = compiled () in
  check "the same flags take it from the cache" (in_cache second);
  check "and keep no second copy" (List.length (kept ()) = 1);
  let other = compiled ~optimize:true () in
  check "other flags compile their own" (Result.is_ok other && not (in_cache other));
  check "and keep it beside the first" (List.length (kept ()) = 2);
  let elsewhere = compiled ~triple:"x86_64-unknown-linux-musl" () in
  check "another triple compiles its own, though the flags name none"
    (Result.is_ok elsewhere && not (in_cache elsewhere) && List.length (kept ()) = 3);
  let blocked = Filename.concat directory "file" in
  write_all blocked "not a directory";
  let unwritable =
    Build.runtime_object ~cache:(Filename.concat blocked "cache") ~cc ~triple:host ~optimize:false work
  in
  check "a cache that cannot be made still compiles the runtime" (Result.is_ok unwritable);
  let uncached = Build.runtime_object ~cc ~triple:host ~optimize:false work in
  check "no cache compiles the runtime" (Result.is_ok uncached && not (in_cache uncached));
  (* The build queries a C compiler's identity once, and again only once
     the file it runs has changed. *)
  if Sys.unix then begin
    let asked = Filename.concat directory "asked" and fake = Filename.concat directory "fake-cc" in
    let script extra =
      write_all fake
        (Printf.sprintf "#!/bin/sh\n[ \"$1\" = --version ] && echo asked >> %s\necho fake 1.0%s\n"
           (Filename.quote asked) extra);
      Unix.chmod fake 0o755
    in
    let times () = match read_all asked with Some s -> List.length (String.split_on_char '\n' s) - 1 | None -> 0 in
    script "";
    let first = Cache.identity ~cache fake work in
    check "a C compiler's identity is asked the first time" (first = Some "fake 1.0\n" && times () = 1);
    let again = Cache.identity ~cache fake work in
    check "and kept after that" (again = first && times () = 1);
    script " changed";
    let changed = Cache.identity ~cache fake work in
    check "a changed C compiler is asked again" (changed = Some "fake 1.0 changed\n" && times () = 2);
    check "one found nowhere has none"
      (Cache.identity ~cache "zane-no-such-compiler" work = None);
    (* A name on the path is found where the shell would run it: a file of
       the name that cannot run is passed over. *)
    let first = Filename.concat directory "first" and second = Filename.concat directory "second" in
    Sys.mkdir first 0o755;
    Sys.mkdir second 0o755;
    write_all (Filename.concat first "zane-cc") "not a program";
    write_all (Filename.concat second "zane-cc") "#!/bin/sh\n";
    Unix.chmod (Filename.concat second "zane-cc") 0o755;
    let path = Sys.getenv_opt "PATH" in
    Unix.putenv "PATH" (first ^ ":" ^ second);
    let found = Cache.located "zane-cc" in
    Unix.putenv "PATH" (Option.value ~default:"" path);
    check "a file on the path that cannot run is passed over"
      (found = Some (Filename.concat second "zane-cc"))
  end

(* A link runs the LLD in the compiler with the command the C compiler
   prints for it with `-###`, asked once for a compiler, target and flags and
   kept, with each build's own files put in: as words of their own, as
   `ld.lld` takes them, or after an option's `:`, as `lld-link` does, with the
   files a COFF link writes beside the executable named for it. A C compiler
   whose linker is not LLD links itself. *)
let linked_in_process () =
  if Sys.unix then begin
    let module Build = Codegen__Build in
    let directory = Filename.temp_dir "zane-link" "" in
    Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
    let cache = Filename.concat directory "cache" and work = Filename.concat directory "work" in
    Sys.mkdir work 0o755;
    let asked = Filename.concat directory "asked" in
    let fake ?(links = true) name linker =
      let path = Filename.concat directory name in
      write_all path
        (Printf.sprintf
           "#!/bin/sh\n\
            case \" $* \" in *' -### '*|*' -print-search-dirs '*) ;; *' --version '*) echo fake 1.0; exit 0;; *) exit %d;; esac\n\
            echo asked >> %s\n\
            %s >&2\n"
           (if links then 0 else 1)
           (Filename.quote asked) linker);
      Unix.chmod path 0o755;
      path
    in
    let times () = match read_all asked with Some s -> List.length (String.split_on_char '\n' s) - 1 | None -> 0 in
    let args ~obj ~runtime ~output = [ "-O0"; "-o"; output; obj; "-lm"; runtime ] in
    let command cc ~obj ~runtime ~output =
      match Build.link_command ~cache ~cc ~triple:"t" ~args:(args ~obj ~runtime ~output) ~obj ~runtime ~output work with
      | Build.Lld { command; _ } -> Some command
      | Build.Cc _ -> None
    in
    let elf =
      fake "elf-cc"
        {|printf 'clang version 1\n'; printf ' "/x/ld.lld" "-z" "now"'; for a; do [ "$a" = -### ] || printf ' "%s"' "$a"; done; printf '\n'|}
    in
    let first = command elf ~obj:"/w1/program.o" ~runtime:"/r/runtime.o" ~output:"out one" in
    check "an ELF link is LLD's, as the C compiler prints it"
      (first = Some [ "ld.lld"; "-z"; "now"; "-O0"; "-o"; "out one"; "/w1/program.o"; "-lm"; "/r/runtime.o" ]
      && times () = 1);
    let second = command elf ~obj:"/w2/program.o" ~runtime:"/r/runtime.o" ~output:"two" in
    check "and is kept, with the next build's files put in"
      (second = Some [ "ld.lld"; "-z"; "now"; "-O0"; "-o"; "two"; "/w2/program.o"; "-lm"; "/r/runtime.o" ]
      && times () = 1);
    let coff =
      fake "coff-cc"
        {|for a; do case "$a" in -o) out=1;; -###|-O0|-lm) ;; *) if [ -n "$out" ]; then o="$a"; out=; else objs="$objs $a"; fi;; esac; done; s="${o%.exe}"; echo "lld-link -MLLVM:-float-abi=hard -OUT:$o -PDB:$s.pdb -PDBALTPATH:$(basename "$s").pdb -IMPLIB:./$s.lib$objs"|}
    in
    ignore (command coff ~obj:"/w1/program.o" ~runtime:"/r/runtime.o" ~output:"hello.exe");
    let again = command coff ~obj:"/w2/program.o" ~runtime:"/r/runtime.o" ~output:"/b/bye.exe" in
    check "a COFF link names its files after an option's colon, and drops LLVM's options"
      (again
      = Some
          [ "lld-link"; "-OUT:/b/bye.exe"; "-PDB:/b/bye.pdb"; "-PDBALTPATH:bye.pdb"; "-IMPLIB:/b/bye.lib"; "/w2/program.o"; "/r/runtime.o" ]);
    let gnu = fake "gnu-cc" {|printf ' "/usr/bin/ld" "-o" "x"\n'|} in
    let before = times () in
    check "a linker that is not LLD links as a program of its own"
      (command gnu ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"x" = None);
    check "and is asked about once, plainly and for LLD"
      (command gnu ~obj:"/w2/program.o" ~runtime:"/r/runtime.o" ~output:"y" = None && times () = before + 2);
    let said = Buffer.create 64 in
    let linked ?(lld = fun _ -> Error "lld: error: stale\n") cc ~output =
      Buffer.clear said;
      let obj = "/w/program.o" and runtime = "/r/runtime.o" in
      Build.link_program ~cache ~lld ~say:(Buffer.add_string said) ~cc ~triple:"t" ~deps:[]
        ~args:(args ~obj ~runtime ~output) ~obj ~runtime ~output work
    in
    let warned () =
      String.starts_with ~prefix:"zanec: warning:" (Buffer.contents said)
      && String.ends_with ~suffix:"lld: error: stale\n" (Buffer.contents said)
    in
    let before = times () in
    check "a kept command LLD fails on, where the C compiler links, is warned of"
      (Result.is_ok (linked elf ~output:"three") && warned ());
    check "and asked for again"
      (command elf ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"three" <> None
      && times () = before + 1);
    let echoing =
      {|printf ' "/x/ld.lld"'; for a; do [ "$a" = -### ] || printf ' "%s"' "$a"; done; printf '\n'|}
    in
    let fresh = fake "fresh-cc" echoing in
    check "a command just asked for that LLD fails on is warned of"
      (Result.is_ok (linked fresh ~output:"four") && warned ());
    let before = times () in
    check "and the C compiler links from then on"
      (command fresh ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"four" = None && times () = before);
    let stubs =
      "ld64.lld: error: could not load TAPI file at /sdk/usr/lib/system/libcache.tbd: malformed file\n\
       /sdk/usr/lib/system/libcache.tbd:4:20: error: unknown architecture\n\
      \                   arm64e.x1-macos, arm64e.x1-maccatalyst ]\n"
    in
    let unreadable = fake "unreadable-cc" echoing in
    let linked_unreadable = linked ~lld:(fun _ -> Error stubs) unreadable ~output:"stubs" in
    check "a link LLD fails on only for the SDK's stubs it cannot read is noted in one line, not warned of"
      (Result.is_ok linked_unreadable
      && String.starts_with ~prefix:"zanec: note: the built-in LLD cannot read this macOS SDK's library stubs"
           (Buffer.contents said)
      && List.length (String.split_on_char '\n' (Buffer.contents said)) = 2);
    let before = times () in
    check "and the C compiler links from then on"
      (command unreadable ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"stubs" = None
      && times () = before);
    check "the stubs' missing re-exports are theirs, but an error of LLD's own is not"
      (Build.unreadable_stubs (stubs ^ "ld64.lld: error: unable to locate re-export with install name /usr/lib/x.dylib\n")
      && not (Build.unreadable_stubs (stubs ^ "ld64.lld: error: duplicate symbol: _main\n")));
    check "a system library newer than the oldest macOS is not warned of"
      (Build.without_system_version_warnings
         "ld64.lld: warning: /usr/lib/system/libsystem_kernel.dylib has version 27.2.0, which is newer than \
          target minimum of 13.0.0\n\
          ld64.lld: warning: /System/Library/Frameworks/F.framework/F has version 27.2.0, which is newer than \
          target minimum of 13.0.0\n\
          ld64.lld: warning: /opt/lib/libmine.dylib has version 27.2.0, which is newer than target minimum of \
          13.0.0\n\
          ld64.lld: warning: something else\n"
      = "ld64.lld: warning: /opt/lib/libmine.dylib has version 27.2.0, which is newer than target minimum of \
         13.0.0\n\
         ld64.lld: warning: something else\n");
    let failing = fake ~links:false "failing-cc" echoing in
    let before = times () in
    check "a program neither links is an error, and not warned of"
      (Result.is_error (linked failing ~output:"five") && Buffer.length said = 0);
    check "and its command is kept"
      (command failing ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"five" <> None && times () = before + 1);
    let unfound _ = Error "ld.lld: error: unable to find library -lzane_gone\n" in
    let libraries =
      [
        { Codegen__Foreign_c.name = "zane"; framework = false; row = "row 1 of `link` in `package.coda`" };
        { name = "zane_gone"; framework = false; row = "row 2 of `link` in `package.coda`" };
      ]
    in
    check "each linker's wording for a framework it cannot find is read"
      (List.for_all
         (fun text -> Build.unfound_library ~framework:true text "Cocoa")
         [
           "error: unable to find framework 'Cocoa'. searched paths:";
           "ld: framework 'Cocoa' not found";
           "ld: framework not found Cocoa";
           "ld64.lld: error: framework not found for -framework Cocoa";
         ]
      && not (Build.unfound_library ~framework:true "ld: framework not found CocoaTouch" "Cocoa"));
    check "a name does not end at an `@`, which a `system` row may hold"
      (not (Build.unfound_library ~framework:true "ld: framework not found Foo@2" "Foo")
      && not (Build.unfound_library ~framework:false "ld: cannot find -lfoo@2" "foo")
      && Build.unfound_library ~framework:false "ld: cannot find -lfoo@2" "foo@2");
    check "a framework links by its name, and a library after `-l`"
      (List.concat_map Codegen__Foreign_c.link_library [ { Codegen__Foreign_c.name = "Cocoa"; framework = true; row = "" }; List.hd libraries ]
      = [ "-framework"; "Cocoa"; "-lzane" ]);
    let obj = "/w/program.o" and runtime = "/r/runtime.o" and output = "six" in
    let unfinding = Filename.concat directory "unfinding-cc" in
    write_all unfinding
      "#!/bin/sh\n\
       case \" $* \" in *' -### '*|*' -print-search-dirs '*) ;; *' --version '*) echo fake 1.0; exit 0;; *) echo 'ld: cannot find -lzane_gone' >&2; exit 1;; esac\n";
    Unix.chmod unfinding 0o755;
    let missing cc =
      Build.link_program ~cache ~lld:unfound ~say:(Buffer.add_string said) ~libraries ~cc ~triple:"t" ~deps:[]
        ~args:(args ~obj ~runtime ~output) ~obj ~runtime ~output work
    in
    check "a `system` library neither link finds is an error naming its row, not a row whose name begins it"
      (missing unfinding
      = Error
          "row 2 of `link` in `package.coda` names the system library `zane_gone`, which the linker cannot find for the \
           build's target (ffi.md §2.4)");
    check "but not when the C compiler fails for another reason, which its own error shows"
      (match missing failing with
      | Error e -> String.starts_with ~prefix:"`" e && not (String.starts_with ~prefix:"row" e)
      | Ok () -> false);
    check "and each linker's way of saying so is read"
      (List.for_all
         (fun text -> Build.unfound_library ~framework:false text "m")
         [
           "unable to find library -lm";
           "ld: library not found for -lm";
           "ld: cannot find -lm: No such file";
           "error: unable to find dynamic system library 'm' using strategy 'paths_first'";
           "error: unable to find dynamic system library \"m\" using strategy paths_first";
         ]
      && not (Build.unfound_library ~framework:false "cannot find -lmx" "m")
      && not (Build.unfound_library ~framework:false "unable to find dynamic system library \"mx\"" "m"));
    let quiet = Switches.with_values [ Switches.set Switches.verbose (Some "1") ] (fun () -> linked gnu ~output:"x") in
    check "ZANE_VERBOSE says why the C compiler links"
      (Result.is_ok quiet && Buffer.contents said = Printf.sprintf "zanec: `%s` links: its linker is not LLD\n" gnu);
    check "and is quiet when LLD links"
      (Result.is_ok (linked ~lld:(fun _ -> Ok ()) elf ~output:"six") && Buffer.length said = 0);
    let gcc =
      fake "gcc-cc"
        {|printf ' /usr/libexec/gcc/13/collect2 -plugin /p/lto.so -plugin-opt=-pass-through=-lgcc -m elf_x86_64'; for a; do [ "$a" = -### ] || printf ' %s' "$a"; done; printf '\n'|}
    in
    check "GCC's collect2 runs as ld.lld, without its LTO plugin"
      (command gcc ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"g"
      = Some [ "ld.lld"; "-m"; "elf_x86_64"; "-O0"; "-o"; "g"; "/w/program.o"; "-lm"; "/r/runtime.o" ]);
    let system_ld =
      fake "ld-cc"
        {|case " $* " in *' -fuse-ld=lld '*) l=/u/ld.lld;; *) l=/usr/bin/ld;; esac; printf ' "%s"' "$l"; for a; do case "$a" in -###|-fuse-ld=lld) ;; *) printf ' "%s"' "$a";; esac; done; printf '\n'|}
    in
    check "a C compiler with another linker is asked for LLD's command"
      (command system_ld ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"s"
      = Some [ "ld.lld"; "-O0"; "-o"; "s"; "/w/program.o"; "-lm"; "/r/runtime.o" ]);
    let zig = Filename.concat directory "zig" in
    List.iter (fun d -> Sys.mkdir d 0o755)
      (List.map (List.fold_left Filename.concat zig) [ []; [ "lib" ]; [ "lib"; "libc" ]; [ "lib"; "libc"; "darwin" ] ]);
    let tbd = List.fold_left Filename.concat zig [ "lib"; "libc"; "darwin"; "libSystem.tbd" ] in
    write_all tbd "--- !tapi-tbd\n";
    let macos =
      fake "macos-cc"
        (Printf.sprintf
           {|case " $* " in *' -print-search-dirs '*) echo "programs: =/nowhere:%s"; exit 0;; esac; printf 'zig ld -dynamic -e _main'; for a; do [ "$a" = -### ] || printf ' %%s' "$a"; done; printf ' -lSystem\n'|}
           zig)
    in
    check "Zig's Mach-O linker runs as ld64.lld, with Zig's libSystem"
      (match
         Build.link_command ~cache ~cc:macos ~triple:"arm64-apple-macosx"
           ~args:(args ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"m")
           ~obj:"/w/program.o" ~runtime:"/r/runtime.o" ~output:"m" work
       with
      | Build.Lld { command; _ } ->
          command
          = [ "ld64.lld"; "-arch"; "arm64"; "-dynamic"; "-e"; "_main"; "-O0"; "-o"; "m"; "/w/program.o"; "-lm"; "/r/runtime.o"; tbd ]
      | Build.Cc _ -> false);
    check "clang's quoted words and zig's plain ones are both read"
      (Build.words {| "/a b/ld.lld" "-o" "x\"y"|} = [ "/a b/ld.lld"; "-o"; {|x"y|} ]
      && Build.words "ld.lld -o out a.o" = [ "ld.lld"; "-o"; "out"; "a.o" ])
  end

(* A released toolchain's own runtimes are found by the triple a build is
   for and whether it optimizes, whichever spelling of the target it was
   given, and before the cache; any other build compiles its own. *)
let bundled_runtime () =
  let module Build = Codegen__Build in
  let directory = Filename.temp_dir "zane-bundled" "" in
  Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
  let work = Filename.concat directory "work"
  and bundled = Filename.concat directory "bundled"
  and cache = Filename.concat directory "cache" in
  Sys.mkdir work 0o755;
  Build.write_runtime work;
  let host = Build.host_triple () in
  (* The triple as a build reads it, in LLVM's normal form: Windows's host
     is spelled as `zig cc` spells it. *)
  let normal = Build.normalize_triple host in
  let bundle optimize = Build.bundle_runtime ~target:host ~optimize bundled in
  check "a runtime is bundled" (Result.is_ok (bundle false));
  check "into a directory made for it"
    (List.sort compare (List.map Filename.extension (Array.to_list (Sys.readdir bundled))) = [ ""; ".o"; ".o" ]);
  let cc = Build.cc () in
  let found ?target ?(triple = normal) ?library ~optimize () =
    match Build.runtime_object ~bundled ~cache ?library ~cc ~triple ?target ~optimize work with
    | Ok path -> String.starts_with ~prefix:bundled path
    | Error _ -> false
  in
  check "a build for the host links the bundled runtime" (found ~optimize:false ());
  check "as does one naming the host as its target" (found ~target:host ~optimize:false ());
  check "a dynamic library links the library runtime bundled beside it"
    (Cgt.Ref32.library := true;
     Fun.protect ~finally:(fun () -> Cgt.Ref32.library := false) (found ~library:true ~optimize:false));
  check "and the cache is left alone" (not (Sys.file_exists cache));
  check "an optimized build compiles its own" (not (found ~optimize:true ()));
  check "as does a build for another triple" (not (found ~triple:"x86_64-unknown-linux-musl" ~optimize:false ()));
  check "an optimized runtime is bundled beside the other" (Result.is_ok (bundle true));
  check "and is linked by an optimized build" (found ~optimize:true ());
  check "with its bitcode, which this LLVM reads"
    (Build.with_runtime_bitcode ~bundled ~cc ~triple:normal (function
       | Some path -> String.starts_with ~prefix:bundled path && Codegen__Runtime_bodies.readable path
       | None -> false));
  (* Each runtime is bundled with the command that links a program with
     it, which a build runs with its own files and its dependencies'. *)
  let linked = ref [] in
  let lld command =
    linked := command;
    Ok ()
  in
  let level = Build.level ~optimize:false and system = Build.system_libraries None in
  let command = List.fold_left Filename.concat bundled [ "link"; Build.bundled_link_name ~triple:normal level system ] in
  let obj = Filename.concat work "program.o" and runtime = "/r/runtime.o" and output = Filename.concat work "out" in
  check "its link is bundled with it"
    (Result.is_ok
       (Build.link_program ~bundled:command ~lld ~cc:"false" ~triple:normal ~args:[] ~deps:[ "/d/dep.o" ] ~obj ~runtime
          ~output work)
    && Sys.file_exists command);
  let rec after_obj = function o :: d :: _ when o = obj -> d = "/d/dep.o" | _ :: rest -> after_obj rest | [] -> false in
  let bundled_files =
    List.filter (String.starts_with ~prefix:(Filename.concat bundled "link/files/")) !linked
  in
  check "and a build runs it with its own files, its dependencies' after its object"
    (let named file = List.exists (fun w -> w = file || snd (Build.option_split w) = file) !linked in
     (* A COFF link names its output after an option's `:`, `-out:`. *)
     named output && named runtime && after_obj !linked);
  check "and the files the link takes from the bundle"
    (bundled_files <> [] && List.for_all Sys.file_exists bundled_files);
  check "and so is the link of a plugin's dynamic library, with the runtime compiled for one"
    (Sys.file_exists
       (List.fold_left Filename.concat bundled
          [
            "link";
            Build.bundled_link_name ~triple:normal
              (Build.library_level ~optimize:false @ Build.library_link normal)
              (Build.library_system_libraries None);
          ]));
  let refused = Build.bundle_runtime ~target:"i386-unknown-linux-gnu" ~optimize:false bundled in
  check "a target the compiler does not build for is refused" (Result.is_error refused)

(* A packaged LLVM's default triple is spelled as a build naming the same
   machine spells it, so a host build finds the runtimes a release bundles. *)
let host_spelling () =
  let module Build = Codegen__Build in
  let spelled = Build.spelled_as_target in
  check "conda-forge's Linux vendor is read as unknown" (spelled "x86_64-conda-linux-gnu" = "x86_64-unknown-linux-gnu");
  check "its Apple Silicon macOS as aarch64-macos" (spelled "arm64-apple-darwin20.0.0" = "aarch64-macos");
  check "its Intel macOS as x86_64-macos" (spelled "x86_64-apple-darwin13.4.0" = "x86_64-macos");
  check "and so as the bundle names it"
    (Build.normalize_triple (spelled "arm64-apple-darwin20.0.0") = Build.normalize_triple "aarch64-macos");
  check "another triple is kept" (spelled "aarch64-unknown-linux-gnu" = "aarch64-unknown-linux-gnu")

(* A compiler in a released toolchain's layout links with the toolchain's
   own `zig cc` and its runtimes, unless the environment names another C
   compiler or `zig`; a compiler outside the layout gets [None]. *)
let released_toolchain () =
  let module Build = Codegen__Build in
  let directory = Filename.temp_dir "zane-release" "" in
  Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
  let root = Filename.concat directory "toolchain with spaces" in
  let bin = Filename.concat root "bin" in
  Sys.mkdir root 0o755;
  Sys.mkdir bin 0o755;
  let executable = Filename.concat bin "zanec" in
  check "a compiler outside a release is told nothing" (Build.released ~executable ~cc:None ~zig:None = None);
  Out_channel.with_open_bin (Filename.concat root "toolchain.coda") (fun oc -> output_string oc "commit x\n");
  let zig_cc = Filename.concat bin (if Sys.win32 then "zig-cc.cmd" else "zig-cc")
  and runtimes = Filename.concat (Filename.concat root "share") "runtime" in
  check "a released compiler links with its toolchain's zig cc and runtimes"
    (Build.released ~executable ~cc:None ~zig:None = Some { zig_cc = Some zig_cc; runtimes = Some runtimes });
  check "as does Linux's loader, in lib/ beside bin/"
    (Build.released ~executable:(Filename.concat (Filename.concat root "lib") "ld-linux-x86-64.so.2") ~cc:None ~zig:None
    = Some { zig_cc = Some zig_cc; runtimes = Some runtimes });
  check "another zig takes the runtimes, which only the toolchain's made"
    (Build.released ~executable ~cc:None ~zig:(Some "/other/zig") = Some { zig_cc = Some zig_cc; runtimes = None });
  check "another C compiler takes both"
    (Build.released ~executable ~cc:(Some "cc") ~zig:None = Some { zig_cc = None; runtimes = None });
  check "and runtimes the environment names are not a release's"
    (Switches.with_values [ Switches.set Switches.runtime_objects (Some "/inherited") ] (fun () ->
         Build.released ~executable ~cc:None ~zig:None)
    = Some { zig_cc = Some zig_cc; runtimes = Some runtimes })

(* An app's interface leaves its memory for a custom section of the module,
   and is no longer among the globals LLVM keeps; a module without one is
   refused. A build finds the files for WebAssembly where `ZANE_WASM` names
   them, and a compiler outside a release has none without it. *)
let wasm_apps () =
  let module Wasm = Codegen__Wasm_link in
  let refused = function Error message -> contains message | Ok _ -> fun _ -> false in
  let place ir =
    let context = Llvm.create_context () in
    Fun.protect ~finally:(fun () -> Llvm.dispose_context context) @@ fun () ->
    let m = Llvm_irreader.parse_ir context (Llvm.MemoryBuffer.of_string ir) in
    Result.map (fun () -> Llvm.string_of_llmodule m) (Wasm.place_interfaces m)
  in
  (match
     place
       {|@kept = internal constant i8 1
@interface = internal constant [3 x i8] c"\00ab", section "component-type:clock"
@llvm.used = appending global [2 x ptr] [ptr @interface, ptr @kept], section "llvm.metadata"|}
   with
  | Error message -> check message false
  | Ok text ->
      check "an app's interface is in a custom section" (contains text {|!{!"component-type:clock", !"\00ab"}|});
      check "and no longer in its memory" (not (contains text "@interface"));
      check "where another kept global stays" (contains text "[1 x ptr] [ptr @kept]"));
  check "an app without an interface is refused" (refused (place "@kept = internal constant i8 1") "component-type:NAME");
  let given dir = Switches.with_values [ Switches.set Switches.wasm_files dir ] Wasm.files in
  check "ZANE_WASM names the files for WebAssembly" (given (Some "/files") = Ok "/files");
  check "from any directory, when it is relative" (given (Some "files") = Ok (Filename.concat (Sys.getcwd ()) "files"));
  check "without which a compiler outside a release has none" (refused (given None) "`ZANE_WASM`")

(* An optimized build takes the bodies of the runtime's functions it calls
   from the runtime's bitcode, compiled once for each C compiler and kept;
   a C compiler that makes none is asked once. A body is kept only where
   copying it into the program behaves as calling the runtime's does. *)
let runtime_bodies () =
  let module Build = Codegen__Build in
  let module Bodies = Codegen__Runtime_bodies in
  let directory = Filename.temp_dir "zane-bodies" "" in
  Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
  let cache = Filename.concat directory "cache" in
  let triple = Build.host_triple () in
  let bitcode ~cc = Build.with_runtime_bitcode ~cache ~cc ~triple Fun.id in
  match bitcode ~cc:(Build.cc ()) with
  | None -> check "the C compiler makes bitcode this LLVM reads" false
  | Some path ->
      check "the runtime's bitcode is kept in the cache" (String.starts_with ~prefix:cache path);
      check "and taken from it after" (bitcode ~cc:(Build.cc ()) = Some path);
      if not Sys.win32 then begin
        let cc = Filename.concat directory "cc" and asked = Filename.concat directory "asked" in
        (* A C compiler that makes no bitcode, and counts the times it is asked. *)
        write_all cc
          (Printf.sprintf
             "#!/bin/sh
[ \"$1\" = --version ] && { echo plain; exit 0; }
echo >> %s
exit 1
"
             (Filename.quote asked));
        Unix.chmod cc 0o755;
        let times () = List.length (String.split_on_char '\n' (In_channel.with_open_bin asked In_channel.input_all)) in
        check "a C compiler that makes no bitcode gives none" (bitcode ~cc = None);
        let first = times () in
        check "and is asked once" (bitcode ~cc = None && times () = first);
        (* One that makes bitcode a newer LLVM wrote, which this one cannot read. *)
        let newer = Filename.concat directory "newer-cc" in
        write_all newer
          "#!/bin/sh\n[ \"$1\" = --version ] && { echo newer; exit 0; }\n\
           while [ \"$1\" != -o ]; do shift; done; printf 'BC\\300\\336ZZZZZZZZ' > \"$2\"\n";
        Unix.chmod newer 0o755;
        check "a C compiler whose bitcode this LLVM cannot read gives none" (bitcode ~cc:newer = None);
        check "the bitcode's own C compiler is the one ZANE_BITCODE_CC names"
          (Switches.with_values [ Switches.set Switches.bitcode_cc (Some newer) ] Build.bitcode_cc = newer);
        check "and the C compiler otherwise" (Build.bitcode_cc () = Build.cc ())
      end;
      let unreadable = Filename.concat directory "unreadable.bc" in
      write_all unreadable ("BC\xc0\xde" ^ String.make 64 '\x5a');
      check "bitcode this LLVM cannot read is none, and the build goes on" (not (Bodies.readable unreadable));
      let ctx = Llvm.create_context () in
      let names =
        match Bodies.read ctx path with
        | None -> []
        | Some rt ->
            let names =
              Llvm.fold_left_functions
                (fun acc f -> if Llvm.is_declaration f || Bodies.internal f then acc else Llvm.value_name f :: acc)
                [] rt
            in
            Llvm.dispose_module rt;
            names
      in
      (* A module calling every function the runtime defines, given what
         a build of it would take. *)
      let taken ~tiered =
        let m = Llvm.create_module ctx "program" in
        let t = Llvm.function_type (Llvm.void_type ctx) [||] in
        List.iter (fun name -> ignore (Llvm.declare_function name t m)) names;
        check "the bodies are linked in" (Bodies.add ~tiered path m);
        m
      in
      let body m name = Option.fold ~none:false ~some:(fun f -> not (Llvm.is_declaration f)) (Llvm.lookup_function name m) in
      let m = taken ~tiered:false in
      check "a body is kept" (body m "zane_defer");
      check "as one LLVM may inline, the runtime's own still linked"
        (Llvm.linkage (Option.get (Llvm.lookup_function "zane_defer" m)) = Llvm.Linkage.Available_externally);
      check "a body that keeps the runtime's own state is not" (not (body m "zane_output"));
      check "nor one that calls a function never inlined" (not (body m "zane_list_push"));
      check "nor a cold one" (not (body m "zane_hold"));
      check "no body kept protects the stack"
        (Llvm.fold_left_functions
           (fun ok f -> ok && (Llvm.is_declaration f || not (Bodies.marked f Bodies.protections)))
           true m);
      check "and the runtime's variables are declared, a thread's read at a fixed offset"
        (Llvm.fold_left_globals
           (fun ok g ->
             ok
             && (Bodies.internal g || Llvm.is_declaration g)
             && ((not (Llvm.is_thread_local g)) || Llvm.thread_local_mode g = Llvm.ThreadLocalMode.InitialExec))
           true m);
      Cgt.Ref32.library := true;
      let l = Fun.protect ~finally:(fun () -> Cgt.Ref32.library := false) (fun () -> taken ~tiered:false) in
      check "a dynamic library's look a thread's variables up, as its own"
        (Llvm.fold_left_globals
           (fun ok g ->
             ok
             && (Bodies.internal g
                || (not (Llvm.is_thread_local g))
                || (Llvm.thread_local_mode g = Llvm.ThreadLocalMode.GeneralDynamic && Llvm.visibility g = Llvm.Visibility.Hidden)))
           true l);
      Llvm.dispose_module l;
      let outside v = Bodies.foreign v && not (List.mem (Llvm.value_name v) names) in
      let calls_out m =
        Llvm.fold_left_functions
          (fun out f -> out || ((not (Llvm.is_declaration f)) && List.exists outside (fst (Bodies.uses f))))
          false m
      in
      check "a build calls the C library from a body it keeps" (calls_out m);
      Llvm.dispose_module m;
      let m = taken ~tiered:true in
      check "a tiered one keeps no body that does" (body m "zane_defer" && not (calls_out m));
      Llvm.dispose_module m;
      (* A program that links no runtime object takes the whole runtime. *)
      let whole ~exported =
        let m = Llvm.create_module ctx "program" in
        let t = Llvm.function_type (Llvm.void_type ctx) [||] in
        ignore (Llvm.declare_function "zane_defer" t m);
        check "the whole runtime is linked in" (Bodies.whole ~exported path m);
        m
      in
      let defined m name = Option.get (Llvm.lookup_function name m) in
      let m = whole ~exported:false in
      check "with every body, the stateful and the cold ones too"
        (List.for_all (body m) [ "zane_defer"; "zane_output"; "zane_list_push"; "zane_hold" ]);
      check "each the program's own"
        (Llvm.linkage (defined m "zane_output") = Llvm.Linkage.Internal
        && Llvm.linkage (defined m "main") = Llvm.Linkage.External);
      check "and a thread's variables at their offsets in the executable"
        (Llvm.thread_local_mode (Option.get (Llvm.lookup_global "zane_self" m)) = Llvm.ThreadLocalMode.LocalExec);
      Llvm.dispose_module m;
      let m = whole ~exported:true in
      check "other objects linked with it reach the runtime, which the program does not export"
        (Llvm.linkage (defined m "zane_output") = Llvm.Linkage.External
        && Llvm.visibility (defined m "zane_output") = Llvm.Visibility.Hidden);
      Llvm.dispose_module m;
      Llvm.dispose_context ctx

(* LLD links a macOS program with an SDK whose stubs list an architecture its
   LLVM does not know, `arm64e.x1`, which the macOS 27.2 SDK's do: the stub
   the program names re-exports one that re-exports another, as `libSystem`
   does `/usr/lib/system`'s. An architecture that is no variant of `arm64e` is
   still an error. *)
let unknown_architecture_stubs () =
  let module Build = Codegen__Build in
  let module Sdk_stubs = Codegen__Sdk_stubs in
  check "a variant of arm64e is read as arm64_32, and nothing else is changed"
    (Sdk_stubs.without_variants
       "targets: [ arm64-macos, arm64e-macos, arm64e.x1-macos,\n  arm64e.x1-maccatalyst ]\nsymbols: [ _arm64e.x1-a, arm64e.x1-a, 'targets:arm64e.x1-b' ]\nuuids:\n  - target: arm64e.x1-macos\n"
    = "targets: [ arm64-macos, arm64e-macos, arm64_32-macos,\n  arm64_32-maccatalyst ]\nsymbols: [ _arm64e.x1-a, arm64e.x1-a, 'targets:arm64e.x1-b' ]\nuuids:\n  - target: arm64_32-macos\n");
  let directory = Filename.temp_dir "zane-stubs" "" in
  Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
  let file name = List.fold_left Filename.concat directory (String.split_on_char '/' name) in
  List.iter (fun d -> Sys.mkdir (file d) 0o755) [ "sdk"; "sdk/usr"; "sdk/usr/lib"; "sdk/usr/lib/system" ];
  let stub ?(variant = "arm64e.x1") ?reexports ~symbol name =
    let targets = Printf.sprintf "[ x86_64-macos, arm64-macos, arm64e-macos,\n    %s-macos, %s-maccatalyst ]" variant variant in
    let reexported =
      match reexports with
      | Some library ->
          Printf.sprintf "reexported-libraries:\n  - targets: %s\n    libraries: [ '/usr/lib/system/%s.dylib' ]\n" targets library
      | None -> ""
    in
    write_all (file (Printf.sprintf "sdk/usr/lib/%s.tbd" name))
      (Printf.sprintf
         "--- !tapi-tbd\ntbd-version: 4\ntargets: %s\ninstall-name: '/usr/lib/%s.dylib'\ncurrent-version: 1\n%sexports:\n  \
          - targets: %s\n    symbols: [ %s ]\n  - targets: [ %s-macos ]\n    symbols: [ _variant_only ]\n...\n"
         targets name reexported targets symbol variant)
  in
  stub "libSystem.B" ~reexports:"libouter" ~symbol:"dyld_stub_binder";
  stub "system/libouter" ~reexports:"libinner" ~symbol:"_outer";
  stub "system/libinner" ~symbol:"_inner";
  let output = file "program" in
  (* A program whose `main` calls [symbol], linked for arm64. *)
  let link symbol =
    let obj = file "program.o" in
    let ctx = Llvm.create_context () in
    let m = Llvm.create_module ctx "program" in
    let ty = Llvm.function_type (Llvm.i32_type ctx) [||] in
    let callee = Llvm.declare_function symbol ty m in
    let main = Llvm.define_function "main" ty m in
    let b = Llvm.builder_at_end ctx (Llvm.entry_block main) in
    ignore (Llvm.build_ret (Llvm.build_call ty callee [||] "" b) b);
    (match Build.prepare ~target:"arm64-apple-macosx13.0.0" m with
    | Ok (_, tm) -> Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile obj tm
    | Error e -> check ("an object for macOS: " ^ e) false);
    Llvm.dispose_module m;
    Codegen__Contexts.dispose ctx;
    Build.lld_run
      [
        "ld64.lld"; "-arch"; "arm64"; "-platform_version"; "macos"; "13.0.0"; "27.2.0"; "-syslibroot"; file "sdk"; "-o";
        output; obj; file "sdk/usr/lib/libSystem.B.tbd";
      ]
  in
  let on_disk () =
    List.map
      (fun name -> read_all (file (Printf.sprintf "sdk/usr/lib/%s.tbd" name)))
      [ "libSystem.B"; "system/libouter"; "system/libinner" ]
  in
  let untouched = on_disk () in
  let linked = link "inner" in
  check
    (Printf.sprintf "LLD links with stubs that list arm64e.x1%s" (match linked with Error e -> ": " ^ e | Ok () -> ""))
    (linked = Ok () && Sys.file_exists output);
  check "and the SDK's own files are left as they are"
    (on_disk () = untouched);
  check "a symbol only arm64e.x1 has is undefined for arm64"
    (match link "variant_only" with
    | Error text -> Codegen__Link_errors.holds "undefined symbol: _variant_only" text
    | Ok () -> false);
  stub "system/libinner" ~variant:"future64" ~symbol:"_inner";
  check "an architecture that is no variant of arm64e is still reported"
    (match link "inner" with Error text -> Codegen__Link_errors.holds "unknown architecture" text | Ok () -> false);
  check "and LLD can run again" !Build.lld_usable

(* An error LLD cannot go on from, such as a corrupt object's, ends the link
   and comes back to the build, which links through the C compiler then;
   it does not end the compiler. Last of the tests that run LLD, since LLD
   cannot run again in a process after it. *)
let fatal_link () =
  let module Build = Codegen__Build in
  let directory = Filename.temp_dir "zane-fatal" "" in
  Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
  let obj = Filename.concat directory "program.o" in
  let ctx = Llvm.create_context () in
  let m = Llvm.create_module ctx "program" in
  Result.iter
    (fun (_, tm) -> Llvm_target.TargetMachine.emit_to_file m Llvm_target.CodeGenFileType.ObjectFile obj tm)
    (Build.prepare m);
  Llvm.dispose_module m;
  Llvm.dispose_context ctx;
  match read_all obj with
  | Some text when String.starts_with ~prefix:"\127ELF\002" text ->
      (* The section headers, by the 64-bit ELF header's e_shoff, past the
         end of the file. *)
      let bytes = Bytes.of_string text in
      Bytes.fill bytes 0x28 8 '\255';
      write_all obj (Bytes.to_string bytes);
      check "a fatal error in LLD comes back from the link"
        (match Build.lld_run [ "ld.lld"; "-o"; Filename.concat directory "out"; obj ] with
        | Error text -> text <> ""
        | Ok () -> false)
  | _ -> ()

(* `--object OUT` writes the objects of the package's C sources holding
   assembly beside `OUT`, as `STEM.c.N.o`, and removes those an earlier
   build left there, so a release carries only its own
   (docs/design/ffi.md ffi-F15). *)
let assembled_beside () =
  let module Build = Codegen__Build in
  let directory = Filename.temp_dir "zane-beside" "" in
  Fun.protect ~finally:(fun () -> remove_tree directory) @@ fun () ->
  let output = Filename.concat directory "math.o" in
  let file name = Filename.concat directory name in
  let write name = Out_channel.with_open_bin (file name) (fun oc -> output_string oc "old") in
  List.iter write [ "math.c.0.o"; "math.c.1.o"; "math.c.2.o"; "math.c.x.o"; "math.c.o"; "geometry.c.0.o"; "math.o" ];
  check "each is named after the object it is written beside"
    (Build.assembled_beside output 1 = file "math.c.1.o"
    && Build.assembled_beside (Filename.concat directory "math") 0 = file "math.c.0.o");
  let written = Build.write_beside output [ "first"; "second" ] in
  let read name = In_channel.with_open_bin (file name) In_channel.input_all in
  check "this build's are written"
    (Result.is_ok written && read "math.c.0.o" = "first" && read "math.c.1.o" = "second");
  check "an earlier build's are removed, and nothing else"
    ((not (Sys.file_exists (file "math.c.2.o")))
    && Sys.file_exists (file "math.c.x.o")
    && Sys.file_exists (file "math.c.o")
    && Sys.file_exists (file "geometry.c.0.o")
    && read "math.o" = "old")
