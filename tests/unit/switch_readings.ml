(* The `ZANE_*` variables (lib/switches/switches.ml): each is declared once
   with a name of its own, each decodes its value as its default states, a
   test's values take the environment's place only inside [with_values], and
   `zanec --switches` lists every declared variable. *)

let run check =
  let names = List.map (fun v -> v.Switches.name) Switches.all in
  check "every variable is declared once"
    (List.length (List.sort_uniq compare names) = List.length names);
  check "every variable is a `ZANE_*` variable"
    (List.for_all (String.starts_with ~prefix:"ZANE_") names);
  let reading value switch =
    Switches.with_values [ Switches.set switch value ] (fun () -> Switches.get switch)
  in
  check "a switch on by default is on when unset, or set to anything but 0"
    (reading None Switches.loop_pushes
    && reading (Some "") Switches.loop_pushes
    && not (reading (Some "0") Switches.loop_pushes));
  check "a switch off by default is on only when set to 1"
    (reading (Some "1") Switches.frame_scopes
    && (not (reading (Some "yes") Switches.frame_scopes))
    && not (reading None Switches.frame_scopes));
  check "chunk boxes are chosen by 1 or 0, and left to the target otherwise"
    (reading (Some "1") Switches.chunk_boxes = Some true
    && reading (Some "0") Switches.chunk_boxes = Some false
    && reading (Some "2") Switches.chunk_boxes = None);
  check "an interleaving width outside 2 to 128 is the default 32"
    (reading (Some "8") Switches.interleave_ways = 8
    && reading (Some "129") Switches.interleave_ways = 32
    && reading (Some "x") Switches.interleave_ways = 32);
  check "an empty program or directory is none"
    (reading (Some "") Switches.cc = None && reading (Some "cc") Switches.cc = Some "cc");
  check "verbose is on with any value but the empty one"
    (reading (Some "0") Switches.verbose && not (reading (Some "") Switches.verbose));
  let outside = Switches.get Switches.frame_scopes in
  check "a test's value lasts only while its function runs"
    (reading (Some (if outside then "0" else "1")) Switches.frame_scopes <> outside
    && Switches.get Switches.frame_scopes = outside);
  let report = Switches.report () in
  check "the report lists every variable, one line each"
    (List.length report = List.length names
    && List.for_all2 (fun line name -> String.starts_with ~prefix:name line) report names)
