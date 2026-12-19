(* What a package's interface headers declare (spec ffi.md §2.1,
   docs/design/ffi.md ffi-F6), read from clang's AST rather than parsed here.

   Each interface header is compiled alone with the package's flags, since
   two headers that are each valid need not be valid together. For each
   header, the linked clang writes every function, variable and typedef
   whose expansion location is in that header, and every struct those
   declarations reach, laid out for the build's target (clang_stubs.cpp).
   A declaration made only by an included header is not in the table: only
   the C compiler sees such a header.

   Every type is canonical, so a typedef is read as the type it names. An
   integer type carries its size and its width (the number of bits that
   hold its value), both taken from the target's own information. *)

type ctype =
  | Void
  | Bool
  (* The integer type's size and width in bits, its C name, as `unsigned
     long`, and the standard typedef it was written through, as `int64_t`,
     if any. The spec's types name both the C name and the typedef (spec
     ffi.md §3.3), and the canonical `long` alone does not record that the
     source wrote `int64_t`. *)
  | Int of { signed : bool; size : int; width : int; name : string; standard : string option }
  (* The floating type's size in bits, whether it is IEEE 754 binary32 or
     binary64, and its C name. *)
  | Float of { size : int; ieee : bool; name : string }
  (* Whether the pointee is `const`, and the pointee's type. *)
  | Pointer of { const : bool; pointee : ctype }
  (* A struct or union, identified the way C spells it: `struct` or
     `union` and its tag, as `struct file`, or the typedef that names an
     anonymous struct or union, as `vec3`. Tags and typedef names live in
     separate namespaces, and this identity keeps them apart. *)
  | Record of { union : bool; name : string }
  | Array of { count : int; element : ctype }
  | Function of { params : ctype list; result : ctype; variadic : bool }
  (* A function declared without a prototype, as `int f();`. *)
  | Unprototyped of { result : ctype }
  (* Any other C type, such as an enum, a vector or a complex type, by its
     spelling. *)
  | Other of string

(* Whether [c] is `const char *`, the C type a string parameter may be
   passed as when it is terminated (spec ffi.md §3.4). *)
let is_c_string = function
  | Pointer { const = true; pointee = Int { size = 8; name = "char"; _ } } -> true
  | _ -> false

type field = { field : string; ty : ctype; offset : int; bit_width : int option }

type record = {
  union : bool;
  (* Whether an interface header declares this record. A handle's C type
     must be declared there (spec ffi.md §4.1). *)
  declared : bool;
  (* The record's size, alignment and fields, when the record is
     complete. *)
  layout : layout option;
}

and layout = { size : int; align : int; fields : field list }

(* A function's type, whether it has external linkage, and the types of
   its parameters and result as the header spells them. The glue uses
   these spellings to name the types (docs/design/ffi.md ffi-F8). *)
type func = { ty : ctype; external_ : bool; spelled : string list; spelled_result : string }
(* A variable's type is read without its top-level `const`, which
   [constant] keeps. *)
type var = { ty : ctype; external_ : bool; thread_local : bool; constant : bool }

(* A package's table of declarations, by name, and the variables its C
   code defines with external linkage. Those variables come from the
   package's compiled sources rather than its headers, and a foreign
   capability's global names one of them (spec ffi.md §5.1). Each is
   paired with the object it is: its own name, or for an alias the name
   of its target, so two names for one object pair with one name. *)
type t = {
  functions : (string * func) list;
  variables : (string * var) list;
  typedefs : (string * ctype) list;
  records : (string * record) list;
  reached : (string * string) list;
  defined : (string * string) list;
}

let empty = { functions = []; variables = []; typedefs = []; records = []; reached = []; defined = [] }

exception Malformed of string

let number w = match int_of_string_opt w with Some n -> n | None -> raise (Malformed (w ^ " is no number"))

(* The words of [text]: bare tokens, and names written as their length in
   bytes, `:`, and their bytes. A name written this way may contain
   spaces. *)
let words text =
  let n = String.length text in
  let rec skip i = if i < n && text.[i] = ' ' then skip (i + 1) else i in
  let rec go i acc =
    let i = skip i in
    if i >= n then List.rev acc
    else
      let j = ref i in
      while !j < n && text.[!j] <> ' ' && text.[!j] <> ':' do incr j done;
      if !j < n && text.[!j] = ':' then
        let len = number (String.sub text i (!j - i)) in
        if len < 0 || !j + 1 + len > n then raise (Malformed "a name runs past the end of the table");
        go (!j + 1 + len) (String.sub text (!j + 1) len :: acc)
      else go !j (String.sub text i (!j - i) :: acc)
  in
  go 0 []

let read text =
  let ws = ref (words text) in
  let next () = match !ws with w :: rest -> ws := rest; w | [] -> raise (Malformed "the table ended early") in
  let int () = number (next ()) in
  let flag () = next () = "1" in
  let rec ty () =
    match next () with
    | "V" -> Void
    | "B" -> Bool
    | "I" ->
        let signed = next () = "s" in
        let size = int () in
        let width = int () in
        let name = next () in
        let standard = match next () with "" -> None | s -> Some s in
        Int { signed; size; width; name; standard }
    | "F" ->
        let size = int () in
        let ieee = flag () in
        Float { size; ieee; name = next () }
    | "P" ->
        let const = flag () in
        Pointer { const; pointee = ty () }
    | "R" ->
        let union = next () = "u" in
        Record { union; name = next () }
    | "A" ->
        let count = int () in
        Array { count; element = ty () }
    | "N" ->
        let variadic = flag () in
        let n = int () in
        let params = List.init n (fun _ -> ty ()) in
        Function { params; result = ty (); variadic }
    | "K" -> Unprototyped { result = ty () }
    | "O" -> Other (next ())
    | w -> raise (Malformed ("no type is written " ^ w))
  in
  let field () =
    let field = next () in
    let ty = ty () in
    let offset = int () in
    let bit_width = match int () with -1 -> None | w -> Some w in
    { field; ty; offset; bit_width }
  in
  let record () =
    let union = next () = "u" in
    let declared = flag () in
    let layout =
      if flag () then
        let size = int () in
        let align = int () in
        let n = int () in
        Some { size; align; fields = List.init n (fun _ -> field ()) }
      else None
    in
    { union; declared; layout }
  in
  let rec entries t =
    match !ws with
    | [] -> t
    | _ -> (
        match next () with
        | "fun" ->
            let name = next () in
            let external_ = flag () in
            let ty = ty () in
            let spelled = List.init (int ()) (fun _ -> next ()) in
            let f = { ty; external_; spelled; spelled_result = next () } in
            entries { t with functions = (name, f) :: t.functions }
        | "var" ->
            let name = next () in
            let external_ = flag () in
            let thread_local = flag () in
            let constant = flag () in
            let v = { ty = ty (); external_; thread_local; constant } in
            entries { t with variables = (name, v) :: t.variables }
        | "typedef" ->
            let name = next () in
            entries { t with typedefs = (name, ty ()) :: t.typedefs }
        | "rec" ->
            let name = next () in
            entries { t with records = (name, record ()) :: t.records }
        | "reach" ->
            let name = next () in
            entries { t with reached = (name, next ()) :: t.reached }
        | w -> raise (Malformed ("no entry is written " ^ w)))
  in
  let t = entries empty in
  {
    functions = List.rev t.functions;
    variables = List.rev t.variables;
    typedefs = List.rev t.typedefs;
    records = List.rev t.records;
    reached = List.rev t.reached;
    defined = [];
  }

(* Two tables merged into one, keeping each name's first entry in the
   order the headers are read. A struct that one header declares and
   another completes is taken as declared and complete. A function that
   one header declares without a prototype and another with a prototype is
   taken with the prototype, as C's composite type is. *)
let merge a b =
  let union_by_name xs ys = xs @ List.filter (fun (n, _) -> not (List.mem_assoc n xs)) ys in
  let records =
    List.map
      (fun (n, (r : record)) ->
        match List.assoc_opt n b.records with
        | Some (r' : record) ->
            (n, { r with declared = r.declared || r'.declared; layout = (if r.layout = None then r'.layout else r.layout) })
        | None -> (n, r))
      a.records
  in
  let functions =
    List.map
      (fun (n, (f : func)) ->
        match (f.ty, List.assoc_opt n b.functions) with
        | Unprototyped _, Some ({ ty = Function _; _ } as f') -> (n, { f' with external_ = f.external_ })
        | _ -> (n, f))
      a.functions
  in
  {
    functions = union_by_name functions b.functions;
    variables = union_by_name a.variables b.variables;
    typedefs = union_by_name a.typedefs b.typedefs;
    records = union_by_name records b.records;
    reached = union_by_name a.reached b.reached;
    defined = union_by_name a.defined b.defined;
  }

(* A type as C writes it, for a diagnostic. *)
let rec to_string = function
  | Void -> "void"
  | Bool -> "bool"
  | Int { standard = Some name; _ } | Int { name; _ } | Float { name; _ } -> name
  | Pointer { pointee = Function { params; result; variadic }; _ } ->
      Printf.sprintf "%s (*)(%s%s)" (to_string result)
        (match params with [] when not variadic -> "void" | _ -> String.concat ", " (List.map to_string params))
        (if variadic then ", ..." else "")
  | Pointer { const; pointee } -> (if const then "const " else "") ^ to_string pointee ^ " *"
  | Record { name; _ } -> name
  | Array { count; element } -> Printf.sprintf "%s[%d]" (to_string element) count
  | Function { params = []; result; variadic = false } -> to_string result ^ " (void)"
  | Function { params; result; variadic } ->
      Printf.sprintf "%s (%s%s)" (to_string result)
        (String.concat ", " (List.map to_string params))
        (if variadic then ", ..." else "")
  | Unprototyped { result } -> to_string result ^ " ()"
  | Other s -> s
