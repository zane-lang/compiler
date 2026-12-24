(* Experimental (docs/experiments/fast-run), on with `ZANE_FAST_RUN=1`: a
   result of reading C, kept in the cache with the files it was made from, so
   a later build that finds each of them unchanged takes the result without
   running the front end. A file is unchanged when its size, modification
   time and inode are. A header added earlier on the search path than one the
   result was made from is not noticed. *)

open Cache.Values

let on = on

let file cache kind key =
  let key = Digest.to_hex (Digest.string (Marshal.to_string (Lazy.force compiler, key) [])) in
  Filename.concat (Filename.concat (Filename.concat cache "foreign") kind) key

(* The kept result of [kind] for [key], or [make ()], kept when it is [Ok]
   with the files [files] lists of it. A result made from a file modified
   since [make] started is not kept, as the file may have changed after it
   was read. *)
let result ?cache ~kind ~key ~files make =
  match cache with
  | Some cache when on () -> (
      let kept = file cache kind key in
      let unchanged = List.for_all (fun s -> stamp s.path = Some s) in
      let read text =
        let stamps : stamp list = Marshal.from_string text 0 in
        if unchanged stamps then Some (Marshal.from_string text (Marshal.total_size (Bytes.unsafe_of_string text) 0))
        else None
      in
      match Option.bind (Cache.read kept) (fun text -> try read text with Failure _ | Invalid_argument _ -> None) with
      | Some value -> Ok value
      | None ->
          let started = Unix.gettimeofday () in
          let made = make () in
          (match made with
          | Error _ -> ()
          | Ok value ->
              let paths = List.sort_uniq compare (files value) in
              let stamps = List.filter_map stamp paths in
              if List.length stamps = List.length paths && List.for_all (fun s -> s.modified < started -. 0.01) stamps then
                Cache.keep_string ~dir:(Filename.dirname kept) ~kept
                  (Marshal.to_string stamps [] ^ Marshal.to_string value []));
          made)
  | _ -> make ()
