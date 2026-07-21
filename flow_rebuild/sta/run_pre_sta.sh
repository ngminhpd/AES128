#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$HOME/Desktop/AES128"
STA_DIR="$PROJECT_ROOT/flow_rebuild/sta"

LICENSE_FILE="$HOME/Downloads/cadence.dat"
LICENSE_BIN="$HOME/Downloads/ocad/tools/licsrv/bin/bin.cds/lmgrd"
LICENSE_LOG="/tmp/cadence_lmgrd.log"
LICENSE_SERVER="20030@localhost"

INNOVUS_RUN="$HOME/cadence/innovus_run.sh"

TCL_SCRIPT="$STA_DIR/scripts/run_pre_sta.tcl"
LOG_DIR="$STA_DIR/logs"
REPORT_DIR="$STA_DIR/reports"
LOG_FILE="$LOG_DIR/pre_sta_innovus.log"

mkdir -p "$LOG_DIR" "$REPORT_DIR"

cd "$PROJECT_ROOT"

echo "============================================================"
echo "AES-128 PRE-STA USING CADENCE INNOVUS"
echo "============================================================"
echo "Project : $PROJECT_ROOT"
echo "Script  : $TCL_SCRIPT"
echo "Log     : $LOG_FILE"
echo "============================================================"

# ------------------------------------------------------------
# Check required files
# ------------------------------------------------------------

if [[ ! -f "$LICENSE_FILE" ]]; then
    echo "ERROR: Không tìm thấy license:"
    echo "  $LICENSE_FILE"
    exit 1
fi

if [[ ! -x "$LICENSE_BIN" ]]; then
    echo "ERROR: Không tìm thấy lmgrd:"
    echo "  $LICENSE_BIN"
    exit 1
fi

if [[ ! -x "$INNOVUS_RUN" ]]; then
    echo "ERROR: Không tìm thấy Innovus launcher:"
    echo "  $INNOVUS_RUN"
    exit 1
fi

if [[ ! -s "$TCL_SCRIPT" ]]; then
    echo "ERROR: Không tìm thấy Tcl script:"
    echo "  $TCL_SCRIPT"
    exit 1
fi

# ------------------------------------------------------------
# Start Cadence license server if necessary
# ------------------------------------------------------------

if ! pgrep -x lmgrd >/dev/null || ! pgrep -x cdslmd >/dev/null; then
    echo "Starting Cadence license server..."

    "$LICENSE_BIN" \
        -c "$LICENSE_FILE" \
        -l "$LICENSE_LOG"

    sleep 2
fi

if ! pgrep -x lmgrd >/dev/null || ! pgrep -x cdslmd >/dev/null; then
    echo "ERROR: License server không khởi động được."
    echo "Kiểm tra log:"
    echo "  $LICENSE_LOG"
    tail -30 "$LICENSE_LOG"
    exit 1
fi

export CDS_LIC_FILE="$LICENSE_SERVER"
export LM_LICENSE_FILE="$LICENSE_SERVER"

echo "License server: $CDS_LIC_FILE"
echo "Launching Innovus in batch mode..."
echo

# ------------------------------------------------------------
# Run Innovus Pre-STA
# ------------------------------------------------------------

set +e

"$INNOVUS_RUN" \
    -nowin \
    -log "$LOG_FILE" \
    -init "$TCL_SCRIPT"

STATUS=$?

set -e

echo
echo "Innovus exit status: $STATUS"

if [[ "$STATUS" -ne 0 ]]; then
    echo "ERROR: Pre-STA failed."
    echo "Kiểm tra log:"
    echo "  $LOG_FILE"
    exit "$STATUS"
fi

echo "============================================================"
echo "PRE-STA FINISHED"
echo "Reports:"
echo "  $REPORT_DIR"
echo "============================================================"

find "$REPORT_DIR" -type f -printf '  %p\n' | sort
