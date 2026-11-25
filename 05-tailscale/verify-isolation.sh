#!/usr/bin/env bash
set -euo pipefail

TS_IP="$(tailscale ip -4)"
echo "Tailscale IP: $TS_IP"

echo "=== Confirm private ports 8443/9443 bind ONLY to Tailscale IP ==="
ss -tlnp | grep -E ':(8443|9443)' || true

echo "=== Verify Tailscale peer status ==="
tailscale status --self
