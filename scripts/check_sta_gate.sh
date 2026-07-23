#!/usr/bin/env bash
set -u

REPORT_DIR="sta/reports"

SETUP_SUMMARY="$REPORT_DIR/setup_summary.rpt"
HOLD_SUMMARY="$REPORT_DIR/hold_summary.rpt"
RECOVERY_REPORT="$REPORT_DIR/reset_recovery.rpt"
REMOVAL_REPORT="$REPORT_DIR/reset_removal.rpt"
DRV_REPORT="$REPORT_DIR/drv.rpt"

status=0

check_file() {
    local file="$1"

    if [[ ! -s "$file" ]]; then
        echo "FAIL  missing or empty: $file"
        status=1
        return 1
    fi

    echo "PASS  report exists: $file"
}

echo "========================================"
echo " AES-128 PRE-LAYOUT STA GATE"
echo "========================================"

check_file "$SETUP_SUMMARY"
check_file "$HOLD_SUMMARY"
check_file "$RECOVERY_REPORT"
check_file "$REMOVAL_REPORT"
check_file "$DRV_REPORT"

echo
echo "----------------------------------------"
echo " Setup timing"
echo "----------------------------------------"

if grep -qi "VIOLATED" "$SETUP_SUMMARY"; then
    echo "FAIL  setup timing has violations"
    grep -i "VIOLATED" "$SETUP_SUMMARY" | head -10
    status=1
else
    echo "PASS  setup timing"
fi

echo
echo "----------------------------------------"
echo " Datapath hold"
echo "----------------------------------------"

d_hold_count=$(
    grep -i "VIOLATED" "$HOLD_SUMMARY" 2>/dev/null \
    | grep -c "/D" || true
)

if (( d_hold_count > 0 )); then
    echo "FAIL  datapath hold violations: $d_hold_count"
    grep -i "VIOLATED" "$HOLD_SUMMARY" \
        | grep "/D" \
        | head -10
    status=1
else
    echo "PASS  datapath hold timing"
fi

echo
echo "----------------------------------------"
echo " Async control checks"
echo "----------------------------------------"

rn_count=$(
    grep -i "VIOLATED" "$REMOVAL_REPORT" 2>/dev/null \
    | grep -c "/RN" || true
)

sn_count=$(
    grep -i "VIOLATED" "$REMOVAL_REPORT" 2>/dev/null \
    | grep -c "/SN" || true
)

echo "WARN  async reset /RN violations: $rn_count"
echo "WARN  async set   /SN violations: $sn_count"

if (( rn_count > 0 )); then
    grep -i "VIOLATED" "$REMOVAL_REPORT" \
        | grep "/RN" \
        | head -3
fi

if (( sn_count > 0 )); then
    grep -i "VIOLATED" "$REMOVAL_REPORT" \
        | grep "/SN" \
        | head -3
fi

echo
echo "----------------------------------------"
echo " Recovery checks"
echo "----------------------------------------"

if grep -qi "VIOLATED" "$RECOVERY_REPORT"; then
    echo "FAIL  recovery violations found"
    grep -i "VIOLATED" "$RECOVERY_REPORT" | head -10
    status=1
else
    echo "PASS  recovery checks"
fi

echo
echo "========================================"

if (( status == 0 )); then
    echo "STA GATE: PASS"
else
    echo "STA GATE: FAIL"
fi

echo "========================================"

exit "$status"
