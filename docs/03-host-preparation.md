# Host Preparation

## Goal

Prepare a Linux host for running Apache CloudStack with KVM/libvirt.

## Host Requirements

Recommended lab requirements:

- multi-core CPU with virtualization support
- sufficient RAM for management server, system VMs, and guest VMs
- fast local or network-backed storage
- Linux host OS
- stable network bridge configuration

## Operating System

This lab was tested with Linux distributions commonly used for server deployments, such as:

- Ubuntu Server
- AlmaLinux

## Virtualization Layer

The host must support:

- KVM
- libvirt
- bridge networking

## Preparation Tasks

### 1. Verify CPU virtualization support
Check that virtualization extensions are available and enabled in BIOS.

### 2. Install KVM and libvirt
Install the required virtualization packages and verify that libvirtd is running.

### 3. Prepare bridge networking
Create and validate the Linux bridge design before CloudStack installation.

### 4. Validate hostname and DNS
CloudStack components are sensitive to hostname resolution and service communication.

### 5. Confirm storage paths
Decide where primary and secondary storage will live before starting deployment.

## Validation Checklist

Before installing CloudStack, verify:

- KVM modules loaded
- libvirt service active
- bridge interfaces available
- correct IP addressing
- hostname resolves correctly
- storage mount points accessible
