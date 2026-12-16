# MacBook Pro (Early 2015): planned VFIO bus traces of the BCM43602 under the stock macOS driver

This folder prepares a grid of captures. No trace is in this folder yet.

## Chip

- BCM43602, chip rev 1, D11 core rev 49.
- The PHY is an AC-PHY rev 18. The radio is 2069 rev 7.
- `wl-revinfo.txt` is not in this folder. No `wl` tool ran on this card.
- `revinfo.txt` holds the same fields. Its values come from a macOS attach trace of 2026-11-28.
- `srom.txt` holds the SROM words read during that attach capture.

## Device

- The card is the built-in card of a MacBook Pro (Early 2015), board P315.
- The PCI ID is 14e4:43ba.

## Capture method

- The host runs Linux with KVM on the same laptop.
- The card is bound to `vfio-pci`.
- QEMU runs the macOS Recovery system of the same laptop as the guest.
- Recovery carries the same Wi-Fi driver as the installed macOS of this laptop.
- All guest disks use `snapshot=on`.
- QEMU passes the card to the guest with `x-no-mmap=on`.
- Thus each BAR access exits to QEMU, and QEMU logs the access.
- QEMU uses the `log` trace backend with `-msg timestamp=on`.
- Each line starts with the UTC time at which the host handled the VM exit.
- This time is not the time at which the chip saw the access.
- The line format is the same as in `bcm43142-rev1/hp-2230/traces/vfio-attach`.

## Grid

| folder | band | channel | width | upload scenarios | status |
|---|---|---|---|---|---|
| `traces/vfio-sta-2g6-20` | 2.4 GHz | 6 | 20 MHz | not decided | not captured |
| `traces/vfio-sta-5g36-40` | 5 GHz low | 40 (pair 36/40) | 40 MHz | not decided | captured, not in this folder |
| `traces/vfio-sta-5g36-80` | 5 GHz low | 36 | 80 MHz | not decided | captured, not in this folder |
| `traces/vfio-sta-5g149-80` | 5 GHz high | 149 | 80 MHz | not decided | captured, not in this folder |

- The column "upload scenarios" tells how each cell splits into attach, cold, sta and traffic.
- This split is not decided.
- "Captured, not in this folder": the capture exists. Its redaction is not done.
- The grid has no 2.4 GHz 40 MHz cell and no DFS cell. The test AP cannot serve them.
- Sources: bcm43602-driver #1642 and #1627.

## Redaction rules

These rules come from the earlier captures of this card. Each trace folder README will list the rules that it uses.

### Kept events

- Kept: `vfio_region_read`, `vfio_region_write`, `vfio_pci_read_config` and `vfio_pci_write_config`.
- Kept: region0 (BAR0) only.
- Removed: region2 (BAR2, the chip memory window) and all other events.
- Each kept line keeps its line order and its timestamp.
- The redaction changes only values.

### MAC addresses

- MAC addresses in the SROM rows are replaced.
- MAC addresses in the AMT and RCMTA rows are replaced.
- MAC addresses in the D11 registers 0x4a0-0x4b6 are replaced. Writes and read-backs are both replaced.
- The MAC address at SHM 0x078c is replaced.
- Each replacement is a fake address `02:00:00:00:00:nn`.
- The value `nn` counts the addresses in order of first appearance.
- An incomplete MAC field is set to 0.
- In `srom.txt`, words 0x48-0x4a are 0. These words hold the card MAC address.

### SSID and keys

- The probe response SSID at SHM 0x0160-0x017f is set to 0.
- The SSID length at SHM 0x0048 is set to 0.
- The key table at SHM 0x110c-0x141b is set to 0.
- The key address and key data ports (0x7c8, 0x7ca) are set to 0.
- The template data port (0x134) is set to 0.
- The key index block at SHM 0x05e0 is kept. It holds index and algorithm, not key material.

### Key table range evidence

- The driver reads SHM 0x0056 as 0x0886 at bring-up.
- This value is a word address. The byte address is 0x110c.
- The driver then writes zero to SHM 0x110c-0x141b, 392 words.
- This write is the key table clear.

## Limits

- All captures come from one card.
- A bus trace does not show DMA content, such as descriptors and frames.
- A bus trace does not show writes that the microcode makes.
