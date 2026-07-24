source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 05_prects

pd_banner "STAGE 06" "CLOCK-TREE SYNTHESIS"

set report_dir [file join $FLOW_DIR reports 06_cts]
file mkdir $report_dir

set ccopt_spec [file join $report_dir ccopt.spec]
create_ccopt_clock_tree_spec -file $ccopt_spec
source $ccopt_spec

ccopt_design

set_interactive_constraint_modes {CM_AES}
setAnalysisMode \
    -analysisType onChipVariation \
    -cppr both
set_propagated_clock [all_clocks]

redirect [file join $report_dir clock_tree.rpt] {
    report_ccopt_clock_trees
}

redirect [file join $report_dir skew_groups.rpt] {
    report_ccopt_skew_groups
}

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

pd_save_stage 06_cts

puts "STAGE_06_COMPLETE"
