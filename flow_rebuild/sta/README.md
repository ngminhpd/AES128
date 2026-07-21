# AES-128 Pre-layout Static Timing Analysis

This directory contains the pre-layout Static Timing Analysis (STA) flow using Cadence Innovus.

## Tool
- Cadence Innovus 20.10
- GPDK045 Standard Cell Library

## Inputs
- Synthesized netlist
- typical.lib
- aes_top_pre_sta.sdc
- pre_sta_mmmc.tcl

## Run

./run_pre_sta.sh

The script automatically:
- Starts the Cadence license server (if required)
- Configures the environment
- Launches Innovus
- Generates timing reports

## Reports

Generated reports are stored in:

reports/

## Clock Sweep

| Clock | Frequency | Setup |
|-------:|----------:|:------|
|20 ns|50 MHz|PASS|
|15 ns*|66.67 MHz|Estimated PASS|
|10 ns|100 MHz|PASS|
|9 ns|111.11 MHz|PASS|
|8 ns|125 MHz|FAIL|

*15 ns is estimated by linear interpolation and was not verified by an additional STA run.

The selected operating frequency for the subsequent physical design stage is:

**100 MHz (10 ns clock period)**

## Notes

Pre-layout STA is performed before placement and routing.

A small hold violation is expected because clock tree synthesis (CTS) and routing have not yet been applied.
