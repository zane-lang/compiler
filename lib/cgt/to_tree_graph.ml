(* The CGT as a tree to print, the `--cgt` view. Every expression shows its
   machine type. *)

open Tree_graph
open Nodes

(* A layout, one position per line: a string's handle as `text @8 when
   [0]=1`, or `when [0]=1 (a byte)` under a packed sum's case, a list's as `list @8 of T (16 bytes
   apart)`, a boxed member as `box @8 of T (24 bytes)`, and a foreign
   handle as `handle @0 freed by T.free, set by T.set`. *)
let positions (ps : Layout.position list) =
  map_seq
    (fun (p : Layout.position) ->
      let tags =
        match p.tags with
        | [] -> ""
        | ts ->
            let tag (o, t) =
              match Layout.packed_case t with
              | Some case -> Printf.sprintf "[%d]=%d (a byte)" o case
              | None -> Printf.sprintf "[%d]=%d" o t
            in
            " when " ^ String.concat ", " (List.map tag ts)
      in
      match p.kind with
      | Layout.Text -> Leaf (Printf.sprintf "text @%d%s" p.offset tags)
      | Layout.List { stride; elements } ->
          Leaf (Printf.sprintf "list @%d of %s (%d bytes apart)%s" p.offset elements stride tags)
      | Layout.Array { count; stride; elements } ->
          Leaf (Printf.sprintf "array @%d of %d %s (%d bytes apart)%s" p.offset count elements stride tags)
      | Layout.Box { size; payload } ->
          Leaf (Printf.sprintf "box @%d of %s (%d bytes)%s" p.offset payload size tags)
      | Layout.Foreign { free; set } ->
          Leaf
            (Printf.sprintf "handle @%d freed by %s%s%s" p.offset free
               (match set with Some s -> ", set by " ^ s | None -> "")
               tags))
    ps

let layout (l : Layout.t) = Leaf l

(* A spawned call's subject region (Expr.island): the frame member the
   subject is read through, the member a copy of the subject is made in, if
   any, and the subject's size and layout. *)
let subject_region (i : Expr.island) =
  fields
    ([ ("field", Leaf (string_of_int i.Expr.field)) ]
    @ (match i.Expr.copy with Some c -> [ ("copy", Leaf (string_of_int c)) ] | None -> [])
    @ [ ("size", Leaf (string_of_int i.Expr.size)); ("layout", layout i.Expr.value_layout) ])

let rec expr (e : Expr.t) =
  let typed s = Leaf (s ^ " : " ^ Ty.to_string e.Expr.ty) in
  let call title fn args =
    group title
      (fields
         [ ("type", Leaf (Ty.to_string e.Expr.ty)); ("fn", Leaf fn); ("args", map_seq expr args) ])
  in
  match e.Expr.node with
  | Expr.Int i -> typed (Int64.to_string i)
  | Expr.Float f -> typed (Printf.sprintf "%h" f)
  | Expr.Bool b -> typed (string_of_bool b)
  | Expr.Text s -> typed (Printf.sprintf "%S" s)
  | Expr.Unit -> typed "unit"
  | Expr.Local id -> typed (Printf.sprintf "local #%d" id)
  | Expr.Address id -> typed (Printf.sprintf "address of #%d" id)
  | Expr.Deref p ->
      group "deref" (fields [ ("type", Leaf (Ty.to_string e.Expr.ty)); ("ptr", expr p) ])
  | Expr.Record members ->
      group "record"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ( "members",
               map_seq
                 (fun (i, m) -> group (Printf.sprintf "member %d" i) (expr m))
                 members );
           ])
  | Expr.Member { value; index } ->
      group "member"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ("index", Leaf (string_of_int index));
             ("value", expr value);
           ])
  | Expr.Case { index; payload } ->
      group "case"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ("index", Leaf (string_of_int index));
             ("payload", expr payload);
           ])
  | Expr.Payload { value; index } ->
      group "payload"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ("index", Leaf (string_of_int index));
             ("value", expr value);
           ])
  | Expr.Offset { base; within; path } ->
      group "offset"
        (fields
           [
             ("within", Leaf (Ty.to_string within));
             ("path", Leaf (String.concat "." (List.map string_of_int path)));
             ("base", expr base);
           ])
  | Expr.Take { address; layout = l } ->
      group "take"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ("address", expr address);
             ("layout", layout l);
           ])
  | Expr.Copy { value; layout = l } ->
      group "copy"
        (fields
           [ ("type", Leaf (Ty.to_string e.Expr.ty)); ("value", expr value); ("layout", layout l) ])
  | Expr.Box { value; layout = l } ->
      group "box" (fields [ ("value", expr value); ("layout", layout l) ])
  | Expr.Layout l -> Leaf ("layout " ^ l)
  | Expr.Function fn -> Leaf ("function " ^ fn)
  | Expr.Global g -> Leaf ("global " ^ g)
  | Expr.Snapshot p ->
      group "snapshot" (fields [ ("type", Leaf (Ty.to_string e.Expr.ty)); ("ptr", expr p) ])
  | Expr.Escape { value; layout = l; exit } ->
      let exit = match exit with Some label -> Printf.sprintf "@%d" label | None -> "function" in
      group "escape" (fields [ ("exit", Leaf exit); ("value", expr value); ("layout", layout l) ])
  | Expr.Call { fn; args } -> call "call" fn args
  | Expr.Call_value { fn; args } ->
      group "call value"
        (fields
           [ ("type", Leaf (Ty.to_string e.Expr.ty)); ("fn", expr fn); ("args", map_seq expr args) ])
  | Expr.Runtime { fn; args } -> call "runtime" (Runtime.name fn) args
  | Expr.Foreign_call { thunk; args } -> call "foreign call" thunk args
  | Expr.Math { fn; args } ->
      group "math"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ("fn", Leaf (Math.name fn));
             ("args", map_seq expr args);
           ])
  | Expr.Binary { op; left; right } ->
      group "binary"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ("op", Leaf (Expr.binop_to_string op));
             ("left", expr left);
             ("right", expr right);
           ])
  | Expr.Flip value ->
      group "flip" (fields [ ("type", Leaf (Ty.to_string e.Expr.ty)); ("value", expr value) ])
  | Expr.Convert value ->
      group "convert" (fields [ ("type", Leaf (Ty.to_string e.Expr.ty)); ("value", expr value) ])
  | Expr.Expand { label; body; result } ->
      group "expand"
        (fields
           ([
              ("type", Leaf (Ty.to_string e.Expr.ty));
              ("label", Leaf (Printf.sprintf "@%d" label));
            ]
           @ (match result with
             | Some id -> [ ("result", Leaf (Printf.sprintf "#%d" id)) ]
             | None -> [])
           @ [ ("body", map_seq stat body) ]))
  | Expr.Make_list { list; body } ->
      group "make list"
        (fields
           [
             ("type", Leaf (Ty.to_string e.Expr.ty));
             ("list", Leaf (Printf.sprintf "#%d" list));
             ("body", map_seq stat body);
           ])
  | Expr.Push { list; value; stride; layout = l } ->
      group "push"
        (fields
           ([ ("list", expr list); ("value", expr value); ("stride", Leaf (string_of_int stride)) ]
           @ match l with Some l -> [ ("layout", layout l) ] | None -> []))
  | Expr.Held { id; scope; value; layout = l } ->
      group "held"
        (fields
           [
             ("local", Leaf (Printf.sprintf "#%d" id));
             ("scope", Leaf (Printf.sprintf "%%%d" scope));
             ("value", expr value);
             ("layout", layout l);
           ])

and stat = function
  | Stat.Let { id; value } ->
      group "let" (fields [ ("local", Leaf (Printf.sprintf "#%d" id)); ("value", expr value) ])
  | Stat.Hold { id; scope; value; layout = l } ->
      group "hold"
        (fields
           ([
              ("local", Leaf (Printf.sprintf "#%d" id));
              ("scope", Leaf (Printf.sprintf "%%%d" scope));
              ("value", expr value);
            ]
           @ [ ("layout", layout l) ]))
  | Stat.Store { address; value } ->
      group "store" (fields [ ("address", expr address); ("value", expr value) ])
  | Stat.Overwrite { address; value; layout = l; setters } ->
      group "overwrite"
        (fields
           ([ ("address", expr address); ("value", expr value); ("layout", layout l) ]
           @ if setters then [ ("setters", Leaf "yes") ] else []))
  | Stat.Place { address; value; layout = l } ->
      group "place"
        (fields [ ("address", expr address); ("value", expr value); ("layout", layout l) ])
  | Stat.Reserve { id; scope; ty; layout = l } ->
      group "reserve"
        (fields
           [
             ("local", Leaf (Printf.sprintf "#%d" id));
             ("scope", Leaf (Printf.sprintf "%%%d" scope));
             ("type", Leaf (Ty.to_string ty));
             ("layout", layout l);
           ])
  | Stat.Scope { id; body } ->
      let arena = Leaf (Printf.sprintf "%%%d" id) in
      group "scope" (fields [ ("id", arena); ("body", map_seq stat body) ])
  | Stat.Assign { place = { local; deref; path; _ }; value } ->
      let target =
        Printf.sprintf "%s#%d%s"
          (if deref then "*" else "")
          local
          (String.concat "" (List.map (Printf.sprintf ".%d") path))
      in
      group "assign" (fields [ ("place", Leaf target); ("value", expr value) ])
  | Stat.Eval e -> group "eval" (expr e)
  | Stat.Return e -> group "return" (expr e)
  | Stat.If { cond; body } ->
      group "if" (fields [ ("cond", expr cond); ("body", map_seq stat body) ])
  | Stat.Repeat { count; pass; independent; at; body } ->
      group "repeat"
        (fields
           ([ ("count", expr count) ]
           @ (match pass with Some id -> [ ("pass", Leaf (Printf.sprintf "#%d" id)) ] | None -> [])
           @ (if independent then [ ("independent", Leaf "true") ] else [])
           @ [ ("body", map_seq stat body) ]))

  | Stat.While { cond; body } ->
      group "while" (fields [ ("cond", expr cond); ("body", map_seq stat body) ])
  | Stat.Switch { value; cases } ->
      group "switch"
        (fields
           [
             ("value", expr value);
             ( "cases",
               map_seq
                 (fun (i, body) -> group (Printf.sprintf "case %d" i) (map_seq stat body))
                 cases );
           ])
  | Stat.Leave label -> Leaf (Printf.sprintf "leave @%d" label)
  | Stat.Spawn { task; scope; thunk; frame; args; dest; layout = l; island } ->
      group "spawn"
        (fields
           ([
              ("task", Leaf (Printf.sprintf "#%d" task));
              ("scope", Leaf (Printf.sprintf "%%%d" scope));
              ("thunk", Leaf thunk);
              ("frame", Leaf (Ty.to_string frame));
              ("args", map_seq expr args);
            ]
           @ (match dest with
             | Some id -> [ ("dest", Leaf (Printf.sprintf "#%d" id)); ("layout", layout l) ]
             | None -> [])
           @ match island with Some i -> [ ("island", subject_region i) ] | None -> []))
  | Stat.Join task -> Leaf (Printf.sprintf "join #%d" task)

(* A function local to its object, as every function of a program is, prints
   no linkage. *)
let linkage (f : Func.t) =
  match f.Func.linkage with
  | Linkage.Local -> []
  | Linkage.Exported -> [ ("linkage", Leaf "exported") ]
  | Linkage.Shared -> [ ("linkage", Leaf "shared") ]
  | Linkage.Imported -> [ ("linkage", Leaf "imported") ]
  | Linkage.Available -> [ ("linkage", Leaf "available") ]

let global (g : Global.t) =
  let linkage =
    match g.Global.linkage with
    | Linkage.Local -> ""
    | Linkage.Exported -> ", exported"
    | Linkage.Shared -> ", shared"
    | Linkage.Imported -> ", imported"
    | Linkage.Available -> ", available"
  in
  Leaf (Printf.sprintf "%s : %s%s" g.Global.symbol (Ty.to_string g.Global.ty) linkage)

let func (f : Func.t) =
  group "func"
    (fields
       ([ ("symbol", Leaf f.Func.symbol) ]
       @ linkage f
       @ [
         ( "params",
           map_seq
             (fun (id, t) -> Leaf (Printf.sprintf "local #%d : %s" id (Ty.to_string t)))
             f.Func.params );
         ("ret", Leaf (Ty.to_string f.Func.ret));
         ("body", map_seq stat f.Func.body);
       ]))

let crossing = function
  | Foreign.Scalar t -> Ty.to_string t
  | Foreign.Bool -> "bool"
  | Foreign.Unit -> "void"
  | Foreign.View -> "view"
  | Foreign.Terminated -> "terminated"
  | Foreign.Address -> "address"
  | Foreign.Elements { size; align } -> Printf.sprintf "elements @%d (%d bytes)" align size
  | Foreign.Value -> "value"
  | Foreign.Handle -> "handle"
  | Foreign.Function -> "function"
  | Foreign.Converted _ -> "converted"

let thunk (f : Foreign.t) =
  group "thunk"
    (fields
       ([
         ("symbol", Leaf f.Foreign.thunk);
         ("package", Leaf f.Foreign.package);
         ("calls", Leaf f.Foreign.c_function);
         ("params", map_seq (fun c -> Leaf (crossing c)) f.Foreign.params);
         ("result", Leaf (crossing f.Foreign.result));
       ]
       @ if f.Foreign.capability then [ ("reaches", Leaf "a capability") ] else []))

let callback (c : Callback.t) =
  group "callback"
    (fields
       ((if not c.Callback.here then [ ("defined", Leaf "elsewhere") ] else [])
       @ [
         ("symbol", Leaf c.Callback.symbol);
         ]
       @ (if c.Callback.export then [ ("export", Leaf "only") ] else [])
       @ (if c.Callback.entry <> Callback.entry c.Callback.symbol then [ ("entry", Leaf c.Callback.entry) ] else [])
       @ [
         ("takes", map_seq (fun t -> Leaf (Callback.spell t)) c.Callback.takes);
         ("gives", Leaf (Callback.spell c.Callback.gives));
         ]))

let program (p : Program.t) =
  let named (name, ps) =
    group "layout" (fields [ ("type", Leaf name); ("positions", positions ps) ])
  in
  group "program"
    (fields
       ((match p.Program.entry with Some e -> [ ("entry", Leaf e) ] | None -> [])
       @ [
         ("layouts", map_seq named p.Program.layouts);
       ]
       @ (match p.Program.globals with [] -> [] | gs -> [ ("globals", map_seq global gs) ])
       @ (match p.Program.foreign with [] -> [] | fs -> [ ("thunks", map_seq thunk fs) ])
       @ (match p.Program.callbacks with [] -> [] | cs -> [ ("callbacks", map_seq callback cs) ])
       @ (match p.Program.exports with
         | [] -> []
         | es -> [ ("exports", map_seq (fun (s, c) -> Leaf (Printf.sprintf "%s as %s" s c)) es) ])
       @ [ ("funcs", map_seq func p.Program.funcs) ]))
