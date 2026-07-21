#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Tue Jul 21 17:38:48 2026                
#                                                     
#######################################################

#@(#)CDS: Innovus v20.10-p004_1 (64bit) 05/07/2020 20:02 (Linux 2.6.32-431.11.2.el6.x86_64)
#@(#)CDS: NanoRoute 20.10-p004_1 NR200413-0234/20_10-UB (database version 18.20.505) {superthreading v1.69}
#@(#)CDS: AAE 20.10-p005 (64bit) 05/07/2020 (Linux 2.6.32-431.11.2.el6.x86_64)
#@(#)CDS: CTE 20.10-p005_1 () Apr 14 2020 09:14:28 ( )
#@(#)CDS: SYNTECH 20.10-b004_1 () Mar 12 2020 22:18:21 ( )
#@(#)CDS: CPE v20.10-p006
#@(#)CDS: IQuantus/TQuantus 19.1.3-s155 (64bit) Sun Nov 3 18:26:52 PST 2019 (Linux 2.6.32-431.11.2.el6.x86_64)

set_global _enable_mmmc_by_default_flow      $CTE::mmmc_default
suppressMessage ENCEXT-2799
set init_verilog /home/minh/Desktop/AES128/flow_rebuild/synthesis/netlist/aes_top_netlist.v
set init_top_cell aes_top
set init_lef_file /home/minh/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045/gsclib045.lef
set init_mmmc_file /home/minh/Desktop/AES128/flow_rebuild/sta/inputs/pre_sta_mmmc.tcl
set init_pwr_net VDD
set init_gnd_net VSS
init_design
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_check_design.rpt {
    checkDesign -all
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_check_timing.rpt {
    check_timing
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_clocks.rpt {
    report_clocks
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_analysis_views.rpt {
    report_analysis_views
}
setAnalysisMode -analysisType onChipVariation -checkType setup
set_interactive_constraint_modes CONSTRAINT_PRE_STA
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_setup.rpt {
    report_timing  -late  -max_paths 20  -nworst 1  -path_type full_clock
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_setup_summary.rpt {
    report_timing  -late  -max_paths 1  -nworst 1  -path_type summary
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_hold.rpt {
    report_timing  -early  -max_paths 20  -nworst 1  -path_type full_clock
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_hold_summary.rpt {
    report_timing  -early  -max_paths 1  -nworst 1  -path_type summary
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_setup_violations.rpt {
    report_timing  -late  -max_paths 100  -nworst 1  -slack_threshold 0.0  -path_type full_clock
}
set init_verilog /home/minh/Desktop/AES128/flow_rebuild/synthesis/netlist/aes_top_netlist.v
set init_top_cell aes_top
set init_lef_file /home/minh/cadence/installs/INNOVUS201/share/FoundationFlows/EXAMPLES/INNOVUS/DESIGN/GPDK/LIBS/GPDK045/gsclib045.lef
set init_mmmc_file /home/minh/Desktop/AES128/flow_rebuild/sta/inputs/pre_sta_mmmc.tcl
set init_pwr_net VDD
set init_gnd_net VSS
init_design
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_check_design.rpt {
    checkDesign -all
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_check_timing.rpt {
    check_timing
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_clocks.rpt {
    report_clocks
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_analysis_views.rpt {
    report_analysis_views
}
setAnalysisMode -analysisType onChipVariation -checkType setup
set_interactive_constraint_modes CONSTRAINT_PRE_STA
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_setup.rpt {
    report_timing  -late  -max_paths 20  -nworst 1  -path_type full_clock
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_setup_summary.rpt {
    report_timing  -late  -max_paths 1  -nworst 1  -path_type summary
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_hold.rpt {
    report_timing  -early  -max_paths 20  -nworst 1  -path_type full_clock
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_hold_summary.rpt {
    report_timing  -early  -max_paths 1  -nworst 1  -path_type summary
}
redirect -file /home/minh/Desktop/AES128/flow_rebuild/sta/reports/pre_sta_setup_violations.rpt {
    report_timing  -late  -max_paths 100  -nworst 1  -slack_threshold 0.0  -path_type full_clock
}
win
