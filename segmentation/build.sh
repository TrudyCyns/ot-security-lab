#!/usr/bin/env bash
# segmentation/build.sh — virtual OT segmentation demo (all on one laptop)
# Zones: control (PLC) 10.10.0.10, field (device) 10.10.0.20, attacker 10.10.0.30
# Run with: sudo bash segmentation/build.sh
set -euo pipefail
BR=br-ot

# Clean any previous run
for ns in control field attacker; do ip netns del $ns 2>/dev/null || true; done
ip link del $BR 2>/dev/null || true

# Bridge
ip link add $BR type bridge
ip addr add 10.10.0.1/24 dev $BR
ip link set $BR up

make_zone () {
  local ns=$1 ip=$2
  ip netns add $ns
  ip link add ${ns}-in type veth peer name ${ns}-br
  ip link set ${ns}-in netns $ns
  ip link set ${ns}-br master $BR
  ip link set ${ns}-br up
  ip netns exec $ns ip addr add ${ip}/24 dev ${ns}-in
  ip netns exec $ns ip link set ${ns}-in up
  ip netns exec $ns ip link set lo up
}

make_zone control  10.10.0.10
make_zone field    10.10.0.20
make_zone attacker 10.10.0.30

echo "Topology up. Reachability to field (10.10.0.20):"
ip netns exec control  ping -c1 -W1 10.10.0.20 >/dev/null && echo "  control  -> field OK"
ip netns exec attacker ping -c1 -W1 10.10.0.20 >/dev/null && echo "  attacker -> field OK"