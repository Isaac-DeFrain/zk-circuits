module

public import Clean.Circomlib.Poseidon
public import ZkCircuits.Common

/-!
Clean port of circuits/merkle_proof.circom
-/

@[expose] public section

open Clean Backends.Circom Circomlib.Poseidon ZkCircuits.Common

namespace ZkCircuits.MerkleProof

def selectors (input : Vector (Expression F) 2) (s : Expression F)
    : Circuit F (Vector (Expression F) 2) := do
  -- must be boolean
  s * (1 - s) === 0

  -- swap iff s == 1
  let out0 <== (input[1] - input[0]) * s + input[0]
  let out1 <== (input[0] - input[1]) * s + input[1]
  return #[out0, out1].toVector

def main (levels : Nat) (leaf : Expression F)
  (pathElements pathIndices : Vector (Expression F) levels) (root : Expression F)
    : Circuit F Unit := do
  let computedRoot ← Circuit.foldlRangeDynamic levels leaf fun hash i => do
    let swapped ← selectors #[hash, pathElements[i]].toVector pathIndices[i]
    Circomlib.Poseidon.Poseidon2.circuit swapped

  root === computedRoot

def levels : Nat := 3

def inputs : InputSpec :=
  [("leaf", 1), ("pathElements", levels), ("pathIndices", levels), ("root", 1)]

def inputNames : List String := inputs.names

def outputVarIdx : List Nat := [1 + inputNames.length]

def ops : List (Operation F) :=
  (main levels
    (varFromOffset field (inputs.offset 0))           -- leaf
    (varFromOffset (fields levels) (inputs.offset 1)) -- pathElements
    (varFromOffset (fields levels) (inputs.offset 2)) -- pathIndices
    (varFromOffset field (inputs.offset 3))           -- root
  ).operations inputNames.length

def wasm : Except String ByteArray := compileWasm inputNames outputVarIdx ops

def r1cs : Except String ByteArray := compileR1cs inputNames outputVarIdx ops

end ZkCircuits.MerkleProof
