(* The map's data: nodes and the edges between them, and the JSON the page reads.

   A node is a library, a source file (an OCaml module or a C file), or an item
   in one: an OCaml value, type, exception or `external`, a C function or
   struct. Each node names its parent, so the page rolls item edges up to
   modules and libraries itself; the tool stores every edge once, between the
   two most specific nodes it connects.

   Edge kinds:
   - `uses`: an OCaml item refers to a value.
   - `type`: an OCaml item names a type in a type expression it writes.
   - `data`: an OCaml item builds, matches or reads the fields of a value of a
     type (a constructor or a record field), drawn to that type.
   - `calls`: a C function calls or takes the address of a C function.
   - `struct`: a C function uses a struct.
   - `external`: an OCaml `external` names the C symbol a stub file defines.
   - `emits`: an OCaml item holds a string literal equal to the name of a
     runtime function, which is how codegen emits a call into the runtime. *)

type node = {
  id : string;
  kind : string;
  name : string;
  parent : string option;
  file : string option;
  line : int;
}

type t = {
  nodes : (string, node) Hashtbl.t;
  edges : (string * string * string, unit) Hashtbl.t;
}

let create () = { nodes = Hashtbl.create 4096; edges = Hashtbl.create 16384 }

let add_node graph node =
  if not (Hashtbl.mem graph.nodes node.id) then Hashtbl.replace graph.nodes node.id node

let mem graph id = Hashtbl.mem graph.nodes id

(* An edge to the node it starts from carries nothing, and an edge to a node
   the map does not hold (a standard-library value, a vendored C symbol) would
   point nowhere, so both are dropped here. *)
let add_edge graph ~kind ~from ~into =
  if from <> into && mem graph from && mem graph into then
    Hashtbl.replace graph.edges (from, into, kind) ()

let json_string buffer s =
  Buffer.add_char buffer '"';
  String.iter
    (fun c ->
      match c with
      | '"' -> Buffer.add_string buffer "\\\""
      | '\\' -> Buffer.add_string buffer "\\\\"
      | '\n' -> Buffer.add_string buffer "\\n"
      | '<' -> Buffer.add_string buffer "\\u003c"
      | c when Char.code c < 0x20 -> Printf.bprintf buffer "\\u%04x" (Char.code c)
      | c -> Buffer.add_char buffer c)
    s;
  Buffer.add_char buffer '"'

let json_option buffer = function
  | None -> Buffer.add_string buffer "null"
  | Some s -> json_string buffer s

let json_node buffer node =
  Buffer.add_string buffer "{\"id\":";
  json_string buffer node.id;
  Buffer.add_string buffer ",\"kind\":";
  json_string buffer node.kind;
  Buffer.add_string buffer ",\"name\":";
  json_string buffer node.name;
  Buffer.add_string buffer ",\"parent\":";
  json_option buffer node.parent;
  Buffer.add_string buffer ",\"file\":";
  json_option buffer node.file;
  Printf.bprintf buffer ",\"line\":%d}" node.line

let json_edge buffer (from, into, kind) =
  Buffer.add_char buffer '[';
  json_string buffer from;
  Buffer.add_char buffer ',';
  json_string buffer into;
  Buffer.add_char buffer ',';
  json_string buffer kind;
  Buffer.add_char buffer ']'

let add_list buffer add items =
  List.iteri
    (fun i item ->
      if i > 0 then Buffer.add_string buffer ",\n";
      add buffer item)
    items

(* The JSON is sorted, so two runs over the same tree write the same bytes and
   the golden test can hold it. The `<` escape keeps the text safe inside the
   page's `<script>` element. *)
let to_json graph =
  let nodes =
    Hashtbl.fold (fun _ node acc -> node :: acc) graph.nodes []
    |> List.sort (fun a b -> compare a.id b.id)
  in
  let edges = Hashtbl.fold (fun edge () acc -> edge :: acc) graph.edges [] |> List.sort compare in
  let buffer = Buffer.create (1 lsl 20) in
  Buffer.add_string buffer "{\"nodes\":[\n";
  add_list buffer json_node nodes;
  Buffer.add_string buffer "\n],\"edges\":[\n";
  add_list buffer json_edge edges;
  Buffer.add_string buffer "\n]}\n";
  Buffer.contents buffer
