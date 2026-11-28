# HVS PCIe-OPT01 rev.F pinout

FPGA package pin names (for example E15), board reference designators (for
example LED D5, connector J7) and header pin numbers are three separate
namespaces. The SMD LED D5 is on FPGA pin D26, and FPGA pin D5 is a PCIe
refclk pin. Tables give "designator (FPGA pin)" where both appear.

Bank numbers and pin functions come from the Vivado package data for
XC7K70T-FBG676. Pin assignments come from the vendor pin table, the LiteX
platform `hyvision_pcie_opt01_revf.py` and designs tested on the board; the
status column says which.

## Clocks

| Signal | FPGA pin | Bank | IOSTANDARD | Status |
|---|---|---|---|---|
| clk200 P / N | AA10 / AB10 (`IO_L14P/N_T2_SRCC_33`) | 33 (HP, 1.8 V) | `LVDS` (also `DIFF_SSTL18_II` in LiteX) | Verified. Use `DIFF_TERM FALSE` |
| clk50 | D24 (`IO_L11N_T1_SRCC_14`) | 14 | LVCMOS33 | Not tested |
| SFP refclk P / N | H6 / H5 (`MGTREFCLK0P/N_115`) | 115 | — | Verified, 156.25 MHz (measured 156.246 MHz) |
| PCIe refclk P / N | D6 / D5 (`MGTREFCLK0P/N_116`) | 116 | — | Not tested, 100 MHz from the slot |
| — | K6 / K5 (`MGTREFCLK1P/N_115`) | 115 | — | Unknown whether anything is connected |

- **D24 is the N side of an SRCC pair**, and its P side (D23) goes to the J7
  header as `PCLK`. Using D24 as a single-ended clock needs
  `set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets <clk50 net>]`, or
  Vivado stops with DRC `PLIO-9`.
- The vendor guide warns that "the 50 MHz oscillator can't be used on some
  boards". Prefer the 200 MHz clock.

## LEDs and switches

| Signal | FPGA pin | Bank | Polarity | Status |
|---|---|---|---|---|
| Faceplate red 1 / green 1 | E15 / E16 | 15 | active low | Verified |
| Faceplate red 2 / green 2 | E17 / E18 | 15 | active low | Verified |
| SMD LEDs D5, D3, D6, D4 | D26, D25, C26, C21 | 14 | uncertain | Verified |
| SMD LEDs D8, D7, D10, D9 | G25, F25, E26, E25 | 14 | uncertain | Verified |
| SMD LEDs D12, D14, D13, D15 | J26, J25, H26, G26 | 14 | — | Not fitted |
| DIP switch 1 / 2 | D19 / C19 | 15 | unknown | Not tested |

See [board.md](board.md#leds) for the LED layout and the polarity question.

## Header J7: 2 × 20 "DVP" header

J7 is the long 2 × 20, 2.54 mm header along the top edge, above the DDR2
chips. Its signals are the "DVP" camera group in the vendor table and in
LiteX, and every signal is named on the silkscreen. LiteX-WR-NIC uses three
of them: **DTX/DRX for the console UART**, LVAL for PPS out and FVAL for the
WR clock out.

![J7 header](images/j7_header.svg)

Pin numbering is derived from the square pin-1 pad (left end of the bottom
row) and standard dual-row numbering: odd pins on the bottom row, even pins
on the top row. The vendor table names the signals but gives no header pin
numbers, so **trust the silkscreen labels over the numbers**. The same data
is in [../data/j7_pinout.csv](../data/j7_pinout.csv).

| Pin | Label | FPGA | Bank | | Pin | Label | FPGA | Bank |
|---|---|---|---|---|---|---|---|---|
| 1 | — | — | | | 2 | — | — | |
| 3 | B0_0 | J23 | 14 | | 4 | B0_1 | H24 | 14 |
| 5 | B0_2 | L23 | 14 | | 6 | B0_3 | K23 | 14 |
| 7 | B0_4 | G24 | 14 | | 8 | B0_5 | F24 | 14 |
| 9 | B0_6 | F23 | 14 | | 10 | B0_7 | E23 | 14 |
| 11 | G0_0 | M19 | 13 | | 12 | G0_1 | C24 | 14 |
| 13 | G0_2 | C22 | 14 | | 14 | G0_3 | N21 | 13 |
| 15 | G0_4 | M21 | 13 | | 16 | G0_5 | L22 | 14 |
| 17 | G0_6 | K22 | 14 | | 18 | G0_7 | J21 | 14 |
| 19 | — | — | | | 20 | — | — | |
| 21 | R0_0 | H22 | 14 | | 22 | R0_1 | G22 | 14 |
| 23 | R0_2 | F22 | 14 | | 24 | R0_3 | E21 | 14 |
| 25 | R0_4 | D21 | 14 | | 26 | R0_5 | N19 | 13 |
| 27 | R0_6 | P20 | 13 | | 28 | R0_7 | P21 | 13 |
| 29 | CC_D0 | R22 | 13 | | 30 | CC_D1 | T22 | 13 |
| 31 | CC_D2 | R21 | 13 | | 32 | CC_D3 | T20 | 13 |
| 33 | LVAL | U20 | 13 | | 34 | FVAL | T18 | 13 |
| 35 | DVAL | M20 | 13 | | 36 | PCLK | D23 | 14 |
| **37** | **DTX** | **T19** | 13 | | **38** | **DRX** | **U19** | 13 |
| 39 | — | — | | | 40 | — | — | |

- The six unlabelled pins (1, 2, 19, 20, 39, 40) are very probably GND, but
  that isn't documented. **Check continuity to the SFP cage shield or the
  bracket before using them as ground.**
- All J7 signals are in HR banks 13/14 and use LVCMOS33.
- PCLK (D23) is clock-capable (`IO_L11P_T1_SRCC_14`).
- DTX (T19) is also bank 13's `VREF` pin. That only matters if a bank 13
  input needs an external reference.

## Header J9: 2 × 8 extension header

From the LiteX platform's `_connectors`. All pins are in bank 13 (LVCMOS33).
Not tested, and the ground and power pins aren't documented.

| Pin | FPGA | | Pin | FPGA |
|---|---|---|---|---|
| 1 | N26 | | 2 | P26 |
| 3 | M25 | | 4 | M26 |
| 5 | K25 | | 6 | K26 |
| 7 | T23 | | 8 | T24 |
| 9 | P24 | | 10 | R23 |
| 11 | N22 | | 12 | P23 |
| 13 | M24 | | 14 | N24 |
| 15 | L24 | | 16 | M22 |

R23, N22 and P23 are clock-capable (SRCC/MRCC).

## SFP cages

Both cages are on GTX quad 115. "Upper" and "lower" assume the card is held
with the bracket on the left and the PCIe fingers at the bottom.

| Signal | CN1 (upper) | CN2 (lower) |
|---|---|---|
| GTX lane | `MGTX*3_115` | `MGTX*2_115` |
| RX P / N | J4 / J3 | L4 / L3 |
| TX P / N | H2 / H1 | K2 / K1 |
| TX_DISABLE | B9 | E12 |
| LOS | C11 | C14 |
| MOD_ABS | C9 | C13 |
| TX_FAULT | A9 | C12 |
| RS0 / RS1 | D9 / D11 | F14 / D14 |
| I2C SDA / SCL | A10 / B10 | E13 / D13 |

- The control pins are in bank 16, LVCMOS33. LOS needs a pull-up
  (`PULLUP true`) unless the board has one.
- Verified on CN1: TX_DISABLE driven low, RS0/RS1 driven low, LOS read. The
  other control pins are taken from the vendor table and LiteX.
- Shared refclk: MGTREFCLK0_115 (H6/H5), 156.25 MHz. See [sfp.md](sfp.md).
- The LiteX platform calls CN1 `sfp 0` and CN2 `sfp 1`.

## PCIe

Quad 116 carries all four lanes, so PCIe and both SFP cages can be used at
the same time. Full table and XDC: [pcie.md](pcie.md).

| Signal | Pins |
|---|---|
| PERST# | D10 (bank 16, LVCMOS33) |
| REFCLK P / N | D6 / D5 |
| Lane 0 RX / TX | B6/B5 / A4/A3 |
| Lane 1 RX / TX | C4/C3 / B2/B1 |
| Lane 2 RX / TX | E4/E3 / D2/D1 |
| Lane 3 RX / TX | G4/G3 / F2/F1 |

## DDR2

From the LiteX platform. Not tested. Address and control signals are in bank
33 and data in bank 34, both HP banks at 1.8 V (SSTL18).

| Signal | FPGA pins | Bank |
|---|---|---|
| dq[0:7] | U5 U2 U1 V3 W3 U7 V6 V4 | 34 (byte group T0) |
| dq[8:15] | Y2 V2 V1 W1 Y1 AB2 AC2 AA3 | 34 (T1) |
| dq[16:23] | AA4 AB4 AC4 AC3 AC6 Y6 Y5 AD6 | 34 (T2) |
| dq[24:31] | AD1 AE1 AE3 AE2 AE6 AE5 AF3 AF2 | 34 (T3) |
| dqs_p[0:3] | W6 AB1 AA5 AF5 | 34 |
| dqs_n[0:3] | W5 AC1 AB5 AF4 | 34 |
| dm[0:3] | U6 Y3 AB6 AD4 | 34 |
| a[0:12] | AC8 AA7 AA8 AF7 AE7 W8 V9 Y10 Y11 Y7 Y8 W9 W10 | 33 |
| ba[0:2] | AC7 AB7 AD8 | 33 |
| ras_n / cas_n / we_n | AA9 / AB9 / AC9 | 33 |
| cke | AC12 | 33 |
| clk_p / clk_n (2 pairs) | V11 / W11, V8 / V7 | 33 |
| cs_n (chip 1 / chip 2) | AD9 / AB12 | 33 |
| odt (chip 1 / chip 2) | AA13 / AA12 | 33 |

- Each byte lane sits in its own byte group (T0–T3) with its DQS on that
  group's DQS pins. LiteX marks AF5/AF4 as "doubtful", but they're the
  `IO_L21P/N_T3_DQS_34` pins of the T3 group, which is consistent with lane 3.
- LiteX currently uses only the first chip's `cs_n` and `odt` ("re-add AB12 /
  AA12 when 2nd chip working"). So the full 32-bit bus hasn't been shown to
  work in LiteX.
- The vendor's DDR2 demo reports calibration complete with zero errors.
- Capacity isn't recorded. 13 address bits and 3 bank bits match a 1 Gb ×16
  DDR2 device, which would give 2 × 128 MB = 256 MB. Check the chip marking.
