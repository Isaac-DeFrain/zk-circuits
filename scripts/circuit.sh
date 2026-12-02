#!/usr/bin/env bash
# Run the circuit-specific Groth16 setup (phase 2) and export the verification key.
set -euo pipefail

CIRCUIT="${CIRCUIT:-sum_product}"
POWER="${POWER:-10}"
OUT_DIR="${OUT_DIR:-outputs}"

r1cs="$OUT_DIR/$CIRCUIT.r1cs"
ptau="$OUT_DIR/pot${POWER}_final.ptau"
initial_zkey="$OUT_DIR/${CIRCUIT}_0000.zkey"
final_zkey="$OUT_DIR/${CIRCUIT}_final.zkey"
verification_key="$OUT_DIR/verification_key.json"

# check required files exist
for required in "$r1cs" "$ptau"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (compile the circuit and run 'npm run setup' first)" >&2
    exit 1
  fi
done

# groth16 setup
npx snarkjs groth16 setup "$r1cs" "$ptau" "$initial_zkey"

# random contributions
npx snarkjs zkey contribute "$initial_zkey" "$final_zkey" \
  --name="Contributor 1" -e="$(openssl rand -base64 64)" -v

# verify keys
npx snarkjs zkey verify "$r1cs" "$ptau" "$final_zkey"

# export verification key
npx snarkjs zkey export verificationkey "$final_zkey" "$verification_key"
