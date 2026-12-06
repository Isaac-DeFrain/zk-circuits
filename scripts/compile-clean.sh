#!/usr/bin/env bash
# Export a Clean (Lean) circuit to R1CS and WASM as <circuit>_clean.
# Usage: compile-clean.sh <circuit> (e.g. sum_product -> outputs/sum_product_clean/)
set -euo pipefail

base="${1:-${CIRCUIT:-}}"
if [[ -z "$base" ]]; then
  echo "Usage: compile-clean.sh <circuit>" >&2
  exit 1
fi

# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh" "${base}_clean"

# check required files exist
if [[ ! -f lean/lakefile.lean ]]; then
  echo "Missing lean/lakefile.lean (run from the repo root)" >&2
  exit 1
fi

# compile and export circuit
(cd lean && lake exe clean-export "$base" "../$OUT_DIR" "$CIRCUIT")
