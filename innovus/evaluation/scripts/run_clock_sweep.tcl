###########################################################################
#
# run_clock_sweep.tcl
#
# AES-128 post-route clock sweep and timing summary
#
# Tool:
#   Cadence Innovus 20.10
#
# Input database:
#   The final Innovus database must already be restored before this script
#   is sourced.
#
# Outputs:
#
#   innovus/evaluation/reports/<period>ns/
#       clock.rpt
#       setup.rpt
#       hold.rpt
#
#   innovus/evaluation/results/summary.csv
#
# This script does not save or overwrite the Innovus design database.
# Interactive clock constraints are removed after every test and again
# when the sweep completes.
#
###########################################################################


###########################################################################
# User configuration
###########################################################################

set CLOCK_NAME "clk"
set CLOCK_PORT "clk"

set SETUP_VIEW "VIEW_SETUP"
set HOLD_VIEW  "VIEW_HOLD"

set PERIOD_LIST {
    25
    20
    15
    12
    10
    8
    6
    5
    4
    3
    2.5
    2
}


###########################################################################
# Determine project paths from the location of this script
###########################################################################

set SCRIPT_FILE [file normalize [info script]]
set SCRIPT_DIR  [file dirname $SCRIPT_FILE]

# SCRIPT_DIR:
#   <project>/innovus/evaluation/scripts
#
# EVALUATION_ROOT:
#   <project>/innovus/evaluation

set EVALUATION_ROOT [file normalize [file join $SCRIPT_DIR ".."]]

set REPORT_ROOT [file join $EVALUATION_ROOT "reports"]
set RESULT_ROOT [file join $EVALUATION_ROOT "results"]

set SUMMARY_FILE [file join $RESULT_ROOT "summary.csv"]
set RUN_LOG_FILE [file join $RESULT_ROOT "clock_sweep.log"]

file mkdir $REPORT_ROOT
file mkdir $RESULT_ROOT


###########################################################################
# Utility procedure: print to terminal and run log
###########################################################################

proc log_message {message} {
    global RUN_LOG_HANDLE

    puts $message
    puts $RUN_LOG_HANDLE $message
    flush $RUN_LOG_HANDLE
}


###########################################################################
# Utility procedure: convert a period into a directory name
#
# Examples:
#   25  -> 25ns
#   2.5 -> 2.5ns
###########################################################################

proc period_directory_name {period} {
    if {[expr {double($period) == int(double($period))}]} {
        return "[expr {int(double($period))}]ns"
    }

    return "[format %g $period]ns"
}


###########################################################################
# Utility procedure: read an entire text file
###########################################################################

proc read_text_file {file_path} {
    if {![file exists $file_path]} {
        error "Report file does not exist: $file_path"
    }

    set file_handle [open $file_path "r"]
    set file_text [read $file_handle]
    close $file_handle

    return $file_text
}


###########################################################################
# Utility procedure: extract a timing value from an Innovus report
#
# Example report lines:
#
#   = Required Time                14.852
#   - Arrival Time                  5.238
#   = Slack Time                    9.613
#
# The final matching value is returned.
###########################################################################

proc extract_timing_value {report_text label} {
    set values {}

    foreach line [split $report_text "\n"] {
        set pattern "^[ \t]*\[=+-]?\[ \t]*${label}\[ \t]+([-+]?\[0-9]+(?:\\.\[0-9]*)?(?:\[eE][-+]?\[0-9]+)?)\[ \t]*$"

        if {[regexp -- $pattern $line full_match value]} {
            lappend values $value
        }
    }

    if {[llength $values] == 0} {
        error "Cannot find '$label' in timing report"
    }

    return [lindex $values end]
}


###########################################################################
# Utility procedure: determine timing status from slack
###########################################################################

proc slack_status {slack} {
    if {[expr {double($slack) >= 0.0}]} {
        return "MET"
    }

    return "VIOLATED"
}


###########################################################################
# Utility procedure: reload original SDC files
#
# This removes interactive constraints and restores constraints stored in
# the active MMMC constraint modes.
###########################################################################

proc restore_original_constraints {} {
    set active_modes [all_constraint_modes -active]

    if {[llength $active_modes] == 0} {
        error "No active MMMC constraint mode was found"
    }

    foreach constraint_mode $active_modes {
        set constraint_files \
            [get_constraint_mode $constraint_mode -sdc_files]

        update_constraint_mode \
            -name $constraint_mode \
            -sdc_files $constraint_files
    }
}


###########################################################################
# Open output files
###########################################################################

set RUN_LOG_HANDLE [open $RUN_LOG_FILE "w"]
set SUMMARY_HANDLE [open $SUMMARY_FILE "w"]


###########################################################################
# Write CSV header
###########################################################################

puts $SUMMARY_HANDLE \
"period_ns,frequency_mhz,setup_required_ns,setup_arrival_ns,setup_slack_ns,setup_status,hold_required_ns,hold_arrival_ns,hold_slack_ns,hold_status,overall_status"

flush $SUMMARY_HANDLE


###########################################################################
# Variables used for final summary
###########################################################################

set SUCCESSFUL_PERIOD_COUNT 0
set FAILED_PERIOD_COUNT 0

set BEST_SETUP_FOUND 0
set BEST_SETUP_PERIOD 0.0
set BEST_SETUP_FREQUENCY 0.0
set BEST_SETUP_SLACK 0.0

set ALL_HOLD_MET 1


###########################################################################
# Start clock sweep
###########################################################################

log_message ""
log_message "============================================================"
log_message "AES-128 Post-Route Clock Sweep"
log_message "============================================================"
log_message "Script file : $SCRIPT_FILE"
log_message "Report root : $REPORT_ROOT"
log_message "Summary CSV : $SUMMARY_FILE"
log_message "Clock       : $CLOCK_NAME"
log_message "Clock port  : $CLOCK_PORT"
log_message "Setup view  : $SETUP_VIEW"
log_message "Hold view   : $HOLD_VIEW"
log_message "============================================================"
log_message ""


###########################################################################
# Main sweep loop
###########################################################################

set MAIN_STATUS [catch {

    foreach PERIOD $PERIOD_LIST {

        set DIRECTORY_NAME [period_directory_name $PERIOD]
        set PERIOD_DIR [file join $REPORT_ROOT $DIRECTORY_NAME]

        set CLOCK_REPORT [file join $PERIOD_DIR "clock.rpt"]
        set SETUP_REPORT [file join $PERIOD_DIR "setup.rpt"]
        set HOLD_REPORT  [file join $PERIOD_DIR "hold.rpt"]

        file mkdir $PERIOD_DIR

        log_message ""
        log_message "------------------------------------------------------------"
        log_message "Testing clock period: $PERIOD ns"
        log_message "------------------------------------------------------------"

        set PERIOD_STATUS [catch {

            ################################################################
            # Remove constraints from the preceding sweep iteration
            ################################################################

            restore_original_constraints


            ################################################################
            # Allow interactive constraints in active MMMC modes
            ################################################################

            set ACTIVE_MODES [all_constraint_modes -active]

            if {[llength $ACTIVE_MODES] == 0} {
                error "No active MMMC constraint mode was found"
            }

            set_interactive_constraint_modes $ACTIVE_MODES


            ################################################################
            # Override the clock period
            ################################################################

            set HALF_PERIOD [expr {double($PERIOD) / 2.0}]

            set CLOCK_PORT_OBJECT [get_ports $CLOCK_PORT]

            if {[llength $CLOCK_PORT_OBJECT] == 0} {
                error "Clock port '$CLOCK_PORT' was not found"
            }

            create_clock \
                -name $CLOCK_NAME \
                -period $PERIOD \
                -waveform [list 0.0 $HALF_PERIOD] \
                $CLOCK_PORT_OBJECT


            ################################################################
            # Save clock description
            ################################################################

            report_clocks > $CLOCK_REPORT


            ################################################################
            # Save worst setup timing path
            ################################################################

            report_timing \
                -view $SETUP_VIEW \
                -max_paths 1 \
                > $SETUP_REPORT


            ################################################################
            # Save worst hold timing path
            ################################################################

            report_timing \
                -early \
                -view $HOLD_VIEW \
                -max_paths 1 \
                > $HOLD_REPORT


            ################################################################
            # Read reports
            ################################################################

            set SETUP_TEXT [read_text_file $SETUP_REPORT]
            set HOLD_TEXT  [read_text_file $HOLD_REPORT]


            ################################################################
            # Extract setup values
            ################################################################

            set SETUP_REQUIRED \
                [extract_timing_value $SETUP_TEXT "Required Time"]

            set SETUP_ARRIVAL \
                [extract_timing_value $SETUP_TEXT "Arrival Time"]

            set SETUP_SLACK \
                [extract_timing_value $SETUP_TEXT "Slack Time"]


            ################################################################
            # Extract hold values
            ################################################################

            set HOLD_REQUIRED \
                [extract_timing_value $HOLD_TEXT "Required Time"]

            set HOLD_ARRIVAL \
                [extract_timing_value $HOLD_TEXT "Arrival Time"]

            set HOLD_SLACK \
                [extract_timing_value $HOLD_TEXT "Slack Time"]


            ################################################################
            # Calculate frequency and timing statuses
            ################################################################

            set FREQUENCY_MHZ [expr {1000.0 / double($PERIOD)}]

            set SETUP_STATUS [slack_status $SETUP_SLACK]
            set HOLD_STATUS  [slack_status $HOLD_SLACK]

            if {
                $SETUP_STATUS eq "MET" &&
                $HOLD_STATUS eq "MET"
            } {
                set OVERALL_STATUS "MET"
            } else {
                set OVERALL_STATUS "VIOLATED"
            }


            ################################################################
            # Write one CSV row
            ################################################################

            puts $SUMMARY_HANDLE [format \
                "%.3f,%.3f,%.3f,%.3f,%.3f,%s,%.3f,%.3f,%.3f,%s,%s" \
                $PERIOD \
                $FREQUENCY_MHZ \
                $SETUP_REQUIRED \
                $SETUP_ARRIVAL \
                $SETUP_SLACK \
                $SETUP_STATUS \
                $HOLD_REQUIRED \
                $HOLD_ARRIVAL \
                $HOLD_SLACK \
                $HOLD_STATUS \
                $OVERALL_STATUS]

            flush $SUMMARY_HANDLE


            ################################################################
            # Track fastest sampled clock that meets setup timing
            ################################################################

            if {$SETUP_STATUS eq "MET"} {
                if {
                    !$BEST_SETUP_FOUND ||
                    $FREQUENCY_MHZ > $BEST_SETUP_FREQUENCY
                } {
                    set BEST_SETUP_FOUND 1
                    set BEST_SETUP_PERIOD $PERIOD
                    set BEST_SETUP_FREQUENCY $FREQUENCY_MHZ
                    set BEST_SETUP_SLACK $SETUP_SLACK
                }
            }


            ################################################################
            # Track hold status across the sweep
            ################################################################

            if {$HOLD_STATUS ne "MET"} {
                set ALL_HOLD_MET 0
            }


            ################################################################
            # Print period result
            ################################################################

            log_message [format \
                "Period       : %.3f ns" \
                $PERIOD]

            log_message [format \
                "Frequency    : %.3f MHz" \
                $FREQUENCY_MHZ]

            log_message [format \
                "Setup slack  : %.3f ns (%s)" \
                $SETUP_SLACK \
                $SETUP_STATUS]

            log_message [format \
                "Hold slack   : %.3f ns (%s)" \
                $HOLD_SLACK \
                $HOLD_STATUS]

            log_message "Overall      : $OVERALL_STATUS"

        } PERIOD_ERROR]


        ####################################################################
        # Handle one failed period without destroying other sweep results
        ####################################################################

        if {$PERIOD_STATUS} {
            incr FAILED_PERIOD_COUNT

            log_message "ERROR: Sweep failed for period $PERIOD ns"
            log_message "ERROR: $PERIOD_ERROR"

            set FREQUENCY_MHZ [expr {1000.0 / double($PERIOD)}]

            puts $SUMMARY_HANDLE [format \
                "%.3f,%.3f,,,,ERROR,,,,ERROR,ERROR" \
                $PERIOD \
                $FREQUENCY_MHZ]

            flush $SUMMARY_HANDLE
        } else {
            incr SUCCESSFUL_PERIOD_COUNT
        }
    }

} MAIN_ERROR]


###########################################################################
# Always restore original constraints
###########################################################################

log_message ""
log_message "============================================================"
log_message "Restoring original MMMC constraints"
log_message "============================================================"

set RESTORE_STATUS [catch {
    restore_original_constraints
} RESTORE_ERROR]

if {$RESTORE_STATUS} {
    log_message "WARNING: Original constraints could not be restored."
    log_message "WARNING: $RESTORE_ERROR"
} else {
    log_message "Original constraints restored successfully."
}


###########################################################################
# Close CSV before printing final result
###########################################################################

close $SUMMARY_HANDLE


###########################################################################
# Final summary
###########################################################################

log_message ""
log_message "============================================================"
log_message "Clock Sweep Completed"
log_message "============================================================"
log_message "Successful periods : $SUCCESSFUL_PERIOD_COUNT"
log_message "Failed periods     : $FAILED_PERIOD_COUNT"
log_message "Summary CSV        : $SUMMARY_FILE"
log_message "Run log            : $RUN_LOG_FILE"

if {$BEST_SETUP_FOUND} {
    log_message ""
    log_message "Fastest sampled clock meeting setup timing:"
    log_message [format \
        "  Period       : %.3f ns" \
        $BEST_SETUP_PERIOD]

    log_message [format \
        "  Frequency    : %.3f MHz" \
        $BEST_SETUP_FREQUENCY]

    log_message [format \
        "  Setup slack  : %.3f ns" \
        $BEST_SETUP_SLACK]

    log_message ""
    log_message \
        "This is the fastest passing point in PERIOD_LIST, not yet the exact Fmax."
} else {
    log_message ""
    log_message "No tested clock period met setup timing."
}

if {!$ALL_HOLD_MET} {
    log_message ""
    log_message \
        "WARNING: At least one tested period has a hold violation."

    log_message \
        "The setup sweep can still identify the setup-limited frequency,"

    log_message \
        "but the final implementation does not fully meet timing until hold is fixed."
}

if {$FAILED_PERIOD_COUNT > 0} {
    log_message ""
    log_message \
        "WARNING: One or more sweep points failed. Check the run log and CSV."
}

log_message "============================================================"
log_message ""

close $RUN_LOG_HANDLE


###########################################################################
# Return an error after cleanup if the main sweep itself failed
###########################################################################

if {$MAIN_STATUS} {
    error "Clock sweep stopped unexpectedly: $MAIN_ERROR"
}
