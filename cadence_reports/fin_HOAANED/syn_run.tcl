set_attribute lib_search_path {/home/student/Desktop/workshop/synthesis/fin_HOAANED/LIBS/lib/min/} ;# Search path for library files

#set_attribute lib_search_path {/home/install/TSMC28nm/tn28clsp052w1_1_0_2p1b/iPDK_CLN28HPC_v1d0_2p1b_20140417_all/iPDK_CLN28HPC_v1d0_2p1b_20140417/Tcl} ;# Search path for library files
set_attribute library [list fast.lib] ;# Target Library

set_attribute lef_library {/home/student/Desktop/workshop/synthesis/fin_HOAANED/LIBS/lef/gsclib045.fixed.lef}

read_hdl  {base_file.v}
elaborate
check_design
synthesize -to_mapped -effort low
write_hdl > rtl_netlist.v

report_area > area_report.txt
report_power > power_report.txt
report_timing > timing_report.txt
