#!/usr/bin/env bash
# Compute the witness for a circuit from an input JSON file.
# Usage: witness.sh [circuit] [input.json]
# Defaults to inputs/$CIRCUIT.json; for CIRCUIT_clean, falls back to inputs/CIRCUIT.json.
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "$@"

if [[ -n "${2:-}" ]]; then
  input="$2"
else
  input="inputs/${CIRCUIT}.json"
  # Clean exports use CIRCUIT_clean; reuse the base circuit's input when present
  if [[ ! -f "$input" && "$CIRCUIT" == *_clean ]]; then
    input="inputs/${CIRCUIT%_clean}.json"
  fi
fi
wasm="$OUT_DIR/${CIRCUIT}_js/$CIRCUIT.wasm"
witness="$OUT_DIR/witness.wtns"

# check required files exist
for required in "$input" "$wasm"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (run 'npm run compile' or 'npm run compile-clean' and check the input path)" >&2
    exit 1
  fi
done

# flatten the input arrays for Clean circuits
wtns_input="$input"
flatten_tmp=""
if [[ "$CIRCUIT" == *_clean && ! -f "inputs/${CIRCUIT}.json" ]]; then
  flatten_tmp="$(mktemp)"
  trap 'rm -f "$flatten_tmp"' EXIT
  node src/inputs.js "$input" "$flatten_tmp"
  wtns_input="$flatten_tmp"
fi

# generate witness (works for both circom- and Clean-built wasm)
npx snarkjs wtns calculate "$wasm" "$wtns_input" "$witness"

echo "Wrote $witness"
