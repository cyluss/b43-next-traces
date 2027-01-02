# MacBook Pro (Early 2015): VFIO bus traces of the BCM43602 under the stock macOS driver

This folder holds eight sets of traces: six of a station and two of an access point.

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
- Each line has the time at which the host handled the VM exit, in seconds.
- This time is not the time at which the chip saw the access.
- The files hold decoded accesses, not the raw QEMU log.
- The format is the output of `b43trace mmio2ops --format qemu-vfio` (b43-next-trace-tools `cc61d2f`).
- One decoder read all phases of a cell in order, because the core list is in the boot phase only.

## Grid

| folder | band | channel | width | status |
|---|---|---|---|---|
| `traces/vfio-sta-2g6-20` | 2.4 GHz | 6 | 20 MHz | captured 2026-12-16 |
| `traces/vfio-sta-5g36-40` | 5 GHz low | 40 (pair 36/40) | 40 MHz | captured 2026-12-15 |
| `traces/vfio-sta-5g36-80` | 5 GHz low | 36 | 80 MHz | captured 2026-12-15 |
| `traces/vfio-sta-5g149-80` | 5 GHz high | 149 | 80 MHz | captured 2026-12-15 |
| `traces/vfio-sta-5g36-20` | 5 GHz low | 36 | 20 MHz | `boot` and `sta` captured 2026-12-19, the other phases 2027-01-01 |
| `traces/vfio-sta-5g149-20` | 5 GHz high | 149 | 20 MHz | captured 2027-01-01, no `boot` |
| `traces/vfio-ap-2g11-20` | 2.4 GHz | 11 | 20 MHz | access point, captured 2026-12-30 |
| `traces/vfio-ap-5g36-80` | 5 GHz low | 36 | 80 MHz | access point, captured 2027-01-01 |

Each of the first four folders holds one capture, split into six files `vfio-<phase>-redacted-ops.txt.gz`.
The README of each other folder names its files.

| phase | content |
|---|---|
| `boot` | driver load, chip bring-up and first scan |
| `sta` | scans, channel setup and join |
| `assoc` | associated station |
| `upload` | iperf3 upload, with background scans |
| `download` | iperf3 download |
| `idle` | associated station without test traffic |

- The grid has no 2.4 GHz 40 MHz cell. macOS stayed at 20 MHz with an AP that offered 40 MHz.
- The grid has no DFS cell. The test AP cannot serve it.
- The grid has no access point on 5 GHz at 20 MHz. macOS used 80 MHz when a program asked for 20 MHz.

## Repeated chip starts

- In the first four captures, `boot` and `sta` hold repeated chip starts: 9 to 13 groups of core resets in `boot`, and 8 to 11 in `sta`.
- The driver started the chip again and again until it joined. Why it did so is not known.
- Do not read `boot` or `sta` as one start sequence. Use the last full start in `sta`: the last group of 9 resets.
- `assoc`, `upload`, `download` and `idle` hold no chip start.
- The two 80 MHz captures were compared with later captures without repeats.
- After the join, 95.5 to 97.0 % of the registers have the same last value. The later captures agree with each other in 94.7 to 97.6 %.
- In the chip start, 97.3 % of the values are the same. The later captures agree with each other in 98.0 to 99.7 %.
- The 2.4 GHz capture was not compared.

## Trace type

These captures are **bus traces** (`qemu-vfio` format of `b43trace mmio2ops`).
They are not `wl-diag` traces.
Both types use the same line format, `<ts> #<n> cpuN CLASS key=val`.
They record different levels.

| | `wl-diag` trace | this capture |
|---|---|---|
| source | hooks in the register functions of the `wl` driver | BAR0 accesses that QEMU logs |
| one line is | one call of a register function | one access on the bus |
| masked write | one `PHY.MOD`, `PHY.AND`, `PHY.OR` or `RAD.MOD` with its mask | a read and a write, no mask |
| table access | a `TBL.WR` or `TBL.RD` header with id, offset and length | writes to PHY 0x000d and 0x000e, then the data ports |
| read value | in a separate `RETVAL` line | in the read line |
| driver events | can hold `IOCTL` and `MARK` lines | none |

Example of a `wl-diag` trace: `bcm4360-rev3/r7000/traces/cold-2g20`.

### What the trace tools assume

The main tool chain (`test/unit/gates.sh` in b43-next) expects `wl-diag` traces of routers in AP mode.
The table shows where this capture differs and what to do.

| assumption | this capture | what to do |
|---|---|---|
| `fn-map` expects `MOD` ops | it has none | run `b43trace ops-fold fold` first |
| `band-delta` expects `TBL` headers | it has none | run `b43trace ops-fold fold` first |
| `cmp_skip.py` compares function-level ops | it has bus ops | use `--bus --rmw --anchor-values`, as `test/integration/hp2230.sh` does |
| the mask of a `MOD` is the mask of the driver | `ops-fold` computes it as `read ^ written`, so it can lack bits | do not take a mask from this capture as the full mask |
| `trace-filter --retvals` must run first | read values are already in place | skip this step |
| one segment is one load of the driver, cut at `MARK` lines | no `MARK` lines, and the chip starts again and again | use `split-trace --on chanspec`, or cut at a chip start |
| a cold segment is a first bring-up | the first start in `sta` does not write the first bring-up tables | see below |
| the driver runs as an AP | the driver is a station and scans before it joins | leave the scan out of the compared window |

- `ops-fold` does not count table data that goes out as `PHY.WRW` (wide write). The `len` of a `TBL` header can thus be too small.
- Example of the fold, on ops 2 to 17939 of `vfio-sta-2g6-20/vfio-sta`: `PHY.MOD` goes from 0 to 899, and `TBL.WR` from 0 to 270.

### First start and later starts

- Each `boot` file selects the tables 0x0002, 0x0003 and 0x0005 one time. No `sta` file selects them.
- The b43 port writes these tables only at a first bring-up.
- Thus the starts in `sta` are probably warm starts. This is inferred from the table writes.
- Compare a start in `sta` with a harness run that has `AC_FIRST_INIT=0`.
- Compare a first bring-up (`AC_FIRST_INIT=1`) with the start in `boot` that selects these tables.

## Repeated chip starts

- `boot` and `sta` hold repeated chip starts: 9 to 13 groups of core resets in `boot`, and 8 to 11 in `sta`.
- The driver started the chip again and again until it joined. Why it did so is not known.
- Do not read `boot` or `sta` as one start sequence. Use the last full start in `sta`: the last group of 9 resets.
- `assoc`, `upload`, `download` and `idle` hold no chip start.
- The two 80 MHz captures were compared with later captures without repeats.
- After the join, 95.5 to 97.0 % of the registers have the same last value. The later captures agree with each other in 94.7 to 97.6 %.
- In the chip start, 97.3 % of the values are the same. The later captures agree with each other in 98.0 to 99.7 %.
- The 2.4 GHz capture was not compared.

## Trace type

These captures are **bus traces** (`qemu-vfio` format of `b43trace mmio2ops`).
They are not `wl-diag` traces.
Both types use the same line format, `<ts> #<n> cpuN CLASS key=val`.
They record different levels.

| | `wl-diag` trace | this capture |
|---|---|---|
| source | hooks in the register functions of the `wl` driver | BAR0 accesses that QEMU logs |
| one line is | one call of a register function | one access on the bus |
| masked write | one `PHY.MOD`, `PHY.AND`, `PHY.OR` or `RAD.MOD` with its mask | a read and a write, no mask |
| table access | a `TBL.WR` or `TBL.RD` header with id, offset and length | writes to PHY 0x000d and 0x000e, then the data ports |
| read value | in a separate `RETVAL` line | in the read line |
| driver events | can hold `IOCTL` and `MARK` lines | none |

Example of a `wl-diag` trace: `bcm4360-rev3/r7000/traces/cold-2g20`.

### What the trace tools assume

The main tool chain (`test/unit/gates.sh` in b43-next) expects `wl-diag` traces of routers in AP mode.
The table shows where this capture differs and what to do.

| assumption | this capture | what to do |
|---|---|---|
| `fn-map` expects `MOD` ops | it has none | run `b43trace ops-fold fold` first |
| `band-delta` expects `TBL` headers | it has none | run `b43trace ops-fold fold` first |
| `cmp_skip.py` compares function-level ops | it has bus ops | use `--bus --rmw --anchor-values`, as `test/integration/hp2230.sh` does |
| the mask of a `MOD` is the mask of the driver | `ops-fold` computes it as `read ^ written`, so it can lack bits | do not take a mask from this capture as the full mask |
| `trace-filter --retvals` must run first | read values are already in place | skip this step |
| one segment is one load of the driver, cut at `MARK` lines | no `MARK` lines, and the chip starts again and again | use `split-trace --on chanspec`, or cut at a chip start |
| a cold segment is a first bring-up | the first start in `sta` does not write the first bring-up tables | see below |
| the driver runs as an AP | the driver is a station and scans before it joins | leave the scan out of the compared window |

- `ops-fold` does not count table data that goes out as `PHY.WRW` (wide write). The `len` of a `TBL` header can thus be too small.
- Example of the fold, on ops 2 to 17939 of `vfio-sta-2g6-20/vfio-sta`: `PHY.MOD` goes from 0 to 899, and `TBL.WR` from 0 to 270.

### First start and later starts

- Each `boot` file selects the tables 0x0002, 0x0003 and 0x0005 one time. No `sta` file selects them.
- The b43 port writes these tables only at a first bring-up.
- Thus the starts in `sta` are probably warm starts. This is inferred from the table writes.
- Compare a start in `sta` with a harness run that has `AC_FIRST_INIT=0`.
- Compare a first bring-up (`AC_FIRST_INIT=1`) with the start in `boot` that selects these tables.

## Redaction

- Kept: BAR0 accesses and PCI config writes.
- Removed: BAR2 (the chip memory window) and all other events.
- The station MAC and the AP MAC are set to 0 in each value that holds a part of them.
- The MAC bytes of every RCMTA row (OBJ accesses with `sel=0x40000`) are set to 0. The flags stay.
- The other MAC addresses of these rows are set to 0 in each value that holds a part of them.
- The SSID is set to 0. Each run of 4 or more printable characters in template and SHM writes is also set to 0.
- Accesses to the key data ports (0x7ca, 0x1e5) are removed.
- The key table at SHM 0x110c-0x141b is set to 0.
- In `srom.txt`, words 0x48-0x4a are 0. These words hold the card MAC address.
- A `BULK` line gives only the address and the length of a block write. It holds no values.
- A value that holds a MAC part by chance is also 0.

## Limits

- All captures come from one card.
- A bus trace does not show DMA content, such as descriptors and frames.
- A bus trace does not show writes that the microcode makes.
