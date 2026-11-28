# Constraints for examples/vivado-bringup
# HVS PCIe-OPT01 rev.F, xc7k70tfbg676-1

set_property CFGBVS GND                      [current_design]
set_property CONFIG_VOLTAGE 1.8              [current_design]
set_property BITSTREAM.GENERAL.COMPRESS true [current_design]

# 200 MHz differential oscillator, bank 33 (HP, 1.8 V)
set_property -dict {LOC AA10 IOSTANDARD LVDS} [get_ports clk_200mhz_p]
set_property -dict {LOC AB10 IOSTANDARD LVDS} [get_ports clk_200mhz_n]
create_clock -period 5.000 -name clk_200mhz [get_ports clk_200mhz_p]

# 50 MHz oscillator, bank 14.  D24 is the N side of an SRCC pair.
set_property -dict {LOC D24 IOSTANDARD LVCMOS33} [get_ports clk_50mhz]
create_clock -period 20.000 -name clk_50mhz [get_ports clk_50mhz]
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets clk50_ibuf]

# The two oscillators are unrelated; clock_alive and the LEDs cross with
# synchronisers or not at all.
set_clock_groups -asynchronous -group clk_200mhz -group clk_50mhz

# Faceplate LEDs, bank 15, active low
set_property -dict {LOC E15 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[0]}]
set_property -dict {LOC E16 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[1]}]
set_property -dict {LOC E17 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[2]}]
set_property -dict {LOC E18 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[3]}]

# SMD LEDs, bank 14: D5 D3 D6 D4 D8 D7 D10 D9
set_property -dict {LOC D26 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[0]}]
set_property -dict {LOC D25 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[1]}]
set_property -dict {LOC C26 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[2]}]
set_property -dict {LOC C21 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[3]}]
set_property -dict {LOC G25 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[4]}]
set_property -dict {LOC F25 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[5]}]
set_property -dict {LOC E26 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[6]}]
set_property -dict {LOC E25 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports {led[7]}]

# DIP switches, bank 15
set_property -dict {LOC D19 IOSTANDARD LVCMOS33} [get_ports {sw[0]}]
set_property -dict {LOC C19 IOSTANDARD LVCMOS33} [get_ports {sw[1]}]

# UART on J7: DTX (pin 37) = FPGA TX, DRX (pin 38) = FPGA RX, bank 13.
# Pull-up on RX so an unconnected input idles high.
set_property -dict {LOC T19 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8} [get_ports uart_tx]
set_property -dict {LOC U19 IOSTANDARD LVCMOS33 PULLUP true}       [get_ports uart_rx]

# Slow I/O: no timing requirement
set_false_path -to   [get_ports {led_fp_n[*] led[*] uart_tx}]
set_false_path -from [get_ports {sw[*] uart_rx}]
