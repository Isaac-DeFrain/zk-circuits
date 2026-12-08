module

public import ZkCircuits.Common

/-!
Clean port of circuits/poly.circom
-/

@[expose] public section

open Clean Backends.Circom ZkCircuits.Common

namespace ZkCircuits.Poly

def main (x : Expression F) : Circuit F (Expression F) := do
  let y <== x * x
  let z <== y * x
  let out <== z + x + 5
  return out

def inputNames : List String := ["x"]

/-- Input `x` is circuit variable 0; `out` is 1. -/
def outputVarIdx : List Nat := [1]

def ops : List (Operation F) :=
  (main <| varFromOffset field 0).operations inputNames.length

def wasm : Except String ByteArray := compileWasm inputNames outputVarIdx ops

def r1cs : Except String ByteArray := compileR1cs inputNames outputVarIdx ops

end ZkCircuits.Poly
