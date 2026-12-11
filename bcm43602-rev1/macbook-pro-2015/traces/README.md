# BCM43602 (chip rev 1, core rev 49): VFIO bus traces of the stock macOS driver

These are four bus traces of the stock macOS Wi-Fi driver on a BCM43602.
The chip has chip rev 1 and core rev 49. The PHY is an AC-PHY rev 18, and the radio is 2069 rev 7.
The attach trace reads the chip ID as 0x1601aa52, the PHY version as 0xcb12 and the radio ID as 0x2069 rev 7.
The card is the built-in card of a MacBook Pro (Early 2015).
All four traces come from one session on 2026-12-10 (UTC).

## Capture method

- The host runs Linux with KVM. The card is bound to `vfio-pci`.
- QEMU runs the macOS 12 Recovery system of the same laptop as the guest.
  `sw_vers` in the guest gives macOS 12.7.4, build 21H1123.
  The guest's Wi-Fi driver bundle has version 1400.1.1.
  Recovery carries the same Wi-Fi driver as the installed macOS of this laptop.
- All guest disks use `snapshot=on`.
- QEMU passes the card to the guest with `x-no-mmap=on`.
- Thus each BAR access exits to QEMU, and QEMU logs the access.
- QEMU uses the `log` trace backend with `-msg timestamp=on`.
- Each line starts with the UTC time at which the host handled the VM exit.
- This time is not the time at which the chip saw the access.
- One access takes 16 us or more in this setup.
- The AP is on 5 GHz channel 40, 20 MHz, with a pairwise key.

## Scenarios

Each directory holds one `vfio.log.gz`.
The line format is the same as in `bcm43142-rev1/hp-2230/traces/vfio-attach`.

| directory | content |
|---|---|
| `vfio-attach` | driver load and chip bring-up, no join |
| `vfio-cold-5g40-20` | interface up, scan and channel setup up to the join |
| `vfio-sta-5g40-20` | association and key install, then idle as a station |
| `vfio-traffic-5g40-20-redacted` | iperf3 upload, then iperf3 download |

`vfio-sta-5g40-20` holds two consecutive capture windows in time order.
`vfio-traffic-5g40-20-redacted` also holds two consecutive windows in time order.

## Kept events

- Kept: `vfio_region_read`, `vfio_region_write`, `vfio_pci_read_config` and `vfio_pci_write_config`.
- Kept: region0 (BAR0) only.
- Removed: region2 (BAR2, the chip memory window) and all other events.
- Each kept line keeps its line order and its timestamp.
- The redaction changes only values.

## Redaction

- MAC addresses in the SROM rows are replaced.
- MAC addresses in the AMT and RCMTA rows 0x3e and 0x3f are replaced.
- The MAC address at SHM 0x078c is replaced.
- Each replacement is a fake address `02:00:00:00:00:nn`.
- The value `nn` counts the addresses in order of first appearance.
- An incomplete MAC field is set to 0.
- In `vfio-attach`, MAC addresses in RCMTA rows 0x63, 0x65 and 0x7f are replaced.
- In `vfio-cold-5g40-20`, MAC addresses in RCMTA rows 0x01, 0x63, 0x65, 0x7d and 0x7f are replaced.
- In both traces, MAC addresses in the D11 registers 0x4a0-0x4b6 are replaced. Writes and read-backs are both replaced.
- These replacements are fake addresses `02:00:00:00:00:nn` with `nn` from 0x80, one per address, the same in both traces.
- The git history of these two traces was rewritten. No commit holds the original values.
- The probe response SSID at SHM 0x0160-0x017f is set to 0.
- The SSID length at SHM 0x0048 is set to 0.
- The key table at SHM 0x110c-0x141b is set to 0.
- The key address and key data ports (0x7c8, 0x7ca) are set to 0.
- The template data port (0x134) is set to 0.
- The key index block at SHM 0x05e0 is kept. It holds index and algorithm, not key material.

## Key table range evidence

- The driver reads SHM 0x0056 as 0x0886 in both bring-up windows.
- This value is a word address. The byte address is 0x110c.
- The driver then writes zero to SHM 0x110c-0x141b, 392 words.
- This write is the key table clear.
- Later, the cold window has 16 nonzero writes into this range.
- These 16 writes are set to 0 here.

## Input fixes

- QEMU prints a timestamp with zero microseconds without a fraction.
- These 17 lines get `.000000` added.
- Six `vfio_region_mmaps_set_enabled` lines are removed with the other events.

## Limits

- A bus trace does not show DMA content, such as descriptors and frames.
- A bus trace does not show writes that the microcode makes.
- The traces use only channel 40, 20 MHz.
