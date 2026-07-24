source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 02_power_planning

pd_banner "STAGE 03" "ENDCAP/TAP INSERTION"

set endcap_cells [pd_available_cells [list *ENDCAP* *BOUNDARY*]]
set tap_cells [pd_available_cells [list *TAP* *WELLTAP* *WELL*]]

set fp [open [file join \
    $FLOW_DIR reports 03_physical_cells.rpt] w]

puts $fp "ENDCAP_CANDIDATES=$endcap_cells"
puts $fp "TAP_CANDIDATES=$tap_cells"

if {[llength $endcap_cells] > 0} {
    set endcap_cell [lindex $endcap_cells 0]
    puts $fp "ENDCAP_ACTION=INSERT"
    puts $fp "ENDCAP_CELL=$endcap_cell"

    setEndCapMode -reset
    setEndCapMode \
        -leftEdge $endcap_cell \
        -rightEdge $endcap_cell
    addEndCap
} else {
    puts $fp "ENDCAP_ACTION=SKIPPED"
    puts $fp "ENDCAP_REASON=No compatible endcap cell in GPDK045 LEF"
}

if {[llength $tap_cells] > 0} {
    set tap_cell [lindex $tap_cells 0]
    puts $fp "TAP_ACTION=INSERT"
    puts $fp "TAP_CELL=$tap_cell"

    addWellTap \
        -cell $tap_cell \
        -cellInterval 25 \
        -prefix WELLTAP
} else {
    puts $fp "TAP_ACTION=SKIPPED"
    puts $fp "TAP_REASON=No compatible tap/well cell in GPDK045 LEF"
}

close $fp
pd_save_stage 03_endcap_tap

puts "STAGE_03_COMPLETE"
