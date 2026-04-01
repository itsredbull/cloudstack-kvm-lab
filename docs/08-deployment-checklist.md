# Deployment Checklist

## Before Installation

- CPU virtualization check: `egrep -c '(vmx|svm)' /proc/cpuinfo`
- pass condition: output > `0`

- Hostname and DNS check: `hostname -f`, `getent hosts $(hostname -f)`
- pass condition: hostname resolves to management IP

- KVM/libvirt check: `lsmod | grep kvm`, `systemctl is-active libvirtd`
- pass condition: KVM modules loaded and `libvirtd` is `active`

- Bridge check: `ip link show type bridge`, `bridge link`
- pass condition: `cloudbr0` is up and physical NIC is attached to bridge

- Storage check: `findmnt /export/primary /export/secondary`
- pass condition: both mount points visible and writable

## After Management Installation

- service check: `systemctl is-active cloudstack-management`
- pass condition: output `active`

- log check: `journalctl -u cloudstack-management -n 100`
- pass condition: no repeating fatal errors

- UI check: `curl -I http://<management-ip>:8080/client`
- pass condition: HTTP response returned

## After Agent Installation

- service check: `systemctl is-active cloudstack-agent`
- pass condition: output `active`

- agent log check: `journalctl -u cloudstack-agent -n 100`
- pass condition: no libvirt socket failure loop

- libvirt check: `virsh -c qemu:///system list --all`
- pass condition: command returns without connection error

## After Zone Setup

- host status in UI
- pass condition: host remains `Up`

- primary and secondary storage status
- pass condition: both remain `Up`

- system VM deployment
- pass condition: state reaches `Running`

## After First Guest VM

- guest VM lifecycle
- pass condition: state reaches `Running`

- IP assignment
- pass condition: guest receives expected subnet IP

- console test
- pass condition: console opens reliably

- outbound network test
- pass condition: guest can reach internet or upstream gateway

## Final Sign-off

Deployment is accepted for this lab if all pass conditions hold for 24 hours with no agent restart loop.
