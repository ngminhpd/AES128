source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 08_route

pd_banner "STAGE 09" "POST-ROUTE EXTRACTION AND OPTIMIZATION"

setAnalysisMode \
    -analysisType onChipVariation \
    -cppr both

setNanoRouteMode \
    -routeBottomRoutingLayer $ROUTE_BOTTOM_LAYER
setNanoRouteMode \
    -routeTopRoutingLayer $ROUTE_TOP_LAYER

setExtractRCMode \
    -engine postRoute \
    -effortLevel low

extractRC

set_interactive_constraint_modes {CM_AES}
set_propagated_clock [all_clocks]

setOptMode \
    -fixCap true \
    -fixTran true \
    -fixFanoutLoad true \
    -setupTargetSlack 0.0 \
    -holdTargetSlack 0.0

optDesign -postRoute -setup
optDesign -postRoute -hold

ecoRoute
extractRC

set report_dir [file join $FLOW_DIR reports 09_postroute]
file mkdir $report_dir

timeDesign \
    -postRoute \
    -expandedViews \
    -numPaths 50 \
    -outDir [file join $report_dir setup]

timeDesign \
    -postRoute \
    -hold \
    -expandedViews \
    -numPaths 50 \
    -outDir [file join $report_dir hold]

redirect [file join $report_dir constraints.rpt] {
    report_constraint -all_violators
}

pd_save_stage 09_postroute

puts "STAGE_09_COMPLETE"
