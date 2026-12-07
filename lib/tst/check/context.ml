(* Pass 5's context (docs/design/semantics.md §3): the state the walk
   carries through a body -- its scopes, locals, return and resolve targets --
   and the queries the walk makes of a declaration's definition. None of this
   is part of the recursive walk itself. *)

open Env
module T = Nodes
module S = Signature

(* [Binder] names a `match` arm's payload or a handler's abort value;
   [Block_binder] names the value a block argument receives, which is
   read-only as a parameter is (control-flow.md §2.5). *)
type role = Symbol | Parameter | This | Binder | Block_binder

type binding = { local : T.Local.t; role : role }

(* Where a `return` and an `abort` go. An arm of a `match` is its own target:
   `=> expr` is `{ return expr }` (adt.md §5.1), so a `return` in an arm is
   the arm's value, and an arm that aborts makes the whole `match` abortable
   (§5.4). *)
type arm_results = {
  mutable results : (Ty.t * Span.t) list;
  mutable aborts : (Ty.t * Span.t) list;
}

type ret_target =
  | To_verb of { ret : Ty.t; abort : Ty.t option }
  | To_arm of arm_results
  | No_return

(* Where a `resolve` goes: the handler it finishes. *)
type resolve_target = To_handler of Ty.t | No_resolve

type ctx = {
  file : Env.file;
  package : string;
  is_root : bool;
  (* Generic parameters in scope and the types or numbers they stand for; in
     an instance, the arguments it was instantiated at. *)
  params : (string * Ty.arg) list;
  (* The generic parameters the signature declares, by identifier. *)
  generics : (string * Ty.param) list;
  mutable scopes : (string, binding) Hashtbl.t list;
  ret_target : ret_target;
  resolve_target : resolve_target;
  is_mut : bool;
  (* In a constructor: the type that `init{ }` builds. *)
  building : Ty.t option;
}


let type_scope ctx = Type_decls.scope ~params:ctx.params ~generics:ctx.generics ctx.file

let find_local ctx name = List.find_map (fun tbl -> Hashtbl.find_opt tbl name) ctx.scopes

let push ctx = { ctx with scopes = Hashtbl.create 8 :: ctx.scopes }

let fresh_local env name ty span =
  incr env.counters.next_local;
  { T.Local.id = !(env.counters.next_local); name; ty; span }

let bind ctx role (local : T.Local.t) =
  match ctx.scopes with
  | top :: _ -> Hashtbl.replace top local.T.Local.name { local; role }
  | [] -> ()

(* lexical.md §4.5: a local may not reuse an identifier already in scope -- an enclosing
   local or parameter, a parameter of the generic signature, or a
   package-scope identifier the file can write. *)
let declare env ctx role (name : N.Name.t) ty =
  let text = name.N.Name.text and span = name.N.Name.span in
  let what =
    match role with Block_binder -> "a block's binder" | Binder -> "a binder" | _ -> "a local"
  in
  (match find_local ctx text with
  | Some b ->
      error env span
        (Printf.sprintf
           "%s is already declared at %s, and %s may not reuse an identifier in scope \
            (lexical.md §4.5)"
           (quote text) (where b.local.T.Local.span) what)
  | None -> (
      if List.mem_assoc text ctx.params then
        error env span
          (Printf.sprintf "%s is a parameter of this verb, and %s may not reuse it (lexical.md §4.5)"
             (quote text) what)
      else
        match bare_values env ctx.file text with
        | d :: _ ->
            error env span
              (Printf.sprintf
                 "%s names the declaration at %s, and %s may not reuse an identifier in \
                  scope (lexical.md §4.5)"
                 (quote text) (where d.span) what)
        | [] -> ()));
  let local = fresh_local env text ty span in
  bind ctx role local;
  (* A block's binder receives its value as a parameter receives its argument
     (control-flow.md §2.5), so the language server reports it as one. *)
  Uses.local env.per_check.uses ~declaration:true ~parameter:(role = Block_binder) local;
  local

(* Every local in scope, innermost first: what a completion of a bare name
   offers. *)
let locals_in_scope ctx =
  let seen = Hashtbl.create 16 in
  List.concat_map
    (fun tbl ->
      Hashtbl.fold (fun name b acc -> if Hashtbl.mem seen name then acc else (Hashtbl.add seen name (); b.local :: acc)) tbl [])
    ctx.scopes

(* A list of field entries, in a field-constructor call `Type{ f = x; }` or in
   an `init{ f = x; }`, gives each field once. [seen] holds the fields the
   list gave before [name]; this records [name] in it. *)
let note_field env seen (name : Sst.Nodes.Name.t) =
  let text = name.Sst.Nodes.Name.text in
  if Hashtbl.mem seen text then
    error env name.Sst.Nodes.Name.span (Printf.sprintf "the field %s is given twice" (quote text))
  else Hashtbl.add seen text ()

(* The target of a call that resolved to [s]. The checker's own stand-ins,
   spelled `<value>` and `<case>`, are no name a program wrote. *)
let record_callee env at (s : S.t) =
  match s.S.owner with
  | S.Declared id -> Uses.add env.per_check.uses at (Uses.Decl id)
  | S.Intrinsic spelling when String.length spelling > 0 && spelling.[0] <> '<' ->
      Uses.add env.per_check.uses at (Uses.Intrinsic spelling)
  | S.Intrinsic _ -> ()

(* `^` marks how a place holds its owner, not what type the value has (memory.md
   §2.1), so no expression's type carries it: a `^T` local read, and a call
   that returns `^T`, are values of type `T`. Whether a place holds a roaming
   owner is read from the local's or the signature's declared type. *)
let mk node ty span =
  let ty = match ty with Ty.Roaming t -> t | t -> t in
  { T.Expr.node; ty; span }
let invalid span = mk T.Expr.Invalid Ty.Error span

(* A declared type's definition with its arguments applied. A distinct type
   reads through to the type it was defined as, since it is "structurally
   equal to its right-hand side" (types.md §5.1). *)
let rec definition env ?(depth = 0) (t : Ty.t) : (Ty.type_id * definition) option =
  match Ty.strip_mode t with
  | Ty.Named (tid, args) -> (
      match Type_decls.type_info_of_id env tid with
      | Some ({ definition = Some def; _ } as info) -> (
          let s = Ty.bindings info.params args in
          let apply = List.map (fun (n, t) -> (n, Ty.subst s t)) in
          match def with
          | Struct fs -> Some (tid, Struct (apply fs))
          | Variant cs -> Some (tid, Variant (apply cs))
          | Enum ms -> Some (tid, Enum ms)
          | Handle h -> Some (tid, Handle h)
          | Distinct rhs -> if depth > 16 then None else definition env ~depth:(depth + 1) (Ty.subst s rhs))
      | _ -> None)
  | _ -> None

let accessible_sig ctx (s : S.t) =
  match s.home with
  | S.Package p -> String.equal p ctx.package || not (is_private s.name)
  | S.Namespace _ -> true
