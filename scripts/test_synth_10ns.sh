#!/usr/bin/env bash
set -euo pipefail

cd "${PROJECT_ROOT:-$HOME/Desktop/AES128}"

ENV_FILE="config/project.env"
SDC_FILE="constraints/aes_top.sdc"
STAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="results/before_synth10_${STAMP}"

mkdir -p "$BACKUP_DIR"

cp "$ENV_FILE" "$BACKUP_DIR/project.env"
cp "$SDC_FILE" "$BACKUP_DIR/aes_top.sdc"

if [[ -d synthesis/netlist ]]; then
    cp -a synthesis/netlist "$BACKUP_DIR/"
fi

if [[ -d synthesis/reports ]]; then
    cp -a synthesis/reports "$BACKUP_DIR/"
fi

restore_files() {
    cp "$BACKUP_DIR/project.env" "$ENV_FILE"
    cp "$BACKUP_DIR/aes_top.sdc" "$SDC_FILE"
}

trap 'echo "ERROR: Flow bị lỗi. File cấu hình gốc nằm tại $BACKUP_DIR"' ERR

set_env_value() {
    local name="$1"
    local value="$2"

    if grep -qE "^export ${name}=" "$ENV_FILE"; then
        sed -i -E \
            "s|^export ${name}=.*|export ${name}=${value}|" \
            "$ENV_FILE"
    else
        printf 'export %s=%s\n' "$name" "$value" >> "$ENV_FILE"
    fi
}

set_env_value SYNTH_TARGET_NS 10.0
set_env_value CLK_PERIOD_NS 10.0

echo "============================================================"
echo "AES-128 synthesis test at 10 ns"
echo "============================================================"
grep -E '^export (SYNTH_TARGET_NS|CLK_PERIOD_NS)=' "$ENV_FILE"

source "$ENV_FILE"

rm -rf synthesis/reports/*
rm -rf synthesis/netlist/*

./scripts/run_synthesis_gpdk045.sh
./scripts/check_synth_gate.sh

rm -f sta/logs/prelayout_sta.done
rm -f sta/logs/prelayout_sta.log
rm -f sta/reports/*.rpt

./scripts/run_prelayout_sta.sh

echo
echo "================ SETUP RESULT ================"

grep -iE \
'End Point|Begin Point|Slack|VIOLATED|MET|Arrival Time|Required Time' \
sta/reports/setup_summary.rpt \
sta/reports/setup.rpt 2>/dev/null | head -80 || true

echo
echo "================ HOLD RESULT ================="

grep -iE \
'End Point|Slack|VIOLATED|MET' \
sta/reports/hold_summary.rpt 2>/dev/null | head -30 || true

echo
echo "Kết quả 10 ns đã được giữ lại."
echo "Backup cấu hình trước khi chạy:"
echo "  $BACKUP_DIR"
