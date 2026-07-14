#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v openroad >/dev/null 2>&1; then
    echo "ERROR: openroad not found. Run inside OpenLane nix-shell."
    exit 1
fi

if [[ -z "${LIBERTY_FILE:-}" || ! -f "$LIBERTY_FILE" ]]; then
    echo "ERROR: LIBERTY_FILE is missing."
    echo "Run: source scripts/setup_pdk.sh"
    exit 1
fi

mkdir -p sta reports/sta

openroad -exit sta/run_sta.tcl \
    2>&1 | tee reports/sta/prelayout_sta.log
