#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail=0

echo "========================================"
echo " AES-128 RESET SYNCHRONIZER CHECK"
echo "========================================"

if grep -Fq 'reg [1:0] rst_sync_ff' rtl/aes_top.v &&
   grep -Fq 'wire rst_core_n = rst_sync_ff[1]' rtl/aes_top.v; then
  echo "PASS  two-stage reset synchronizer exists"
else
  echo "FAIL  reset synchronizer is missing"
  fail=1
fi

async_blocks=$(
  grep -RhoE 'always[[:space:]]*@\(posedge[[:space:]]+clk[[:space:]]+or[[:space:]]+negedge[[:space:]]+rst_n\)' \
    rtl/*.v 2>/dev/null || true
)
async_blocks=$(
  printf '%s\n' "$async_blocks" |
  sed '/^$/d' |
  wc -l
)

if [[ "$async_blocks" -eq 1 ]]; then
  echo "PASS  only the reset synchronizer uses external async reset"
else
  echo "FAIL  expected 1 external async-reset block, found $async_blocks"
  fail=1
fi

if grep -Fq 'always @(posedge clk)' rtl/controller.v &&
   ! grep -Fq 'negedge rst_sync_n' rtl/controller.v; then
  echo "PASS  controller reset is synchronous"
else
  echo "FAIL  controller still has an asynchronous functional reset"
  fail=1
fi

if [[ -s synthesis/netlist/aes_top_netlist.v ]] &&
   [[ synthesis/netlist/aes_top_netlist.v -nt rtl/aes_top.v ]] &&
   [[ synthesis/netlist/aes_top_netlist.v -nt rtl/controller.v ]]; then
  rn_count=$(
    grep -Ec '\.RN[[:space:]]*\([[:space:]]*rst_n[[:space:]]*\)' \
      synthesis/netlist/aes_top_netlist.v || true
  )
  sn_count=$(
    grep -Ec '\.SN[[:space:]]*\([[:space:]]*rst_n[[:space:]]*\)' \
      synthesis/netlist/aes_top_netlist.v || true
  )
  direct_count=$((rn_count + sn_count))

  echo "INFO  direct external async-control pins in netlist: $direct_count"

  if (( direct_count <= 2 )); then
    echo "PASS  external reset is limited to synchronizer flops"
  else
    echo "FAIL  external reset still reaches functional flops"
    fail=1
  fi
else
  echo "INFO  netlist missing or stale; RTL-only checks completed"
fi

echo "========================================"

if (( fail == 0 )); then
  echo "RESET CHECK: PASS"
else
  echo "RESET CHECK: FAIL"
fi

exit "$fail"
