source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 03_endcap_tap

pd_banner "STAGE 04" "GLOBAL PLACEMENT AND LEGALIZATION"

setPlaceMode \
    -place_global_cong_effort medium \
    -place_global_timing_effort medium \
    -place_global_place_io_pins false

placeDesign
refinePlace

globalNetConnect $PWR_NET \
    -type pgpin \
    -pin VDD \
    -all

globalNetConnect $GND_NET \
    -type pgpin \
    -pin VSS \
    -all

applyGlobalNets

sroute \
    -connect [list corePin floatingStripe] \
    -nets [list $PWR_NET $GND_NET] \
    -allowJogging 1 \
    -allowLayerChange 1

redirect [file join $FLOW_DIR reports 04_place_check.rpt] {
    checkPlace
}

redirect [file join $FLOW_DIR reports 04_place_utilization.rpt] {
    reportDesignUtil
}

redirect [file join $FLOW_DIR reports 04_power_connectivity.rpt] {
    verifyConnectivity \
        -type special \
        -error 100000 \
        -warning 100000
}

pd_save_stage 04_place

puts "STAGE_04_COMPLETE"
