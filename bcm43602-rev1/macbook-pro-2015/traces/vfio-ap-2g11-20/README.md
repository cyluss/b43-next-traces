# Access point on 2.4 GHz, channel 11, 20 MHz

- Captured on 2026-12-30 with the installed macOS 12.7.4. The other captures of this card use the Recovery system.
- Internet Sharing made the card an access point without a password. Nobody logged in.
- A second radio saw the beacon on channel 11 from the start of `ap` to the end of the run.
- No station joined. The files have no data traffic.
- `boot` is the driver load and the chip starts. The last full group of 9 core resets is 43.6 s after its first line.
- `ap` follows `boot`. It has the change to channel 11 (SHM 0xa0 is 0x100b), the beacon templates and the first 30 s of beacons.
- `idle` is the next 60 s of the access point.
- The beacon templates are at 0x14200 and 0x14480. The probe response template is at 0x14700.

## Lost parts

- The trace file was deleted by a host stop and put together again from the disk.
- About 0.5 s is lost in `boot`, near 01:52:10 UTC.
- About 0.3 s is lost between `boot` and `ap`, from 01:52:58.90 to 01:52:59.19 UTC. The chip was in its setup at that time.
- The lines over the joins of the found parts are left out.

## Redaction

- The rules of the device README apply.
- The network name, the address of the access point and the body of the Apple vendor element (OUI 00:17:f2) are also set to 0.
