# ============================================================
# AES-128 pre-layout timing constraints
# Clock period is provided through CLK_PERIOD_NS.
# ============================================================

# ------------------------------------------------------------
# Clock-period configuration
# ------------------------------------------------------------
if {[info exists ::env(CLK_PERIOD_NS)]} {
    set CLK_PERIOD $::env(CLK_PERIOD_NS)
} else {
    set CLK_PERIOD 16.000
}

set HALF_PERIOD [expr {$CLK_PERIOD / 2.0}]

# ------------------------------------------------------------
# Primary clock
# ------------------------------------------------------------
create_clock \
    -name AES_CLK \
    -period $CLK_PERIOD \
    -waveform [list 0.000 $HALF_PERIOD] \
    [get_ports clk]

# Pre-layout clock model:
# clock is ideal because CTS has not been performed.
set_clock_uncertainty 0.100 [get_clocks AES_CLK]
set_clock_transition  0.100 [get_clocks AES_CLK]

# ------------------------------------------------------------
# Input constraints
# ------------------------------------------------------------
# Apply input delay only to synchronous functional inputs.
# clk and asynchronous reset rst_n are excluded.
set DATA_INPUTS \
    [remove_from_collection \
        [all_inputs] \
        [get_ports {clk rst_n}]]

set_input_delay \
    2.000 \
    -clock AES_CLK \
    $DATA_INPUTS

# INPUT_DRIVER_CELL and INPUT_DRIVER_PIN are applied by
# sta/scripts/prelayout_sta.tcl after validating that the cell
# and pin exist in the selected GPDK045 Liberty library.

# ------------------------------------------------------------
# Output constraints
# ------------------------------------------------------------
set_output_delay \
    2.000 \
    -clock AES_CLK \
    [all_outputs]

set_load 0.050 [all_outputs]

# ------------------------------------------------------------
# Reset policy
# ------------------------------------------------------------
# rst_n asynchronously resets only the two reset-synchronizer flops.
# All functional AES registers use rst_core_n as a synchronous reset.
#
# Functional STA analyzes the normal operating mode after external reset has
# been released.  Reset-release safety is provided structurally by the
# two-stage synchronizer and checked by scripts/check_reset_sync.sh.
# Reset release is analyzed in this dedicated constraint mode.
set_input_delay 2.000 -clock AES_CLK [get_ports rst_n]
