source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 11_drc_connectivity

pd_banner "STAGE 12" "FINAL TIMING AND EXTRACTION"

setAnalysisMode \
    -analysisType onChipVariation \
    -cppr both

setNanoRouteMode \
    -routeBottomRoutingLayer $ROUTE_BOTTOM_LAYER
setNanoRouteMode \
    -routeTopRoutingLayer $ROUTE_TOP_LAYER

set eco_report [file join \
    $FLOW_DIR reports 12_final_drv_eco.rpt]
set eco_fp [open $eco_report w]

foreach eco_change {
    {_23975_ NAND4BBXL NAND4BBX1}
    {_23340_ NAND3BXL  NAND3BX1}
} {
    lassign $eco_change inst_name old_master new_master
    set inst_ptr [dbGet -p top.insts.name $inst_name]

    if {$inst_ptr eq "" || $inst_ptr eq "0x0"} {
        puts $eco_fp "SKIP $inst_name: instance not found"
        continue
    }

    set current_master [dbGet $inst_ptr.cell.name]

    if {$current_master eq $old_master} {
        ecoChangeCell \
            -inst $inst_name \
            -cell $new_master
        puts $eco_fp \
            "APPLIED $inst_name: $old_master -> $new_master"
    } elseif {$current_master eq $new_master} {
        puts $eco_fp \
            "ALREADY_APPLIED $inst_name: $new_master"
    } else {
        puts $eco_fp \
            "SKIP $inst_name: unexpected master $current_master"
    }
}

close $eco_fp
ecoRoute

set_interactive_constraint_modes {CM_AES}
set_propagated_clock [all_clocks]

setExtractRCMode \
    -engine postRoute \
    -effortLevel low

extractRC

set report_dir [file join $FLOW_DIR reports 12_final]
file mkdir $report_dir

timeDesign \
    -postRoute \
    -expandedViews \
    -numPaths 100 \
    -outDir [file join $report_dir setup]

timeDesign \
    -postRoute \
    -hold \
    -expandedViews \
    -numPaths 100 \
    -outDir [file join $report_dir hold]

redirect [file join $report_dir setup_paths.rpt] {
    report_timing \
        -view VIEW_SETUP \
        -late \
        -max_paths 100 \
        -path_type full_clock
}

redirect [file join $report_dir hold_paths.rpt] {
    report_timing \
        -view VIEW_HOLD \
        -early \
        -max_paths 100 \
        -path_type full_clock
}

redirect [file join $report_dir reset_recovery.rpt] {
    report_timing \
        -view VIEW_RESET_RECOVERY \
        -late \
        -from [get_ports $::env(RESET_PORT)] \
        -max_paths 20 \
        -path_type full_clock
}

redirect [file join $report_dir reset_removal.rpt] {
    report_timing \
        -view VIEW_RESET_REMOVAL \
        -early \
        -from [get_ports $::env(RESET_PORT)] \
        -max_paths 20 \
        -path_type full_clock
}

redirect [file join $report_dir constraints.rpt] {
    report_constraint -all_violators
}

redirect [file join $report_dir drc.rpt] {
    verify_drc
}

redirect [file join $report_dir connectivity.rpt] {
    verifyConnectivity \
        -type all \
        -error 100000 \
        -warning 100000
}

rcOut \
    -spef [file join \
        $FLOW_DIR results spef ${TOP_CELL}_final_10ns.spef]

pd_save_stage 12_final_timing

puts "STAGE_12_COMPLETE"
