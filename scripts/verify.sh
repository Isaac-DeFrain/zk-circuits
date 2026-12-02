#!/usr/bin/env bash
# Verify a Groth16 proof against the verification key and public signals.
set -euo pipefail

OUT_DIR="${OUT_DIR:-outputs}"

verification_key="$OUT_DIR/verification_key.json"
proof="$OUT_DIR/proof.json"
public="$OUT_DIR/public.json"

# check required files exist
for required in "$verification_key" "$proof" "$public"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (run 'npm run circuit' and 'npm run prove' first)" >&2
    exit 1
  fi
done

# verify groth16 proof
npx snarkjs groth16 verify "$verification_key" "$public" "$proof"
