if {[info commands read_lef] ne ""} { read_lef $::env(TLEF); read_lef $::env(CLEF) }
read_liberty $::env(LIB)
read_verilog labs/lab04/ternary_conv_gf180.v
link_design ternary_conv
read_sdc $::env(SDC)
puts "==== check_setup (unconstrained endpoints, unclocked regs, missing delays)"
check_setup -verbose
puts "==== worst slack"
report_worst_slack -max
report_worst_slack -min
report_tns
group_path -name in2reg  -from [all_inputs]  -to [all_registers -data_pins]
group_path -name reg2reg -from [all_registers -clock_pins] -to [all_registers -data_pins]
group_path -name reg2out -from [all_registers -clock_pins] -to [all_outputs]
puts "==== worst path per group (setup)"
report_checks -path_delay max -group_path_count 1 -format end
puts "==== worst path per group (hold)"
report_checks -path_delay min -group_path_count 1 -format end
