set liberty_file $::env(LIBERTY_FILE)
set tech_lef     $::env(SKY130_TECH_LEF)
set cell_lef     $::env(SKY130_CELL_LEF)

set netlist_file "synthesis/netlist/aes_top_synth.v"
set sdc_file     "sta/aes_top.sdc"

# OpenROAD cần technology trước khi link design.
read_lef $tech_lef
read_lef $cell_lef

# Timing model và gate-level netlist.
read_liberty $liberty_file
read_verilog $netlist_file
link_design aes_top

# Timing constraints.
read_sdc $sdc_file

puts "\n================ CHECK SETUP ================"
check_setup

puts "\n================ DESIGN AREA ================"
report_design_area

puts "\n================ SETUP TIMING ================"
report_checks \
    -path_delay max \
    -fields {slew cap input_pins nets fanout} \
    -digits 4 \
    -group_count 10

puts "\n================ HOLD TIMING ================"
report_checks \
    -path_delay min \
    -fields {slew cap input_pins nets fanout} \
    -digits 4 \
    -group_count 10

puts "\n================ WORST SLACK MAX ================"
report_worst_slack -max

puts "\n================ WORST SLACK MIN ================"
report_worst_slack -min

puts "\n================ TOTAL NEGATIVE SLACK ================"
report_tns
