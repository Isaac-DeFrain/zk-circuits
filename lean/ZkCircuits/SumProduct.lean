module

public import Clean.Backends.Circom.Compile
public import Clean.Backends.Circom.R1CS
public import Clean.Gadgets.Equality
public import Clean.Specs.Poseidon

/-!
Clean port of circuits/sum_product.circom
-/

@[expose] public section

open Clean Backends.Circom

namespace ZkCircuits.SumProduct

/-- BN254 scalar field, matching the bn128 powers of tau ceremony. -/
abbrev F := Specs.Poseidon.F

def main (a b : Expression F) : Circuit F (Expression F × Expression F) := do
  let sum <== a + b
  let product <== a * b
  return (sum, product)

def inputNames : List String := ["a", "b"]

/-- Inputs `a`, `b` are circuit variables 0 and 1; `sum` and `product` are 2 and 3. -/
def outputVarIdx : List ℕ := [2, 3]

def ops : List (Operation F) :=
  (main (varFromOffset field 0) (varFromOffset field 1)).operations inputNames.length

/-- BN254 needs 4 64-bit limbs. -/
def numWords : ℕ := 4

def wasm : Except String ByteArray :=
  compileModule Specs.Poseidon.BN254_PRIME inputNames.length inputNames outputVarIdx ops numWords

def r1cs : Except String ByteArray :=
  compileR1CSBin Specs.Poseidon.BN254_PRIME inputNames.length inputNames outputVarIdx ops numWords

end ZkCircuits.SumProduct
