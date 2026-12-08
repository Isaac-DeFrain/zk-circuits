module

public import ZkCircuits.Common

/-!
Clean port of circuits/sum_product.circom
-/

@[expose] public section

open Clean Backends.Circom ZkCircuits.Common

namespace ZkCircuits.SumProduct

def main (a b : Expression F) : Circuit F (Expression F × Expression F) := do
  let sum <== a + b
  let product <== a * b
  return (sum, product)

def inputNames : List String := ["a", "b"]

/-- Inputs `a`, `b` are circuit variables 0 and 1; `sum` and `product` are 2 and 3. -/
def outputVarIdx : List ℕ := [2, 3]

def ops : List (Operation F) :=
  (main (varFromOffset field 0) (varFromOffset field 1)).operations inputNames.length

def wasm : Except String ByteArray := compileWasm inputNames outputVarIdx ops

def r1cs : Except String ByteArray := compileR1cs inputNames outputVarIdx ops

end ZkCircuits.SumProduct
