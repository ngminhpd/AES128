# AES-128 Physical Design using GPDK045

This directory contains the Physical Design implementation of the AES-128 Encryption Core.

## Design Information

- Top module: `aes_top`
- Clock port: `clk`
- Clock period: 20 ns
- Physical Design tool: Cadence Innovus 20.10
- Synthesis tool: Yosys 0.9
- Technology library: GPDK045

## Physical Design Flow

1. Logic synthesis
2. Design import
3. Floorplanning
4. Placement
5. Pre-CTS optimization
6. Clock Tree Synthesis
7. Post-CTS optimization
8. Power planning
9. Signal routing
10. Post-route timing analysis
11. DEF, netlist and GDSII export

## Final Results

- Post-route WNS: +14.696 ns
- Post-route TNS: 0 ns
- Setup violating paths: 0
- Final placement density: approximately 53.17%
- Final GDS database unit: 2000 DBU/um

This Physical Design flow uses GPDK045. Sky130 is not used in the final Innovus implementation.
