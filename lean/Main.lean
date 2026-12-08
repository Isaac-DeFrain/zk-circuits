module

import ZkCircuits.MerkleProof
import ZkCircuits.Poly
import ZkCircuits.SumProduct

/-!
Export a Clean circuit to snarkjs artifacts.

Usage: `lake exe clean-export <circuit> <outDir> <stem>`

Writes `<outDir>/<stem>.r1cs` and `<outDir>/<stem>_js/<stem>.wasm`, the same layout circom uses.
-/

public section

open ZkCircuits

/-- Compiled artifacts of a circuit: the witness-generation WASM and the binary R1CS. -/
structure Artifacts where
  wasm : Except String ByteArray
  r1cs : Except String ByteArray

def circuits : List (String × Artifacts) := [
  ("sum_product", ⟨SumProduct.wasm, SumProduct.r1cs⟩),
  ("poly", ⟨Poly.wasm, Poly.r1cs⟩),
  ("merkle_proof", ⟨MerkleProof.wasm, MerkleProof.r1cs⟩),
]

def unwrap (what : String) : Except String ByteArray → IO ByteArray
  | .ok bytes => pure bytes
  | .error e => throw <| IO.userError s!"{what}: {e}"

def writeArtifacts (artifacts : Artifacts) (outDir : System.FilePath) (stem : String) : IO Unit := do
  let jsDir := outDir / s!"{stem}_js"
  IO.FS.createDirAll jsDir
  let r1csPath := outDir / s!"{stem}.r1cs"
  let wasmPath := jsDir / s!"{stem}.wasm"
  IO.FS.writeBinFile r1csPath (← unwrap "compileR1CSBin" artifacts.r1cs)
  IO.FS.writeBinFile wasmPath (← unwrap "compileModule" artifacts.wasm)
  IO.println s!"Wrote {r1csPath} and {wasmPath}"

def main (args : List String) : IO UInt32 := do
  match args with
  | [name, outDir, stem] =>
    match circuits.lookup name with
    | some artifacts =>
      writeArtifacts artifacts outDir stem
      return 0
    | none =>
      IO.eprintln s!"Unknown circuit '{name}' (known: {", ".intercalate (circuits.map (·.1))})"
      return 1
  | _ =>
    IO.eprintln "Usage: clean-export <circuit> <outDir> <stem>"
    return 1
