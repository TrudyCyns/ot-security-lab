# Threat Model

## Who can reach the ESP32's Modbus port?

The ESP32 Modbus server (TCP port 502) accepts well-formed requests from any device on the hotspot network. It does not check who sent them. Currently the laptop and the phone are on the hotspot, but any device that joins, or any compromised device already on it, can reach the port. The Wi-Fi password is the only barrier.

## What does a malicious write do?

In the lab, a write to coil 0 switches the LED on or off. If coil 0 controlled a real machine, the same unauthenticated write could start it while someone is working on it, or stop equipment such as a cooling or dosing pump. The harm ranges from injury to a damaged or unsafe process. In a real plant, safety systems and interlocks are separate layers that may limit this, and the lab does not model them.

## Who is the attacker?

The assumed attacker is a device on the same network as the ESP32 that holds no credentials for it. This covers a malicious insider, an outsider who has joined the network, or a compromised device. They can send write commands, read values and scan addresses. Tripwire covers these three. Denial-of-service and encrypted or authenticated Modbus are out of scope. All attack scripts run only against this lab.
