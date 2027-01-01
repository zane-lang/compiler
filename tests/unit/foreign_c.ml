(* The C interface's front half (lib/foreign/, docs/design/ffi.md §1): a
   package's `package.coda`, the include directories a C compiler names, the
   cache key of a compiled source, and the linked clang compiling one. *)

open Support
module Settings = Foreign.Settings
module Probe = Foreign.Probe
module Compile = Foreign.Compile
module Clang = Foreign.Clang

let patterns () =
  check "* alone matches any target" (Settings.glob_matches "*" "x86_64-unknown-linux-gnu");
  check "a pattern matches a triple" (Settings.glob_matches "*-linux-*" "x86_64-unknown-linux-gnu");
  check "a pattern misses another" (not (Settings.glob_matches "*-apple-*" "x86_64-unknown-linux-gnu"));
  check "* matches an empty run" (Settings.glob_matches "a*b" "ab");
  check "a pattern backtracks" (Settings.glob_matches "*.c" "deflate.h.c");
  check "a pattern without * is the text" (not (Settings.glob_matches "deflate.c" "deflate.cc"))

let paths () =
  check "a relative path is its parts" (Settings.relative_parts "vendor/./zlib" = Ok [ "vendor"; "zlib" ]);
  check "a .. inside the directory is allowed" (Settings.relative_parts "vendor/../src" = Ok [ "src" ]);
  check "a .. that leaves is refused" (Result.is_error (Settings.relative_parts "vendor/../../x"));
  check "an absolute path is refused" (Result.is_error (Settings.relative_parts "/usr/include"));
  check "a drive path is refused" (Result.is_error (Settings.relative_parts "C:\\include"));
  check "a define of a name" (Settings.define_problem "HAVE_UNISTD_H=1" = None);
  check "a define of a fixed macro is refused" (Settings.define_problem "__FAST_MATH__" <> None);
  check "a define that is no name is refused" (Settings.define_problem "1X=2" <> None)

(* What GCC, clang and `zig cc` print for `-E -v`, as the probe reads it. *)
let search_lists () =
  let gcc =
    "#include \"...\" search starts here:\n\
     #include <...> search starts here:\n\
    \ /usr/lib/gcc/x86_64-linux-gnu/13/include\n\
    \ /usr/local/include\n\
    \ /usr/include/x86_64-linux-gnu\n\
    \ /usr/include\n\
     End of search list.\n"
  in
  check "GCC's list"
    (Probe.search_list gcc
    = [
        Probe.System "/usr/lib/gcc/x86_64-linux-gnu/13/include";
        Probe.System "/usr/local/include";
        Probe.System "/usr/include/x86_64-linux-gnu";
        Probe.System "/usr/include";
      ]);
  let macos =
    "#include <...> search starts here:\n\
    \ /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include\n\
    \ /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks (framework directory)\n\
     End of search list.\n"
  in
  check "a framework directory"
    (Probe.search_list macos
    = [
        Probe.System "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include";
        Probe.Framework "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks";
      ]);
  check "no list is no directories" (Probe.search_list "clang: error: unknown argument" = []);
  check "gcc is GCC" (Probe.kind_of ~name:"gcc" "gcc (Ubuntu 13.2.0) 13.2.0\nCopyright" = Probe.Gcc);
  check "zig cc is a clang" (Probe.kind_of ~name:"zig-cc" "clang version 21.1.0 (zig)" = Probe.Clang);
  check "cl.exe is MSVC" (Probe.kind_of ~name:"cl.exe" "" = Probe.Msvc);
  check "clang-cl is MSVC's mode" (Probe.kind_of ~name:"clang-cl" "clang version 19.1.7" = Probe.Msvc)

(* A GCC the probe runs: a script that answers `--version`, `-dumpmachine`
   and `-E -v` as a GCC built for [machine] does, its search list [dir]. *)
let fake_gcc ~machine ~dir path =
  write_all path
    (Printf.sprintf
       "#!/bin/sh\n\
        case \"$1\" in\n\
        --version) echo 'gcc (fake) 13.2.0' ;;\n\
        -dumpmachine) echo %s ;;\n\
        -E) printf '#include <...> search starts here:\\n %s\\nEnd of search list.\\n' >&2 ;;\n\
        esac\n"
       machine dir);
  Unix.chmod path 0o755

(* A GCC checked against the build's target when none is named, and the
   probe's answer kept under the file a bare command runs. *)
let probes () =
  if not Sys.win32 then begin
    let base = Filename.temp_dir "zane-probe-" "" in
    let path = Sys.getenv_opt "PATH" in
    Fun.protect
      ~finally:(fun () ->
        Unix.putenv "PATH" (Option.value ~default:"" path);
        remove_tree base)
      (fun () ->
        let bin name =
          let d = Filename.concat base name in
          Sys.mkdir d 0o755;
          d
        in
        let a = bin "a" and b = bin "b" and cache = bin "cache" and work = bin "work" in
        fake_gcc ~machine:"x86_64-linux-gnu" ~dir:"/a/include" (Filename.concat a "gcc");
        fake_gcc ~machine:"x86_64-linux-gnu" ~dir:"/b/include" (Filename.concat b "gcc");
        let other = Filename.concat a "cross-gcc" in
        fake_gcc ~machine:"aarch64-linux-gnu" ~dir:"/x/include" other;
        let host = "x86_64-unknown-linux-gnu" in
        check "a GCC for another target is refused when the host is the target"
          (Result.is_error (Probe.include_dirs ~dir:work ~cc:other ~triple:host None));
        let dirs on =
          Unix.putenv "PATH" on;
          Probe.include_dirs ~cache ~dir:work ~cc:"gcc" ~triple:host None
        in
        check "a bare gcc is probed where PATH finds it" (dirs a = Ok [ Probe.System "/a/include" ]);
        check "another gcc PATH finds is probed again" (dirs b = Ok [ Probe.System "/b/include" ]))
  end

let triples () =
  check "a missing vendor is the same ABI" (Clang.same_abi "x86_64-linux-gnu" "x86_64-pc-linux-gnu");
  check "another environment is another ABI" (not (Clang.same_abi "x86_64-linux-gnu" "x86_64-linux-musl"));
  check "another architecture is another ABI" (not (Clang.same_abi "x86_64-linux-gnu" "aarch64-linux-gnu"))

let mapping () =
  let maps = [ ("/home/a/zlib", "/zane/pkg"); ("/home/a/zlib/x", "/zane/other") ] in
  check "the longest directory is mapped first"
    (Compile.mapped maps "# 1 \"/home/a/zlib/x/y.h\"\n# 2 \"/home/a/zlib/z.h\""
    = "# 1 \"/zane/other/y.h\"\n# 2 \"/zane/pkg/z.h\"");
  (* Only a path is mapped: a package directory named like an identifier
     leaves the source text, and a `-D` value, as written. *)
  let maps = [ ("foo", "/zane/pkg") ] in
  check "a line marker's file is mapped and the code is not"
    (Compile.mapped maps "# 1 \"foo/a.c\"\nfoo f(void) { return \"foo\"; }\n# 3 \"food/b.h\""
    = "# 1 \"/zane/pkg/a.c\"\nfoo f(void) { return \"foo\"; }\n# 3 \"food/b.h\"");
  check "a path argument is mapped and a definition is not"
    (List.map (Compile.mapped_arg maps) [ "-Ifoo/inc"; "-I"; "foo/inc"; "-Dfoo=1"; "foo/a.c"; "-ffile-prefix-map=foo=/zane/pkg" ]
    = [ "-I/zane/pkg/inc"; "-I"; "/zane/pkg/inc"; "-Dfoo=1"; "/zane/pkg/a.c"; "-ffile-prefix-map=/zane/pkg=/zane/pkg" ]);
  check "an empty argument is kept" (Compile.without_overlays [ "-D"; ""; "a.c" ] = [ "-D"; ""; "a.c" ]);
  (* On a Windows host a fixed name is also found under the search root,
     which the hash spells as the fixed name, without the flags that search
     it. *)
  match Compile.search_root with
  | None -> ()
  | Some root ->
      check "a line marker under the search root is the fixed name"
        (Compile.mapped maps (Printf.sprintf "# 1 \"%s/zane/pkg/a.c\"" (String.concat "\\\\" (String.split_on_char '\\' root)))
        = "# 1 \"/zane/pkg/a.c\"");
      check "the flags that search the root are not hashed"
        (Compile.without_overlays [ "-ffile-prefix-map=" ^ root ^ "="; "-idirafter"; root; "a.c" ] = [ "a.c" ])

(* A package with one C source compiled twice from two directories: the
   bitcode is the same, so the key is, a change to its body changes the key,
   and a source that fails to compile is reported at its line. *)
let compiled () =
  let base = Filename.temp_dir "zane-foreign-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
      let package name text =
        let dir = Filename.concat base name in
        Sys.mkdir dir 0o755;
        write_all (Filename.concat dir "a.c") text;
        dir
      in
      let source = "#include <zane_ffi.h>\nint64_t zane_size(zane_bytes b) { return (int64_t)b.size; }\n" in
      let one = package "one" source and two = package "two" source in
      let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
      let keys dir =
        match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target:None [ dir ] with
        | Ok [ { Foreign.sources = [ s ]; _ } ] -> Some (s.Compile.key, s.Compile.bitcode)
        | _ -> None
      in
      (match (keys one, keys two) with
      | Some (k1, b1), Some (k2, _) ->
          (* Bitcode starts `BC`, or, for a Darwin target, inside LLVM's
             wrapper, which starts 0x0B17C0DE, little-endian. *)
          check "a C source compiles to bitcode"
            (String.length b1 > 4 && (String.sub b1 0 2 = "BC" || String.sub b1 0 4 = "\xde\xc0\x17\x0b"));
          check "a source's key does not depend on its directory" (k1 = k2)
      | _ -> check "a C source compiles" false);
      (* The key is made from the preprocessed text, so it holds the body:
         changing only a function's body changes it. *)
      let changed =
        package "changed" "#include <zane_ffi.h>\nint64_t zane_size(zane_bytes b) { return (int64_t)b.size + 1; }\n"
      in
      (match (keys one, keys changed) with
      | Some (k1, _), Some (k2, _) -> check "a source's key changes with its body" (k1 <> k2)
      | _ -> check "a changed C source compiles" false);
      (* The preprocessed text keeps no column, so a module that reads its
         column is never taken from the cache: moving the builtin along its
         line changes what it compiles to. *)
      let cache = Filename.concat base "cache" in
      let cached dir =
        match Foreign.compile_packages ~cache:(Some cache) ~cc ~cpu:"" ~target:None [ dir ] with
        | Ok [ { Foreign.sources = [ s ]; _ } ] -> Some (s.Compile.bitcode, s.Compile.key)
        | _ -> None
      in
      let near = package "near" "int f(void) { return __builtin_COLUMN(); }\n"
      and far = package "far" "int f(void) { return      __builtin_COLUMN(); }\n" in
      (match (cached near, cached far) with
      | Some (b1, k1), Some (b2, k2) ->
          check "a module reading its column is compiled again when the column moves" (b1 <> b2);
          (* Its key is what it compiled to, so what is kept under keys
             built from it, an unoptimized build's C object, moves too. *)
          check "a module reading its column is keyed by what it compiled to" (k1 <> k2)
      | _ -> check "a module reading its column compiles" false);
      (* Nor does it keep the line of a token inside a macro argument that
         spans lines: both of these preprocess to the same text, so a
         module that reads its line is never taken from the cache either. *)
      let early = package "early" "#define I(x) x\nint f(void) { return I(\n__builtin_LINE()); }\n\n\nint g;\n"
      and late = package "late" "#define I(x) x\nint f(void) { return I(\n\n\n__builtin_LINE()); }\nint g;\n" in
      (match (cached early, cached late) with
      | Some (b1, k1), Some (b2, k2) ->
          check "a module reading its line is compiled again when the line moves" (b1 <> b2);
          check "a module reading its line is keyed by what it compiled to" (k1 <> k2)
      | _ -> check "a module reading its line compiles" false);
      (* A dangling symlink, such as an editor's lock file, is no source,
         and a cache that cannot be written is no cache. *)
      let linked = package "linked" source in
      Unix.symlink "nowhere" (Filename.concat linked ".#a.c");
      let blocked = Filename.concat base "blocked" in
      write_all blocked "a file, not a directory";
      (match Foreign.compile_packages ~cache:(Some (Filename.concat blocked "cache")) ~cc ~cpu:"" ~target:None [ linked ] with
      | Ok [ { Foreign.sources = [ _ ]; _ } ] -> ()
      | _ -> check "a dangling symlink and an unwritable cache leave the build alone" false);
      Sys.remove (Filename.concat linked ".#a.c");
      (* A warning stops no build, and a module taken from the cache warns
         as the compile that made it did. *)
      let warning_source = "int f(void) {\n  int x;\n  return x;\n}\n" in
      let warned = package "warned" warning_source in
      let warnings ?(dir = warned) () =
        match Foreign.compile_packages ~cache:(Some cache) ~cc ~cpu:"" ~target:None [ dir ] with
        | Ok [ f ] ->
            List.map
              (fun (d : Diagnostic.t) ->
                match d.Diagnostic.location with
                | Diagnostic.Location.Span s -> (s.Source.Span.start_.Lexing.pos_lnum, d.Diagnostic.message)
                | _ -> (0, d.Diagnostic.message))
              (fst (Foreign.warnings f))
        | _ -> []
      in
      let first = warnings () in
      check "a C warning is at its line" (List.map fst first = [ 3 ]);
      check "a cached module warns again" (warnings () = first);
      (* What the cache keeps beside the module is what a hit shows: its
         message changed there is the message shown, at the same line. *)
      (match Foreign.compile_packages ~cache:(Some cache) ~cc ~cpu:"" ~target:None [ warned ] with
      | Ok [ { Foreign.sources = [ s ]; _ } ] ->
          let sidecar = Filename.concat (Filename.concat (Filename.concat cache "foreign") "module") (s.Compile.key ^ ".warnings") in
          let stored = Compile.warnings_of_text (In_channel.with_open_bin sidecar In_channel.input_all) in
          write_all sidecar
            (Compile.warnings_text (List.map (fun (p : Clang.problem) -> { p with Clang.message = "from the cache" }) stored));
          (* Without the values that later builds take before the module. *)
          let rec remove path =
            if Sys.is_directory path then begin
              Array.iter (fun n -> remove (Filename.concat path n)) (Sys.readdir path);
              Sys.rmdir path
            end
            else Sys.remove path
          in
          remove (Filename.concat cache "values");
          check "a cached module replays the warnings kept beside it" (warnings () = [ (3, "from the cache") ]);
          write_all sidecar (Compile.warnings_text stored)
      | _ -> check "a cached module is found" false);
      check "a module cached from another directory warns in this one"
        (warnings ~dir:(package "moved" warning_source) () = first);
      let tricky = [ { Clang.file = "a\tb\\c.c"; line = 4; column = 2; message = "two\nlines\tand a \\" } ] in
      check "a warning's text reads back" (Compile.warnings_of_text (Compile.warnings_text tricky) = tricky);
      let broken = package "broken" "int f(void) {\n  return missing;\n}\n" in
      match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target:None [ broken ] with
      | Error { Foreign.diagnostics = [ d ]; _ } ->
          check "a C error is at its line"
            (match d.Diagnostic.location with
            | Diagnostic.Location.Span s -> s.Source.Span.start_.Lexing.pos_lnum = 2
            | _ -> false)
      | _ -> check "a C error is reported once" false)

(* A compilation database names each source by its real path, with the
   package's `include` and `define` rows and the headers a build uses, and
   none of the flags that only shape the module or map paths. *)
let compile_commands () =
  let base = Filename.temp_dir "zane-commands-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
      let dir = Filename.concat base "pkg" in
      Sys.mkdir dir 0o755;
      Sys.mkdir (Filename.concat dir "inc") 0o755;
      write_all (Filename.concat dir "a.c") "int f(void) { return 1; }\n";
      write_all (Filename.concat dir "package.coda")
        "c [\n    setting  value   target\n    include  inc     *\n    define   X=1     *\n]\n";
      let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
      match Foreign.compile_commands ~cache:(Some (Filename.concat base "cache")) ~cc ~cpu:"" ~target:None [ dir ] with
      | Error _ -> check "a compilation database is made" false
      | Ok text ->
          (* A path as the database's JSON spells it, which doubles a
             Windows path's backslashes. *)
          let json path =
            let quoted = Compile.json_string path in
            String.sub quoted 1 (String.length quoted - 2)
          in
          let has part =
            let n = String.length part in
            let rec go i = i + n <= String.length text && (String.sub text i n = part || go (i + 1)) in
            go 0
          in
          check "the database names the source by its path" (has (Printf.sprintf "\"file\": \"%s\"" (json (Source.Files.in_directory dir "a.c"))));
          check "the database holds the package's include row" (has (Printf.sprintf "\"-I\", \"%s\"" (json (Source.Files.in_directory dir "inc"))));
          check "the database holds the package's define row" (has "\"-D\", \"X=1\"");
          check "the database names where zane_ffi.h is" (has (json (Filename.concat (Filename.concat "cache" "foreign") "ffi-")));
          check "the database leaves out the module's flags" (not (has "-disable-llvm-passes" || has "\"-O2\""));
          check "the database maps no path" (not (has "/zane/pkg" || has "ivfsoverlay"));
          (* A database names headers only a cache keeps, so none is made
             without one; one of packages with no C asks no C compiler. *)
          check "no database is made without a cache to keep its headers"
            (match Foreign.compile_commands ~cache:None ~cc ~cpu:"" ~target:None [ dir ] with Error _ -> true | Ok _ -> false);
          (* A relative cache is read against the directory zanec runs
             in, not the package's, which each entry names. *)
          let here = Sys.getcwd () in
          Sys.chdir base;
          let relative =
            Fun.protect ~finally:(fun () -> Sys.chdir here) (fun () ->
                let at = json (Filename.concat (Filename.concat (Filename.concat (Sys.getcwd ()) "relative") "foreign") "ffi-") in
                match Foreign.compile_commands ~cache:(Some "relative") ~cc ~cpu:"" ~target:None [ dir ] with
                | Ok text ->
                    let n = String.length at in
                    let rec go i = i + n <= String.length text && (String.sub text i n = at || go (i + 1)) in
                    go 0
                | Error _ -> false)
          in
          check "a relative cache is named by its absolute path" relative;
          let plain = Filename.concat base "plain" in
          Sys.mkdir plain 0o755;
          check "packages with no C give an empty database, whatever the C compiler"
            (Foreign.compile_commands ~cache:None ~cc:"no-such-cc" ~cpu:"" ~target:None [ plain ] = Ok "[]\n"))

(* A `system` row names a framework of an Apple target when the C compiler's
   search list for the target holds one of that name, and a plain library
   otherwise. The C compiler is a script that prints such a list. *)
let frameworks () =
  if Sys.unix then begin
    let base = Filename.temp_dir "zane-frameworks-" "" in
    Fun.protect ~finally:(fun () -> remove_tree base) @@ fun () ->
    let sdk = Filename.concat base "Frameworks" and dir = Filename.concat base "pkg" and cc = Filename.concat base "cc" in
    Sys.mkdir sdk 0o755;
    Sys.mkdir (Filename.concat sdk "Cocoa.framework") 0o755;
    Sys.mkdir (Filename.concat sdk "LDAP.framework") 0o755;
    Sys.mkdir dir 0o755;
    let rows = "link [\n    setting  value  target\n    system   Cocoa  *\n    system   z      *\n    system   ldap   *\n]\n" in
    write_all (Filename.concat dir "package.coda") rows;
    write_all cc
      (Printf.sprintf
         "#!/bin/sh\n\
          case \" $* \" in *' --version '*) echo clang version 1;; *' -E '*) printf '#include <...> search starts here:\\n %s \
          (framework directory)\\nEnd of search list.\\n';; *) echo include;; esac\n"
         sdk);
    Unix.chmod cc 0o755;
    let linked ~cc target =
      match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target:(Some target) [ dir ] with
      | Ok [ p ] -> List.map (fun (l : Foreign.library) -> (l.number, l.name, l.framework)) p.Foreign.libraries
      | _ -> []
    in
    check "an Apple target links a framework of the row's name, in its own case"
      (linked ~cc "aarch64-apple-macos" = [ (1, "Cocoa", true); (2, "z", false); (3, "ldap", false) ]);
    write_all (Filename.concat dir "package.coda") "link [\n    setting  value  target\n    system   Cocoa  *-apple-*\n]\n";
    check "a row for Apple's systems applies to a target that leaves the vendor out"
      (linked ~cc "aarch64-macos" = [ (1, "Cocoa", true) ] && linked ~cc "x86_64-linux-gnu" = []);
    write_all (Filename.concat dir "package.coda") rows;
    check "another target links plain libraries, and asks no C compiler"
      (linked ~cc:"no-such-cc" "x86_64-unknown-linux-gnu" = [ (1, "Cocoa", false); (2, "z", false); (3, "ldap", false) ])
  end

(* An `archive` row's URL: which one the list of downloads names for the
   build's target, how the row's archive is found under its SHA-256, and
   that a file with other bytes is refused. The archive is an empty static
   library, whose SHA-256 `sha256sum` computed. *)
let downloads () =
  let empty = "!<arch>\n" and hash = "f0a17a43c74d2fe5474fa2fd29c8f14799e777d7d75a2cc4d11c20a6e7b161c5" in
  check "the SHA-256 of a file is the one `sha256sum` gives" (Foreign.Objects.sha256 empty = hash);
  let url = "https://example.org/libtally.a" in
  let upper = String.uppercase_ascii hash in
  check "a URL row's hash is read in lower case"
    (Settings.download (url ^ "#sha256=" ^ upper) = Some (Ok { Settings.url; sha256 = hash }));
  check "a path is no download" (Settings.download "lib/libtally.a" = None);
  let base = Filename.temp_dir "zane-archives-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
      let package name rows =
        let dir = Filename.concat base name in
        Sys.mkdir dir 0o755;
        write_all (Filename.concat dir "package.coda")
          (String.concat "" ([ "link [\n    setting  value  target\n" ] @ List.map (fun r -> "    " ^ r ^ "\n") rows @ [ "]\n" ]));
        dir
      in
      let row target = Printf.sprintf "archive  \"%s#sha256=%s\"  %s" url upper target in
      let one = package "one" [ row "*-linux-*"; row "*"; row "*-windows-*" ] in
      let two = package "two" [ "archive  libtally.a  *"; row "*-windows-*" ] in
      let listed target = Foreign.url_archives ~target:(Some target) [ ("v1%0123456789abcdef%one", one); ("two", two) ] in
      let line name = Printf.sprintf "%s %s %s\n" hash url name in
      check "a package's downloads for the target are listed once" (listed "x86_64-unknown-linux-gnu" = Ok (line "v1%0123456789abcdef%one"));
      check "each package's downloads are listed"
        (listed "x86_64-w64-windows-gnu" = Ok (line "v1%0123456789abcdef%one" ^ line "two"));
      let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
      let archives = Filename.concat base "archives" in
      Sys.mkdir archives 0o755;
      let compiled ?archives () = Foreign.compile_packages ~cache:None ?archives ~cc ~cpu:"" ~target:None [ one ] in
      let refused = function Error _ -> true | Ok _ -> false in
      check "a URL row needs the directory of downloads" (refused (compiled ()));
      check "a URL row needs its file" (refused (compiled ~archives ()));
      write_all (Filename.concat archives hash) empty;
      check "a URL row's archive is read under its SHA-256"
        (match compiled ~archives () with
        | Ok [ { Foreign.archives = a :: _; _ } ] -> Filename.basename a.Foreign.path = hash
        | _ -> false);
      write_all (Filename.concat archives hash) (empty ^ "\n");
      check "a downloaded archive whose SHA-256 is another is refused" (refused (compiled ~archives ())))

(* The table's text read back: names with spaces, nested types, a
   variable's flags, and a struct's layout. *)
let interface_text () =
  let module I = Foreign.Interface in
  let text =
    "fun 3:add 1 N 0 2 R s 4:vec3 I s 64 64 4:long 7:int64_t R s 4:vec3 2 4:vec3 7:int64_t 4:vec3 var 1:g 1 1 1 P 1 V      rec 4:vec3 s 1 1 192 64 1 1:x F 64 1 6:double 0 -1 rec 11:struct file s 1 0"
  in
  let t = I.read text in
  check "a function's type is read"
    (List.assoc_opt "add" t.I.functions
    = Some
        {
          I.ty =
            I.Function
              {
                params =
                  [
                    I.Record { union = false; name = "vec3" };
                    I.Int { signed = true; size = 64; width = 64; name = "long"; standard = Some "int64_t" };
                  ];
                result = I.Record { union = false; name = "vec3" };
                variadic = false;
              };
          external_ = true;
          spelled = [ "vec3"; "int64_t" ];
          spelled_result = "vec3";
        });
  check "a thread-local variable is read"
    (match List.assoc_opt "g" t.I.variables with Some v -> v.I.thread_local | None -> false);
  check "a `const` variable is read"
    (match List.assoc_opt "g" t.I.variables with Some v -> v.I.constant | None -> false);
  check "a struct's layout is read"
    (match List.assoc_opt "vec3" t.I.records with
    | Some { I.layout = Some { size = 192; fields = [ { field = "x"; offset = 0; _ } ]; _ }; _ } -> true
    | _ -> false);
  check "an incomplete struct has no layout"
    (match List.assoc_opt "struct file" t.I.records with Some { I.layout = None; _ } -> true | _ -> false);
  let partial = I.read "rec 11:struct file s 1 0" and complete = I.read "rec 11:struct file s 0 1 64 64 0" in
  check "a struct declared in one header and completed in another is both"
    (match List.assoc_opt "struct file" (I.merge partial complete).I.records with
    | Some { I.declared = true; layout = Some _; _ } -> true
    | _ -> false);
  let old = I.read "fun 1:f 1 K V 0 4:void"
  and typed = I.read "fun 1:f 1 N 0 1 I s 4 32 3:int 3:int V 1 3:int 4:void" in
  check "a function one header declares without a prototype and another with one has the prototype"
    (match List.assoc_opt "f" (I.merge old typed).I.functions with
    | Some { I.ty = I.Function { params = [ _ ]; _ }; spelled = [ "int" ]; _ } -> true
    | _ -> false);
  check "a malformed table is refused" (match I.read "fun 1:f 1 Q" with _ -> false | exception I.Malformed _ -> true);
  check "a name past the end is refused" (match I.read "fun 9:f" with _ -> false | exception I.Malformed _ -> true);
  check "a bad number is refused" (match I.read "rec 1:r s 1 1 x" with _ -> false | exception I.Malformed _ -> true)

(* A header compiled alone: what it declares, by its canonical types and
   the standard names written, and not what only an included header does;
   and `long`, which is 32 bits on Windows. *)
let interface_header () =
  let module I = Foreign.Interface in
  let base = Filename.temp_dir "zane-interface-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
      let dir = Filename.concat base "pkg" in
      Sys.mkdir dir 0o755;
      Sys.mkdir (Filename.concat dir "vendor") 0o755;
      write_all (Filename.concat dir "vendor/inner.h") "int inner(void);\n#define MAKE(n) int n(void);\n";
      write_all (Filename.concat dir "package.coda") "c [\n    setting value target\n    include vendor *\n]\n";
      write_all (Filename.concat dir "api.h")
        "#include <stdint.h>\n\
         #include <inner.h>\n\
         typedef unsigned long uLong;\n\
         struct flags { unsigned a : 3; int64_t b; };\n\
         extern _Thread_local int tls;\n\
         uLong crc(uLong c);\n\
         int64_t sum(const int64_t *xs, struct flags f);\n\
         int logf_(const char *fmt, ...);\n\
         int old();\n\
         int later();\n\
         int later(int x);\n\
         int earlier(int x);\n\
         int earlier();\n\
         long wide(long x);\n\
         typedef struct { int x; } Foo;\n\
         struct Foo { double y; };\n\
         void both(Foo a, struct Foo b);\n\
         struct Outer { struct { int x; } a; struct { double y; } b; struct { char c; }; };\n\
         void outer(struct Outer o);\n\
         MAKE(made)\n";
      let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
      let table target =
        match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target [ dir ] with
        | Ok [ p ] -> Some p.Foreign.interface
        | _ -> None
      in
      match table None with
      | None -> check "an interface header is read" false
      | Some t ->
          let fn name = Option.map (fun (f : I.func) -> f.I.ty) (List.assoc_opt name t.I.functions) in
          check "a typedef is read as what it names"
            (match fn "crc" with Some (I.Function { result = I.Int { name = "unsigned long"; standard = None; _ }; _ }) -> true | _ -> false);
          check "int64_t is known by its standard name"
            (match fn "sum" with
            | Some (I.Function { params = [ I.Pointer { const = true; pointee = I.Int { standard = Some "int64_t"; _ } }; _ ]; _ }) -> true
            | _ -> false);
          check "a function's types are spelled as the header writes them"
            (match List.assoc_opt "sum" t.I.functions with
            | Some { I.spelled = [ "const int64_t *"; "struct flags" ]; spelled_result = "int64_t"; _ } -> true
            | _ -> false);
          check "a typedef is spelled by its name"
            (match List.assoc_opt "crc" t.I.functions with Some { I.spelled = [ "uLong" ]; _ } -> true | _ -> false);
          check "a variadic function" (match fn "logf_" with Some (I.Function { variadic = true; _ }) -> true | _ -> false);
          check "a function without a prototype" (match fn "old" with Some (I.Unprototyped _) -> true | _ -> false);
          let once name = List.length (List.filter (fun (n, _) -> n = name) t.I.functions) = 1 in
          let prototyped name = match fn name with Some (I.Function { params = [ _ ]; _ }) -> true | _ -> false in
          check "a function declared again is read once, with its prototype in either order"
            (once "later" && prototyped "later" && once "earlier" && prototyped "earlier");
          check "a function a macro of an included header writes is the interface's" (fn "made" <> None);
          check "an included header's own declaration is not" (fn "inner" = None);
          check "a thread-local variable"
            (match List.assoc_opt "tls" t.I.variables with Some v -> v.I.thread_local | None -> false);
          check "a bit-field's width and the next field's offset"
            (match List.assoc_opt "struct flags" t.I.records with
            | Some { I.layout = Some { fields = [ { bit_width = Some 3; _ }; { offset = 64; _ } ]; _ }; _ } -> true
            | _ -> false);
          check "a tag and a typedef of the same name are two structs"
            (fn "both"
             = Some (I.Function { params = [ I.Record { union = false; name = "Foo" }; I.Record { union = false; name = "struct Foo" } ]; result = I.Void; variadic = false })
            && (match (List.assoc_opt "Foo" t.I.records, List.assoc_opt "struct Foo" t.I.records) with
               | Some { I.layout = Some { fields = [ { field = "x"; _ } ]; _ }; _ }, Some { I.layout = Some { fields = [ { field = "y"; _ } ]; _ }; _ } -> true
               | _ -> false));
          let field_of name =
            match List.assoc_opt name t.I.records with
            | Some { I.layout = Some { fields = [ { field; _ } ]; _ }; _ } -> field
            | _ -> ""
          in
          check "unnamed records nested in a struct are each their own"
            (field_of "struct Outer.a" = "x" && field_of "struct Outer.b" = "y" && field_of "struct Outer.#2" = "c");
          let long_size t =
            match List.assoc_opt "wide" t.I.functions with
            | Some { I.ty = I.Function { result = I.Int { size; _ }; _ }; _ } -> size
            | _ -> 0
          in
          check "long is 64 bits on Linux"
            (match table (Some "x86_64-linux-gnu") with Some l -> long_size l = 64 | None -> false);
          check "long is 32 bits on Windows"
            (match table (Some "x86_64-windows-gnu") with Some w -> long_size w = 32 | None -> false))

(* A package's C is compiled for the program's processor, not the processor
   clang defaults to for the target (`penryn` on x86-64 macOS, `apple-m1` on
   AArch64 macOS), so its functions lose the processor stamp, and so may be
   inlined into the program's, without being emitted for a processor that
   lacks what they were compiled to use. A function given a processor of
   its own keeps it. *)
let c_processor () =
  let base = Filename.temp_dir "zane-processor-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) @@ fun () ->
  let count = ref 0 in
  let ir ~cc ~cpu target text =
    incr count;
    let dir = Filename.concat base (Printf.sprintf "p%d" !count) in
    Sys.mkdir dir 0o755;
    write_all (Filename.concat dir "a.c") text;
    match Foreign.compile_packages ~cache:None ~cc ~cpu ~target:(Some target) [ dir ] with
    | Ok [ { Foreign.sources = [ s ]; _ } ] ->
        let ctx = Llvm.create_context () in
        Fun.protect ~finally:(fun () -> Llvm.dispose_context ctx) @@ fun () ->
        let m = Llvm_bitreader.parse_bitcode ctx (Llvm.MemoryBuffer.of_string s.Compile.bitcode) in
        let text = Llvm.string_of_llmodule m in
        Llvm.dispose_module m;
        Some text
    | _ -> None
  in
  let has text part =
    let n = String.length part in
    let rec at i = i + n <= String.length text && (String.sub text i n = part || at (i + 1)) in
    at 0
  in
  let source =
    "long plain(long x) { return x + 1; }\n\
     __attribute__((target(\"avx2\"))) long own(long x) { return x + 2; }\n"
  in
  let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
  (match ir ~cc ~cpu:"x86-64" "x86_64-apple-macos" source with
  | Some text ->
      check "a C function given a processor keeps it" (has text "+avx2")
  | None -> check "C compiles for x86-64 macOS" false);
  (* SSSE3, which clang's penryn has and the baseline x86-64 lacks. *)
  check "C for x86-64 macOS is compiled for the program's x86-64, not clang's penryn"
    (ir ~cc ~cpu:"x86-64" "x86_64-apple-macos"
       "typedef char v16 __attribute__((vector_size(16)));\n\
        v16 shuffled(v16 a, v16 b) { return __builtin_ia32_pshufb128(a, b); }\n"
    = None);
  with_zig_cc (fun zig ->
      match ir ~cc:zig ~cpu:"" "aarch64-macos" "long plain(long x) { return x + 1; }\n" with
      | Some text ->
          check "C for AArch64 macOS is not compiled for clang's apple-m1" (not (has text "apple-m1"));
          (* `generic`'s, with the base architecture the target machine
             adds (Build.features), so it is inlined into the program's. *)
          check "C for AArch64 macOS loses the processor it was compiled for" (not (has text "target-cpu"))
      | None -> check "C compiles for AArch64 macOS" false);
  (* A macOS triple without a version is compiled for the oldest macOS
     (Compile.oldest_macos), which has thread-local variables, wherever the
     build runs and whatever its environment names. *)
  check "a thread-local variable compiles for unversioned x86-64 macOS"
    (ir ~cc ~cpu:"x86-64" "x86_64-macos" "_Thread_local long seen;\n" <> None);
  with_zig_cc (fun zig ->
      check "a thread-local variable compiles for unversioned AArch64 macOS"
        (ir ~cc:zig ~cpu:"" "aarch64-macos" "_Thread_local long seen;\n" <> None));
  check "a macOS triple that names a version keeps it"
    (Compile.os_version_flags ~triple:"x86_64-apple-macosx14.0.0" = []);
  check "a macOS triple without a version gets the oldest macOS"
    (Compile.os_version_flags ~triple:"aarch64-unknown-macos" = [ "-mmacosx-version-min=" ^ Compile.oldest_macos ]);
  (* RISC-V's clang has no `generic`; its baseline is `generic-rv64`. *)
  with_zig_cc (fun zig ->
      check "C compiles for 64-bit RISC-V"
        (ir ~cc:zig ~cpu:"" "riscv64-linux-gnu" "long plain(long x) { return x + 1; }\n" <> None))

(* Two capability types whose globals are one C object are refused
   (spec ffi.md §5.1), so the interface table pairs each variable a
   package defines with the object it is: an alias pairs with its target,
   an internal target is its own source's alone, and a weak alias gives
   way to a strong definition of its name in another source, as linking
   the package's modules makes it. C's `alias` attribute writes the
   aliases here, since `ZANE_ALIAS` refuses an internal or weak one. *)
let defined_objects () =
  let base = Filename.temp_dir "zane-defined-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) @@ fun () ->
  let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
  let dir = Filename.concat base "p" in
  Sys.mkdir dir 0o755;
  write_all (Filename.concat dir "a.c")
    "#include <stdint.h>\n\
     static int64_t hidden = 1;\n\
     extern int64_t seen_a __attribute__((alias(\"hidden\")));\n\
     static int64_t shared = 1;\n\
     extern int64_t first __attribute__((alias(\"shared\")));\n\
     extern int64_t second __attribute__((alias(\"shared\")));\n\
     int64_t base_value = 1;\n\
     extern int64_t chosen __attribute__((weak, alias(\"base_value\")));\n\
     extern int64_t fallback __attribute__((weak, alias(\"base_value\")));\n";
  write_all (Filename.concat dir "b.c")
    "#include <stdint.h>\n\
     static int64_t hidden = 2;\n\
     extern int64_t seen_b __attribute__((alias(\"hidden\")));\n\
     int64_t chosen = 2;\n";
  match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target:(Some "x86_64-unknown-linux-gnu") [ dir ] with
  | Ok [ p ] ->
      let defined = p.Foreign.interface.C_interface.defined in
      let object_of n = List.assoc_opt n defined in
      let same a b = object_of a <> None && object_of a = object_of b in
      check "an alias is the object its target is" (same "fallback" "base_value");
      check "two aliases of one internal variable are one object" (same "first" "second");
      check "two sources' internal variables of one name are two objects"
        (object_of "seen_a" <> None && object_of "seen_b" <> None && not (same "seen_a" "seen_b"));
      check "a strong definition replaces a weak alias of its name"
        (object_of "chosen" = Some "chosen" && not (same "chosen" "base_value"))
  | Ok _ -> check "one package compiles" false
  | Error _ -> check "a package of aliases compiles" false

(* `ZANE_ALIAS` (zane_ffi.h) makes the declaration it marks an alias of its
   target, the same on an ELF target and on Mach-O, whose C has no `alias`
   attribute, and the declaration's uses become the alias's. The alias has
   the declaration's linkage, internal for a `static` one, and a
   thread-local variable's is thread-local. A mark is
   refused where it is written unless it is on a declaration of a function
   or variable the source does not define, naming a function or variable
   respectively that it
   defines with external linkage, neither has an `__asm__` label, and the
   declaration is not weak. *)
let zane_aliases () =
  let base = Filename.temp_dir "zane-alias-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) @@ fun () ->
  let count = ref 0 in
  let compiled ~cc ~target text =
    incr count;
    let dir = Filename.concat base (Printf.sprintf "p%d" !count) in
    Sys.mkdir dir 0o755;
    write_all (Filename.concat dir "a.c") ("#include <zane_ffi.h>\n" ^ text);
    Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target:(Some target) [ dir ]
  in
  let ir bitcode =
    let ctx = Llvm.create_context () in
    Fun.protect ~finally:(fun () -> Llvm.dispose_context ctx) @@ fun () ->
    let m = Llvm_bitreader.parse_bitcode ctx (Llvm.MemoryBuffer.of_string bitcode) in
    let text = Llvm.string_of_llmodule m in
    Llvm.dispose_module m;
    text
  in
  let has text part =
    let n = String.length part in
    let rec at i = i + n <= String.length text && (String.sub text i n = part || at (i + 1)) in
    at 0
  in
  let source =
    "int64_t helper(void) { return 2; }\n\
     int64_t named(void) ZANE_ALIAS(\"helper\");\n\
     int64_t through(void) { return named(); }\n\
     int64_t value = 1;\n\
     extern int64_t other ZANE_ALIAS(\"value\");\n\
     int64_t *other_address(void) { return &other; }\n\
     static int64_t local(void) ZANE_ALIAS(\"helper\");\n\
     int64_t through_local(void) { return local(); }\n"
  in
  (* Thread-local storage, which a Mach-O target named without its OS
     version does not have. *)
  let thread_local =
    "_Thread_local int64_t per_thread = 3;\n\
     extern _Thread_local int64_t thread_named ZANE_ALIAS(\"per_thread\");\n\
     int64_t read_thread_named(void) { return thread_named; }\n"
  in
  let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
  let aliased ?(tls = false) ~cc target =
    match compiled ~cc ~target (if tls then source ^ thread_local else source) with
    | Ok [ { Foreign.sources = [ s ]; _ } ] ->
        let text = ir s.Compile.bitcode in
        check (target ^ ": a marked function is an alias of its target") (has text "@named = alias i64 (), ptr @helper");
        check (target ^ ": a marked variable is an alias of its target") (has text "@other = alias i64, ptr @value");
        check (target ^ ": a static marked name is an internal alias") (has text "@local = internal alias i64 (), ptr @helper");
        if tls then
          check (target ^ ": a thread-local variable's alias is thread-local")
            (has text "@thread_named = thread_local alias i64, ptr @per_thread");
        check (target ^ ": a call through the name is the alias's")
          (has text "call i64 @named()" && not (has text "declare i64 @named"))
    | _ -> check (target ^ ": a source with ZANE_ALIAS compiles") false
  in
  aliased ~tls:true ~cc "x86_64-unknown-linux-gnu";
  with_zig_cc (fun zig -> aliased ~cc:zig "aarch64-macos");
  let refused name text why =
    match compiled ~cc ~target:"x86_64-unknown-linux-gnu" text with
    | Error { Foreign.diagnostics = [ d ]; _ } ->
        check name
          (has d.Diagnostic.message why
          && match d.Diagnostic.location with
             | Diagnostic.Location.Span sp -> sp.Source.Span.start_.Lexing.pos_lnum = 3
             | _ -> false)
    | _ -> check name false
  in
  refused "a mark naming nothing the source defines is refused at the mark"
    "int64_t helper(void);\nint64_t named(void) ZANE_ALIAS(\"helper\");\n" "does not define";
  refused "a mark naming a local function is refused"
    "static int64_t helper(void) { return 2; }\nint64_t named(void) ZANE_ALIAS(\"helper\");\n" "internal linkage";
  refused "a mark naming a variable for a function is refused"
    "int64_t helper = 2;\nint64_t named(void) ZANE_ALIAS(\"helper\");\n" "does not define";
  refused "a mark on a declaration with an asm label is refused"
    "int64_t helper(void) { return 2; }\nint64_t named(void) __asm__(\"actual_named\") ZANE_ALIAS(\"helper\");\n"
    "has an `__asm__` label";
  refused "a mark naming a target with an asm label is refused"
    "int64_t helper(void) __asm__(\"actual_helper\"); int64_t helper(void) { return 2; }\nint64_t named(void) ZANE_ALIAS(\"helper\");\n"
    "has an `__asm__` label";
  refused "a mark on a weak declaration is refused"
    "int64_t helper(void) { return 2; }\nint64_t named(void) __attribute__((weak)) ZANE_ALIAS(\"helper\");\n"
    "is weak";
  refused "a mark on a definition is refused"
    "int64_t helper(void) { return 2; }\nint64_t named(void) ZANE_ALIAS(\"helper\");\nint64_t named(void) { return 1; }\n"
    "defined here too"

(* A function an interface header defines is compiled in the glue, and
   one holding assembly, or a global the header places in a linker set, is
   refused there, naming the header. *)
let glue_refusals () =
  let refused ?cc ?target name text =
    let base = Filename.temp_dir "zane-glue-" "" in
    Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
        let dir = Filename.concat base "pkg" in
        Sys.mkdir dir 0o755;
        let header = Source.Files.in_directory dir "api.h" in
        write_all header text;
        let cc = match cc with Some cc -> cc | None -> Option.value ~default:"clang" (Switches.get Switches.cc) in
        match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target [ dir ] with
        | Ok [ p ] -> (
            let entry =
              { Foreign.Glue.label = "pkg.fenced.ffi"; c_function = "fenced"; params = []; result = Foreign.Glue.Scalar "int32_t"; states = []; writes = false; calls_back = false }
            in
            match Foreign.glue p [ entry ] with
            | Error { Foreign.diagnostics = { Diagnostic.location = Diagnostic.Location.File f; _ } :: _; _ } ->
                check name (f = header)
            | _ -> check name false)
        | _ -> check (name ^ ": the header is read") false)
  in
  refused "a header's function holding assembly is refused in its glue, naming the header"
    "int fenced(void) { __asm__ volatile(\"\" ::: \"memory\"); return 1; }\n";
  (* A linker set in each object format's form, each built for a target of
     that format, so every host checks all three. *)
  refused ~target:"x86_64-linux-gnu" "a header's global in an ELF linker set is refused in its glue, naming the header"
    "__attribute__((used, section(\"plugins\"))) static const int entry = 1;\n\
     extern const int __start_plugins, __stop_plugins;\n\
     int fenced(void) { return &__stop_plugins - &__start_plugins; }\n";
  with_zig_cc @@ fun zig ->
  refused ~cc:zig ~target:"aarch64-macos" "a header's global in a Mach-O linker set is refused in its glue, naming the header"
    "__attribute__((used, section(\"__DATA,plugins\"))) static const int entry = 1;\n\
     extern const int start __asm(\"section$start$__DATA$plugins\");\n\
     int fenced(void) { return &start != 0; }\n";
  refused ~target:"x86_64-windows-gnu" "a header's global in a COFF linker set is refused in its glue, naming the header"
    "__attribute__((used, section(\"plugins$b\"))) static const int entry = 1;\n\
     int fenced(void) { return entry; }\n"

(* Which sections are linker sets, in each object format's form (spec
   ffi.md §2.5). *)
let linker_sets () =
  let set = Settings.is_linker_set ~coff:false and grouped = Settings.is_linker_set ~coff:true in
  check "an ELF section named as a C identifier is a linker set" (set "plugins");
  check "an ELF section not named as one is not" (not (set ".text.hot"));
  check "an ELF section named after a mangled Rust function is not"
    (not (set ".gcc_except_table._ZN4core3ptr47drop_in_place$LT$naga..Module$GT$17h89b9736c4a89bed5E"));
  check "a Mach-O section named without Apple's __ is a linker set" (set "__DATA,plugins");
  check "a Mach-O segment named without it is one too" (set "PLUG,__entries");
  check "a Mach-O section of Apple's own is not" (not (set "__DATA,__const"));
  check "a Mach-O section's type is not its name" (not (set "__DATA,__mod_init_func,mod_init_funcs"));
  check "a COFF grouped section is a linker set" (grouped "plugins$b");
  check "a COFF section without a suffix is not" (not (grouped "plugins"));
  check "a COFF function's own section is not" (not (grouped ".text$fenced"));
  check "a COFF constructor's is not" (not (grouped ".CRT$XCU"));
  check "an import library's is not" (not (grouped ".idata$5"))

(* A package whose directory's name holds a byte past ASCII still compiles
   its glue: the glue includes the header by its path as it is spelled,
   which a quoted header name reads without escapes. *)
let glue_paths () =
  let base = Filename.temp_dir "zane-glue-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
      let dir = Filename.concat base "p\xc3\xa4ckage" in
      Sys.mkdir dir 0o755;
      write_all (Filename.concat dir "api.h") "static inline int fenced(void) { return 1; }\n";
      let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
      let entry =
        { Foreign.Glue.label = "pkg.fenced.ffi"; c_function = "fenced"; params = []; result = Foreign.Glue.Scalar "int32_t"; states = []; writes = false; calls_back = false }
      in
      check "a header under a directory named past ASCII is included by its glue"
        (match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target:None [ dir ] with
        | Ok [ p ] -> ( match Foreign.glue p [ entry ] with Ok [ _ ] -> true | _ -> false)
        | _ -> false))

(* A function one interface header declares without a prototype and a
   later one with it has its thunk in the later header's glue, where the
   prototype is in scope. *)
let glue_prototypes () =
  let base = Filename.temp_dir "zane-glue-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
      let dir = Filename.concat base "pkg" in
      Sys.mkdir dir 0o755;
      write_all (Filename.concat dir "a.h") "int twice();\n";
      write_all (Filename.concat dir "b.h") "int twice(int);\n";
      let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
      let entry =
        {
          Foreign.Glue.label = "pkg.twice.ffi";
          c_function = "twice";
          params = [ Foreign.Glue.Scalar "int32_t" ];
          result = Foreign.Glue.Scalar "int32_t";
          states = [];
          writes = false;
          calls_back = false;
        }
      in
      check "a function prototyped by a later header has its thunk in that header's glue"
        (match Foreign.compile_packages ~cache:None ~cc ~cpu:"" ~target:None [ dir ] with
        | Ok [ p ] -> ( match Foreign.glue p [ entry ] with Ok [ _ ] -> true | _ -> false)
        | _ -> false))

(* A global an `__asm__` label names, as LLVM writes one for Mach-O, with
   a leading \1 and the target's `_` spelled out, read as the label an
   object's reader names it by: a header's definitions and private state
   name it so, and the glue's copy of one an object assembled apart
   defines is made a declaration. Only a Mach-O link spells the prefix out,
   and no test links one. *)
let asm_labels () =
  let ctx = Llvm.create_context () in
  let ir =
    "target datalayout = \"e-m:o-i64:64-i128:128-n32:64-S128-Fn32\"\n\
     target triple = \"arm64-apple-macosx\"\n\
     @\"\\01_counter_label\" = global i64 1\n\
     @plain = global i64 2\n"
  in
  let m = Llvm_irreader.parse_ir ctx (Llvm.MemoryBuffer.of_string ir) in
  let bitcode = Llvm.MemoryBuffer.as_string (Llvm_bitwriter.write_bitcode_to_memory_buffer m) in
  check "a header's labelled definition is named by its label"
    (List.sort compare (fst (Clang.definitions bitcode)) = [ "counter_label"; "plain" ]);
  Codegen__Foreign_c.drop_defined_apart m "_" [ "counter_label" ];
  let declared name = match Llvm.lookup_global name m with Some g -> Llvm.is_declaration g | None -> false in
  check "the glue's copy of a labelled definition an object defines is a declaration" (declared "\001_counter_label");
  check "a definition no object defines stays" (not (declared "plain"));
  let state =
    "target datalayout = \"e-m:o-i64:64-i128:128-n32:64-S128-Fn32\"\n\
     target triple = \"arm64-apple-macosx\"\n\
     @\"\\01_private_count\" = internal global i64 0\n\
     @\"\\01_private_limit\" = internal constant i64 1\n\
     define i64 @read() {\n  %v = load i64, ptr @\"\\01_private_count\"\n  %w = load i64, ptr @\"\\01_private_limit\"\n  %s = add i64 %v, %w\n  ret i64 %s\n}\n"
  in
  let sm = Llvm_irreader.parse_ir ctx (Llvm.MemoryBuffer.of_string state) in
  let state_bitcode = Llvm.MemoryBuffer.as_string (Llvm_bitwriter.write_bitcode_to_memory_buffer sm) in
  Llvm.dispose_module sm;
  check "labelled private state is named by its label, as an archive's local symbol is"
    (Clang.private_state state_bitcode = [ "private_count" ]);
  check "a labelled private constant is named by its label"
    (Clang.private_identities state_bitcode = [ "private_limit" ]);
  Llvm.dispose_module m;
  Llvm.dispose_context ctx

(* A header's constructor with external linkage that a source assembled
   apart defines too: the glue's copy is a declaration, and its entry is
   left out of the glue's list, since the object runs its own. A local
   one stays. *)
let apart_constructors () =
  let ctx = Llvm.create_context () in
  let ir =
    "@runs = global i64 0\n\
     define void @start() {\n  ret void\n}\n\
     define internal void @local_start() {\n  ret void\n}\n\
     @llvm.global_ctors = appending global [2 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @start, ptr null }, { i32, ptr, ptr } { i32 65535, ptr @local_start, ptr null }]\n"
  in
  let m = Llvm_irreader.parse_ir ctx (Llvm.MemoryBuffer.of_string ir) in
  Codegen__Foreign_c.drop_defined_apart m "" [ "start"; "runs" ];
  let entries =
    match Llvm.lookup_global "llvm.global_ctors" m with
    | Some list -> Llvm.num_operands (Llvm.global_initializer list |> Option.get)
    | None -> 0
  in
  check "the glue's copy of an external constructor an object defines is a declaration"
    (match Llvm.lookup_function "start" m with Some f -> Llvm.is_declaration f | None -> false);
  check "the glue no longer runs an external constructor an object defines" (entries = 1);
  Llvm.dispose_module m;
  Llvm.dispose_context ctx

(* The symbols a COFF `.drectve` section's directives name, which an
   archive member or assembled object may not name of its own. *)
let directives () =
  let names = Foreign.Objects.directive_names in
  check "an export names its symbol" (names " /EXPORT:foo" = [ "foo" ]);
  check "an export's data flag and quotes are not part of the name" (names "-export:\"bar\",DATA" = [ "bar" ]);
  check "an export under another name names both" (names "/EXPORT:out=inner" = [ "out"; "inner" ]);
  check "an include and an alternate name are read" (names "/include:a -ALTERNATENAME:b=c" = [ "a"; "b"; "c" ]);
  check "a directive naming no symbol is skipped" (names "/DEFAULTLIB:msvcrt -merge:.a=.b" = [])

(* The names a package's objects and archives take. A Windows archive may
   define a function a DLL gives and the pointer to it, `__imp_` before its
   name, which the linker looks for in that form after the rename too. *)
let renamed_symbols () =
  let renamed ?(global_prefix = "") triple =
    Codegen__Foreign_c.renamed_symbol ~triple ~global_prefix ~prefix:"p$" (fun n -> n = "ShowWindow" || n = "__imp_only")
  in
  let windows = renamed "x86_64-unknown-windows-gnu" and linux = renamed "x86_64-unknown-linux-gnu" in
  check "a symbol the package defines takes its prefix" (windows "ShowWindow" = Some "p$ShowWindow");
  check "an import's pointer follows its function" (windows "__imp_ShowWindow" = Some "__imp_p$ShowWindow");
  check "one whose function the package does not define keeps its name" (windows "__imp_Sleep" = None);
  check "one the package defines alone takes its prefix as any symbol" (windows "__imp_only" = Some "p$__imp_only");
  check "the name means nothing on another system" (linux "__imp_ShowWindow" = None);
  check "the target's global prefix comes first"
    (renamed ~global_prefix:"_" "aarch64-apple-macosx" "_ShowWindow" = Some "_p$ShowWindow")

(* A Mach-O indirect symbol, the alias `_alias = _foo` defines, renamed
   with its target: the target is named by a string-table offset in the
   symbol's value, which the rewriter renames as it does a symbol's name. *)
let indirect_alias () =
  let ctx = Llvm.create_context () in
  let ir =
    "target triple = \"arm64-apple-macosx\"\n\
     module asm \".globl _alias\"\n\
     module asm \"_alias = _foo\"\n"
  in
  let m = Llvm_irreader.parse_ir ctx (Llvm.MemoryBuffer.of_string ir) in
  let bitcode = Llvm.MemoryBuffer.as_string (Llvm_bitwriter.write_bitcode_to_memory_buffer m) in
  Llvm.dispose_module m;
  Llvm.dispose_context ctx;
  match Foreign.Objects.emit ~triple:"arm64-apple-macosx" ~cpu:"generic" ~key:"indirect" bitcode with
  | Error why -> check ("a Mach-O alias is assembled: " ^ why) false
  | Ok object_ -> (
      let renamed = function "_foo" -> Some "_p$foo" | "_alias" -> Some "_p$alias" | _ -> None in
      match Rewrite.rename ~rename:renamed object_ with
      | Error why -> check ("a Mach-O alias is renamed: " ^ why) false
      | Ok (bytes, count) ->
          let seen = ref [] in
          ignore
            (Rewrite.rename
               ~rename:(fun n ->
                 seen := n :: !seen;
                 None)
               bytes);
          let times n = List.length (List.filter (( = ) n) !seen) in
          check "both symbols of an alias are renamed" (count = 2);
          check "an alias's target is renamed with the symbol it names" (times "_p$foo" = 2 && times "_foo" = 0))

(* A dependency's C module made a retained copy (docs/design/ffi.md ffi-F13,
   retain_stubs.cpp): bodies that read only constants are
   `available_externally`, and one that reaches local state, a local
   constant in a section, or lets out a local constant's or function's
   address is a declaration, as is a caller of a local function that does;
   the lists of constructors and `used` objects and the file-scope
   assembly go, and what nothing reaches any more is removed. *)
let retained () =
  let ctx = Llvm.create_context () in
  let ir =
    "target triple = \"x86_64-unknown-linux-gnu\"\n\
     module asm \"nop\"\n\
     @state = internal global i64 0\n\
     @limit = internal constant i64 3\n\
     @table = internal constant [2 x i64] [i64 1, i64 2]\n\
     @token = internal constant i64 5\n\
     @placed = internal constant i64 7, section \"zt\"\n\
     @shared = global i64 0\n\
     @fixed = constant i64 4\n\
     @holds = constant ptr @token\n\
     @.str = private unnamed_addr constant [2 x i8] c\"x\\00\"\n\
     @llvm.used = appending global [1 x ptr] [ptr @limit], section \"llvm.metadata\"\n\
     @llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @init, ptr null }]\n\
     @alias = alias i64 (i64), ptr @pure\n\
     declare void @puts(ptr)\n\
     define i64 @pure(i64 %a) {\n  ret i64 %a\n}\n\
     define i64 @counts() {\n  %v = load i64, ptr @state\n  ret i64 %v\n}\n\
     define i64 @reads(i64 %i) {\n  %l = load i64, ptr @limit\n  %p = getelementptr [2 x i64], ptr @table, i64 0, i64 %i\n  %t = load i64, ptr %p\n  %s = add i64 %l, %t\n  ret i64 %s\n}\n\
     define ptr @leaks() {\n  ret ptr @token\n}\n\
     define i64 @reads_placed() {\n  %v = load i64, ptr @placed\n  ret i64 %v\n}\n\
     define internal i64 @helper() {\n  %v = load i64, ptr @state\n  ret i64 %v\n}\n\
     define i64 @calls_helper() {\n  %v = call i64 @helper()\n  ret i64 %v\n}\n\
     define internal i64 @quiet() {\n  ret i64 1\n}\n\
     define i64 @calls_quiet() {\n  %v = call i64 @quiet()\n  ret i64 %v\n}\n\
     define internal void @callback() {\n  ret void\n}\n\
     define ptr @hands_out() {\n  ret ptr @callback\n}\n\
     define void @says() {\n  call void @puts(ptr @.str)\n  ret void\n}\n\
     define weak i64 @replaceable() {\n  ret i64 2\n}\n\
     define void @init() {\n  store i64 1, ptr @shared\n  ret void\n}\n\
     @tls = thread_local global i64 0\n\
     @tls_alias = thread_local alias i64, ptr @tls\n\
     declare ptr @llvm.threadlocal.address.p0(ptr)\n\
     define i64 @reads_tls() {\n  %p = call ptr @llvm.threadlocal.address.p0(ptr @tls_alias)\n  %v = load i64, ptr %p\n  ret i64 %v\n}\n\
     @targets = private unnamed_addr constant [2 x ptr] [ptr blockaddress(@jumps, %one), ptr blockaddress(@jumps, %two)]\n\
     @exported_targets = constant [1 x ptr] [ptr blockaddress(@jumps, %one)]\n\
     define i64 @jumps(i64 %i) {\n  %p = getelementptr [2 x ptr], ptr @targets, i64 0, i64 %i\n  %t = load ptr, ptr %p\n  indirectbr ptr %t, [label %one, label %two]\none:\n  ret i64 1\ntwo:\n  ret i64 2\n}\n"
  in
  let m = Llvm_irreader.parse_ir ctx (Llvm.MemoryBuffer.of_string ir) in
  check "a module with nothing local left unreached is retained" (Codegen__Foreign_c.retain m);
  let linkage name =
    match Llvm.lookup_function name m with
    | Some f when Llvm.is_declaration f -> Some `Declared
    | Some f when Llvm.linkage f = Llvm.Linkage.Available_externally -> Some `Retained
    | Some _ -> Some `Defined
    | None -> (
        match Llvm.lookup_global name m with
        | Some g when Llvm.is_declaration g -> Some `Declared
        | Some g when Llvm.linkage g = Llvm.Linkage.Available_externally -> Some `Retained
        | Some _ -> Some `Defined
        | None -> None)
  in
  let is name l = linkage name = Some l in
  check "a function reading only its arguments is retained" (is "pure" `Retained);
  check "one reading local constants is retained" (is "reads" `Retained);
  check "one passing a string literal on is retained" (is "says" `Retained);
  check "one calling a local function that is safe is retained" (is "calls_quiet" `Retained);
  check "the local function it calls is copied" (is "quiet" `Defined);
  check "a constructor is retained, its list gone" (is "init" `Retained && linkage "llvm.global_ctors" = None);
  check "the `used` list is gone" (linkage "llvm.used" = None);
  check "the file-scope assembly is gone"
    (let text = Llvm.string_of_llmodule m in
     not (List.exists (fun l -> String.starts_with ~prefix:"module asm" l) (String.split_on_char '\n' text)));
  check "one reaching local state is called" (is "counts" `Declared);
  check "one letting a local constant's address out is called" (is "leaks" `Declared);
  check "one reading a local constant in a section is called" (is "reads_placed" `Declared);
  check "one letting a local function's address out is called" (is "hands_out" `Declared);
  check "a caller of a local function reaching state is called" (is "calls_helper" `Declared);
  check "that local function and its state are removed" (linkage "helper" = None && linkage "state" = None);
  check "a weak definition is called" (is "replaceable" `Declared);
  check "an alias is a declaration" (is "alias" `Declared);
  check "a thread's own alias is a declaration of a thread's own"
    (match Llvm.lookup_global "tls_alias" m with Some g -> Llvm.is_declaration g && Llvm.is_thread_local g | None -> false);
  check "a variable is a declaration" (is "shared" `Declared);
  check "a constant is retained" (is "fixed" `Retained);
  check "a constant holding a local address is a declaration" (is "holds" `Declared);
  check "a function whose labels' addresses are taken is called" (is "jumps" `Declared);
  check "a constant holding a label's address is a declaration" (is "exported_targets" `Declared);
  (match Llvm_analysis.verify_module m with
  | None -> ()
  | Some why -> check ("the retained module verifies: " ^ why) false);
  Llvm.dispose_module m;
  Llvm.dispose_context ctx

(* The file of C module hashes beside a package's object
   (docs/design/ffi.md ffi-F15) reads back as written, and fetching's rewrite
   stamps its packages, never their labels. *)
let hashes () =
  let module H = Foreign.Hashes in
  let rows =
    [
      { H.package = "!lib"; labels = "!lib"; kind = H.Source; file = "a \"b\".c"; hash = "00ff" };
      { H.package = "!lib"; labels = "!lib"; kind = H.Glue; file = "lib.h"; hash = "11ee" };
    ]
  in
  let text = H.write rows in
  check "the file is told from an object" (H.is text && not (H.is "\127ELF"));
  check "the file reads back as written" (H.read text = Ok rows);
  match H.rewrite ~stamp:"v1%0123456789abcdef%" text with
  | Error why -> check ("the file is rewritten: " ^ why) false
  | Ok (stamped, n) ->
      check "each row is stamped" (n = 2);
      check "the stamp names the package, and the labels keep the placeholder"
        (match H.read stamped with
        | Ok rs -> List.for_all (fun (r : H.row) -> r.H.package = "v1%0123456789abcdef%lib" && r.H.labels = "!lib") rs
        | Error _ -> false)

(* The rows an object's packages give its file of C module hashes are each
   package's own, though one package's name ends another's. *)
let own_hashes () =
  let package id =
    ( { Tst.Assembly.id; name = id; dir = "."; is_root = false; files = []; params = []; imports = []; keyed = true },
      {
        Foreign.dir = ".";
        rows = [];
        headers = [];
        interface = C_interface.empty;
        sources = [];
        assembled = [];
        archives = [];
        libraries = [];
        tables = [];
        header_warnings = [];
        triple = "";
        flags = [];
        maps = [];
        cache = None;
        read = [];
      },
      {
        Codegen.prefix = "!" ^ id ^ "$%c$";
        sources = [];
        glue = [ { Codegen.key = id ^ "-glue"; bitcode = ""; files = [ id ^ ".h" ] } ];
        thunks = [];
        objects = [];
        archives = [];
        defined = [];
        libraries = [];
        labels = None;
        keeps_names = false;
        shared_thunks = [];
      } )
  in
  let ps = [ package "lib"; package "olib" ] in
  let rows =
    Driver.hashes_of
      (List.map (fun (a, _, _) -> a) ps)
      (List.map (fun (_, f, _) -> f) ps)
      (List.map (fun (_, _, k) -> k) ps)
  in
  check "each package's hashes are its own glue's"
    (List.map (fun (r : Foreign.Hashes.row) -> (r.Foreign.Hashes.package, r.Foreign.Hashes.hash)) rows
    = [ ("!lib", "lib-glue"); ("!olib", "olib-glue") ])

(* A glue file's thunks come in the order of their labels, whatever order
   the calls reaching them came in, so a release's consumer writes the
   publisher's glue (docs/design/ffi.md ffi-F13). *)
let glue_order () =
  let table =
    {
      C_interface.empty with
      functions =
        [
          ( "f",
            {
              C_interface.ty = C_interface.Function { params = []; result = C_interface.Void; variadic = false };
              external_ = true;
              spelled = [];
              spelled_result = "void";
            } );
        ];
    }
  in
  let entry label = { Foreign.Glue.label; c_function = "f"; params = []; result = Foreign.Glue.Unit; states = []; writes = false; calls_back = false } in
  let text order = List.map snd (Foreign.Glue.files [ ("h.h", table) ] (List.map entry order)) in
  check "a glue file does not depend on the order its thunks are reached" (text [ "b"; "a" ] = text [ "a"; "b" ])

(* The counts of lists that cross in a function value's C entry, run in C
   (docs/design/ffi.md ffi-F11): the entries' file with a `main` after it
   that stands in for the adapters and the runtime, so a list can have any
   count without the elements. A handle that counts in 32 bits takes the
   true count of a span up to 2^32 - 1, and a longer span stops the program
   before its adapter runs or a converter reads an element: the stop here
   jumps back to `main`. A list lent to C reports every count, those past
   2^31 too. *)
let span_counts () =
  let open Foreign.Glue in
  let view = View { unit = 1; narrow = true } in
  let held element =
    let layout = { zane_size = 16; c_size = 16; pieces = [ Span { zane = 0; c = 0; narrow = true; element } ] } in
    let one = { zane_size = 8; c_size = 8; pieces = [ Bytes { zane = 0; c = 0; size = 8 } ] } in
    Converted { c = Record [ (Span, None) ]; plan = { top = layout; structs = [ one ] } }
  in
  let entry n params result = { label = Printf.sprintf "entry%d" n; adapter = Printf.sprintf "adapter%d" n; params; result; export = false } in
  let glue =
    callbacks_file
      [ entry 0 [ view ] Nothing; entry 1 [ held (In_place 8) ] Nothing; entry 2 [ held (Struct 0) ] Nothing; entry 3 [] view ]
  in
  let main =
    {|
#include <setjmp.h>
#include <stdio.h>
struct handle { const void *items; unsigned int count, room; };
static struct handle seen;
static int ran;
static jmp_buf stopped;
void zane_list_too_long(void) { longjmp(stopped, 1); }
static void take(void *const *args) { ran = 1; __builtin_memcpy(&seen, args[0], sizeof seen); }
void __zane_adapter_0(void *const *args, void *result) { (void)result; take(args); }
void __zane_adapter_1(void *const *args, void *result) { (void)result; take(args); }
void __zane_adapter_2(void *const *args, void *result) { (void)result; take(args); }
void __zane_adapter_3(void *const *args, void *result) { (void)args; __builtin_memcpy(result, &seen, sizeof seen); }
static void pass(int entry, const void *data, unsigned long long count) {
	struct __zane_view v = { data, count };
	struct __zane_s0 s = { v };
	ran = 0;
	if (setjmp(stopped)) {
		printf("%d stopped%s\n", entry, ran ? " late" : "");
		return;
	}
	if (entry == 0) __zane_entry_0(v);
	else if (entry == 1) __zane_entry_1(s);
	else __zane_entry_2(s);
	printf("%d %u %u\n", entry, seen.count, seen.room);
}
int main(void) {
	/* No element may be read at this address. */
	const void *nowhere = (const void *)8;
	long long two[2] = { 1, 2 };
	for (int entry = 0; entry < 2; entry++) {
		pass(entry, nowhere, 3000000000ull);
		pass(entry, nowhere, 4294967295ull);
	}
	pass(2, two, 2);
	for (int entry = 0; entry < 3; entry++) {
		pass(entry, nowhere, 4294967296ull);
		pass(entry, nowhere, 4294967298ull);
		pass(entry, nowhere, ~0ull);
	}
	seen = (struct handle){ nowhere, 2147483648u, 0 };
	printf("%zu", (size_t)__zane_entry_3().__zane_n);
	seen.count = 4294967295u;
	printf(" %zu\n", (size_t)__zane_entry_3().__zane_n);
	return 0;
}
|}
  in
  let expected =
    [ "0 3000000000 3000000000"; "0 4294967295 4294967295"; "1 3000000000 3000000000"; "1 4294967295 4294967295"; "2 2 2" ]
    @ List.concat_map (fun n -> List.init 3 (fun _ -> Printf.sprintf "%d stopped" n)) [ 0; 1; 2 ]
    @ [ "2147483648 4294967295" ]
  in
  let base = Filename.temp_dir "zane-counts-" "" in
  Fun.protect ~finally:(fun () -> remove_tree base) (fun () ->
      let at = Filename.concat base in
      write_all (at "counts.c") (glue ^ main);
      let cc = Option.value ~default:"clang" (Switches.get Switches.cc) in
      let built = Sys.command (Filename.quote_command cc [ "-O1"; "-Wall"; "-Wno-unused-function"; "-Werror"; "-o"; at "counts"; at "counts.c" ]) = 0 in
      check "a function value's C entries compile with a main of their own" built;
      if built then begin
        let status = Sys.command (Filename.quote_command (at "counts") ~stdout:(at "out") []) in
        let lines = In_channel.with_open_bin (at "out") In_channel.input_lines in
        check "a list that crosses in a function value's C entry keeps its count, or stops the program" (status = 0 && lines = expected)
      end)

let run () =
  patterns ();
  paths ();
  search_lists ();
  probes ();
  triples ();
  mapping ();
  compiled ();
  compile_commands ();
  downloads ();
  frameworks ();
  interface_text ();
  interface_header ();
  glue_refusals ();
  zane_aliases ();
  defined_objects ();
  c_processor ();
  linker_sets ();
  glue_paths ();
  glue_prototypes ();
  asm_labels ();
  apart_constructors ();
  directives ();
  renamed_symbols ();
  indirect_alias ();
  retained ();
  hashes ();
  own_hashes ();
  glue_order ();
  (* `ZIG` compiles C on Windows, and the entries are the same text there. *)
  if not Sys.win32 then span_counts ()
