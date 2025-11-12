# 🏗️ HNG DevOps Stage 4 — Build Your Own VPC on Linux

This project recreates an AWS-like VPC architecture using **Linux namespaces**, **veth pairs**, **bridges**, **routing**, and **iptables** — without any cloud tools.

## 🌍 Features
- Two VPCs (VPC1, VPC2)
- Public and Private subnets per VPC
- Internal routing and NAT for internet access
- Peering between VPCs
- Firewall policies with JSON-based security groups
- Full lifecycle automation (create, test, cleanup)

## ⚙️ Usage

### 1️⃣ Create everything
```bash
chmod +x vpcctl.sh
sudo ./vpcctl.sh
