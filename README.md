# nano-328p

A Nano-format ATmega328P development board, pin-compatible with the Arduino Nano V3:
ATmega328P-MUR, FT231XS USB-UART on Micro-B, 43.2 × 18 mm, two layers, parts on both sides.

**Board:** KiCad project in [`hardware/`](hardware/) · details in [`grain.yaml`](grain.yaml)

## Status

- Revision: r1, not yet ordered.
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

## Bench bring-up

Check these on the first boards:

- +5V on USB power from a hub, under load. It is VBUS less F1 and D2, so it can sit near 4.2 V
  from a host port and lower behind a bus-powered hub.
- 3V3OUT with the board on VIN only.
- The RX and TX LEDs in the dark with the UART idle: their anodes are on +5V and the off-state
  leakage of the CBUS pins (up to 10 uA) could make them glow.

## Bill of materials

The schematic is the BOM. Each fitted part carries `Manufacturer`, `MPN` and `LCSC`: a JLC/LCSC
part number when JLC places it, or `hand` when it is soldered by hand (the three pin headers).
`just bom` writes `build/bom.csv`, one row per value, footprint and MPN; without `just`:

```sh
kicad-cli sch export bom --fields "Reference,Value,Footprint,Manufacturer,MPN,LCSC,QUANTITY" \
  --labels "Refs,Value,Footprint,Manufacturer,MPN,LCSC,Qty" --group-by "Value,Footprint,MPN" \
  --ref-range-delimiter "" -o build/bom.csv hardware/nano_original.kicad_sch
```

- JLC parts sit on both sides, so the order is a two-sided Standard assembly.
- J1 (Micro-B, Amphenol 10118193-0001LF) is SMT with two through-hole shield legs ("2 DIP
  legs" in Amphenol's table). JLC places it; the legs need through-hole soldering, by JLC's
  through-hole service or by hand.
  Amphenol supplies it on tape and reel, so pin-in-paste reflow may cover the legs; check the
  first boards.
- Keep VIN at 12 V or below. C15 is an MnO2 tantalum rated 25 V, and its surge derating to
  50 % for a hot-plugged input allows 12.5 V; 15 V would be 60 %.

## Before ordering

The pre-fab checklist and how to order from JLC are in bread-infra's
[jlc-ordering.md](https://github.com/feastorg/bread-infra/blob/main/docs/jlc-ordering.md#pre-fab-checklist).

- [ ] Pre-fab checklist passed on commit <sha>, <YYYY-MM-DD>

## Development

`just check` runs ERC and DRC (with schematic parity) on the board and fails on any error.

## References

- [Designing Arduino Nano Hardware](https://docs.arduino.cc/learn/hardware/nano-pcb-guide/)
- Arduino Nano datasheet and schematic (A000005): [`docs/datasheets/`](docs/datasheets/)
- USB connector: [Amphenol 10118193-0001LF](https://www.digikey.ca/en/products/detail/amphenol-cs-fci/10118193-0001LF/2785388)

## License

Hardware under CERN-OHL-S-2.0, software under GPL-3.0-or-later: see [LICENSING.md](LICENSING.md).
