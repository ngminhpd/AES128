#!/usr/bin/env bash
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# shellcheck source=/dev/null
source "$PROJECT_ROOT/config/project.env"
source "$PROJECT_ROOT/scripts/setup_cadence_license.sh"
cd "$PROJECT_ROOT"
mkdir -p sta/{reports,logs,checkpoints}

command -v innovus >/dev/null 2>&1 || { echo "ERROR: innovus not found in PATH"; exit 1; }
for f in "$SLOW_LIB" "$FAST_LIB" "$TECH_LEF" "$CELL_LEF" synthesis/netlist/aes_top_netlist.v; do
  [[ -f "$f" ]] || { echo "ERROR: missing $f"; exit 1; }
done
[[ -n "$INPUT_DRIVER_CELL" && -n "$INPUT_DRIVER_PIN" ]] || {
  echo "ERROR: configure INPUT_DRIVER_CELL and INPUT_DRIVER_PIN"; exit 1;
}

export PROJECT_ROOT TOP_MODULE CLOCK_PORT RESET_PORT CLK_PERIOD_NS SYNTH_TARGET_NS
export CLOCK_UNCERTAINTY_NS CLOCK_TRANSITION_NS INPUT_DELAY_NS OUTPUT_DELAY_NS OUTPUT_LOAD_PF
export MAX_CPUS GPDK045_DIR SLOW_LIB FAST_LIB TYP_LIB TECH_LEF CELL_LEF INPUT_DRIVER_CELL INPUT_DRIVER_PIN

DONE_FILE="sta/logs/prelayout_sta.done"
rm -f "$DONE_FILE"

innovus \
  -no_gui \
  -overwrite \
  -log sta/logs/prelayout_sta.log \
  -init sta/scripts/prelayout_sta.tcl

if [[ -f "$DONE_FILE" ]] && grep -Fq "PRELAYOUT_STA_COMPLETE" "$DONE_FILE"; then
  echo "PASS: Pre-layout STA completed."
  echo "Review reports and run ./scripts/check_sta_gate.sh"
else
  echo "FAIL: STA did not complete"
  echo "Last lines of Innovus log:"
  tail -50 sta/logs/prelayout_sta.log
  exit 1
fi
