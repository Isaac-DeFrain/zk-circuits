# zk-circuits

This repo includes:

- [circom](https://github.com/iden3/circom)
  - [sum_product](./circuits/sum_product.circom) - simple circom circuit for generating sum and product
  - [merkle_proof](./circuits/merkle_proof.circom) - circom circuit for verifying a Merkle proof
- [clean](https://github.com/Verified-zkEVM/clean)
  - [sum_product_clean](./lean/ZkCircuits/SumProduct.lean) - the same simple [sum_product](./circuits/sum_product.circom) circuit

Each circuit's artifacts output from the following scripts live in `outputs/$CIRCUIT/`.

Inputs are assumed to live in `inputs/`.

## Powers of tau ceremony

Generate powers of tau (shared by all circuits). See [`setup.sh`](/scripts/setup.sh).

```shell
npm run setup
```

This only needs to be run once for a larger enough power, 12 should do the trick.

## Compile circom circuit

Compile [circom](./circuits/) circuit into its output directory. See [`compile.sh`](/scripts/compile.sh).

```shell
npm run compile -- $CIRCUIT
```

## Circuit-specific setup

Generate the [Groth16](https://alinush.github.io/groth16) proving and verification keys. See [`circuit.sh`](/scripts/circuit.sh).

```shell
npm run circuit -- $CIRCUIT
```

## Generate witness

Generates the witness output. See [`witness.sh`](/scripts/witness.sh).

```shell
npm run witness -- $CIRCUIT
```

## Generate proof

Generate proof and public outputs from the witness. See [`prove.sh`](/scripts/prove.sh).

```shell
npm run prove -- $CIRCUIT
```

## Verify proof

Verify proof and public outputs against the verification key. See [`verify.sh`](/scripts/verify.sh).

```shell
npm run verify -- $CIRCUIT
```

## Compile clean circuit

Compile [clean](./lean/ZkCircuits/) circuit into `outputs/${CIRCUIT}_clean/`. See [`compile-clean.sh`](/scripts/compile-clean.sh).

Requires a clone of [Clean](https://github.com/Verified-zkEVM/clean) at `../clean`. Build it once (fetches the Mathlib cache and builds Clean from source, so the first build is slow):

```shell
cd lean && lake exe cache get && lake build
```

Then compile, and use `${CIRCUIT}_clean` for the remaining steps:

```shell
npm run compile-clean -- $CIRCUIT
```

The witness step needs the input passed explicitly, e.g. `npm run witness -- sum_product_clean inputs/sum_product.json`.

Clean declares every circuit input as public, so `public.json` also contains the inputs (`["7", "12", "3", "4"]` instead of circom's `["7", "12"]`). The inputs are not hidden by the proof.
