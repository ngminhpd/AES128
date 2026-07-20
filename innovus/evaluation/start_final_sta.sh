#!/usr/bin/env bash

# ============================================================
# AES-128 Final Database STA Evaluation Launcher
#
# Purpose:
#   Start a clean Innovus session for timing evaluation.
#
# Important:
#   - Does not execute innovus/init_design.tcl
#   - Does not modify the original P&R flow
#   - Does not overwrite the main reports or databases
# ============================================================

set -euo pipefail

PROJECT_ROOT="$HOME/Desktop/AES128"
EVAL_DIR="$PROJECT_ROOT/innovus/evaluation"
LOG_DIR="$EVAL_DIR/reports/logs"

mkdir -p "$LOG_DIR"

cd "$PROJECT_ROOT"

echo "============================================================"
echo "AES-128 final STA evaluation"
echo "============================================================"
echo "Project root : $PROJECT_ROOT"
echo "Log dir      : $LOG_DIR"
echo ""
echo "Starting a clean Innovus session..."
echo "No init_design script will be loaded."
echo "============================================================"

innovus \
    -log "$LOG_DIR/final_sta_evaluation.log"
