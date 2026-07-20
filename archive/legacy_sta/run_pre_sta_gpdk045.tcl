set LIB \
/home/minh/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045/timing/typical.lib


set NETLIST \
synthesis/netlist/aes_top_gpdk045.v


set SDC \
sta/aes_top.sdc


read_liberty $LIB

read_verilog $NETLIST

link_design aes_top

read_sdc $SDC


puts "================ CLOCK ================"
report_clocks


puts "================ SETUP ================"
report_checks \
-path_delay max \
-format full_clock \
-group_count 10


puts "================ HOLD ================"
report_checks \
-path_delay min \
-format full_clock \
-group_count 10


puts "================ SUMMARY ================"

report_worst_slack -max
report_worst_slack -min
report_tns
