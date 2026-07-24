# >>> AES128 AUTO ENV CHECK BEGIN >>>
# ============================================================
# Required environment-variable checks
# ============================================================

set required_env_vars {
    PROJECT_ROOT
    TOP_MODULE
    CLOCK_PORT
    RESET_PORT
    MAX_CPUS
    SLOW_LIB
    FAST_LIB
    TECH_LEF
    CELL_LEF
}

foreach var_name $required_env_vars {
    if {![info exists ::env($var_name)]} {
        error "Required environment variable is not defined: $var_name"
    }

    if {$::env($var_name) eq ""} {
        error "Required environment variable is empty: $var_name"
    }
}

if {![string is integer -strict $::env(MAX_CPUS)]} {
    error "MAX_CPUS must be an integer, got: $::env(MAX_CPUS)"
}

if {$::env(MAX_CPUS) < 1} {
    error "MAX_CPUS must be greater than zero"
}

setMultiCpuUsage -localCpu $::env(MAX_CPUS)

puts "============================================================"
puts "AES-128 pre-layout STA"
puts "============================================================"
puts "PROJECT_ROOT : $::env(PROJECT_ROOT)"
puts "TOP_MODULE   : $::env(TOP_MODULE)"
puts "CLOCK_PORT   : $::env(CLOCK_PORT)"
puts "RESET_PORT   : $::env(RESET_PORT)"
puts "MAX_CPUS     : $::env(MAX_CPUS)"
puts "SLOW_LIB     : $::env(SLOW_LIB)"
puts "FAST_LIB     : $::env(FAST_LIB)"
puts "TECH_LEF     : $::env(TECH_LEF)"
puts "CELL_LEF     : $::env(CELL_LEF)"
puts "============================================================"
# <<< AES128 AUTO ENV CHECK END <<<

setMultiCpuUsage -localCpu $::env(MAX_CPUS)

set init_top_cell $::env(TOP_MODULE)
set init_verilog synthesis/netlist/aes_top_netlist.v
set init_mmmc_file sta/mmmc/mmmc.tcl

set init_lef_file [lsort -unique [list \
    $::env(TECH_LEF) \
    $::env(CELL_LEF) \
]]

set init_pwr_net VDD
set init_gnd_net VSS


puts "INFO: Setting Innovus design process to 45nm"

puts "INFO: Setting Innovus Design Mode to 45nm"
setDesignMode -process 45

init_design
# all_constraint_modes trả về danh sách tên mode, ví dụ CM_AES.
set constraint_modes [all_constraint_modes]

if {[llength $constraint_modes] == 0} {
    error "No MMMC constraint mode found after init_design"
}

puts "Available constraint modes: $constraint_modes"
set_interactive_constraint_modes $constraint_modes

if {$::env(INPUT_DRIVER_CELL) eq "" || $::env(INPUT_DRIVER_PIN) eq ""} {
    error "Set INPUT_DRIVER_CELL and INPUT_DRIVER_PIN in config/project.env"
}

set excluded_inputs [get_ports [list \
    $::env(CLOCK_PORT) \
    $::env(RESET_PORT) \
]]

set DATA_INPUTS [remove_from_collection \
    [all_inputs] \
    $excluded_inputs \
]

if {[sizeof_collection $DATA_INPUTS] > 0} {
    puts "Applying input driver $::env(INPUT_DRIVER_CELL)/$::env(INPUT_DRIVER_PIN)"

    set_driving_cell \
        -lib_cell $::env(INPUT_DRIVER_CELL) \
        -pin $::env(INPUT_DRIVER_PIN) \
        $DATA_INPUTS
}

file mkdir sta/reports
file mkdir sta/checkpoints

redirect sta/reports/analysis_views.rpt {
    report_analysis_views
}

redirect sta/reports/constraints.rpt {
    report_clocks
    report_case_analysis
}
redirect sta/reports/check_timing.rpt {
    check_timing -verbose
}

redirect sta/reports/setup.rpt {
    report_timing \
        -view VIEW_SETUP \
        -late \
        -max_paths 20 \
        -path_type full_clock
}

redirect sta/reports/hold.rpt {
    report_timing \
        -view VIEW_HOLD \
        -early \
        -max_paths 20 \
        -path_type full_clock
}

redirect sta/reports/setup_summary.rpt {
    report_constraint \
        -view VIEW_SETUP \
        -late \
        -all_violators
}

redirect sta/reports/hold_summary.rpt {
    report_constraint \
        -view VIEW_HOLD \
        -early \
        -all_violators
}

redirect sta/reports/drv.rpt {
    report_constraint \
        -view VIEW_SETUP \
        -all_violators
}

redirect sta/reports/reset_recovery.rpt {
    report_timing \
        -view VIEW_RESET_RECOVERY \
        -check_type recovery \
        -max_paths 20 \
        -path_type full_clock
}

redirect sta/reports/reset_removal.rpt {
    report_timing \
        -view VIEW_RESET_REMOVAL \
        -early \
        -from [get_ports $::env(RESET_PORT)] \
        -max_paths 20 \
        -path_type full_clock
}

# >>> AES128 AUTO COMPLETION BLOCK BEGIN >>>
# ------------------------------------------------------------
# Save pre-layout STA checkpoint
# ------------------------------------------------------------
file mkdir [file join $::env(PROJECT_ROOT) sta checkpoints]

saveDesign \
    [file join \
        $::env(PROJECT_ROOT) \
        sta \
        checkpoints \
        prelayout_sta.enc]

# ------------------------------------------------------------
# Create completion marker for the shell wrapper
# ------------------------------------------------------------
file mkdir [file join $::env(PROJECT_ROOT) sta logs]

set done_file \
    [file join $::env(PROJECT_ROOT) sta logs prelayout_sta.done]

set fp [open $done_file "w"]
puts $fp "PRELAYOUT_STA_COMPLETE"
close $fp

puts "PRELAYOUT_STA_COMPLETE"
# <<< AES128 AUTO COMPLETION BLOCK END <<<

exit
