# HVS PCIe-OPT01 rev.F board notes

(Kintex-7 **XC7K70T-FBG676-1**, board revision **REV.F**, two SFP cages).
The silkscreen reads "PCIe-OPT01 REV.F". 

There is almost no official SDK or documentation for this card. These notes
collect the pinout, clocks, bank voltages and the SFP/GTX settings that were
confirmed on real hardware, and mark everything else as unverified.

## Verified functionality

| Item | Status |
|---|---|
| JTAG detection and SRAM programming | ✅ openFPGALoader + FT232H |
| 200 MHz differential clock (AA10/AB10) | ✅ |
| Faceplate LEDs E15–E18 (active low) | ✅ |
| SFP reference clock, 156.25 MHz on MGTREFCLK0_115 (H6/H5) | ✅ measured 156.246 MHz |
| **SFP CN1, 1000BASE-X (1G optical Ethernet)** | ✅ links at 1000 Mb/s full duplex to a standard media converter |
| **SFP CN2, 1000BASE-X (1G optical Ethernet)** | ✅ links at 1000 Mb/s full duplex to a standard media converter |
| On-board SMD LEDs (8 fitted) | ✅ |
| DIP switches D19 / C19 | ✅ |
| 50 MHz clock (D24) | ✅ |
| UART on header J7 (DTX/DRX) | ✅ |
| DDR2 (2 chips) | ✅ |
| PCIe | Not tested |
| SPI configuration flash | ✅ |

## Directory layout

| Path | Contents |
|---|---|
| [docs/board.md](docs/board.md) | Board overview: parts, FPGA resources, I/O banks, power, JTAG, flash, LEDs, switches |
| [docs/pinout.md](docs/pinout.md) | Pinout: clocks, LEDs, switches, test points, J7 and J9 headers, SFP, PCIe, DDR2 |
| [docs/sfp.md](docs/sfp.md) | 1000BASE-X on the SFP cages: the 156.25 MHz refclk problem and the fix, verified results |
| [docs/jtag.md](docs/jtag.md) | JTAG connectors J11/J13, 1.8 V levels, programming commands |
| [docs/uart.md](docs/uart.md) | UART on J7 (DTX/DRX), wiring to a USB-UART adapter |
| [docs/pcie.md](docs/pcie.md) | PCIe lanes, reference clock, PERST#, GT sites |
| [docs/build_setup.md](docs/build_setup.md) | Tool versions used, building with Vivado on Windows and Linux, LiteX |
| [constraints/](constraints/) | Master XDC for the whole board (everything commented out) and a PCIe XDC |
| [data/j7_pinout.csv](data/j7_pinout.csv) | J7 pin map in machine-readable form |
| [patches/](patches/) | Proposed comment patch for the LiteX-WR-NIC target (UART location) |
| [examples/vivado-bringup/](examples/vivado-bringup/) | Bring-up bitstream: LEDs, switches, both clocks, UART "hello" on J7 |

## Key points to know first

- **Power comes from the PCIe slot** (all tests used a slot or a riser). A
  `PCI_12V / +12V` jumper suggests an external 12 V input, but that hasn't
  been checked ([docs/board.md](docs/board.md#power)).
- **The JTAG VREF is 1.8 V.** Don't connect a 3.3 V-only programmer directly.
  Use J13; pin order is TMS, TDI, TDO, TCK, GND, VREF
  ([docs/jtag.md](docs/jtag.md)).
- **The SFP reference clock is 156.25 MHz, not 125 MHz.** The Xilinx
  1G/2.5G PCS/PMA core ignores its `RefClkRate` setting on 7-series and runs
  the link at 1.5625 Gb/s instead of 1.25 Gb/s. Two of these boards still
  link to each other, but standard 1G equipment won't. The fix is two XDC
  overrides ([docs/sfp.md](docs/sfp.md)).
- **The main clock is the 200 MHz oscillator on AA10/AB10** (bank 33, an HP
  bank at 1.8 V). Use `LVDS` or `DIFF_SSTL18_II`, not a 3.3 V standard.
- **The 50 MHz clock on D24 is the N side of an SRCC pair.** Vivado needs
  `CLOCK_DEDICATED_ROUTE FALSE` for it, and the vendor notes that it doesn't
  work on some boards. Prefer the 200 MHz clock.
- **Banks 33 and 34 are HP banks** (max 1.8 V; DDR2 and the 200 MHz clock).
  Don't connect 3.3 V signals to them.

## GPIO and bank voltages (summary)

Bank types come from the Vivado package data for XC7K70T-FBG676. The
voltages are what all known designs use for these banks; they haven't been
measured on the board.

| Bank | Type | Voltage | What's on it |
|---|---|---|---|
| 13 | HR | 3.3 V (LVCMOS33) | J7 header (part), J9 header, UART DTX/DRX |
| 14 | HR | 3.3 V (LVCMOS33) | J7 header (part), SMD LEDs, 50 MHz clock, config flash |
| 15 | HR | 3.3 V (LVCMOS33) | Faceplate LEDs, DIP switches, test points |
| 16 | HR | 3.3 V (LVCMOS33) | SFP control/I2C, PCIe PERST#, test points |
| 33 | **HP** | 1.8 V | 200 MHz clock, DDR2 address/control |
| 34 | **HP** | 1.8 V | DDR2 data |
| 0 | config | 1.8 V | JTAG (VREF 1.8 V) |
| 115 | GTX | — | SFP CN1 (lane 3), SFP CN2 (lane 2), 156.25 MHz refclk |
| 116 | GTX | — | PCIe lanes 0–3, 100 MHz PCIe refclk |

| Use | Pin | Status |
|---|---|---|
| Clock, 200 MHz | AA10 / AB10 (LVDS) | Verified |
| Clock, 50 MHz | D24 (LVCMOS33) | Verified. Needs `CLOCK_DEDICATED_ROUTE FALSE` |
| Faceplate LEDs | E15, E16, E17, E18 (LVCMOS33, active low) | Verified |
| SMD LEDs (8 fitted) | D26, D25, C26, C21, G25, F25, E26, E25 (LVCMOS33) | Verified |
| DIP switches | D19 / C19 (LVCMOS33) | Verified |
| SFP CN1 TX_DISABLE / LOS / RS0 / RS1 | B9 / C11 / D9 / D11 | Verified |
| UART TX / RX (J7 DTX / DRX) | T19 / U19 (LVCMOS33) | Verified |

## About vendor materials

After consideration, the vendor material that came with the board (pin table, sample projects, bitstreams) is not published here.
This repository holds only results from measurements and tests on the board and from cross-checking the material. Where the material and the hardware disagree (the DDR3 IOSTANDARD, the bank 14 voltage and so on), each document says so.

## Related repositories

- [applesorce/k7-160t-dp-litex](https://github.com/applesorce/k7-160t-dp-litex): LiteX platform/target with working 512 MB DDR3 (LiteDRAM + Vivado, BSD-2-Clause)
- [applesorce/K7-160t-dp-UberDDR3](https://github.com/applesorce/K7-160t-dp-UberDDR3): UberDDR3 running standalone. Zero errors in a BIST over the full 512 MB (a separate repository because it's GPLv3)

## License

[BSD-2-Clause](LICENSE)
