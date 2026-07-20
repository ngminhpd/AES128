# ============================================================
# AES-128 pre-layout STA using Cadence GPDK045
#
# Required environment variables:
#   LIBERTY_FILE
#   LEF_FILE
#
# Optional:
#   CLK_PERIOD_NS
# ============================================================

set project_root [file normalize [file join [file dirname [info script]] ..]]

set liberty_file $::env(LIBERTY_FILE)
set lef_file     $::env(LEF_FILE)

set netlist_file \
    [file join $project_root synthesis netlist aes_top_gpdk045.v]

set sdc_file \
    [file join $project_root constraints aes_top.sdc]

if {![file exists $liberty_file]} {
    error "Liberty file not found: $liberty_file"
}

if {![file exists $lef_file]} {
    error "LEF file not found: $lef_file"
}

if {![file exists $netlist_file]} {
    error "Gate-level netlist not found: $netlist_file"
}

if {![file exists $sdc_file]} {
    error "SDC file not found: $sdc_file"
}

puts "============================================================"
puts "AES-128 GPDK045 pre-layout STA"
puts "Top       : aes_top"
puts "Netlist   : $netlist_file"
puts "Liberty   : $liberty_file"
puts "LEF       : $lef_file"
puts "SDC       : $sdc_file"

if {[info exists ::env(CLK_PERIOD_NS)]} {
    puts "Clock     : $::env(CLK_PERIOD_NS) ns"
} else {
    puts "Clock     : 20.000 ns default"
}

puts "============================================================"

# Load physical cell definitions.
read_lef $lef_file

# Load timing models.
read_liberty $liberty_file

# Load the GPDK045 technology-mapped netlist.
read_verilog $netlist_file
link_design aes_top

# Load timing constraints.
read_sdc $sdc_file

puts "\n================ CHECK SETUP ================"
check_setup

puts "\n================ CLOCKS ================"
report_clocks

puts "\n================ DESIGN AREA ================"
report_design_area

puts "\n================ SETUP TIMING ================"
report_checks \
    -path_delay max \
    -format full_clock_expanded \
    -fields {slew cap input_pins nets fanout} \
    -digits 4 \
    -group_count 10 \
    -endpoint_count 10

puts "\n================ HOLD TIMING ================"
report_checks \
    -path_delay min \
    -format full_clock_expanded \
    -fields {slew cap input_pins nets fanout} \
    -digits 4 \
    -group_count 10 \
    -endpoint_count 10

puts "\n================ WORST SETUP SLACK ================"
report_worst_slack -max

puts "\n================ WORST HOLD SLACK ================"
report_worst_slack -min

puts "\n================ TOTAL NEGATIVE SLACK ================"
report_tns

puts "\n================ UNCONSTRAINED PATHS ================"
report_checks \
    -unconstrained \
    -path_delay max \
    -group_count 10 \
    -endpoint_count 10

puts "\n============================================================"
puts "GPDK045 pre-layout STA completed"
puts "============================================================"
