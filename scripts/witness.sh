#!/usr/bin/env bash
# Compute the witness for a circuit from an input JSON file.
# Usage: witness.sh [circuit] [input.json] (defaults to $CIRCUIT and inputs/$CIRCUIT.json)
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "$@"

input="${2:-inputs/${CIRCUIT}.json}"
wasm="$OUT_DIR/${CIRCUIT}_js/$CIRCUIT.wasm"
witness="$OUT_DIR/witness.wtns"

# check required files exist
for required in "$input" "$wasm"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (run 'npm run compile' or 'npm run compile-clean' and check the input path)" >&2
    exit 1
  fi
done

# generate witness (works for both circom- and Clean-built wasm)
npx snarkjs wtns calculate "$wasm" "$input" "$witness"

echo "Wrote $witness"
