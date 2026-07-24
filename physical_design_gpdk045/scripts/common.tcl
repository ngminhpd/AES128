set SCRIPT_DIR [file dirname [file normalize [info script]]]
set FLOW_DIR [file dirname $SCRIPT_DIR]

source [file join $FLOW_DIR config.tcl]

foreach directory {
    checkpoints
    logs
    reports
    results/def
    results/gds
    results/netlist
    results/sdc
    results/spef
} {
    file mkdir [file join $FLOW_DIR $directory]
}

proc pd_restore_stage {stage_name} {
    global FLOW_DIR TOP_CELL

    if {
        [info exists ::env(AES_PD_IN_MEMORY)] &&
        $::env(AES_PD_IN_MEMORY) eq "1"
    } {
        puts "IN_MEMORY_MODE: restore of $stage_name skipped"
        return
    }

    set checkpoint [file join \
        $FLOW_DIR checkpoints ${stage_name}.enc.dat]

    if {![file isdirectory $checkpoint]} {
        error "Missing checkpoint: $checkpoint"
    }

    restoreDesign $checkpoint $TOP_CELL

    set_analysis_view \
        -setup [list VIEW_SETUP] \
        -hold  [list VIEW_HOLD]
}

proc pd_save_stage {stage_name} {
    global FLOW_DIR

    set checkpoint [file join \
        $FLOW_DIR checkpoints ${stage_name}.enc]

    saveDesign $checkpoint

    set done_file [file join \
        $FLOW_DIR logs ${stage_name}.done]

    set fp [open $done_file w]
    puts $fp "COMPLETE=$stage_name"
    close $fp

    puts "CHECKPOINT_SAVED=$checkpoint"
}

proc pd_available_cells {patterns} {
    set result {}

    foreach pattern $patterns {
        foreach cell [dbGet head.libCells.name $pattern] {
            if {
                $cell ne "" &&
                $cell ne "0x0" &&
                [lsearch -exact $result $cell] < 0
            } {
                lappend result $cell
            }
        }
    }

    return $result
}

proc pd_banner {stage description} {
    puts ""
    puts "============================================================"
    puts "$stage: $description"
    puts "============================================================"
}
