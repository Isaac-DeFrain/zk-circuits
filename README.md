# zk-circuits

Each circuit's artifacts live in `outputs/<circuit>/`.

Inputs are assumed to live in `inputs/`.

## Powers of tau ceremony

Generate powers of tau (shared by all circuits). See [`setup.sh`](/scripts/setup.sh).

```shell
npm run setup
```

## Compile a circuit

Compile into the circuit's output directory. See [`compile.sh`](/scripts/compile.sh).

```shell
npm run compile -- $CIRCUIT
```

## Circuit-specific setup

Generate the [Groth16](https://alinush.github.io/groth16) proving and verification keys. See [`circuit.sh`](/scripts/circuit.sh).

```shell
npm run circuit -- $CIRCUIT
```

## Generate a witness

Generates the witness to `outputs/<circuit>/witness.wtns`. See [`witness.sh`](/scripts/witness.sh).

```shell
npm run witness -- $CIRCUIT
```

## Generate a proof

Generate proof and public outputs from the witness. See [`prove.sh`](/scripts/prove.sh).

```shell
npm run prove -- $CIRCUIT
```

## Verify

Check proof and public outputs against the verification key. See [`verify.sh`](/scripts/verify.sh).

```shell
npm run verify -- $CIRCUIT
```
