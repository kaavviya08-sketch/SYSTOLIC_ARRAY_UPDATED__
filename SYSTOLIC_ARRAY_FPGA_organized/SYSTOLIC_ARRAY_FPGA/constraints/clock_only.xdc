## ZedBoard 100 MHz PL Clock
## FPGA: XC7Z020CLG484-1
## Clock pin: Y9

set_property -dict {PACKAGE_PIN Y9 IOSTANDARD LVCMOS33} [get_ports clk]

create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} -add [get_ports clk]

