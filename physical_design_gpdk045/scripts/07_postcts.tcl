source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 06_cts

pd_banner "STAGE 07" "POST-CTS SETUP/HOLD OPTIMIZATION"

setAnalysisMode \
    -analysisType onChipVariation \
    -cppr both

set_interactive_constraint_modes {CM_AES}
set_propagated_clock [all_clocks]

setOptMode \
    -fixCap true \
    -fixTran true \
    -fixFanoutLoad true \
    -setupTargetSlack 0.0 \
    -holdTargetSlack 0.0

optDesign -postCTS -setup
optDesign -postCTS -hold

set report_dir [file join $FLOW_DIR reports 07_postcts]
file mkdir $report_dir

timeDesign \
    -postCTS \
    -expandedViews \
    -numPaths 50 \
    -outDir [file join $report_dir setup]

timeDesign \
    -postCTS \
    -hold \
    -expandedViews \
    -numPaths 50 \
    -outDir [file join $report_dir hold]

redirect [file join $report_dir check_place.rpt] {
    checkPlace
}

pd_save_stage 07_postcts

puts "STAGE_07_COMPLETE"
