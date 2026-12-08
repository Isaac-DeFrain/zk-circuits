#!/usr/bin/env bash
# Run the full flow for a circuit: compile, circuit, witness, prove, verify.
# Usage: complete.sh <circuit> [input.json]
# A <circuit>_clean name compiles the Clean circuit <circuit> instead of circom.
set -euo pipefail

circuit="${1:-${CIRCUIT:-}}"
if [[ -z "$circuit" ]]; then
  echo "Usage: complete.sh <circuit> [input.json]" >&2
  exit 1
fi

scripts_dir="$(dirname "$0")"

# echo a step, then run it
run() {
  echo "==> $*"
  bash "$scripts_dir/$1" "${@:2}"
}

if [[ "$circuit" == *_clean ]]; then
  run compile-clean.sh "${circuit%_clean}"
else
  run compile.sh "$circuit"
fi
run circuit.sh "$circuit"
run witness.sh "$circuit" "${@:2}"
run prove.sh "$circuit"
run verify.sh "$circuit"
