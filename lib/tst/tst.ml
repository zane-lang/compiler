module Assembly = Assembly
module Ty = Ty
module Fresh = Fresh
module Handle = Handle
module Types = Types
module Signature = Signature
module Nodes = Nodes
module Call = Call
module Decimal = Decimal
module Exits = Exits
module Bindings = Bindings
module States = States
module Traverse = Traverse
module Bodies = Bodies
module Entries = Entries
module Intrinsic = Intrinsic
module Intrinsics = Intrinsics
module Intrinsic_docs = Intrinsic_docs
module Semantics = Semantics
module Uses = Uses
module Index = Index
module Messages = Messages
module Provenance = Provenance

let check ?interfaces ?record ?placeholder ?ahead packages =
  Semantics.check ?interfaces ?record ?placeholder ?ahead packages
let to_node = To_tree_graph.to_node

let to_span_text packages program =
  To_span_text.render ~source:(Semantics.source packages) program
