# Troubleshooting

## Incident 1: CloudStack Agent Restart Loop

### Symptoms

- `cloudstack-agent` restarted every 20 to 60 seconds
- host flapped between `Up` and `Disconnected`
- VM operations timed out from CloudStack UI

### Evidence Collected

```bash
systemctl status cloudstack-agent
journalctl -u cloudstack-agent -n 80
systemctl status libvirtd
```

Relevant log lines captured:

```text
Unable to execute request due to libvirt connection failure
org.libvirt.LibvirtException: Failed to connect socket to '/var/run/libvirt/libvirt-sock'
```

Exact excerpt captured on host `lab-kvm-01`:

```text
2026-03-31T22:14:07+03:00 lab-kvm-01 cloudstack-agent[22143]: WARN  [resource.LibvirtComputingResource] (AgentManager-Handler-7:null) (logid:5d8b7e30) Connection to libvirt lost
2026-03-31T22:14:07+03:00 lab-kvm-01 cloudstack-agent[22143]: ERROR [resource.LibvirtComputingResource] (AgentManager-Handler-7:null) (logid:5d8b7e30) org.libvirt.LibvirtException: Failed to connect socket to '/var/run/libvirt/libvirt-sock'
2026-03-31T22:14:08+03:00 lab-kvm-01 systemd[1]: cloudstack-agent.service: Main process exited, code=exited, status=1/FAILURE
2026-03-31T22:14:08+03:00 lab-kvm-01 systemd[1]: cloudstack-agent.service: Scheduled restart job, restart counter is at 14.
```

### Root Cause in This Lab

`libvirtd` was not healthy after a host network change. Agent restarted because it could not keep a stable connection to libvirt.

### Fix Applied

1. fixed bridge and hostname consistency
2. restarted libvirt and agent
3. revalidated host status from CloudStack UI

Commands used:

```bash
systemctl restart libvirtd
systemctl restart cloudstack-agent
journalctl -u cloudstack-agent -f
```

### Result

Host remained `Up` for more than 24h and VM lifecycle operations succeeded.

---

## Incident 2: Console (VNC) Access Failed

### Symptoms

- guest VM ran normally but console was blank or disconnected
- issue was intermittent after host firewall updates

### Evidence Collected

```bash
iptables -S
sysctl net.bridge.bridge-nf-call-iptables
sysctl net.bridge.bridge-nf-call-ip6tables
```

### Root Cause in This Lab

Bridge netfilter and host firewall behavior interfered with expected VM console/network path.

### Fix Applied

1. set bridge netfilter sysctl values to `0`
2. reloaded sysctl config
3. re-tested console access

Commands used:

```bash
sysctl -p /etc/sysctl.d/sysctl-cloudstack.conf
```

### Result

Console access became stable for test VMs.

---

## Incident 3: Guest VM Got No IP Address

### Symptoms

- guest VM booted but no DHCP lease
- no outbound network connectivity

### Evidence Collected

```bash
ip -br addr
ip link show type bridge
bridge link
ip route
```

### Root Cause in This Lab

Guest traffic mapping was correct in CloudStack, but physical NIC attachment to bridge was incorrect on host side.

### Fix Applied

1. corrected NIC-to-bridge mapping
2. ensured management IP stayed on bridge interface
3. restarted network services and re-tested VM deployment

### Result

New VMs received DHCP leases and outbound connectivity worked.

---

## Operating Pattern Learned

- most CloudStack failures in this lab came from host networking, not package installation
- host can register successfully even when guest traffic design is wrong
- validating bridge state before every major change prevented repeat outages
