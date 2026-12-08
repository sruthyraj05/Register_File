# 32x32 3R2W register file constraints.
set CLK_PERIOD 1.0
create_clock -name clk_i -period $CLK_PERIOD [get_ports clk_i]
set_clock_uncertainty 0.05 [get_clocks clk_i]
set_input_delay  0.20 -clock clk_i [remove_from_collection [all_inputs] [get_ports {clk_i rst_ni}]]
set_output_delay 0.20 -clock clk_i [all_outputs]
set_input_transition 0.05 [all_inputs]
set_load 0.02 [all_outputs]
set_false_path -from [get_ports rst_ni]
# Reads are asynchronous but still constrained as paths from address inputs.
set_max_delay 0.80 -from [get_ports {raddr0_i raddr1_i raddr2_i}] -to [get_ports {rdata0_o rdata1_o rdata2_o}]
