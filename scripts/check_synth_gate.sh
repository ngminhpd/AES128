#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
fail=0
check_file(){ if [[ -s "$1" ]]; then printf 'PASS  %s\n' "$1"; else printf 'FAIL  %s\n' "$1"; fail=1; fi; }
check_file synthesis/netlist/aes_top_netlist.v
check_file synthesis/logs/synthesis.log
check_file synthesis/reports/check.rpt
check_file synthesis/reports/stat.rpt
check_file synthesis/reports/area.rpt
if grep -Eqi "ERROR:|found latch|unmapped cell|multiple conflicting drivers" synthesis/logs/synthesis.log; then
  echo "FAIL  structural error/latch/unmapped marker found"; fail=1
else
  echo "PASS  no obvious structural gate blocker in synthesis log"
fi
if [[ -s synthesis/logs/gls.log ]] && grep -q GLS_PASS synthesis/logs/gls.log; then
  echo "PASS  gate-level simulation"
else
  echo "FAIL  gate-level simulation not yet passed"; fail=1
fi
if ./scripts/check_reset_sync.sh; then
  echo "PASS  reset synchronizer structure"
else
  echo "FAIL  reset synchronizer structure"; fail=1
fi
exit "$fail"
