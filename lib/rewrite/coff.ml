(* A COFF object with its symbols renamed, in either header form: the
   standard header, or the "big object" header an object with very many
   sections uses. A symbol keeps a name of up to 8 bytes in its own record, and a
   longer name as an offset into the string table, which directly follows the
   symbol table and is the last part of the file. A stamped name is always
   longer than 8 bytes, so each renamed symbol gets an offset, and the new
   names grow the string table at the file's end. Nothing else moves, since
   relocations name a symbol by its index. *)

open Field

(* x86, x86-64, ARM Thumb-2, and ARM64. *)
let machines = [ 0x14c; 0x8664; 0x1c4; 0xaa64 ]

(* The class identifier a big-object header carries. *)
let bigobj_class = "\xc7\xa1\xba\xd1\xee\xba\xa9\x4b\xaf\x20\xfa\xf6\x6a\xa4\xdc\xb8"

type header = {
  symbols : int;  (** the offset of the symbol table *)
  count : int;  (** how many records it has *)
  record : int;  (** the size of each *)
  sections : int;  (** how many sections *)
  table : int;  (** the offset of their headers *)
  big : bool;
}

let header s =
  let n = String.length s in
  let u16 o = String.get_uint16_le s o in
  let u32 o = Int32.to_int (String.get_int32_le s o) land 0xFFFF_FFFF in
  if n >= 56 && u16 0 = 0 && u16 2 = 0xffff then
    if u16 4 >= 2 && List.mem (u16 6) machines && String.sub s 12 16 = bigobj_class then
      Some { symbols = u32 48; count = u32 52; record = 20; sections = u32 44; table = 56; big = true }
    else None
  else if n >= 20 && List.mem (u16 0) machines && u16 16 = 0 then
    Some { symbols = u32 8; count = u32 12; record = 18; sections = u16 2; table = 20; big = false }
  else None

let is s = header s <> None

(* The offset and the size of the string table that follows [b]'s symbols. *)
let string_table b h =
  if h.count > Bytes.length b / h.record then malformed "the symbol table runs past the end of the file";
  within b ~offset:h.symbols ~size:(h.count * h.record) "the symbol table";
  let strings = h.symbols + (h.count * h.record) in
  let size = u32 ~little:true b strings in
  if size < 4 then malformed "the string table is too small";
  within b ~offset:strings ~size "the string table";
  if strings + size <> Bytes.length b then malformed "something follows the string table";
  (strings, size)

(* The name the 8 bytes at [at] hold, ended by a NUL when it is shorter. *)
let short_name b at =
  let field = Bytes.sub_string b at 8 in
  match String.index_opt field '\000' with Some n -> String.sub field 0 n | None -> field

(* [f] of each symbol's name and the offset of its record. The auxiliary
   records that follow each symbol are skipped. *)
let symbols b h ~strings ~size f =
  let little = true in
  let rec walk i =
    if i < h.count then begin
      let entry = h.symbols + (i * h.record) in
      let name =
        if u32 ~little b entry = 0 then begin
          let offset = u32 ~little b (entry + 4) in
          if offset < 4 then malformed "a symbol's name lies outside its string table";
          cstring b ~table:strings ~size ~at:offset "a symbol's name"
        end
        else short_name b entry
      in
      f name entry;
      walk (i + 1 + u8 b (entry + h.record - 1))
    end
  in
  walk 0

let rewrite ~rename input =
  let h = match header input with Some h -> h | None -> malformed "the file is not COFF" in
  let little = true in
  let b = Bytes.of_string input in
  if h.symbols = 0 then (input, 0)
  else begin
    let strings, size = string_table b h in
    let added = Appended.create size in
    let renamed = ref [] in
    symbols b h ~strings ~size (fun name entry ->
        match rename name with
        | None -> ()
        | Some fresh -> renamed := (entry, Appended.add added fresh) :: !renamed);
    if Appended.is_empty added then (input, 0)
    else begin
      List.iter
        (fun (entry, at) ->
          set_u32 ~little b entry 0;
          set_u32 ~little b (entry + 4) at)
        !renamed;
      set_u32 ~little b strings added.size;
      (Bytes.to_string b ^ Buffer.contents added.text, List.length !renamed)
    end
  end

(* The size of a section's header. *)
let section_header = 40

(* A section that holds the linker's directives: information, left out of
   the image, aligned to a byte. *)
let directives_section = ".drectve"
let directives_flags = 0x0010_0A00

(* [input] with an `/EXPORT:` directive for each symbol it defines that
   [exported] accepts, marked as data unless its section holds code. A
   thread-local variable gets none, since `GetProcAddress` gives one
   address for every thread. The directives join the object's own, in the
   one section lld reads them from. They are written after the section
   headers, a new one among them when the object had no directives, and
   everything after moves on by their size. *)
let export ~exported input =
  let h = match header input with Some h -> h | None -> malformed "the file is not COFF" in
  let little = true in
  let b = Bytes.of_string input in
  let headers = h.sections * section_header in
  within b ~offset:h.table ~size:headers "the section table";
  let section n = h.table + ((n - 1) * section_header) in
  let strings, size = if h.symbols = 0 then (0, 0) else string_table b h in
  (* A section's long name is `/` and its offset in the string table. *)
  let section_name n =
    let name = short_name b (section n) in
    if String.length name > 1 && name.[0] = '/' && h.symbols <> 0 then
      match int_of_string_opt (String.sub name 1 (String.length name - 1)) with
      | Some at -> cstring b ~table:strings ~size ~at "a section's name"
      | None -> name
    else name
  in
  (* The section a symbol's record at [entry] places it in: 0 for none, and
     negative for an absolute or debugging symbol. A weak definition is in
     none itself, and names the symbol that is in one. *)
  let number entry =
    if h.big then Int32.to_int (Bytes.get_int32_le b (entry + 12)) else Bytes.get_int16_le b (entry + 12)
  in
  let storage entry = u8 b (entry + h.record - 2) in
  let external_ = 2 and weak = 105 in
  let named = ref [] in
  let define name n =
    let what = section_name n in
    if not (what = ".tls" || String.starts_with ~prefix:".tls$" what) then
      named := (name, u32 ~little b (section n + 36) land 0x20 <> 0) :: !named
  in
  let place name entry =
    let n = number entry in
    if n > h.sections then malformed "a symbol is in a section past the last"
    else if n > 0 then define name n
    (* A common symbol, a C variable without an initial value, holds its size. *)
    else if n = 0 && storage entry = external_ && u32 ~little b (entry + 8) > 0 then named := (name, false) :: !named
    else if n = 0 && storage entry = weak && u8 b (entry + h.record - 1) > 0 then begin
      let default = u32 ~little b (entry + h.record) in
      if default >= h.count then malformed "a weak symbol names a symbol past the last";
      let n = number (h.symbols + (default * h.record)) in
      if n > 0 && n <= h.sections then define name n
    end
  in
  if h.symbols <> 0 then
    symbols b h ~strings ~size (fun name entry ->
        if List.mem (storage entry) [ external_; weak ] && exported name then place name entry);
  if !named = [] then input
  else begin
    let own = List.find_opt (fun n -> short_name b (section n) = directives_section) (List.init h.sections succ) in
    let before =
      match own with
      | None -> ""
      | Some n ->
          let offset = u32 ~little b (section n + 20) and size = u32 ~little b (section n + 16) in
          within b ~offset ~size "the linker's directives";
          Bytes.sub_string b offset size
    in
    let directive (name, code) = Printf.sprintf " /EXPORT:\"%s\"%s" name (if code then "" else ",DATA") in
    let text = before ^ String.concat "" (List.rev_map directive !named) in
    (* What follows keeps its alignment, to 16 bytes at most. *)
    let added = if own = None then section_header else 0 in
    let moved = (added + String.length text + 15) / 16 * 16 in
    let stop = h.table + headers in
    (* The sections' contents, relocations and line numbers, and the symbols. *)
    let move at = match u32 ~little b at with 0 -> () | offset -> set_u32 ~little b at (offset + moved) in
    for n = 1 to h.sections do
      List.iter (fun field -> move (section n + field)) [ 20; 24; 28 ]
    done;
    move (if h.big then 48 else 8);
    let place at =
      set_u32 ~little b at (String.length text);
      set_u32 ~little b (at + 4) (stop + added)
    in
    let fresh =
      match own with
      | Some n ->
          place (section n + 16);
          ""
      | None ->
          if (not h.big) && h.sections >= 0xfeff then malformed "the object has no room for another section";
          if h.big then set_u32 ~little b 44 (h.sections + 1) else Bytes.set_uint16_le b 2 (h.sections + 1);
          let header = Bytes.make section_header '\000' in
          Bytes.blit_string directives_section 0 header 0 8;
          set_u32 ~little header 16 (String.length text);
          set_u32 ~little header 20 (stop + added);
          set_u32 ~little header 36 directives_flags;
          Bytes.to_string header
    in
    let padding = String.make (moved - added - String.length text) '\000' in
    String.concat "" [ Bytes.sub_string b 0 stop; fresh; text; padding; Bytes.sub_string b stop (Bytes.length b - stop) ]
  end
