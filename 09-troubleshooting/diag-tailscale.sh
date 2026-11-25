#!/usr/bin/env bash
set -euo pipefail

echo "=== Tailscale NAT & DERP latency check ==="
tailscale netcheck

echo "=== Peer connection mode (direct vs relay) ==="
tailscale status

echo "=== UFW status ==="
sudo ufw status verbose
