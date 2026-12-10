(* Expansions: an analysis over the finished TST (docs/design/semantics.md
   D1). A verb that takes a block or a literal -- a parameter of a concept
   type at the instance a call names, other than a `T Type` parameter, which
   binds a type and passes nothing (Call.expands) -- has no function of its
   own: each call to such a verb is replaced
   by its body (docs/design/lowering.md L11). So such a verb must not reach a
   call to itself through the bodies it is written out into, or writing it
   out would never end. A declared subscript's body is also written out where
   the subscript is used, so a call reached through a subscript counts as
   well. A call written in a lambda is not written out with the body around
   it: the lambda is a function of its own. *)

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
   declaration and instance it names. *)
let rec calls (b : T.Block.t) =
  List.concat_map (fun s -> List.concat_map expr_calls (Traverse.stat_exprs s)) b.T.Block.stats

and expr_calls (e : T.Expr.t) =
  (match Exits.declared e with Some (id, r) -> [ (node id r.T.Verb_ref.instance, e) ] | None -> [])
  @ List.concat_map
      (function
        | Traverse.Same x -> expr_calls x
        | Traverse.Arm b | Traverse.Handler b | Traverse.Block b -> calls b
        | Traverse.Lambda _ -> [])
      (Traverse.parts e)

let run env (p : T.Program.t) =
  (* The verbs written out at each call, by declaration and instance: each
     that takes a concept at its instance (Call.expands), as lowering
     decides. *)
  let names = Hashtbl.create 16 in
  List.iter
    (fun (pkg : T.Package.t) ->
      List.iter
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Verb { signature; body = T.Decl.Checked _ | T.Decl.Foreign _ } when Call.expands signature [] ->
              Hashtbl.replace names (node d.T.Decl.id []) signature.S.name
          | _ -> ())
        pkg.T.Package.decls)
    p.T.Program.packages;
  List.iter
    (fun (i : T.Instance.t) ->
      if Call.expands i.T.Instance.signature (substitution i.T.Instance.args) then
        Hashtbl.replace names (node i.T.Instance.decl i.T.Instance.args) i.T.Instance.signature.S.name)
    p.T.Program.instances;
  (* The declared subscripts, which are written out where they are used and
     so pass the calls in their bodies on to each body that uses them. *)
  let through = Hashtbl.create 16 in
  List.iter
    (fun (pkg : T.Package.t) ->
      List.iter
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Subscript _ -> Hashtbl.replace through d.T.Decl.id ()
          | _ -> ())
        pkg.T.Package.decls)
    p.T.Program.packages;
  let written_out ((id, _) as n) = Hashtbl.mem names n || Hashtbl.mem through id in
  (* The verbs and subscripts that the bodies of each expanding verb and
     subscript call: the body of its declaration, or the bodies of its
     instances when it is generic. Only calls to expanding verbs and
     subscripts count. *)
  let edges = Hashtbl.create 16 in
  let add id body =
    if written_out id then
      List.iter
        (fun (callee, e) -> if written_out callee then Hashtbl.add edges id (callee, e))
        (calls body)
  in
  List.iter
    (fun (pkg : T.Package.t) ->
      List.iter
        (fun (d : T.Decl.t) ->
          match d.T.Decl.node with
          | T.Decl.Verb { body = T.Decl.Checked { body; _ }; _ } -> add (node d.T.Decl.id []) body
          | T.Decl.Subscript { value = Some v; _ } ->
              let stat = { T.Stat.node = T.Stat.Expr v; span = v.T.Expr.span } in
              add (node d.T.Decl.id []) { T.Block.binder = None; stats = [ stat ]; span = v.T.Expr.span }
          | _ -> ())
        pkg.T.Package.decls)
    p.T.Program.packages;
  List.iter
    (fun (i : T.Instance.t) -> add (node i.T.Instance.decl i.T.Instance.args) i.T.Instance.body)
    p.T.Program.instances;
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
