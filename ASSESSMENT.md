# Security Assessment: OT lab with an ESP32 Modbus TCP field device

## Findings

### F1. The device takes write commands from any machine on the network (High)

The ESP32 accepts Modbus TCP write commands without checking who sent them. A Python script on my laptop, acting as an unauthorised server, switched the "motor" (coil 0) on and off. Modbus TCP has no authentication, so the device cannot tell this script apart from a legitimate controller.

This is High risk because the attacker only needs network acess and free tools and their actions directly reach the physical  process. In a plant, the same command could start or stop a motor, a pump or a valve.

**Evidence:** `evidence/modbus-attack.pcapng` and `evidence/write-single-coil.png`.

**MITRE ATT&CK for ICS:** Unauthorized Message: Command Message (T1692.001).

### F2. Commands and device state cross the network in plain text (Medium)

Wireshark decodes every request and response in full, including the function code, the coil number and the value. The device's reply also confirms that a command worked, so an attacker does not need to check the device physically.

This is Medium because reading the traffic does no harm by itself. But it shows an attacker which device to target, which coil controls what, and when it changes, which makes F1 easier to carry out unnoticed. In OT, keeping the process running and correct usually matters more than keeping data secret, so this ranks below F1.

**MITRE ATT&CK for ICS:** Network Sniffing (T0842).

### Observation. The device did not recover from network disruption (not rated)

My home router repeatedly disconnected the ESP32 (`Wi-Fi reason code 36`), and the first firmware version never rejoined. I fixed the reconnect logic and moved the lab to a dedicated network. I did not test this as an attack, but a field device that cannot recover from network problems is an availability risk in itself.

## Recommendations

1. **Segment the control network (addresses F1 and F2):** Put controllers and field    devices on their own network, behind a firewall that allows Modbus (TCP port 502)    only from the controller's address, with no direct path from office IT or the    internet. This comes first because it protects every device at once and needs no    change to the devices themselves, which in a plant often cannot be patched. ATT&CK mitigations: Network Segmentation, Network Allowlists.

2. **Accept commands only from the controller, on the device itself (F1):** Where a    device supports it, have it ignore connections from any address except the    controller's. This is a second layer behind the firewall. It is weaker on its own, because an attacker on the same network can fake an address. Status: planned next in this lab.

3. **Monitor control traffic (F1 and F2):** Alert on any write command from a source other than the controller, and on new devices that start speaking Modbus. This catches what the first two miss, such as a compromised machine inside the control network. Status: planned in this lab.

4. **Move to authenticated, encrypted communication where devices support it (F1 and F2):** Modbus/TCP Security runs Modbus over TLS, and a VPN or an inline security gateway can protect devices that cannot run it. This comes last because it usually means new devices or firmware, which plants replace slowly. ATT&CK mitigations: Communication Authenticity, Encrypt Network Traffic.

5. **Make field devices recover from network loss (Observation):** Devices should rejoin the network on their own and be tested for it. Status: fixed in this lab's firmware.

## Scope and method

The lab is on an ESP32-S3-DevKitC-1 running a Modbus TCP server, with coil 0 driving an LED that stands in for a motor. It sat on an isolated Wi-Fi network (a phone hotspot). The tester was a laptop on the same network with pymodbus and Wireshark.

I sent read and write commands from a second, unauthorised Modbus server, captured the traffic in Wireshark (filtered to TCP port 502), and checked whether the device treated commands differently depending on who sent them.

I have not yet tested the OpenPLC controller, the controller's own network services (ports 8443 and 8445), wireless attacks, denial of service, and physical access to the device.

In terns of severity ratings:

- High means easy to carry out and acting directly on the physical process.
- Medium means it helps such an attack without causing harm by itself.
- Low means minor impact.

**Limits:** This is a one-device lab. The findings describe Modbus TCP and this device, not any real plant.

## Summary

I tested a small lab version of a factory control setup, in which a microcontroller stands in for a machine controlled over Modbus TCP, a protocol widely used in industrial plants. Any computer that could reach the device over the network could switch the machine on and off, because the protocol does not check who sends a command. The commands also travel unprotected, so anyone on the network can see what is being controlled and when. The most effective first step is to put control equipment on its own network that only the controller can reach, and then to watch for commands from unexpected sources.
