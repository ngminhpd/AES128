#!/usr/bin/env bash
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$PROJECT_ROOT/config/project.env"
cd "$PROJECT_ROOT"
mkdir -p synthesis/{logs,work,reports}

command -v iverilog >/dev/null 2>&1 || { echo "ERROR: iverilog not found"; exit 1; }
[[ -s synthesis/netlist/aes_top_netlist.v ]] || { echo "ERROR: run synthesis first"; exit 1; }
[[ -n "$STD_CELL_VERILOG" && -f "$STD_CELL_VERILOG" ]] || {
  echo "ERROR: set STD_CELL_VERILOG to the GPDK045 functional cell model"; exit 1;
}

iverilog -g2012 -s tb_aes_top -o synthesis/work/aes_top_gls.vvp \
  "$STD_CELL_VERILOG" synthesis/netlist/aes_top_netlist.v tb/tb_aes_top.v
vvp synthesis/work/aes_top_gls.vvp | tee synthesis/logs/gls.log
grep -q "GLS_PASS" synthesis/logs/gls.log || { echo "FAIL: GLS did not pass"; exit 1; }
echo "GLS PASS"
