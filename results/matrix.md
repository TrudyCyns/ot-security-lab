# Results Matrix

We used two tools for detection: Zeek and Suricata. This is how they compared to each other.

| Attack                  | Zeek                      | Suricata                 |
|-------------------------|---------------------------|--------------------------|
| (A1) unauthorized write | detected (source)         | detected (source)        |
| (A2) out-of-range write | detected (source + value) | detected (source + value)|
| (A3) scan               | detected (source)         | detected (source + read) |

All three were detected mainly because the attacker used a separate IP (.250). The value and read rules are the signals that would still catch an attacker who matched the PLC's source, which is the harder case the limitations describe.

**Baseline False Positives:**

- Zeek: 0
- Suricata: 0

**Alert Timing:** Both tools support offline and live detection. We used Zeek offline and Suricata both ways. Therefore, we can only report measured live timing for Suricata, where alerts appeared in the same second as the attack with no noticeable delay.

**Limitations:**

- An attacker who spoofs the legit IP will not be detected.
- If the hotspot reassigns the legit IPs, the legit devices may be flagged, or a malicious device may be missed.
