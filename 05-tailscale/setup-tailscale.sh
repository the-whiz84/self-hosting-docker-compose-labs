#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://tailscale.com/install.sh | sh

echo "=== Bring node onto tailnet (authenticate via URL) ==="
sudo tailscale up --advertise-tags=tag:server

echo "=== Verify tailnet IPv4 and peer status ==="
tailscale ip -4
tailscale status
