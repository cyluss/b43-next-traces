# Station on 5 GHz, channel 149, 20 MHz

- Captured on 2027-01-01. macOS had Wi-Fi turned off and on, then it scanned and joined.
- All files come from one guest start and follow each other without a gap.
- `vfio-sta` holds the scan, the channel setup and the join. It spans 16 s and has 8 core reset writes.
- The chanspec (SHM 0xa0) of the join is 0xd095. `vfio-sta` ends on it.
- `assoc`, `upload`, `download` and `idle` span 9, 19, 12 and 30 s.
- macOS scans other channels in `upload` from 9.5 s to the end, and in the first 0.5 s of `download`.
- iperf3 ran one TCP stream each way: 76 Mbit/s up and 136 Mbit/s down.
- The upload held 110 to 119 Mbit/s for 6 s. It fell to 0 to 3 Mbit/s at about the time of the scans.
- There is no `boot` file of this guest start. For a driver load, see `vfio-boot` in `vfio-sta-5g36-20`.
- The device README describes the capture method and the redaction.
