(* The interface of [Switches] (lib/switches/switches.ml): the switches the
   other modules of the compiler read, the table of every variable, and the
   values a test gives in place of the environment's. Each value is
   described where switches.ml defines it. A module outside this file
   cannot declare a variable, so [all] holds every variable the compiler
   reads. *)

type home = Experiment of string | Design of string | Tooling
type variable = { name : string; about : string; home : home; default : string }
type 'a t

(* Layout and memory (docs/experiments/goose-comparison) *)
val frame_refs : bool t
val frame_refs_check : bool t
val image_boxes : bool t
val chunk_boxes : bool option t
val niche_sums : bool t
val bump_regions : bool t
val one_box : bool t
val pooled_variants : bool t
val packed_nodes : bool t
val pool_registers : bool t
val pool_unchecked : bool t
val loop_pushes : bool t
val light_scopes : bool t
val hoist_handles : bool t
val loop_ranges : bool t
val assign_let : bool t
val partial_inline : bool t

(* Loops and memory access *)
val prefetch : bool t
val interleave : bool t
val interleave_ways : int t
val interleave_report : bool t
val frame_scopes : bool t
val frame_scopes_debug : bool t
val tsan : bool t

(* Tooling *)
val cc : string option t
val bitcode_cc : string option t
val runtime_objects : string option t
val cache_dir : string option t
val verbose : bool t
val dump_opt : string option t

(* The switches of docs/experiments/simd-map. *)
val simd_map : bool t
val simd_loops : bool t
val simd_report : bool t
val target_cpu : string option t
val lend_held : bool t
val ordered_reductions : bool t
val all : variable list
val get : 'a t -> 'a

type binding

val set : 'a t -> string option -> binding
val with_values : binding list -> (unit -> 'b) -> 'b
val report : unit -> string list
