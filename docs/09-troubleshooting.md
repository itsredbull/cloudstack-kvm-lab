# Troubleshooting

## CloudStack Agent Restart Loop

### Symptoms

- `cloudstack-agent` repeatedly restarts
- host does not stay healthy in CloudStack
- hypervisor registration may fail

### What to check

- `systemctl status cloudstack-agent`
- `journalctl -u cloudstack-agent`
- `systemctl status libvirtd`
- bridge/interface configuration
- hostname and DNS resolution

### Possible Causes

- libvirt not healthy
- host network mismatch
- incorrect bridge mapping
- service dependency issue

### Notes

In CloudStack environments, agent problems are often caused by underlying host configuration issues rather than the agent itself.

---

## VNC / Console Access Not Working

### Symptoms

- guest VM console unavailable
- VNC connection fails
- console proxy behavior appears broken

### What to check

- host firewall rules
- bridge filtering behavior
- relevant VNC port exposure
- CloudStack system VM state

### Possible Causes

- bridge netfilter interaction
- firewall rule conflicts
- incorrect public or management network behavior

---

## VM Fails to Get Network Connectivity

### Symptoms

- VM boots but has no usable network
- no DHCP lease
- no outbound access

### What to check

- Linux bridge state
- network offering design
- system VM deployment
- guest traffic mapping

### Possible Causes

- bridge misconfiguration
- incorrect traffic type mapping
- system VM network issue
- single-NIC design complications

---

## Host Added but Guest Networking Fails

### Symptoms

- host appears healthy
- CloudStack UI works
- guest VMs still cannot communicate correctly

### What to check

- network model selection
- bridge-to-traffic mapping
- guest network design
- routing assumptions

### Notes

A host can register successfully even when the guest networking design is still wrong.

---

## Key Lessons Learned

- networking is usually the hardest part of CloudStack
- successful package installation does not mean successful deployment
- simple designs reduce troubleshooting time
- single-node and single-NIC labs are useful but require careful planning
