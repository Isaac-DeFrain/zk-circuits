#!/usr/bin/env bash
# Compile a circom circuit to R1CS and WASM in its output directory.
# Usage: compile.sh [circuit]
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "$@"

source_file="circuits/$CIRCUIT.circom"

# check required files exist
if [[ ! -f "$source_file" ]]; then
  echo "Missing $source_file (check the circuit name)" >&2
  exit 1
fi

# compile circuit
circom "$source_file" --r1cs --wasm --sym -l node_modules -o "$OUT_DIR"
