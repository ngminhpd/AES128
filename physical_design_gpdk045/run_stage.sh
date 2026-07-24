#!/usr/bin/env bash
set -euo pipefail

if (( $# != 1 )); then
    echo "Usage: $0 <stage-name>"
    exit 2
fi

STAGE="$1"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PD_FLOW_DIR="$PROJECT_ROOT/physical_design_gpdk045"
TCL_FILE="$PD_FLOW_DIR/scripts/${STAGE}.tcl"

[[ -f "$TCL_FILE" ]] || {
    echo "ERROR: stage script not found: $TCL_FILE"
    exit 1
}

source "$PROJECT_ROOT/config/project.env" >/dev/null
source "$PROJECT_ROOT/scripts/setup_cadence_license.sh"

export PROJECT_ROOT
export AES_PD_FLOW_DIR="$PD_FLOW_DIR"

cd "$PROJECT_ROOT"

innovus \
    -no_gui \
    -overwrite \
    -log "$PD_FLOW_DIR/logs/${STAGE}.log" \
    -init "$TCL_FILE"
