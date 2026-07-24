source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 09_postroute

pd_banner "STAGE 10" "TIE-CELL AND FILLER INSERTION"

set filler_cells [pd_available_cells \
    [list FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1]]
set tie_cells [pd_available_cells \
    [list TIEHI TIELO]]

if {[llength $filler_cells] == 0} {
    error "No filler cells found in the loaded GPDK045 library"
}

if {[llength $tie_cells] > 0} {
    addTieHiLo -cell $tie_cells
    refinePlace

    setNanoRouteMode \
        -routeBottomRoutingLayer $ROUTE_BOTTOM_LAYER
    setNanoRouteMode \
        -routeTopRoutingLayer $ROUTE_TOP_LAYER
    ecoRoute
}

set fp [open [file join \
    $FLOW_DIR reports 10_filler_cells.rpt] w]
puts $fp "FILLER_CELLS=$filler_cells"
puts $fp "TIE_CELLS=$tie_cells"
close $fp

addFiller \
    -cell $filler_cells \
    -prefix FILLER

globalNetConnect $PWR_NET \
    -type pgpin \
    -pin VDD \
    -all

globalNetConnect $GND_NET \
    -type pgpin \
    -pin VSS \
    -all

applyGlobalNets

redirect [file join $FLOW_DIR reports 10_check_place.rpt] {
    checkPlace
}

pd_save_stage 10_filler

puts "STAGE_10_COMPLETE"
