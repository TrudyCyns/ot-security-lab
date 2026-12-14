# OT security lab: unauthenticated Modbus TCP

**Status: in progress**

**Assessment report:** [ASSESSMENT.md](ASSESSMENT.md), with findings, severity and prioritised recommendations.

A small industrial control lab I built to learn operational technology (OT) security. An ESP32-S3 acts as a field device running a Modbus TCP server. Its LED stands in for a motor, controlled through coil 0.

## Finding 1: the device obeys commands from anyone on the network

Modbus TCP has no authentication and no encryption. A short Python script on my laptop, acting as an unauthorised server, switched the "motor" on and off. The device cannot tell this script apart from a legitimate controller.

In Wireshark, the command is a plain Write Single Coil request (function code 5) to coil 0 with the value 0xFF00 (on) or 0x0000 (off). The device echoes the request back to confirm, which also tells an attacker that the command worked.

Evidence:

- `evidence/modbus-attack.pcapng`, a capture filtered to port 502
- `evidence/write-single-coil.png`, the decoded request in Wireshark

**Why it matters.**

In a plant, any compromised machine that can reach a Modbus device could start or stop equipment. The protocol cannot be changed, so the defences are limiting which machines can reach the device (network segmentation) and watching for unexpected commands (monitoring).

## Setup

- ESP32-S3-DevKitC-1, Arduino framework via PlatformIO, `modbus-esp8266` library
- Python 3 with `pymodbus`
- Wireshark

Wi-Fi credentials live in `esp32-modbus/include/secrets.h`, which is excluded from the repository.

## Lab notes

The router on my home network kept disconnecting the device (Wi-Fi reason code 36, "station leaving"). I moved the lab to a dedicated hotspot, which fixed the drops and keeps attack traffic off a shared network.

## Next steps

- Add OpenPLC Runtime v4 as the legitimate controller
- Make the device accept commands only from the controller's address
- Detect write commands from unexpected sources
- Test the recommendations in the lab and update the assessment
