(* The linked clang (clang_stubs.cpp). A command line is one clang's driver
   reads, its first word the driver's name; a run gives the front end's output
   and the errors it reported. *)

(* One error or warning the front end reported, at a line and column of
   [file], both counted from one; [file] is empty for an error or warning
   about the command itself. *)
type problem = { file : string; line : int; column : int; message : string }

(* A run's output, meaningful when [ok], and the warnings it gave, which
   never fail the run. *)
type run = { ok : bool; output : string; problems : problem list; warnings : problem list }

type raw_problem = string * int * int * string

external compile_raw : string array -> bool * string * raw_problem list * raw_problem list = "zane_clang_compile"
external preprocess_raw : string array -> bool * string * raw_problem list * raw_problem list = "zane_clang_preprocess"
external interface_raw : string array -> bool * string * raw_problem list * raw_problem list = "zane_clang_interface"
external version : unit -> string = "zane_clang_version"
(* What [bitcode]'s module defines for other modules, each a variable or an
   alias of one. *)
type defined_variable = { name : string; target : string; internal : bool; weak : bool }

(* The variables [bitcode]'s module defines for other modules, each with
   the variable it is (an alias's target), whether that one is internal,
   and whether the definition is weak. *)
external defined_variables_raw : string -> (string * string * bool * bool) list = "zane_bitcode_defined_variables"

let defined_variables bitcode =
  List.map (fun (name, target, internal, weak) -> { name; target; internal; weak }) (defined_variables_raw bitcode)
external private_state : string -> string list = "zane_bitcode_private_state"
external private_identities : string -> string list = "zane_bitcode_private_identities"
external sections : string -> (string * string) list = "zane_bitcode_sections"
external has_assembly : string -> bool = "zane_bitcode_has_assembly"

(* What [bitcode]'s module defines visible to other modules, and whether it
   runs a constructor or destructor of its own. *)
external definitions : string -> string list * bool = "zane_bitcode_definitions"

(* What [bitcode]'s module uses without defining it. *)
external declarations : string -> string list = "zane_bitcode_declarations"

(* The COFF linker directives [bitcode]'s module gives its object, as an
   object's `.drectve` section holds them. *)
external directives : string -> string = "zane_bitcode_directives"
external host_triple : unit -> string = "zane_host_triple"
external triple_parts : string -> string * string * string * string = "zane_triple_parts"

(* Whether an object for [triple] is COFF, which a Windows target's is. *)
let is_coff triple =
  let _, _, os, _ = triple_parts triple in
  os = "windows"

(* Whether [triple] is one of Apple's systems. *)
let is_apple triple =
  let _, _, os, _ = triple_parts triple in
  List.mem os [ "darwin"; "macosx"; "ios"; "tvos"; "watchos"; "xros"; "driverkit" ]

let of_raw (ok, output, problems, warnings) =
  let problem (file, line, column, message) = { file; line; column; message } in
  { ok; output; problems = List.map problem problems; warnings = List.map problem warnings }

(* The driver's name. The linked driver finds nothing through it: every
   directory a compilation searches is given on the command line. *)
let driver = "clang"

(* The module [args]' one source compiles to, as bitcode. *)
let compile args = of_raw (compile_raw (Array.of_list (driver :: args)))

(* [args]' one source preprocessed, with its line markers. *)
let preprocess args = of_raw (preprocess_raw (Array.of_list (driver :: args)))

(* What [args]' one source, an interface header, declares, as the text
   Interface reads. *)
let interface args = of_raw (interface_raw (Array.of_list (driver :: args)))

(* [triple] as LLVM normalizes it. *)
let normalize triple =
  let normal, _, _, _ = triple_parts triple in
  normal

(* Whether two triples name one ABI: the same architecture, operating
   system and environment, as LLVM reads each. The vendor is left out,
   since normalizing keeps it (`pc` stays, a missing one becomes
   `unknown`) and it names no ABI on these targets. *)
let same_abi a b =
  let _, arch_a, os_a, env_a = triple_parts a and _, arch_b, os_b, env_b = triple_parts b in
  arch_a = arch_b && os_a = os_b && env_a = env_b
