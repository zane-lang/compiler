(* Exported lambdas (packages.md §8.2, §8.3): the signatures an exported
   lambda may have, and which exported lambdas a build gives C symbols.

   Entry-point rights (§8.4) are given where a body is checked
   ([Constants.package_context]), and the rule that only root-package code
   names an exported lambda where [Name_values] resolves an identifier
   ([check_name]). *)

module Cite = Diagnostic.Cite

open Env
module N = Sst.Nodes
module T = Nodes

(* Only the body of an entry point of the root package names an exported
   lambda, and so calls one, and only when it holds every capability the
   call fills; a library's code names none, its own package's included
   (packages.md §8.4). [package] is the package whose code names the
   declaration [d] at [span], [holds] the capability types that code holds
   when it is the body of a root entry point, and [fills] the capability
   types the exported lambda's capability parameters resolve to. *)
let check_name env ~package:name ~holds ~fills (d : decl) span =
  match (d.kind, holds) with
  | Constant { export = Some _; name = constant; _ }, _ when not (package env name).is_root ->
      error env span
        (Cite.spec "packages.md" [ "8.4" ] @@ Printf.sprintf
           "%s is an exported lambda, an entry point a host calls, and only the root package's entry points call one; %s is a library package"
           (quote constant.N.Name.text) (quote name))
  | Constant { export = Some _; name = constant; _ }, None ->
      error env span
        (Cite.spec "packages.md" [ "8.4" ] @@ Printf.sprintf
           "%s is an exported lambda, an entry point a host calls, and only the body of an entry point of the root package, `main` or an exported lambda, calls one"
           (quote constant.N.Name.text))
  | Constant { export = Some _; name = constant; _ }, Some held -> (
      match List.find_opt (fun c -> not (List.exists (Ty.same c) held)) (fills ()) with
      | Some missing ->
          error env span
            (Cite.spec "packages.md" [ "8.4" ] @@ Printf.sprintf
               "%s fills a capability parameter of type %s, and this entry point has no capability parameter that resolves to it, so the call would give it a capability it lacks"
               (quote constant.N.Name.text) (quote (Ty.to_string missing)))
      | None -> ())
  | _ -> ()

(* An exported lambda, or an export line, that a body declares at [span]:
   both belong at package scope. *)
let in_body env span = function
  | N.Decl.ExportedVar _ ->
      error env span
        (Cite.spec "packages.md" [ "8.2" ] "an exported lambda is a package-scope lambda-variable, never one in a body: a host calls it as a C function")
  | _ -> error env span (Cite.spec "syntax.md" [ "8.3" ] "an export line is written at package scope, beside the imports")

(* A C identifier: a letter or `_`, then letters, digits and `_`. *)
let is_c_identifier s =
  let first c = c = '_' || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') in
  let rest c = first c || (c >= '0' && c <= '9') in
  String.length s > 0 && first s.[0] && String.for_all rest s

(* Whether a value of type [t] reaches a [target], or an `&` to one, through
   its members, cases and elements (concurrency.md §4.7): a C-held object of
   such a type is a second path to an object of [target]. *)
let reaches env ~target (t : Ty.t) =
  (* A function value has no members: it captures nothing. *)
  Types.exists (Type_decls.types env) ~follow:Types.stored (fun t -> Ty.same t target) t

(* What an exported lambda's parameter is, by its type (packages.md §8.2,
   §8.5): what C passes a function value (ffi.md §3.6), a C-held object it
   borrows, written `T`, or one it ends, written `^T`. *)
type param = Crossing | Borrowed | Ended | Refused

let param env (t : Ty.t) =
  match t with
  | Ty.Roaming _ when Foreign_decls.c_held env t -> Ended
  | Ty.Named _ when Foreign_decls.c_held env t -> Borrowed
  | _ when Foreign_decls.function_param env t -> Crossing
  (* Default: any other type, a new one included, cannot cross to C, and the export check reports it. *)
  | _ -> Refused

(* The signature of the exported lambda of type [ty], whose C symbol is
   [symbol]. A host calls it as C calls a function value (ffi.md §3.6), so
   its parameters and result are those a function value passed to C may
   have, or C-held objects (packages.md §8.5): a `^T` result hands C an
   owner, a `T` parameter or subject borrows one, and a `^T` parameter ends
   one. A result whose lists cross as views lives in the subject's
   top-level scope, so only a lambda whose subject is `this T mut` returns
   one. It declares no abort type, since no Zane caller handles its abort,
   and no parameter of a `mut` subject's lambda reaches an object of the
   subject's type, since C may pass the same pointer twice (concurrency.md
   §4.7). *)
let check_lambda env (ty : Ty.t) (symbol : N.Name.t) =
  let at = symbol.N.Name.span in
  (* Where a parameterized package is checked as it is declared, a type that
     holds one of its parameters crosses to C or not by the argument, so
     each instance checks it (packages.md §8.2). *)
  let known t = not (Foreign_decls.left_to_instances env t) in
  if not (is_c_identifier symbol.N.Name.text) then
    error env at
      (Cite.spec "packages.md" [ "8.2" ] @@ Printf.sprintf "%s is not a C identifier, and an exported lambda becomes the C function it names"
         (quote symbol.N.Name.text));
  match ty with
  | Ty.Verb f when f.Ty.abort <> None ->
      error env at
        (Cite.spec "packages.md" [ "8.2" ] "an exported lambda declares no abort type: a host calls it, and no Zane caller handles its abort")
  | Ty.Verb f ->
      (match f.Ty.this_ with
      | Some t when known t && not (Foreign_decls.c_held env t) ->
          error env at
            (Cite.spec "packages.md" [ "8.5" ] @@ Printf.sprintf
               "an exported lambda's subject is a C-held object, a reference struct or variant, and %s is not one"
               (quote (Ty.to_string t)))
      | _ -> ());
      List.iter
        (fun (p : Ty.t) ->
          match param env p with
          | Refused when known p ->
              error env at
                (Cite.specs [ ("packages.md", [ "8.2"; "8.5" ]); ("ffi.md", [ "3.6" ]) ] @@ Printf.sprintf
                   "an exported lambda takes what C passes a function value or a C-held object, and C passes no %s: a scalar, `@primitives$Bool`, a C-compatible value type, a string, a list of C-compatible elements, an array of scalars, a data handle, borrowed or as a roaming owner `^`, or a C-held object, borrowed as `T` or ended as `^T`"
                   (quote (Ty.to_string p)))
          | Refused | Crossing | Borrowed | Ended -> ())
        f.Ty.params;
      let mut_subject = match f.Ty.this_ with Some t when f.Ty.is_mut -> Some (Ty.strip_mode t) | _ -> None in
      let viewed = Foreign_decls.holds_list env (Ty.strip_mode f.Ty.ret) in
      (* Default: only a roaming return type hands an owner to C; any other type, a new one
         included, does not. *)
      let owner = (match f.Ty.ret with Ty.Roaming _ -> true | _ -> false) && Foreign_decls.c_held env f.Ty.ret in
      if viewed && mut_subject = None then
        error env at
          (Cite.spec "packages.md" [ "8.2"; "8.5" ] "an exported lambda returns a value whose lists cross as views only when its subject is `this T mut`, whose top-level scope the value lives in")
      else if not (owner || viewed || Foreign_decls.function_result env f.Ty.ret) && known f.Ty.ret then
        error env at
          (Cite.specs [ ("packages.md", [ "8.2"; "8.5" ]); ("ffi.md", [ "3.6" ]) ] @@ Printf.sprintf
             "an exported lambda gives what a function value gives C, an owner `^T` of a new C-held object, or, with a subject `this T mut`, a value whose lists C reads as views, and C takes no %s: a scalar, `@primitives$Bool`, a C-compatible value type, `@primitives$Unit`, `^T`, a list, or a C-compatible value type that holds one"
             (quote (Ty.to_string f.Ty.ret)));
      Option.iter
        (fun subject ->
          List.iter
            (fun (p : Ty.t) ->
              if param env p <> Refused && reaches env ~target:subject p then
                error env at
                  (Cite.spec "concurrency.md" [ "4.7" ] @@ Printf.sprintf
                     "an exported lambda whose subject is `this %s mut` takes no other parameter through which a %s is reachable, and its parameter of type %s is or holds one: C may pass the same pointer twice"
                     (Ty.to_string subject) (quote (Ty.to_string subject)) (quote (Ty.to_string p))))
            f.Ty.params)
        mut_subject
  | Ty.Error -> ()
  (* Default: any other type, a new one included, is not the type of a lambda, which only a compiler
     bug produces. *)
  | _ -> Diagnostic.bug ~span:at "semantics: an exported declaration is not a lambda"

(* The exported lambdas of the package [name], each with its C symbol and
   where the symbol is written. *)
let declared env name =
  List.filter_map
    (fun (d : decl) ->
      match d.kind with
      | Constant { export = Some symbol; _ } -> Some (d, symbol)
      | _ -> None)
    (package env name).decls

let root env = List.find_opt (fun name -> (package env name).is_root) (Names.package_order (Env.names env))

(* The packages the root's export lines name. *)
let lines env = match root env with Some r -> List.map fst (package env r).export_lines | None -> []

(* Whether the package [name] declares `main`. *)
let declares_main env name =
  List.exists
    (fun (d : decl) ->
      match d.kind with Verb { N.Verb_decl.node = N.Verb_decl.Func { name = n; _ }; _ } -> n.N.Name.text = "main" | _ -> false)
    (package env name).decls

(* The exported lambdas the build gives C symbols: the root's own, then
   those of each package its export lines name (§8.3). Every C name occurs
   once in a build (§8.2). A build without a root exports none. *)
let of_build env : T.Export.t list =
  match root env with
  | None -> []
  | Some root ->
      (* A program package declares `main`, and a plugin package carries
         the export lines; a test package, always named `test`, may do both
         (§8.1, §7.2). *)
      let pkg = package env root in
      (match pkg.export_lines with
      | (_, at) :: _ when pkg.declared <> "test" && declares_main env root ->
          error env at
            (Cite.spec "packages.md" [ "8.1" ] @@ Printf.sprintf
               "%s declares `main`, so it is a program package, and a program package carries no export lines; a plugin package, which declares no `main`, or a test package does"
               (quote pkg.declared))
      | _ -> ());
      let exported = List.concat_map (fun name -> List.map (fun e -> (name, e)) (declared env name))
          (root :: List.map fst (package env root).export_lines)
      in
      let seen = Hashtbl.create 16 in
      List.iter
        (fun (_, ((_ : decl), (symbol : N.Name.t))) ->
          match Hashtbl.find_opt seen symbol.N.Name.text with
          | Some earlier ->
              error env symbol.N.Name.span
                (Cite.spec "packages.md" [ "8.2" ] @@ Printf.sprintf "this build already exports a C function %s, at %s; each C name occurs once in a build"
                   (quote symbol.N.Name.text) (where earlier))
          | None -> Hashtbl.replace seen symbol.N.Name.text symbol.N.Name.span)
        exported;
      List.map
        (fun (package, ((d : decl), (symbol : N.Name.t))) -> { T.Export.decl = d.id; package; symbol = symbol.N.Name.text })
        exported
