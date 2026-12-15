# vfio-cold-5g40-20: interface up to the join on 5 GHz channel 40, 20 MHz

- Session: 2026-12-10 (UTC). The capture, the common redaction and the line format are in `../../README.md`.
- File: `vfio.log.gz`.
- The interface comes up. The driver scans and sets up the channel. The trace stops at the join.
- The cold window has 16 nonzero writes into the key table range SHM 0x110c-0x141b.
- These 16 writes are set to 0.

## Additional redaction

- MAC addresses in RCMTA rows 0x01, 0x63, 0x65, 0x7d and 0x7f are replaced.
- MAC addresses in the D11 registers 0x4a0-0x4b6 are replaced. Writes and read-backs are both replaced.
- These replacements are fake addresses `02:00:00:00:00:nn` with `nn` from 0x80.
- Each address gets one `nn`. `vfio-attach` uses the same `nn` for the same address.
- The git history of this trace was rewritten. No commit holds the original values.
