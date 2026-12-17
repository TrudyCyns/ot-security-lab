# Attacks

## A1: Reach the device

In this attack, we gave the laptop a secondary IP address on the hotspot interface and the used pymodbus to send a command to the ESP32 via that secondary IP (10.149.245.250) turning the LED (coil 0) on and the command was effected.

We then started a Wireshark capture where we started with OpenPLC sending legitimate commands and during the run we also triggered the unautorised_write sript. in the capture, we saw that when the unauthorised write was triggered, it did the write without issue and as soon as it was done, OpenPLC took control again so nothing broke.

The differences between the two was the IP address and the Function code (15 for the legitimate write nad 5 for the malicious write). However, an attacker could bypass this by uding the right function code making the unauthorised write identical to the legitimate one but for the IP address.

At the device level the malicious write is identical to a legitimate one. Only the network context (wrong source) reveals it.

## A2: Out-of-Range Write

In this attack, we add a register (Register 0) storing speed. The speead range expected is 0 to 100 but with a python script (`b_out_of_range_write.py`), we write a speed of `65535` to the register.

The write is successful and the traffic is captured in `b_out_of_range_write.pcapng`. In the packet, we notice a few things:

- The query is coming from the secondary laptop IP which we are treating as the attacker.
- The unit identifier is `1`.
- The function code is `6` (Write Single Register).

At the device level, this write could be used to alter the speed of a machine in a plant that could cause harm or destruction of products.

### How can we detect this attack?

Our baseline was established so we look for deviations:

- The source IP (-250 instead if 179).
- The query is writing to a register.

Other difference that occur as `pymodbus` defaults and not necessarily because the attacker uses them are: the Unit Identifier (1 instead of 0), the function code.

## A3: The Scan

This attack does not cause sabotage. It is reconnaissance. The attacker is gathering information about the device.

In the packet, we see some new information. We see 2 new function codes: `1` (Read Coils) and `3` (Read Holding Registers).

### Detection

The baseline only performs writes, so a burst of read queries would alert us of this attack.
