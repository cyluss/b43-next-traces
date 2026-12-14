# BCM43602 attach under the macOS driver (VFIO)

## Card

- MacBook Pro 2015 (board P315), PCI 14e4:43ba.
- Chip 0xaa52 rev 1, D11 core rev 49, AC-PHY rev 18, radio 2069 rev 7.

## Tool

- Host: Linux on the same MacBook. The card is handed to a QEMU guest with VFIO.
- Guest: macOS Recovery with the stock Wi-Fi driver. The macOS version was not recorded.
- Capture: QEMU trace events `vfio_region_read` and `vfio_region_write`, 2026-11-28.
- Decoder: `b43trace bus.mmio2ops --format qemu-vfio` from b43-next-trace-tools. One line per access.

## Procedure

The driver attaches the card and brings it up on 2.4 GHz channel 1, 20 MHz. It runs its init eight times. The file keeps the eight init phases and one later 5 GHz txgain table write.

| phase | op span |
|---|---|
| 1 | 10116-27879 |
| 2 | 41397-58125 |
| 3 | 91486-108281 |
| 4 | 149185-165977 |
| 5 | 208386-225165 |
| 6 | 262586-279366 |
| 7 | 316787-333583 |
| 8 | 354139-370941 |
| txgain | 375173-375563 (PHY table 0x20, 128 cells of 3 words, then radio writes on all three cores) |

## Files

- `vfio-attach-redacted-ops.txt.gz`: 135554 lines, `gzip -9n`.
- Line format: `#OP cpuN SPACE.RD|WR addr=0xADDR val=0xVALUE` (`off=` for core registers). SPACE is PHY, RAD (radio 2069), REG, MAC, CC, WRAP, PCIE or OBJ (d11 object memory).

## Redaction

- Lines outside the spans above are dropped. This removes the ARM offload firmware download through BAR2 (about 21 million accesses), PCI config space and the raw time stamps.
- SROM reads inside the spans are kept with their values, except SROM words 0x48-0x4a. These words hold the card MAC address (byte offset 0x90 in a rev 11 SROM, `SSB_SPROM11_IL0MAC`). Their values are set to 0.
- Any other value that holds a 16-bit part of the card MAC address is set to 0.
- Accesses to the key data ports (MMIO 0x7ca, SPR 0x1e5) are dropped.
- No AP or client address and no SSID is in the file.
- `../../srom.txt` comes from all SROM reads of the whole capture, also those outside the spans. Words 0x48-0x4a are 0. All other words are as read from the card.

## Limits

- One capture of one card.
- Some PHY registers read different values between runs on this card (PHY 0x321-0x336, 0x910-0x913).
