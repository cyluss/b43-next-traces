# Station on 5 GHz, channel 36, 20 MHz

These files come from two guest starts.

## `boot` and `sta`

- Captured on 2026-12-19. macOS had Wi-Fi turned off and on, then it scanned and joined.
- The chanspec (SHM 0xa0) of the join is 0xd024. The driver stays there for 21.5 s, from 12.0 s after the first line.
- After that it scans 7 times on 2.4 GHz and returns to 0xd024 2 times.
- `vfio-sta` holds the scan, the channel setup and the join. It spans 34 s and has 8 core reset writes.
- That it joined follows from the long stay, the returns and the address table writes. No frame was recorded.
- `vfio-boot` is the driver load of the same guest start. It ends on channel 36 at 80 MHz.

## `assoc`, `upload`, `download` and `idle`

- Captured on 2027-01-01, in the guest start of `vfio-sta-5g149-20`.
- The files follow each other without a gap. They span 11, 16, 12 and 30 s.
- The chanspec between the scans is 0xd024.
- macOS scans other channels in the first 3 s of `assoc`, and in `upload` from 7.7 s to 12.9 s.
- iperf3 ran one TCP stream each way: 84 Mbit/s up and 138 Mbit/s down.
- The upload held 140 to 145 Mbit/s for 5 s. It fell to 6 to 23 Mbit/s at about the time of the scans.
- The join before `assoc` is not here. The driver started the chip again and again, and the file reached its size limit.
- The 23 s before the first line of `assoc` were not recorded.

- The device README describes the capture method and the redaction.
