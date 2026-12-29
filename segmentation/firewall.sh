#!/usr/bin/env bash
# segmentation/firewall.sh — only the PLC may reach the field device's Modbus port
# Run with: sudo bash segmentation/firewall.sh
set -euo pipefail
NS=field
PLC=10.10.0.10

ip netns exec $NS nft flush ruleset
ip netns exec $NS nft add table inet filter
ip netns exec $NS nft 'add chain inet filter input { type filter hook input priority 0; policy accept; }'
ip netns exec $NS nft add rule inet filter input tcp dport 502 ip saddr $PLC accept
ip netns exec $NS nft add rule inet filter input tcp dport 502 drop
echo "Firewall applied in $NS: only $PLC may reach tcp/502."
ip netns exec $NS nft list ruleset