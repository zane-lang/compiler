(* The answers the server gives: hover, definitions, references, rename,
   document symbols, semantic tokens and completion, each read from a
   build's analysis (docs/design/language-server.md). *)

module Span = Source.Span
module Uses = Tst.Uses
module Index = Tst.Index
module Ty = Tst.Ty
module P = Project

type json = Yojson.Safe.t

(* ---------------------------------------------------------------------- *)
(* Spans and positions                                                    *)
(* ---------------------------------------------------------------------- *)

let span_path (s : Span.t) = s.Span.start_.Lexing.pos_fname
let span_offsets (s : Span.t) = (s.Span.start_.Lexing.pos_cnum, s.Span.end_.Lexing.pos_cnum)

(* How a file's analyzed text maps onto the text the editor shows. *)
type view = { lines : Text.lines; shift : Text.shift; current : string }

let view (t : P.t) (a : P.analysis) path =
  match P.text_of t path with
  | None -> None
  | Some current ->
      let shift =
        match Hashtbl.find_opt a.P.texts path with
        | Some before when not (String.equal before current) -> Text.shift ~before ~after:current
        | _ -> Text.identity
      in
      Some { lines = Text.lines current; shift; current }

let position_json encoding lines offset =
  let line, character = Text.position encoding lines offset in
  `Assoc [ ("line", `Int line); ("character", `Int character) ]

let range_json encoding lines (start, stop) =
  `Assoc [ ("start", position_json encoding lines start); ("end", position_json encoding lines stop) ]

(* A span as an editor's range, in the text the editor shows. *)
let range_of encoding t a (s : Span.t) =
  let path = span_path s in
  match view t a path with
  | None -> None
  | Some v -> Option.map (fun r -> (path, range_json encoding v.lines r)) (Text.move v.shift (span_offsets s))

let location_json (path, range) = `Assoc [ ("uri", `String (Text.uri_of_path path)); ("range", range) ]

(* The offset in the analyzed text of [path] for a position the editor
   names in its own text. *)
let analyzed_offset encoding t a path (line, character) =
  match view t a path with
  | None -> None
  | Some v -> Text.move_back v.shift (Text.offset encoding v.lines (line, character))

(* ---------------------------------------------------------------------- *)
(* What a position names                                                  *)
(* ---------------------------------------------------------------------- *)

let index_of (a : P.analysis) = Option.map (fun r -> Lazy.force r.Driver.index) a.P.result

(* The innermost use whose span holds [offset], its end included, so a
   cursor just after an identifier still names it. *)
let use_at (index : Index.t) path offset =
  List.fold_left
    (fun best (u : Uses.use) ->
      let start, stop = span_offsets u.Uses.span in
      if String.equal (span_path u.Uses.span) path && start <= offset && offset <= stop then
        match best with
        | Some (b : Uses.use) ->
            let bs, be = span_offsets b.Uses.span in
            if stop - start < be - bs then Some u else best
        | None -> Some u
      else best)
    None index.Index.uses

let declarations (index : Index.t) target =
  List.filter (fun (u : Uses.use) -> u.Uses.declaration && u.Uses.target = target) index.Index.uses

(* What identifies a target in every build of a project: where it is
   declared, or its spelling when nothing declares it. *)
type key = Declared_at of string * int | Package of string | Intrinsic of string

let key_of index (target : Uses.target) =
  match target with
  | Uses.Package p -> Some (Package p)
  | Uses.Intrinsic s -> Some (Intrinsic s)
  | _ -> (
      match declarations index target with
      | d :: _ -> Some (Declared_at (span_path d.Uses.span, fst (span_offsets d.Uses.span)))
      | [] -> None)

(* The key of every target of [index], from one pass over its uses: the
   first declaration [declarations] would find decides it. *)
let key_table (index : Index.t) =
  let declared = Hashtbl.create 256 in
  List.iter
    (fun (u : Uses.use) -> if u.Uses.declaration && not (Hashtbl.mem declared u.Uses.target) then Hashtbl.replace declared u.Uses.target u)
    index.Index.uses;
  fun (target : Uses.target) ->
    match target with
    | Uses.Package p -> Some (Package p)
    | Uses.Intrinsic s -> Some (Intrinsic s)
    | _ ->
        Option.map
          (fun (d : Uses.use) -> Declared_at (span_path d.Uses.span, fst (span_offsets d.Uses.span)))
          (Hashtbl.find_opt declared target)

(* Every use of the target [key] in every build of [project], each once. *)
let uses_of_key t (project : P.project) key =
  let seen = Hashtbl.create 64 in
  List.concat_map
    (fun b ->
      match Option.bind (P.ensure t b) (fun a -> Option.map (fun i -> (a, i)) (index_of a)) with
      | None -> []
      | Some (a, index) ->
          let key_of = key_table index in
          List.filter_map
            (fun (u : Uses.use) ->
              let id = (span_path u.Uses.span, span_offsets u.Uses.span) in
              if key_of u.Uses.target = Some key && not (Hashtbl.mem seen id) then begin
                Hashtbl.replace seen id ();
                Some (a, u)
              end
              else None)
            index.Index.uses)
    project.P.builds

(* Whether a span that names [key] also names another target in some build
   of [project], as a call in a generic body does when its instances resolve
   to different overloads. *)
let names_another_target t (project : P.project) key =
  let keys = Hashtbl.create 256 in
  List.iter
    (fun b ->
      match Option.bind (P.ensure t b) index_of with
      | None -> ()
      | Some index ->
          let key_of = key_table index in
          List.iter
            (fun (u : Uses.use) ->
              let id = (span_path u.Uses.span, span_offsets u.Uses.span) in
              match key_of u.Uses.target with
              | Some k -> Hashtbl.replace keys id (k :: Option.value ~default:[] (Hashtbl.find_opt keys id))
              | None -> ())
            index.Index.uses)
    project.P.builds;
  Hashtbl.fold (fun _ ks found -> found || (List.mem key ks && List.exists (fun k -> k <> key) ks)) keys false

let code s = "```zane\n" ^ s ^ "\n```"

(* ---------------------------------------------------------------------- *)
(* Intrinsics                                                             *)
(* ---------------------------------------------------------------------- *)

module I = Tst.Intrinsics

(* An intrinsic's spelling, `@math$sqrt`, as its namespace and the name
   after `$`. *)
let split_spelling spelling =
  match String.index_opt spelling '$' with
  | Some i when String.length spelling > 1 && spelling.[0] = '@' ->
      (String.sub spelling 1 (i - 1), String.sub spelling (i + 1) (String.length spelling - i - 1))
  | _ -> ("", spelling)

let is_intrinsic_type ns name =
  Option.is_some (I.find_type ns name) || (ns = "concepts" && List.mem name I.concept_names)

(* The declaration lines a hover shows for [spelling]: a value's type, or a
   type and its constructors, or each overload a call to it may resolve to. *)
let intrinsic_lines spelling =
  let ns, name = split_spelling spelling in
  let head =
    if is_intrinsic_type ns name then [ "type " ^ spelling ]
    else if Option.is_some (Ty.intrinsic_kind ~namespace:ns name) then [ "kind " ^ spelling ]
    else []
  in
  head @ List.sort_uniq compare (List.map I.signature_text (I.signatures spelling))

let intrinsic_hover spelling =
  let ns, _ = split_spelling spelling in
  let lines = match intrinsic_lines spelling with [] -> [ spelling ] | ls -> ls in
  let doc = match Tst.Intrinsic_docs.find spelling with Some d -> "\n\n" ^ d | None -> "" in
  code (String.concat "\n" lines) ^ doc ^ "\n\nAn intrinsic of `@" ^ ns ^ "$`."

(* ---------------------------------------------------------------------- *)
(* Hover                                                                  *)
(* ---------------------------------------------------------------------- *)

(* The `///` lines right above the line a declaration starts on, read from
   the text the analysis [a] read, whose lines the declaration's span counts:
   the current text may have moved them. *)
let documentation (a : P.analysis) (entry : Index.entry) =
  match Hashtbl.find_opt a.P.texts entry.Index.path with
  | None -> ""
  | Some text ->
      let lines = Array.of_list (String.split_on_char '\n' text) in
      let line = entry.Index.span.Span.start_.Lexing.pos_lnum - 1 in
      let rec above i acc =
        if i < 0 then acc
        else
          let l = String.trim lines.(i) in
          if String.starts_with ~prefix:"///" l then
            above (i - 1) (String.trim (String.sub l 3 (String.length l - 3)) :: acc)
          else acc
      in
      if line <= 0 || line > Array.length lines then "" else String.concat "\n" (above (line - 1) [])

let local_description (l : Tst.Nodes.Local.t) = Printf.sprintf "%s %s" l.Tst.Nodes.Local.name (Ty.to_string l.ty)

(* The text a hover shows for [target]. The stamps are removed from the whole
   text at once, so that two versions of one package keep theirs. *)
let describe (a : P.analysis) (index : Index.t) (target : Uses.target) =
  Option.map Diagnostic.unstamped
  @@
  match target with
  | Uses.Decl id -> (
      match Hashtbl.find_opt index.Index.decls id with
      | Some e ->
          let doc = documentation a e in
          Some (code e.Index.detail ^ (if doc = "" then "" else "\n\n" ^ doc) ^ "\n\nDeclared in `" ^ e.Index.package ^ "`.")
      | None -> None)
  | Uses.Field (tid, name) ->
      Option.map
        (fun ty -> code (Printf.sprintf "%s %s" name (Ty.to_string ty)) ^ "\n\nIn `" ^ tid.Ty.package ^ "$" ^ tid.Ty.name ^ "`.")
        (Hashtbl.find_opt index.Index.fields (tid, name))
  | Uses.Member (tid, name) -> Some (code (tid.Ty.name ^ "." ^ name) ^ "\n\nA member of `" ^ tid.Ty.package ^ "$" ^ tid.Ty.name ^ "`.")
  | Uses.Label (id, name) ->
      Option.map
        (fun (e : Index.entry) -> code name ^ "\n\nA field of the constructor `" ^ e.Index.detail ^ "`.")
        (Hashtbl.find_opt index.Index.decls id)
  | Uses.Local id -> Option.map (fun l -> code (local_description l)) (Hashtbl.find_opt index.Index.locals id)
  | Uses.Param id ->
      Option.map
        (fun (p : Ty.param) ->
          code (p.Ty.name ^ match p.Ty.kind with Ty.Type_kind -> " Type" | Ty.Number_kind -> " @concepts$Int")
          ^ "\n\nA generic parameter.")
        (Hashtbl.find_opt index.Index.params id)
  | Uses.Package p -> Some (code ("package " ^ p))
  | Uses.Intrinsic spelling -> Some (intrinsic_hover spelling)

(* ---------------------------------------------------------------------- *)
(* Semantic tokens                                                        *)
(* ---------------------------------------------------------------------- *)

let token_types =
  [ "namespace"; "type"; "enum"; "struct"; "typeParameter"; "parameter"; "variable"; "property"; "enumMember"; "function"; "method"; "operator" ]

let token_modifiers = [ "declaration"; "readonly" ]

let token_index name =
  let rec find i = function [] -> 0 | x :: rest -> if String.equal x name then i else find (i + 1) rest in
  find 0 token_types

(* An intrinsic gets no token: its `@` makes it plain in the syntax, so the
   Tree-sitter query colors it, and the color stays while the server's
   analysis is out of date. *)
let classify (index : Index.t) (u : Uses.use) =
  let kind, readonly =
    match u.Uses.target with
    | Uses.Package _ -> (Some "namespace", false)
    | Uses.Decl id -> (
        match Hashtbl.find_opt index.Index.decls id with
        | Some e -> (
            match e.Index.kind with
            | Index.Struct | Index.Variant | Index.Handle | Index.Distinct | Index.Alias -> (Some "type", false)
            | Index.Kind -> (Some "kind", false)
            | Index.Enum -> (Some "enum", false)
            | Index.Constant -> (Some "variable", true)
            | Index.Function | Index.Constructor | Index.Flip -> (Some "function", false)
            | Index.Method | Index.Subscript -> (Some "method", false)
            | Index.Operator -> (Some "operator", false)
            | Index.Enum_map -> (Some "property", true))
        | None -> (None, false))
    | Uses.Field _ -> (Some "property", false)
    | Uses.Member _ -> (Some "enumMember", false)
    | Uses.Local id -> (
        match Hashtbl.find_opt index.Index.locals id with
        | Some l when Hashtbl.mem index.Index.parameters l.Tst.Nodes.Local.id -> (Some "parameter", false)
        | _ -> (Some "variable", false))
    | Uses.Param _ -> (Some "typeParameter", false)
    | Uses.Label _ -> (Some "parameter", false)
    | Uses.Intrinsic _ -> (None, false)
  in
  Option.map
    (fun k ->
      let bits = (if u.Uses.declaration then 1 else 0) lor (if readonly then 2 else 0) in
      (token_index k, bits))
    kind

let semantic_tokens encoding t (a : P.analysis) path =
  match (index_of a, view t a path) with
  | Some index, Some v ->
      let tokens =
        List.filter_map
          (fun (u : Uses.use) ->
            if not (String.equal (span_path u.Uses.span) path) then None
            else
              match (Text.move v.shift (span_offsets u.Uses.span), classify index u) with
              | Some (start, stop), Some (kind, bits) when stop > start ->
                  let line, character = Text.position encoding v.lines start in
                  let eline, echaracter = Text.position encoding v.lines stop in
                  if eline <> line then None else Some (line, character, echaracter - character, kind, bits)
              | _ -> None)
          index.Index.uses
        |> List.sort_uniq compare
      in
      (* Two uses can cover one name, as an import's member names every
         overload it brings; a token is sent once, and never overlapping. *)
      let rec dedupe kept = function
        | (l1, c1, n1, k, b) :: (l2, c2, _, _, _) :: rest when l1 = l2 && c2 < c1 + n1 -> dedupe kept ((l1, c1, n1, k, b) :: rest)
        | x :: rest -> dedupe (x :: kept) rest
        | [] -> List.rev kept
      in
      let tokens = dedupe [] tokens in
      let _, _, data =
        List.fold_left
          (fun (pl, pc, acc) (l, c, n, k, b) ->
            let dl = l - pl in
            let dc = if dl = 0 then c - pc else c in
            (l, c, b :: k :: n :: dc :: dl :: acc))
          (0, 0, []) tokens
      in
      `Assoc [ ("data", `List (List.rev_map (fun i -> `Int i) data)) ]
  | _ -> `Assoc [ ("data", `List []) ]

(* ---------------------------------------------------------------------- *)
(* Document symbols, from the file's own syntax                          *)
(* ---------------------------------------------------------------------- *)

(* LSP's numbers for the kinds of symbol. *)
let symbol_kind = function
  | `Type -> 5 (* class *)
  | `Struct -> 23
  | `Enum -> 10
  | `Alias -> 26 (* type parameter *)
  | `Constant -> 14
  | `Function -> 12
  | `Method -> 6
  | `Operator -> 25
  | `Constructor -> 9
  | `Field -> 8
  | `Member -> 22
  | `Property -> 7
  | `Package -> 4

(* The outline of the current text: every declaration that parses, read
   past the syntax errors in the others ([Cst.parse_recovering]). Unlike the
   build's answers, it needs no earlier text: a declaration is listed as soon
   as it is written, and only the declarations that do not parse yet are missing. *)
let document_symbols encoding (d : P.document) =
  match Cst.parse_recovering d.P.path d.P.text with
  | exception _ -> `List []
  | cst, _ ->
      let module N = Sst.Nodes in
      let sst = Sst.of_cst cst in
      let lines = Text.lines d.P.text in
      let range (s : Span.t) = Some (range_json encoding lines (span_offsets s)) in
      let symbol ?(children = []) name kind (whole : Span.t) (selection : Span.t) =
        match (range whole, range selection) with
        | Some r, Some sel ->
            Some
              (`Assoc
                 ([ ("name", `String name); ("kind", `Int (symbol_kind kind)); ("range", r); ("selectionRange", sel) ]
                 @ if children = [] then [] else [ ("children", `List children) ]))
        | _ -> None
      in
      let named (n : N.Name.t) = (n.N.Name.text, n.N.Name.span) in
      let members (value : N.Type_or_moulded.t) =
        match value.N.Type_or_moulded.node with
        | N.Type_or_moulded.Moulded { N.Moulded.mould; _ } -> (
            match mould.N.Mould.node with
            | N.Mould.Struct fs ->
                ( `Struct,
                  List.filter_map
                    (fun (f : N.Body_field.t) -> let n, s = named f.N.Body_field.name in symbol n `Field f.N.Body_field.span s)
                    fs )
            | N.Mould.Variant cs ->
                ( `Type,
                  List.filter_map
                    (fun (f : N.Body_field.t) -> let n, s = named f.N.Body_field.name in symbol n `Member f.N.Body_field.span s)
                    cs )
            | N.Mould.Enum ms -> (`Enum, List.filter_map (fun (m : N.Name.t) -> symbol m.N.Name.text `Member m.N.Name.span m.N.Name.span) ms)
            | N.Mould.Handle _ | N.Mould.Extern _ -> (`Type, []))
        | N.Type_or_moulded.Raw _ -> (`Type, [])
      in
      let decl (x : N.Decl.t) =
        let span = x.N.Decl.span in
        match x.N.Decl.node with
        | N.Decl.Package { name = n; _ } -> symbol n.N.Name.text `Package span n.N.Name.span
        | N.Decl.Import _ | N.Decl.ExportLine _ -> None
        | N.Decl.Var { name; _ } | N.Decl.ExportedVar { name; _ } -> symbol name.N.Name.text `Constant span name.N.Name.span
        | N.Decl.Type { name; value; _ } ->
            let kind, children = members value in
            symbol ~children name.N.Name.text kind span name.N.Name.span
        | N.Decl.Alias { name; _ } -> symbol name.N.Name.text `Alias span name.N.Name.span
        | N.Decl.Kind { name; _ } -> symbol name.N.Name.text `Alias span name.N.Name.span
        | N.Decl.EnumMap { property; _ } -> symbol property.N.Name.text `Property span property.N.Name.span
        | N.Decl.Associated_constant { owner; name; _ } ->
            let base = match owner.N.Type_expr.node with
              | N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Ident i; _ }; _ } -> i.N.Name.text ^ "."
              (* Default: an owner that is not a bare name is reported by the checker. *)
              | _ -> ""
            in
            symbol (base ^ name.N.Name.text) `Constant span name.N.Name.span
        | N.Decl.Associated_alias { owner; name; _ } ->
            symbol (owner.N.Name.text ^ "." ^ name.N.Name.text) `Alias span name.N.Name.span
        | N.Decl.Verb v -> (
            match v.N.Verb_decl.node with
            | N.Verb_decl.Func { name; _ } -> symbol name.N.Name.text `Function span name.N.Name.span
            | N.Verb_decl.Meth { name; this_type; _ } ->
                let owner = match this_type.N.Type_expr.node with
                  | N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Ident i; _ }; _ } -> i.N.Name.text ^ ":"
                  | _ -> ""
                in
                symbol (owner ^ name.N.Name.text) `Method span name.N.Name.span
            | N.Verb_decl.Op { op; _ } -> symbol (Tst.Intrinsics.operator_token op.N.Operator.node) `Operator span op.N.Operator.span
            | N.Verb_decl.Constructor { type_; member; _ } ->
                let base = match type_.N.Type_expr.node with
                  | N.Type_expr.Path { name = { N.Name_type.node = N.Name_type.Ident i; _ }; _ } -> i.N.Name.text
                  | _ -> "constructor"
                in
                let name = match member with Some m -> base ^ "." ^ m.N.Name.text | None -> base in
                symbol name `Constructor span type_.N.Type_expr.span
            | N.Verb_decl.Subscript { this_type; _ } -> symbol "[]" `Method span this_type.N.Type_expr.span
            | N.Verb_decl.Flip _ -> symbol "~" `Operator span span)
      in
      `List (List.filter_map decl sst.N.Package.decls)

(* ---------------------------------------------------------------------- *)
(* Completion                                                             *)
(* ---------------------------------------------------------------------- *)

let placeholder_lower = "zaneLanguageServerCompletion"
let placeholder_upper = "ZaneLanguageServerCompletion"

let is_identifier_byte c = match c with 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' -> true | c -> Char.code c >= 0x80

(* Where the identifier that ends at [i] in [text] starts. *)
let rec identifier_start text i = if i > 0 && is_identifier_byte text.[i - 1] then identifier_start text (i - 1) else i

(* LSP's numbers for the kinds of completion item. *)
let item_kind = function
  | `Method -> 2
  | `Function -> 3
  | `Constructor -> 4
  | `Field -> 5
  | `Variable -> 6
  | `Class -> 7
  | `Module -> 9
  | `Property -> 10
  | `Enum -> 13
  | `Keyword -> 14
  | `Member -> 20
  | `Constant -> 21
  | `Struct -> 22
  | `Operator -> 24
  | `Type_parameter -> 25

(* A completion item before it is written as JSON. [signatures] holds the text
   of each declaration the item stands for, and is empty for a keyword. *)
type item = {
  label : string;
  kind : int;
  signatures : string list;
  documentation : string option;
  insert : string option;
  sort : string option;
  filter : string option;
}

let item ?(signatures = []) ?detail ?documentation ?insert ?sort ?filter label kind =
  let signatures = match detail with Some d -> [ d ] | None -> signatures in
  { label; kind = item_kind kind; signatures; documentation; insert; sort; filter }

(* One item for each name a program calls, in the order the names first come:
   the overloads of a name insert the same text, so their items become one
   that holds every signature (lsp-D23). The signatures are ordered by their
   items' sort texts and then by their own text, and the item sorts where the
   first of them does. *)
let merge_overloads items =
  let callable i = List.mem i.kind (List.map item_kind [ `Function; `Method; `Constructor ]) in
  let key i = if callable i then { i with signatures = []; documentation = None; sort = None } else i in
  let groups = Hashtbl.create 64 in
  let keys =
    List.filter_map
      (fun i ->
        let k = key i in
        let earlier = Hashtbl.find_opt groups k in
        Hashtbl.replace groups k (i :: Option.value ~default:[] earlier);
        if earlier = None then Some k else None)
      items
  in
  List.map
    (fun k ->
      match List.sort_uniq (fun a b -> compare (a.sort, a.signatures) (b.sort, b.signatures)) (Hashtbl.find groups k) with
      | first :: _ :: _ as overloads ->
          let add seen s = if List.mem s seen then seen else s :: seen in
          let signatures = List.rev (List.fold_left add [] (List.concat_map (fun i -> i.signatures) overloads)) in
          { first with signatures; documentation = List.find_map (fun i -> i.documentation) overloads }
      | [ only ] -> only
      | [] -> k)
    keys

(* The item in the protocol's form. Its detail is the first signature and how
   many more there are, and its documentation lists the signatures when there
   are several. The stamps are removed from all the signatures at once, so
   that two versions of one package keep theirs (lsp-D18). *)
let item_json i =
  let detail, listed =
    match i.signatures with
    | [] -> (None, None)
    | [ s ] -> (Some (Diagnostic.unstamped s), None)
    | several ->
        let text = Diagnostic.unstamped (String.concat "\n" several) in
        let first = List.hd (String.split_on_char '\n' text) in
        (Some (Printf.sprintf "%s (+%d more)" first (List.length several - 1)), Some (code text))
  in
  let documentation = match List.filter_map Fun.id [ listed; i.documentation ] with [] -> None | parts -> Some (String.concat "\n\n" parts) in
  let field name value = Option.map (fun v -> (name, v)) value in
  let text name value = field name (Option.map (fun v -> `String v) value) in
  `Assoc
    ([ ("label", `String i.label); ("kind", `Int i.kind) ]
    @ List.filter_map Fun.id
        [
          text "detail" detail;
          field "documentation" (Option.map (fun d -> `Assoc [ ("kind", `String "markdown"); ("value", `String d) ]) documentation);
          text "sortText" i.sort;
          text "filterText" i.filter;
          text "insertText" i.insert;
        ])

(* The text an editor sorts a member by: a method of any subject comes after
   every member the value's own type has, and names order each group. *)
let member_sort ~any_subject label = (if any_subject then "1" else "0") ^ label

(* Whether a method is called with the marker before its name: `!` exactly
   when it is `mut`, and `:` otherwise. *)
let called_with marker (s : Tst.Signature.t) = s.Tst.Signature.is_mut = (marker = `Mut)

(* Where the cursor's name stands after an intrinsic's namespace. *)
type intrinsic_site =
  | Namespace_name  (** after `@` *)
  | Namespace_member of { namespace : string; call : [ `Read | `Mut ] option }
      (** after `@namespace$`; [call] is the `:` (a read) or `!` (a `mut` call) of a method name *)
  | Named_constructor of { namespace : string; type_ : string }  (** after `@namespace$Type.` *)

(* The intrinsic site of a name that starts at [start] in [text], read from
   the characters before it. A method's name follows `:` or `!` before the
   `@`. *)
let intrinsic_site text start =
  let char_at i = if i >= 0 && i < String.length text then Some text.[i] else None in
  (* The namespace whose `$` sits at [dollar], and where its `@` is. *)
  let namespace_before dollar =
    let ns_start = identifier_start text dollar in
    if ns_start < dollar && char_at (ns_start - 1) = Some '@' then Some (String.sub text ns_start (dollar - ns_start), ns_start - 1)
    else None
  in
  match char_at (start - 1) with
  | Some '@' -> Some Namespace_name
  | Some '$' -> (
      match namespace_before (start - 1) with
      | Some (namespace, at) ->
          let call = match char_at (at - 1) with Some ':' -> Some `Read | Some '!' -> Some `Mut | _ -> None in
          Some (Namespace_member { namespace; call })
      | None -> None)
  | Some '.' -> (
      let dot = start - 1 in
      let type_start = identifier_start text dot in
      if type_start < dot && char_at (type_start - 1) = Some '$' then
        match namespace_before (type_start - 1) with
        | Some (namespace, _) -> Some (Named_constructor { namespace; type_ = String.sub text type_start (dot - type_start) })
        | None -> None
      else None)
  | _ -> None

(* Where the cursor's name stands in an import or an export line. *)
type import_site =
  | Import_path of string option  (** the import path; after `lib.`, with the library's key *)
  | Import_member of { path : string; dollar : int }  (** after `path$`, whose `$` is at [dollar], or in the list after it *)
  | Import_alias  (** a new name, after `as` *)
  | Import_end  (** after the path and a space, where only `as` may stand *)

(* The import site of a name that starts at [start] in [text], read from the
   characters before it. The grammar takes no placeholder for an unfinished
   import, and no check needs to run to list the packages. *)
let import_site text start =
  let is_space c = c = ' ' || c = '\t' || c = '\n' || c = '\r' in
  let rec skip p i = if i < start && p text.[i] then skip p (i + 1) else i in
  (* The nearest `import` or `export` before [i] that begins a declaration,
     with only characters an import may hold between it and the cursor. *)
  let rec keyword i =
    if i < 0 then None
    else
      let c = text.[i] in
      if not (is_identifier_byte c || is_space c || String.contains ".,$[]@" c) then None
      else
        let word = if i + 6 < start && is_space text.[i + 6] then String.sub text i 6 else "" in
        let rec begins j = j < 0 || match text.[j] with ' ' | '\t' -> begins (j - 1) | '\n' | ';' -> true | _ -> false in
        if (word = "import" || word = "export") && begins (i - 1) then Some (i, word) else keyword (i - 1)
  in
  (* The offset after the `]` that closes the `[` at [i]. *)
  let rec closing depth i =
    if i >= start then None
    else
      match text.[i] with
      | '[' -> closing (depth + 1) (i + 1)
      | ']' -> if depth = 1 then Some (i + 1) else closing (depth - 1) (i + 1)
      | _ -> closing depth (i + 1)
  in
  let between i j = String.sub text i (j - i) in
  let after_path ~path i =
    (* Space may stand between the path and its `$`. *)
    let separator = skip is_space i in
    let i = if separator < start && text.[separator] = '$' then separator else i in
    let rest = between i start in
    let words = String.split_on_char ' ' (String.map (fun c -> if is_space c then ' ' else c) rest) |> List.filter (( <> ) "") in
    if rest <> "" && is_space rest.[String.length rest - 1] && words <> [] && List.nth words (List.length words - 1) = "as" then
      Some Import_alias
    else if String.contains rest '\n' && not (String.contains rest '[') then None
    else if rest <> "" && rest.[0] = '$' then
      let list = String.trim (between (i + 1) start) in
      let list =
        if String.starts_with ~prefix:"hide" list then String.trim (String.sub list 4 (String.length list - 4)) else list
      in
      let in_list = String.starts_with ~prefix:"[" list && not (String.contains list ']') in
      if in_list || i + 1 = start then Some (Import_member { path; dollar = i })
      else if words = [ "$" ] || String.starts_with ~prefix:"[" list then None
      else Some Import_end
    else if rest <> "" && words = [] then Some Import_end
    else None
  in
  match keyword (start - 7) with
  | None -> None
  | Some (line, word) -> (
      let first = skip is_space (line + 6) in
      let first_end = skip is_identifier_byte first in
      let site =
        if first = start then Some (Import_path None)
        else if first_end < start && text.[first_end] = '.' && first_end + 1 = start then
          Some (Import_path (Some (between first first_end)))
        else
          let path_end =
            if first_end < start && text.[first_end] = '.' then skip is_identifier_byte (first_end + 1) else first_end
          in
          let path = between first path_end in
          if path_end < start && text.[path_end] = '[' then
            Option.bind (closing 0 path_end) (after_path ~path)
          else after_path ~path path_end
      in
      match (word, site) with
      | "export", Some (Import_member _ | Import_alias | Import_end) -> None
      | _ -> site)

(* [subject] is the type of the value before `:` or `!`, when the check
   reached the cursor and found it. *)
let intrinsic_items site ~types_only ~subject =
  let doc spelling = Tst.Intrinsic_docs.find spelling in
  match site with
  | Namespace_name ->
      List.map (fun ns -> item ?documentation:(doc ("@" ^ ns ^ "$")) ~insert:(ns ^ "$") ns `Module) I.namespaces
  | Namespace_member { namespace; call } ->
      let method_ = Option.is_some call in
      (* The method's subject takes the value before the `!` or `:`. *)
      let callable (s : Tst.Signature.t) =
        (match call with Some marker -> called_with marker s | None -> false)
        && match subject with Some t -> Index.subject_fits s t | None -> true
      in
      List.filter_map
        (fun (e : I.entry) ->
          let wanted =
            match e.I.kind with
            | I.Method_entry -> (
                method_ && List.exists callable e.I.signatures)
            | I.Type_entry -> not method_
            | I.Function_entry -> not (method_ || types_only)
          in
          if not wanted then None
          else
            let spelling = I.spelling_of e in
            let kind =
              match e.I.kind with
              | I.Type_entry -> `Struct
              | I.Function_entry -> `Function
              | I.Method_entry -> `Method
            in
            let lines =
              match e.I.kind with
              | I.Type_entry -> intrinsic_lines spelling
              | I.Function_entry | I.Method_entry -> List.sort_uniq compare (List.map I.signature_text e.I.signatures)
            in
            let sort =
              if method_ then
                let own = List.filter (fun s -> callable s && not (Tst.Signature.takes_any_subject s)) e.I.signatures in
                Some (member_sort ~any_subject:(own = []) e.I.name)
              else None
            in
            Some (item ~signatures:lines ?documentation:(doc spelling) ?sort e.I.name kind))
        (I.find_entries namespace)
  | Named_constructor { namespace; type_ } ->
      List.map
        (fun (member, sigs) ->
          let spelling = "@" ^ namespace ^ "$" ^ type_ ^ "." ^ member in
          item ~signatures:(List.sort_uniq compare (List.map I.signature_text sigs)) ?documentation:(doc spelling) member `Constructor)
        (I.named_constructors namespace type_)

let kind_of_entry = function
  | Index.Struct | Index.Handle | Index.Distinct | Index.Alias | Index.Kind -> `Struct
  | Index.Variant -> `Class
  | Index.Enum -> `Enum
  | Index.Constant -> `Constant
  | Index.Function | Index.Flip -> `Function
  | Index.Constructor -> `Constructor
  | Index.Method | Index.Subscript -> `Method
  | Index.Operator -> `Operator
  | Index.Enum_map -> `Property

let is_type_kind = function
  | Index.Struct | Index.Variant | Index.Enum | Index.Handle | Index.Distinct | Index.Alias | Index.Kind -> true
  | _ -> false

(* The texts to try, each with the placeholder where the cursor's name is,
   until one parses: the line as it is, then closed as a statement, then
   closed as a call. An identifier being typed rarely leaves a file that parses. *)
let attempts text ~start ~stop ~placeholder =
  let line_end = match String.index_from_opt text stop '\n' with Some i -> i | None -> String.length text in
  let with_rest rest = String.sub text 0 start ^ placeholder ^ rest in
  let tail = String.sub text stop (String.length text - stop) in
  let after_line = String.sub text line_end (String.length text - line_end) in
  [
    with_rest tail;
    with_rest (";" ^ tail);
    with_rest ("();" ^ tail);
    with_rest (";" ^ after_line);
    with_rest ("();" ^ after_line);
    with_rest (");" ^ after_line);
    with_rest ("());" ^ after_line);
  ]

(* The packages an import path may name in the file, for the name [prefix]
   typed at the cursor. A dependency's package is offered by its whole path,
   `std.math`, and is also found by its own name, `math`. *)
let import_path_items paths ~library ~prefix =
  let package_name path = match String.index_opt path '.' with Some i -> String.sub path (i + 1) (String.length path - i - 1) | None -> path in
  let offer label filter =
    if String.starts_with ~prefix label then Some (item ~detail:"package" label `Module)
    else if String.starts_with ~prefix filter then Some (item ~detail:"package" ~filter label `Module)
    else None
  in
  List.sort_uniq compare paths
  |> List.filter_map (fun path ->
         match library with
         | None -> offer path (package_name path)
         | Some key when String.starts_with ~prefix:(key ^ ".") path -> offer (package_name path) (package_name path)
         | Some _ -> None)

(* The members of a package, as [Index.package_members] lists them. *)
let package_member_items ~methods entries =
  List.filter_map
    (fun (name, kind, detail) ->
      match kind with
      | Index.Struct | Index.Variant | Index.Enum | Index.Handle | Index.Distinct | Index.Alias | Index.Kind | Index.Constant
      | Index.Function ->
          (* `Type.Member` is reached through its type. *)
          if String.contains name '.' then None else Some (item ~detail name (kind_of_entry kind))
      | Index.Method -> if methods then Some (item ~detail name `Method) else None
      | Index.Operator | Index.Constructor | Index.Subscript | Index.Flip | Index.Enum_map -> None)
    entries

(* The members an import of the package [id] may name. The server checks the
   file with the unfinished import, whose `$` is at [dollar], written as an import of the whole package, so that the check
   reaches a package that no other import names yet (lsp-D19). *)
let import_member_items t (b : P.build) (d : P.document) ~id ~dollar ~cursor =
  let text = d.P.text in
  let length = String.length text in
  let from i = String.sub text i (length - i) in
  let whole rest = String.sub text 0 dollar ^ " as " ^ placeholder_lower ^ ";" ^ rest in
  let line_end = Option.value ~default:length (String.index_from_opt text cursor '\n') in
  let candidates =
    match String.index_from_opt text cursor ';' with
    | Some semi when semi < line_end -> [ whole (from (semi + 1)); whole (from line_end) ]
    | Some semi -> [ whole (from line_end); whole (from (semi + 1)) ]
    | None -> [ whole (from line_end) ]
  in
  let parses candidate = match Cst.parse d.P.path candidate with Ok _ -> true | Error _ -> false | exception _ -> false in
  let analysis =
    match List.find_opt parses candidates with
    | Some candidate -> (
        try Some (P.analyze ~override:[ (d.P.path, candidate) ] ~placeholder:placeholder_lower t b) with _ -> None)
    | None -> P.ensure t b
  in
  match Option.bind analysis index_of with
  | None -> []
  | Some index ->
      (* The file's own package is not among those it imports, so only public
         members are offered. *)
      (* The placeholder is the import's qualifier. It names the instance that an
         import with arguments makes, whose signatures hold those arguments.
         Where another import already brings part of the package, the checker
         refuses the qualifier, and the members come from [id]. *)
      let of_ = Option.value ~default:id (index.Index.qualified ~path:d.P.path placeholder_lower) in
      package_member_items ~methods:true (index.Index.package_members ~of_ ~package:"")

(* The items whose label starts with the name typed so far, without the
   placeholders. *)
let typed prefix =
  List.filter (fun i -> String.starts_with ~prefix i.label && i.label <> placeholder_lower && i.label <> placeholder_upper)

(* The marker of a method call whose name follows a package's qualifier,
   `value!pkg$name` or `value!pkg[args]$name`, for a name that starts at
   [start]. *)
let qualified_marker text start =
  let rec opening depth i =
    if i < 0 then -1
    else match text.[i] with
      | ']' -> opening (depth + 1) (i - 1)
      | '[' -> if depth = 1 then i else opening (depth - 1) (i - 1)
      | _ -> opening depth (i - 1)
  in
  let dollar = start - 1 in
  let name_end = if dollar > 0 && text.[dollar - 1] = ']' then opening 0 (dollar - 1) else dollar in
  let rec before_space i = if i > 0 && String.contains " \t\r\n" text.[i - 1] then before_space (i - 1) else i in
  let marker_end = before_space (identifier_start text (max 0 (before_space name_end))) in
  if marker_end > 0 then Some text.[marker_end - 1] else None

(* What may stand at the cursor, whose name starts at [start] with [prefix]
   typed, in an import or an export line. *)
let import_items t (d : P.document) site ~prefix ~cursor =
  let build = Option.map snd (P.build_of t d.P.path) in
  let paths = match build with Some b -> P.importable b d.P.path | None -> [] in
  match (site, build) with
  | Import_path library, _ -> import_path_items (List.map fst paths) ~library ~prefix
  | Import_member { path; dollar }, Some b -> (
      match List.assoc_opt path paths with
      | Some id -> typed prefix (import_member_items t b d ~id ~dollar ~cursor)
      | None -> [])
  | Import_end, _ -> typed prefix [ item "as" `Keyword ]
  | Import_member _, None | Import_alias, _ -> []

(* What may stand at the cursor anywhere else. *)
let name_items t (d : P.document) ~start ~cursor ~prefix =
  let text = d.P.text in
  let trigger = if start > 0 then Some text.[start - 1] else None in
  let stop =
    let rec forward i = if i < String.length text && is_identifier_byte text.[i] then forward (i + 1) else i in
    forward cursor
  in
  let parses candidate = match Cst.parse d.P.path candidate with Ok _ -> true | Error _ -> false | exception _ -> false in
  (* The placeholder takes the case of the name typed so far. With no name
     typed after `@namespace$`, `pkg$` or `Type.`, the server tries a lower-case placeholder
     first, which parses in an expression, and then an upper-case one, the
     only case the grammar takes there in a type. *)
  let placeholders =
    if prefix <> "" then [ (if Cst.is_upper_identifier prefix then placeholder_upper else placeholder_lower) ]
    else
      match intrinsic_site text start with
      | Some (Namespace_member { call = None; _ }) -> [ placeholder_lower; placeholder_upper ]
      | None when trigger = Some '$' || trigger = Some '.' -> [ placeholder_lower; placeholder_upper ]
      | _ -> [ placeholder_lower ]
  in
  let placeholder, found =
    let rec first = function
      | [] -> (List.hd placeholders, None)
      | p :: rest -> (
          match List.find_opt parses (attempts text ~start ~stop ~placeholder:p) with
          | Some c -> (p, Some c)
          | None -> first rest)
    in
    first placeholders
  in
  let upper = String.equal placeholder placeholder_upper in
  let analysis =
    match (found, P.build_of t d.P.path) with
    | Some candidate, Some (_, b) -> (
        try Some (P.analyze ~override:[ (d.P.path, candidate) ] ~placeholder t b) with _ -> None)
    | _ -> None
  in
  let index = Option.bind analysis index_of in
  let fallback () = Option.bind (P.build_of t d.P.path) (fun (_, b) -> Option.bind (P.ensure t b) index_of) in
  let names ?of_package (index : Index.t) ~types =
    let entries, qualifiers = index.Index.in_scope ?of_package ~path:d.P.path () in
    let entries =
      List.filter_map
        (fun (name, kind, detail) ->
          if is_type_kind kind = types && kind <> Index.Operator && kind <> Index.Subscript && kind <> Index.Constructor
             && kind <> Index.Method && kind <> Index.Flip
          then Some (item ~detail name (kind_of_entry kind))
          else None)
        entries
    in
    entries @ List.map (fun q -> item ~detail:"package" q `Module) qualifiers
  in
  let keywords = List.map (fun k -> item k `Keyword) Cst.keywords in
  let probe = Option.bind index (fun (index : Index.t) -> match index.Index.probes with (_, p) :: _ -> Some (index, p) | [] -> None) in
  let member_item (name, k, detail) =
    let any_subject = match k with Index.Method_member s -> Tst.Signature.takes_any_subject s | _ -> false in
    item ~detail ~sort:(member_sort ~any_subject name) name
      (match k with
      | Index.Field_member -> `Field
      | Index.Case_member -> `Member
      | Index.Enum_member -> `Member
      | Index.Map_member -> `Property
      | Index.Method_member _ -> `Method
      | Index.Constant_member -> `Constant
      | Index.Function_member -> `Function
      | Index.Constructor_member -> `Constructor
      | Index.Alias_member -> `Struct)
  in
  let intrinsics site =
    let types_only = match probe with Some (_, Uses.Type_in _) -> true | _ -> false in
    let subject = match probe with Some (_, Uses.Member_of { ty; _ }) -> Some ty | _ -> None in
    intrinsic_items site ~types_only ~subject
  in
  let items =
    match (intrinsic_site text start, probe, trigger) with
    | Some site, _, _ -> intrinsics site
    | None, Some (index, Uses.Member_of { ty; package; path }), _ ->
        let offered = function
          | Index.Method_member s -> (
              match trigger with Some ':' -> called_with `Read s | Some '!' -> called_with `Mut s | _ -> false)
          | Index.Field_member | Index.Case_member | Index.Enum_member | Index.Map_member | Index.Constant_member | Index.Function_member
          | Index.Constructor_member | Index.Alias_member ->
              trigger <> Some ':' && trigger <> Some '!'
        in
        index.Index.members_of ty ~package ~path |> List.filter (fun (_, k, _) -> offered k) |> List.map member_item
    | None, Some (index, Uses.Package_member { of_; package }), _ ->
        index.Index.package_members ~of_ ~package
        |> List.filter (fun (_, kind, _) -> is_type_kind kind || not upper)
        |> package_member_items ~methods:false
    | None, Some (index, Uses.Package_method { ty; of_; package }), _ ->
        let mut = qualified_marker text start = Some '!' in
        index.Index.package_methods ty ~of_ ~package
        |> List.filter (fun (_, k, _) ->
               match k with Index.Method_member s -> called_with (if mut then `Mut else `Read) s | _ -> false)
        |> List.map member_item
    | None, Some (index, Uses.Type_member_of { ty; open_; package }), _ ->
        (* Only an alias stands where the grammar takes an upper-case name alone. *)
        index.Index.type_members_of ty ~open_ ~package
        |> List.filter (fun (_, k, _) -> (match k with Index.Alias_member -> true | _ -> not upper))
        |> List.map member_item
    | None, Some (index, Uses.Name_in { locals; package; _ }), _ ->
        List.map (fun (l : Tst.Nodes.Local.t) -> item ~detail:(Ty.to_string l.Tst.Nodes.Local.ty) l.Tst.Nodes.Local.name `Variable) locals
        @ names ~of_package:package index ~types:false @ keywords
    | None, Some (index, Uses.Type_in { params; package; _ }), _ ->
        List.map (fun p -> item p `Type_parameter) params @ names ~of_package:package index ~types:true
    | None, None, Some ('.' | ':' | '!' | '$') -> []
    | None, None, _ -> (match fallback () with Some index -> names index ~types:upper | None -> []) @ keywords
  in
  typed prefix items

let completion encoding t (d : P.document) (line, character) =
  let text = d.P.text in
  let cursor = Text.offset encoding (Text.lines text) (line, character) in
  let start = identifier_start text cursor in
  let prefix = String.sub text start (cursor - start) in
  let items =
    match import_site text start with
    | Some site -> import_items t d site ~prefix ~cursor
    | None -> name_items t d ~start ~cursor ~prefix
  in
  `Assoc [ ("isIncomplete", `Bool false); ("items", `List (List.map item_json (merge_overloads items))) ]
