#!/usr/bin/env bash
# Generate a Groth16 proof and public signals from the witness.
# Usage: prove.sh [circuit]
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "$@"

final_zkey="$OUT_DIR/${CIRCUIT}_final.zkey"
witness="$OUT_DIR/witness.wtns"
proof="$OUT_DIR/proof.json"
public="$OUT_DIR/public.json"

# check required files exist
for required in "$final_zkey" "$witness"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (run 'npm run circuit -- $CIRCUIT' and 'npm run witness -- $CIRCUIT' first)" >&2
    exit 1
  fi
done

# make groth16 proof of witness and public output
npx snarkjs groth16 prove "$final_zkey" "$witness" "$proof" "$public"

echo "Wrote $proof and $public"
