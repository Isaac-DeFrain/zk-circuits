# zk-sum-product

## Powers of tau ceremony

Generate powers of tau

```shell
npm run setup
```

## Circuit-specific Groth16 setup

Generate the proving and verification keys

```shell
npm run circuit
```

## Generate a witness

Uses `inputs/input.json` by default; pass another input file after `--`

```shell
npm run witness
```

## Generate a proof

Generate `outputs/proof.json` and `outputs/public.json` from the witness

```shell
npm run prove
```

## Verify

Check `outputs/proof.json` and `outputs/public.json` against the verification key

```shell
npm run verify
```
