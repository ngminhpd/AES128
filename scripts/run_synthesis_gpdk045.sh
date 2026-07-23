#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$PROJECT_ROOT/config/project.env"
cd "$PROJECT_ROOT"

mkdir -p synthesis/{netlist,reports,logs,work}

command -v yosys >/dev/null 2>&1 || { echo "ERROR: yosys not found in PATH"; exit 1; }
[[ -f "$SLOW_LIB" ]] || { echo "ERROR: slow Liberty not found: $SLOW_LIB"; exit 1; }

ABC_DELAY_PS="$(awk -v ns="$SYNTH_TARGET_NS" 'BEGIN {printf "%d", ns*1000}')"
TMP_SCRIPT="synthesis/work/synth_resolved.ys"
sed \
  -e "s|__SLOW_LIB__|$SLOW_LIB|g" \
  -e "s|__ABC_DELAY_PS__|$ABC_DELAY_PS|g" \
  synthesis/scripts/synth_gpdk045.ys > "$TMP_SCRIPT"

LOG="synthesis/logs/synthesis.log"
echo "Stage 03 synthesis: top=$TOP_MODULE target=${SYNTH_TARGET_NS}ns library=$SLOW_LIB"
yosys -Q -l "$LOG" -s "$TMP_SCRIPT"

# Extract focused evidence reports from the complete log.
grep -nE "Warning:|ERROR:|found latch|unmapped|Number of cells|Chip area|Printing statistics" "$LOG" \
  > synthesis/reports/check_stat_area.rpt || true
cp synthesis/reports/check_stat_area.rpt synthesis/reports/check.rpt
cp synthesis/reports/check_stat_area.rpt synthesis/reports/stat.rpt
cp synthesis/reports/check_stat_area.rpt synthesis/reports/area.rpt

test -s synthesis/netlist/aes_top_netlist.v || { echo "FAIL: netlist missing/empty"; exit 1; }

# Fail on clear structural red flags. The complete log remains the source of truth.
if grep -Eqi "ERROR:|found latch|unmapped cell|multiple conflicting drivers" "$LOG"; then
  echo "FAIL: synthesis log contains a gate-blocking error. See $LOG"
  exit 1
fi

echo "Synthesis completed. Run ./scripts/check_synth_gate.sh, then GLS."
