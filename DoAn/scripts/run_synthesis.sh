#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ -z "${LIBERTY_FILE:-}" ]]; then
    echo "ERROR: Chưa đặt biến LIBERTY_FILE."
    echo "Ví dụ:"
    echo "export LIBERTY_FILE=/duong/dan/sky130_fd_sc_hd__tt_025C_1v80.lib"
    exit 1
fi

if [[ ! -f "$LIBERTY_FILE" ]]; then
    echo "ERROR: Không tìm thấy Liberty:"
    echo "$LIBERTY_FILE"
    exit 1
fi

mkdir -p synthesis/netlist synthesis/reports

echo "================================="
echo " AES-128 SKY130 SYNTHESIS"
echo " Liberty: $LIBERTY_FILE"
echo "================================="

yosys -s synthesis/synth_aes.ys \
    2>&1 | tee synthesis/reports/synthesis.log

echo
echo "Generated:"
echo "  synthesis/netlist/aes_top_synth.v"
echo "  synthesis/netlist/aes_top_synth.json"
echo "  synthesis/reports/synthesis.log"
