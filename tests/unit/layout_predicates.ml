(* The predicates over the CGT's layout type (Cgt.Nodes.Ty): what each leaf
   layout counts as, and that every predicate looks through structs, sums,
   arrays and packed nodes. [holds_address] counts every layout that names
   memory, and [holds_pointer] only those that can name a slot, so a
   list's handle and a box differ between them. *)

module Ty = Cgt.Nodes.Ty

let leaves =
  [
    (Ty.Void, `Scalar);
    (Ty.I1, `Scalar);
    (Ty.I8, `Scalar);
    (Ty.I32, `Scalar);
    (Ty.I64, `Scalar);
    (Ty.F32, `Scalar);
    (Ty.F64, `Scalar);
    (Ty.Handle, `Handle);
    (Ty.Handle16, `Handle);
    (Ty.Ptr, `Pointer);
    (Ty.Ref, `Pointer);
    (Ty.Box32, `Box);
  ]

(* Each way a layout holds another. *)
let wrappers = [ (fun t -> Ty.Struct [ Ty.I64; t ]); (fun t -> Ty.Sum [ Ty.I8; t ]); (fun t -> Ty.Array (t, 3)); (fun t -> Ty.Packed (Ty.Struct [ t ])) ]

let run check =
  List.iter
    (fun (t, kind) ->
      let name = Ty.to_string t in
      List.iter
        (fun wrap ->
          List.iter
            (fun t ->
              check (name ^ ": holds_address") (Ty.holds_address t = (kind <> `Scalar));
              check (name ^ ": holds_pointer") (Ty.holds_pointer t = (kind = `Pointer));
              check (name ^ ": holds_handle") (Ty.holds_handle t = (kind = `Handle)))
            [ t; wrap t ])
        wrappers)
    leaves;
  (* Only scalars, directly or through structs, are taken apart into one word
     each. *)
  check "scalars: a struct of scalars" (Ty.scalars (Ty.Struct [ Ty.I64; Ty.Packed (Ty.Struct [ Ty.F32; Ty.I8 ]) ]));
  check "scalars: not a sum" (not (Ty.scalars (Ty.Sum [ Ty.I64 ])));
  check "scalars: not an array" (not (Ty.scalars (Ty.Array (Ty.I64, 2))));
  check "scalars: not a pointer" (not (Ty.scalars (Ty.Struct [ Ty.I64; Ty.Ptr ])));
  check "count_scalars: one word each, none for Void"
    (Ty.count_scalars (Ty.Struct [ Ty.I64; Ty.Void; Ty.Packed (Ty.Struct [ Ty.F32; Ty.I8 ]) ]) = 3)
