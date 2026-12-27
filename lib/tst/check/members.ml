(* Pass 5: member reads -- field reads, case reads and enum-map reads (sem-D10)
   -- payloadless enum members written on their type, and `init{ }`. *)


open Env
module N = Sst.Nodes
module T = Nodes
module S = Signature

open Context
open Walk
open Handlers
open Literals

(* The position and type of the field [name] among [declared]. *)
let field_slot name declared =
  let rec slot i = function
    | [] -> None
    | (n, t) :: rest -> if String.equal n name then Some (i, t) else slot (i + 1) rest
  in
  slot 0 declared

(* An enum map is found where a method is: in the enum's home package, then
   in the current package. *)
let map_read env ctx span ~at target tid property ~missing =
  let maps = Option.value ~default:[] (Verbs.enum_maps (Env.verbs env) (tid, property)) in
  let in_package p = List.filter (fun m -> m.map_decl.package = p) maps in
  let visible = in_package tid.Ty.package @ in_package ctx.package in
  match visible with
  | m :: _ ->
      Uses.add (Env.uses env) at (Uses.Decl m.map_decl.id);
      mk (T.Expr.Map_read { target; map = m.map_decl.id; property }) m.map_ty span
  | [] ->
      missing ();
      invalid span

(* A `_` field is private to the package that declares its type, whether a
   function, a method, a constructor or an operator names it (types.md
   §2.3). *)
let private_field env ctx span (tid : Ty.type_id) f =
  if is_private f && not (String.equal tid.Ty.package ctx.package) then
    error env span
      (Messages.private_to ~field:true ~package:tid.Ty.package f)

(* sem-D10: a member read is a field read, a case read or an enum-map read, and
   only the target's type determines which. sem-D13: a case read can fail, so it takes a
   handler, and the others cannot, so they take none. *)
let member env ~flow ctx span target (field : N.Name.t) handle =
  let target = expr env ctx target in
  let f = field.N.Name.text in
  if Uses.is_placeholder (Env.uses env) f then Uses.probe (Env.uses env) field.N.Name.span (Uses.Member_of { ty = target.T.Expr.ty; package = ctx.package; path = ctx.file.path });
  let no_handler () =
    match handle with
    | Some (h : N.Abort_handle.t) ->
        error env h.N.Abort_handle.span
          (Printf.sprintf "reading %s cannot fail, so it takes no handler" (quote f))
    | None -> ()
  in
  match Ty.strip_mode target.T.Expr.ty with
  | Ty.Veiled p ->
      Veiled.member env field.N.Name.span f p;
      ignore (handler_opt env ctx ~abort:Ty.Error ~ok:Ty.Error handle);
      invalid span
  | Ty.Error ->
      ignore (handler_opt env ctx ~abort:Ty.Error ~ok:Ty.Error handle);
      invalid span
  (* Default: any other type, a new one included, has its members looked up through its definition,
     and a type with no definition gets an error there. *)
  | ty -> (
      match definition env ty with
      | Some (tid, Struct fields) -> (
          no_handler ();
          let rec slot i = function
            | [] -> None
            | (n, t) :: rest -> if String.equal n f then Some (i, t) else slot (i + 1) rest
          in
          match slot 0 fields with
          | None -> map_read env ctx span ~at:field.N.Name.span target tid f ~missing:(fun () ->
                error env field.N.Name.span
                  (Printf.sprintf "%s has no field %s" (quote tid.Ty.name) (quote f)))
          | Some (i, t) ->
              private_field env ctx field.N.Name.span tid f;
              Uses.add (Env.uses env) field.N.Name.span (Uses.Field (tid, f));
              mk (T.Expr.Field { target; field = f; slot = i }) t span)
      | Some (tid, Variant cases) -> (
          match List.assoc_opt f cases with
          | None ->
              no_handler ();
              map_read env ctx span ~at:field.N.Name.span target tid f ~missing:(fun () ->
                  error env field.N.Name.span
                    (Printf.sprintf "%s has no case %s" (quote tid.Ty.name) (quote f)))
          | Some payload -> (
              Uses.add (Env.uses env) field.N.Name.span (Uses.Field (tid, f));
              match handle with
              | None ->
                  error env span
                    (Printf.sprintf
                       "reading the case %s of %s fails when another case is live, so \
                        it takes a `?` or `??` handler"
                       (quote f) (quote tid.Ty.name));
                  mk (T.Expr.Case_read { target; case = f; handler = { T.Handler.binder = None; body = { T.Block.binder = None; stats = []; span }; ok = payload; span } }) payload span
              | Some h ->
                  let h = type_handler env ctx ~abort:Ty.unit_primitive ~ok:payload h in
                  mk (T.Expr.Case_read { target; case = f; handler = h }) payload span))
      | Some (tid, Enum _) ->
          no_handler ();
          map_read env ctx span ~at:field.N.Name.span target tid f ~missing:(fun () ->
              error env field.N.Name.span
                (Printf.sprintf "no enum map %s is declared for %s" (quote f) (quote tid.Ty.name)))
      | _ ->
          ignore flow;
          no_handler ();
          error env field.N.Name.span
            (Messages.no_member ~owner:(Ty.to_string ty) f);
          invalid span)

(* `Colors.red`: a payloadless enum member; `Synth.name`: an associated
   constant, a package constant of the type's home package (types.md
   §3.4). A variant case is written with its payload, and a named
   constructor is called. *)
let type_member env ctx span (type_ : N.Name_type.t) (member : N.Name.t) =
  let m = member.N.Name.text in
  let scope = type_scope ctx in
  let head = Type_decls.resolve_head env scope type_ in
  let t = Type_decls.apply env scope span head type_ [] in
  let named, open_ = Option.value ~default:(t, []) (Type_decls.bare_type env head) in
  Type_decls.probe_type_member env scope type_ member ~open_ named;
  let constant =
    match t with
    | Ty.Named (tid, _) -> (
        match Verbs.associated_constant (Env.verbs env) tid m with
        | Some { S.owner = S.Declared id; _ } -> Some (Names.decl (Env.names env) id)
        (* Default: no such constant. *)
        | _ -> None)
    (* Default: only a declared type has associated constants of its own. *)
    | _ -> None
  in
  match (t, definition env t) with
  (* `T.name` through a type parameter: the constant the kind of [p]
     requires, of the type the requirement writes; each instance reads the
     constant of the type that fills [p] (generics.md §3.8). *)
  | Ty.Veiled p, _ -> (
      let wanted (s : S.t) =
        match s.S.kind with
        | S.Associated_constant c -> c.member = m
        (* Default: any other requirement, a new form included, reads no constant. *)
        | _ -> false
      in
      match Requirements.through env p ~wanted with
      | r :: _ -> mk T.Expr.Invalid r.S.ret span
      | [] ->
          Veiled.type_member env span m p;
          invalid span)
  | Ty.Error, _ -> invalid span
  | _ when Option.is_some constant ->
      let d = Option.get constant in
      Uses.add (Env.uses env) member.N.Name.span (Uses.Decl d.id);
      (* A `_` constant is private to its type's home package, as any
         package constant is (packages.md §4.1). *)
      if is_private m && not (String.equal d.package ctx.package) then
        error env member.N.Name.span (Messages.private_to ~package:d.package (decl_name d));
      let ty = Constants.constant_type ~walk:ctx.walk env d in
      mk (T.Expr.Var (T.Name_ref.Global { decl = d.id; name = decl_name d })) ty span
  | _, Some (tid, Enum members) when List.mem m members ->
      Uses.add (Env.uses env) member.N.Name.span (Uses.Member (tid, m));
      mk (T.Expr.Enum_member m) t span
  (* Default: a type with a definition reaches the arms below whatever its type is, and
     its definition alone selects the arm. *)
  | _, Some (tid, Enum _) ->
      error env member.N.Name.span (Messages.no_member ~owner:tid.Ty.name m);
      invalid span
  | _, Some (tid, Variant cases) when List.mem_assoc m cases ->
      error env span
        (Printf.sprintf "%s is a case of %s, and a case is built with its payload: `%s.%s(...)`"
           (quote m) (quote tid.Ty.name) tid.Ty.name m);
      invalid span
  (* Default: any other type, a new one included, has no members, and is reported. *)
  | _ ->
      error env span
        (Messages.no_member ~owner:(Ty.to_string t) m ^ " that can be read without a call");
      invalid span

(* One entry of `init{ }`, checked against the field of the same name in
   [declared]: assigned once, and with a value of the field's type. *)
let init_field env ctx built tid declared seen (f : N.Field_arg.t) =
  let name = f.N.Field_arg.name.N.Name.text in
  let value = expr env ctx f.N.Field_arg.value in
  note_field env seen f.N.Field_arg.name;
  match field_slot name declared with
  | None ->
      error env f.N.Field_arg.name.N.Name.span
        (Printf.sprintf "%s has no field %s" (quote (Ty.to_string built)) (quote name));
      None
  | Some (i, t) ->
      private_field env ctx f.N.Field_arg.name.N.Name.span tid name;
      Uses.add (Env.uses env) f.N.Field_arg.name.N.Name.span (Uses.Field (tid, name));
      if not (Ty.assignable ~dst:t ~src:value.T.Expr.ty) then
        error env value.T.Expr.span
          (Printf.sprintf
             "the field %s is %s, and this is %s; `init{ }` is not a coercion site, so a \
              conversion is written out"
             (quote name)
             (quote (Ty.to_string t))
             (quote (Ty.to_string value.T.Expr.ty)));
      Some { T.Field_value.name; slot = i; value; span = f.N.Field_arg.span }

let init env ctx span fields =
  match ctx.building with
  | None ->
      error env span
        "`init{ }` is valid only in a constructor body, which is what naming a verb after a type \
         unlocks; a verb so named that writes a return type is an associated function, and builds \
         nothing";
      List.iter (fun (f : N.Field_arg.t) -> ignore (expr env ctx f.N.Field_arg.value)) fields;
      invalid span
  | Some built -> (
      match definition env built with
      (* Only a constructor in the type's own package assigns its fields,
         public ones included (types.md §3.7, §3.11). *)
      | Some (_, Struct _) when Verb_signatures.home built <> Some (S.Package ctx.package) ->
          List.iter (fun (f : N.Field_arg.t) -> ignore (expr env ctx f.N.Field_arg.value)) fields;
          error env span
            (Cite.spec "types.md" [ "3.7"; "3.11" ] @@ Printf.sprintf
               "`init{ }` is valid only in a constructor declared in the home package of the type it \
                builds, and %s is not the home of %s; a constructor here returns a value that another \
                constructor of the type builds"
               (quote ctx.package) (quote (Ty.to_string built)));
          invalid span
      | Some (tid, Struct declared) ->
          let seen = Hashtbl.create 8 in
          let values = List.filter_map (init_field env ctx built tid declared seen) fields in
          let missing = List.filter (fun (n, _) -> not (Hashtbl.mem seen n)) declared in
          if missing <> [] then
            error env span
              (Printf.sprintf "`init{ }` assigns every field, and this one leaves out %s"
                 (String.concat ", " (List.map (fun (n, _) -> quote n) missing)));
          mk (T.Expr.Init values) built span
      | Some (tid, Enum _) ->
          List.iter (fun (f : N.Field_arg.t) -> ignore (expr env ctx f.N.Field_arg.value)) fields;
          error env span
            (Printf.sprintf
               "`init{ }` assigns a struct's fields, and the enum %s has none; its constructor \
                returns one of its members, as `%s.member`"
               (quote tid.Ty.name) tid.Ty.name);
          invalid span
      | Some (tid, Variant _) ->
          List.iter (fun (f : N.Field_arg.t) -> ignore (expr env ctx f.N.Field_arg.value)) fields;
          error env span
            (Printf.sprintf
               "`init{ }` assigns a struct's fields, and the variant %s has none; its constructor \
                returns one of its cases, as `%s.case(payload)`"
               (quote tid.Ty.name) tid.Ty.name);
          invalid span
      | _ ->
          error env span
            (Printf.sprintf "`init{ }` builds a struct, and %s is not one" (quote (Ty.to_string built)));
          List.iter (fun (f : N.Field_arg.t) -> ignore (expr env ctx f.N.Field_arg.value)) fields;
          invalid span)
