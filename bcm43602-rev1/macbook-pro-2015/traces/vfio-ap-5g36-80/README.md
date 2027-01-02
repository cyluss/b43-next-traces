# Access point on 5 GHz, channel 36, 80 MHz

- Captured on 2027-01-01 with the Recovery system.
- A small program made the card an access point without a password through CoreWLAN. Internet Sharing was not used.
- The program asked for channel 36 at 20 MHz. macOS used channel 36 at 80 MHz.
- A second radio saw the access point at 5180 MHz. Its frames gave a width of 80 MHz with center channel 42.
- No station joined. The files have no data traffic.
- `boot` is the driver load, the chip starts and the scans. It spans 71 s.
- There is no line for the 32 s between `boot` and `ap`. The capture had no BAR0 access then.
- `ap` has the chip start, the change to the channel and the templates. It spans 35 s.
- The chanspec (SHM 0xa0) in `ap` is 0xe02a. It is written one time.
- The first beacon template with the network name is written about 5 s after the start of `ap`.
- `idle` is the next 60 s of the access point. It has no template write.
- The beacon templates are at 0x14200 and 0x14480. The probe response template is at 0x14700.
- About the last 30 s of the access point are not in these files.

## Redaction

- The rules of the device README apply.
- The network name, the address of the access point and the body of the Apple vendor element (OUI 00:17:f2) are also set to 0.
