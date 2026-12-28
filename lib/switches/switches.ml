(* The `ZANE_*` environment variables the compiler reads, each declared once
   here with what it changes, its default and the experiment or design note
   it belongs to. No other module reads a `ZANE_*` variable:
   `just check-central-modules` fails on a `Sys.getenv` of one outside this
   file.

   A process reads every variable once, at its first call to [get], so a
   long-running process such as the language server answers every call
   from one reading. Each variable's [decode] turns its text into the value
   [get] returns (`0` turns off a switch that is on by default, `1` turns on
   a switch that is off by default), so two modules that call [get] on one
   switch receive the same value.

   `zanec --switches` prints the table [report] makes: every variable, its
   value in this process and its default. *)

(* Where a variable belongs: an experiment's directory under
   `docs/experiments/`, a design note under `docs/design/`, or [Tooling], a
   variable that names a program or a directory or reports on a build and
   changes no generated code. *)
type home = Experiment of string | Design of string | Tooling

(* A variable as the table lists it: its name, what it changes, its home,
   and its default in words. *)
type variable = { name : string; about : string; home : home; default : string }

(* A switch: a variable and how its value, [None] when unset, decodes. *)
type 'a t = { variable : variable; decode : string option -> 'a }

(* Every variable, in the order declared below. *)
let declared : variable list ref = ref []

let declare name ~about ~home ~default decode =
  let variable = { name; about; home; default } in
  declared := variable :: !declared;
  { variable; decode }

(* On unless set to `0`. *)
let on_unless_zero name ~about ~home =
  declare name ~about ~home ~default:"on; `0` turns it off" (fun v -> v <> Some "0")

(* Off unless set to `1`. *)
let off_unless_one name ~about ~home =
  declare name ~about ~home ~default:"off; `1` turns it on" (fun v -> v = Some "1")

(* A non-empty value, or [None]. *)
let text name ~about ~home ~default =
  declare name ~about ~home ~default (function Some "" | None -> None | Some s -> Some s)

let goose = Experiment "goose-comparison"

(* ---------------------------------------------------------------------- *)
(* Layout and memory (docs/experiments/goose-comparison)                  *)
(* ---------------------------------------------------------------------- *)

let frame_refs =
  on_unless_zero "ZANE_FRAME_REFS" ~home:goose
    ~about:
      "a stored reference is its 32-bit distance from the program image's start (Cgt.Ref32.frames)"

let frame_refs_check =
  off_unless_one "ZANE_FRAME_REFS_CHECK" ~home:goose
    ~about:"an encoded frame reference is checked to fit 32 bits, and the program traps if not"

let image_boxes =
  on_unless_zero "ZANE_IMAGE_BOXES" ~home:goose
    ~about:
      "a boxed member is stored in 32 bits as its distance from the image (Cgt.Ref32.image_boxes)"

(* [Some true] with `1`, [Some false] with `0`, and [None] otherwise, which
   leaves the choice to the target (Cgt.Ref32.chunk_boxes). *)
let chunk_boxes =
  declare "ZANE_CHUNK_BOXES" ~home:goose
    ~about:"a boxed member is stored in 32 bits as its MiB's number (Cgt.Ref32.chunk_boxes)"
    ~default:"on for a Mach-O target, off otherwise; `1` turns it on, `0` off" (function
    | Some "1" -> Some true
    | Some "0" -> Some false
    | Some _ | None -> None)

let niche_sums =
  on_unless_zero "ZANE_NICHE_SUMS" ~home:goose
    ~about:
      "a sum whose first case carries nothing and whose other cases carry a 32-bit box is one word"

let bump_regions =
  off_unless_one "ZANE_BUMP_REGIONS" ~home:goose
    ~about:"a block is taken only at the innermost region's frontier, and never popped"

let one_box =
  on_unless_zero "ZANE_ONE_BOX" ~home:goose
    ~about:"a cycle of types is broken by one box, not one per member on it (Tst.Types.boxed)"

let pooled_variants =
  off_unless_one "ZANE_POOLED_VARIANTS" ~home:goose
    ~about:"a variant whose payload leads back to it is pooled (docs/design/lowering.md low-L5)"

let packed_nodes =
  off_unless_one "ZANE_PACKED_NODES" ~home:goose
    ~about:"a node's sum and its payload struct are packed, with a one-byte tag"

let pool_registers =
  off_unless_one "ZANE_POOL_REGISTERS" ~home:goose
    ~about:"a function that builds into a pool keeps its items, count and room in slots of its own"

let pool_unchecked =
  off_unless_one "ZANE_POOL_UNCHECKED" ~home:goose
    ~about:"a push into a pool does not check its room; implies ZANE_POOL_REGISTERS"

let loop_pushes =
  on_unless_zero "ZANE_LOOP_PUSHES" ~home:goose
    ~about:
      "a loop's calls of a function that is one push are written out as the push, and room is made \
       before the loop"

let light_scopes =
  on_unless_zero "ZANE_LIGHT_SCOPES" ~home:goose
    ~about:"a loop body that keeps nothing in its region opens none (Codegen.Loop_shapes.light)"

let hoist_handles =
  on_unless_zero "ZANE_HOIST_HANDLES" ~home:goose
    ~about:"a list's items and count are read before a loop that does not change them"

let loop_ranges =
  off_unless_one "ZANE_LOOP_RANGES" ~home:goose
    ~about:"a loop's element accesses are checked once, as a range, before the loop"

let assign_let =
  on_unless_zero "ZANE_ASSIGN_LET" ~home:goose
    ~about:"a value moved into a place it alone takes is built there (Cgt.Regions)"

let partial_inline =
  on_unless_zero "ZANE_PARTIAL_INLINE" ~home:goose
    ~about:"a function's calls to itself are preceded by a copy of its base case (Optimize.Peel)"

(* ---------------------------------------------------------------------- *)
(* Loops and memory access                                                *)
(* ---------------------------------------------------------------------- *)

let prefetch =
  on_unless_zero "ZANE_PREFETCH" ~home:(Experiment "prefetch-reorder")
    ~about:"a loop that reads lists far apart prefetches the elements later iterations read"

let interleave =
  on_unless_zero "ZANE_INTERLEAVE" ~home:(Design "interleaving.md")
    ~about:"a counted loop holding a walk runs several iterations at once"

(* The slots a loop runs at once: from 2 to 128, the widest the model
   measured, and 32 otherwise; each slot is a copy of the body, so a wider
   setting is ignored rather than allowed to blow the build up. *)
let interleave_ways =
  declare "ZANE_INTERLEAVE_WAYS" ~home:(Design "interleaving.md")
    ~about:"the iterations an interleaved loop runs at once, from 2 to 128" ~default:"32" (fun v ->
      match Option.bind v int_of_string_opt with Some w when w >= 2 && w <= 128 -> w | _ -> 32)

let interleave_report =
  off_unless_one "ZANE_INTERLEAVE_REPORT" ~home:(Design "interleaving.md")
    ~about:
      "names each loop holding a walk that was interleaved and, for the rest, the check that \
       refused it"

let frame_scopes =
  off_unless_one "ZANE_FRAME_SCOPES" ~home:(Experiment "langarena-vs-goose")
    ~about:"a frame's accesses get alias scopes, so LLVM knows they touch no list's blocks"

let frame_scopes_debug =
  off_unless_one "ZANE_FRAME_SCOPES_DEBUG" ~home:(Experiment "langarena-vs-goose")
    ~about:"reports the alias scopes ZANE_FRAME_SCOPES makes for each frame"

let tsan =
  off_unless_one "ZANE_TSAN" ~home:(Experiment "subject-regions")
    ~about:"every function is built for ThreadSanitizer"

(* ---------------------------------------------------------------------- *)
(* Tooling                                                                *)
(* ---------------------------------------------------------------------- *)

let cc =
  text "ZANE_CC" ~home:Tooling ~about:"the C compiler that compiles C and links"
    ~default:"a released toolchain's `zig cc`, else `clang`"

let bitcode_cc =
  text "ZANE_BITCODE_CC" ~home:Tooling ~about:"the C compiler that compiles the runtime's bitcode"
    ~default:"the one ZANE_CC names"

let runtime_objects =
  text "ZANE_RUNTIME_OBJECTS" ~home:Tooling
    ~about:"the directory of runtimes made beforehand, for a compiler that is not a release's"
    ~default:"a release's own; none otherwise"

let cache_dir =
  text "ZANE_CACHE_DIR" ~home:Tooling
    ~about:"the directory that keeps compiled files between builds"
    ~default:"the system's cache directory"

let verbose =
  declare "ZANE_VERBOSE" ~home:Tooling ~about:"reports how a build links"
    ~default:"off; any value turns it on" (function
    | Some "" | None -> false
    | Some _ -> true)

(* The switches of docs/experiments/simd-map. *)
let simd_map =
  off_unless_one "ZANE_SIMD_MAP" ~home:(Experiment "simd-map")
    ~about:"an optimized build runs several iterations of a `map` or `each` at once (Codegen.Widen)"

let simd_loops =
  off_unless_one "ZANE_SIMD_LOOPS" ~home:(Experiment "simd-map")
    ~about:"an optimized build runs several iterations at once of a loop it proves independent (Codegen.Widen)"

let simd_report =
  off_unless_one "ZANE_SIMD_REPORT" ~home:(Experiment "simd-map")
    ~about:"an optimized build lists the program's loops, and for each whether it runs several iterations at once (Codegen.Simd_report)"

let target_cpu =
  text "ZANE_TARGET_CPU" ~home:(Experiment "simd-map") ~default:"the target's baseline"
    ~about:"the processor an optimized build is for, by LLVM's name (Codegen.Build.cpu)"

let lend_held =
  off_unless_one "ZANE_LEND_HELD" ~home:(Experiment "simd-map")
    ~about:"a `!` call on an element reads a large argument in its caller's place rather than in a copy"

let ordered_reductions =
  off_unless_one "ZANE_ORDERED_REDUCTIONS" ~home:(Experiment "simd-map")
    ~about:"LLVM vectorizes a loop that adds floats, making the additions one by one in order"

let dump_opt =
  text "ZANE_DUMP_OPT" ~home:Tooling ~about:"the path the optimized module is printed to as LLVM IR"
    ~default:"none"

(* ---------------------------------------------------------------------- *)
(* Reading                                                                *)
(* ---------------------------------------------------------------------- *)

let all = List.rev !declared

(* Each variable's value, read from the environment once. *)
let environment = lazy (List.map (fun v -> (v.name, Sys.getenv_opt v.name)) all)

(* Values a test gives in place of the environment's, innermost first. *)
let given : (string * string option) list ref = ref []

let value name =
  match List.assoc_opt name !given with
  | Some v -> v
  | None -> List.assoc name (Lazy.force environment)

(* The value of [switch]. *)
let get switch = switch.decode (value switch.variable.name)

(* A value a test gives a switch's variable: [None] reads as unset. *)
type binding = string * string option

let set switch value = (switch.variable.name, value)

(* Runs [f] with each variable of [bindings] reading as given instead of as
   the environment gives it, for a test that compares two settings in one
   process. *)
let with_values bindings f =
  let before = !given in
  given := bindings @ before;
  Fun.protect ~finally:(fun () -> given := before) f

(* The table `zanec --switches` prints: for each variable, its name, its
   value in this process ("unset" when it has none), its default, its home
   and what it changes, one line each. *)
let report () =
  let home = function
    | Experiment dir -> "docs/experiments/" ^ dir
    | Design note -> "docs/design/" ^ note
    | Tooling -> "tooling"
  in
  List.map
    (fun v ->
      let value = match value v.name with Some s -> "=" ^ s | None -> " unset" in
      Printf.sprintf "%s%s (default: %s; %s): %s" v.name value v.default (home v.home) v.about)
    all
