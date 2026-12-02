#!/usr/bin/env bash
# Run a local powers of tau ceremony (phase 1) with 2-10 random contributions.
set -euo pipefail

POWER="${POWER:-10}"
OUT_DIR="${OUT_DIR:-outputs}"
MIN_CONTRIBUTIONS=2
MAX_CONTRIBUTIONS=10

ptau_path() {
  printf '%s/pot%s_%04d.ptau' "$OUT_DIR" "$POWER" "$1"
}

mkdir -p "$OUT_DIR"

contributions=$((RANDOM % (MAX_CONTRIBUTIONS - MIN_CONTRIBUTIONS + 1) + MIN_CONTRIBUTIONS))
beacon_ptau="$OUT_DIR/pot${POWER}_beacon.ptau"
final_ptau="$OUT_DIR/pot${POWER}_final.ptau"

echo "Running powers of tau (2^$POWER) with $contributions contributions"

# start ceremony
npx snarkjs powersoftau new bn128 "$POWER" "$(ptau_path 0)" -v

# random contributions
for ((i = 1; i <= contributions; i++)); do
  npx snarkjs powersoftau contribute "$(ptau_path $((i - 1)))" "$(ptau_path "$i")" \
    --name="Contribution $i" -e="$(openssl rand -base64 64)" -v
done

# final beacon
npx snarkjs powersoftau beacon "$(ptau_path "$contributions")" "$beacon_ptau" \
  "$(openssl rand -hex 64)" 10 -n="Final Beacon"

# prepare for phase 2
npx snarkjs powersoftau prepare phase2 "$beacon_ptau" "$final_ptau" -v

# verify PoT
npx snarkjs powersoftau verify "$final_ptau"
