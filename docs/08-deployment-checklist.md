# Deployment Checklist

## Before Installation

- CloudStack repo check (RHEL family): `dnf repolist | grep cloudstack`
- pass condition: CloudStack 4.22 repo is visible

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

- Java runtime check: `java -version`
- pass condition: Java 17 is active for CloudStack 4.22.x

- SELinux baseline check: `getenforce`
- pass condition: `Permissive` for this lab method

- time sync check: `systemctl is-active chronyd || systemctl is-active chrony`
- pass condition: NTP service is `active`

- NFS export check: `showmount -e localhost`
- pass condition: `/export/primary` and `/export/secondary` are exported

## After Management Installation

- service check: `systemctl is-active cloudstack-management`
- pass condition: output `active`

- log check: `journalctl -u cloudstack-management -n 100`
- pass condition: no repeating fatal errors

- UI check: `curl -I http://<management-ip>:8080/client`
- pass condition: HTTP response returned

- DB tuning check: `grep -E 'innodb_rollback_on_timeout|innodb_lock_wait_timeout|max_connections|log_bin|binlog_format' /etc/my.cnf.d/mysql-server.cnf`
- pass condition: all required CloudStack DB parameters are present

## After Agent Installation

- service check: `systemctl is-active cloudstack-agent`
- pass condition: output `active`

- agent log check: `journalctl -u cloudstack-agent -n 100`
- pass condition: no libvirt socket failure loop

- libvirt check: `virsh -c qemu:///system list --all`
- pass condition: command returns without connection error

- QEMU VNC config check: `grep -E '^vnc_listen=0.0.0.0' /etc/libvirt/qemu.conf`
- pass condition: VNC listen line is set as expected

- libvirtd config check: `grep -E 'listen_tls=0|listen_tcp=1|auth_tcp=\"none\"|mdns_adv=0' /etc/libvirt/libvirtd.conf`
- pass condition: required libvirt settings are present

- libvirt socket activation check: `systemctl is-enabled libvirtd.socket || true`
- pass condition: socket activation is masked/disabled when using daemon listen mode

## After Zone Setup

- host status in UI
- pass condition: host remains `Up`

- primary and secondary storage status
- pass condition: both remain `Up`

- system VM deployment
- pass condition: state reaches `Running`

- SystemVM template check
- pass condition: KVM SystemVM template is seeded and available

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
