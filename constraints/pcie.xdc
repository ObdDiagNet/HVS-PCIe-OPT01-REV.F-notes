# PCIe constraints for the HVS (HyVISION SYSTEM) PCIe-OPT01 rev.F,
# part xc7k70tfbg676-1
#
# Source: LiteX platform hyvision_pcie_opt01_revf.py (pcie_x1/x2/x4) and the
# LiteX-WR-NIC target, which uses pcie_x1 on this board.  Pin functions and
# GT sites checked with Vivado (get_package_pins / get_sites).
#
# Add it to a design whose top level has these ports (names as in the
# Xilinx 7 Series PCIe example design):
#
#   input  wire       sys_rst_n,             // PERST#
#   input  wire       sys_clk_p, sys_clk_n,  // 100 MHz PCIe reference clock
#   input  wire [3:0] pci_exp_rxp, pci_exp_rxn,
#   output wire [3:0] pci_exp_txp, pci_exp_txn
#
# For x1 or x2, delete the lines of the unused lanes.
#
# Lanes are on GTX quad 116 (the SFP cages use quad 115, so both can be used
# together).  RX/TX are from the card's side; edge-connector fingers in
# brackets.
#
#   Lane | RX P/N        | TX P/N        | GT site
#   -----+---------------+---------------+--------------------
#     0  | B6/B5 (A16/17)| A4/A3 (B14/15)| GTXE2_CHANNEL_X0Y7
#     1  | C4/C3 (A21/22)| B2/B1 (B19/20)| GTXE2_CHANNEL_X0Y6
#     2  | E4/E3 (A25/26)| D2/D1 (B23/24)| GTXE2_CHANNEL_X0Y5
#     3  | G4/G3 (A29/30)| F2/F1 (B27/28)| GTXE2_CHANNEL_X0Y4
#
# Lane 0 is MGTXRXP3/MGTXTXP3_116 = GTXE2_CHANNEL_X0Y7, i.e. the reversed lane
# order the Xilinx PCIe IP uses by default on Kintex-7, so the IP's own GT
# placement should already match.  The hard block is PCIE_X0Y0 (only one).

# PERST# (finger A11): bank 16, 3.3 V
set_property -dict {LOC D10 IOSTANDARD LVCMOS33 PULLUP true} [get_ports sys_rst_n]
set_false_path -from [get_ports sys_rst_n]

# 100 MHz PCIe reference clock (fingers A13/A14): MGTREFCLK0_116.
# Instantiate an IBUFDS_GTE2 on sys_clk_p/n and feed its O to the PCIe IP.
set_property LOC D6 [get_ports sys_clk_p]
set_property LOC D5 [get_ports sys_clk_n]
create_clock -period 10.000 -name sys_clk [get_ports sys_clk_p]

# Lanes (GT pins need only a LOC; the IOSTANDARD does not apply)
set_property LOC B6 [get_ports {pci_exp_rxp[0]}]
set_property LOC B5 [get_ports {pci_exp_rxn[0]}]
set_property LOC A4 [get_ports {pci_exp_txp[0]}]
set_property LOC A3 [get_ports {pci_exp_txn[0]}]

set_property LOC C4 [get_ports {pci_exp_rxp[1]}]
set_property LOC C3 [get_ports {pci_exp_rxn[1]}]
set_property LOC B2 [get_ports {pci_exp_txp[1]}]
set_property LOC B1 [get_ports {pci_exp_txn[1]}]

set_property LOC E4 [get_ports {pci_exp_rxp[2]}]
set_property LOC E3 [get_ports {pci_exp_rxn[2]}]
set_property LOC D2 [get_ports {pci_exp_txp[2]}]
set_property LOC D1 [get_ports {pci_exp_txn[2]}]

set_property LOC G4 [get_ports {pci_exp_rxp[3]}]
set_property LOC G3 [get_ports {pci_exp_rxn[3]}]
set_property LOC F2 [get_ports {pci_exp_txp[3]}]
set_property LOC F1 [get_ports {pci_exp_txn[3]}]

# Only needed if the IP places the lanes differently (check after
# implementation with: report_property [get_cells -hier -filter {REF_NAME == GTXE2_CHANNEL}] LOC).
# The cell paths depend on the IP instance name (here pcie_7x_0_i):
#set_property LOC GTXE2_CHANNEL_X0Y7 [get_cells {pcie_7x_0_i/inst/inst/gt_top_i/pipe_wrapper_i/pipe_lane[0].gt_wrapper_i/gtx_channel.gtxe2_channel_i}]
#set_property LOC GTXE2_CHANNEL_X0Y6 [get_cells {pcie_7x_0_i/inst/inst/gt_top_i/pipe_wrapper_i/pipe_lane[1].gt_wrapper_i/gtx_channel.gtxe2_channel_i}]
#set_property LOC GTXE2_CHANNEL_X0Y5 [get_cells {pcie_7x_0_i/inst/inst/gt_top_i/pipe_wrapper_i/pipe_lane[2].gt_wrapper_i/gtx_channel.gtxe2_channel_i}]
#set_property LOC GTXE2_CHANNEL_X0Y4 [get_cells {pcie_7x_0_i/inst/inst/gt_top_i/pipe_wrapper_i/pipe_lane[3].gt_wrapper_i/gtx_channel.gtxe2_channel_i}]
#set_property LOC PCIE_X0Y0 [get_cells {pcie_7x_0_i/inst/inst/pcie_top_i/pcie_7x_i/pcie_block_i}]
