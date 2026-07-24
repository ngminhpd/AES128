set SCRIPT_DIR [file dirname [file normalize [info script]]]
set FLOW_DIR [file dirname $SCRIPT_DIR]

source [file join $FLOW_DIR config.tcl]

set previous_checkpoint [file join \
    $FLOW_DIR checkpoints 01_floorplan_pins.enc.dat]

if {![file isdirectory $previous_checkpoint]} {
    error "Missing stage-01 checkpoint: $previous_checkpoint"
}

restoreDesign $previous_checkpoint $TOP_CELL

set_analysis_view \
    -setup [list VIEW_SETUP] \
    -hold  [list VIEW_HOLD]

puts "============================================================"
puts "STAGE 02: POWER PLANNING"
puts "POWER/GROUND : $PWR_NET / $GND_NET"
puts "RING         : Metal9 horizontal, Metal8 vertical"
puts "STRIPES      : Metal8 vertical, Metal9 horizontal"
puts "============================================================"

globalNetConnect $PWR_NET \
    -type pgpin \
    -pin VDD \
    -all

globalNetConnect $GND_NET \
    -type pgpin \
    -pin VSS \
    -all

applyGlobalNets

addRing \
    -nets [list $PWR_NET $GND_NET] \
    -type core_rings \
    -follow core \
    -layer [list \
        top Metal9 \
        bottom Metal9 \
        left Metal8 \
        right Metal8] \
    -width 2.0 \
    -spacing 1.0 \
    -offset 2.0

addStripe \
    -nets [list $PWR_NET $GND_NET] \
    -layer Metal8 \
    -direction vertical \
    -width 1.2 \
    -spacing 0.8 \
    -set_to_set_distance 40.0 \
    -start_from left \
    -start_offset 10.0

addStripe \
    -nets [list $PWR_NET $GND_NET] \
    -layer Metal9 \
    -direction horizontal \
    -width 1.2 \
    -spacing 0.8 \
    -set_to_set_distance 40.0 \
    -start_from bottom \
    -start_offset 10.0

sroute \
    -connect [list corePin floatingStripe] \
    -nets [list $PWR_NET $GND_NET] \
    -allowJogging 1 \
    -allowLayerChange 1

redirect [file join $FLOW_DIR reports 02_power_connectivity.rpt] {
    puts "Connectivity verification deferred until standard cells are placed."
    puts "Power ring, stripes, rails, and global-net connections were created."
}

redirect [file join $FLOW_DIR reports 02_power_summary.rpt] {
    puts "POWER_NET=$PWR_NET"
    puts "GROUND_NET=$GND_NET"
    puts "DIE_BOX=[dbGet top.fPlan.box]"
    puts "CORE_BOX=[dbGet top.fPlan.coreBox]"
    puts "SPECIAL_WIRE_COUNT=[llength [dbGet top.nets.sWires]]"
}

set checkpoint [file join \
    $FLOW_DIR checkpoints 02_power_planning.enc]

saveDesign $checkpoint

set done_file [file join \
    $FLOW_DIR logs 02_power_planning.done]

set fp [open $done_file w]
puts $fp "STAGE_02_POWER_PLANNING_COMPLETE"
close $fp

puts "STAGE_02_POWER_PLANNING_COMPLETE"
exit
