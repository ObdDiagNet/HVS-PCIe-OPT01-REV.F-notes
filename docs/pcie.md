# PCIe

## Pins

All four lanes are on **GTX quad 116**. The SFP cages use quad 115, so PCIe
and both cages can run at the same time. RX/TX are from the card's point of
view; edge-connector finger numbers are in brackets.

| Lane | RX P/N | TX P/N | GT site |
|---|---|---|---|
| 0 | B6/B5 (A16/A17) | A4/A3 (B14/B15) | GTXE2_CHANNEL_X0Y7 |
| 1 | C4/C3 (A21/A22) | B2/B1 (B19/B20) | GTXE2_CHANNEL_X0Y6 |
| 2 | E4/E3 (A25/A26) | D2/D1 (B23/B24) | GTXE2_CHANNEL_X0Y5 |
| 3 | G4/G3 (A29/A30) | F2/F1 (B27/B28) | GTXE2_CHANNEL_X0Y4 |

| Signal | Pin |
|---|---|
| REFCLK P / N (fingers A13/A14) | D6 / D5 = `MGTREFCLK0P/N_116`, 100 MHz |
| PERST# (finger A11) | D10, bank 16, LVCMOS33 |
| Hard block | `PCIE_X0Y0` (the only one) |

Lane 0 is `MGTX*3_116` = `GTXE2_CHANNEL_X0Y7`, the reversed lane order that
the Xilinx 7 Series PCIe IP uses by default on Kintex-7. The IP's own GT
placement should therefore already match. After implementation, check with:

```tcl
report_property [get_cells -hier -filter {REF_NAME == GTXE2_CHANNEL}] LOC
```

## XDC

[../constraints/pcie.xdc](../constraints/pcie.xdc) has the constraints for a
top level with the port names of the Xilinx PCIe example design
(`sys_rst_n`, `sys_clk_p/n`, `pci_exp_rxp/rxn/txp/txn`). For x1 or x2, delete
the unused lanes. Feed `sys_clk_p/n` into an `IBUFDS_GTE2` and pass its
output to the PCIe IP.

## Host notes

- The card is a PCIe x4 card. It works in x4, x8 and x16 slots, and in an
  x1 slot only through an open-ended slot or a riser.
- The host must see the FPGA configured within the PCIe enumeration window,
  about 100 ms after power-up. 
