set DESIGN register_file_3r2w
set RTL_DIR  ../rtl
set CONSTRAINTS ../constraints/register_file.sdc
set REPORT_DIR ../reports
file mkdir $REPORT_DIR

# Set these for your PDK, for example: set_app_var target_library {../lib/slow.db}
if {![info exists target_library]} { set target_library [list ""] }
set link_library [concat "*" $target_library]
set_app_var search_path [list $RTL_DIR]
set_app_var hdlin_enable_vpp true

analyze -format sverilog [list $RTL_DIR/register_file_pkg.sv $RTL_DIR/register_file_3r2w.sv]
elaborate $DESIGN
link
check_design > $REPORT_DIR/check_design.rpt
source $CONSTRAINTS
compile_ultra
write -format verilog -hierarchy -output $REPORT_DIR/${DESIGN}_synth.v
write_sdc $REPORT_DIR/${DESIGN}_synth.sdc
report_area -hierarchy > $REPORT_DIR/area.rpt
report_timing -max_paths 20 > $REPORT_DIR/timing.rpt
report_power > $REPORT_DIR/power.rpt
quit
