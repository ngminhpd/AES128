# ============================================================
# AES-128 Pre-layout STA using Cadence Innovus 20.10
# ============================================================

set PROJECT_ROOT "/home/minh/Desktop/AES128"

set NETLIST_FILE \
    "$PROJECT_ROOT/flow_rebuild/synthesis/netlist/aes_top_netlist.v"

set LEF_FILE \
    "/home/minh/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045/gsclib045.lef"

set MMMC_FILE \
    "$PROJECT_ROOT/flow_rebuild/sta/inputs/pre_sta_mmmc.tcl"

set REPORT_DIR \
    "$PROJECT_ROOT/flow_rebuild/sta/reports"

file mkdir $REPORT_DIR

puts "============================================================"
puts "AES-128 PRE-LAYOUT STATIC TIMING ANALYSIS"
puts "============================================================"
puts "Top module : aes_top"
puts "Netlist    : $NETLIST_FILE"
puts "LEF        : $LEF_FILE"
puts "MMMC       : $MMMC_FILE"
puts "Reports    : $REPORT_DIR"
puts "============================================================"

# ------------------------------------------------------------
# Check required files
# ------------------------------------------------------------

foreach required_file [list $NETLIST_FILE $LEF_FILE $MMMC_FILE] {
    if {![file exists $required_file]} {
        puts stderr "ERROR: Required file not found:"
        puts stderr $required_file
        exit 1
    }
}

# ------------------------------------------------------------
# Innovus design initialization
# ------------------------------------------------------------

set init_verilog    $NETLIST_FILE
set init_top_cell   aes_top
set init_lef_file   $LEF_FILE
set init_mmmc_file  $MMMC_FILE
set init_pwr_net    VDD
set init_gnd_net    VSS

init_design

puts ""
puts "Design initialization completed."
puts ""

# ------------------------------------------------------------
# Design checks
# ------------------------------------------------------------

redirect -file "$REPORT_DIR/pre_sta_check_design.rpt" {
    checkDesign -all
}

redirect -file "$REPORT_DIR/pre_sta_check_timing.rpt" {
    check_timing
}

redirect -file "$REPORT_DIR/pre_sta_clocks.rpt" {
    report_clocks
}

redirect -file "$REPORT_DIR/pre_sta_analysis_views.rpt" {
    report_analysis_views
}

# ------------------------------------------------------------
# Timing analysis configuration
# ------------------------------------------------------------

setAnalysisMode \
    -analysisType onChipVariation \
    -checkType setup

# Pre-layout design has no extracted interconnect parasitics.
# Use timing graph constructed from Liberty and default RC corner.
set_interactive_constraint_modes CONSTRAINT_PRE_STA

# ------------------------------------------------------------
# Setup analysis
# ------------------------------------------------------------

redirect -file "$REPORT_DIR/pre_sta_setup.rpt" {
    report_timing \
        -late \
        -max_paths 20 \
        -nworst 1 \
        -path_type full_clock
}

redirect -file "$REPORT_DIR/pre_sta_setup_summary.rpt" {
    report_timing \
        -late \
        -max_paths 1 \
        -nworst 1 \
        -path_type summary
}

# ------------------------------------------------------------
# Hold analysis
# ------------------------------------------------------------

redirect -file "$REPORT_DIR/pre_sta_hold.rpt" {
    report_timing \
        -early \
        -max_paths 20 \
        -nworst 1 \
        -path_type full_clock
}

redirect -file "$REPORT_DIR/pre_sta_hold_summary.rpt" {
    report_timing \
        -early \
        -max_paths 1 \
        -nworst 1 \
        -path_type summary
}

# ------------------------------------------------------------
# Violating paths only
# ------------------------------------------------------------

redirect -file "$REPORT_DIR/pre_sta_setup_violations.rpt" {
    report_timing \
        -late \
        -max_paths 100 \
        -nworst 1 \
        -path_type full_clock
}

redirect -file "$REPORT_DIR/pre_sta_hold_violations.rpt" {
    report_timing \
        -early \
        -max_paths 100 \
        -nworst 1 \
        -path_type full_clock
}

# ------------------------------------------------------------
# Timing coverage and constraint checks
# ------------------------------------------------------------

redirect -file "$REPORT_DIR/pre_sta_coverage.rpt" {
    report_analysis_coverage
}

redirect -file "$REPORT_DIR/pre_sta_constraint_summary.rpt" {
    report_constraint -all_violators
}

# ------------------------------------------------------------
# Time-design reports
# ------------------------------------------------------------

file mkdir "$REPORT_DIR/timeDesign"

timeDesign \
    -prePlace \
    -outDir "$REPORT_DIR/timeDesign" \
    -prefix aes_top_pre_sta

# ------------------------------------------------------------
# Save design checkpoint separately
# ------------------------------------------------------------

file mkdir "$PROJECT_ROOT/flow_rebuild/sta/results"

saveDesign \
    "$PROJECT_ROOT/flow_rebuild/sta/results/aes_top_pre_sta.enc"

puts ""
puts "============================================================"
puts "PRE-STA COMPLETED"
puts "Reports generated in:"
puts $REPORT_DIR
puts "============================================================"

exit
