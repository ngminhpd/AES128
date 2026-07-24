# AES-128 GPDK045 physical-design configuration

foreach var {
    PROJECT_ROOT
    TOP_MODULE
    MAX_CPUS
    TECH_LEF
    CELL_LEF
} {
    if {![info exists ::env($var)] || $::env($var) eq ""} {
        error "Required environment variable missing: $var"
    }
}

if {![info exists ::env(AES_PD_FLOW_DIR)]} {
    error "AES_PD_FLOW_DIR is not defined"
}

set PROJECT_ROOT [file normalize $::env(PROJECT_ROOT)]
set FLOW_DIR     [file normalize $::env(AES_PD_FLOW_DIR)]
set TOP_CELL     $::env(TOP_MODULE)

set NETLIST_FILE [file join \
    $PROJECT_ROOT synthesis netlist aes_top_netlist.v]

set MMMC_FILE [file join \
    $PROJECT_ROOT sta mmmc mmmc.tcl]

set LEF_FILES [lsort -unique [list \
    $::env(TECH_LEF) \
    $::env(CELL_LEF)]]

set PWR_NET VDD
set GND_NET VSS

set ROUTE_BOTTOM_LAYER 1
set ROUTE_TOP_LAYER    8

file mkdir [file join $FLOW_DIR logs]
file mkdir [file join $FLOW_DIR reports]
file mkdir [file join $FLOW_DIR checkpoints]

if {[info exists ::env(CORE_UTILIZATION)]} {
    set CORE_UTILIZATION_PCT $::env(CORE_UTILIZATION)
} else {
    set CORE_UTILIZATION_PCT 58
}

if {[info exists ::env(CORE_ASPECT_RATIO)]} {
    set CORE_ASPECT_RATIO $::env(CORE_ASPECT_RATIO)
} else {
    set CORE_ASPECT_RATIO 1.0
}

set CORE_MARGIN 20.0
