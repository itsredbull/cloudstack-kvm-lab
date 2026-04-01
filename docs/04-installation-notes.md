# Installation Notes

## Deployment Model

This lab runs on a single host with:

- CloudStack Management Server
- CloudStack Agent
- KVM Hypervisor

## Installation Sequence Used

### 1. Base host and packages

- installed KVM/libvirt stack
- validated `libvirtd` service
- prepared bridge interfaces before CloudStack package install

### 2. Database and management server

- prepared database backend for CloudStack
- installed management server packages
- initialized management services

### 3. Agent and hypervisor integration

- installed `cloudstack-agent`
- validated libvirt socket and permissions
- validated host-side bridge mapping used by CloudStack traffic types

### 4. Storage registration

- mounted `/export/primary`
- mounted `/export/secondary`
- confirmed both were available before adding storage in CloudStack UI

### 5. Zone and host registration

- created Basic Zone
- added host with bridge mapping
- deployed system VM and first guest VM for validation

## Commands Used for Validation

```bash
systemctl is-active cloudstack-management
systemctl is-active cloudstack-agent
systemctl is-active libvirtd
virsh -c qemu:///system list --all
ip link show type bridge
```

## Validation Points

After initial deployment, the environment was treated as healthy only when:

- management and agent services remained stable without restart loop
- host status in CloudStack stayed `Up`
- system VM deployed successfully
- first guest VM received IP and outbound connectivity

## Notes

In this lab, package installation itself was straightforward. Most effort was spent on:

- bridge mapping correctness
- host DNS/hostname consistency
- storage path stability
