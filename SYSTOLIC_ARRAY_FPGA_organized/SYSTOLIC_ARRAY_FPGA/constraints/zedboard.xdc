
## ZedBoard - XC7Z020CLG484-1

## 100 MHz PL Clock
set_property -dict {PACKAGE_PIN Y9 IOSTANDARD LVCMOS33} [get_ports clk]

create_clock -period 10.000 -name sys_clk_pin \
    -waveform {0.000 5.000} [get_ports clk]

## Reset Button
set_property -dict {PACKAGE_PIN G22 IOSTANDARD LVCMOS33} [get_ports btn_reset]

## Start Button
set_property -dict {PACKAGE_PIN F22 IOSTANDARD LVCMOS33} [get_ports btn_start]

## Busy LED
set_property -dict {PACKAGE_PIN T22 IOSTANDARD LVCMOS33} [get_ports led_busy]

## Done LED
set_property -dict {PACKAGE_PIN T21 IOSTANDARD LVCMOS33} [get_ports led_done]
