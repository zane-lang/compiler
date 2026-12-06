(* The HTML page: the template in page/index.html with its stylesheet, its
   script and the graph filled in. Page_assets holds the three files, which
   the dune rule beside this module embeds, so the tool writes the page from
   anywhere and the page needs nothing but itself to open. *)

(* Replaces each marker in [template] once, in the order the markers appear
   there. The text put in is never searched again, so a marker that happens
   to occur in the graph's data stays as it is. *)
let fill template replacements =
  let find marker from =
    let n = String.length marker in
    let rec at i =
      if i + n > String.length template then failwith ("page template has no " ^ marker)
      else if String.sub template i n = marker then i
      else at (i + 1)
    in
    at from
  in
  let buffer = Buffer.create (String.length template) in
  let rest =
    List.fold_left
      (fun from (marker, value) ->
        let i = find marker from in
        Buffer.add_string buffer (String.sub template from (i - from));
        Buffer.add_string buffer value;
        i + String.length marker)
      0 replacements
  in
  Buffer.add_string buffer (String.sub template rest (String.length template - rest));
  Buffer.contents buffer

let source ~repo_url ~rev =
  let buffer = Buffer.create 128 in
  Buffer.add_string buffer "{\"repo\":";
  Graph.json_string buffer repo_url;
  Buffer.add_string buffer ",\"rev\":";
  Graph.json_string buffer rev;
  Buffer.add_char buffer '}';
  Buffer.contents buffer

let html ~data ~repo_url ~rev =
  fill Page_assets.template
    [
      ("/*STYLE*/", Page_assets.style);
      ("/*DATA*/", data);
      ("/*SOURCE*/", source ~repo_url ~rev);
      ("/*SCRIPT*/", Page_assets.script);
    ]
