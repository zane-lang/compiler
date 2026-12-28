(* The kernels of a program (docs/experiments/gpu-kernels). Lowering writes
   `@primitives$String.kernel(make)` and `mapKernel(make)` as a call of
   [Nodes.kernel_call] on `make`, the conversion of a position, and what the
   layouts of the result and of each argument are. Here every such call
   becomes the text of the shader [Translate] makes.

   A shader's text needs the functions themselves, and a verb such as `fill(n,
   make)` has only parameters that hold them. So a verb whose parameter
   reaches a kernel is copied once for each function its callers pass, and
   the original, which no call names any longer, is dropped. A verb that a
   library exports is refused instead, because the callers of its symbol are in
   objects this build does not see. *)

open Cgt.Nodes
module Traverse = Cgt.Traverse

(* Default: only the call lowering writes is a kernel. *)
let is_kernel (e : Expr.t) = match e.Expr.node with Expr.Call { fn; _ } -> fn = kernel_call | _ -> false

(* What a function value in a body is known to be. *)
type known = Symbol of string | Param of int | Unknown

(* Resolves an expression of [f] to a function: the value of each local that
   one statement fills is that statement's. *)
let resolver (f : Func.t) =
  let filled = Hashtbl.create 16 in
  let fill id v = Hashtbl.replace filled id (match Hashtbl.find_opt filled id with None -> Some v | Some _ -> None) in
  Traverse.walk_stats
    (* Default: no other expression fills a local with a value of its own. *)
    (fun e -> match e.Expr.node with Expr.Held { id; value; _ } -> fill id value | _ -> ())
    (fun s ->
      match s with
      | Stat.Let { id; value } | Stat.Hold { id; value; _ } -> fill id value
      | Stat.Assign { place = { local; deref = false; path = []; _ }; value } -> fill local value
      (* Default: no other statement fills a whole local. *)
      | _ -> ())
    f.Func.body;
  let params = List.mapi (fun i (id, _) -> (id, i)) f.Func.params in
  let rec go seen (e : Expr.t) =
    let local id =
      if List.mem id seen then Unknown
      else
        match (Hashtbl.find_opt filled id, List.assoc_opt id params) with
        | Some (Some v), None -> go (id :: seen) v
        | None, Some i -> Param i
        | _ -> Unknown
    in
    match e.Expr.node with
    | Expr.Function s -> Symbol s
    | Expr.Local id -> local id
    | Expr.Expand { result = Some id; _ } -> local id
    | Expr.Held { value; _ } | Expr.Escape { value; _ } | Expr.Copy { value; _ } | Expr.Convert value -> go seen value
    (* Default: any other expression makes its value while the program runs, so its function is not known. *)
    | _ -> Unknown
  in
  go []

let error fmt = Printf.ksprintf (fun s -> Error (Diagnostic.about_invocation s)) fmt

exception Failed of string

let fail fmt = Printf.ksprintf (fun s -> raise (Failed s)) fmt

(* Default: lowering writes only numbers there. *)
let number (e : Expr.t) = match e.Expr.node with Expr.Int i -> Int64.to_int i | _ -> Diagnostic.bug "kernel: a layout that is no number"

let rec inputs = function
  | [] -> []
  | kind :: size :: rest ->
      let input =
        match number kind with
        | 0 -> Translate.Value
        | 1 -> Translate.Elements (number size)
        | 2 -> Translate.Several
        | _ -> Translate.Each (number size)
      in
      input :: inputs rest
  | [ _ ] -> Diagnostic.bug "kernel: an argument without its layout"

(* The arguments of a kernel's call (Cgt.Lower_data.kernel): the function,
   the conversion of a position when the function takes one, and the
   layouts. *)
let arguments = function
  | positioned :: make :: rest when number positioned = 0 -> (make, None, rest)
  | _ :: make :: index :: rest -> (make, Some index, rest)
  | _ -> Diagnostic.bug "kernel: a call without a function"

let resolved (p : Program.t) =
  let funcs = Hashtbl.create 256 in
  List.iter (fun (f : Func.t) -> Hashtbl.replace funcs f.Func.symbol f) p.Program.funcs;
  let resolvers = Hashtbl.create 64 in
  let resolve (f : Func.t) =
    match Hashtbl.find_opt resolvers f.Func.symbol with
    | Some r -> r
    | None ->
        let r = resolver f in
        Hashtbl.replace resolvers f.Func.symbol r;
        r
  in
  (* The parameters that must be a known function, by function. *)
  let needed = Hashtbl.create 16 in
  let needs f = Option.value ~default:[] (Hashtbl.find_opt needed f) in
  let changed = ref true in
  let need (f : Func.t) e =
    match resolve f e with
    | Symbol _ -> ()
    | Param i ->
        if f.Func.linkage = Linkage.Exported then
          fail
            "`%s` makes a GPU kernel from its parameter, so an object of its own cannot hold it; build its package together with the \
             program that calls it"
            f.Func.symbol;
        if not (List.mem i (needs f.Func.symbol)) then begin
          Hashtbl.replace needed f.Func.symbol (i :: needs f.Func.symbol);
          changed := true
        end
    | Unknown ->
        fail
          "a GPU kernel in `%s` is made from a function value that is not known when the program is built; pass the function itself, \
           not one of several chosen at run time"
          f.Func.symbol
  in
  while !changed do
    changed := false;
    List.iter
      (fun (f : Func.t) ->
        Traverse.walk_stats
          (fun e ->
            match e.Expr.node with
            | Expr.Call { fn; args } when fn = kernel_call ->
                let make, index, _ = arguments args in
                need f make;
                Option.iter (need f) index
            | Expr.Call { fn; args } when Hashtbl.mem needed fn -> List.iter (fun i -> need f (List.nth args i)) (needs fn)
            (* Default: only a call passes a function to a kernel. *)
            | _ -> ())
          ignore f.Func.body)
      p.Program.funcs
  done;
  List.iter
    (fun (f : Func.t) ->
      Traverse.walk_stats
        (fun e ->
          match e.Expr.node with
          | Expr.Function g when Hashtbl.mem needed g ->
              fail "`%s` makes a GPU kernel from its parameter, so it can only be called, not used as a function value" g
          (* Default: only [Function] names a function as a value. *)
          | _ -> ())
        ignore f.Func.body)
    p.Program.funcs;
  let constants = lazy (Optimize.constants p) in
  let texts = Hashtbl.create 8 in
  let kernel make index stride given =
    let key = (make, index, stride, given) in
    match Hashtbl.find_opt texts key with
    | Some t -> t
    | None ->
        let constant f = Hashtbl.find_opt (Lazy.force constants) f in
        let t =
          match Translate.kernel ~funcs ~constant ~make ~index ~stride ~inputs:given with
          | Ok text -> text
          | Error (inside, why) ->
              let where =
                match inside with
                | innermost :: _ when innermost <> make -> Printf.sprintf "it calls `%s`, which " innermost
                | _ -> "it "
              in
              fail "`%s` cannot be a GPU kernel: %s%s" make where why
        in
        Hashtbl.replace texts key t;
        t
  in
  (* The copies, by the original and the functions its needed parameters
     are. *)
  let copies = Hashtbl.create 8 and made = ref [] in
  let rec rewritten (f : Func.t) given =
    let symbol e =
      match resolve f e with
      | Symbol s -> s
      | Param i -> List.assoc i given
      | Unknown -> Diagnostic.bug "kernel: a function value that was resolved is not"
    in
    let rec expr (e : Expr.t) =
      match e.Expr.node with
      | Expr.Call { fn; args } when fn = kernel_call ->
          let make, index, layouts = arguments args in
          let stride, given = match layouts with stride :: rest -> (number stride, inputs rest) | [] -> (1, []) in
          Some { e with Expr.node = Expr.Text (kernel (symbol make) (Option.map symbol index) stride given) }
      | Expr.Call { fn; args } when Hashtbl.mem needed fn ->
          let given = List.map (fun i -> (i, symbol (List.nth args i))) (List.sort compare (needs fn)) in
          Some { e with Expr.node = Expr.Call { fn = copy fn given; args = List.map (Traverse.map_expr expr (fun _ -> None)) args } }
      (* Default: any other node keeps its form, and its parts are rewritten. *)
      | _ -> None
    in
    { f with Func.body = Traverse.map_stats expr (fun _ -> None) f.Func.body }
  and copy fn given =
    match Hashtbl.find_opt copies (fn, given) with
    | Some s -> s
    | None ->
        let f : Func.t = Hashtbl.find funcs fn in
        let s = Printf.sprintf "%s$kernel%d" fn (Hashtbl.length copies + 1) in
        Hashtbl.replace copies (fn, given) s;
        let body = rewritten f given in
        made := { body with Func.symbol = s; linkage = Linkage.Local } :: !made;
        s
  in
  let kept = List.filter_map (fun (f : Func.t) -> if Hashtbl.mem needed f.Func.symbol then None else Some (rewritten f [])) p.Program.funcs in
  { p with Program.funcs = kept @ List.rev !made }

(* The program with each kernel's text in place, or why one of its functions
   cannot be a kernel. *)
let run (p : Program.t) =
  let any =
    List.exists (fun (f : Func.t) -> Traverse.exists_in f.Func.body ~expr:is_kernel ~stat:(fun _ -> false)) p.Program.funcs
  in
  if not any then Ok p else match resolved p with p -> Ok p | exception Failed why -> error "%s" why
