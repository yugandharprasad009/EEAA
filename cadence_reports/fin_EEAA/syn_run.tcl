# =========================================
# LIBRARY SETUP
# =========================================
set_attribute lib_search_path {/home/student_s5_2/Desktop/workshop/synthesis/fin_DSLLA/LIBS/lib/min/}
set_attribute library [list fast.lib]

set_attribute lef_library {/home/student_s5_2/Desktop/workshop/synthesis/RCA/LIBS/lef/gsclib045.fixed.lef}


# =========================================
# READ DESIGN
# =========================================
read_hdl {base_file.v}
elaborate
check_design


# =========================================
# 🔥 DEBUG (OPTIONAL - helps find names)
# =========================================
# report_net -connections carry_o
# get_pins *


# =========================================
# 🔥 MAIN FIX (PREVENT INVERTER INSERTION)
# =========================================

# Protect the driver pin of carry_o (RCA lower block output)
# Use wildcard in case hierarchy changes
set_ideal_network [get_pins *RCA_LOWER*/Cout]

# (Optional stronger constraint if needed)
# set_dont_touch [get_cells *RCA_LOWER*]


# =========================================
# SYNTHESIS
# =========================================
synthesize -to_mapped -effort low


# =========================================
# OUTPUTS
# =========================================
write_hdl > rtl_netlist.v

report_area  > area_report.txt
report_power > power_report.txt
report_timing > timing_report.txt
