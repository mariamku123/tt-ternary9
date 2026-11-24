# Educational SDC for the ternary_conv core (Lab 5). NOT used by the TT flow.
create_clock -name core_clk -period 20.0 [get_ports clk]
set_clock_uncertainty 0.5 [get_clocks core_clk]
set_input_delay  2.0 -clock core_clk [get_ports {din[*] load_w strobe clear}]
set_output_delay 2.0 -clock core_clk [get_ports {y[*] out_valid all_skip w_ready}]
set_input_delay 0.0 -clock core_clk [get_ports rst_n]  ;# reference only
set_false_path -from [get_ports rst_n]          ;# async reset: not a synchronous data path
