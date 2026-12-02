#!/usr/bin/env bash
# Compute the witness for a circuit from an input JSON file.
# Usage: witness.sh [circuit] [input.json] (defaults to $CIRCUIT and inputs/$CIRCUIT.json)
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "$@"

input="${2:-inputs/${CIRCUIT}.json}"
js_dir="$OUT_DIR/${CIRCUIT}_js"
generator="$js_dir/generate_witness.js"
wasm="$js_dir/$CIRCUIT.wasm"
witness="$OUT_DIR/witness.wtns"

# check required files exist
for required in "$input" "$generator" "$wasm"; do
  if [[ ! -f "$required" ]]; then
    echo "Missing $required (compile the circuit with --wasm into $OUT_DIR and check the input path)" >&2
    exit 1
  fi
done

# generate witness with generate_witness.js
node "$generator" "$wasm" "$input" "$witness"

echo "Wrote $witness"
