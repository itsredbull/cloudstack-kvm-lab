# Network Design

## Overview

CloudStack networking is complex.  
This lab uses a simplified **bridge-based design**.

---

## Goals

- provide connectivity for VMs
- allow system VM communication
- keep setup simple

---

## Interface

Example:

- eth0 (physical NIC)

---

## Bridges

Typical setup:

- cloudbr0 -> management + public traffic
- cloudbr1 -> guest traffic (optional)

---

## Network Model

- Basic Zone
- Shared Network
- Virtual Router

---

## Key Concepts

### Bridge networking
Linux bridges connect VMs to physical network.

### Security Groups
Used for firewall rules instead of advanced networking.

### System VM
Handles DHCP, routing, DNS.

---

## Common Issues

### Bridge misconfiguration
VMs fail to get IP.

### iptables problems
Can break console/VNC.

### Incorrect interface binding
Agent fails or VMs fail to start.

---

## Lessons Learned

- networking is hardest part of CloudStack
- simple design reduces issues
- single NIC setups need careful planning
