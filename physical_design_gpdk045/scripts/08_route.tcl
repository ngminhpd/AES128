source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 07_postcts

pd_banner "STAGE 08" "SIGNAL ROUTING"

setNanoRouteMode -routeWithTimingDriven true
setNanoRouteMode -routeWithSiDriven true
setNanoRouteMode -routeBottomRoutingLayer $ROUTE_BOTTOM_LAYER
setNanoRouteMode -routeTopRoutingLayer $ROUTE_TOP_LAYER

routeDesign

redirect [file join $FLOW_DIR reports 08_route_drc.rpt] {
    verify_drc
}

redirect [file join $FLOW_DIR reports 08_route_connectivity.rpt] {
    verifyConnectivity \
        -type all \
        -error 100000 \
        -warning 100000
}

pd_save_stage 08_route

puts "STAGE_08_COMPLETE"
