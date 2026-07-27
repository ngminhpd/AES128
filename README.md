# FOR ACADEMIC PURPOSES ONLY#
# AES-128 ASIC RTL-to-GDSII

Academic implementation of an AES-128 encryption core from synthesizable
Verilog RTL through physical design and GDSII export using Yosys, Cadence
Innovus 20.10, and the educational GPDK045 standard-cell library.

The primary implementation target is a 10 ns clock period (100 MHz). The
repository is intended as a reproducible Physical Design internship portfolio
project, not as a foundry-signoff tapeout.

## Final Status

| Stage | Result |
|---|---|
| RTL design and verification | PASS |
| Logic synthesis and technology mapping | PASS |
| Gate-level simulation | PASS |
| Pre-layout MMMC STA | Baseline characterized |
| Floorplan and power planning | PASS |
| Placement and pre-CTS optimization | PASS |
| Clock-tree synthesis | PASS |
| Post-CTS setup/hold optimization | PASS |
| Signal routing and post-route optimization | PASS |
| Filler/tie-cell insertion | PASS |
| Final timing and DRV closure | PASS |
| DRC and connectivity verification | PASS |
| DEF/GDS/SDC/SPEF/netlist/checkpoint export | PASS |

## Key Results

| Metric | Result |
|---|---:|
| Target clock | 10.000 ns (100 MHz) |
| Mapped synthesis cells | 17,179 |
| Final post-route setup WNS/TNS | +4.137 ns / 0.000 ns |
| Final post-route hold WNS/TNS | +0.021 ns / 0.000 ns |
| Final timing violating paths | 0 |
| Max-transition/max-capacitance violations | 0 / 0 |
| Functional standard-cell utilization | 56.953% |
| Utilization including fillers | 98.727% |
| Final DRC violations | 0 |
| Final connectivity violations | 0 |
| Floating instance pins | 0 |
| Process antenna violations | 0 |

The final netlist contains an explicit `TIEHI` cell for the reset synchronizer
constant input. Two targeted post-route cell-sizing ECOs close the final
max-transition violations:

- `_23975_`: `NAND4BBXL` to `NAND4BBX1`
- `_23340_`: `NAND3BXL` to `NAND3BX1`

## Repository Structure

```text
AES128/
├── rtl/                       # AES-128 synthesizable RTL
├── tb/                        # RTL and unit-level testbenches
├── library/verilog/           # Functional standard-cell models
├── constraints/               # Functional and reset SDC files
├── synthesis/                 # Yosys scripts, mapped netlist, reports
├── sta/                       # Pre-layout MMMC STA scripts and reports
├── physical_design_gpdk045/   # Innovus stage scripts, reports, final results
├── config/                    # Project-wide environment configuration
└── scripts/                   # RTL, synthesis, GLS, and STA launch scripts
```

See [`physical_design_gpdk045/README.md`](physical_design_gpdk045/README.md)
for the detailed stage-by-stage Physical Design flow.

## Main Flow

1. Verify AES-128 RTL and unit testbenches.
2. Synthesize and map `aes_top` to GPDK045 standard cells.
3. Run gate-level simulation.
4. Characterize the pre-layout setup, hold, reset, and DRV baseline.
5. Initialize Innovus with slow/setup and fast/hold MMMC views.
6. Build the floorplan, pin assignment, and VDD/VSS power grid.
7. Place and optimize standard cells.
8. Build and optimize the propagated clock tree.
9. Route signals, extract parasitics, and close setup/hold/DRV.
10. Insert tie/filler cells, verify, and export final deliverables.

## Common Commands

Set the local GPDK045 installation:

```bash
export GPDK045_DIR="$HOME/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045"
```

Run RTL verification and synthesis:

```bash
./scripts/run_all_rtl_tests.sh
./scripts/run_synthesis_gpdk045.sh
./scripts/check_synth_gate.sh
./scripts/run_gls.sh
```

Run pre-layout STA:

```bash
./scripts/run_prelayout_sta.sh
./scripts/check_sta_gate.sh
```

Audit Physical Design inputs:

```bash
./physical_design_gpdk045/check_inputs.sh
```

Physical Design is split into independently restorable Innovus stages. For
example:

```bash
cd physical_design_gpdk045
./run_stage.sh 00_init_design
./run_stage.sh 01_floorplan_pins
./run_stage.sh 02_power_planning
```

Continue with scripts `03` through `13` after each stage gate passes.

## Final Deliverables

```text
physical_design_gpdk045/results/
├── def/aes_top_final_10ns.def
├── gds/aes_top_final_10ns.gds
├── netlist/aes_top_postroute_10ns.v
├── sdc/aes_top_final_10ns.sdc
└── spef/aes_top_final_10ns.spef
```

DEF, GDS, and SPEF are stored with Git LFS. Innovus checkpoints and runtime
logs are intentionally excluded from version control.

## Scope and Limitations

- GPDK045 is an educational/sample PDK.
- No compatible TAP/ENDCAP cells were available in the supplied library.
- The supplied library did not include a signoff QRC tech/cap-table file;
  Innovus used internally generated low-effort post-route RC data.
- No foundry stream-out map was available; GDS uses Innovus internal/default
  mapping.
- Innovus `verify_drc` is not a replacement for foundry signoff DRC/LVS.

The exported GDS and reported timing therefore demonstrate an academic
RTL-to-GDSII implementation flow, not manufacturing signoff.
