# Bridge Layout Example

This is the bridge pattern used in the lab host.

## Interface Plan

- physical NIC: `enp1s0`
- management/public bridge: `cloudbr0`
- optional guest bridge: `cloudbr1`

## Addressing Used

- `cloudbr0`: `10.40.10.21/24`
- gateway: `10.40.10.1`
- DNS: `1.1.1.1`, `8.8.8.8`

## Example (systemd-networkd style)

```ini
# /etc/systemd/network/10-enp1s0.netdev
[NetDev]
Name=cloudbr0
Kind=bridge

# /etc/systemd/network/10-enp1s0.network
[Match]
Name=enp1s0

[Network]
Bridge=cloudbr0

# /etc/systemd/network/20-cloudbr0.network
[Match]
Name=cloudbr0

[Network]
Address=10.40.10.21/24
Gateway=10.40.10.1
DNS=1.1.1.1
DNS=8.8.8.8
```

## Redacted Host Config Snippet

This is a redacted excerpt from the actual host NetworkManager profile.

```ini
# /etc/NetworkManager/system-connections/cloudbr0.nmconnection
[connection]
id=cloudbr0
type=bridge
interface-name=cloudbr0
uuid=9c4f1d2a-xxxx-xxxx-xxxx-6f9b91c0d8aa

[ipv4]
method=manual
address1=10.40.10.21/24,10.40.10.1
dns=1.1.1.1;8.8.8.8;

[bridge]
stp=false
```

## Validation

```bash
ip -br addr
ip link show type bridge
bridge link
ip route
```

If management IP sits on `enp1s0` instead of `cloudbr0`, CloudStack host networking behavior is usually unstable.
