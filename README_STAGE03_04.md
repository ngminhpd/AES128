# AES-128 Stage 03–04 reset package

Project root on the target machine: `/home/minh/Desktop/AES128`.
The scripts themselves derive `PROJECT_ROOT`; they do not hard-code that path.

## 1. Merge this package
Copy/merge its contents into `/home/minh/Desktop/AES128`. Keep the existing TB files if they are already present.

## 2. Inspect the actual GPDK045 files
Run:

```bash
find "$HOME/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045" \
  -maxdepth 3 -type f | sort
```

Then edit `config/project.env` so `SLOW_LIB`, `FAST_LIB`, `TECH_LEF`, `CELL_LEF`, and `STD_CELL_VERILOG` point to files that really exist. Also select a valid input driver cell/output pin from the Liberty file; the package deliberately refuses to guess these names.

## 3. Stage 03 — Synthesis

```bash
cd /home/minh/Desktop/AES128
source config/project.env
./scripts/run_synthesis_gpdk045.sh
./scripts/run_gls.sh
./scripts/check_synth_gate.sh
```

Gate criteria: no unresolved/unmapped logic, no unintended latch, nonempty netlist and reports, and `GLS_PASS`.

## 4. Stage 04 — Pre-layout STA
Only after Stage 03 passes:

```bash
./scripts/run_prelayout_sta.sh
./scripts/check_sta_gate.sh
```

Required review: setup WNS >= 0 at slow view; functional endpoints constrained; DRV = 0; recovery/removal results or an explicit documented waiver. Hold at fast view is reported as required by the project spec.

## Important limitation
This package was prepared without access to the target workstation's Cadence/Yosys installation or exact GPDK045 filenames/cell names. Therefore, tool execution and final PASS/FAIL must be performed on that workstation. No library filename or driver cell is silently invented.
