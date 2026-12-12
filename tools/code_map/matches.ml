(* The matches over the compiler's tree types, and their default arms
   (CONTRIBUTING.md, "List the constructors in a match over a tree type").

   A match is a site of a type when one of its arms tests a constructor of that
   type, at any depth of the arm's pattern. The six types the compiler checks
   are [targets]; the code map's tests pass their own with --match-types.

   An arm is a default arm of a type when its pattern holds a catch-all (`_`,
   a variable, or `p as x` around one) at a position where another arm of
   the same match tests a constructor of that type: at the same position, or
   anywhere below it, since a catch-all stands for every value at its
   position, the constructors nested in that value included. A record field
   the pattern leaves out counts as a catch-all on that field. So `| _ ->`,
   `| other ->`, `| _ :: rest ->` after `| Stat.Leave _ :: rest ->`,
   `| Some _ ->` after `| Some (Expr.Var _) ->` and `| _ ->` after
   `| Some (Expr.Var _) ->` are default arms; a catch-all in a constructor's own fields, as in
   `| Expr.Call { args = _; _ } ->`, is not, unless another arm tests a
   constructor at that field. An arm with a `when` guard is not a default
   arm, because the guard, not the pattern, selects the values that reach it.

   A default arm is commented when a comment whose text starts with
   `Default:` sits on the arm's first line, outside a string literal, or ends
   on the line just above it. The comment states why the default is conservative for every constructor it
   covers, including ones added later. *)

open Typedtree

(* The id the code map gives each type, and the name the manifest shows for it. *)
let targets =
  [
    ("lib/tst/Nodes#t:Expr.node", "Tst.Nodes.Expr.node");
    ("lib/tst/Nodes#t:Stat.node", "Tst.Nodes.Stat.node");
    ("lib/tst/Ty#t:t", "Tst.Ty.t");
    ("lib/cgt/Nodes#t:Expr.node", "Cgt.Nodes.Expr.node");
    ("lib/cgt/Nodes#t:Stat.t", "Cgt.Nodes.Stat.t");
    ("lib/cgt/Nodes#t:Ty.t", "Cgt.Nodes.Ty.t");
  ]

type default = { line : int; types : string list; commented : bool }

(* One match: the item holding it, the target types its arms test, and its
   default arms. *)
type site = { owner : string; file : string; line : int; types : string list; defaults : default list }

(* A position in a pattern: the steps from the pattern's root, each a tuple
   component or record field ([Product]) or a constructor's argument
   ([Into]). *)
type step = Product of string | Into of string

(* Whether a catch-all at [at] covers a constructor tested at [tested]: [at]
   is [tested] or a position above it. *)
let rec covers at tested =
  match (at, tested) with
  | [], _ -> true
  | a :: at, b :: tested -> a = b && covers at tested
  | _ :: _, [] -> false

(* Every position of [p] at which it tests a constructor whose type [target]
   names, with that type, and every position at which it holds a catch-all. *)
let positions ~target p =
  let tested = ref [] and catch_alls = ref [] in
  let rec walk : type k. step list -> k general_pattern -> unit =
   fun path p ->
    let sub step q = walk (step :: path) q in
    match p.pat_desc with
    | Tpat_any | Tpat_var _ -> catch_alls := List.rev path :: !catch_alls
    | Tpat_alias (q, _, _, _, _) -> walk path q
    | Tpat_construct (_, cd, args, _) ->
        Option.iter (fun ty -> tested := (List.rev path, ty) :: !tested) (target cd);
        List.iteri (fun i q -> sub (Into (Printf.sprintf "%s.%d" cd.Data_types.cstr_name i)) q) args
    | Tpat_tuple parts -> List.iteri (fun i (_, q) -> sub (Product (string_of_int i)) q) parts
    | Tpat_record (fields, _) -> (
        List.iter (fun (_, (l : Data_types.label_description), q) -> sub (Product l.lbl_name) q) fields;
        (* A field the pattern leaves out matches anything, as a [_] there would. *)
        let written = List.map (fun (_, (l : Data_types.label_description), _) -> l.lbl_name) fields in
        let omitted (l : Data_types.label_description) =
          if not (List.mem l.lbl_name written) then catch_alls := List.rev (Product l.lbl_name :: path) :: !catch_alls
        in
        match fields with [] -> () | (_, l, _) :: _ -> Array.iter omitted l.lbl_all)
    | Tpat_or (a, b, _) ->
        walk path a;
        walk path b
    | Tpat_value v -> walk path (v :> pattern)
    | Tpat_variant (label, Some q, _) -> sub (Into label) q
    | Tpat_array (_, items) -> List.iteri (fun i q -> sub (Into ("[|" ^ string_of_int i)) q) items
    | Tpat_lazy q -> sub (Into "lazy") q
    | Tpat_constant _ | Tpat_variant (_, None, _) | Tpat_exception _ -> ()
  in
  walk [] p;
  (!tested, !catch_alls)

(* The lines of each source file, read once. *)
let sources : (string, string array) Hashtbl.t = Hashtbl.create 64

let lines ~root file =
  match Hashtbl.find_opt sources file with
  | Some lines -> lines
  | None ->
      let path = Filename.concat root file in
      let lines =
        try Array.of_list (In_channel.with_open_text path In_channel.input_lines) with Sys_error _ -> [||]
      in
      Hashtbl.replace sources file lines;
      lines

let marker = "(* Default:"

let contains ~sub s =
  let n = String.length sub and m = String.length s in
  let rec at i = i + n <= m && (String.sub s i n = sub || at (i + 1)) in
  at 0

(* Whether the line [s] holds [marker] outside a string literal. *)
let marked s =
  let n = String.length marker and m = String.length s in
  let rec scan i quoted =
    if i + n > m then false
    else if quoted then
      match s.[i] with '\\' -> scan (i + 2) true | '"' -> scan (i + 1) false | _ -> scan (i + 1) true
    else if s.[i] = '"' then scan (i + 1) true
    else String.sub s i n = marker || scan (i + 1) false
  in
  scan 0 false

(* Whether the arm starting at [line] (1-based) carries the comment: on that
   line, or as a comment that ends on the line above and opens with the
   marker. *)
let commented ~root file line =
  let lines = lines ~root file in
  let get i = if i >= 1 && i <= Array.length lines then String.trim lines.(i - 1) else "" in
  let rec opening i = if i < 1 then None else if contains ~sub:"(*" (get i) then Some i else opening (i - 1) in
  marked (get line)
  || String.ends_with ~suffix:"*)" (get (line - 1))
     && match opening (line - 1) with Some i -> marked (get i) | None -> false

(* The target types a catch-all of the arm [catch_alls] stands for: those
   another arm tests at a position the catch-all covers. *)
let defaulted ~tested catch_alls =
  let at_catch_all (at, _) = List.exists (fun c -> covers c at) catch_alls in
  List.sort_uniq compare (List.map snd (List.filter at_catch_all tested))

(* The site of one match, if it is one: [cases] are its arms, [target] maps a
   constructor to the id of the target type it builds. *)
let site ~root ~file ~owner ~line ~target (cases : (value general_pattern * expression option) list) =
  let arms = List.map (fun (p, guard) -> (p, guard, positions ~target p)) cases in
  let tested = List.concat_map (fun (_, _, (tested, _)) -> tested) arms in
  let default (p, guard, (_, catch_alls)) =
    match (guard, defaulted ~tested catch_alls) with
    | Some _, _ | None, [] -> None
    | None, types ->
        let line = p.pat_loc.Location.loc_start.Lexing.pos_lnum in
        Some { line; types; commented = commented ~root file line }
  in
  if tested = [] then None
  else
    let types = List.sort_uniq compare (List.map snd tested) in
    Some { owner; file; line; types; defaults = List.filter_map default arms }

(* The arms of a match expression or a `function`, if [e] is one. *)
let cases e =
  match e.exp_desc with
  | Texp_match (_, computation, _, _) ->
      Some
        (List.filter_map
           (fun c ->
             match split_pattern c.c_lhs with Some p, _ -> Some (p, c.c_guard) | None, _ -> None)
           computation)
  | Texp_function (_, Tfunction_cases { cases; _ }) -> Some (List.map (fun c -> (c.c_lhs, c.c_guard)) cases)
  | _ -> None

(* The display name of a target type id. *)
let name types id = Option.value (List.assoc_opt id types) ~default:id

let item_name owner =
  match String.rindex_opt owner '#' with
  | Some i -> (
      let rest = String.sub owner (i + 1) (String.length owner - i - 1) in
      match String.index_opt rest ':' with
      | Some j -> String.sub rest (j + 1) (String.length rest - j - 1)
      | None -> rest)
  | None -> "(module level)"

(* The manifest: for each target type, the items whose matches test its
   constructors, the items with a default arm first. *)
let manifest ~types sites =
  let b = Buffer.create 65536 in
  let add fmt = Printf.bprintf b fmt in
  add "# Match sites\n\n";
  add "<!-- Written by `just match-sites` (tools/code_map/matches.ml); do not edit. -->\n\n";
  add
    "Each section lists the items whose matches test the constructors of one of\n\
     the compiler's tree types. A new constructor reaches an item without a\n\
     default arm as a compile error, since OCaml stops on a match that misses a\n\
     constructor. It reaches an item with a default arm silently, through that\n\
     arm, so those items come first: each needs reading when the type gains a\n\
     constructor. CONTRIBUTING.md, \"List the constructors in a match over a tree type\",\n\
     states the rule for default arms, and `just check-match-sites` checks this\n\
     file against the code.\n";
  List.iter
    (fun (id, display) ->
      let mine = List.filter (fun s -> List.mem id s.types) sites in
      let key s = (s.file, item_name s.owner) in
      let by_item = Hashtbl.create 64 in
      List.iter
        (fun s ->
          let has = List.exists (fun (d : default) -> List.mem id d.types) s.defaults in
          let prev = Option.value (Hashtbl.find_opt by_item (key s)) ~default:false in
          Hashtbl.replace by_item (key s) (prev || has))
        mine;
      let items = List.sort compare (Hashtbl.fold (fun k v acc -> (k, v) :: acc) by_item []) in
      let section title want =
        let chosen = List.filter (fun (_, has) -> has = want) items in
        add "\n### %s (%d)\n\n" title (List.length chosen);
        if chosen = [] then add "None.\n"
        else List.iter (fun ((file, item), _) -> add "- `%s` in `%s`\n" item file) chosen
      in
      add "\n## `%s`\n" display;
      section "With a default arm" true;
      section "Without a default arm" false)
    types;
  Buffer.contents b

(* The default arms without the comment, as `file:line: message` lines in
   file and line order, for files under none of the [exempt] directories. *)
let unexplained ~types ~exempt sites =
  let exempt_file file = List.exists (fun dir -> String.starts_with ~prefix:(dir ^ "/") file) exempt in
  List.concat_map
    (fun s ->
      if exempt_file s.file then []
      else
        List.filter_map
          (fun (d : default) ->
            if d.commented then None
            else
              Some
                ( (s.file, d.line),
                  Printf.sprintf "%s:%d: %s: a default arm over %s has no `(* Default: ... *)` comment"
                    s.file d.line (item_name s.owner)
                    (String.concat ", " (List.map (name types) d.types)) ))
          s.defaults)
    sites
  |> List.sort_uniq compare |> List.map snd
