# Architecture

## Overview

This lab uses a **single-node CloudStack deployment**.

All components run on one server.

---

## Host

- Linux (Ubuntu / AlmaLinux)
- KVM / libvirt
- High CPU / RAM
- NVMe storage

---

## Components

### Management Server
Controls the cloud and provides UI/API.

### CloudStack Agent
Runs on the host and executes VM operations.

### KVM Hypervisor
Runs virtual machines via libvirt.

### Storage

- Primary -> VM disks
- Secondary -> templates, ISOs

---

## Layout

[ Physical Server ]
|-- CloudStack Management
|-- CloudStack Agent
|-- KVM/libvirt
|-- Storage
`-- Network bridges

---

## Advantages

- simple setup
- easy debugging
- fast deployment

---

## Limitations

- single point of failure
- not scalable
- not production-ready

---

## Future Improvements

- multi-node cluster
- separate management node
- distributed storage
