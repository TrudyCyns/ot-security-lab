# OT Security Lab: Modbus write detection

A small operational-technology (OT) security lab built around an unauthenticated Modbus/TCP field device. It simulates realistic attacks against the device, detects them two different ways (Zeek and Suricata), compares the two, and demonstrates network segmentation that blocks an attacker while still logging the attempt.

Everything runs against my own lab only.

## What's in the lab

- An **ESP32-S3** running a Modbus/TCP server (port 502). Coil 0 drives an LED that stands in for a motor; holding register 0 is a "speed setpoint". The device has no authentication — it obeys any well-formed request.
- **OpenPLC** (v3) as the legitimate controller, polling the device.
- Both sit on an isolated phone hotspot with one laptop.

```o
                 phone hotspot (Wi-Fi)
                          |
        +-----------------+-----------------+
        |                                   |
   OpenPLC (PLC)                       ESP32-S3
   legitimate control            Modbus/TCP server :502
   writes coil 0                 coil 0 = "motor", HReg 0 = "speed"
        |                                   ^
        |  Wireshark / Zeek / Suricata      |
        +--------- attacker (2nd IP) --------+
             unauthorised writes, scan
```

## The three attacks (see `attacks/`)

1. **Unauthorised write** — a write to coil 0 from a source that is not the PLC.
2. **Out-of-range write** — a nonsense value (65535) to the speed setpoint, which the device stores without any bounds check.
3. **Scan** — reading across coils and registers to map what the device exposes.

Each has a script and a captured pcap, with notes on the physical consequence if this were a real process.

## Detection

Two tools, same traffic, compared.

- **Zeek** (`zeek/`): a short script that alerts on any Modbus request from a non-allowlisted source, and on out-of-range register writes.
- **Suricata** (`suricata/`): signature rules for the same, plus a rule for any Modbus read.

Results (full table in `results/matrix.md`):

| Attack | Zeek | Suricata |
|--------|------|----------|
| unauthorised write | detected (source) | detected (source) |
| out-of-range write | detected (source + value) | detected (source + value) |
| scan | detected (source) | detected (source + read) |

Both tools detect all three, with **no false positives on the baseline**. The source allowlist alone catches everything here because the attacker used a separate IP; the value and read rules are extra, behaviour-based signals that would still fire if the attacker matched the PLC's address.

## Segmentation and response (see `segmentation/`)

A separate **virtual** demo (Linux network namespaces, not physical hardware): three zones — control, field, attacker — with an nftables rule allowing the Modbus port only from the PLC. The attacker is blocked, but Suricata still logs the blocked attempt. Blocking stops the attack; logging tells you it happened.

## How to reproduce

Prerequisites: a Linux laptop, Docker (for Zeek), Suricata, pymodbus, Wireshark, nftables. Detailed commands live with each part:

- `baseline/notes.md` — capture and characterise normal traffic
- `attacks/notes.md` — the three attack scripts and pcaps
- `zeek/README.md` — Zeek detection via Docker
- `suricata/README.md` — Suricata rules, offline and live
- `segmentation/README.md` — the virtual segmentation demo
- `results/matrix.md` — the detection matrix
- `docs/threat-model.md` — the threat model

## Limitations

- The device has no authentication, so detection rests on source allowlisting, value bounds and traffic patterns, not on identity. An attacker who spoofs the PLC's address or compromises the PLC defeats the source signal.
- The lab runs on a phone hotspot whose addresses can change; a stale allowlist causes false positives or misses.
- Segmentation is demonstrated virtually on one laptop, not as physical isolation of the ESP32, which this setup cannot do.

## What I'd do next

- Add timing-based detection for the polling rhythm.
- Test detection against an attacker that mimics the PLC's source and function codes, the harder case.
- Extend beyond Modbus to another OT protocol (DNP3 or OPC UA).
