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
| [docs/board.md](docs/board.md) | Board overview: parts, power, JTAG, LEDs, flash, I/O banks |
| [docs/pinout.md](docs/pinout.md) | Pinout: 57 GPIO test points, 70 DDR3 signals, PCIe/GT |
| [docs/ddr3.md](docs/ddr3.md) | How to get DDR3 running, settings specific to this board, debugging findings |
| [docs/jtag.md](docs/jtag.md) | JTAG connector pin order; wiring table for building a programmer from an Akizuki AE-FT232HL + AE-LCNV4-MOSFET |
| [docs/uart.md](docs/uart.md) | UART wiring (TP3/TP4), using JTAG and UART at the same time |
| [docs/ubuntu_setup.md](docs/ubuntu_setup.md) | Environment setup on Ubuntu 24.04 (Vivado 2025.2, openFPGALoader, LiteX, openXC7) and the versions tested |
| [mig/](mig/) | Vivado MIG (DDR3) configuration file (`.prj`), block design, MicroBlaze test firmware |
| [examples/openxc7-led/](examples/openxc7-led/) | Minimal LED blink example (open-source toolchain) |

## Key points to know first

- **Power is 12 V.** There are two ways to supply it ([docs/board.md](docs/board.md#power)).
  - Through connector J4. The mating part is a Molex 2.5 mm pitch wire-to-board housing, 2 positions (5264-02). Left is 12 V, right is GND.
  - Plug the board into a PCIe riser of the kind used for crypto mining and power it from the PCIe slot.
- **The JTAG VREF is 1.8 V** (measured about 1.9 V). Don't connect a 3.3 V-only programmer directly. Starting from the DIP switch side, the connector pin order is TMS, TDI, TDO, TCK, GND, VREF ([docs/jtag.md](docs/jtag.md)).
- **DDR3 uses `SSTL15` without DCI.** The `SSTL15_T_DCI` in the vendor material is wrong; used as is, calibration fails completely.
- **Bank 32 (TP55–58) is an HP bank**, max 1.8 V. Don't connect 3.3 V signals to it.
- **TP22 (D23)** is the other half of the differential pair of clock pin D24. Don't use it as general-purpose I/O.

## GPIO and bank voltages (summary of findings)

There are 57 GPIO test points. The TP-number-to-FPGA-pin table and a drawing of where they sit on the board are in [docs/pinout.md](docs/pinout.md).

| Bank | Type | Voltage | Test points |
|---|---|---|---|
| 12 | HR | VCCO not measured. TP3/TP4 work as an LVCMOS33 UART | TP3–8, TP38, TP41, TP42, TP45, TP46, TP49–54, TP60–66 |
| 13 | HR | **3.3 V measured** (TP10, TP13, TP33) | TP1, TP2, TP9–14, TP31–37, TP39, TP40, TP43, TP44 |
| 14 | HR | **3.3 V measured** (TP23, TP25, TP29) | TP21–30 (don't use TP22) |
| 32 | **HP** | Not measured. **Max 1.8 V** | TP55–58 |
| 33 / 34 | HP | 1.5 V (SSTL15) | DDR3 only |
| 0 | — | **1.8 V** (JTAG VREF measured about 1.9 V) | JTAG |

| Use | Pin | Status |
|---|---|---|
| Clock, 50 MHz | D24 (LVCMOS33) | Verified on hardware |
| LED D5 | C21 (LVCMOS33) | Verified on hardware. The other 11 LEDs are on a circuit separate from the GPIO test points |
| UART TX / RX | TP3 (V23) / TP4 (U22) | Verified on hardware |

The vendor's LED sample sets the clock and LED to `LVCMOS18`, but bank 14 measures 3.3 V. Use `LVCMOS33` in your own designs.

## About vendor materials

After consideration, the vendor material that came with the board (pin table, sample projects, bitstreams) is not published here.
This repository holds only results from measurements and tests on the board and from cross-checking the material. Where the material and the hardware disagree (the DDR3 IOSTANDARD, the bank 14 voltage and so on), each document says so.

## Related repositories

- [applesorce/k7-160t-dp-litex](https://github.com/applesorce/k7-160t-dp-litex): LiteX platform/target with working 512 MB DDR3 (LiteDRAM + Vivado, BSD-2-Clause)
- [applesorce/K7-160t-dp-UberDDR3](https://github.com/applesorce/K7-160t-dp-UberDDR3): UberDDR3 running standalone. Zero errors in a BIST over the full 512 MB (a separate repository because it's GPLv3)

## License

[BSD-2-Clause](LICENSE)
