# Installation Notes

## Deployment Model

Single-node lab host running:

- CloudStack Management Server
- CloudStack Agent
- KVM Hypervisor

## Versions to record before install

```bash
cat /etc/os-release
virsh --version
java -version
```

Also record CloudStack package version after install:

```bash
rpm -qa | grep cloudstack || dpkg -l | grep cloudstack
```

## Command Sequence Used (Lab)

### 1) Database preparation

```bash
# install/start MariaDB
sudo systemctl enable --now mariadb

# initialize CloudStack DB (example)
cloudstack-setup-databases cloud:StrongDBPass@localhost --deploy-as=root:StrongRootPass
```

Expected:

- setup command ends without SQL privilege errors
- CloudStack schemas are created

### 2) Management server installation

```bash
# package install command depends on distro/repo setup
sudo dnf install -y cloudstack-management || sudo apt install -y cloudstack-management

# initialize management service
sudo cloudstack-setup-management
sudo systemctl enable --now cloudstack-management
```

Validation:

```bash
systemctl is-active cloudstack-management
journalctl -u cloudstack-management -n 100
curl -I http://<management-ip>:8080/client
```

Expected: service is `active` and UI responds.

### 3) Agent installation and libvirt integration

```bash
sudo dnf install -y cloudstack-agent || sudo apt install -y cloudstack-agent
sudo systemctl enable --now cloudstack-agent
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
