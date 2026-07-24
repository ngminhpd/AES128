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
    if [[ ! -s "$1" ]]; then
        echo "FAIL  missing or empty: $1"
        status=1
    else
        echo "PASS  report exists: $1"
    fi
}

count_drv_rows() {
    local check_type="$1"

    awk -v kind="$check_type" '
        index($0, "Check type : " kind) {
            inside = 1
            next
        }

        inside && /^Check type :/ {
            inside = 0
        }

        inside && /\|[[:space:]]*VIEW_[^|]*\|[[:space:]]*$/ {
            count++
        }

        END {
            print count + 0
        }
    ' "$DRV_REPORT"
}

check_async_report() {
    local label="$1"
    local pattern="$2"
    local report="$3"

    if grep -qiE 'No constrained timing paths|No paths found' "$report"; then
        echo "FAIL  $label was not analyzed"
        status=1
    elif grep -qi 'VIOLATED' "$report"; then
        echo "FAIL  $label violation found"
        grep -i 'VIOLATED' "$report" | head -10
        status=1
    elif grep -qi "$pattern Check" "$report"; then
        echo "PASS  $label paths analyzed and met"
        grep -iE 'Path [0-9]+:|Slack Time' "$report" | head -10
    else
        echo "FAIL  $label report contains no recognized timing path"
        status=1
    fi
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
echo " Functional setup"
echo "----------------------------------------"

if grep -qi 'VIOLATED' "$SETUP_SUMMARY"; then
    echo "FAIL  setup violations found"
    grep -i 'VIOLATED' "$SETUP_SUMMARY" | head -10
    status=1
else
    echo "PASS  functional setup timing"
fi

echo
echo "----------------------------------------"
echo " Functional hold"
echo "----------------------------------------"

hold_count=$(grep -ic 'VIOLATED' "$HOLD_SUMMARY" 2>/dev/null || true)

if (( hold_count > 0 )); then
    echo "FAIL  hold violations: $hold_count"
    grep -i 'VIOLATED' "$HOLD_SUMMARY" | head -10
    status=1
else
    echo "PASS  functional hold timing"
fi

echo
echo "----------------------------------------"
echo " Reset timing"
echo "----------------------------------------"

check_async_report "recovery" "Recovery" "$RECOVERY_REPORT"
check_async_report "removal" "Removal" "$REMOVAL_REPORT"

echo
echo "----------------------------------------"
echo " Design-rule constraints"
echo "----------------------------------------"

tran_count=$(count_drv_rows max_transition)
cap_count=$(count_drv_rows max_capacitance)

echo "INFO  max-transition violations: $tran_count"
echo "INFO  max-capacitance violations: $cap_count"

if (( tran_count > 0 || cap_count > 0 )); then
    echo "FAIL  DRV violations remain for physical optimization"
    status=1
else
    echo "PASS  transition and capacitance constraints"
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
