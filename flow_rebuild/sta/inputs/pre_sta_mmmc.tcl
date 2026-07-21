# ============================================================
# AES-128 Pre-STA MMMC configuration
# Technology: GPDK045
# ============================================================

set LIB_FILE \
"/home/minh/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045/timing/typical.lib"

set SDC_FILE \
"/home/minh/Desktop/AES128/flow_rebuild/sta/inputs/aes_top_pre_sta.sdc"

create_library_set \
    -name LIB_TYPICAL \
    -timing [list $LIB_FILE]

# Pre-layout RC corner.
# Chưa có extracted parasitic nên dùng RC mặc định của Innovus.
create_rc_corner \
    -name RC_PRE_LAYOUT

create_delay_corner \
    -name DELAY_TYPICAL \
    -library_set LIB_TYPICAL \
    -rc_corner RC_PRE_LAYOUT

create_constraint_mode \
    -name CONSTRAINT_PRE_STA \
    -sdc_files [list $SDC_FILE]

create_analysis_view \
    -name VIEW_PRE_STA \
    -constraint_mode CONSTRAINT_PRE_STA \
    -delay_corner DELAY_TYPICAL

set_analysis_view \
    -setup [list VIEW_PRE_STA] \
    -hold  [list VIEW_PRE_STA]
