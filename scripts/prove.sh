#!/usr/bin/env bash
# Generate a Groth16 proof and public signals from the witness.
set -euo pipefail

CIRCUIT="${CIRCUIT:-sum_product}"
OUT_DIR="${OUT_DIR:-outputs}"

final_zkey="$OUT_DIR/${CIRCUIT}_final.zkey"
witness="$OUT_DIR/witness.wtns"
proof="$OUT_DIR/proof.json"
public="$OUT_DIR/public.json"

# check required files exist
for required in "$final_zkey" "$witness"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (run 'npm run circuit' and 'npm run witness' first)" >&2
    exit 1
  fi
done

# make groth16 proof of witness and public output
npx snarkjs groth16 prove "$final_zkey" "$witness" "$proof" "$public"

echo "Wrote $proof and $public"
