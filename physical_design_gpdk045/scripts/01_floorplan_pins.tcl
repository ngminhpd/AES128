set SCRIPT_DIR [file dirname [file normalize [info script]]]
set FLOW_DIR [file dirname $SCRIPT_DIR]

source [file join $FLOW_DIR config.tcl]

set previous_checkpoint [file join \
    $FLOW_DIR checkpoints 00_init_design.enc.dat]

if {![file isdirectory $previous_checkpoint]} {
    error "Missing stage-00 checkpoint: $previous_checkpoint"
}

restoreDesign $previous_checkpoint $TOP_CELL

set_analysis_view \
    -setup [list VIEW_SETUP] \
    -hold  [list VIEW_HOLD]

set core_util [expr {$CORE_UTILIZATION_PCT / 100.0}]

puts "============================================================"
puts "STAGE 01: FLOORPLAN AND PIN ASSIGNMENT"
puts "ASPECT RATIO : $CORE_ASPECT_RATIO"
puts "UTILIZATION  : $core_util"
puts "CORE MARGIN  : $CORE_MARGIN um"
puts "============================================================"

floorPlan \
    -r $CORE_ASPECT_RATIO \
    $core_util \
    $CORE_MARGIN \
    $CORE_MARGIN \
    $CORE_MARGIN \
    $CORE_MARGIN

setPlaceMode -place_global_place_io_pins false

set plaintext_ports \
    [lsort -dictionary [dbGet top.terms.name plaintext*]]

set key_ports \
    [lsort -dictionary [dbGet top.terms.name key*]]

set ciphertext_ports \
    [lsort -dictionary [dbGet top.terms.name ciphertext*]]

if {[llength $plaintext_ports] != 128} {
    error "Expected 128 plaintext pins, found [llength $plaintext_ports]"
}

if {[llength $key_ports] != 128} {
    error "Expected 128 key pins, found [llength $key_ports]"
}

if {[llength $ciphertext_ports] != 128} {
    error "Expected 128 ciphertext pins, found [llength $ciphertext_ports]"
}

set plaintext_left   [lrange $plaintext_ports 0 63]
set plaintext_bottom [lrange $plaintext_ports 64 127]

set key_top    [lrange $key_ports 0 63]
set key_bottom [lrange $key_ports 64 127]

set bottom_pins [concat \
    [list clk rst_n start] \
    $plaintext_bottom \
    $key_bottom]

set right_pins [concat \
    $ciphertext_ports \
    [list busy done]]

editPin \
    -pin $plaintext_left \
    -side Left \
    -layer Metal3 \
    -spreadType SIDE

editPin \
    -pin $key_top \
    -side Top \
    -layer Metal4 \
    -spreadType SIDE

editPin \
    -pin $bottom_pins \
    -side Bottom \
    -layer Metal4 \
    -spreadType SIDE

editPin \
    -pin $right_pins \
    -side Right \
    -layer Metal3 \
    -spreadType SIDE

redirect [file join $FLOW_DIR reports 01_floorplan_check.rpt] {
    checkFPlan
}

redirect [file join $FLOW_DIR reports 01_floorplan_geometry.rpt] {
    puts "DIE_BOX=[dbGet top.fPlan.box]"
    puts "CORE_BOX=[dbGet top.fPlan.coreBox]"
    puts "ROW_COUNT=[llength [dbGet top.fPlan.rows]]"
    puts "TERM_COUNT=[llength [dbGet top.terms.name]]"
    puts "LEFT_PIN_COUNT=[llength $plaintext_left]"
    puts "TOP_PIN_COUNT=[llength $key_top]"
    puts "BOTTOM_PIN_COUNT=[llength $bottom_pins]"
    puts "RIGHT_PIN_COUNT=[llength $right_pins]"
}

set checkpoint [file join \
    $FLOW_DIR checkpoints 01_floorplan_pins.enc]

saveDesign $checkpoint

set done_file [file join \
    $FLOW_DIR logs 01_floorplan_pins.done]

set fp [open $done_file w]
puts $fp "STAGE_01_FLOORPLAN_PINS_COMPLETE"
close $fp

puts "STAGE_01_FLOORPLAN_PINS_COMPLETE"
exit
