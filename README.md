# AES-128 ASIC Design — Synthesis and Pre-layout STA

Repository này lưu trữ phần thiết kế RTL, Logic Synthesis và Pre-layout Static Timing Analysis của lõi mã hóa AES-128.

## Project Scope

Đã hoàn thành:

- RTL Design bằng Verilog HDL
- RTL Verification
- Logic Synthesis bằng Yosys + ABC
- Technology Mapping với thư viện GPDK045
- Pre-layout Static Timing Analysis bằng Cadence Innovus

Chưa thực hiện:

- Floorplanning
- Placement
- Clock Tree Synthesis
- Routing
- Post-layout STA

## Development Environment

- Ubuntu 24.04
- Nix
- Yosys
- ABC
- Cadence Innovus
- GPDK045 Standard Cell Library

## Repository Structure

AES128/
├── rtl/
├── tb/
├── library/
├── synthesis/
│   ├── scripts/
│   ├── netlist/
│   └── reports/
├── sta/
│   ├── scripts/
│   ├── inputs/
│   └── reports/
├── .gitignore
└── README.md

## Logic Synthesis

Flow:

1. RTL Elaboration
2. Hierarchy Check
3. Logic Optimization
4. Technology Mapping
5. Flip-Flop Mapping
6. ABC Timing Optimization
7. Gate-Level Netlist Generation

### Synthesis Results

| Item | Result |
|------|--------|
| Standard Cells | 17,313 |
| Internal Signals | 31,874 |
| Inputs | 650 |
| Outputs | 393 |

Main outputs:

- synthesis/netlist/aes_top_netlist.v
- synthesis/reports/stat.rpt
- synthesis/reports/check.rpt

## Pre-layout Static Timing Analysis

### Setup Timing

| Parameter | Value |
|-----------|-------|
| Clock Period | 10 ns |
| Arrival Time | 8.101 ns |
| Required Time | 9.731 ns |
| Setup Slack | +1.631 ns |

Result:

PASS

### Hold Timing

Worst Hold Slack:

-0.005 ns

Result:

FAIL (Minor Violation)

### Recovery Timing

PASS

### Asynchronous Control

| Type | Count |
|------|------:|
| RN | 392 |
| SN | 1 |

## STA Summary

| Check | Result |
|-------|--------|
| Setup | PASS |
| Hold | FAIL (-0.005 ns) |
| Recovery | PASS |
| RN | 392 |
| SN | 1 |

## Current Status

| Stage | Status |
|------|--------|
| RTL Design | Completed |
| RTL Verification | Completed |
| Logic Synthesis | Completed |
| Pre-layout STA | Completed |
| Physical Design | Not Started |
