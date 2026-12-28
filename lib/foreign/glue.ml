(* The glue: the C that does every call into a package's C code, so the
   compiler implements no C ABI of its own (docs/design/ffi.md ffi-F8).

   For each interface header that declares a function a foreign verb
   calls, one C file includes that header alone, `#undef`s each such
   function's name so that a macro of the same name never stands in for
   it, and defines one thunk per foreign verb. A thunk takes the addresses
   of slots holding its arguments, each laid out as C lays out its type,
   and of a slot for the result, and does the call with the conversions
   of spec ffi.md §3.3 as C casts. It is named by an `__asm__` label, its
   foreign verb's symbol, which is no C identifier. Every identifier the
   glue declares itself begins `__zane_`, which C reserves to the
   implementation, so none hides a function of the header, as a parameter
   named `result` would hide a C function `result`. Each file is compiled
   as the package's sources are, with its settings, and kept in the cache
   alike. *)

(* How a value whose lists C reads as views moves between Zane's layout and
   C's (Cgt.Nodes.Plan, docs/design/ffi.md ffi-F10): bytes copied from one
   offset to another, and lists, a handle in Zane's layout, its count and
   room 32 bits wide when [narrow], and a `zane_span` in C's. A list's
   elements are read in place, [stride] bytes apart, or converted as the
   [n]th of the plan's structs. *)
type piece =
  | Bytes of { zane : int; c : int; size : int }
  | Span of { zane : int; c : int; narrow : bool; element : element }

and element = In_place of int | Struct of int

type layout = { zane_size : int; c_size : int; pieces : piece list }
type plan = { top : layout; structs : layout list }

(* How a value is passed to C, as the slot holding it is read: a scalar of the
   Zane type whose C type is given, which C converts to its own, a `Bool`
   as a byte, `Unit` as no value, a string's handle as a `const char *` to
   its bytes and a NUL, a string C returns as a `zane_bytes`, a value in
   Zane's layout that the thunk converts by a plan, the address of an array
   of [size] bytes, which the thunk copies unless it is a multiple of
   [align], and any other as the C type itself. *)
type kind =
  | Scalar of string
  | Bool
  | Unit
  | Terminated
  | Text
  | Same
  | Converted of plan
  | Elements of { size : int; align : int }

(* Whether the thunk may take blocks for the argument, which it frees once
   the call returns. *)
let keeps = function
  | Converted _ | Elements _ -> true
  | Scalar _ | Bool | Unit | Terminated | Text | Same -> false

(* A thunk: its label, which is its symbol after the target's global
   prefix, the C function it calls, how each argument and the result
   are passed, the states outside the program that the call reaches
   (docs/design/ffi.md ffi-F23), each the object of the handle in the slot
   given or a foreign capability's own by its identity, whether it writes
   them or reads them, and whether it passes C a function value. *)
type state = Of_handle of int | Of_capability of int64

type entry = {
  label : string;
  c_function : string;
  params : kind list;
  result : kind;
  states : state list;
  writes : bool;
  calls_back : bool;
}

(* The room a thunk leaves in its frame for the runtime's record of an
   access (ZANE_ACCESS_WORDS, runtime/zane_abi.h, which tests/unit/ holds
   both to). *)
let access_words = 12

(* [s] as a C string literal's contents. *)
let escaped s =
  let b = Buffer.create (String.length s) in
  String.iter
    (function
      | '"' -> Buffer.add_string b "\\\""
      | '\\' -> Buffer.add_string b "\\\\"
      | c when Char.code c < 0x20 || Char.code c >= 0x7f -> Buffer.add_string b (Printf.sprintf "\\%03o" (Char.code c))
      | c -> Buffer.add_char b c)
    s;
  Buffer.contents b

(* The length below which a terminated string's copy is in the thunk's
   frame: a path or an identifier, as most C strings are. *)
let short_string = 256

(* The memory conversions take: each block is zeroed, so padding C reads is
   zero (spec ffi.md §3.3), and chained through its first word, so that one
   walk frees a call's blocks, which the runtime also does for a lent
   value's (runtime/held.c). Its second word holds its size, by which
   `__zane_kept` finds whether a string C returns lies in one. *)
let keeping =
  String.concat "\n"
    [
      "__attribute__((unused)) static void *__zane_keep(void **__zane_k, __SIZE_TYPE__ __zane_size) {";
      "  void **__zane_b = (void **)__builtin_malloc(__zane_size + 16);";
      "  if (!__zane_b) __builtin_trap();";
      "  __builtin_memset(__zane_b, 0, __zane_size + 16);";
      "  __zane_b[0] = *__zane_k;";
      "  ((__SIZE_TYPE__ *)__zane_b)[1] = __zane_size;";
      "  *__zane_k = __zane_b;";
      "  return (unsigned char *)__zane_b + 16;";
      "}";
      "__attribute__((unused)) static int __zane_kept(void *__zane_k, const void *__zane_p) {";
      "  for (; __zane_k; __zane_k = *(void **)__zane_k) {";
      "    __UINTPTR_TYPE__ __zane_at = (__UINTPTR_TYPE__)__zane_k + 16;";
      "    __UINTPTR_TYPE__ __zane_n = ((__SIZE_TYPE__ *)__zane_k)[1];";
      "    if ((__UINTPTR_TYPE__)__zane_p >= __zane_at && (__UINTPTR_TYPE__)__zane_p <= __zane_at + __zane_n) return 1;";
      "  }";
      "  return 0;";
      "}";
      "__attribute__((unused)) static void __zane_release(void *__zane_k) {";
      "  while (__zane_k) {";
      "    void *__zane_next = *(void **)__zane_k;";
      "    __builtin_free(__zane_k);";
      "    __zane_k = __zane_next;";
      "  }";
      "}";
      "";
    ]

(* A span's count as a list's handle holds it, in 32 bits. A count past them
   stops the program (runtime/list.c), before anything reads an element. *)
let counting =
  String.concat "\n"
    [
      "__attribute__((noreturn)) void zane_list_too_long(void);";
      "__attribute__((unused)) static unsigned int __zane_count(__SIZE_TYPE__ __zane_n) {";
      "  if (__builtin_expect(__zane_n > 0xffffffff, 0)) zane_list_too_long();";
      "  return (unsigned int)__zane_n;";
      "}";
      "";
    ]

(* The static functions that convert a value by [plan]: [name] the value
   itself and [name]_[n] the elements of the [n]th struct. Each reads the
   value at its first argument, writes it at its second, which is zeroed,
   and chains each block it takes onto its third. [to_c] converts from
   Zane's layout into C's, else back; a list C lends is given the room of
   its elements, so that the adapter's copy, which copies only a handle
   with room, copies them (Cgt.Callbacks). A file that converts from C's
   layout defines [counting] first. *)
let converters ~name ~to_c (plan : plan) =
  let b = Buffer.create 512 in
  let line fmt = Printf.ksprintf (fun s -> Buffer.add_string b s; Buffer.add_char b '\n') fmt in
  let fn n = Printf.sprintf "%s_%d" name n in
  let all = (name, plan.top) :: List.mapi (fun n l -> (fn n, l)) plan.structs in
  let decl f =
    Printf.sprintf "static void %s(const unsigned char *__zane_from, unsigned char *__zane_to, void **__zane_k)" f
  in
  List.iter (fun (f, _) -> line "%s;" (decl f)) all;
  let piece = function
    | Bytes { zane; c; size } ->
        let into, from = if to_c then (c, zane) else (zane, c) in
        line "  __builtin_memcpy(__zane_to + %d, __zane_from + %d, %d);" into from size
    | Span { zane; c; narrow; element } when to_c ->
        line "  {";
        line "    const unsigned char *__zane_d;";
        line "    long long __zane_n;";
        line "    __builtin_memcpy(&__zane_d, __zane_from + %d, sizeof __zane_d);" zane;
        if narrow then begin
          line "    unsigned int __zane_m;";
          line "    __builtin_memcpy(&__zane_m, __zane_from + %d, sizeof __zane_m);" (zane + 8);
          line "    __zane_n = __zane_m;"
        end
        else line "    __builtin_memcpy(&__zane_n, __zane_from + %d, sizeof __zane_n);" (zane + 8);
        (match element with
        | In_place _ -> line "    const void *__zane_e = __zane_d;"
        | Struct n ->
            let l = List.nth plan.structs n in
            line "    unsigned char *__zane_e = 0;";
            line "    if (__zane_n > 0) {";
            line "      __zane_e = (unsigned char *)__zane_keep(__zane_k, (__SIZE_TYPE__)__zane_n * %d);" l.c_size;
            line "      for (long long __zane_i = 0; __zane_i < __zane_n; __zane_i++)";
            line "        %s(__zane_d + __zane_i * %d, __zane_e + __zane_i * %d, __zane_k);" (fn n) l.zane_size l.c_size;
            line "    }");
        line "    struct { const void *__zane_d; __SIZE_TYPE__ __zane_n; } __zane_s = { __zane_e, (__SIZE_TYPE__)__zane_n };";
        line "    __builtin_memcpy(__zane_to + %d, &__zane_s, sizeof __zane_s);" c;
        line "  }"
    | Span { zane; c; narrow; element } ->
        line "  {";
        line "    struct { const unsigned char *__zane_d; __SIZE_TYPE__ __zane_n; } __zane_s;";
        line "    __builtin_memcpy(&__zane_s, __zane_from + %d, sizeof __zane_s);" c;
        line "    long long __zane_n = %s__zane_s.__zane_n%s;" (if narrow then "__zane_count(" else "(long long)") (if narrow then ")" else "");
        let unit =
          match element with
          | In_place stride ->
              line "    const void *__zane_e = __zane_s.__zane_d;";
              stride
          | Struct n ->
              let l = List.nth plan.structs n in
              line "    unsigned char *__zane_e = 0;";
              line "    if (__zane_n > 0) {";
              line "      __zane_e = (unsigned char *)__zane_keep(__zane_k, (__SIZE_TYPE__)__zane_n * %d);" l.zane_size;
              line "      for (long long __zane_i = 0; __zane_i < __zane_n; __zane_i++)";
              line "        %s(__zane_s.__zane_d + __zane_i * %d, __zane_e + __zane_i * %d, __zane_k);" (fn n) l.c_size l.zane_size;
              line "    }";
              l.zane_size
        in
        if narrow then
          line "    struct { const void *__zane_d; unsigned int __zane_n, __zane_r; } __zane_h = { __zane_e, (unsigned int)__zane_n, (unsigned int)__zane_n };"
        else
          line "    struct { const void *__zane_d; long long __zane_n, __zane_r; } __zane_h = { __zane_e, __zane_n, __zane_n * %d };" unit;
        line "    __builtin_memcpy(__zane_to + %d, &__zane_h, sizeof __zane_h);" zane;
        line "  }"
  in
  List.iter
    (fun (f, l) ->
      line "%s {" (decl f);
      line "  (void)__zane_from;";
      line "  (void)__zane_to;";
      line "  (void)__zane_k;";
      List.iter piece l.pieces;
      line "}")
    all;
  Buffer.contents b

(* The converter of the [i]th argument of the [n]th thunk. *)
let to_c_name n i = Printf.sprintf "__zane_to_c_%d_%d" n i

(* One thunk, the [n]th of its file, calling [f] whose parameters and
   result the header spells as [spelled] and [spelled_result]. *)
let thunk n (e : entry) (f : C_interface.func) =
  let b = Buffer.create 256 in
  let line fmt = Printf.ksprintf (fun s -> Buffer.add_string b s; Buffer.add_char b '\n') fmt in
  let name = Printf.sprintf "__zane_thunk_%d" n in
  List.iteri (fun i k -> match k with Converted plan -> Buffer.add_string b (converters ~name:(to_c_name n i) ~to_c:true plan) | _ -> ()) e.params;
  let kept = List.exists keeps e.params in
  line "void %s(void *const *__zane_args, void *__zane_result) __asm__(\"%s\");" name (escaped e.label);
  line "void %s(void *const *__zane_args, void *__zane_result) {" name;
  List.iteri (fun i s -> line "  typedef __typeof__(%s) __zane_p%d;" s i) f.C_interface.spelled;
  (* A value converted by its plan (spec ffi.md §3.4): into a local of
     the parameter's C type, through blocks freed after the call. The
     local's type is the parameter's without a `const` the header gives
     it, which a comma expression's value drops, since the conversion
     writes it. *)
  if kept then line "  void *__zane_k = 0;";
  List.iteri
    (fun i k ->
      match k with
      | Converted _ ->
          line "  __typeof__(((void)0, *(__zane_p%d *)0)) __zane_v%d;" i i;
          line "  __builtin_memset(&__zane_v%d, 0, sizeof __zane_v%d);" i i;
          line "  %s((const unsigned char *)__zane_args[%d], (unsigned char *)&__zane_v%d, &__zane_k);" (to_c_name n i) i i
      (* An array (spec ffi.md §3.4), copied when it lies at an address C
         may not read its elements at. A kept block is aligned to 16. *)
      | Elements { size; align } ->
          line "  const void *__zane_e%d = *(const void *const *)__zane_args[%d];" i i;
          line "  if ((__UINTPTR_TYPE__)__zane_e%d & %d)" i (align - 1);
          line "    __zane_e%d = __builtin_memcpy(__zane_keep(&__zane_k, %d), __zane_e%d, %d);" i size i size
      | _ -> ())
    e.params;
  (* A terminated string (spec ffi.md §3.4): its handle's bytes and
     length copied with a NUL after them, into the thunk's frame when they
     are short, and the copy freed after the call. A string's block is as
     long as its bytes, so there is never room for the NUL in place. *)
  List.iteri
    (fun i k ->
      if k = Terminated then begin
        line "  const struct { const char *__zane_b; int64_t __zane_n; } *__zane_t%d = __zane_args[%d];" i i;
        line "  int64_t __zane_n%d = __zane_t%d->__zane_n;" i i;
        line "  char __zane_s%d[%d];" i short_string;
        line "  char *__zane_c%d = __zane_n%d < %d ? __zane_s%d : (char *)__builtin_malloc((__SIZE_TYPE__)__zane_n%d + 1);" i i
          short_string i i;
        line "  if (!__zane_c%d) __builtin_trap();" i;
        line "  if (__zane_n%d) __builtin_memcpy(__zane_c%d, __zane_t%d->__zane_b, (__SIZE_TYPE__)__zane_n%d);" i i i i;
        line "  __zane_c%d[__zane_n%d] = 0;" i i
      end)
    e.params;
  let arg i = function
    | Terminated -> Printf.sprintf "(__zane_p%d)__zane_c%d" i i
    | Scalar c -> Printf.sprintf "(__zane_p%d)*(const %s *)__zane_args[%d]" i c i
    | Bool -> Printf.sprintf "(__zane_p%d)(*(const unsigned char *)__zane_args[%d] & 1)" i i
    | Same | Unit | Text -> Printf.sprintf "*(const __zane_p%d *)__zane_args[%d]" i i
    | Converted _ -> Printf.sprintf "__zane_v%d" i
    | Elements _ -> Printf.sprintf "(__zane_p%d)__zane_e%d" i i
  in
  let call = Printf.sprintf "%s(%s)" e.c_function (String.concat ", " (List.mapi arg e.params)) in
  (match e.result with
  | Unit -> line "  (void)__zane_result;"
  | _ -> ());
  if e.params = [] then line "  (void)__zane_args;";
  (* The call waits for its turn at the states it reaches, and gives them
     back once what C returned is copied (ffi-F23). While nothing can run
     beside it, a call that passes C no function value takes none. *)
  let reaches = e.states <> [] in
  if reaches then begin
    line "  long long __zane_access[%d];" access_words;
    line "  struct { const void *__zane_at; int64_t __zane_write; } __zane_states[%d];" (List.length e.states);
    if e.calls_back then line "  {"
    else begin
      line "  int __zane_takes = __atomic_load_n(&zane_concurrent, __ATOMIC_RELAXED) != 0;";
      line "  if (__builtin_expect(__zane_takes, 0)) {"
    end;
    List.iteri
      (fun i s ->
        (match s with
        | Of_handle slot -> line "    __zane_states[%d].__zane_at = *(const void *const *)__zane_args[%d];" i slot
        | Of_capability identity -> line "    __zane_states[%d].__zane_at = (const void *)(__UINTPTR_TYPE__)0x%LxULL;" i identity);
        line "    __zane_states[%d].__zane_write = %d;" i (Bool.to_int e.writes))
      e.states;
    line "    zane_access_begin(__zane_access, __zane_states, %d, %d);" (List.length e.states) (Bool.to_int e.calls_back);
    line "  }"
  end;
  (match e.result with
  | Unit -> line "  %s;" call
  | Scalar c -> line "  *(%s *)__zane_result = (%s)%s;" c c call
  | Bool -> line "  *(unsigned char *)__zane_result = (unsigned char)(%s != 0);" call
  | Same | Terminated | Text | Converted _ | Elements _ ->
      line "  typedef __typeof__(%s) __zane_r;" f.C_interface.spelled_result;
      line "  __zane_r __zane_value = %s;" call;
      (* A string C returns from inside a terminated argument's copy, or
         from inside a block the thunk took, either of which is freed or
         whose frame ends as the thunk returns, is moved into a block the
         runtime takes as it is (ffi-F10). The view is read through a
         struct of the glue's own, since a header's `zane_bytes` is checked
         by its layout and may name its fields otherwise. *)
      let inside =
        List.concat
          (List.mapi
             (fun i k ->
               if k = Terminated then
                 [
                   Printf.sprintf
                     "((__UINTPTR_TYPE__)__zane_v.__zane_d >= (__UINTPTR_TYPE__)__zane_c%d && (__UINTPTR_TYPE__)__zane_v.__zane_d <= (__UINTPTR_TYPE__)(__zane_c%d + __zane_n%d))"
                     i i i;
                 ]
               else [])
             e.params)
        @ if kept then [ "__zane_kept(__zane_k, __zane_v.__zane_d)" ] else []
      in
      if e.result = Text && inside <> [] then begin
        line "  struct { const uint8_t *__zane_d; __SIZE_TYPE__ __zane_n; } __zane_v;";
        line "  __builtin_memcpy(&__zane_v, &__zane_value, sizeof __zane_v);";
        line "  if (__zane_v.__zane_d && (%s)) {" (String.concat "\n      || " inside);
        line "    uint8_t *__zane_m = zane_bytes_alloc(__zane_v.__zane_n);";
        line "    if (__zane_v.__zane_n) __builtin_memcpy(__zane_m, __zane_v.__zane_d, __zane_v.__zane_n);";
        line "    __zane_v.__zane_d = __zane_m;";
        line "  }";
        line "  __builtin_memcpy(&__zane_value, &__zane_v, sizeof __zane_v);"
      end;
      (* The bytes C returns may be state that another call writes. *)
      if e.result = Text && reaches then begin
        line "  %s{" (if e.calls_back then "" else "if (__builtin_expect(__zane_takes, 0)) ");
        line "    struct { const void *__zane_d; __SIZE_TYPE__ __zane_n; } __zane_w;";
        line "    __builtin_memcpy(&__zane_w, &__zane_value, sizeof __zane_w);";
        line "    __zane_w.__zane_d = zane_access_text(__zane_w.__zane_d, __zane_w.__zane_n);";
        line "    __builtin_memcpy(&__zane_value, &__zane_w, sizeof __zane_w);";
        line "  }"
      end;
      line "  __builtin_memcpy(__zane_result, &__zane_value, sizeof __zane_value);");
  if reaches then
    line "  %szane_access_end(__zane_access);" (if e.calls_back then "" else "if (__builtin_expect(__zane_takes, 0)) ");
  List.iteri
    (fun i k ->
      if k = Terminated then
        line "  if (__zane_c%d != __zane_s%d) __builtin_free(__zane_c%d);" i i i)
    e.params;
  if kept then line "  __zane_release(__zane_k);";
  line "}";
  Buffer.contents b

(* The glue file that includes [header], an absolute path, and defines
   [entries], each with its C function's declaration. The header comes
   first, so a feature-test macro it defines, such as `_GNU_SOURCE`,
   selects what the system headers it includes declare, as it does when
   one of its package's sources includes it first. `<stdint.h>` follows,
   since a scalar slot is read as a fixed-width type, which a header
   declaring only `int` or `long long` need not include. `zane_bytes_alloc`
   is declared as `<zane_ffi.h>` declares it, for a header that spells its
   own `zane_bytes` and includes no toolchain header. A quoted
   header name is read as it is written, escapes and all, so the path goes
   in unescaped; Foreign refuses one holding a double quote or a line break. *)
let file ~header (entries : (entry * C_interface.func) list) =
  let b = Buffer.create 1024 in
  Buffer.add_string b (Printf.sprintf "#include \"%s\"\n" header);
  Buffer.add_string b "#include <stdint.h>\n";
  Buffer.add_string b "uint8_t *zane_bytes_alloc(__SIZE_TYPE__ __zane_size);\n";
  if List.exists (fun ((e : entry), _) -> e.states <> []) entries then
    Buffer.add_string b
      "extern int zane_concurrent;\n\
       void zane_access_begin(void *__zane_a, const void *__zane_s, int64_t __zane_n, int __zane_f);\n\
       void zane_access_end(void *__zane_a);\n\
       const void *zane_access_text(const void *__zane_b, __SIZE_TYPE__ __zane_n);\n";
  let called = List.sort_uniq compare (List.map (fun ((e : entry), _) -> e.c_function) entries) in
  List.iter (fun c -> Buffer.add_string b (Printf.sprintf "#undef %s\n" c)) called;
  if List.exists (fun ((e : entry), _) -> List.exists keeps e.params) entries then
    Buffer.add_string b keeping;
  List.iteri (fun n (e, f) -> Buffer.add_string b (thunk n e f)) entries;
  Buffer.contents b

(* The interface header among [tables], in the order they are read, that
   declares [name], with its declaration, as the merged table takes it:
   the first to give it a prototype, else the first. *)
let declaring tables name =
  let declared =
    List.filter_map
      (fun (header, (t : C_interface.t)) -> Option.map (fun f -> (header, f)) (List.assoc_opt name t.C_interface.functions))
      tables
  in
  match List.find_opt (fun (_, (f : C_interface.func)) -> match f.ty with C_interface.Function _ -> true | _ -> false) declared with
  | Some d -> Some d
  | None -> List.nth_opt declared 0

(* [entries] grouped into the files of the headers that declare their C
   functions, in the order the headers are read, each file's thunks in the
   order of their labels: a release's consumer writes a dependency's glue
   again from the thunks its own calls reach first, and the file's text,
   which ffi-F3 keys its module by, must be the publisher's
   (docs/design/ffi.md ffi-F13). *)
let files tables entries =
  let entries = List.sort_uniq (fun (a : entry) (b : entry) -> compare a.label b.label) entries in
  let placed = List.map (fun (e : entry) -> (e, declaring tables e.c_function)) entries in
  List.filter_map
    (fun (header, _) ->
      match List.filter_map (function e, Some (h, f) when h = header -> Some (e, f) | _ -> None) placed with
      | [] -> None
      | mine -> Some (header, file ~header mine))
    tables

(* What a function value's C entry passes (docs/design/ffi.md
   ffi-F11): a scalar of the C type given, a `Bool` as `_Bool`, no value, a
   struct of scalars, arrays of them and such structs, laid out as the
   Zane value type is, a `zane_bytes` or `zane_span` C lends, which the
   slot holds as a handle whose room is [unit] per element, its count and
   room 32 bits wide when [narrow], a pointer, an array's or a C
   object's, a context, the `void *` C hands back (spec ffi.md §3.8), a
   `zane_span` a record holds, or a value of the C type [c] whose lists are
   views, converted by [plan]: from C's layout into the slot for a
   parameter, and from the slot into C's for an exported lambda's lent
   result, whose blocks the runtime keeps with the subject. *)
type shape =
  | Value of string
  | Truth
  | Nothing
  | Record of (shape * int option) list
  | View of { unit : int; narrow : bool }
  | Pointer
  | Context
  | Span
  | Converted of { c : shape; plan : plan }

(* A lambda's C entry, under [label], calling its adapter [adapter]. An
   [export] is an exported lambda's C function (packages.md §8.2), which a
   dynamic library offers its host; every other entry is the program's
   own. *)
type callback = { label : string; adapter : string; params : shape list; result : shape; export : bool }

(* The file of the C entries [callbacks]: it includes nothing, so it needs
   no C library's headers, and declares a struct for each record shape. *)
let callbacks_file (callbacks : callback list) =
  let b = Buffer.create 1024 in
  let structs = Buffer.create 256 in
  let named = Hashtbl.create 8 in
  let view = ref false in
  let line fmt = Printf.ksprintf (fun s -> Buffer.add_string b s; Buffer.add_char b '\n') fmt in
  let rec c_type = function
    | Value c -> c
    | Truth -> "_Bool"
    | Nothing -> "void"
    | View _ | Span ->
        if not !view then begin
          view := true;
          Buffer.add_string structs "struct __zane_view { const void *__zane_d; __SIZE_TYPE__ __zane_n; };\n"
        end;
        "struct __zane_view"
    | Converted { c; _ } -> c_type c
    | Pointer -> "const void *"
    | Context -> "void *"
    | Record members as r -> (
        match Hashtbl.find_opt named r with
        | Some n -> n
        | None ->
            let fields =
              List.mapi
                (fun i (m, count) ->
                  let t = c_type m in
                  match count with
                  | Some n -> Printf.sprintf "%s __zane_f%d[%d];" t i n
                  | None -> Printf.sprintf "%s __zane_f%d;" t i)
                members
            in
            let n = Printf.sprintf "struct __zane_s%d" (Hashtbl.length named) in
            Hashtbl.replace named r n;
            Buffer.add_string structs (Printf.sprintf "%s { %s };\n" n (String.concat " " fields));
            n)
  in
  (* A DLL offers the functions it marks `dllexport`, and an ELF or Mach-O
     library those of default visibility; the program's own entries are
     hidden where the object format has visibility. *)
  line "#if defined(_WIN32)";
  line "#define __ZANE_EXPORT __declspec(dllexport)";
  line "#define __ZANE_OWN";
  line "#else";
  line "#define __ZANE_EXPORT __attribute__((visibility(\"default\")))";
  line "#define __ZANE_OWN __attribute__((visibility(\"hidden\")))";
  line "#endif";
  (* An export's call of its adapter is a host's call, whose context's range
     is `fixed-region` (runtime/snapshot.c). *)
  if List.exists (fun (c : callback) -> c.export) callbacks then begin
    line "extern _Thread_local int zane_host_call;";
    (* C may call an export from a thread of its own at any time, so from
       the start an access may run beside another (ffi-F23). *)
    line "void zane_access_always(void);";
    line "__attribute__((constructor)) static void __zane_exports(void) { zane_access_always(); }"
  end;
  let converts (c : callback) = List.exists (function Converted _ -> true | _ -> false) (c.result :: c.params) in
  if List.exists converts callbacks then Buffer.add_string b keeping;
  let counts = function View { narrow; _ } -> narrow | Converted _ -> true | _ -> false in
  if List.exists (fun (c : callback) -> List.exists counts c.params) callbacks then Buffer.add_string b counting;
  if List.exists (fun (c : callback) -> match c.result with Converted _ -> true | _ -> false) callbacks then
    line "void zane_c_held_keep(const void *__zane_object, void *__zane_kept);";
  List.iteri
    (fun n (c : callback) ->
      let name = Printf.sprintf "__zane_entry_%d" n and adapter = Printf.sprintf "__zane_adapter_%d" n in
      let of_c i = Printf.sprintf "__zane_of_c_%d_%d" n i and to_c = Printf.sprintf "__zane_to_c_%d" n in
      List.iteri
        (fun i p -> match p with Converted { plan; _ } -> Buffer.add_string b (converters ~name:(of_c i) ~to_c:false plan) | _ -> ())
        c.params;
      (match c.result with Converted { plan; _ } -> Buffer.add_string b (converters ~name:to_c ~to_c:true plan) | _ -> ());
      let converted = List.exists (function Converted _ -> true | _ -> false) c.params in
      let params = List.mapi (fun i p -> Printf.sprintf "%s __zane_a%d" (c_type p) i) c.params in
      let params = if params = [] then "void" else String.concat ", " params in
      let result = c_type c.result in
      let offered = if c.export then "__ZANE_EXPORT" else "__ZANE_OWN" in
      line "void %s(void *const *__zane_args, void *__zane_result) __asm__(\"%s\");" adapter (escaped c.adapter);
      line "%s %s %s(%s) __asm__(\"%s\");" offered result name params (escaped c.label);
      line "__attribute__((no_stack_protector)) %s %s %s(%s) {" offered result name params;
      List.iteri
        (fun i p ->
          match p with
          | Truth -> line "  unsigned char __zane_b%d = __zane_a%d;" i i
          (* A string's or a list's handle: its bytes, its length, which
             [counting] checks where the handle holds it in 32 bits, and
             the room of a block that long, so that the adapter's copy,
             which copies only a handle with room, gives the function value
             a block of its own. The handle is never released. *)
          | View { narrow = true; _ } ->
              line "  unsigned int __zane_n%d = __zane_count(__zane_a%d.__zane_n);" i i;
              line "  struct { const void *__zane_d; unsigned int __zane_n, __zane_r; } __zane_b%d = { __zane_a%d.__zane_d, __zane_n%d, __zane_n%d };"
                i i i i
          | View { unit; narrow = false } ->
              line "  struct { const void *__zane_d; long long __zane_n, __zane_r; } __zane_b%d = { __zane_a%d.__zane_d, (long long)__zane_a%d.__zane_n, (long long)(__zane_a%d.__zane_n * %d) };"
                i i i i unit
          (* A value whose lists are views: converted into Zane's layout,
             through blocks freed once the adapter returns, by when the
             adapter has copied them. *)
          | Converted { plan; _ } ->
              if i = 0 || not (List.exists (function Converted _ -> true | _ -> false) (List.filteri (fun j _ -> j < i) c.params))
              then line "  void *__zane_k = 0;";
              line "  unsigned char __zane_b%d[%d] __attribute__((aligned(16)));" i (max 1 plan.top.zane_size);
              line "  __builtin_memset(__zane_b%d, 0, sizeof __zane_b%d);" i i;
              line "  %s((const unsigned char *)&__zane_a%d, __zane_b%d, &__zane_k);" (of_c i) i i
          | _ -> ())
        c.params;
      let slot i p =
        match p with
        | Truth | View _ -> Printf.sprintf "&__zane_b%d" i
        | Converted _ -> Printf.sprintf "__zane_b%d" i
        | _ -> Printf.sprintf "&__zane_a%d" i
      in
      (match c.params with
      | [] -> line "  void *__zane_args[1] = { 0 };"
      | ps -> line "  void *__zane_args[] = { %s };" (String.concat ", " (List.mapi slot ps)));
      let call slot =
        if c.export then begin
          line "  int __zane_host = zane_host_call;";
          line "  zane_host_call = 1;";
          line "  %s(__zane_args, %s);" adapter slot;
          line "  zane_host_call = __zane_host;"
        end
        else line "  %s(__zane_args, %s);" adapter slot;
        if converted then line "  __zane_release(__zane_k);"
      in
      (match c.result with
      | Nothing -> call "0"
      | Truth ->
          line "  unsigned char __zane_r = 0;";
          call "&__zane_r";
          line "  return __zane_r != 0;"
      (* A list an exported lambda lends C (packages.md §8.2): the adapter
         writes the list's handle, whose bytes and count C's view takes. *)
      | View { narrow; _ } ->
          let w = if narrow then "unsigned int" else "long long" in
          line "  struct { const void *__zane_d; %s __zane_n, __zane_r; } __zane_h;" w;
          line "  __builtin_memset(&__zane_h, 0, sizeof __zane_h);";
          call "&__zane_h";
          line "  %s __zane_r = { __zane_h.__zane_d, (__SIZE_TYPE__)__zane_h.__zane_n };" result;
          line "  return __zane_r;"
      (* A value an exported lambda lends C whose lists are views (packages.md
         §8.2): the adapter writes it in Zane's layout, and its conversion
         into C's takes blocks that the subject's scope keeps until the next
         call that borrows the subject mutably, or ends it, ends the value
         (runtime/held.c). The subject is the first parameter. *)
      | Converted { plan; _ } ->
          line "  unsigned char __zane_h[%d] __attribute__((aligned(16)));" (max 1 plan.top.zane_size);
          line "  __builtin_memset(__zane_h, 0, sizeof __zane_h);";
          call "__zane_h";
          line "  %s __zane_r;" result;
          line "  __builtin_memset(&__zane_r, 0, sizeof __zane_r);";
          line "  void *__zane_kept = 0;";
          line "  %s(__zane_h, (unsigned char *)&__zane_r, &__zane_kept);" to_c;
          line "  if (__zane_kept) zane_c_held_keep(__zane_a0, __zane_kept);";
          line "  return __zane_r;"
      | _ ->
          line "  %s __zane_r;" result;
          line "  __builtin_memset(&__zane_r, 0, sizeof __zane_r);";
          call "&__zane_r";
          line "  return __zane_r;");
      line "}")
    callbacks;
  Buffer.contents structs ^ Buffer.contents b
