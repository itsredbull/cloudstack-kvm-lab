# Installation Notes

## Deployment Model

Single-node lab host running:

- CloudStack Management Server
- CloudStack Agent
- KVM Hypervisor

Reference used: Apache CloudStack 4.22 Quick Installation Guide (`qig.html`).

## Versions to record before install

```bash
cat /etc/os-release
virsh --version
java -version
```

For CloudStack `4.22.x` docs, ensure Java 17 is selected/active.

```bash
alternatives --config java 2>/dev/null || update-alternatives --config java
```

Also record CloudStack package versions after install:

```bash
rpm -qa | grep cloudstack || dpkg -l | grep cloudstack
```

## Command Sequence Used (Lab, based on official 4.22 quick guide)

### 1) Database preparation

Install and start MySQL/MariaDB service:

```bash
sudo dnf install -y mysql-server || sudo apt install -y mariadb-server
sudo systemctl enable --now mysqld || sudo systemctl enable --now mariadb || sudo systemctl enable --now mysql
```

Set required DB options in `/etc/my.cnf.d/mysql-server.cnf` under `[mysqld]`:

```ini
innodb_rollback_on_timeout=1
innodb_lock_wait_timeout=600
max_connections=350
log_bin=mysql-bin
binlog_format=ROW
```

Restart DB service:

```bash
sudo systemctl restart mysqld || sudo systemctl restart mariadb || sudo systemctl restart mysql
```

Initialize CloudStack schema and user:

```bash
cloudstack-setup-databases cloud:StrongDBPass@localhost --deploy-as=root:StrongRootPass
```

Expected:

- setup command ends without SQL privilege errors
- CloudStack schemas are created

### 2) Management server installation

```bash
sudo dnf install -y cloudstack-management || sudo apt install -y cloudstack-management
sudo cloudstack-setup-management
sudo systemctl enable --now cloudstack-management
```

Optional path (supported in newer releases), seed KVM SystemVM templates during setup:

```bash
sudo cloudstack-setup-management --systemvm-templates kvm
```

Validation:

```bash
systemctl is-active cloudstack-management
journalctl -u cloudstack-management -n 100
curl -I http://<management-ip>:8080/client
```

Expected: service is `active` and UI responds.

If template seeding was not done in setup, seed KVM SystemVM template manually:

```bash
/usr/share/cloudstack-common/scripts/storage/secondary/cloud-install-sys-tmplt \
  -m /export/secondary \
  -u http://download.cloudstack.org/systemvm/4.22/systemvmtemplate-4.22.0-x86_64-kvm.qcow2.bz2 \
  -h kvm -F
```

### 3) Agent installation and KVM/libvirt configuration

Install and start agent:

```bash
sudo dnf install -y cloudstack-agent || sudo apt install -y cloudstack-agent
sudo systemctl enable --now cloudstack-agent
```

Set QEMU VNC config in `/etc/libvirt/qemu.conf`:

```ini
vnc_listen=0.0.0.0
```

Set libvirt config in `/etc/libvirt/libvirtd.conf`:

```ini
listen_tls=0
listen_tcp=1
tcp_port="16509"
auth_tcp="none"
mdns_adv=0
```

For systemd socket-activation based hosts:

```bash
sudo systemctl mask libvirtd.socket libvirtd-ro.socket libvirtd-admin.socket
sudo systemctl restart libvirtd
sudo systemctl restart cloudstack-agent
```

Validation:

```bash
systemctl is-active cloudstack-agent
journalctl -u cloudstack-agent -n 100
virsh -c qemu:///system list --all
```

Expected:

- agent is `active`
- no recurring libvirt socket errors

### 4) Storage registration readiness

```bash
findmnt /export/primary
findmnt /export/secondary
df -h /export/primary /export/secondary
```

Expected:

- both paths visible and writable before CloudStack storage add

### 5) CloudStack UI workflow

In CloudStack UI:

- create `Basic Zone`
- add pod/cluster
- add host using KVM details
- add primary and secondary storage
- deploy system VM

Validation:

- host state remains `Up`
- storage state remains `Up`
- system VM reaches `Running`

## What consumed most time in this lab

- bridge mapping and interface ownership
- hostname/DNS consistency
- system VM networking behavior in single-NIC mode
