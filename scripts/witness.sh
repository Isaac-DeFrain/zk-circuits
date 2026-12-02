#!/usr/bin/env bash
# Compute the witness for a circuit from an input JSON file.
# Usage: witness.sh [input.json] (defaults to inputs/input.json)
set -euo pipefail

CIRCUIT="${CIRCUIT:-sum_product}"
OUT_DIR="${OUT_DIR:-outputs}"

input="${1:-inputs/input.json}"
js_dir="$OUT_DIR/${CIRCUIT}_js"
generator="$js_dir/generate_witness.js"
wasm="$js_dir/$CIRCUIT.wasm"
witness="$OUT_DIR/witness.wtns"

# check required files exist
for required in "$input" "$generator" "$wasm"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (compile the circuit with --wasm and check the input path)" >&2
    exit 1
  fi
done

# generate witness with generate_witness.js
node "$generator" "$wasm" "$input" "$witness"

echo "Wrote $witness"
