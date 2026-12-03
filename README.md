# AES-128 ASIC RTL-to-GDSII

> **FOR ACADEMIC PURPOSES ONLY** — Academic implementation of an AES-128 encryption core from synthesizable Verilog RTL through physical design and GDSII export using Yosys, Cadence Innovus 20.10, and the educational GPDK045 standard-cell library.

The primary implementation target is a **10 ns clock period (100 MHz)**. This repository is intended as a reproducible Physical Design internship portfolio project, not as a foundry-signoff tapeout.

<p align="center">
  <img src="docs/images/final_routed_layout.png" alt="AES-128 Final Routed Layout in Cadence Innovus" width="760">
  <br>
  <em>Final routed AES-128 layout in Cadence Innovus 20.10 (Die: 315.40 × 313.88 µm, Core: 275.40 × 273.60 µm, M1–M7 signal routing, M8/M9 power grid, 0 DRC / 0 connectivity violations).</em>
</p>

## Architecture & Design Specifications

| Parameter | Specification |
|---|---|
| Algorithm | AES-128 Encryption (NIST FIPS-197 compliant) |
| Data / Key Width | 128-bit plaintext, 128-bit key, 128-bit ciphertext |
| Architecture | Iterative single-round datapath (reused across 10 rounds; 16 parallel S-boxes in `SubBytes`, 4 in `KeyExpansion`) |
| Latency | 11 clock cycles per 128-bit block (Initial AddRoundKey + 9 full rounds + 1 final round without MixColumns) |
| Reset Strategy | External async-assert `rst_n` through a 2-stage synchronizer (`rst_sync_ff`) driving synchronous core reset (`rst_core_n`) |
| Target Clock | 10.000 ns (100 MHz) |
| Standard-Cell Library | Educational GPDK045 (`slow.lib` / `fast.lib` / `gsclib045.lef`) |
| Toolchain | Icarus Verilog, GTKWave, Yosys + ABC, Cadence Innovus 20.10 |

## Final Status

| Stage | Result |
|---|---|
| RTL design and unit/top verification | PASS |
| Logic synthesis and technology mapping (Yosys + ABC) | PASS |
| Post-synthesis gate-level simulation | PASS |
| Pre-layout MMMC STA | Baseline characterized |
| Floorplan, pin assignment, and power planning | PASS |
| Placement and pre-CTS optimization | PASS |
| Clock-tree synthesis (CCOpt) | PASS |
| Post-CTS setup/hold optimization | PASS |
| Signal routing and post-route optimization | PASS |
| Tie-cell and filler insertion | PASS |
| Final timing (OCV + CPPR) and DRV closure | PASS |
| Innovus DRC and connectivity verification | PASS |
| Post-route gate-level functional simulation | PASS |
| DEF / GDS / SDC / SPEF / netlist / checkpoint export | PASS |

## Key Results

| Metric | Result |
|---|---:|
| Target clock period | 10.000 ns (100 MHz) |
| Die / Core area | `315.40 × 313.88 µm` / `275.40 × 273.60 µm` |
| Standard-cell rows / I/O ports | 160 rows / 389 ports |
| Mapped synthesis cells | 17,179 (incl. 395 FFs) |
| Final placed instances (incl. fillers) | 42,383 (0 unplaced) |
| Functional standard-cell utilization | 56.953% |
| Placement density (including fillers) | 98.727% |
| Clock tree (CCOpt) | 395 sinks, 7 buffers, ~35 ps skew |
| Total routed wire length / Vias | 426,479 µm (M1–M7) / 164,726 vias |
| Final post-route setup WNS / TNS | +4.137 ns / 0.000 ns |
| Final post-route hold WNS / TNS | +0.021 ns / 0.000 ns |
| Final timing violating paths | 0 |
| Max-transition / max-capacitance violations | 0 / 0 |
| Final DRC / connectivity violations | 0 / 0 |
| Floating instance pins / Antenna violations | 0 / 0 |

## Functional Verification (RTL & Post-Route GLS)

Both RTL simulation and post-route gate-level functional simulation (`aes_top_postroute_10ns.v` with `gpdk045_cells_func.v`) are verified against the **NIST FIPS-197 Appendix C.1** standard test vector (as well as corner and randomized vectors):

- **Plaintext:** `00112233445566778899aabbccddeeff`
- **Key:** `000102030405060708090a0b0c0d0e0f`
- **Expected & Observed Ciphertext:** `69c4e0d86a7b0430d8cdb78070b4c55a`

<p align="center">
  <img src="docs/images/rtl_waveform_gtkwave.png" alt="RTL Simulation Waveform in GTKWave" width="880">
  <br>
  <em>RTL simulation waveform (GTKWave) showing FSM progression across rounds 1–10 and ciphertext match against FIPS-197.</em>
</p>

<p align="center">
  <img src="docs/images/post_route_gls_gtkwave.png" alt="Post-Route Gate-Level Functional Simulation in GTKWave" width="820">
  <br>
  <em>Post-route gate-level functional simulation of <code>aes_top_postroute_10ns.v</code> confirming logic equivalence after CTS, routing, tie/filler insertion, and ECO.</em>
</p>

## Physical Design Flow & Layout Gallery

Physical Design in Cadence Innovus 20.10 is structured into 14 independently restorable stages (`00` through `13`), with per-stage reports and checkpoints. See [`physical_design_gpdk045/README.md`](physical_design_gpdk045/README.md) for full stage-by-stage technical details.

<p align="center">
  <img src="docs/images/pd_flow_00_13.png" alt="AES-128 Physical Design Stage Flow 00 to 13" width="600">
  <br>
  <em>Stage-by-stage Cadence Innovus implementation flow (Stages 00–13).</em>
</p>

| Floorplan & Pin Assignment (Stage 01) | Power Grid Planning (Stage 02) |
| :---: | :---: |
| ![Stage 01 Floorplan](docs/images/floorplan_stage01.png)<br>*160 rows, 389 I/O pins (L:64, T:64, B:131, R:130)* | ![Stage 02 Power Grid](docs/images/power_grid_stage02.png)<br>*VDD/VSS rings, stripes, rails (17,957 special wires)* |
| **Power Grid Detail (Stage 02 Zoom)** | **Standard-Cell Placement (Stage 04)** |
| ![Stage 02 Power Grid Zoom](docs/images/power_grid_zoom.png)<br>*Upper-metal stripes and standard-cell M1 power rails* | ![Stage 04 Placement](docs/images/placement_stage04.png)<br>*17,179 mapped cells placed, 0 unplaced, 57.97% density* |
| **Placement Row Detail (Stage 04 Zoom)** | **Clock Tree Skew Group Summary (Stage 06)** |
| ![Stage 04 Placement Zoom](docs/images/placement_zoom.png)<br>*Legalized standard cells aligned to VDD/VSS rails* | ![Stage 06 CTS Skew Summary](docs/images/cts_skew_summary.png)<br>*CCOpt: 395 sinks, 7 clock buffers, 35 ps skew* |

## Timing Closure, ECO & Signoff Checks

<p align="center">
  <img src="docs/images/timing_progression.png" alt="AES-128 Setup and Hold WNS Progression Across Flow" width="840">
  <br>
  <em>Setup and Hold WNS progression from Pre-layout STA through Final Post-Route STA (T<sub>clk</sub> = 10 ns).</em>
</p>

Key closure actions applied across the flow:

1. **Reset Synchronizer Hold Closure (Stage 07):** A structural hold violation (`-0.036 ns` immediately post-CTS) on the back-to-back reset synchronizer path `_33579_/Q → _33580_/D` was resolved by inserting delay cell `DLY1X1` (`FE_PHC1227_rst_sync_ff_0`, `+0.053 ns`), bringing hold slack to `+0.017 ns` post-CTS and `+0.021 ns` final without setup regression.
2. **Explicit Tie-Cell Insertion (Stage 10):** Inserted `TIEHI` (`LTIEHI`) driving `_33579_/D` via `LTIEHI_NET` so no constant gate input connects directly to power rails.
3. **Targeted Post-Route DRV ECO (Stage 12):** Two weak `XL` drivers causing final max-transition violations were upsized, followed by incremental `ecoRoute`, RC re-extraction, and full timing/DRC/connectivity re-verification:
   - `_23975_`: `NAND4BBXL` → `NAND4BBX1`
   - `_23340_`: `NAND3BXL` → `NAND3BX1`

| Final Post-Route Setup Timing (`VIEW_SETUP`) | Final Post-Route Hold Timing (`VIEW_HOLD`) |
| :---: | :---: |
| ![Final Setup Timing](docs/images/final_setup_timing.png)<br>*Setup WNS: +4.137 ns, TNS: 0.000 ns, 0 DRV violations* | ![Final Hold Timing](docs/images/final_hold_timing.png)<br>*Hold WNS: +0.021 ns, TNS: 0.000 ns, 0 violating paths* |
| **Innovus DRC Verification (`verify_drc`)** | **Final Connectivity Verification (`verifyConnectivity`)** |
| ![Verify DRC](docs/images/verify_drc.png)<br>*16/16 sub-areas verified — 0 DRC violations* | ![Verify Connectivity](docs/images/verify_connectivity.png)<br>*All nets verified after ECO/tie fix — 0 violations, 0 warnings* |

## Repository Structure

```text
AES128/
├── rtl/                       # AES-128 synthesizable RTL (9 Verilog modules)
├── tb/                        # RTL unit and top-level self-checking testbenches
├── library/verilog/           # Functional GPDK045 standard-cell models
├── constraints/               # Functional and reset SDC files
├── synthesis/                 # Yosys scripts, mapped netlist, synthesis/GLS reports
├── sta/                       # Pre-layout MMMC STA scripts and reports
├── physical_design_gpdk045/   # Innovus stage scripts (00–13), reports, final results
├── docs/images/               # Simulation waveforms, layout views, and timing charts
├── config/                    # Project-wide environment configuration
└── scripts/                   # RTL, synthesis, GLS, and STA launch scripts
```

## Main Flow

1. Verify AES-128 RTL and unit testbenches against FIPS-197 vectors.
2. Synthesize and map `aes_top` to GPDK045 standard cells (Yosys + ABC `-D 10000`).
3. Run post-synthesis gate-level simulation.
4. Characterize the pre-layout setup, hold, reset, and DRV baseline.
5. Initialize Innovus with slow/setup and fast/hold MMMC views.
6. Build the floorplan, pin assignment, and VDD/VSS power grid.
7. Place and optimize standard cells.
8. Build and optimize the propagated clock tree (CCOpt).
9. Route signals (M1–M7), extract parasitics, and close setup/hold/DRV with OCV + CPPR.
10. Insert tie/filler cells, apply targeted ECOs, verify DRC/connectivity/post-route GLS, and export final deliverables.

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

Run Physical Design stage by stage:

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
├── def/aes_top_final_10ns.def       # Floorplan, placement, power grid, routed geometry
├── gds/aes_top_final_10ns.gds       # Stream-out layout (Innovus default mapping)
├── netlist/aes_top_postroute_10ns.v # Post-route netlist after CTS, tie insertion, and ECO
├── sdc/aes_top_final_10ns.sdc       # Exported final timing constraints
└── spef/aes_top_final_10ns.spef     # Post-route extracted parasitic R/C
```

DEF, GDS, and SPEF are stored with Git LFS. Innovus checkpoints, runtime logs, and local Word reports (`*.docx`) are intentionally excluded from version control.

## Scope and Limitations

- **Educational PDK:** GPDK045 is a generic/educational library, not a foundry manufacturing PDK.
- **Physical-only cells:** No compatible TAP/ENDCAP cells were available in the supplied GPDK045 LEF.
- **Parasitic extraction:** No signoff QRC technology/cap-table file was supplied; Innovus used internally generated low-effort post-route RC extraction.
- **GDS stream-out & LVS:** No foundry stream-out map or external LVS rule deck was supplied; GDS uses Innovus default mapping, and Innovus `verify_drc`/`verifyConnectivity` do not replace foundry DRC/LVS signoff.
- **Post-route GLS:** The supplied standard-cell Verilog model lacks `specify` timing arcs, so post-route simulation verifies functional equivalence rather than SDF back-annotated timing.
- **Signoff scope:** Power/IR-drop/EM analysis, AOCV/POCV, DFT/scan insertion, and an IO pad ring are outside this academic core-level flow.

The exported GDS and reported timing therefore demonstrate a complete academic RTL-to-GDSII implementation flow, not manufacturing signoff.
