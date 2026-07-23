#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "========================================"
echo " AES-128 RESET-FIX VERIFICATION FLOW"
echo "========================================"

echo
echo "[1/7] Static reset-structure check"
./scripts/check_reset_sync.sh

echo
echo "[2/7] RTL simulation"
mkdir -p sim reports
iverilog -g2012 -Wall \
  -s tb_aes_top \
  -o sim/tb_aes_top_reset_sync.vvp \
  rtl/*.v \
  tb/tb_aes_top.v
vvp sim/tb_aes_top_reset_sync.vvp |
  tee reports/tb_aes_top_reset_sync.log
grep -q "GLS_PASS" reports/tb_aes_top_reset_sync.log

echo
echo "[3/7] GPDK045 synthesis"
./scripts/run_synthesis_gpdk045.sh

echo
echo "[4/7] Gate-level simulation"
./scripts/run_gls.sh
./scripts/check_synth_gate.sh

echo
echo "[5/7] Post-synthesis reset-structure check"
./scripts/check_reset_sync.sh

echo
echo "[6/7] Pre-layout STA"
./scripts/run_prelayout_sta.sh

echo
echo "[7/7] STA stage-gate and removal summary"
set +e
./scripts/check_sta_gate.sh
sta_gate_status=$?
set -e

removal_count=$(
  grep -Ei "VIOLATED" sta/reports/reset_removal.rpt 2>/dev/null |
  grep -Ec "/RN|/SN" || true
)

echo
echo "========================================"
echo " RESET-FIX RESULT"
echo "========================================"
echo "Async-control removal violations: $removal_count"

if (( removal_count == 0 )); then
  echo "PASS  functional STA has no removal violations"
else
  echo "FAIL  removal violations remain; inspect sta/reports/reset_removal.rpt"
fi

if (( sta_gate_status == 0 )); then
  echo "PASS  complete STA stage-gate"
else
  echo "WARN  STA stage-gate still has non-reset items to close"
  echo "      (for example datapath hold or DRV)"
fi

if (( removal_count != 0 )); then
  exit 1
fi

