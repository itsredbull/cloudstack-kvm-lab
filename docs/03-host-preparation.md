# Host Preparation

## Goal

Prepare a Linux host for Apache CloudStack with KVM/libvirt and bridge networking.

## Lab Baseline (used in this repo)

- Hostname: `lab-kvm-01`
- OS family tested: AlmaLinux 9 and Ubuntu Server 22.04+
- Hypervisor: KVM + libvirt
- Management bridge: `cloudbr0`
- Optional guest bridge: `cloudbr1`

## 1) Verify virtualization support

```bash
egrep -c '(vmx|svm)' /proc/cpuinfo
lsmod | grep -E 'kvm|kvm_intel|kvm_amd'
```

Expected:

- CPU virtualization count is greater than `0`
- KVM modules are loaded

## 2) Install KVM/libvirt packages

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

## 3) Set hostname and DNS sanity

```bash
hostnamectl set-hostname lab-kvm-01
hostname -f
getent hosts $(hostname -f)
```

Expected:

- `hostname -f` returns FQDN-style value
- hostname resolves to host management IP

## 4) Prepare bridge networking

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

## 5) Prepare storage paths

```bash
sudo mkdir -p /export/primary /export/secondary
findmnt /export/primary
findmnt /export/secondary
df -h /export/primary /export/secondary
```

Expected:

- both paths exist and are writable
- enough free space for templates + test VMs

## 6) Capture versions for reproducibility

```bash
cat /etc/os-release
uname -r
virsh --version
qemu-system-x86_64 --version | head -1
```

Store these outputs in your notes before starting CloudStack install.

## Ready-to-Install Gate

Proceed only if all checks pass:

- libvirt active and reachable
- bridges up with correct IP ownership
- hostname and DNS consistent
- storage mount points available
