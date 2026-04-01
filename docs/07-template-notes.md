# Template Notes

## Overview

Templates drive repeatable VM deployment in CloudStack. This lab currently uses Linux templates first.

## Linux Template Workflow Used in This Lab

### 1) Prepare source VM

- install a minimal Linux VM on KVM
- keep disk size small for fast template transfer
- use virtio network + disk

### 2) Install baseline packages inside VM

```bash
sudo dnf install -y cloud-init qemu-guest-agent || sudo apt install -y cloud-init qemu-guest-agent
sudo systemctl enable cloud-init qemu-guest-agent
```

### 3) Clean instance-specific state before capture

```bash
sudo cloud-init clean --logs
sudo truncate -s 0 /etc/machine-id
sudo rm -f /var/lib/dbus/machine-id
sudo sync
```

Then shut down the VM.

### 4) Export and register template

- export disk as qcow2 or raw (matching your storage strategy)
- upload to secondary storage
- register template in CloudStack UI with correct OS type and hypervisor

### 5) Validate template

Deploy one test VM and verify:

- VM gets IP address
- SSH is reachable
- cloud-init executed
- default user login works as expected

## Template Validation Commands

Inside deployed guest:

```bash
cloud-init status --long
ip -br addr
systemctl is-active qemu-guest-agent
```

Expected:

- `cloud-init` status is `done`
- guest NIC has expected address
- guest agent is active

## Windows Template Notes (planned)

- validate VirtIO driver behavior
- run sysprep correctly before capture
- test password reset behavior from CloudStack

## Common Mistakes Seen

- capturing template without cleaning machine-id
- missing cloud-init package
- wrong template OS type selected in CloudStack
- skipping first-boot validation after registration
