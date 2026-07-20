create_library_set -name LIB_SETUP \
    -timing [list \
    /home/minh/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045/timing/slow.lib \
    ]

create_library_set -name LIB_HOLD \
    -timing [list \
    /home/minh/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045/timing/fast.lib \
    ]


create_rc_corner -name RC_TYPICAL \
    -preRoute_res 1 \
    -postRoute_res 1 \
    -preRoute_cap 1 \
    -postRoute_cap 1 \
    -postRoute_xcap 1 \
    -preRoute_clkres 0 \
    -preRoute_clkcap 0 \
    -T 25


create_delay_corner -name DELAY_SETUP \
    -library_set LIB_SETUP \
    -rc_corner RC_TYPICAL


create_delay_corner -name DELAY_HOLD \
    -library_set LIB_HOLD \
    -rc_corner RC_TYPICAL


create_constraint_mode -name CONSTRAINT_FUNC \
    -sdc_files [list \
    /home/minh/Desktop/AES128/physical_design_gpdk045/constraints/aes_top.sdc \
    ]


create_analysis_view \
    -name VIEW_SETUP \
    -constraint_mode CONSTRAINT_FUNC \
    -delay_corner DELAY_SETUP


create_analysis_view \
    -name VIEW_HOLD \
    -constraint_mode CONSTRAINT_FUNC \
    -delay_corner DELAY_HOLD


set_analysis_view \
    -setup [list VIEW_SETUP] \
    -hold  [list VIEW_HOLD]
