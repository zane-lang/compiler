import Ambiguity.Quotient

/-!
# Bracket tokens and plain grammars

These functions compute the grammars of the pipeline. The facts the proof
needs about them are established by verified checks or by their own lemmas.
-/

namespace Ambiguity

/-! ## Bracket tokens -/

def bracketPairs : List (Tok × Tok) :=
  [("LPAREN", "RPAREN"), ("LBRACKET", "RBRACKET"), ("LCURLY", "RCURLY")]

def closerOf (o : Tok) : Option Tok := bracketPairs.lookup o
def isOpen (a : Tok) : Bool := (closerOf a).isSome
def isClose (a : Tok) : Bool := bracketPairs.any (·.2 == a)

/-! ## Plain grammars -/

/-- A plain grammar: rules are right-hand sides only. -/
structure PGrammar where
  rules : Array (List (List Sym))
  start : Nat
  deriving Inhabited

namespace PGrammar
def rulesOf (G : PGrammar) (x : Nat) : List (List Sym) := G.rules.getD x []
end PGrammar

/-- Quotient of a plain grammar by rule signatures (as for guarded grammars). -/
def pquotient (G : PGrammar) : PGrammar × Array Nat :=
  let (Q, h) := quotient { rules := G.rules.map fun rs => rs.map fun r => { rhs := r, guard := [] },
                           start := G.start } (fun _ => 0)
  ({ rules := Q.rules.map fun rs => rs.map (·.rhs), start := Q.start }, h)

end Ambiguity
