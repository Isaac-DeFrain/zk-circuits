module

public import Clean.Backends.Circom.Compile
public import Clean.Backends.Circom.R1CS
public import Clean.Gadgets.Equality
public import Clean.Specs.Poseidon

@[expose] public section

open Clean Backends.Circom

namespace ZkCircuits.Common

/-- Flattens an array of values into separate input names. Used with `src/inputs.js`. -/
def flattenArray (arrayName: String) (n : Nat) :=
  List.range n |>.map (s!"{arrayName}[{·}]")

/-- Circuit inputs in signal order: (name, size); size 1 is a scalar. -/
abbrev InputSpec := List (String × Nat)

/-- Flat input names, `name[i]` for arrays, matching the flattened input JSON. -/
def InputSpec.names (spec : InputSpec) : List String :=
  spec.flatMap fun (name, size) =>
    if size == 1 then [name] else flattenArray name size

/-- Variable offset of the `k`-th input: the sum of the sizes before it. -/
def InputSpec.offset (spec : InputSpec) (k : Nat) : Nat :=
  spec.take k |>.map (·.2) |>.sum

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
