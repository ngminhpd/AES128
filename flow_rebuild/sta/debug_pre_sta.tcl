#==============================
# Pre-STA Debug
#==============================

set init_mmmc_file flow_rebuild/sta/inputs/pre_sta_mmmc.tcl

init_design

time_design -prePlace

report_timing \
    -late \
    -max_paths 1 \
    -path_type full_clock \
    > flow_rebuild/sta/reports/pre_sta_setup_full.rpt

report_timing \
    -early \
    -max_paths 1 \
    -path_type full_clock \
    > flow_rebuild/sta/reports/pre_sta_hold_full.rpt

puts "=================================="
puts "Full timing reports generated."
puts "=================================="

# Không exit để có thể thao tác tiếp
