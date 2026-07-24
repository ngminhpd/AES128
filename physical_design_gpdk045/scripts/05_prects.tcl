source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 04_place

pd_banner "STAGE 05" "PRE-CTS OPTIMIZATION AND TIMING"

setOptMode \
    -fixCap true \
    -fixTran true \
    -fixFanoutLoad true

if {[catch {optDesign -preCTS -drv} drv_message]} {
    puts "WARNING: optDesign -preCTS -drv failed: $drv_message"
    puts "INFO: falling back to optDesign -preCTS"
}

optDesign -preCTS

set report_dir [file join $FLOW_DIR reports 05_prects]
file mkdir $report_dir

timeDesign \
    -preCTS \
    -expandedViews \
    -numPaths 50 \
    -outDir $report_dir

redirect [file join $report_dir constraints.rpt] {
    report_constraint -all_violators
}

redirect [file join $report_dir check_place.rpt] {
    checkPlace
}

redirect [file join $report_dir utilization.rpt] {
    reportDesignUtil
}

pd_save_stage 05_prects

puts "STAGE_05_COMPLETE"
