# Network Design

## Overview

CloudStack networking is the hardest part of this lab. The design below is the exact layout used during the first stable deployment.

## Network Model

- Zone type: Basic Zone
- Network type: Shared Network
- Network security: Security Groups
- System VM: Virtual Router

## Interface and Bridge Mapping

Host network interfaces used in this lab:

- physical NIC: `enp1s0`
- management/public bridge: `cloudbr0`
- guest bridge (optional): `cloudbr1`

CloudStack traffic mapping used:

- Management traffic -> `cloudbr0`
- Public traffic -> `cloudbr0`
- Guest traffic -> `cloudbr1` (or `cloudbr0` in single-NIC fallback)

## Addressing Plan

- Management network: `10.40.10.0/24`
- Management gateway: `10.40.10.1`
- Host management IP: `10.40.10.21`
- Guest network: `10.40.20.0/24`
- DNS used in lab: `1.1.1.1`, `8.8.8.8`

## Bridge Validation Commands

Commands used before adding the host in CloudStack:

```bash
ip -br addr
ip link show type bridge
bridge link
ip route
```

Expected checks:

- `cloudbr0` is `UP`
- physical NIC is attached to the correct bridge
- management IP is on `cloudbr0`, not directly on `enp1s0`
- default route points to management gateway

## Practical Notes

- Single-NIC mode works, but traffic separation is weak and troubleshooting takes longer.
- Two-bridge layout is easier to reason about when guest connectivity fails.
- Disabling bridge netfilter (`bridge-nf-call-iptables=0`) reduced console/network edge cases in this lab.

## Common Failure Patterns Seen

### Host adds successfully, but guest traffic fails

Cause in this lab: guest traffic was mapped to wrong bridge.

### System VM starts, but DHCP does not reach guests

Cause in this lab: bridge state was up but physical NIC was not enslaved correctly.

### Console behavior unstable

Cause in this lab: firewall/netfilter interaction with bridge traffic.

## Lessons Learned

- install steps are easy compared to network validation
- bridge/IP ownership mistakes are high-frequency failures
- validating bridge state before CloudStack host add saves time
