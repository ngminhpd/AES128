set SCRIPT_DIR [file dirname [file normalize [info script]]]
set FLOW_DIR [file dirname $SCRIPT_DIR]

source [file join $FLOW_DIR config.tcl]

puts "============================================================"
puts "STAGE 00: INIT DESIGN"
puts "TOP      : $TOP_CELL"
puts "NETLIST  : $NETLIST_FILE"
puts "MMMC     : $MMMC_FILE"
puts "LEF      : $LEF_FILES"
puts "============================================================"

setMultiCpuUsage -localCpu $::env(MAX_CPUS)
setDesignMode -process 45

set init_top_cell $TOP_CELL
set init_verilog $NETLIST_FILE
set init_lef_file $LEF_FILES
set init_mmmc_file $MMMC_FILE
set init_pwr_net $PWR_NET
set init_gnd_net $GND_NET
set init_design_settop 1
set init_assign_buffer 0

init_design

set constraint_modes [all_constraint_modes]
if {[llength $constraint_modes] == 0} {
    error "No constraint mode available after init_design"
}

set_interactive_constraint_modes $constraint_modes

# Physical optimization uses functional setup/hold views.
# Reset recovery/removal views remain defined for dedicated reports.
set_analysis_view \
    -setup [list VIEW_SETUP] \
    -hold  [list VIEW_HOLD]

globalNetConnect $PWR_NET \
    -type pgpin \
    -pin VDD \
    -inst *

globalNetConnect $GND_NET \
    -type pgpin \
    -pin VSS \
    -inst *

redirect [file join $FLOW_DIR reports 00_init_checkDesign.rpt] {
    checkDesign -all
}

redirect [file join $FLOW_DIR reports 00_init_analysis_views.rpt] {
    report_analysis_views
}

redirect [file join $FLOW_DIR reports 00_init_clocks.rpt] {
    report_clocks
}

set checkpoint [file join \
    $FLOW_DIR checkpoints 00_init_design.enc]

saveDesign $checkpoint

set done_file [file join \
    $FLOW_DIR logs 00_init_design.done]

set fp [open $done_file w]
puts $fp "STAGE_00_INIT_DESIGN_COMPLETE"
close $fp

puts "STAGE_00_INIT_DESIGN_COMPLETE"
exit
