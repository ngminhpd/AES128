#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

GPDK_DIR="${HOME}/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045"

export LIBERTY_FILE="${GPDK_DIR}/timing/typical.lib"
export LEF_FILE="${GPDK_DIR}/gsclib045.lef"

# Có thể truyền chu kỳ clock ở đối số thứ nhất.
# Ví dụ:
#   ./scripts/run_sta.sh 20
#   ./scripts/run_sta.sh 10
#   ./scripts/run_sta.sh 5
export CLK_PERIOD_NS="${1:-20.000}"

cd "${PROJECT_ROOT}"

mkdir -p reports/sta

command -v openroad >/dev/null 2>&1 || {
    echo "ERROR: openroad was not found in PATH."
    echo "Run this script from an environment containing OpenROAD."
    exit 1
}

[[ -f "${LIBERTY_FILE}" ]] || {
    echo "ERROR: Liberty file was not found:"
    echo "       ${LIBERTY_FILE}"
    exit 1
}

[[ -f "${LEF_FILE}" ]] || {
    echo "ERROR: LEF file was not found:"
    echo "       ${LEF_FILE}"
    exit 1
}

NETLIST_FILE="synthesis/netlist/aes_top_gpdk045.v"

[[ -s "${NETLIST_FILE}" ]] || {
    echo "ERROR: GPDK045 gate-level netlist was not found:"
    echo "       ${PROJECT_ROOT}/${NETLIST_FILE}"
    echo "Run synthesis first:"
    echo "       ./scripts/run_synthesis_gpdk045.sh"
    exit 1
}

PERIOD_TAG="${CLK_PERIOD_NS//./p}"
LOG_FILE="reports/sta/prelayout_gpdk045_${PERIOD_TAG}ns.log"

echo "============================================================"
echo "AES-128 GPDK045 pre-layout STA"
echo "Project      : ${PROJECT_ROOT}"
echo "Netlist      : ${NETLIST_FILE}"
echo "Liberty      : ${LIBERTY_FILE}"
echo "LEF          : ${LEF_FILE}"
echo "Clock period : ${CLK_PERIOD_NS} ns"
echo "Log          : ${LOG_FILE}"
echo "============================================================"

openroad -exit sta/run_sta.tcl \
    2>&1 | tee "${LOG_FILE}"

echo
echo "STA completed successfully."
echo "Report:"
echo "  ${PROJECT_ROOT}/${LOG_FILE}"
