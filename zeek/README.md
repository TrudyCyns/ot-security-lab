# Zeek detection

Detection for the Tripwire lab, run from the official Zeek Docker image
(the laptop is on Ubuntu 26.04, so Zeek is not installed natively).

## Prerequisite

Docker. Pull the image once:

``` bash
  docker pull zeek/zeek:lts
```

## Why the -C flag

These pcaps were captured on the laptop's own Wi-Fi interface. The network
card computes checksums in hardware, so captured outgoing packets carry
invalid checksums. By default Zeek discards such packets, which would drop
the controller's own queries. `-C` tells Zeek to ignore checksums.

## Generate logs from a pcap

Writes conn.log, modbus.log, etc. into this folder:

``` bash
  docker run --rm --user $(id -u):$(id -g) -v "$PWD":/data -w /data/zeek zeek/zeek:lts zeek -C -r /data/baseline/baseline-2026-12-16.pcapng
```

## Run the detection script

Alerts print to the screen; logs go to /tmp to avoid permission noise:

``` bash
  docker run --rm --user $(id -u):$(id -g) -v "$PWD":/data -w /tmp zeek/zeek:lts zeek -C -r /data/attacks/a_unauthorised_write.pcapng /data/zeek/detect.zeek
```

## What detect.zeek catches

- Any Modbus request from a source not in the allowlist. Catches all three
  attacks, which come from 10.149.245.250.
- Any single-register write with value above 100 (the sane setpoint range).
  Catches the out-of-range attack independently of its source.

## What it misses

- An attacker who spoofs the controller's IP, or who compromises the
  controller itself: the source then looks legitimate.
- A stale allowlist. If the hotspot reassigns the controller's address, the
  real controller may be flagged, or a new device may be trusted. Re-check
  the allowlist whenever addresses change.
- Coil writes have no numeric range, so only register writes are bounds-checked.
