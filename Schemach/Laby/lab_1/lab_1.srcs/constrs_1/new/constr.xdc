create_clock -period 10.000 -name sys_clk -waveform {0.000 5.000} -add
[get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
set_property PACKAGE_PIN E3 [get_ports clk]

set_property PACKAGE_PIN M18 [get_ports speed_up]
set_property IOSTANDARD LVCMOS33 [get_ports speed_up]
set_property PACKAGE_PIN P18 [get_ports speed_down]
set_property IOSTANDARD LVCMOS33 [get_ports speed_down]

set_property PACKAGE_PIN P17 [get_ports brightness_down]
set_property IOSTANDARD LVCMOS33 [get_ports brightness_down]
set_property PACKAGE_PIN M17 [get_ports brightness_up]
set_property IOSTANDARD LVCMOS33 [get_ports brightness_up]

set_property PACKAGE_PIN N17 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]

set_property PACKAGE_PIN N15 [get_ports {r_out}]
set_property IOSTANDARD LVCMOS33 [get_ports {r_out}]
