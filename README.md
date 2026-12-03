# zk-circuits

This repo includes:

- [merkle_proof](./circuits/merkle_proof.circom) - circom circuit for verifying a Merkle proof
- [sum_product](./circuits/sum_product.circom) - simple circom circuit for generating sum and product

Each circuit's artifacts output from the following scripts live in `outputs/$CIRCUIT/`.

Inputs are assumed to live in `inputs/`.

## Powers of tau ceremony

Generate powers of tau (shared by all circuits). See [`setup.sh`](/scripts/setup.sh).

```shell
npm run setup
```

## Compile circuit

Compile into the circuit's output directory. See [`compile.sh`](/scripts/compile.sh).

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
