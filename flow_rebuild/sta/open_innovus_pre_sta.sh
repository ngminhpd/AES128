#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$HOME/Desktop/AES128"
STA_DIR="$PROJECT_ROOT/flow_rebuild/sta"

LICENSE_FILE="$HOME/Downloads/cadence.dat"
LICENSE_BIN="$HOME/Downloads/ocad/tools/licsrv/bin/bin.cds/lmgrd"
LICENSE_LOG="/tmp/cadence_lmgrd.log"
LICENSE_SERVER="20030@localhost"

INNOVUS_RUN="$HOME/cadence/innovus_run.sh"

mkdir -p "$STA_DIR/logs" "$STA_DIR/reports"

cd "$PROJECT_ROOT"

if [[ ! -f "$LICENSE_FILE" ]]; then
    echo "ERROR: Không tìm thấy license: $LICENSE_FILE"
    exit 1
fi

if [[ ! -x "$LICENSE_BIN" ]]; then
    echo "ERROR: Không tìm thấy lmgrd: $LICENSE_BIN"
    exit 1
fi

if [[ ! -x "$INNOVUS_RUN" ]]; then
    echo "ERROR: Không tìm thấy Innovus launcher: $INNOVUS_RUN"
    exit 1
fi

if ! pgrep -x lmgrd >/dev/null || ! pgrep -x cdslmd >/dev/null; then
    echo "Starting Cadence license server..."

    "$LICENSE_BIN" \
        -c "$LICENSE_FILE" \
        -l "$LICENSE_LOG"

    sleep 2
fi

if ! pgrep -x lmgrd >/dev/null || ! pgrep -x cdslmd >/dev/null; then
    echo "ERROR: License server không khởi động được."
    tail -30 "$LICENSE_LOG"
    exit 1
fi

export CDS_LIC_FILE="$LICENSE_SERVER"
export LM_LICENSE_FILE="$LICENSE_SERVER"

echo "CDS_LIC_FILE=$CDS_LIC_FILE"
echo "LM_LICENSE_FILE=$LM_LICENSE_FILE"
echo "Opening Innovus..."

exec "$INNOVUS_RUN" \
    -nowin \
    -log "$STA_DIR/logs/pre_sta_interactive.log"
