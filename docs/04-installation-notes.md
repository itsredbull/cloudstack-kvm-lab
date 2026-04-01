# Installation Notes

## Deployment Model

This lab uses a single host for:

- CloudStack Management Server
- CloudStack Agent
- KVM Hypervisor

## Main Installation Steps

### 1. Prepare the database
CloudStack requires a properly configured database backend.

### 2. Install management server packages
Install the management server and initialize the environment.

### 3. Install and validate CloudStack agent
The agent must communicate correctly with libvirt and the management server.

### 4. Configure storage
Set up primary and secondary storage for templates and VM disks.

### 5. Register the host in CloudStack
After services are ready, the host can be added in the CloudStack UI.

## Validation Points

After installation, verify:

- cloudstack-management service is active
- cloudstack-agent service is active
- libvirt is active
- the host registers successfully
- system VMs can start
- guest networking behaves as expected

## Notes

For lab deployments, installation is only part of the work. Most practical effort is in:

- networking
- storage decisions
- template preparation
- troubleshooting service behavior
