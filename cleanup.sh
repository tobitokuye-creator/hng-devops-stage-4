#!/bin/bash
# cleanup.sh - Delete all VPCs, bridges, and namespaces

echo "🧹 Cleaning up..."
for ns in vpc1-pub vpc1-priv vpc2-pub vpc2-priv; do
  sudo ip netns del $ns 2>/dev/null || true
done

for br in br-vpc1 br-vpc2; do
  sudo ip link del $br 2>/dev/null || true
done

sudo ip link del veth-vpc1-peer 2>/dev/null || true
sudo iptables -t nat -F POSTROUTING
echo "✅ All VPC components removed!"
