# zk-circuits

This repo includes:

- [circom](https://github.com/iden3/circom)
  - [sum_product](./circuits/sum_product.circom) - simple circuit for generating sum and product
  - [poly](./circuits/poly.circom) - simple circuit for computing $x^3 + x + 5$
  - [merkle_proof](./circuits/merkle_proof.circom) - circuit for verifying a Merkle proof
- [clean](https://github.com/Verified-zkEVM/clean)
  - [sum_product_clean](./lean/ZkCircuits/SumProduct.lean) - the same simple [sum_product](./circuits/sum_product.circom) circuit
  - [poly_clean](./lean/ZkCircuits/Poly.lean) - the same simple [poly](./circuits/poly.circom) circuit
  - [merkle_proof_clean](./lean/ZkCircuits/MerkleProof.lean) - the same [merkle_proof](./circuits/merkle_proof.circom) circuit

Each circuit's artifacts output from the following scripts live in `outputs/<circuit>/`.

Inputs are assumed to live in `inputs/`.

## Typical workflow

After you have run the [powers of tau setup](#powers-of-tau-ceremony), a typical workflow is as follows:

- circom circuit

  ```shell
  # circuit: /circuits/circuit.circom
  # inputs:  /inputs/circuit.json

  npm run compile -- circuit  # generates r1cs
  npm run circuit -- circuit  # generates keys
  npm run witness -- circuit  # generates witness
  npm run prove   -- circuit  # generates proof
  npm run verify  -- circuit  # verifies proof
  ```

- clean circuit

  ```shell
  # circuit: /lean/ZkCircuits/Circuit.lean
  # inputs:  /inputs/circuit.json

  npm run compile-clean -- circuit  # generates r1cs
  npm run circuit -- circuit_clean  # generates keys
  npm run witness -- circuit_clean  # generates witness
  npm run prove   -- circuit_clean  # generates proof
  npm run verify  -- circuit_clean  # verifies proof
  ```

Or run all steps at once (`circuit_clean` compiles the Clean circuit). See [`complete.sh`](/scripts/complete.sh).

```shell
npm run complete -- circuit
npm run complete -- circuit_clean
```

## Powers of tau ceremony

Generate powers of tau (shared by all circuits). See [`setup.sh`](/scripts/setup.sh).

```shell
npm run setup
```

This only needs to be run once for a large enough power, 12 should do the trick.

## Compile circom circuit

Compile [circom](./circuits/) circuit into its output directory. See [`compile.sh`](/scripts/compile.sh).

```shell
npm run compile -- <circuit>
```

## Circuit-specific setup

Generate the [Groth16](https://alinush.github.io/groth16) proving and verification keys. See [`circuit.sh`](/scripts/circuit.sh).

```shell
npm run circuit -- <circuit>
```

## Generate witness

Generates the witness output. See [`witness.sh`](/scripts/witness.sh).

```shell
npm run witness -- <circuit>
```

## Generate proof

Generate proof and public outputs from the witness. See [`prove.sh`](/scripts/prove.sh).

```shell
npm run prove -- <circuit>
```

## Verify proof

Verify proof and public outputs against the verification key. See [`verify.sh`](/scripts/verify.sh).

```shell
npm run verify -- <circuit>
```

## Compile clean circuit

Compile [clean](./lean/ZkCircuits/) circuit into `outputs/<circuit>_clean/`. See [`compile-clean.sh`](/scripts/compile-clean.sh).

Requires a clone of [Clean](https://github.com/Verified-zkEVM/clean) at `../clean`. Build it once (fetches the Mathlib cache and builds Clean from source, so the first build is slow):

```shell
cd lean && lake exe cache get && lake build
```

Then compile, and use `<circuit>_clean` for the remaining steps:

```shell
npm run compile-clean -- <circuit>
```

`npm run witness -- sum_product_clean` reuses `inputs/sum_product.json` when `inputs/sum_product_clean.json` is absent. For `_clean` circuits without `inputs/<circuit>_clean.json`, array fields in the base input JSON are flattened automatically for witness generation (e.g. `pathElements` → `pathElements[0]`, ...).

Clean declares every circuit input as public, so `public.json` also contains the inputs (`["7", "12", "3", "4"]` instead of circom's `["7", "12"]`). The inputs are not hidden by the proof.

See [lakefile](/lean/lakefile.lean) for naming conventions.

## R1CS info

Print snarkjs info for a compiled circuit's R1CS. See [`r1cs-info.sh`](/scripts/r1cs-info.sh).

```shell
npm run r1cs-info -- <circuit>
```
