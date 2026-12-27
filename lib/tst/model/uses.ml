(* Every name a check resolved, with what it resolved to: the index the
   language server answers "what is this name", "where is it declared" and
   "where else is it used" from (docs/design/language-server.md).

   Semantics already resolves each identifier; this records the
   resolution where semantics makes it, instead of a second resolver making it again.
   A check records nothing unless it was asked to, so a build pays nothing
   for it. *)

module Span = Source.Span

(* What a name resolved to. Each target is declared once, and the use that
   declares it carries [declaration]. *)
type target =
  (* A declaration of a package: a type, alias, constant, verb, subscript or
     enum map, by its id. *)
  | Decl of int
  (* A field of a struct, or a case of a variant, by the type that declares
     it. *)
  | Field of Ty.type_id * string
  (* A member of an enum. *)
  | Member of Ty.type_id * string
  (* A field of a field constructor that declares its own fields, by the
     constructor's declaration id: what a label names in `Box{seed = 1}`. *)
  | Label of int * string
  (* A local or parameter of a verb, by its id. *)
  | Local of int
  (* A type or number parameter, by its id. *)
  | Param of int
  (* A package, by its identity in the build. *)
  | Package of string
  (* A type, value or operation an intrinsic namespace supplies, by its
     spelling, as `@primitives$I64`. *)
  | Intrinsic of string

type use = { span : Span.t; target : target; declaration : bool }

(* What a completion asked about, recorded where a check met the
   placeholder name the language server wrote at the cursor. *)
type probe =
  (* A member read of a value of this type: `value.placeholder`,
     `value:placeholder(...)` or `value:@namespace$placeholder(...)`, in a
     file of [package]. *)
  | Member_of of { ty : Ty.t; package : string; path : string }
  (* A member of this type itself, `Type.placeholder`, in a file of
     [package]. [open_] holds the parameters of a generic type written bare,
     as in `Box.placeholder`. A type parameter `T Named` is veiled, also
     in an instance's check, since a body reaches only what `Named` requires. *)
  | Type_member_of of { ty : Ty.t; open_ : Ty.param list; package : string }
  (* A name after a package's qualifier, `pkg$placeholder`: the member of
     [of_] that a file of [package] names. *)
  | Package_member of { of_ : string; package : string }
  (* A method named with its package, `value:pkg$placeholder(...)`, on a value
     of type [ty]. *)
  | Package_method of { ty : Ty.t; of_ : string; package : string }
  (* A bare name: the locals in scope, innermost first. *)
  | Name_in of { locals : Nodes.Local.t list; package : string; path : string }
  (* A type name, bare or after an intrinsic namespace. *)
  | Type_in of { params : string list; package : string; path : string }

type t = {
  recording : bool;
  mutable uses : use list;
  (* Every local and parameter a use names, for its name and type. *)
  locals : (int, Nodes.Local.t) Hashtbl.t;
  (* The locals that are parameters of a verb or a lambda. *)
  parameters : (int, unit) Hashtbl.t;
  (* Every type and number parameter a use names. *)
  params : (int, Ty.param) Hashtbl.t;
  (* The parameters that stand for a declared kind in its requirements, by
     id, each with the id of the `kind` declaration. *)
  kinds : (int, int) Hashtbl.t;
  (* The placeholder name a completion wrote, and what the check found
     where it was written. *)
  placeholder : string option;
  mutable probes : (Span.t * probe) list;
}

let create ?placeholder recording =
  { recording; uses = []; locals = Hashtbl.create 64; parameters = Hashtbl.create 64; params = Hashtbl.create 16; kinds = Hashtbl.create 16; placeholder; probes = [] }

(* No span was written for a node the compiler made up, and nothing can be
   asked about it. *)
let written (span : Span.t) = span.Span.start_.Lexing.pos_cnum >= 0

let add t ?(declaration = false) span target =
  if t.recording && written span then t.uses <- { span; target; declaration } :: t.uses

let local t ?declaration ?(parameter = false) ?span (l : Nodes.Local.t) =
  if t.recording then begin
    Hashtbl.replace t.locals l.Nodes.Local.id l;
    if parameter then Hashtbl.replace t.parameters l.Nodes.Local.id ();
    add t ?declaration (Option.value span ~default:l.Nodes.Local.span) (Local l.Nodes.Local.id)
  end

(* In a requirement, `this Shooter` names a declared kind, and the checker
   makes the parameter [p] for the type that satisfies `Shooter` (generics.md
   §3.11). A use of [p] is then a use of [decl], which declares `Shooter`. *)
let stands_for_kind t (p : Ty.param) decl = if t.recording then Hashtbl.replace t.kinds p.Ty.id decl

let param t ?declaration span (p : Ty.param) =
  if t.recording then
    match Hashtbl.find_opt t.kinds p.Ty.id with
    | Some decl -> add t ?declaration span (Decl decl)
    | None ->
        Hashtbl.replace t.params p.Ty.id p;
        add t ?declaration span (Param p.Ty.id)

(* The use at [span] of a parameter that the checker found under [name] in
   a scope, standing for [arg] there. [generics] holds the generic parameters
   of the verb around the use, and [header] the parameters of the package
   around it. Both name the parameter whatever fills it: inside an instance
   [arg] is the concrete argument, and in a package that another package's
   parameter fills, [arg] is that other parameter. *)
let parameter t ?(generics = []) ~header span name (arg : Ty.arg) =
  let named =
    match (List.assoc_opt name generics, arg) with
    (* Default: a verb's generic parameter is the use's target, whatever type fills it. *)
    | (Some _ as p), _ -> p
    | None, (Ty.Type (Ty.Param p) | Ty.Number (Ty.Number_param p)) when Option.is_none p.Ty.of_package -> Some p
    (* Default: any other argument, a new type included, fills a parameter of the package's header,
       or a parameter that the scope of an alias's own header binds, which pass 3 records. *)
    | None, _ -> List.assoc_opt name header
  in
  Option.iter (param t span) named

(* Whether [name] is the placeholder a completion wrote. *)
let is_placeholder t name = match t.placeholder with Some p -> String.equal p name | None -> false

let probe t span p = if t.recording then t.probes <- (span, p) :: t.probes
