# nano-328p

A Nano-format ATmega328P development board, pin-compatible with the Arduino Nano V3:
ATmega328P-MUR, FT231XS USB-UART on Micro-B, 43.2 × 18 mm, two layers, parts on both sides.

**Board:** KiCad project in [`hardware/`](hardware/) · details in [`grain.yaml`](grain.yaml)

## Status

- Revision: r1, tagged at 8e157d2, not yet ordered.
- Known issues: [open issues](https://github.com/feastorg/nano-328p/issues).

## USB-UART

- **U2, FT231XS**, is single-source (FTDI). It stays because the board is built around it: no
  crystal, a 3.3 V regulator (3V3OUT) for its own I/O, and TX/RX LED outputs on CBUS1/CBUS2 as
  shipped, so a new chip needs no FT_PROG step.
- Its I/O runs at 3.3 V (VCCIO on 3V3OUT; VCCIO's absolute maximum is 4.0 V). U5 and U4
  (SN74LV1T34, rated 1.6 to 5.5 V) lift TXD to the +5V rail for the ATmega's RXD, and DTR# for
  the auto-reset through C9. The ATmega's TXD reaches RXD through RN1's 1k, without level
  shifting; RXD is rated to 5.8 V.
- R4, 10k from TXD to +5V, holds U5's input high while the FT231X is in reset, when its UART
  pins are tri-stated. No 3.3 V copper reaches U5, and the FT231X's I/O pins tolerate 5.8 V
  when high-impedance (FTDI FT_000565 v1.8, Table 5.1).
- The upper LED, D4 (green), shows RX; the lower one, D3 (red), shows TX. Below them, D5
  (yellow) is L on D13 and D1 (green) is ON.

## Firmware

[`firmware/`](firmware/) is a [PlatformIO](https://platformio.org/) project with a bring-up test
program. I have not run any of it on a board yet: neither the bootloader step, nor the upload, nor
the program.

```sh
pio run -d firmware
```

To PlatformIO and the Arduino IDE this is a stock Arduino Nano with the new bootloader: board
`nanoatmega328new`, in the IDE "Arduino Nano", processor "ATmega328P".

### First upload: the bootloader, once per board

It takes an AVR ISP programmer on J4, the standard 2x3 header: pin 1 (MISO) is at the outer end of the
board, on the VIN side. J4 pin 2 is +5V, so use a 5 V programmer. `platformio.ini` is set for a
USBasp; for another programmer change `upload_protocol` there.

```sh
pio run -d firmware -e nano_328p_bootloader -t bootloader
```

A spare 5 V Arduino Uno or classic Nano works as the programmer too. Upload the Arduino IDE's example
11.ArduinoISP to it, then wire it to J4, with this board's USB port unplugged:

| Arduino | J4 |
| --- | --- |
| 12 | 1 (MISO) |
| 5V | 2 (+5V) |
| 13 | 3 (SCK) |
| 11 | 4 (MOSI) |
| 10 | 5 (RESET) |
| GND | 6 (GND) |

If avrdude does not get an answer, put 10 µF between the Arduino's RESET (+) and GND after uploading the
sketch, so that opening its port does not reset it. With the Arduino's port:

```sh
pio run -d firmware -e nano_328p_bootloader_arduino -t bootloader --upload-port /dev/ttyUSB0
```

This erases the chip and writes the Nano's own fuses (low 0xFF, high 0xDA, extended 0xFD) and
Optiboot.

### Normal upload

Over the board's own USB port; DTR resets the board into Optiboot:

```sh
pio run -d firmware -t upload
pio device monitor -d firmware
```

The test program blinks L, prints a counter, scans I2C on A4/A5 (`i`) and drives one header pin at a
time (`D5 h`, `D5 l`, `x` to release), for checking the headers with a meter. It refuses D0
and D1 (this serial port), A6 and A7 (analog inputs only), RST and AREF.

## Design rules

The Default netclass here is 0.2 mm track and 0.2 mm clearance, with 0.6/0.3 mm vias. That is
narrower than the fleet baseline's 0.25 mm track at 0.2 mm clearance, because of the fine-pitch
parts the tracks leave:

- U3 (ATmega328P, QFN-32): 0.25 mm pads at 0.5 mm pitch, 0.25 mm apart.
- U2 (FT231XS, SSOP-20): 0.4 mm pads at 0.635 mm pitch, 0.235 mm apart.
- U4 and U5 (SC-70-5): 0.35 mm pads at 0.65 mm pitch, 0.30 mm apart.

The lanes that leave them, such as the B.Cu lanes above U2, run at 0.4 mm pitch; the board has
243 track segments at 0.2 mm. The Power class (+5V, VIN, VUSB and J1's VBUS) is 0.4 mm. JLC's
2-layer minimums are 0.10 mm track and 0.10 mm spacing, and a 0.15 mm via hole in a 0.25 mm via
([capabilities](https://jlcpcb.com/capabilities/pcb-capabilities), 2026-12-15); these rules are
at least twice that.

## Bench bring-up

Check these on the first boards:

- +5V on USB power from a hub, under load. It is VBUS less F1 and D2, so it can sit near 4.2 V
  from a host port and lower behind a bus-powered hub.
- 3V3OUT with the board on VIN only.
- The RX and TX LEDs in the dark with the UART idle: their anodes are on +5V and the off-state
  leakage of the CBUS pins (up to 10 uA) could make them glow.
- A +5V load step on VIN power, with a scope on +5V for LM1117 ringing: C1 (1 uF ceramic) sits
  nearer U1's tab than C3, the tantalum the LM1117 relies on for stability.
- Plug-in on a hub: about 18 uF loads VBUS at plug-in, against USB 2.0's 10 uF.

## Power

- VIN budget: U1 drops VIN to 5 V linearly, so at VIN 12 V each 100 mA drawn from +5V is 0.7 W
  in U1's SOT-223.
- Inherited from the Arduino Nano:
  - The 3.3V header pin is the FT231X's 3V3OUT: 50 mA, shared with the chip's own VCCIO.
  - On USB power, +5V back-feeds about 4.3 V onto VIN through the LM1117.

## Bill of materials

The schematic is the BOM. Each fitted part carries `Manufacturer`, `MPN` and `LCSC`: a JLC/LCSC
part number when JLC places it, or `hand` when it is soldered by hand (J1 and the three pin headers).
`just bom` writes `build/bom.csv`, one row per value, footprint and MPN; without `just`:

```sh
kicad-cli sch export bom --fields "Reference,Value,Footprint,Manufacturer,MPN,LCSC,QUANTITY" \
  --labels "Refs,Value,Footprint,Manufacturer,MPN,LCSC,Qty" --group-by "Value,Footprint,MPN" \
  --ref-range-delimiter "" -o build/bom.csv hardware/nano_original.kicad_sch
```

- JLC parts sit on both sides, so the order is a two-sided Standard assembly.
- U2 is the FT231XS-R (C132160), the tape-and-reel packing of the FT231XS-U (FTDI FT_000565 v1.8,
  section 1.2). JLC had 4,414 of the -R and none of the -U (C89607) on 2026-12-23.
- J1 (Micro-B, Amphenol 10118193-0001LF) is soldered by hand: JLC had none (C132562) on 2026-12-23.
  It has five SMT pins and two through-hole shield legs ("2 DIP legs" in Amphenol's table). Solder it
  before J2, J3 and J4. If its pads arrive tinned, level them with braid first so it sits flat.
- Keep VIN at 12 V or below. C15 is an MnO2 tantalum rated 25 V, and its surge derating to
  50 % for a hot-plugged input allows 12.5 V; 15 V would be 60 %.

## Before ordering

The pre-fab checklist and how to order from JLC are in bread-infra's
[jlc-ordering.md](https://github.com/feastorg/bread-infra/blob/main/docs/jlc-ordering.md#pre-fab-checklist).

- [x] Pre-fab checklist passed on commit 8e157d2, 2026-12-23, tagged `r1`

Checks 3 to 5 ran on the board files as merged by PR #18, 2026-12-15. PR #26 then changed the
copper, silkscreen, source stamps and D1's position, and check 6 is on its board files. PR #31
changed only part fields, U2's and J1's: its Gerbers hold the same copper, mask, paste and drill
objects as bf33247's, and only the commit in the source stamp differs. ERC and DRC ran again on
PR #31's files with the results in check 3.

1. Build and order sheet: passed on 8e157d2, 2026-12-23. Main's Docs Pipeline run
   [51440720149](https://github.com/feastorg/nano-328p/actions/runs/51440720149) passed every
   job, and its `nano-328p_JLC_order.md` reads `Ready to order` for commit 8e157d2: 34 JLC parts
   on 23 BOM lines, with D1, D2, D4 and D5 to check first in JLC's placement preview.
2. BOM: passed. `validate_board.py --prefab`: 38 fitted parts (35 SMD), 0 not ready to order.
   `jlc_align.py check`: 34 JLC parts, 22 C-numbers, 5 with a correction. In JLC's placement
   preview, D1, D4 and D5 show JLC's pin-1 dot on the anode pad: that is expected, so do not
   rotate them. D2's big body must sit on its big pad.
3. DRC and ERC: passed. All severities: 0 errors, 0 unconnected, 0 parity; DRC's 27 warnings
   are 17 lib_footprint_mismatch, 8 silk_edge_clearance and 2 silk_over_copper, and ERC's one is
   a lib_symbol_mismatch.
4. Case and outline: does not apply. A Grain has no case format.
5. Footprints: passed. Every footprint was compared with its maker's land pattern: no pin-1 or
   numbering error, and every pad covers its leads. Minor deviations, kept: U4/U5 pad rows
   1.675 mm apart against TI's 2.2; U1 (SOT-223) and D3 on KiCad's hand-solder pads, larger than
   the makers' lands; F1's pad gap 0.70 against Bourns' 1.00; RN1/RN2 on Bourns' CAT16 pattern;
   0402/0805 at hand-solder sizes. J1 matches JLC's EasyEDA footprint and waits for a re-check
   against Amphenol's own drawing (#28).
   The JLC parts' pads also match JLC's footprints (`jlc_align.py`, residual 0.26 mm or less,
   U4 and U5 at 0.257).
6. Silkscreen: passed on the board files as merged by PR #26. The J2 and J3 labels and J4's pin 1
   match the schematic's nets; the cathode marks on D1 and D3 to D5 and the band side of D2 are on
   pin 1, the cathode; C3, C5 and C15 are marked on their + pad; U2 to U5 carry their pin-1
   marks.
7. Open issues: passed. #6: every JLC part was in stock on 2026-12-23, the lowest the ATmega328P
   (C2651951) at 1,215; check again when ordering. #19 (+5V track widths) is about consistency
   with the netclass, not a fault. #8 (a one-sided layout), #27 (a USB ESD protector) and #28 (J1
   against Amphenol's drawing) are for r2.
8. Renders: signed off on 2026-12-23, on bf33247's build. 8e157d2's differ only in the commit in the
   source stamp:
   - [board top](https://feastorg.github.io/nano-328p/renders/board_top.png)
   - [board bottom](https://feastorg.github.io/nano-328p/renders/board_bottom.png)
   - [JLC panel top](https://feastorg.github.io/nano-328p/kibot/nano-328p_JLC_panel_top.png)
   - [JLC panel bottom](https://feastorg.github.io/nano-328p/kibot/nano-328p_JLC_panel_bottom.png)

## Development

`just check` runs ERC and DRC (with schematic parity) on the board with kicad-cli and fails on any
error; it is the quick local gate. `hardware/Makefile` is bread-infra's KiBot build, which CI
runs: `make -C hardware erc`, `drc`, `sch_fab` and `pcb_fab` need KiBot and, for `pcb_fab`, a
bread-infra clone (`INFRA=`). On every pull request the Docs Pipeline runs bread-infra's manifest
and board validators, KiBot's ERC, DRC and fabrication outputs, and the `ok` gate over them.

## References

- [Designing Arduino Nano Hardware](https://docs.arduino.cc/learn/hardware/nano-pcb-guide/)
- Arduino Nano datasheet and schematic (A000005): [`docs/datasheets/`](docs/datasheets/)
- USB connector: [Amphenol 10118193-0001LF](https://www.digikey.ca/en/products/detail/amphenol-cs-fci/10118193-0001LF/2785388)

## License

Hardware under CERN-OHL-S-2.0, software under GPL-3.0-or-later: see [LICENSING.md](LICENSING.md).
