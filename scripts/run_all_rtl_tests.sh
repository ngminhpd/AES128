#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "================================="
echo " AES-128 RTL REGRESSION"
echo "================================="

./scripts/run_unit_tests.sh

echo
echo "=== TOP-LEVEL AES TEST ==="
./run_sim.sh

echo
echo "================================="
echo " ALL RTL TESTS PASSED"
echo "================================="
