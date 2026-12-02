#!/usr/bin/env bash
# Resolve the circuit name and its output directory under outputs/.
# Usage: source "$(dirname "$0")/common.sh" "$@" (circuit is the first argument)

OUTPUTS_DIR="${OUTPUTS_DIR:-outputs}"
CIRCUIT="${1:-${CIRCUIT}}"
OUT_DIR="$OUTPUTS_DIR/$CIRCUIT"

mkdir -p "$OUT_DIR"
