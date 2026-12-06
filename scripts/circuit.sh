#!/usr/bin/env bash
# Run the circuit-specific Groth16 setup (phase 2) and export the verification key.
# Usage: circuit.sh [circuit] (defaults to sum_product)
set -euo pipefail

POWER="${POWER:-12}"

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "$@"

r1cs="$OUT_DIR/$CIRCUIT.r1cs"
ptau="$OUTPUTS_DIR/pot${POWER}_final.ptau"
initial_zkey="$OUT_DIR/${CIRCUIT}_0000.zkey"
final_zkey="$OUT_DIR/${CIRCUIT}_final.zkey"
verification_key="$OUT_DIR/verification_key.json"

# check required files exist
for required in "$r1cs" "$ptau"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (compile the circuit into $OUT_DIR and run 'npm run setup' first)" >&2
    exit 1
  fi
done

# read a count from 'snarkjs r1cs info' output, e.g. r1cs_count "Constraints"
r1cs_count() {
  awk -F': ' -v label="# of $1" '{ gsub(/\033\[[0-9;]*m/, "") } $0 ~ label { print $NF }' <<<"$r1cs_info"
}

# check the ceremony is big enough, using snarkjs's rule:
# floor(log2(constraints + public inputs + outputs)) + 1 <= POWER
r1cs_info="$(npx snarkjs r1cs info "$r1cs")"
signals=$(($(r1cs_count "Constraints") + $(r1cs_count "Public Inputs") + $(r1cs_count "Outputs")))
required_power=0

while (((1 << required_power) <= signals)); do
  required_power=$((required_power + 1))
done

if ((required_power > POWER)); then
  echo "$OUT_DIR needs POWER>=$required_power (run 'POWER=$required_power npm run setup' and 'POWER=$required_power npm run circuit -- $CIRCUIT')" >&2
  exit 1
fi

# groth16 setup
npx snarkjs groth16 setup "$r1cs" "$ptau" "$initial_zkey"

# random contribution
npx snarkjs zkey contribute "$initial_zkey" "$final_zkey" \
  --name="Contributor 1" -e="$(openssl rand -base64 64)" -v

# verify keys
npx snarkjs zkey verify "$r1cs" "$ptau" "$final_zkey"

# export verification key
npx snarkjs zkey export verificationkey "$final_zkey" "$verification_key"
