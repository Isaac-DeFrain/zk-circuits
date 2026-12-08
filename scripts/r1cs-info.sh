#!/usr/bin/env bash
# Print snarkjs info for a compiled circuit's R1CS.
# Usage: r1cs-info.sh [circuit]
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "$@"

r1cs="$OUT_DIR/$CIRCUIT.r1cs"

# check required files exist
if [[ ! -f "$r1cs" ]]; then
  echo "Missing $r1cs (run 'npm run compile' or 'npm run compile-clean' first)" >&2
  exit 1
fi

# print R1CS info
npx snarkjs r1cs info "$r1cs"
