#!/usr/bin/env bash

echo "=== Bridge Check ==="
echo

echo "[1] Interfaces"
ip -br addr

echo
echo "[2] Bridges"
ip link show type bridge

echo
echo "[3] Routes"
ip route

echo
echo "[4] Bridge details"
bridge link 2>/dev/null || echo "bridge command not available"

echo
echo "=== Done ==="
