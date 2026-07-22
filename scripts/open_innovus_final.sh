#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INNOVUS_RUN="$HOME/cadence/innovus_run.sh"

cd "$PROJECT_ROOT"

source "$PROJECT_ROOT/config/project.env"
source "$PROJECT_ROOT/scripts/setup_cadence_license.sh"

if [[ ! -x "$INNOVUS_RUN" ]]; then
    echo "ERROR: Không tìm thấy hoặc không có quyền chạy:"
    echo "  $INNOVUS_RUN"
    exit 1
fi

if [[ ! -f "$PROJECT_ROOT/innovus/load_final.tcl" ]]; then
    echo "ERROR: Không tìm thấy:"
    echo "  $PROJECT_ROOT/innovus/load_final.tcl"
    exit 1
fi

mkdir -p "$PROJECT_ROOT/innovus"

echo "======================================"
echo " AES128 INNOVUS FINAL"
echo " License : $CDS_LIC_FILE"
echo " Project : $PROJECT_ROOT"
echo " Database: innovus/db/aes_top_final.enc"
echo "======================================"

exec "$INNOVUS_RUN" \
    -log "$PROJECT_ROOT/innovus/innovus_final_open.log" \
    -init "$PROJECT_ROOT/innovus/load_final.tcl"
