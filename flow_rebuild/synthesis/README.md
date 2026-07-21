# AES-128 Synthesis (Yosys)

This directory contains the RTL synthesis flow for the AES-128 design using Yosys.

## Tool
- Yosys 0.9
- GPDK045 Standard Cell Library (`typical.lib`)

## Top Module
aes_top

## Inputs
- RTL source files
- Standard cell library (`typical.lib`)

## Run

./run_synthesis.sh

or

yosys scripts/run_synthesis.ys

## Outputs
- netlist/aes_top_netlist.v
- reports/

## Notes
The synthesized netlist generated in this stage is used as the input for the pre-layout Static Timing Analysis (STA).
