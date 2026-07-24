source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 12_final_timing

pd_banner "STAGE 13" "EXPORT DEF/GDS/SDC/NETLIST/CHECKPOINT"

set result_root [file join $FLOW_DIR results]

defOut \
    -floorplan \
    -netlist \
    -routing \
    [file join $result_root def ${TOP_CELL}_final_10ns.def]

saveNetlist \
    [file join \
        $result_root netlist ${TOP_CELL}_postroute_10ns.v] \
    -excludeLeafCell

write_sdc \
    [file join \
        $result_root sdc ${TOP_CELL}_final_10ns.sdc]

set gds_file [file join \
    $result_root gds ${TOP_CELL}_final_10ns.gds]

puts "WARNING: no foundry stream map is available in sample GPDK045."
puts "WARNING: exporting GDS with Innovus internal/default mapping."

streamOut \
    $gds_file \
    -libName DesignLib \
    -structureName $TOP_CELL \
    -units 2000 \
    -mode ALL

redirect [file join $FLOW_DIR reports 13_final_summary.rpt] {
    checkDesign -all
    reportDesignUtil
    report_clocks
}

pd_save_stage 13_final

puts "STAGE_13_COMPLETE"
