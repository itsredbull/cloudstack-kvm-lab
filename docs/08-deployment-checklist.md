# Deployment Checklist

## Before Installation

- verify CPU virtualization support: `egrep -c '(vmx|svm)' /proc/cpuinfo`
- verify hostname and DNS: `hostname -f`, `getent hosts $(hostname -f)`
- verify KVM and libvirt: `lsmod | grep kvm`, `systemctl is-active libvirtd`
- verify bridge networking: `ip link show type bridge`, `bridge link`
- verify storage path availability: `findmnt /export/primary /export/secondary`

## After Management Installation

- verify service status: `systemctl is-active cloudstack-management`
- verify management logs are clean: `journalctl -u cloudstack-management -n 100`
- verify UI availability: `curl -I http://<management-ip>:8080/client`
- verify DB connectivity from service logs

## After Agent Installation

- verify agent status: `systemctl is-active cloudstack-agent`
- verify agent log heartbeat: `journalctl -u cloudstack-agent -n 100`
- verify libvirt connectivity: `virsh -c qemu:///system list --all`
- verify host registration in CloudStack UI

## After Zone Setup

- verify network offering selection matches Basic Zone model
- verify primary storage in UI shows `Up`
- verify secondary storage in UI shows `Up`
- verify system VM deployment reaches `Running`

## After First Guest VM

- verify VM starts and reaches `Running`
- verify IP assignment in guest details
- verify console access from CloudStack UI
- verify outbound connectivity (ping or package update)

## Sign-off Criteria

Deployment is accepted in this lab when:

- host remains stable for 24h without agent restart loop
- at least one system VM and one guest VM are running
- guest VM has IP + outbound connectivity
