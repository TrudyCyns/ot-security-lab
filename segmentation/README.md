# Segmentation and response (virtual)

A virtual demonstration of network segmentation for the Modbus lab. It runs
entirely on one laptop using Linux network namespaces — there is **no physical
segmentation of the ESP32**. The zones and the field device are software
stand-ins, labelled virtual throughout.

## Topology

Three namespaces on a bridge (br-ot, 10.10.0.0/24):

- control (PLC)   10.10.0.10
- field (device)  10.10.0.20  — software Modbus server, stands in for the ESP32
- attacker        10.10.0.30

## Prerequisites

- nftables (`sudo apt install nftables`)
- pymodbus installed for root, since the namespaces run under sudo:
  `sudo pip install --break-system-packages pymodbus`

## Build the topology

Wipes any previous run and rebuilds the three zones:

    sudo bash segmentation/build.sh

## Start the field device

In its own terminal, leave running:

    sudo ip netns exec field python3 segmentation/server.py

## Before: no firewall

Both the PLC and the attacker can write to the device.

    sudo ip netns exec control  python3 segmentation/client_test.py   # write error? False
    sudo ip netns exec attacker python3 segmentation/client_test.py   # write error? False

## After: apply the firewall

Only the PLC may reach tcp/502 on the field device.

    sudo bash segmentation/firewall.sh

    sudo ip netns exec control  python3 segmentation/client_test.py   # write error? False
    sudo ip netns exec attacker python3 segmentation/client_test.py   # CONNECT FAILED

## The IDS still logs the blocked attempt

Suricata watches the field's bridge-side interface, where packets pass before
the firewall drops them.

    mkdir -p segmentation/ids
    sudo suricata -S segmentation/segmentation.rules -k none -i field-br -l segmentation/ids

Fire the attacker again, then:

    grep TRIPWIRE segmentation/ids/fast.log

The attacker's attempt is logged (source 10.10.0.30) even though the write was
blocked. The PLC produces no alert.

## Why log something the firewall already blocks

Blocking stops this attempt; logging tells the security team it happened. That
gives early warning that a host inside the trusted network may be compromised,
a record of malicious sources to add to block lists, insight into attacker
behaviour for tuning the rules, and an audit trail proving the firewall is
doing its job.

## Tear down

    sudo ip netns del control field attacker
    sudo ip link del br-ot

## Limitation

This is virtual segmentation on one host. It demonstrates the control (firewall
allowlist) and the monitoring (IDS logging the blocked attempt), not physical
isolation of the real ESP32, which the single-laptop/hotspot setup cannot do.
