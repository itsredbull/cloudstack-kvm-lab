#!/usr/bin/env bash

echo "=== CloudStack Host Check ==="
echo

echo "[1] Checking KVM modules"
lsmod | grep -E 'kvm|kvm_intel|kvm_amd' || echo "KVM modules not found"

echo
echo "[2] Checking libvirt service"
systemctl is-active libvirtd 2>/dev/null || systemctl is-active libvirtd.service 2>/dev/null || echo "libvirtd not active"

echo
echo "[3] Checking CloudStack services"
systemctl is-active cloudstack-management 2>/dev/null || echo "cloudstack-management not active"
systemctl is-active cloudstack-agent 2>/dev/null || echo "cloudstack-agent not active"

echo
echo "[4] Checking hostname"
hostname
hostname -f 2>/dev/null || echo "FQDN not available"

echo
echo "[5] Checking bridge interfaces"
ip link show type bridge || echo "No bridge interfaces found"

echo
echo "[6] Checking storage mounts"
mount | grep -E 'nfs|ext4|xfs' | head -20

echo
echo "=== Done ==="
