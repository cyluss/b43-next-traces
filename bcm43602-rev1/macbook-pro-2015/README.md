# MacBook Pro (Early 2015): VFIO bus traces of the BCM43602 under the stock macOS driver

## Chip

- BCM43602, chip rev 1, D11 core rev 49.
- The PHY is an AC-PHY rev 18. The radio is 2069 rev 7.
- `wl-revinfo.txt` is not in this folder. No `wl` tool ran on this card.
- `revinfo.txt` holds the same fields. Its values come from the attach trace.
- `srom.txt` holds the SROM words read during the `vfio-attach-2g1-20` capture.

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
- QEMU trace events `vfio_region_read` and `vfio_region_write` record the accesses.

Each trace folder README gives the date, the guest version and the file format.

## Trace folders

| folder | date (UTC) | content | format |
|---|---|---|---|
| `traces/vfio-attach-2g1-20` | 2026-11-28 | driver load and bring-up on 2.4 GHz channel 1, 20 MHz | decoded ops |
| `traces/vfio-attach` | 2026-12-10 | driver load and chip bring-up, no join | QEMU log |
| `traces/vfio-cold-5g40-20` | 2026-12-10 | interface up, scan and channel setup up to the join | QEMU log |
| `traces/vfio-sta-5g40-20` | 2026-12-10 | association and key install, then idle as a station | QEMU log |
| `traces/vfio-traffic-5g40-20-redacted` | 2026-12-10 | iperf3 upload, then iperf3 download | QEMU log |

The four folders of 2026-12-10 come from one session.
Their common capture and redaction rules are in the next section.

## Session of 2026-12-10

### Capture

- `sw_vers` in the guest gives macOS 12.7.4, build 21H1123.
- The guest's Wi-Fi driver bundle has version 1400.1.1.
- QEMU uses the `log` trace backend with `-msg timestamp=on`.
- QEMU also logs `vfio_pci_read_config` and `vfio_pci_write_config`.
- Each line starts with the UTC time at which the host handled the VM exit.
- This time is not the time at which the chip saw the access.
- One access takes 16 us or more in this setup.
- The AP is on 5 GHz channel 40, 20 MHz, with a pairwise key.
- Each folder holds one `vfio.log.gz`.
- The line format is the same as in `bcm43142-rev1/hp-2230/traces/vfio-attach`.

### Kept events

- Kept: `vfio_region_read`, `vfio_region_write`, `vfio_pci_read_config` and `vfio_pci_write_config`.
- Kept: region0 (BAR0) only.
- Removed: region2 (BAR2, the chip memory window) and all other events.
- Each kept line keeps its line order and its timestamp.
- The redaction changes only values.

### Redaction

- MAC addresses in the SROM rows are replaced.
- MAC addresses in the AMT and RCMTA rows 0x3e and 0x3f are replaced.
- The MAC address at SHM 0x078c is replaced.
- Each replacement is a fake address `02:00:00:00:00:nn`.
- The value `nn` counts the addresses in order of first appearance.
- An incomplete MAC field is set to 0.
- The probe response SSID at SHM 0x0160-0x017f is set to 0.
- The SSID length at SHM 0x0048 is set to 0.
- The key table at SHM 0x110c-0x141b is set to 0.
- The key address and key data ports (0x7c8, 0x7ca) are set to 0.
- The template data port (0x134) is set to 0.
- The key index block at SHM 0x05e0 is kept. It holds index and algorithm, not key material.
- Some folders have more replacements. Their README lists them.

### Key table range evidence

- The driver reads SHM 0x0056 as 0x0886 in both bring-up windows.
- This value is a word address. The byte address is 0x110c.
- The driver then writes zero to SHM 0x110c-0x141b, 392 words.
- This write is the key table clear.

### Input fixes

- QEMU prints a timestamp with zero microseconds without a fraction.
- These 17 lines get `.000000` added.
- Six `vfio_region_mmaps_set_enabled` lines are removed with the other events.

## Redaction summary

- No file holds the card MAC address. Fake addresses or zeros replace it.
- No file holds an SSID or key material.
- No file holds the ARM offload firmware download through BAR2.
- `srom.txt` has words 0x48-0x4a set to 0. These words hold the card MAC address.

## Limits

- All traces come from one card.
- A bus trace does not show DMA content, such as descriptors and frames.
- A bus trace does not show writes that the microcode makes.
- The 5 GHz traces use only channel 40, 20 MHz.
- The 2.4 GHz trace uses only channel 1, 20 MHz.
