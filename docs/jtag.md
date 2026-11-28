# JTAG Connection

## JTAG connector on the board

The board has a 6-pin JTAG connector J13. Pin order, **counting from the DIP switch side**:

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

## A JTAG programmer built only from Akizuki parts

| Programmer | 1.8 V | Notes |
|---|---|---|
| AMD/Xilinx Platform Cable USB II, or Vivado-compatible clones | yes | Works with the Vivado hardware manager. Used for the tested designs |
| Digilent JTAG-HS2 / HS3 | yes (1.8–5 V) | Works with both Vivado and openFPGALoader |
| FT232H / FT2232H module | **no** (3.3 V) | Needs a level shifter that supports 1.8 V |

### AE-FT232HL setup

- Short both jumpers **JP3** and **JP4**. This is the factory default.
  - JP3: feeds 5 V from the USB bus to the 5V0 pin.
  - JP4: feeds the 3.3 V output to VCCIO, so the I/O runs at 3.3 V.
- USB bus power alone is enough.
- In FT232H MPSSE mode the JTAG pins are fixed: AD0 = TCK, AD1 = TDI, AD2 = TDO, AD3 = TMS.
- **MPSSE needs no prior setup, such as rewriting the EEPROM with FT_Prog.** The module works as shipped.
  - openFPGALoader switches the FT232H into MPSSE mode in software on every connection (`ftdi_set_bitmode` with `BITMODE_MPSSE`).
  - `-c ft232` looks for the standard FT232H VID/PID `0403:6014`.
  - Do not change the VID/PID in the EEPROM. A unit with a changed VID/PID will no longer be found.

### Wiring table

| Board JTAG (from DIP switch side) | Signal | Level shifter LV side | Level shifter HV side | AE-FT232HL |
|---|---|---|---|---|
| 1 | TMS | LV4 (pin 7) | HV4 (pin 6) | J2-10 **AD3** |
| 2 | TDI | LV2 (pin 11) | HV2 (pin 2) | J2-8 **AD1** |
| 3 | TDO | LV3 (pin 8) | HV3 (pin 5) | J2-9 **AD2** |
| 4 | TCK | LV1 (pin 12) | HV1 (pin 1) | J2-7 **AD0** |
| 5 | GND | GND (pin 10) | GND (pin 3) | J2-6 **GND** |
| 6 | VREF | **LV** (pin 9) | **HV** (pin 4) | J2-3 **3V3** |

- Level shifter power pins: connect LV to the board's VREF (about 1.9 V) and HV to the FT232HL's 3V3.
- All four channels (1–4) use the same circuit, so any signal can go on any channel. The table above is one example. What matters is the **mapping of AD0–AD3 to signals** on the FT232HL side and the **HV/LV orientation**.
- Do not connect the FT232HL's 3V3 to the board's VREF.

### Caution: level shifter voltage range

The AE-LCNV4-MOSFET manual gives a **minimum LV voltage of 2.5 V** (from the absolute maximum ratings table). This board's JTAG voltage (about 1.9 V) is below that, so **this use is outside the module's specification**.

With the wiring above, JTAG detection and SRAM programming worked without problems on this board. If operation becomes unstable, try a lower TCK frequency or use a level-shifter IC rated for 1.8 V.

## Using the included JTAG adapter board

The included adapter board has a 6-pin connector. With the cable exiting to the left as in the photo, the pins from top to bottom are VREF, GND, TCK, TDO, TDI, TMS. This is the reverse of the order on the board's connector. Wire colors on the included cable:

| From top | Wire color | Signal |
|---|---|---|
| 1 | Red | VREF |
| 2 | Black | GND |
| 3 | Yellow | TCK |
| 4 | Green | TDO |
| 5 | Blue | TDI |
| 6 | White | TMS |

The wire colors were matched by eye; continuity was not checked. To use the adapter, take the "Board JTAG" column of the wiring table above and connect each signal to the same signal on this adapter board instead.

The included Xilinx-compatible cable (USB ID `03fd:000f`) has incompatible firmware. It could not communicate with either openFPGALoader or xc3sprog.

## Software

Use openFPGALoader (on Ubuntu: `sudo apt install openfpgaloader`). See [ubuntu_setup.md](ubuntu_setup.md) for installation.

Check detection:

```sh
openFPGALoader -c ft232 --detect
```

If everything is connected correctly, it reports idcode `0x364c093`, manufacturer xilinx, family kintex7, model xc7k160t, irlength 6.

Program SRAM (lost at power-off):

```sh
openFPGALoader -c ft232 --fpga-part xc7k160tffg676 -m design.bit
```

Back up the flash (the spiOverJtag bridge is selected automatically; 8 MB, N25Q64):

```sh
openFPGALoader -c ft232 --fpga-part xc7k160tffg676 --dump-flash --file-size 0x800000 backup.bin
```

openFPGALoader has no profile for this board, so pass `--fpga-part xc7k160tffg676` explicitly.
Writing to SPI flash (`-f`) has not been tested yet.

To use UART at the same time (two FTDI devices), see [uart.md](uart.md).
