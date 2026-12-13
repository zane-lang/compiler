(* Expansions: an analysis over the finished TST (docs/design/semantics.md
   sem-D1). A verb that takes a block or a literal -- a parameter of a concept
   type at the instance a call names, other than a `T Type` parameter, which
   binds a type and passes nothing (Call.expands) -- has no function of its
   own: each call to such a verb is replaced
   by its body (docs/design/lowering.md low-L11). So such a verb must not reach a
   call to itself through the bodies it is written out into, or writing it
   out would never end. A declared subscript's body is also written out where
   the subscript is used, so a call reached through a subscript counts as
   well, and so does a call in the default of an entry that a
   field-constructor call omits. A call written in a lambda is not written
   out with the body around it: the lambda is a function of its own. *)

module T = Nodes
module S = Signature

(* A declaration at one instance, as a call names it and as lowering lowers
   it: an instance of a generic verb may take a concept where another takes
   none, since a concept type may fill a type parameter (generics.md §3.6). A
   verb that is not generic has the one instance with no arguments. *)
let node id (args : (Ty.param * Ty.arg) list) =
  (id, String.concat "," (List.map (fun (_, a) -> Ty.arg_to_string a) args))

let substitution (args : (Ty.param * Ty.arg) list) = List.map (fun ((p : Ty.param), a) -> (p.Ty.id, a)) args

(* Each call to a declared verb in a block, outside its lambdas, with the
   declaration and instance it names. A field-constructor call that omits an
   entry also makes the calls in that entry's default, which lowering writes
   out in its place: [defaults] gives the default of each omitted entry, and
   [seen] holds the defaults already followed, since a default may omit its
   own entry. *)
let rec calls ~defaults ~seen (b : T.Block.t) =
  List.concat_map (fun s -> List.concat_map (expr_calls ~defaults ~seen) (Traverse.stat_exprs s)) b.T.Block.stats

and expr_calls ~defaults ~seen (e : T.Expr.t) =
  (match Exits.declared e with Some (id, r) -> [ (node id r.T.Verb_ref.instance, e) ] | None -> [])
  @ (match e.T.Expr.node with
    | T.Expr.Construct_fields { ctor = { owner = S.Declared id; instance; _ }; fields; _ } ->
        let ctor = node id instance in
        List.concat_map
          (fun (slot, v) ->
            if
              List.exists (fun (f : T.Field_value.t) -> f.T.Field_value.slot = slot) fields
              || Hashtbl.mem seen (ctor, slot)
            then []
            else begin
              Hashtbl.replace seen (ctor, slot) ();
              expr_calls ~defaults ~seen v
            end)
          (defaults ctor)
    (* Default: only a construction with omitted fields expands defaults; any other node, a new one
       included, expands none. *)
    | _ -> [])
  @ List.concat_map
      (function
        | Traverse.Same x -> expr_calls ~defaults ~seen x
        | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> calls ~defaults ~seen b
        | Traverse.Lambda _ -> [])
      (Traverse.parts e)

(* What this analysis reads of the environment (docs/design/semantics.md §3). *)
type reads =
  [ `Diagnostics ]

let run (env : reads Env.t) (p : T.Program.t) =
  (* Only the bodies of verbs and subscripts are written out where they are
     used. A constant and an enum map are values, which no call writes out,
     and a default is written out with the constructor call that omits its
     entry, so [expr_calls] follows it from that call. A foreign verb's body
     is C, so writing it out reaches no call. *)
  let all = Bodies.all p in
  let bodies = Bodies.signed all in
  (* Each field constructor's defaults, by declaration and instance. *)
  let table = Hashtbl.create 16 in
  List.iter
    (fun (b : Bodies.t) ->
      match b.Bodies.form with
      | Bodies.Default { args; slot; value; _ } -> Hashtbl.add table (node b.Bodies.decl args) (slot, value)
      | Bodies.Verb _ | Bodies.Subscript _ | Bodies.Constant _ | Bodies.Enum_map _ -> ())
    all;
  let defaults ctor = Hashtbl.find_all table ctor in
  let args (b : Bodies.t) = match b.Bodies.instance with Some i -> i.T.Instance.args | None -> [] in
  (* The verbs and subscripts written out at each call, by declaration and
     instance: each that takes a concept at its instance (Call.expands), as
     lowering decides. *)
  let names = Hashtbl.create 16 in
  (* The declared subscripts, which are written out where they are used and
     so pass the calls in their bodies on to each body that uses them. *)
  let through = Hashtbl.create 16 in
  List.iter
    (fun (b : Bodies.t) ->
      (match Bodies.signature b with
      | Some signature when Call.expands signature (substitution (args b)) ->
          Hashtbl.replace names (node b.Bodies.decl (args b)) signature.S.name
      | _ -> ());
      match b.Bodies.form with
      | Bodies.Subscript _ -> Hashtbl.replace through b.Bodies.decl ()
      | Bodies.Verb _ | Bodies.Constant _ | Bodies.Enum_map _ | Bodies.Default _ -> ())
    bodies;
  let written_out ((id, _) as n) = Hashtbl.mem names n || Hashtbl.mem through id in
  (* The verbs and subscripts that the bodies of each expanding verb and
     subscript call: the body of its declaration, or the bodies of its
     instances when it is generic. Only calls to expanding verbs and
     subscripts count. *)
  let edges = Hashtbl.create 16 in
  List.iter
    (fun (b : Bodies.t) ->
      let id = node b.Bodies.decl (args b) in
      if written_out id then
        let seen = Hashtbl.create 8 in
        let found =
          match Bodies.code b with
          | Bodies.Block body -> calls ~defaults ~seen body
          | _ -> List.concat_map (expr_calls ~defaults ~seen) (Bodies.values b)
        in
        List.iter (fun (callee, e) -> if written_out callee then Hashtbl.add edges id (callee, e)) found)
    bodies;
  (* Whether writing out [from] reaches a call to [target]. *)
  let reaches from target =
    let seen = Hashtbl.create 16 in
    let rec go id =
      id = target
      || (not (Hashtbl.mem seen id))
         && begin
              Hashtbl.replace seen id ();
              List.exists (fun (callee, _) -> go callee) (Hashtbl.find_all edges id)
            end
    in
    go from
  in
  let reported = Hashtbl.create 8 in
  Hashtbl.iter
    (fun id name ->
      List.iter
        (fun (callee, (e : T.Expr.t)) ->
          if reaches callee id && not (Hashtbl.mem reported e.T.Expr.span) then begin
            Hashtbl.replace reported e.T.Expr.span ();
            Env.error env e.T.Expr.span
              (Printf.sprintf
                 "`%s` expands into itself: it takes a block or a literal, so each call to it is \
                  written out in place of the call, and this call is reached again"
                 name)
          end)
        (Hashtbl.find_all edges id))
    names
