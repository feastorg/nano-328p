# nano-328p

A Nano-format ATmega328P development board, pin-compatible with the Arduino Nano V3:
ATmega328P-MUR, FT231XS USB-UART on Micro-B, 43.2 × 18 mm, two layers, parts on both sides.

**Board:** KiCad project in [`hardware/`](hardware/) · details in [`grain.yaml`](grain.yaml)

## Status

- Revision: r1, not yet ordered.
- Known issues: [open issues](https://github.com/feastorg/nano-328p/issues).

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
