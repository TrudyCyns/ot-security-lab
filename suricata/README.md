# Suricata detection

Signature-based detection for the Tripwire lab. Rules live in `tripwire.rules`. Suricata is installed natively (Ubuntu 26.04 ships it in universe: `sudo apt install suricata`).

## Enable the Modbus parser (one-time)

Suricata ships the Modbus parser off. In /etc/suricata/suricata.yaml, under `app-layer.protocols.modbus`, set:

    enabled: yes

with `detection-ports: dp: 502` (the default).

## Why the -k none flag

These pcaps were captured on the laptop's own Wi-Fi interface, so outgoing packets carry invalid checksums from NIC offloading. `-k none` tells Suricata not to validate checksums, so it does not skip those packets.

## Run against a pcap

`-S` loads only this rules file; `-l` is the output folder.

    mkdir -p out
    suricata -S suricata/tripwire.rules -k none \
      -r baseline/baseline-2026-12-16.pcapng -l out

Alerts land in out/eve.json. Count or list them:

    grep -o '"signature":"[^"]*"' out/eve.json | sort | uniq -c

## The rules

- **Rule 1 (source).** Any Modbus request to port 502 from a source   that is not the PLC. Catches all three attacks (all from .250).
- **Rule 2 (value).** A holding-register write above 100, the sane setpoint range. Catches the out-of-range attack, independent of source. Note: Suricata Modbus addresses are 1-based, so the wire register 0 is `address 1` in the rule.
- **Rule 3 (read).** Any Modbus read. The baseline has no reads, so a read means reconnaissance. Catches the scan, independent of source.

## What it misses

- An attacker who spoofs the PLC's IP or compromises the PLC: the source rule then sees a legitimate source.
- A stale allowlist after the hotspot reassigns the PLC's address.
- Function/source signals an attacker can match to blend in; only the
  value and read rules catch behaviour regardless of source.

## Results on the captured pcaps

- baseline: no alerts
- attack a (unauthorised write): rule 1
- attack b (out-of-range write): rule 1 + rule 2
- attack c (scan): rule 1 + rule 3

## Live detection

Run Suricata on the live Wi-Fi interface instead of a pcap. This needs root (raw socket) and the second attacker IP in place.

Setup (the second IP is wiped on reboot, so re-add it each session):

    sudo ip addr add 10.149.245.250/24 dev wlp0s20f3

Terminal 1 — run Suricata live on the interface:

    mkdir -p suricata/live
    sudo suricata -S suricata/tripwire.rules -k none -i wlp0s20f3 -l suricata/live

Wait for "Engine started", then leave it running.

Terminal 2 — watch alerts as they happen:

    tail -f suricata/live/fast.log

Terminal 3 — with OpenPLC polling (legitimate traffic), fire an attack:

    python3 attacks/a_unauthorised_write.py

Result: each attack produces a live alert in fast.log, e.g.

    TRIPWIRE unauthorised Modbus source [**] ... {TCP} 10.149.245.250:41917 -> 10.149.245.204:502

The legitimate PLC traffic from .179 produces no alerts. Each attack run uses a fresh ephemeral source port, so one run can show several lines. Stop Suricata with Ctrl-C.
