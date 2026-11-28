# SFP and 1000BASE-X

## Summary

| Configuration | Line rate | Result |
|---|---|---|
| Xilinx 1G/2.5G Ethernet PCS/PMA (1000BASE-X), default CPLL settings | 1.5625 Gb/s | CN1 ↔ CN2 on the same board link up; **standard 1G equipment doesn't** |
| Same core with the two XDC overrides below | **1.25 Gb/s** | CN1 ↔ RTL8213 gigabit fibre media converter: link up at 1000 Mb/s full duplex, GMII clock 125.0 MHz, ping and UDP work |
| GTX internal loopback | — | Link up |
| 10GBASE-R | 10.3125 Gb/s | Not possible: the GTX on a -1 FBG676 part is limited to 6.6 Gb/s |

Use **1000BASE-SX or 1000BASE-LX SFP modules** (1.25 Gb/s). Most 10G SFP+
modules don't support 1G.

## The 156.25 MHz reference clock

Both cages share MGTREFCLK0_115 (H6/H5), which is driven by a
**156.25 MHz** oscillator (measured: 156.246 MHz). 1000BASE-X designs on
7-series normally expect 125 MHz.

The PCS/PMA core has a `CONFIG.RefClkRate` option, and 156.25 is accepted,
but **on 7-series the generated transceiver wrapper ignores it**. The CPLL is
always set up for a 125 MHz refclk (`CPLL_FBDIV = 4`, `CPLL_FBDIV_45 = 5`).
With 156.25 MHz that gives:

```
VCO       = refclk × CPLL_FBDIV × CPLL_FBDIV_45 = 156.25 MHz × 4 × 5 = 3125 MHz
line rate = VCO × 2 / OUT_DIV                   = 3125 × 2 / 4     = 1.5625 Gb/s
```

That's 25 % too fast. Two boards (or the two cages of one board) still link
to each other, because both ends are wrong in the same way, which makes the
problem easy to miss.

### Fix 1: CPLL feedback divider

Set `CPLL_FBDIV_45` to 4:

```
VCO       = 156.25 MHz × 4 × 4 = 2500 MHz
line rate = 2500 × 2 / 4       = 1.25 Gb/s
```

```tcl
set_property CPLL_FBDIV_45 4 [get_cells -hierarchical -filter {REF_NAME == GTXE2_CHANNEL}]
```

### Fix 2: user-clock MMCM

The core's user clocks are made from TXOUTCLK, which is
`TXPLLREFCLK_DIV2` = refclk / 2: **78.125 MHz** here instead of 62.5 MHz.
Retune the core's MMCM so that it still produces 125 MHz (userclk2, GMII)
and 62.5 MHz (userclk):

```
78.125 MHz × 64 / 5 = 1000 MHz VCO → / 8 = 125 MHz, / 16 = 62.5 MHz
```

```tcl
# Adjust the name filter to match your PCS/PMA instance
set pcspma_mmcm [get_cells -hierarchical -filter {REF_NAME =~ MMCME2* && NAME =~ *pcspma*}]
set_property CLKFBOUT_MULT_F 64.000 $pcspma_mmcm
set_property DIVCLK_DIVIDE   5      $pcspma_mmcm
set_property CLKIN1_PERIOD   12.800 $pcspma_mmcm

# The core constrains TXOUTCLK for a 125 MHz refclk (16 ns); here it is 12.8 ns
create_clock -period 12.800 [get_pins -of [get_cells -hierarchical -filter {REF_NAME == GTXE2_CHANNEL}] -filter {REF_PIN_NAME == TXOUTCLK}]
```

Both fixes are XDC-only, so the generated IP stays untouched and survives
regeneration.

### IP settings used

```tcl
create_ip -name gig_ethernet_pcs_pma -vendor xilinx.com -library ip -module_name gig_ethernet_pcs_pma_0
set_property -dict [list \
    CONFIG.Standard {1000BASEX} \
    CONFIG.Physical_Interface {Transceiver} \
    CONFIG.Management_Interface {false} \
    CONFIG.Auto_Negotiation {true} \
    CONFIG.RefClkRate {156.25} \
    CONFIG.DrpClkRate {50.0} \
    CONFIG.SupportLevel {Include_Shared_Logic_in_Core} \
] [get_ips gig_ethernet_pcs_pma_0]
```

The 50 MHz independent/DRP clock comes from an MMCM fed by the 200 MHz board
clock, not from the 50 MHz oscillator.

## Control pins

For 1.25 Gb/s, drive **RS0 and RS1 low** (rate select = low rate), the same
as the LiteX-WR-NIC target, and drive **TX_DISABLE low**. Pins for both cages
are in [pinout.md](pinout.md#sfp-cages).

## Other designs on this board

- **LiteX-WR-NIC** (White Rabbit) runs a GTX at 1.25 Gb/s on either cage
  (`--sfp 0` or `--sfp 1`). According to the target source it doesn't use
  the 156.25 MHz oscillator: it makes a 125 MHz reference from the 200 MHz
  clock through an MMCM that White Rabbit can phase-shift.
- The **vendor IBERT demo** loops a fibre between the cages and reports a
  link on quad 115 channel 2 (CN2) at about 2.46 Gb/s, with zero errors and
  an open-area eye scan.

## Checking the line rate

If a link only comes up board-to-board, check the rate before anything else.
In the implemented design:

```tcl
report_property [get_cells -hierarchical -filter {REF_NAME == GTXE2_CHANNEL}] CPLL_FBDIV*
```

`CPLL_FBDIV 4` and `CPLL_FBDIV_45 4` with a 156.25 MHz refclk is correct for
1.25 Gb/s. On the running board, a GMII clock of 125.0 MHz (for example
measured with a frequency counter in the design) confirms the rate.
