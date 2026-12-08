module

public import Clean.Backends.Circom.Compile
public import Clean.Backends.Circom.R1CS
public import Clean.Gadgets.Equality
public import Clean.Specs.Poseidon

@[expose] public section

open Clean Backends.Circom

namespace ZkCircuits.Common

/-- BN254 scalar field, matching the bn128 powers of tau ceremony. -/
abbrev F := Specs.Poseidon.F

/-- BN254 needs 4 64-bit limbs. -/
def numWords : Nat := 4

def compileWasm (inputNames : List String) (outputVarIdx : List Nat) (ops : List (Operation F))
    : Except String ByteArray :=
  compileModule Specs.Poseidon.BN254_PRIME inputNames.length inputNames outputVarIdx ops numWords

def compileR1cs (inputNames : List String) (outputVarIdx : List Nat) (ops : List (Operation F))
    : Except String ByteArray :=
  compileR1CSBin Specs.Poseidon.BN254_PRIME inputNames.length inputNames outputVarIdx ops numWords

end ZkCircuits.Common
