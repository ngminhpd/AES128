# ============================================================
# MMMC configuration for AES-128 pre-layout STA
# ============================================================

# ------------------------------------------------------------
# Validate timing libraries
# ------------------------------------------------------------
if {![info exists ::env(SLOW_LIB)]} {
    error "Environment variable SLOW_LIB is not defined"
}

if {![file exists $::env(SLOW_LIB)]} {
    error "SLOW_LIB does not exist: $::env(SLOW_LIB)"
}

if {![info exists ::env(FAST_LIB)]} {
    error "Environment variable FAST_LIB is not defined"
}

if {![file exists $::env(FAST_LIB)]} {
    error "FAST_LIB does not exist: $::env(FAST_LIB)"
}

# ------------------------------------------------------------
# Library sets
# ------------------------------------------------------------
create_library_set \
    -name LIB_SETUP_SLOW \
    -timing [list $::env(SLOW_LIB)]

create_library_set \
    -name LIB_HOLD_FAST \
    -timing [list $::env(FAST_LIB)]

# ------------------------------------------------------------
# Delay corners
# ------------------------------------------------------------
create_delay_corner \
    -name DC_SETUP_SLOW \
    -library_set LIB_SETUP_SLOW

create_delay_corner \
    -name DC_HOLD_FAST \
    -library_set LIB_HOLD_FAST

# ------------------------------------------------------------
# Constraint mode
# ------------------------------------------------------------
create_constraint_mode \
    -name CM_AES \
    -sdc_files [list constraints/aes_top.sdc]

create_constraint_mode \
    -name CM_AES_RESET \
    -sdc_files [list constraints/aes_top_reset.sdc]

# ------------------------------------------------------------
# Analysis views
# ------------------------------------------------------------
create_analysis_view \
    -name VIEW_SETUP \
    -constraint_mode CM_AES \
    -delay_corner DC_SETUP_SLOW

create_analysis_view \
    -name VIEW_HOLD \
    -constraint_mode CM_AES \
    -delay_corner DC_HOLD_FAST

create_analysis_view \
    -name VIEW_RESET_RECOVERY \
    -constraint_mode CM_AES_RESET \
    -delay_corner DC_SETUP_SLOW

create_analysis_view \
    -name VIEW_RESET_REMOVAL \
    -constraint_mode CM_AES_RESET \
    -delay_corner DC_HOLD_FAST

# ------------------------------------------------------------
# Active setup/hold views
# ------------------------------------------------------------
set_analysis_view \
    -setup [list VIEW_SETUP VIEW_RESET_RECOVERY] \
    -hold  [list VIEW_HOLD VIEW_RESET_REMOVAL]
