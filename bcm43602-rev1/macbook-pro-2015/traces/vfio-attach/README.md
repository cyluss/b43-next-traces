# vfio-attach: driver load and chip bring-up, no join

- Session: 2026-12-10 (UTC). The capture, the common redaction and the line format are in `../../README.md`.
- File: `vfio.log.gz`.
- The driver loads and brings up the chip. The card does not join an AP.
- The trace reads the chip ID as 0x1601aa52.
- The trace reads the PHY version as 0xcb12 and the radio ID as 0x2069 rev 7.

## Additional redaction

- MAC addresses in RCMTA rows 0x63, 0x65 and 0x7f are replaced.
- MAC addresses in the D11 registers 0x4a0-0x4b6 are replaced. Writes and read-backs are both replaced.
- These replacements are fake addresses `02:00:00:00:00:nn` with `nn` from 0x80.
- Each address gets one `nn`. `vfio-cold-5g40-20` uses the same `nn` for the same address.
- The git history of this trace was rewritten. No commit holds the original values.
