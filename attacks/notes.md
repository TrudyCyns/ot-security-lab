# Attacks

## A1: Reach the device

In this attack, we gave the laptop a secondary IP address on the hotspot interface and the used pymodbus to send a command to the ESP32 via that secondary IP (10.149.245.250) turning the LED (coil 0) on and the command was effected.

We then started a Wireshark capture where we started with OpenPLC sending legitimate commands and during the run we also triggered the unautorised_write sript. in the capture, we saw that when the unauthorised write was triggered, it did the write without issue and as soon as it was done, OpenPLC took control again so nothing broke.

The differences between the two was the IP address and the Function code (15 for the legitimate write nad 5 for the malicious write). However, an attacker could bypass this by uding the right function code making the unauthorised write identical to the legitimate one but for the IP address.

At the device level the malicious write is identical to a legitimate one. Only the network context (wrong source) reveals it.
