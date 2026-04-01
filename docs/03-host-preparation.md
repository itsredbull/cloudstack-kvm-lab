# Host Preparation

## Goal

Prepare a Linux host for Apache CloudStack with KVM/libvirt and bridge networking.

## Lab Baseline (used in this repo)

- Hostname: `lab-kvm-01`
- OS family tested: AlmaLinux 9 and Ubuntu Server 22.04+
- Hypervisor: KVM + libvirt
- Management bridge: `cloudbr0`
- Optional guest bridge: `cloudbr1`

## 1) Update host and verify virtualization support

```bash
sudo dnf -y upgrade || (sudo apt update && sudo apt -y upgrade)
```

```bash
egrep -c '(vmx|svm)' /proc/cpuinfo
lsmod | grep -E 'kvm|kvm_intel|kvm_amd'
```

Expected:

- CPU virtualization count is greater than `0`
- KVM modules are loaded

## 2) Configure CloudStack package repository (RHEL/Alma/Rocky)

Create `/etc/yum.repos.d/cloudstack.repo`:

```ini
[cloudstack]
name=cloudstack
baseurl=http://download.cloudstack.org/centos/$releasever/4.22/
enabled=1
gpgcheck=0
```

Then refresh metadata:

```bash
sudo dnf clean all
sudo dnf makecache
```

## 3) Install KVM/libvirt packages

### AlmaLinux / RHEL family

```bash
sudo dnf install -y qemu-kvm libvirt virt-install bridge-utils
sudo systemctl enable --now libvirtd
```

### Ubuntu / Debian family

```bash
sudo apt update
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-clients bridge-utils
sudo systemctl enable --now libvirtd
```

Validate:

```bash
systemctl is-active libvirtd
virsh -c qemu:///system list --all
```

Expected: `active` and no libvirt connection error.

## 4) Set hostname and DNS sanity

```bash
hostnamectl set-hostname lab-kvm-01
hostname -f
getent hosts $(hostname -f)
```

Expected:

- `hostname -f` returns FQDN-style value
- hostname resolves to host management IP

## 5) Configure SELinux and time sync (official quick guide baseline)

```bash
sudo setenforce 0 || true
sudo sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
sudo dnf install -y chrony || sudo apt install -y chrony
sudo systemctl enable --now chronyd || sudo systemctl enable --now chrony
```

Validate:

```bash
getenforce
timedatectl
```

Expected:

- SELinux is `Permissive` for this lab method
- NTP sync service is active

## 6) Prepare bridge networking

Use your host network manager (`NetworkManager`, `netplan`, or `systemd-networkd`) and verify result with:

```bash
ip -br addr
ip link show type bridge
bridge link
ip route
```

Expected:

- `cloudbr0` is `UP`
- management IP is on `cloudbr0` (not directly on physical NIC)
- default route points to management gateway

## 7) Prepare NFS shares for primary and secondary storage

```bash
sudo dnf install -y nfs-utils || sudo apt install -y nfs-kernel-server rpcbind
sudo mkdir -p /export/primary /export/secondary
echo '/export/secondary *(rw,async,no_root_squash,no_subtree_check)' | sudo tee -a /etc/exports
echo '/export/primary *(rw,async,no_root_squash,no_subtree_check)' | sudo tee -a /etc/exports
sudo systemctl enable --now rpcbind
sudo systemctl enable --now nfs-server || sudo systemctl enable --now nfs-kernel-server
sudo exportfs -ra
```

For this lab method (matching quick guide simplicity), host firewall was disabled:

```bash
sudo systemctl stop firewalld || true
sudo systemctl disable firewalld || true
```

If using NFSv4, ensure `Domain` in `/etc/idmapd.conf` is consistent across hosts.

Validate:

```bash
showmount -e localhost
findmnt /export/primary
findmnt /export/secondary
```

## 8) Prepare storage paths

```bash
findmnt /export/primary
findmnt /export/secondary
df -h /export/primary /export/secondary
```

Expected:

- both paths exist and are writable
- enough free space for templates + test VMs

## 9) Capture versions for reproducibility

```bash
cat /etc/os-release
uname -r
virsh --version
qemu-system-x86_64 --version | head -1
java -version
```

Store these outputs in your notes before starting CloudStack install.

For CloudStack `4.22.x`, verify Java 17 is active:

```bash
alternatives --config java 2>/dev/null || update-alternatives --config java
```

## Ready-to-Install Gate

Proceed only if all checks pass:

- libvirt active and reachable
- bridges up with correct IP ownership
- hostname and DNS consistent
- SELinux/time sync baseline applied
- NFS exports visible
- storage mount points available
