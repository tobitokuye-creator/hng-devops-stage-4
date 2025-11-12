#!/bin/bash
# vpcctl.sh - Create and configure VPCs and subnets on Linux
# Author: Oluwatobi Kuye
# Stage 4 - HNG DevOps Intern Task

set -e
echo "🔧 Cleaning up existing VPCs and interfaces..."
for ns in vpc1-pub vpc1-priv vpc2-pub vpc2-priv; do
  ip netns del $ns 2>/dev/null || true
done

for br in br-vpc1 br-vpc2; do
  ip link delete $br type bridge 2>/dev/null || true
done

for link in $(ip link show | grep veth | awk -F: '{print $2}' | awk '{$1=$1};1'); do
  ip link delete $link 2>/dev/null || true
done

echo "✅ Cleanup complete."


# ===============================

echo "🚀 Creating Virtual Private Clouds (VPC1 and VPC2)..."

# Enable IP forwarding for routing
sudo sysctl -w net.ipv4.ip_forward=1 >/dev/null

### --- VPC 1 Setup --- ###
echo "🧱 Setting up VPC1..."
sudo ip link add br-vpc1 type bridge || true
sudo ip addr add 10.0.0.1/16 dev br-vpc1 || true
sudo ip link set br-vpc1 up

# Public subnet
sudo ip netns add vpc1-pub || true
sudo ip link add veth-pub type veth peer name veth-pub-br || true
sudo ip link set veth-pub netns vpc1-pub
sudo ip link set veth-pub-br master br-vpc1
sudo ip link set veth-pub-br up
sudo ip netns exec vpc1-pub ip addr add 10.0.1.2/24 dev veth-pub
sudo ip netns exec vpc1-pub ip link set veth-pub up
sudo ip addr add 10.0.1.1/24 dev br-vpc1
sudo ip netns exec vpc1-pub ip route add default via 10.0.1.1

# Private subnet
sudo ip netns add vpc1-priv || true
sudo ip link add veth-priv type veth peer name veth-priv-br || true
sudo ip link set veth-priv netns vpc1-priv
sudo ip link set veth-priv-br master br-vpc1
sudo ip link set veth-priv-br up
sudo ip netns exec vpc1-priv ip addr add 10.0.2.2/24 dev veth-priv
sudo ip netns exec vpc1-priv ip link set veth-priv up
sudo ip addr add 10.0.2.1/24 dev br-vpc1
sudo ip netns exec vpc1-priv ip route add default via 10.0.2.1

### --- VPC 2 Setup --- ###
echo "🧱 Setting up VPC2..."
sudo ip link add br-vpc2 type bridge || true
sudo ip addr add 10.1.0.1/16 dev br-vpc2 || true
sudo ip link set br-vpc2 up

# Public subnet
sudo ip netns add vpc2-pub || true
sudo ip link add veth-pub2 type veth peer name veth-pub2-br || true
sudo ip link set veth-pub2 netns vpc2-pub
sudo ip link set veth-pub2-br master br-vpc2
sudo ip link set veth-pub2-br up
sudo ip netns exec vpc2-pub ip addr add 10.2.0.2/24 dev veth-pub2
sudo ip netns exec vpc2-pub ip link set veth-pub2 up
sudo ip addr add 10.2.0.1/24 dev br-vpc2
sudo ip netns exec vpc2-pub ip route add default via 10.2.0.1

# Private subnet
sudo ip netns add vpc2-priv || true
sudo ip link add veth-priv2 type veth peer name veth-priv2-br || true
sudo ip link set veth-priv2 netns vpc2-priv
sudo ip link set veth-priv2-br master br-vpc2
sudo ip link set veth-priv2-br up
sudo ip netns exec vpc2-priv ip addr add 10.3.0.3/24 dev veth-priv2
sudo ip netns exec vpc2-priv ip link set veth-priv2 up
sudo ip addr add 10.3.0.1/24 dev br-vpc2
sudo ip netns exec vpc2-priv ip route add default via 10.3.0.1

### --- NAT Gateway --- ###
echo "🌍 Setting up NAT Gateway for public subnets..."
INTERNET_IFACE=$(ip route | grep default | awk '{print $5}')
sudo iptables -t nat -A POSTROUTING -s 10.0.1.0/24 -o $INTERNET_IFACE -j MASQUERADE
sudo iptables -t nat -A POSTROUTING -s 10.2.0.0/24 -o $INTERNET_IFACE -j MASQUERADE

### --- VPC Peering --- ###
echo "🔗 Creating Peering between VPC1 and VPC2..."
sudo ip link add veth-vpc1-peer type veth peer name veth-vpc2-peer || true
sudo ip link set veth-vpc1-peer master br-vpc1
sudo ip link set veth-vpc2-peer master br-vpc2
sudo ip link set veth-vpc1-peer up
sudo ip link set veth-vpc2-peer up
sudo ip addr add 10.255.0.1/30 dev veth-vpc1-peer
sudo ip addr add 10.255.0.2/30 dev veth-vpc2-peer
sudo ip route add 10.1.0.0/16 via 10.255.0.2 dev veth-vpc1-peer || true
sudo ip route add 10.0.0.0/16 via 10.255.0.1 dev veth-vpc2-peer || true

echo "✅ VPC setup complete!"
