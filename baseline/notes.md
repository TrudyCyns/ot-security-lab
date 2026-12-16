# The Baseline

This is the baseline of the project. it records packets of the ESP32-S3 LED toggling on and off over a period of 12 minutes.

The capture is in `baseline/baseline-2026-12-16.pcapng`. The blink program (`baseline/blink.st`) toggles the LED every 10 seconds.

## Source and destination IPs

- The Source IP is the laptop IP (10.149.245.179).
- The Destination IP is the ESP32-S3 IP (10.149.245.204).

These IPs come from the hotspot and can change.

## Function codes

The only function code recorded is 15 for Write Multiple Coils. Filtering the packets with `modbus.func_code != 15` returned 0 packets.  

## Register addresses

Coil 0, count 1. No registers defined.

## Polling interval

The polling interval has a mean of `169 ms`, minimum of `109 ms`, maximum of `1,584 ms` over 4,395 queries in the 12-minute capture. The interval is not constant, so any timing rule needs a tolerance.

## Value ranges

Coil 0: True (1) or False (0).
