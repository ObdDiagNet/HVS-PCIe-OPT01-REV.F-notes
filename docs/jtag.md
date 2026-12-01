# JTAG Connection

## JTAG connector on the board

The board has two 6-pin JTAG connectors, **J11** and **J13**, with the same
signals. Pin order, **counting from the DIP switch side**:

Molex 1.25 mm 51021-0600

| Position (from DIP switch side) | Signal |
|---|---|
| 1 | TMS |
| 2 | TDI |
| 3 | TDO |
| 4 | TCK |
| 5 | GND |
| 6 | VREF |

- **Measured VREF to GND is about 1.9 V.** JTAG runs from the FPGA's Bank 0 (VCCO_0), so treat it as a **1.8 V interface**.
- VREF is a voltage the board supplies. The programmer uses it as the reference for signal levels. Do not drive voltage into it from outside.
- **Do not connect a 3.3 V programmer directly.** You need level shifting.

## Programmers

| Programmer | 1.8 V | Notes |
|---|---|---|
| AMD/Xilinx Platform Cable USB II, or Vivado-compatible clones | yes | Works with the Vivado hardware manager. Used for the tested designs |
| [Digilent JTAG-HS2 / HS3](https://digilent.com/shop/jtag-hs3-programming-cable/) | yes (1.8–5 V) | Works with both Vivado and openFPGALoader |
| FT232H / FT2232H module | **no** (3.3 V) | Needs a level shifter that supports 1.8 V. With openFPGALoader |

**Note:** do not use openFPGALoader from UBUNTU repositories, it is outdated, download and build it from https://github.com/trabucayre/openFPGALoader/

<img src="images/programmer.png" alt="Xilinx-compatible USB JTAG programmer clone" width="300" height="250">

**Note:** You can use a simple programmer based on ft232h and level shifter, see https://github.com/applesorce/HVS-PCIe-DP01-notes/blob/main/docs/jtag.md
<br>
<br>

### Wiring table for FT232H programmer

| Board JTAG (from DIP switch side) | Signal | Level shifter LV side | Level shifter HV side | AE-FT232HL |
|---|---|---|---|---|
| 1 | TMS | LV4 (pin 7) | HV4 (pin 6) | J2-10 AD3 |
| 2 | TDI | LV2 (pin 11) | HV2 (pin 2) | J2-8 AD1 |
| 3 | TDO | LV3 (pin 8) | HV3 (pin 5) | J2-9 AD2 |
| 4 | TCK | LV1 (pin 12) | HV1 (pin 1) | J2-7 AD0 |
| 5 | GND | GND (pin 10) | GND (pin 3) | J2-6 GND |
| 6 | VREF | LV (pin 9) | HV (pin 4) | J2-3 3V3 |

- Level shifter power pins: connect LV to the board's VREF (about 1.9 V) and HV to the FT232HL's 3V3.
- All four channels (1–4) use the same circuit, so any signal can go on any channel. The table above is an example.
- Do not connect the FT232HL's 3V3 to the board's VREF.

## Software

Use openFPGALoader (on Ubuntu: `sudo apt install openfpgaloader`).

Check detection:

```sh
openFPGALoader -c ft232 --detect
```

If everything is connected correctly, it reports idcode `0x3647093`, manufacturer xilinx, family kintex7, model xc7k70t, irlength 6.

Program SRAM:

```sh
openFPGALoader -c ft232 -m design.bit
```

Program flash (the spiOverJtag bridge is selected automatically; 8 MB, N25Q64):
```sh
openFPGALoader -c ft232 --fpga-part xc7k70tfbg676 -f --verify design.bit
