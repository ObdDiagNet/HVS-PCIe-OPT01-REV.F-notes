# HVS PCIe-OPT01 rev.F board overview

The board is the **HVS PCIe-OPT01** from HyVISION SYSTEM. Its silkscreen
reads "HVS / HyVISION SYSTEM", "PCIe-OPT01" and "REV.F". It's a PCIe card
with a Kintex-7, two SFP cages on the bracket and DDR2 memory, and has
almost no official SDK or examples.

## Main components

| Item | Details | Source |
|---|---|---|
| FPGA | Xilinx Kintex-7 **XC7K70T-FBG676-1** | Recognized via JTAG (IDCODE 0x3647093). Chip markings are hidden by the heatsink and cannot be confirmed. |
| DDR2 | Samsung **K4T1G164QG-BCE7** ×2 (1Gbit x16 ×2 = 32bit / 256MB) | Verified on the board |
| Config flash | Micron **N25Q64**(64Mbit / 8MB、SPI) | Detected by openFPGALoader | 
| Clocks | 200 MHz differential oscillator (AA10/AB10); 50 MHz oscillator (D24); 156.25 MHz GTX refclk (MGTREFCLK0_115); PCIe 100 MHz from the slot | 200 MHz and 156.25 MHz verified; 156.25 MHz measured at 156.246 MHz |
| Optical | 2 SFP cages: CN1 (upper) and CN2 (lower) | Both verified with 1G modules |
| Host interface | PCIe edge connector, x4 wired | Not tested |
| Headers | J7 (2×20), J9 (2×8 extension), J13 (6-pin JTAG) |
| Cooling | Heatsink and fan on the FPGA |

## FPGA resources (XC7K70T)

| Resource | Count |
|---|---|
| Slices | 10,250 (41,000 LUTs, 82,000 flip-flops) |
| Block RAM | 135 × 36 Kb = 4,860 Kb |
| DSP48E1 | 240 |
| User I/O (FBG676) | 300 (HR 200 + HP 100) |
| GTX transceivers | 8 (quads 115 and 116), max 6.6 Gb/s at speed grade -1 |
| MMCM / PLL / BUFGCTRL | 6 / 6 / 32 |
| Other | XADC, PCIe Gen2 hard block (1) |

Expected JTAG IDCODE: `0x3647093` (XC7K70T).

## I/O banks

| Bank | Type | Use |
|---|---|---|
| 13, 14 | HR (max 3.3 V) | J7 and J9 headers, SMD LEDs, 50 MHz clock, UART, config flash (bank 14) |
| 15 | HR | Faceplate LEDs, DIP switches, test points |
| 16 | HR | SFP control and I2C, PCIe PERST#, test points |
| 33, 34 | **HP (max 1.8 V)** | 200 MHz clock (bank 33), DDR2 |
| 115 | GTX | SFP CN1 / CN2, 156.25 MHz refclk |
| 116 | GTX | PCIe, 100 MHz refclk |

All designs drive banks 13–16 with LVCMOS33. Details are in
[pinout.md](pinout.md).

## Power

The card is powered from the PCIe slot (all known tests used a PCIe slot or
riser). The silkscreen shows rails labelled +1.0V, +1.8V and +3.3V.
Near the top-left corner there's a jumper labelled `PCI_12V / +12V`, which
suggests the 12 V input can also come from an external connector. This
hasn't been checked, and the current draw hasn't been measured.

## JTAG

JTAG runs at **1.8 V** (VREF 1.8 V). There is 6-pin connectors, J13, with pin order TMS, TDI, TDO, TCK, GND, VREF. See [jtag.md](jtag.md).

## Configuration flash backup

Before writing anything to the flash, save the factory contents over JTAG.
This hasn't been done on this board yet. The flash size is unknown, so detect
it first:

```sh
openFPGALoader -c <cable> --fpga-part xc7k70tfbg676 --detect
openFPGALoader -c <cable> --fpga-part xc7k70tfbg676 -m <build>.bit
```

## LEDs

There are two separate groups.

**Faceplate LEDs** (through-hole, at the bracket, one red/green pair per SFP
cage). Active low, verified.

| LED | FPGA pin | Bank | Vendor meaning |
|---|---|---|---|
| red 1 | E15 | 15 | fibre present, CN1 |
| green 1 | E16 | 15 | link locked, CN1 |
| red 2 | E17 | 15 | fibre present, CN2 |
| green 2 | E18 | 15 | link locked, CN2 |

**SMD LEDs on the board.** Eight are fitted. Polarity is active high.

| Designator | FPGA pin | Bank | LiteX resource |
|---|---|---|---|
| D5 | D26 | 14 | `user_led 0` |
| D3 | D25 | 14 | `user_led 1` |
| D6 | C26 | 14 | `user_led 2` |
| D4 | C21 | 14 | `user_led 3` |
| D8 | G25 | 14 | `user_led 4` |
| D7 | F25 | 14 | `user_led 5` |
| D10 | E26 | 14 | `user_led 6` |
| D9 | E25 | 14 | `user_led 7` |

D12 (J26), D14 (J25), D13 (H26) and D15 (G26) not mounted.

## DIP switches

A 2-position DIP switch, D19 and C19 (bank 15, LVCMOS33). They are active-high: it reads 1 when the switch is ON.
