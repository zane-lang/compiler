(* The macOS SDK's text stubs (`.tbd`), read by an LLD whose LLVM does not
   know every architecture they list. The macOS 27.2 SDK's list `arm64e.x1`,
   which LLVM 21 does not know, and LLD rejects each such stub whole (#419).
   [link] gives LLD those stubs with `arm64e.x1` written as `arm64_32`.
   LLVM 23 knows `arm64e.x1`, so this module can go once the compiler links
   an LLVM that new. *)

(* [text], a stub's, with each target of a variant of `arm64e`, such as
   `arm64e.x1-macos`, written as `arm64_32`'s, `arm64_32-macos`. LLD gives a
   program for `arm64` the symbols of `arm64e` too, so a variant written as
   `arm64e` would let the program link with a symbol its processor's library
   lacks. `arm64_32` is another processor type to LLD, and the compiler
   refuses it as a target for its 4-byte pointers. Only the values of
   `targets` and `target` change, so a symbol keeps its name whatever that
   is. *)
let without_variants text =
  let base = "arm64e" in
  let n = String.length text and width = String.length base in
  let in_word = function 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' | '.' | '-' | '$' -> true | _ -> false in
  let rec variant_end i =
    if i < n && (match text.[i] with 'a' .. 'z' | '0' .. '9' -> true | _ -> false) then variant_end (i + 1) else i
  in
  (* Whether `targets` or `target` is the key before [i]. *)
  let in_targets i =
    match String.rindex_from_opt text i ':' with
    | None -> false
    (* A key's colon ends its word; a quoted symbol's may not. *)
    | Some colon when text.[colon + 1] <> ' ' && text.[colon + 1] <> '\n' -> false
    | Some colon ->
        let start = max 0 (colon - String.length "targets") in
        let key = String.sub text start (colon - start) in
        String.ends_with ~suffix:"targets" key || String.ends_with ~suffix:"target" key
  in
  (* Where the `-` after the variant that starts at [i] is, if one does. *)
  let variant_at i =
    if (i > 0 && in_word text.[i - 1]) || i + width >= n || text.[i + width] <> '.' || String.sub text i width <> base
    then None
    else
      let stop = variant_end (i + width + 1) in
      if stop > i + width + 1 && stop < n && text.[stop] = '-' && in_targets i then Some stop else None
  in
  let out = Buffer.create n in
  let rec copy i =
    match String.index_from_opt text i 'a' with
    | None -> Buffer.add_substring out text i (n - i)
    | Some a -> (
        Buffer.add_substring out text i (a - i);
        match variant_at a with
        | Some stop ->
            Buffer.add_string out "arm64_32";
            copy stop
        | None ->
            Buffer.add_char out 'a';
            copy (a + 1))
  in
  copy 0;
  Buffer.contents out

(* The stubs [text], what `ld64.lld` wrote, reports it could not read. *)
let rejected text =
  let before = "ld64.lld: error: could not load TAPI file at " and after = ": malformed file" in
  List.filter_map
    (fun line ->
      let line = String.trim line in
      if String.starts_with ~prefix:before line && String.ends_with ~suffix:after line then
        let start = String.length before in
        Some (String.sub line start (String.length line - start - String.length after))
      else None)
    (String.split_on_char '\n' text)

(* The stub at [path] as LLD can read it, or [None] when it lists no variant
   this module rewrites. *)
let readable path =
  match In_channel.with_open_bin path In_channel.input_all with
  | exception Sys_error _ -> None
  | text ->
      let rewritten = without_variants text in
      if rewritten = text then None else Some (path, rewritten)

(* [command] run by [run], which is LLD given paths, each with the text
   that LLD reads in place of the file on disk. When LLD rejects
   stubs that [readable] can rewrite, it runs again with those rewritten.
   LLD finds the stubs a stub re-exports only once it has read that stub, so
   this repeats until LLD rejects none that is not rewritten already. A run
   after the first reports every error, not LLD's first 20, so that one
   run finds all the stubs it reaches. [usable] is whether LLD can run again
   in this process, which it cannot after a crash. *)
let link ~usable run command =
  let rec attempt command replaced =
    match run command replaced with
    | Ok _ as linked -> linked
    | Error _ as failed when not (usable ()) -> failed
    | Error text as failed -> (
        let fresh = List.filter (fun path -> not (List.mem_assoc path replaced)) (List.sort_uniq compare (rejected text)) in
        match (List.filter_map readable fresh, command) with
        | [], _ | _, [] -> failed
        | stubs, linker :: args ->
            let command = if replaced = [] then linker :: "--error-limit=0" :: args else command in
            attempt command (stubs @ replaced))
  in
  attempt command []
