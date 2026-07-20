###########################################################################
#
# create_summary.tcl
#
# Parse existing Cadence Innovus timing reports and generate:
#
#   innovus/evaluation/results/summary.csv
#   innovus/evaluation/results/summary.log
#
# Input:
#
#   innovus/evaluation/reports/<period>ns/
#       setup.rpt
#       hold.rpt
#
# Usage:
#
#   cd ~/Desktop/AES128
#   tclsh innovus/evaluation/scripts/create_summary.tcl
#
# Notes:
#
#   - Fmax evaluation is based on setup timing.
#   - overall_status is MET only when both setup and hold are MET.
#   - A setup-passing point may still have overall_status = VIOLATED
#     when a hold violation remains.
#   - This script does not modify the Innovus database.
#
###########################################################################


###########################################################################
# Configuration
###########################################################################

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
# Determine paths from script location
###########################################################################

set SCRIPT_FILE [file normalize [info script]]
set SCRIPT_DIR  [file dirname $SCRIPT_FILE]

set EVALUATION_ROOT [file normalize [file join $SCRIPT_DIR ".."]]

set REPORT_ROOT [file join $EVALUATION_ROOT "reports"]
set RESULT_ROOT [file join $EVALUATION_ROOT "results"]

set SUMMARY_FILE [file join $RESULT_ROOT "summary.csv"]
set LOG_FILE     [file join $RESULT_ROOT "summary.log"]

file mkdir $RESULT_ROOT


###########################################################################
# Convert period value to directory name
#
# Examples:
#
#   25   -> 25ns
#   2.5  -> 2.5ns
#
###########################################################################

proc period_directory_name {period} {
    set numeric_period [expr {double($period)}]

    if {$numeric_period == int($numeric_period)} {
        return "[expr {int($numeric_period)}]ns"
    }

    return "[format %g $numeric_period]ns"
}


###########################################################################
# Read an entire text file
###########################################################################

proc read_text_file {file_path} {
    if {![file isfile $file_path]} {
        error "File does not exist: $file_path"
    }

    set file_handle [open $file_path "r"]
    set file_text [read $file_handle]
    close $file_handle

    return $file_text
}


###########################################################################
# Extract one timing value from an Innovus timing report
#
# Supported examples:
#
#   = Required Time                14.693
#   - Arrival Time                  5.062
#     Arrival Time                  0.159
#   = Slack Time                    9.631
#     Slack Time                   -0.085
#
###########################################################################

proc extract_timing_value {report_text label} {
    set number_pattern \
        {[-+]?[0-9]+(?:\.[0-9]*)?(?:[eE][-+]?[0-9]+)?}

    foreach line [split $report_text "\n"] {
        set trimmed_line [string trim $line]

        set pattern \
            "^\[=+\\-\]?\[ \t\]*${label}\[ \t\]+(${number_pattern})\[ \t\]*$"

        if {[regexp -- $pattern $trimmed_line complete_match value]} {
            return $value
        }
    }

    error "'$label' was not found"
}


###########################################################################
# Extract timing summary values
#
# Return:
#
#   required_time arrival_time slack_time
#
###########################################################################

proc extract_timing_path {report_text} {
    set required_time \
        [extract_timing_value $report_text "Required Time"]

    set arrival_time \
        [extract_timing_value $report_text "Arrival Time"]

    set slack_time \
        [extract_timing_value $report_text "Slack Time"]

    return [list $required_time $arrival_time $slack_time]
}


###########################################################################
# Determine status from slack
###########################################################################

proc slack_status {slack} {
    if {[expr {double($slack) >= 0.0}]} {
        return "MET"
    }

    return "VIOLATED"
}


###########################################################################
# Determine whether a sampled point is an Fmax candidate
#
# Fmax is setup-limited, so every setup-passing point is a valid candidate.
# The fastest setup-passing point will be identified separately.
#
###########################################################################

proc setup_fmax_candidate {setup_status} {
    if {$setup_status eq "MET"} {
        return "YES"
    }

    return "NO"
}


###########################################################################
# Print to terminal and log
###########################################################################

proc log_message {message} {
    global LOG_HANDLE

    puts $message
    puts $LOG_HANDLE $message
    flush $LOG_HANDLE
}


###########################################################################
# Open output files
###########################################################################

set SUMMARY_HANDLE [open $SUMMARY_FILE "w"]
set LOG_HANDLE     [open $LOG_FILE "w"]


###########################################################################
# Write CSV header
###########################################################################

puts $SUMMARY_HANDLE \
"period_ns,frequency_mhz,setup_required_ns,setup_arrival_ns,setup_slack_ns,setup_status,setup_fmax_candidate,hold_required_ns,hold_arrival_ns,hold_slack_ns,hold_status,overall_status"

flush $SUMMARY_HANDLE


###########################################################################
# Tracking variables
###########################################################################

set SUCCESS_COUNT 0
set ERROR_COUNT   0

# Fastest sampled point that still meets setup.
set FASTEST_SETUP_FOUND     0
set FASTEST_SETUP_PERIOD    0.0
set FASTEST_SETUP_FREQUENCY 0.0
set FASTEST_SETUP_SLACK     0.0

# Slowest-frequency sampled point that violates setup.
# Because PERIOD_LIST is ordered from slow to fast, the first setup failure
# is the failing point closest to the passing region.
set FIRST_SETUP_FAIL_FOUND     0
set FIRST_SETUP_FAIL_PERIOD    0.0
set FIRST_SETUP_FAIL_FREQUENCY 0.0
set FIRST_SETUP_FAIL_SLACK     0.0

# Fastest point meeting both setup and hold.
set FASTEST_OVERALL_FOUND     0
set FASTEST_OVERALL_PERIOD    0.0
set FASTEST_OVERALL_FREQUENCY 0.0
set FASTEST_OVERALL_SETUP     0.0
set FASTEST_OVERALL_HOLD      0.0

# Worst hold slack.
set WORST_HOLD_FOUND     0
set WORST_HOLD_PERIOD    0.0
set WORST_HOLD_FREQUENCY 0.0
set WORST_HOLD_SLACK     0.0

# Setup slack range.
set SETUP_RANGE_FOUND 0
set MIN_SETUP_SLACK   0.0
set MAX_SETUP_SLACK   0.0


###########################################################################
# Start
###########################################################################

log_message ""
log_message "============================================================"
log_message "AES-128 Timing Report Summary"
log_message "============================================================"
log_message "Report root : $REPORT_ROOT"
log_message "Summary CSV : $SUMMARY_FILE"
log_message "Log file    : $LOG_FILE"
log_message "============================================================"
log_message ""


###########################################################################
# Parse all periods
###########################################################################

foreach PERIOD $PERIOD_LIST {

    set DIRECTORY_NAME [period_directory_name $PERIOD]
    set PERIOD_DIR     [file join $REPORT_ROOT $DIRECTORY_NAME]

    set SETUP_REPORT [file join $PERIOD_DIR "setup.rpt"]
    set HOLD_REPORT  [file join $PERIOD_DIR "hold.rpt"]

    log_message "Reading $DIRECTORY_NAME ..."

    set PARSE_STATUS [catch {

        ###################################################################
        # Read reports
        ###################################################################

        set SETUP_TEXT [read_text_file $SETUP_REPORT]
        set HOLD_TEXT  [read_text_file $HOLD_REPORT]


        ###################################################################
        # Extract setup values
        ###################################################################

        lassign \
            [extract_timing_path $SETUP_TEXT] \
            SETUP_REQUIRED \
            SETUP_ARRIVAL \
            SETUP_SLACK


        ###################################################################
        # Extract hold values
        ###################################################################

        lassign \
            [extract_timing_path $HOLD_TEXT] \
            HOLD_REQUIRED \
            HOLD_ARRIVAL \
            HOLD_SLACK


        ###################################################################
        # Calculate frequency and statuses
        ###################################################################

        set FREQUENCY_MHZ [expr {1000.0 / double($PERIOD)}]

        set SETUP_STATUS [slack_status $SETUP_SLACK]
        set HOLD_STATUS  [slack_status $HOLD_SLACK]

        set FMAX_CANDIDATE \
            [setup_fmax_candidate $SETUP_STATUS]

        if {
            $SETUP_STATUS eq "MET" &&
            $HOLD_STATUS eq "MET"
        } {
            set OVERALL_STATUS "MET"
        } else {
            set OVERALL_STATUS "VIOLATED"
        }


        ###################################################################
        # Write CSV row
        ###################################################################

        puts $SUMMARY_HANDLE [format \
            "%.3f,%.3f,%.3f,%.3f,%.3f,%s,%s,%.3f,%.3f,%.3f,%s,%s" \
            $PERIOD \
            $FREQUENCY_MHZ \
            $SETUP_REQUIRED \
            $SETUP_ARRIVAL \
            $SETUP_SLACK \
            $SETUP_STATUS \
            $FMAX_CANDIDATE \
            $HOLD_REQUIRED \
            $HOLD_ARRIVAL \
            $HOLD_SLACK \
            $HOLD_STATUS \
            $OVERALL_STATUS]

        flush $SUMMARY_HANDLE


        ###################################################################
        # Track setup slack range
        ###################################################################

        if {!$SETUP_RANGE_FOUND} {
            set SETUP_RANGE_FOUND 1
            set MIN_SETUP_SLACK $SETUP_SLACK
            set MAX_SETUP_SLACK $SETUP_SLACK
        } else {
            if {
                [expr {double($SETUP_SLACK)}] <
                [expr {double($MIN_SETUP_SLACK)}]
            } {
                set MIN_SETUP_SLACK $SETUP_SLACK
            }

            if {
                [expr {double($SETUP_SLACK)}] >
                [expr {double($MAX_SETUP_SLACK)}]
            } {
                set MAX_SETUP_SLACK $SETUP_SLACK
            }
        }


        ###################################################################
        # Track fastest sampled point meeting setup
        ###################################################################

        if {$SETUP_STATUS eq "MET"} {
            if {
                !$FASTEST_SETUP_FOUND ||
                [expr {double($FREQUENCY_MHZ)}] >
                [expr {double($FASTEST_SETUP_FREQUENCY)}]
            } {
                set FASTEST_SETUP_FOUND     1
                set FASTEST_SETUP_PERIOD    $PERIOD
                set FASTEST_SETUP_FREQUENCY $FREQUENCY_MHZ
                set FASTEST_SETUP_SLACK     $SETUP_SLACK
            }
        }


        ###################################################################
        # Track first sampled point failing setup
        #
        # Since the list is ordered from large period to small period,
        # this is the first failure immediately after the passing region.
        ###################################################################

        if {
            $SETUP_STATUS eq "VIOLATED" &&
            !$FIRST_SETUP_FAIL_FOUND
        } {
            set FIRST_SETUP_FAIL_FOUND     1
            set FIRST_SETUP_FAIL_PERIOD    $PERIOD
            set FIRST_SETUP_FAIL_FREQUENCY $FREQUENCY_MHZ
            set FIRST_SETUP_FAIL_SLACK     $SETUP_SLACK
        }


        ###################################################################
        # Track fastest sampled point meeting setup and hold
        ###################################################################

        if {$OVERALL_STATUS eq "MET"} {
            if {
                !$FASTEST_OVERALL_FOUND ||
                [expr {double($FREQUENCY_MHZ)}] >
                [expr {double($FASTEST_OVERALL_FREQUENCY)}]
            } {
                set FASTEST_OVERALL_FOUND     1
                set FASTEST_OVERALL_PERIOD    $PERIOD
                set FASTEST_OVERALL_FREQUENCY $FREQUENCY_MHZ
                set FASTEST_OVERALL_SETUP     $SETUP_SLACK
                set FASTEST_OVERALL_HOLD      $HOLD_SLACK
            }
        }


        ###################################################################
        # Track worst hold slack
        ###################################################################

        if {!$WORST_HOLD_FOUND} {
            set WORST_HOLD_FOUND     1
            set WORST_HOLD_PERIOD    $PERIOD
            set WORST_HOLD_FREQUENCY $FREQUENCY_MHZ
            set WORST_HOLD_SLACK     $HOLD_SLACK
        } elseif {
            [expr {double($HOLD_SLACK)}] <
            [expr {double($WORST_HOLD_SLACK)}]
        } {
            set WORST_HOLD_PERIOD    $PERIOD
            set WORST_HOLD_FREQUENCY $FREQUENCY_MHZ
            set WORST_HOLD_SLACK     $HOLD_SLACK
        }


        ###################################################################
        # Print period result
        ###################################################################

        log_message [format \
            "  Frequency      : %.3f MHz" \
            $FREQUENCY_MHZ]

        log_message [format \
            "  Setup required : %.3f ns" \
            $SETUP_REQUIRED]

        log_message [format \
            "  Setup arrival  : %.3f ns" \
            $SETUP_ARRIVAL]

        log_message [format \
            "  Setup slack    : %.3f ns (%s)" \
            $SETUP_SLACK \
            $SETUP_STATUS]

        log_message \
            "  Fmax candidate : $FMAX_CANDIDATE"

        log_message [format \
            "  Hold required  : %.3f ns" \
            $HOLD_REQUIRED]

        log_message [format \
            "  Hold arrival   : %.3f ns" \
            $HOLD_ARRIVAL]

        log_message [format \
            "  Hold slack     : %.3f ns (%s)" \
            $HOLD_SLACK \
            $HOLD_STATUS]

        log_message \
            "  Overall        : $OVERALL_STATUS"

    } PARSE_ERROR]


    #######################################################################
    # Handle an invalid report set
    #######################################################################

    if {$PARSE_STATUS} {
        incr ERROR_COUNT

        set FREQUENCY_MHZ [expr {1000.0 / double($PERIOD)}]

        puts $SUMMARY_HANDLE [format \
            "%.3f,%.3f,,,,ERROR,NO,,,,ERROR,ERROR" \
            $PERIOD \
            $FREQUENCY_MHZ]

        flush $SUMMARY_HANDLE

        log_message "  ERROR: $PARSE_ERROR"
    } else {
        incr SUCCESS_COUNT
    }

    log_message ""
}


###########################################################################
# Close CSV
###########################################################################

close $SUMMARY_HANDLE


###########################################################################
# Final summary
###########################################################################

log_message "============================================================"
log_message "SUMMARY COMPLETED"
log_message "============================================================"
log_message "Successful periods : $SUCCESS_COUNT"
log_message "Failed periods     : $ERROR_COUNT"
log_message "Summary CSV        : $SUMMARY_FILE"
log_message "Summary log        : $LOG_FILE"


###########################################################################
# Setup range
###########################################################################

if {$SETUP_RANGE_FOUND} {
    log_message ""
    log_message [format \
        "Setup slack range:"
    ]

    log_message [format \
        "  Maximum slack : %.3f ns" \
        $MAX_SETUP_SLACK]

    log_message [format \
        "  Minimum slack : %.3f ns" \
        $MIN_SETUP_SLACK]
}


###########################################################################
# Fastest setup-passing point
###########################################################################

log_message ""
log_message "============================================================"
log_message "SETUP / FMAX SUMMARY"
log_message "============================================================"

if {$FASTEST_SETUP_FOUND} {
    log_message ""
    log_message "Fastest sampled point meeting setup timing:"

    log_message [format \
        "  Period       : %.3f ns" \
        $FASTEST_SETUP_PERIOD]

    log_message [format \
        "  Frequency    : %.3f MHz" \
        $FASTEST_SETUP_FREQUENCY]

    log_message [format \
        "  Setup slack  : %.3f ns" \
        $FASTEST_SETUP_SLACK]
} else {
    log_message ""
    log_message "No sampled point meets setup timing."
}


###########################################################################
# First setup-failing point
###########################################################################

if {$FIRST_SETUP_FAIL_FOUND} {
    log_message ""
    log_message "First sampled point violating setup timing:"

    log_message [format \
        "  Period       : %.3f ns" \
        $FIRST_SETUP_FAIL_PERIOD]

    log_message [format \
        "  Frequency    : %.3f MHz" \
        $FIRST_SETUP_FAIL_FREQUENCY]

    log_message [format \
        "  Setup slack  : %.3f ns" \
        $FIRST_SETUP_FAIL_SLACK]
} else {
    log_message ""
    log_message "No sampled point violates setup timing."
}


###########################################################################
# Fmax interval
###########################################################################

if {
    $FASTEST_SETUP_FOUND &&
    $FIRST_SETUP_FAIL_FOUND
} {
    log_message ""
    log_message "Sampled Fmax interval:"

    log_message [format \
        "  %.3f MHz < Fmax < %.3f MHz" \
        $FASTEST_SETUP_FREQUENCY \
        $FIRST_SETUP_FAIL_FREQUENCY]

    log_message [format \
        "  %.3f ns < Tmin < %.3f ns" \
        $FIRST_SETUP_FAIL_PERIOD \
        $FASTEST_SETUP_PERIOD]

    log_message ""
    log_message \
        "The exact Fmax has not yet been determined."

    log_message \
        "A finer clock-period sweep is required between these two points."
}


###########################################################################
# Optional linear estimate
#
# For a fixed critical path, setup slack is approximately:
#
#   slack = period - minimum_required_period
#
# Therefore:
#
#   estimated minimum period = tested period - setup slack
#
# This is only an estimate because the worst timing path may change as the
# clock period changes.
#
###########################################################################

if {$FASTEST_SETUP_FOUND} {
    set LINEAR_ESTIMATED_PERIOD \
        [expr {
            double($FASTEST_SETUP_PERIOD) -
            double($FASTEST_SETUP_SLACK)
        }]

    if {$LINEAR_ESTIMATED_PERIOD > 0.0} {
        set LINEAR_ESTIMATED_FMAX \
            [expr {1000.0 / $LINEAR_ESTIMATED_PERIOD}]

        log_message ""
        log_message "First-order setup estimate:"

        log_message [format \
            "  Estimated minimum period : %.3f ns" \
            $LINEAR_ESTIMATED_PERIOD]

        log_message [format \
            "  Estimated Fmax           : %.3f MHz" \
            $LINEAR_ESTIMATED_FMAX]

        log_message ""
        log_message \
            "This value is only an interpolation estimate."

        log_message \
            "It must be verified with a finer sweep and final post-route STA."
    }
}


###########################################################################
# Hold summary
###########################################################################

log_message ""
log_message "============================================================"
log_message "HOLD SUMMARY"
log_message "============================================================"

if {$WORST_HOLD_FOUND} {
    log_message [format \
        "Worst hold slack : %.3f ns" \
        $WORST_HOLD_SLACK]

    log_message [format \
        "Reported at      : %.3f ns, %.3f MHz" \
        $WORST_HOLD_PERIOD \
        $WORST_HOLD_FREQUENCY]

    if {[expr {double($WORST_HOLD_SLACK) >= 0.0}]} {
        log_message "Hold status      : MET"
    } else {
        log_message "Hold status      : VIOLATED"

        log_message ""
        log_message \
            "The current evaluation reports contain a hold violation."

        log_message \
            "This does not prevent setup-based Fmax estimation,"

        log_message \
            "but the design is not timing-clean until hold is fixed."
    }
} else {
    log_message "No valid hold result was found."
}


###########################################################################
# Overall summary
###########################################################################

log_message ""
log_message "============================================================"
log_message "OVERALL TIMING SUMMARY"
log_message "============================================================"

if {$FASTEST_OVERALL_FOUND} {
    log_message "At least one sampled point meets both setup and hold."

    log_message [format \
        "Fastest overall passing period    : %.3f ns" \
        $FASTEST_OVERALL_PERIOD]

    log_message [format \
        "Fastest overall passing frequency : %.3f MHz" \
        $FASTEST_OVERALL_FREQUENCY]

    log_message [format \
        "Setup slack                       : %.3f ns" \
        $FASTEST_OVERALL_SETUP]

    log_message [format \
        "Hold slack                        : %.3f ns" \
        $FASTEST_OVERALL_HOLD]
} else {
    log_message \
        "No sampled point meets both setup and hold timing."

    log_message ""
    log_message \
        "Therefore overall_status is VIOLATED for every sampled period."

    log_message \
        "Use setup_status for Fmax evaluation and hold_status for"

    log_message \
        "timing-clean verification."
}

log_message ""
log_message "============================================================"

close $LOG_HANDLE


###########################################################################
# Return an error only when reports failed to parse
###########################################################################

if {$ERROR_COUNT > 0} {
    error "$ERROR_COUNT report set(s) could not be parsed. Check $LOG_FILE"
}
