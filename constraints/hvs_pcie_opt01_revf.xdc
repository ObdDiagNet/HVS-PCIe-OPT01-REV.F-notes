## Master XDC for the HVS (HyVISION SYSTEM) PCIe-OPT01 rev.F
## Part: xc7k70tfbg676-1
##
## Every pin is commented out. Uncomment the lines you need and rename the
## ports to match your top level.
##
## Status tags:  [verified]  used in a design tested on the board
##               [litex]     from the LiteX platform / vendor table, not tested here
##
## Sources: docs/pinout.md in this repository.

## ---------------------------------------------------------------------------
## Configuration (bank 0 at 1.8 V, JTAG VREF 1.8 V)              [verified]
## ---------------------------------------------------------------------------
set_property CFGBVS GND                      [current_design]
set_property CONFIG_VOLTAGE 1.8              [current_design]
set_property BITSTREAM.GENERAL.COMPRESS true [current_design]

## ---------------------------------------------------------------------------
## Clocks
## ---------------------------------------------------------------------------
## 200 MHz differential oscillator, bank 33 (HP, 1.8 V)           [verified]
#set_property -dict {LOC AA10 IOSTANDARD LVDS} [get_ports clk_200mhz_p]
#set_property -dict {LOC AB10 IOSTANDARD LVDS} [get_ports clk_200mhz_n]
#create_clock -period 5.000 -name clk_200mhz [get_ports clk_200mhz_p]

## 50 MHz oscillator, bank 14. N side of an SRCC pair: needs
## CLOCK_DEDICATED_ROUTE FALSE. The vendor warns that it doesn't work on
## some boards.                                                     [litex]
#set_property -dict {LOC D24 IOSTANDARD LVCMOS33} [get_ports clk_50mhz]
#create_clock -period 20.000 -name clk_50mhz [get_ports clk_50mhz]
#set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets clk_50mhz_IBUF]

## ---------------------------------------------------------------------------
## Faceplate LEDs, bank 15, active low                              [verified]
## ---------------------------------------------------------------------------
#set_property -dict {LOC E15 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[0]}] ;# red 1   (CN1)
#set_property -dict {LOC E16 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[1]}] ;# green 1 (CN1)
#set_property -dict {LOC E17 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[2]}] ;# red 2   (CN2)
#set_property -dict {LOC E18 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 12} [get_ports {led_fp_n[3]}] ;# green 2 (CN2)

## ---------------------------------------------------------------------------
## SMD LEDs, bank 14, polarity uncertain                            [litex]
## ---------------------------------------------------------------------------
#set_property -dict {LOC D26 IOSTANDARD LVCMOS33} [get_ports {led[0]}] ;# D5
#set_property -dict {LOC D25 IOSTANDARD LVCMOS33} [get_ports {led[1]}] ;# D3
#set_property -dict {LOC C26 IOSTANDARD LVCMOS33} [get_ports {led[2]}] ;# D6
#set_property -dict {LOC C21 IOSTANDARD LVCMOS33} [get_ports {led[3]}] ;# D4
#set_property -dict {LOC G25 IOSTANDARD LVCMOS33} [get_ports {led[4]}] ;# D8
#set_property -dict {LOC F25 IOSTANDARD LVCMOS33} [get_ports {led[5]}] ;# D7
#set_property -dict {LOC E26 IOSTANDARD LVCMOS33} [get_ports {led[6]}] ;# D10
#set_property -dict {LOC E25 IOSTANDARD LVCMOS33} [get_ports {led[7]}] ;# D9

## ---------------------------------------------------------------------------
## DIP switches, bank 15                                            [litex]
## ---------------------------------------------------------------------------
#set_property -dict {LOC D19 IOSTANDARD LVCMOS33} [get_ports {sw[0]}]
#set_property -dict {LOC C19 IOSTANDARD LVCMOS33} [get_ports {sw[1]}]

## ---------------------------------------------------------------------------
## UART on J7 (DTX = FPGA TX, DRX = FPGA RX), bank 13               [litex]
## ---------------------------------------------------------------------------
#set_property -dict {LOC T19 IOSTANDARD LVCMOS33} [get_ports uart_tx] ;# J7-37 DTX
#set_property -dict {LOC U19 IOSTANDARD LVCMOS33 PULLUP true} [get_ports uart_rx] ;# J7-38 DRX

## ---------------------------------------------------------------------------
## SFP reference clock, 156.25 MHz, MGTREFCLK0_115                  [verified]
## ---------------------------------------------------------------------------
#set_property LOC H6 [get_ports sfp_mgt_refclk_p]
#set_property LOC H5 [get_ports sfp_mgt_refclk_n]
#create_clock -period 6.400 -name sfp_mgt_refclk [get_ports sfp_mgt_refclk_p]

## ---------------------------------------------------------------------------
## SFP CN1 (upper cage), GTX quad 115 lane 3                        [verified]
## ---------------------------------------------------------------------------
#set_property LOC J4 [get_ports sfp_1_rx_p] ;# MGTXRXP3_115
#set_property LOC J3 [get_ports sfp_1_rx_n]
#set_property LOC H2 [get_ports sfp_1_tx_p] ;# MGTXTXP3_115
#set_property LOC H1 [get_ports sfp_1_tx_n]
#set_property -dict {LOC B9  IOSTANDARD LVCMOS33} [get_ports sfp_1_tx_disable]
#set_property -dict {LOC C11 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_1_los]
#set_property -dict {LOC D9  IOSTANDARD LVCMOS33} [get_ports sfp_1_rs0]
#set_property -dict {LOC D11 IOSTANDARD LVCMOS33} [get_ports sfp_1_rs1]
## CN1 pins below:                                                  [litex]
#set_property -dict {LOC C9  IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_1_mod_abs]
#set_property -dict {LOC A9  IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_1_tx_fault]
#set_property -dict {LOC A10 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_1_sda]
#set_property -dict {LOC B10 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_1_scl]

## ---------------------------------------------------------------------------
## SFP CN2 (lower cage), GTX quad 115 lane 2
## (link verified CN1<->CN2; control pins from LiteX)
## ---------------------------------------------------------------------------
#set_property LOC L4 [get_ports sfp_2_rx_p] ;# MGTXRXP2_115
#set_property LOC L3 [get_ports sfp_2_rx_n]
#set_property LOC K2 [get_ports sfp_2_tx_p] ;# MGTXTXP2_115
#set_property LOC K1 [get_ports sfp_2_tx_n]
#set_property -dict {LOC E12 IOSTANDARD LVCMOS33} [get_ports sfp_2_tx_disable]
#set_property -dict {LOC C14 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_2_los]
#set_property -dict {LOC F14 IOSTANDARD LVCMOS33} [get_ports sfp_2_rs0]
#set_property -dict {LOC D14 IOSTANDARD LVCMOS33} [get_ports sfp_2_rs1]
#set_property -dict {LOC C13 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_2_mod_abs]
#set_property -dict {LOC C12 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_2_tx_fault]
#set_property -dict {LOC E13 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_2_sda]
#set_property -dict {LOC D13 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sfp_2_scl]

## 1000BASE-X with the Xilinx PCS/PMA core and the 156.25 MHz refclk needs
## the CPLL and MMCM overrides in docs/sfp.md.

## ---------------------------------------------------------------------------
## J7 header ("DVP" group), banks 13/14                             [litex]
## Pin numbers derived, see docs/pinout.md
## ---------------------------------------------------------------------------
#set_property -dict {LOC J23 IOSTANDARD LVCMOS33} [get_ports {j7[3]}]  ;# B0_0
#set_property -dict {LOC H24 IOSTANDARD LVCMOS33} [get_ports {j7[4]}]  ;# B0_1
#set_property -dict {LOC L23 IOSTANDARD LVCMOS33} [get_ports {j7[5]}]  ;# B0_2
#set_property -dict {LOC K23 IOSTANDARD LVCMOS33} [get_ports {j7[6]}]  ;# B0_3
#set_property -dict {LOC G24 IOSTANDARD LVCMOS33} [get_ports {j7[7]}]  ;# B0_4
#set_property -dict {LOC F24 IOSTANDARD LVCMOS33} [get_ports {j7[8]}]  ;# B0_5
#set_property -dict {LOC F23 IOSTANDARD LVCMOS33} [get_ports {j7[9]}]  ;# B0_6
#set_property -dict {LOC E23 IOSTANDARD LVCMOS33} [get_ports {j7[10]}] ;# B0_7
#set_property -dict {LOC M19 IOSTANDARD LVCMOS33} [get_ports {j7[11]}] ;# G0_0
#set_property -dict {LOC C24 IOSTANDARD LVCMOS33} [get_ports {j7[12]}] ;# G0_1
#set_property -dict {LOC C22 IOSTANDARD LVCMOS33} [get_ports {j7[13]}] ;# G0_2
#set_property -dict {LOC N21 IOSTANDARD LVCMOS33} [get_ports {j7[14]}] ;# G0_3
#set_property -dict {LOC M21 IOSTANDARD LVCMOS33} [get_ports {j7[15]}] ;# G0_4
#set_property -dict {LOC L22 IOSTANDARD LVCMOS33} [get_ports {j7[16]}] ;# G0_5
#set_property -dict {LOC K22 IOSTANDARD LVCMOS33} [get_ports {j7[17]}] ;# G0_6
#set_property -dict {LOC J21 IOSTANDARD LVCMOS33} [get_ports {j7[18]}] ;# G0_7
#set_property -dict {LOC H22 IOSTANDARD LVCMOS33} [get_ports {j7[21]}] ;# R0_0
#set_property -dict {LOC G22 IOSTANDARD LVCMOS33} [get_ports {j7[22]}] ;# R0_1
#set_property -dict {LOC F22 IOSTANDARD LVCMOS33} [get_ports {j7[23]}] ;# R0_2
#set_property -dict {LOC E21 IOSTANDARD LVCMOS33} [get_ports {j7[24]}] ;# R0_3
#set_property -dict {LOC D21 IOSTANDARD LVCMOS33} [get_ports {j7[25]}] ;# R0_4
#set_property -dict {LOC N19 IOSTANDARD LVCMOS33} [get_ports {j7[26]}] ;# R0_5
#set_property -dict {LOC P20 IOSTANDARD LVCMOS33} [get_ports {j7[27]}] ;# R0_6
#set_property -dict {LOC P21 IOSTANDARD LVCMOS33} [get_ports {j7[28]}] ;# R0_7
#set_property -dict {LOC R22 IOSTANDARD LVCMOS33} [get_ports {j7[29]}] ;# CC_D0
#set_property -dict {LOC T22 IOSTANDARD LVCMOS33} [get_ports {j7[30]}] ;# CC_D1
#set_property -dict {LOC R21 IOSTANDARD LVCMOS33} [get_ports {j7[31]}] ;# CC_D2
#set_property -dict {LOC T20 IOSTANDARD LVCMOS33} [get_ports {j7[32]}] ;# CC_D3
#set_property -dict {LOC U20 IOSTANDARD LVCMOS33} [get_ports {j7[33]}] ;# LVAL
#set_property -dict {LOC T18 IOSTANDARD LVCMOS33} [get_ports {j7[34]}] ;# FVAL
#set_property -dict {LOC M20 IOSTANDARD LVCMOS33} [get_ports {j7[35]}] ;# DVAL
#set_property -dict {LOC D23 IOSTANDARD LVCMOS33} [get_ports {j7[36]}] ;# PCLK (SRCC)
## j7[37] = DTX (T19), j7[38] = DRX (U19): see the UART section above

## ---------------------------------------------------------------------------
## J9 extension header, bank 13                                     [litex]
## ---------------------------------------------------------------------------
#set_property -dict {LOC N26 IOSTANDARD LVCMOS33} [get_ports {j9[1]}]
#set_property -dict {LOC P26 IOSTANDARD LVCMOS33} [get_ports {j9[2]}]
#set_property -dict {LOC M25 IOSTANDARD LVCMOS33} [get_ports {j9[3]}]
#set_property -dict {LOC M26 IOSTANDARD LVCMOS33} [get_ports {j9[4]}]
#set_property -dict {LOC K25 IOSTANDARD LVCMOS33} [get_ports {j9[5]}]
#set_property -dict {LOC K26 IOSTANDARD LVCMOS33} [get_ports {j9[6]}]
#set_property -dict {LOC T23 IOSTANDARD LVCMOS33} [get_ports {j9[7]}]
#set_property -dict {LOC T24 IOSTANDARD LVCMOS33} [get_ports {j9[8]}]
#set_property -dict {LOC P24 IOSTANDARD LVCMOS33} [get_ports {j9[9]}]
#set_property -dict {LOC R23 IOSTANDARD LVCMOS33} [get_ports {j9[10]}]
#set_property -dict {LOC N22 IOSTANDARD LVCMOS33} [get_ports {j9[11]}]
#set_property -dict {LOC P23 IOSTANDARD LVCMOS33} [get_ports {j9[12]}]
#set_property -dict {LOC M24 IOSTANDARD LVCMOS33} [get_ports {j9[13]}]
#set_property -dict {LOC N24 IOSTANDARD LVCMOS33} [get_ports {j9[14]}]
#set_property -dict {LOC L24 IOSTANDARD LVCMOS33} [get_ports {j9[15]}]
#set_property -dict {LOC M22 IOSTANDARD LVCMOS33} [get_ports {j9[16]}]

## ---------------------------------------------------------------------------
## Test points, banks 15/16                                         [litex]
## ---------------------------------------------------------------------------
#set_property -dict {LOC A15 IOSTANDARD LVCMOS33} [get_ports {tp[1]}]
#set_property -dict {LOC C16 IOSTANDARD LVCMOS33} [get_ports {tp[2]}]
#set_property -dict {LOC B15 IOSTANDARD LVCMOS33} [get_ports {tp[3]}]
#set_property -dict {LOC D16 IOSTANDARD LVCMOS33} [get_ports {tp[4]}]
#set_property -dict {LOC B14 IOSTANDARD LVCMOS33} [get_ports {tp[5]}]
#set_property -dict {LOC A14 IOSTANDARD LVCMOS33} [get_ports {tp[6]}]
#set_property -dict {LOC C17 IOSTANDARD LVCMOS33} [get_ports {tp[7]}]
#set_property -dict {LOC D18 IOSTANDARD LVCMOS33} [get_ports {tp[8]}]
#set_property -dict {LOC C18 IOSTANDARD LVCMOS33} [get_ports {tp[9]}]

## ---------------------------------------------------------------------------
## PCIe: see constraints/pcie.xdc                                   [litex]
## DDR2: see docs/pinout.md (use the MIG or LiteDRAM pin files)     [litex]
## ---------------------------------------------------------------------------
