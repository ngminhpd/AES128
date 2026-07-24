source [file join [file dirname [file normalize [info script]]] common.tcl]

pd_restore_stage 10_filler

pd_banner "STAGE 11" "DRC AND CONNECTIVITY"

routeDesign -wireOpt

redirect [file join $FLOW_DIR reports 11_verify_drc.rpt] {
    verify_drc
}

redirect [file join $FLOW_DIR reports 11_verify_connectivity.rpt] {
    verifyConnectivity \
        -type all \
        -error 100000 \
        -warning 100000
}

pd_save_stage 11_drc_connectivity

puts "STAGE_11_COMPLETE"
