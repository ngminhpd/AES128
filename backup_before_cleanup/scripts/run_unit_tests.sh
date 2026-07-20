#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p sim reports
run_test(){ n="$1"; shift; echo "=== $n ==="; iverilog -g2012 -Wall -s "$n" -o "sim/$n.vvp" "$@"; vvp "sim/$n.vvp" | tee "reports/$n.log"; }
run_test tb_addroundkey rtl/addroundkey.v tb/tb_addroundkey.v
run_test tb_shiftrows rtl/shiftrows.v tb/tb_shiftrows.v
run_test tb_mixcolumns rtl/mixcolumns.v tb/tb_mixcolumns.v
run_test tb_key_expansion rtl/sbox.v rtl/key_expansion.v tb/tb_key_expansion.v
run_test tb_subbytes \
    rtl/sbox.v \
    rtl/subbytes.v \
    tb/tb_subbytes.v
run_test tb_round \
    rtl/sbox.v \
    rtl/subbytes.v \
    rtl/shiftrows.v \
    rtl/mixcolumns.v \
    rtl/addroundkey.v \
    rtl/round.v \
    tb/tb_round.v
run_test tb_sbox_basic \
    rtl/sbox.v \
    tb/tb_sbox_basic.v
echo "=== ALL UNIT TESTS PASSED ==="
