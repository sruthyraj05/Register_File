# ICC2 template. Provide technology files and a placed standard-cell design
# before running in a real PDK environment.
set DESIGN register_file_3r2w
set REPORT_DIR ../reports
file mkdir $REPORT_DIR
# Required PDK variables: TECH_FILE, REF_LIBS, NETLIST, SDC, FLOORPLAN_DEF
if {![info exists TECH_FILE]}  { set TECH_FILE  "<set-tech-file>" }
if {![info exists REF_LIBS]}   { set REF_LIBS   [list "<set-reference-ndm>"] }
if {![info exists NETLIST]}    { set NETLIST    "$REPORT_DIR/${DESIGN}_synth.v" }
if {![info exists SDC]}        { set SDC        "$REPORT_DIR/${DESIGN}_synth.sdc" }
if {![info exists DESIGN_LIB]} { set DESIGN_LIB "${DESIGN}.ndm" }

create_lib -technology $TECH_FILE -ref_libs $REF_LIBS $DESIGN_LIB
read_verilog $NETLIST
current_design $DESIGN
link_block
read_sdc $SDC
# Replace this initial floorplan with your PDK/core planning methodology.
initialize_floorplan -core_utilization 0.65 -core_offset {10 10}
place_opt
clock_opt
route_opt
check_routes
report_qor > $REPORT_DIR/pnr_qor.rpt
report_timing > $REPORT_DIR/pnr_timing.rpt
report_area > $REPORT_DIR/pnr_area.rpt
write_def -output $REPORT_DIR/${DESIGN}.def
save_block -as ${DESIGN}_routed
quit
