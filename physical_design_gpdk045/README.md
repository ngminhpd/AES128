# AES-128 Physical Design - GPDK045

This directory contains the Cadence Innovus 20.10 implementation flow for the
AES-128 core. The target is 100 MHz using the educational GPDK045 library.

## Inputs

| Input | Source |
|---|---|
| Top module | `aes_top` |
| Gate-level netlist | `../synthesis/netlist/aes_top_netlist.v` |
| Functional constraints | `../constraints/aes_top.sdc` |
| Reset constraints | `../constraints/aes_top_reset.sdc` |
| Setup timing library | `$GPDK045_DIR/timing/slow.lib` |
| Hold timing library | `$GPDK045_DIR/timing/fast.lib` |
| Technology/cell LEF | `$GPDK045_DIR/gsclib045.lef` |
| Power/ground nets | `VDD` / `VSS` |

Run the input audit before starting Innovus:

```bash
export GPDK045_DIR="$HOME/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045"
./check_inputs.sh
```

## MMMC and Timing Model

- `VIEW_SETUP`: slow library
- `VIEW_HOLD`: fast library
- `VIEW_RESET_RECOVERY`: slow library
- `VIEW_RESET_REMOVAL`: fast library
- Clock period: 10.000 ns
- Clock waveform: 0.000-5.000 ns
- Post-CTS clock: propagated
- Post-route analysis: OCV with CPPR

The sample PDK does not provide a signoff QRC technology/cap-table file.
Post-route extraction therefore uses Innovus low-effort extraction with an
internally generated basic cap table.

## Stage Flow

| Stage | Script | Main operation | Gate/evidence |
|---:|---|---|---|
| 00 | `00_init_design.tcl` | Load netlist, LEF, MMMC, power nets | Design/views/clocks load |
| 01 | `01_floorplan_pins.tcl` | Core/die creation and pin assignment | Valid rows, geometry, pin counts |
| 02 | `02_power_planning.tcl` | VDD/VSS rings, stripes, rails | Power structures created |
| 03 | `03_endcap_tap.tcl` | Detect physical-only cells | TAP/ENDCAP skipped when unavailable |
| 04 | `04_place.tcl` | Placement and legalization | Unplaced 0, overflow 0% |
| 05 | `05_prects.tcl` | Pre-CTS setup/DRV optimization | Setup and DRV clean |
| 06 | `06_cts.tcl` | CCOpt clock-tree synthesis | Propagated clock reports |
| 07 | `07_postcts.tcl` | Post-CTS setup/hold optimization | Setup/hold TNS 0 |
| 08 | `08_route.tcl` | Timing/SI-driven signal routing | Routed design and verification |
| 09 | `09_postroute.tcl` | RC extraction and post-route optimization | Extracted timing closure |
| 10 | `10_filler.tcl` | Tie-cell insertion, legalization, filler insertion | No floating constant input |
| 11 | `11_drc_connectivity.tcl` | Wire optimization and verification | DRC/connectivity 0 |
| 12 | `12_final_timing.tcl` | Targeted ECO, final extraction/timing | Timing and DRV clean |
| 13 | `13_export.tcl` | DEF/GDS/SDC/netlist/checkpoint export | Final artifacts generated |

Each stage writes reports and a local checkpoint. Checkpoints and runtime logs
are excluded from Git because they are generated and tool-version dependent.

## Floorplan and Routing Summary

| Metric | Result |
|---|---:|
| Die box | `(0,0) - (315.4,313.88) um` |
| Core box | `(20.0,20.14) - (295.4,293.74) um` |
| Rows | 160 |
| Ports | 389 |
| Functional utilization | 56.953% |
| Utilization with fillers | 98.727% |
| Total routed wire length | 426,479 um |
| Total vias | 164,726 |
| Antenna violations | 0 |

The power grid uses Metal9/Metal8 rings and upper-metal stripes. Signal/ECO
routing permits Metal1 for legal standard-cell pin access and uses routing
layers through Metal8.

## Final Timing and Verification

| Check | Final result |
|---|---:|
| Setup WNS / TNS | +4.137 ns / 0.000 ns |
| Hold WNS / TNS | +0.021 ns / 0.000 ns |
| Setup/hold violating paths | 0 |
| Max transition violations | 0 |
| Max capacitance violations | 0 |
| DRC violations | 0 |
| Connectivity violations | 0 |
| Floating instance pins | 0 |
| Antenna violations | 0 |

Final closure included:

1. Insertion of `TIEHI LTIEHI` to drive the reset synchronizer constant input
   through `LTIEHI_NET`.
2. Sizing `_23975_` from `NAND4BBXL` to `NAND4BBX1`.
3. Sizing `_23340_` from `NAND3BXL` to `NAND3BX1`.
4. ECO routing, RC re-extraction, timing re-analysis, and final verification.

The ECO script verifies the current instance master before applying a change.
If the synthesis netlist changes, it records a skipped/unexpected-master entry
instead of silently resizing an unrelated cell.

## Reports

Important evidence includes:

```text
reports/01_floorplan_geometry.rpt
reports/02_power_summary.rpt
reports/05_prects/
reports/06_cts/clock_tree.rpt
reports/06_cts/skew_groups.rpt
reports/07_postcts/
reports/09_postroute/
reports/11_verify_drc.rpt
reports/11_verify_connectivity.rpt
reports/12_final/
reports/13_final_summary.rpt
```

Some intermediate reports intentionally show pre-route connectivity or
pre-closure timing violations. They document the baseline and the subsequent
closure process; final acceptance is based on `reports/12_final/` and the final
verification reports.

## Final Outputs

```text
results/def/aes_top_final_10ns.def
results/gds/aes_top_final_10ns.gds
results/netlist/aes_top_postroute_10ns.v
results/sdc/aes_top_final_10ns.sdc
results/spef/aes_top_final_10ns.spef
```

## Limitations

- No compatible TAP/ENDCAP cells were available in the supplied GPDK045 LEF.
- The post-route RC model is not signoff QRC.
- GDS was exported with Innovus internal/default mapping because no foundry
  stream map was supplied.
- The project does not include an IO pad ring.
- Final results are academic implementation evidence, not foundry signoff.
